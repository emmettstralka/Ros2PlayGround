#!/usr/bin/env python3
"""Move the Franka Panda manipulator with ROS 2 + MoveIt.

Prereq (Ubuntu/WSL terminal 1):
  source /opt/ros/humble/setup.bash
  ros2 launch moveit_resources_panda_moveit_config demo.launch.py

Run (Ubuntu/WSL terminal 2):
  source /opt/ros/humble/setup.bash
  source ~/ros2_ws/install/setup.bash
  ros2 run panda_move_demo move_arm
"""

from __future__ import annotations

import math
import time
from typing import List

# --- ROS 2 core ---
import rclpy
from rclpy.action import ActionClient
from rclpy.callback_groups import ReentrantCallbackGroup
from rclpy.node import Node

# --- MoveIt messages / actions ---
from moveit_msgs.action import MoveGroup
from moveit_msgs.msg import (
    Constraints,
    JointConstraint,
    MotionPlanRequest,
    MoveItErrorCodes,
    PlanningOptions,
)

# Joint names for the Panda arm (7 DOF)
PANDA_JOINT_NAMES = [
    'panda_joint1',
    'panda_joint2',
    'panda_joint3',
    'panda_joint4',
    'panda_joint5',
    'panda_joint6',
    'panda_joint7',
]


class PandaMover(Node):
    """ROS 2 node that asks MoveIt to move the Panda arm."""

    def __init__(self) -> None:
        super().__init__('panda_mover')
        self._cb = ReentrantCallbackGroup()
        self._client = ActionClient(
            self,
            MoveGroup,
            'move_action',
            callback_group=self._cb,
        )
        self.get_logger().info('Waiting for MoveIt move_action...')
        if not self._client.wait_for_server(timeout_sec=30.0):
            raise RuntimeError(
                'MoveIt move_action not available.\n'
                'Launch the Panda demo first:\n'
                '  ros2 launch moveit_resources_panda_moveit_config demo.launch.py'
            )
        self.get_logger().info('MoveIt is ready.')

    def move_to_joints(self, joint_positions: List[float], name: str = 'pose') -> bool:
        """Plan and execute a joint-space goal (7 radians for panda_arm)."""
        if len(joint_positions) != 7:
            raise ValueError('Panda arm needs exactly 7 joint values (radians).')

        goal = MoveGroup.Goal()
        req = MotionPlanRequest()
        req.group_name = 'panda_arm'
        req.num_planning_attempts = 10
        req.allowed_planning_time = 5.0
        req.max_velocity_scaling_factor = 0.3
        req.max_acceleration_scaling_factor = 0.3

        constraints = Constraints()
        constraints.name = name
        for joint_name, position in zip(PANDA_JOINT_NAMES, joint_positions):
            jc = JointConstraint()
            jc.joint_name = joint_name
            jc.position = float(position)
            jc.tolerance_above = 0.01
            jc.tolerance_below = 0.01
            jc.weight = 1.0
            constraints.joint_constraints.append(jc)
        req.goal_constraints.append(constraints)

        goal.request = req
        goal.planning_options = PlanningOptions()
        goal.planning_options.plan_only = False
        goal.planning_options.replan = True
        goal.planning_options.replan_attempts = 3

        rounded = [round(x, 3) for x in joint_positions]
        self.get_logger().info(f'Planning/moving to {name}: {rounded}')

        future = self._client.send_goal_async(goal)
        rclpy.spin_until_future_complete(self, future)
        goal_handle = future.result()
        if not goal_handle or not goal_handle.accepted:
            self.get_logger().error('Goal rejected by MoveIt')
            return False

        result_future = goal_handle.get_result_async()
        rclpy.spin_until_future_complete(self, result_future)
        result = result_future.result().result

        ok = result.error_code.val == MoveItErrorCodes.SUCCESS
        if ok:
            self.get_logger().info(f'Reached {name}')
        else:
            self.get_logger().error(
                f'Move failed for {name}, code={result.error_code.val}'
            )
        return ok


def main() -> None:
    rclpy.init()
    node = PandaMover()

    # Edit these poses (radians) to change the motion
    poses = {
        'ready': [0.0, -math.pi / 4, 0.0, -3 * math.pi / 4, 0.0, math.pi / 2, math.pi / 4],
        'left': [0.6, -math.pi / 4, 0.0, -3 * math.pi / 4, 0.0, math.pi / 2, math.pi / 4],
        'right': [-0.6, -math.pi / 4, 0.0, -3 * math.pi / 4, 0.0, math.pi / 2, math.pi / 4],
    }

    try:
        for pose_name, joints in poses.items():
            node.move_to_joints(joints, name=pose_name)
            time.sleep(1.0)
        node.move_to_joints(poses['ready'], name='home')
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
