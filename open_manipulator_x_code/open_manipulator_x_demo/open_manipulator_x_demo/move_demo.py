#!/usr/bin/env python3
"""OpenMANIPULATOR-X movement demo (ROS 2 + MoveIt).

Inspired by ROBOTIS official hello_moveit example:
https://github.com/ROBOTIS-GIT/open_manipulator/blob/humble/open_manipulator_x_playground/src/hello_moveit.cpp

Prereq (terminal 1):
  source /opt/ros/humble/setup.bash
  ros2 launch open_manipulator_x_moveit_config demo.launch.py

Run (terminal 2):
  source /opt/ros/humble/setup.bash
  source ~/ros2_ws/install/setup.bash
  ros2 run open_manipulator_x_demo move_demo
"""

from __future__ import annotations

import math
import time
from typing import Dict, List, Optional, Sequence

# --- ROS 2 ---
import rclpy
from rclpy.action import ActionClient
from rclpy.callback_groups import ReentrantCallbackGroup
from rclpy.node import Node

# --- geometry / shapes for Cartesian goals ---
from geometry_msgs.msg import Pose, Quaternion
from shape_msgs.msg import SolidPrimitive

# --- MoveIt ---
from moveit_msgs.action import MoveGroup
from moveit_msgs.msg import (
    BoundingVolume,
    Constraints,
    JointConstraint,
    MotionPlanRequest,
    MoveItErrorCodes,
    OrientationConstraint,
    PlanningOptions,
    PositionConstraint,
)


# Official SRDF named states (open_manipulator_x.srdf)
NAMED_ARM: Dict[str, List[float]] = {
    'init': [0.0, 0.0, 0.0, 0.0],
    'home': [0.0, -1.0, 0.7, 0.3],
}

# Extra demo waypoints (radians) — safe-ish within OM-X range
DEMO_ARM: Dict[str, List[float]] = {
    **NAMED_ARM,
    'look_left': [0.7, -0.9, 0.6, 0.3],
    'look_right': [-0.7, -0.9, 0.6, 0.3],
    'reach_forward': [0.0, -0.6, 0.5, 0.4],
    'reach_low': [0.0, -0.4, 0.9, 0.5],
    'wave_up': [0.4, -1.1, 0.5, 0.1],
    'wave_down': [0.4, -0.7, 0.8, 0.4],
}

NAMED_GRIPPER: Dict[str, float] = {
    'open': 0.019,
    'close': -0.01,
}

ARM_JOINTS = ['joint1', 'joint2', 'joint3', 'joint4']
GRIPPER_JOINTS = ['gripper_left_joint']


class OpenManipulatorXMover(Node):
    """Drive OpenMANIPULATOR-X through MoveIt's move_action."""

    def __init__(self) -> None:
        super().__init__('open_manipulator_x_mover')
        self._cb = ReentrantCallbackGroup()
        self._client = ActionClient(
            self, MoveGroup, 'move_action', callback_group=self._cb
        )
        self.get_logger().info('Waiting for MoveIt move_action (OpenManipulator-X)...')
        if not self._client.wait_for_server(timeout_sec=45.0):
            raise RuntimeError(
                'MoveIt move_action not available.\n'
                'Launch first:\n'
                '  ros2 launch open_manipulator_x_moveit_config demo.launch.py'
            )
        self.get_logger().info('MoveIt is ready.')

    def _send_move(
        self,
        group_name: str,
        joint_names: Sequence[str],
        joint_positions: Sequence[float],
        name: str,
        velocity_scale: float = 0.35,
    ) -> bool:
        goal = MoveGroup.Goal()
        req = MotionPlanRequest()
        req.group_name = group_name
        req.num_planning_attempts = 12
        req.allowed_planning_time = 5.0
        req.max_velocity_scaling_factor = velocity_scale
        req.max_acceleration_scaling_factor = min(1.0, velocity_scale + 0.1)

        constraints = Constraints()
        constraints.name = name
        for jn, jp in zip(joint_names, joint_positions):
            jc = JointConstraint()
            jc.joint_name = jn
            jc.position = float(jp)
            jc.tolerance_above = 0.01
            jc.tolerance_below = 0.01
            jc.weight = 1.0
            constraints.joint_constraints.append(jc)
        req.goal_constraints.append(constraints)

        goal.request = req
        goal.planning_options = PlanningOptions()
        goal.planning_options.plan_only = False
        goal.planning_options.replan = True
        goal.planning_options.replan_attempts = 5

        rounded = [round(float(x), 3) for x in joint_positions]
        self.get_logger().info(f'[{group_name}] -> {name}: {rounded}')

        future = self._client.send_goal_async(goal)
        rclpy.spin_until_future_complete(self, future)
        goal_handle = future.result()
        if not goal_handle or not goal_handle.accepted:
            self.get_logger().error(f'Goal rejected: {name}')
            return False

        result_future = goal_handle.get_result_async()
        rclpy.spin_until_future_complete(self, result_future)
        result = result_future.result().result
        ok = result.error_code.val == MoveItErrorCodes.SUCCESS
        if ok:
            self.get_logger().info(f'Reached {name}')
        else:
            self.get_logger().error(
                f'Failed {name}, MoveIt error code={result.error_code.val}'
            )
        return ok

    def move_arm(self, joints: Sequence[float], name: str = 'arm_pose') -> bool:
        if len(joints) != 4:
            raise ValueError('OpenManipulator-X arm needs 4 joint values (radians).')
        return self._send_move('arm', ARM_JOINTS, joints, name)

    def move_named_arm(self, named: str) -> bool:
        if named not in DEMO_ARM:
            raise KeyError(f'Unknown arm pose {named}. Known: {list(DEMO_ARM)}')
        return self.move_arm(DEMO_ARM[named], name=named)

    def set_gripper(self, named: str) -> bool:
        if named not in NAMED_GRIPPER:
            raise KeyError(f'Unknown gripper state {named}. Use open/close.')
        return self._send_move(
            'gripper',
            GRIPPER_JOINTS,
            [NAMED_GRIPPER[named]],
            name=f'gripper_{named}',
            velocity_scale=0.5,
        )

    def move_pose(
        self,
        x: float,
        y: float,
        z: float,
        qw: float = 1.0,
        qx: float = 0.0,
        qy: float = 0.0,
        qz: float = 0.0,
        frame_id: str = 'world',
        link_name: str = 'end_effector_link',
        name: str = 'cartesian',
        pos_tol: float = 0.02,
        orn_tol: float = 0.25,
    ) -> bool:
        """Cartesian goal inspired by ROBOTIS hello_moveit (x=0.163, y=0, z=0.2)."""
        goal = MoveGroup.Goal()
        req = MotionPlanRequest()
        req.group_name = 'arm'
        req.num_planning_attempts = 15
        req.allowed_planning_time = 8.0
        req.max_velocity_scaling_factor = 0.3
        req.max_acceleration_scaling_factor = 0.3

        constraints = Constraints()
        constraints.name = name

        # Position (sphere around target)
        pc = PositionConstraint()
        pc.header.frame_id = frame_id
        pc.link_name = link_name
        pc.weight = 1.0
        sphere = SolidPrimitive()
        sphere.type = SolidPrimitive.SPHERE
        sphere.dimensions = [pos_tol]
        region = BoundingVolume()
        region.primitives.append(sphere)
        center = Pose()
        center.position.x = x
        center.position.y = y
        center.position.z = z
        center.orientation = Quaternion(x=0.0, y=0.0, z=0.0, w=1.0)
        region.primitive_poses.append(center)
        pc.constraint_region = region
        constraints.position_constraints.append(pc)

        # Orientation
        oc = OrientationConstraint()
        oc.header.frame_id = frame_id
        oc.link_name = link_name
        oc.orientation = Quaternion(x=qx, y=qy, z=qz, w=qw)
        oc.absolute_x_axis_tolerance = orn_tol
        oc.absolute_y_axis_tolerance = orn_tol
        oc.absolute_z_axis_tolerance = orn_tol
        oc.weight = 1.0
        constraints.orientation_constraints.append(oc)

        req.goal_constraints.append(constraints)
        goal.request = req
        goal.planning_options = PlanningOptions()
        goal.planning_options.plan_only = False
        goal.planning_options.replan = True
        goal.planning_options.replan_attempts = 5

        self.get_logger().info(
            f'[arm] Cartesian {name}: pos=({x:.3f},{y:.3f},{z:.3f})'
        )

        future = self._client.send_goal_async(goal)
        rclpy.spin_until_future_complete(self, future)
        goal_handle = future.result()
        if not goal_handle or not goal_handle.accepted:
            self.get_logger().error(f'Cartesian goal rejected: {name}')
            return False

        result_future = goal_handle.get_result_async()
        rclpy.spin_until_future_complete(self, result_future)
        result = result_future.result().result
        ok = result.error_code.val == MoveItErrorCodes.SUCCESS
        if ok:
            self.get_logger().info(f'Reached Cartesian {name}')
        else:
            self.get_logger().warning(
                f'Cartesian {name} failed (code={result.error_code.val}); '
                'continuing with joint-space demo.'
            )
        return ok

    def pause(self, seconds: float = 1.0) -> None:
        time.sleep(seconds)


def run_better_demo(node: OpenManipulatorXMover) -> None:
    """Richer sequence: init → home → reach → grip → wave → release → init."""
    log = node.get_logger()
    log.info('=== OpenMANIPULATOR-X demo start ===')

    node.move_named_arm('init')
    node.pause(0.8)
    node.set_gripper('open')
    node.pause(0.5)

    node.move_named_arm('home')
    node.pause(0.8)

    # ROBOTIS hello_moveit Cartesian sample (may fail depending on IK / seed)
    node.move_pose(0.163, 0.0, 0.20, name='hello_moveit_pose')
    node.pause(0.8)

    node.move_named_arm('reach_forward')
    node.pause(0.5)
    node.set_gripper('close')
    node.pause(0.6)

    # Wave while "holding"
    for _ in range(2):
        node.move_named_arm('wave_up')
        node.pause(0.3)
        node.move_named_arm('wave_down')
        node.pause(0.3)

    node.move_named_arm('look_left')
    node.pause(0.4)
    node.move_named_arm('look_right')
    node.pause(0.4)

    node.move_named_arm('reach_low')
    node.pause(0.4)
    node.set_gripper('open')
    node.pause(0.5)

    node.move_named_arm('home')
    node.pause(0.5)
    node.move_named_arm('init')
    node.set_gripper('open')

    log.info('=== OpenMANIPULATOR-X demo finished ===')


def main(args: Optional[List[str]] = None) -> None:
    rclpy.init(args=args)
    node = OpenManipulatorXMover()
    try:
        run_better_demo(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
