#!/usr/bin/env bash
set -euo pipefail
set +u
source /opt/ros/humble/setup.bash
set -u

SRC="/mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground/open_manipulator_x_code/open_manipulator_x_demo"
WS="${HOME}/ros2_ws"

mkdir -p "${WS}/src"
rm -rf "${WS}/src/open_manipulator_x_demo"
cp -a "$SRC" "${WS}/src/open_manipulator_x_demo"
find "${WS}/src/open_manipulator_x_demo" -type f \( -name '*.py' -o -name '*.xml' -o -name '*.cfg' \) -exec sed -i 's/\r$//' {} +

cd "$WS"
colcon build --packages-select open_manipulator_x_demo
set +u
source "${WS}/install/setup.bash"
set -u

echo "Running OpenMANIPULATOR-X move_demo..."
ros2 run open_manipulator_x_demo move_demo
