#!/usr/bin/env bash
# Create a simple Python package that moves the Panda arm with MoveIt
set +u
source /opt/ros/humble/setup.bash
set -e

WS="${HOME}/ros2_ws"
PKG=panda_move_demo
mkdir -p "${WS}/src"
cd "${WS}/src"

if [ ! -d "$PKG" ]; then
  ros2 pkg create --build-type ament_python "$PKG" --dependencies rclpy moveit_msgs geometry_msgs shape_msgs trajectory_msgs control_msgs --license Apache-2.0
fi

mkdir -p "${PKG}/${PKG}"

cat > "${PKG}/package.xml" <<'EOF'
<?xml version="1.0"?>
<?xml-model href="http://download.ros.org/schema/package_format3.xsd" schematypens="http://www.w3.org/2001/XMLSchema"?>
<package format="3">
  <name>panda_move_demo</name>
  <version>0.0.1</version>
  <description>Simple MoveIt scripts to move the Panda manipulator</description>
  <maintainer email="semme@todo.todo">semme</maintainer>
  <license>Apache-2.0</license>
  <depend>rclpy</depend>
  <depend>moveit_msgs</depend>
  <depend>geometry_msgs</depend>
  <depend>shape_msgs</depend>
  <depend>trajectory_msgs</depend>
  <depend>control_msgs</depend>
  <depend>tf2_ros</depend>
  <export>
    <build_type>ament_python</build_type>
  </export>
</package>
EOF

# Fix name tag if ros2 pkg create used <name> wrong - package.xml above is complete

cat > "${PKG}/setup.py" <<'EOF'
from setuptools import setup

package_name = 'panda_move_demo'

setup(
    name=package_name,
    version='0.0.1',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages', ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='semme',
    maintainer_email='semme@todo.todo',
    description='Move the Panda arm with MoveIt',
    license='Apache-2.0',
    entry_points={
        'console_scripts': [
            'move_arm = panda_move_demo.move_arm:main',
        ],
    },
)
EOF

cat > "${PKG}/${PKG}/move_arm.py" <<'EOF'
#!/usr/bin/env python3
"""Send the Panda arm to a few joint poses using MoveIt's move_group action."""

import math
import time

import rclpy
from rclpy.action import ActionClient
from rclpy.node import Node
from rclpy.callback_groups import ReentrantCallbackGroup

from moveit_msgs.action import MoveGroup
from moveit_msgs.msg import (
    Constraints,
    JointConstraint,
    MotionPlanRequest,
    PlanningOptions,
)


class PandaMover(Node):
    def __init__(self):
        super().__init__('panda_mover')
        self._cb = ReentrantCallbackGroup()
        self._client = ActionClient(
            self, MoveGroup, 'move_action', callback_group=self._cb
        )
        self.get_logger().info('Waiting for MoveIt move_action...')
        if not self._client.wait_for_server(timeout_sec=30.0):
            raise RuntimeError(
                'MoveIt move_action not available. '
                'Launch the Panda demo first:\n'
                '  ros2 launch moveit_resources_panda_moveit_config demo.launch.py'
            )
        self.get_logger().info('MoveIt is ready.')

    def move_to_joints(self, joint_positions, name='pose'):
        """joint_positions: list of 7 values for panda_arm joints (radians)."""
        joint_names = [
            'panda_joint1',
            'panda_joint2',
            'panda_joint3',
            'panda_joint4',
            'panda_joint5',
            'panda_joint6',
            'panda_joint7',
        ]

        goal = MoveGroup.Goal()
        req = MotionPlanRequest()
        req.group_name = 'panda_arm'
        req.num_planning_attempts = 10
        req.allowed_planning_time = 5.0
        req.max_velocity_scaling_factor = 0.3
        req.max_acceleration_scaling_factor = 0.3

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
        goal.planning_options.replan_attempts = 3

        self.get_logger().info(f'Planning/moving to {name}: {[round(x, 3) for x in joint_positions]}')
        future = self._client.send_goal_async(goal)
        rclpy.spin_until_future_complete(self, future)
        goal_handle = future.result()
        if not goal_handle or not goal_handle.accepted:
            self.get_logger().error('Goal rejected by MoveIt')
            return False

        result_future = goal_handle.get_result_async()
        rclpy.spin_until_future_complete(self, result_future)
        result = result_future.result().result
        # moveit_msgs/MoveItErrorCodes SUCCESS == 1
        ok = result.error_code.val == 1
        if ok:
            self.get_logger().info(f'Reached {name}')
        else:
            self.get_logger().error(f'Move failed for {name}, code={result.error_code.val}')
        return ok


def main():
    rclpy.init()
    node = PandaMover()

    # A few safe demo poses (radians)
    poses = {
        'ready': [0.0, -math.pi / 4, 0.0, -3 * math.pi / 4, 0.0, math.pi / 2, math.pi / 4],
        'left': [0.6, -math.pi / 4, 0.0, -3 * math.pi / 4, 0.0, math.pi / 2, math.pi / 4],
        'right': [-0.6, -math.pi / 4, 0.0, -3 * math.pi / 4, 0.0, math.pi / 2, math.pi / 4],
    }

    try:
        for name, joints in poses.items():
            node.move_to_joints(joints, name=name)
            time.sleep(1.0)
        node.move_to_joints(poses['ready'], name='home')
    finally:
        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
EOF

# Ensure resource marker exists
mkdir -p "${PKG}/resource"
touch "${PKG}/resource/${PKG}"
mkdir -p "${PKG}/test"
: > "${PKG}/${PKG}/__init__.py"

# setup.cfg
cat > "${PKG}/setup.cfg" <<'EOF'
[develop]
script_dir=$base/lib/panda_move_demo
[install]
install_scripts=$base/lib/panda_move_demo
EOF

cd "$WS"
colcon build --packages-select panda_move_demo
echo "BUILD_OK"
