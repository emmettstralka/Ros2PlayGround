#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
set +u
source /opt/ros/humble/setup.bash
set -u

echo "=== Installing MoveIt + Panda arm demos ==="
apt-get update
apt-get install -y \
  ros-humble-moveit \
  ros-humble-moveit-resources-panda-moveit-config \
  ros-humble-moveit-resources-panda-description \
  ros-humble-moveit-py \
  ros-humble-controller-manager \
  ros-humble-joint-state-broadcaster \
  ros-humble-joint-trajectory-controller \
  ros-humble-ros2-control \
  ros-humble-ros2-controllers \
  python3-colcon-common-extensions

echo "=== DONE install ==="
ros2 pkg prefix moveit_resources_panda_moveit_config
ros2 pkg prefix moveit_py || true
