#!/usr/bin/env bash
set +u
source /opt/ros/humble/setup.bash
echo "DISPLAY=${DISPLAY:-unset}"
echo "WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-unset}"
echo "WSLg:"
ls /mnt/wslg 2>/dev/null || echo "no /mnt/wslg"
echo "---- pkgs ----"
ros2 pkg list | grep -E 'ros_gz|gazebo_ros|turtlebot' | head -50
echo "---- ros_gz launches ----"
ls /opt/ros/humble/share/ros_gz_sim_demos/launch 2>/dev/null || true
echo "---- gazebo_ros launches ----"
ls /opt/ros/humble/share/gazebo_ros/launch 2>/dev/null || true
