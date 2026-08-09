#!/usr/bin/env bash
# Sync Windows code folder -> WSL ros2_ws, build, and run move_arm
set -euo pipefail
set +u
source /opt/ros/humble/setup.bash
set -u

SRC="/mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground/panda_arm_code/panda_move_demo"
WS="${HOME}/ros2_ws"

mkdir -p "${WS}/src"
rm -rf "${WS}/src/panda_move_demo"
cp -r "$SRC" "${WS}/src/panda_move_demo"
# strip Windows CRLF if any
find "${WS}/src/panda_move_demo" -type f -name '*.py' -exec sed -i 's/\r$//' {} +
find "${WS}/src/panda_move_demo" -type f -name '*.xml' -exec sed -i 's/\r$//' {} +
find "${WS}/src/panda_move_demo" -type f -name '*.cfg' -exec sed -i 's/\r$//' {} +

cd "$WS"
colcon build --packages-select panda_move_demo
set +u
source "${WS}/install/setup.bash"
set -u

echo "Running move_arm..."
ros2 run panda_move_demo move_arm
