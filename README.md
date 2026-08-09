# ROS 2 + Gazebo on Windows (WSL2) — Ready

## What's installed
- **WSL2** + **Ubuntu 22.04**
- **ROS 2 Humble Desktop** (includes RViz)
- **Gazebo** (Classic + ros_gz / Gazebo Fortress bridge)
- Linux user: **semme** (default)
- Workspace: `~/ros2_ws`

## How to use daily
1. Open **Ubuntu 22.04** from the Start menu, or in PowerShell/Cursor run: `wsl`
2. ROS loads automatically in new terminals
3. Keep projects in `~/ros2_ws` (not under `/mnt/c/...`)

## Quick tests

Talker (terminal 1):
```bash
ros2 run demo_nodes_cpp talker
```

Listener (terminal 2):
```bash
ros2 run demo_nodes_py listener
```

Gazebo (new Fortress/Harmonic-style CLI via ros_gz):
```bash
ros2 launch ros_gz_sim_demos diff_drive.launch.py
```

Or classic Gazebo:
```bash
gazebo
```

## Optional: set a Linux password
```bash
passwd
```

## Notes
- You stay on Windows; Ubuntu is just an app
- If Gazebo window does not appear, tell me — we can fix WSLg/display next
