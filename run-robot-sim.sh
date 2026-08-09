#!/usr/bin/env bash
set +u
source /opt/ros/humble/setup.bash
export DISPLAY="${DISPLAY:-:0}"
export LIBGL_ALWAYS_SOFTWARE=1
export QT_X11_NO_MITSHM=1

echo "Launching Gazebo robot demo (diff drive)..."
echo "DISPLAY=$DISPLAY"
exec ros2 launch ros_gz_sim_demos diff_drive.launch.py
