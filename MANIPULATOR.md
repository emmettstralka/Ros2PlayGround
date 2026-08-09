# Manipulator arm: open it + move with code

You use a **Franka Panda** arm (standard ROS 2 teaching robot) with **MoveIt** (motion planning).

## Everyday workflow (2 terminals)

### Terminal 1 — open the arm in RViz
```bash
source /opt/ros/humble/setup.bash
ros2 launch moveit_resources_panda_moveit_config demo.launch.py
```
You should see the Panda arm. You can also drag the interactive marker in RViz to move it by hand.

### Terminal 2 — run your code
```bash
source /opt/ros/humble/setup.bash
source ~/ros2_ws/install/setup.bash
ros2 run panda_move_demo move_arm
```
This moves the arm: ready → left → right → home.

## Where your code lives
```
~/ros2_ws/src/panda_move_demo/panda_move_demo/move_arm.py
```
Edit joint angles in the `poses` dict, then rebuild:
```bash
cd ~/ros2_ws && colcon build --packages-select panda_move_demo
source ~/ros2_ws/install/setup.bash
```

## Mental model
1. **Launch** starts the simulated arm + MoveIt
2. **Your node** asks MoveIt: “go to these joint angles”
3. MoveIt plans a path and executes it

## Next steps (later)
- Move to XYZ poses (end-effector / Cartesian goals)
- Add Gazebo physics for the same arm
- Swap Panda for UR5 / your real manipulator
