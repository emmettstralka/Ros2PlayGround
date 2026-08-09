# Panda arm Python / ROS 2 code

## Where the code is
```
ROS2_Playground/panda_arm_code/panda_move_demo/
└── panda_move_demo/
    └── move_arm.py          <-- edit this file
```

Main script: `panda_move_demo/panda_move_demo/move_arm.py`

## Run it (in Ubuntu / WSL)

**Terminal 1 — open the robot:**
```bash
source /opt/ros/humble/setup.bash
ros2 launch moveit_resources_panda_moveit_config demo.launch.py
```

**Terminal 2 — sync, build, run:**
```bash
# copy this Windows folder into your Linux ROS workspace
rm -rf ~/ros2_ws/src/panda_move_demo
cp -r /mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground/panda_arm_code/panda_move_demo ~/ros2_ws/src/
cd ~/ros2_ws
colcon build --packages-select panda_move_demo
source install/setup.bash
ros2 run panda_move_demo move_arm
```

Or use the helper:
```bash
bash /mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground/panda_arm_code/sync_and_run.sh
```

## Edit poses
In `move_arm.py`, change the `poses` dictionary (values are radians).
