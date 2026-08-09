# ROS 2 Playground (WSL2)

## Installed
- WSL2 + Ubuntu 22.04
- ROS 2 Humble Desktop + Gazebo / ros_gz
- Linux user: `semme` · workspace: `~/ros2_ws`

## Projects
- [`open_manipulator_x_code/`](open_manipulator_x_code/) — ROBOTIS OpenMANIPULATOR-X MoveIt demo
- [`panda_arm_code/`](panda_arm_code/) — Franka Panda MoveIt demo

## Daily use
```bash
wsl -d Ubuntu-22.04
# or: open Ubuntu 22.04 from the Start menu
```

Keep built packages under `~/ros2_ws` (not on `/mnt/c/...`).

## Quick ROS test
```bash
ros2 run demo_nodes_cpp talker
# other terminal:
ros2 run demo_nodes_py listener
```

## Setup scripts (only if reinstalling)
- `setup-wsl.ps1` — enable WSL2 / Ubuntu (run elevated once)
- `install-ros2-humble.sh` — install ROS 2 Humble + Gazebo inside Ubuntu
- `run-robot-sim.sh` — launch the Gazebo diff-drive demo
