#!/usr/bin/env bash
set +u
source /opt/ros/humble/setup.bash
echo "==== installed arm-related pkgs ===="
ros2 pkg list | grep -iE 'moveit|panda|ur_|franka|manipulator|arm_|robot_state_publisher|controller' | head -80
echo "==== apt candidates ===="
apt-cache search --names-only 'ros-humble-moveit|ros-humble-panda|ros-humble-ur-|ros-humble-franka|ros-humble-ign-ros2-control|ros-humble-gz-ros2-control' 2>/dev/null | head -40
