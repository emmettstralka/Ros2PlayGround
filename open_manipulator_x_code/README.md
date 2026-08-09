# ROBOTIS OpenMANIPULATOR-X — your code

Official docs: https://emanual.robotis.com/docs/en/platform/openmanipulator_x/  
Official MoveIt example: `hello_moveit` in `open_manipulator_x_playground`

## Folder
```
open_manipulator_x_code/
└── open_manipulator_x_demo/
    └── open_manipulator_x_demo/
        └── move_demo.py     <-- edit this
```

## Run in Cursor terminal (3 terminals)

**Terminal 1 — fake OpenManipulator-X (no real hardware):**
```powershell
wsl -d Ubuntu-22.04 -- bash -lc "source /opt/ros/humble/setup.bash; ros2 launch open_manipulator_x_bringup base.launch.py use_sim:=false use_fake_hardware:=true fake_sensor_commands:=true start_rviz:=false"
```

**Terminal 2 — MoveIt + RViz:**
```powershell
wsl -d Ubuntu-22.04 -- bash -lc "source /opt/ros/humble/setup.bash; ros2 launch open_manipulator_x_moveit_config moveit_core.launch.py"
```

**Terminal 3 — better movement demo:**
```powershell
wsl -d Ubuntu-22.04 -- bash -lc "source /opt/ros/humble/setup.bash; source ~/ros2_ws/install/setup.bash; ros2 run open_manipulator_x_demo move_demo"
```

Or from Ubuntu shells in Cursor (same 3 commands without the `wsl ... bash -lc` wrapper).

## What the demo does
1. `init` → open gripper  
2. `home`  
3. Cartesian reach (ROBOTIS sample pose)  
4. Reach forward → close gripper  
5. Wave left/right  
6. Lower → open gripper  
7. Back to `home` / `init`

## Optional: Gazebo + MoveIt
```bash
ros2 launch open_manipulator_x_moveit_config moveit_gazebo.launch.py
```

## After editing Python
```bash
bash /mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground/open_manipulator_x_code/sync_and_run.sh
```
