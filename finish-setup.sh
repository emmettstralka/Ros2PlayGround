#!/usr/bin/env bash
set +u
set -eo pipefail

. /opt/ros/humble/setup.bash
echo "ROS_DISTRO=${ROS_DISTRO:-unset}"
echo "ros2=$(command -v ros2)"

grep -q "ROS 2 Humble" /root/.bashrc 2>/dev/null || cat >> /root/.bashrc <<'EOF'

# >>> ROS 2 Humble >>>
set +u
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=0
# <<< ROS 2 Humble <<<
EOF

cat > /etc/profile.d/ros2-humble.sh <<'EOF'
if [ -f /opt/ros/humble/setup.bash ]; then
  set +u
  . /opt/ros/humble/setup.bash
fi
export ROS_DOMAIN_ID=0
EOF

mkdir -p /root/ros2_ws/src
cd /root/ros2_ws
colcon build
echo "COLCON_EXIT=$?"

# Smoke test talker
pkill -f demo_nodes_cpp/talker 2>/dev/null || true
timeout 10 ros2 run demo_nodes_cpp talker > /tmp/talker.out 2>&1 &
TPID=$!
sleep 5
timeout 5 ros2 topic list || true
echo "---- talker ----"
head -30 /tmp/talker.out || true
kill "$TPID" 2>/dev/null || true
wait "$TPID" 2>/dev/null || true
echo DONE_SETUP
