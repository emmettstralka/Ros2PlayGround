#!/usr/bin/env bash
# Install ROS 2 Humble Desktop + Gazebo (Fortress via ros_gz) inside Ubuntu 22.04 WSL
set -euo pipefail

LOG="${HOME}/ros2-install.log"
exec > >(tee -a "$LOG") 2>&1

echo "=== ROS 2 Humble + Gazebo setup $(date) ==="

# Locale (required by ROS)
sudo apt-get update
sudo apt-get install -y locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8

# Universe + ROS apt repo
sudo apt-get install -y software-properties-common curl gnupg lsb-release
sudo add-apt-repository -y universe

sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
  -o /usr/share/keyrings/ros-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" \
  | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null

sudo apt-get update
sudo apt-get upgrade -y

echo "=== Installing ROS 2 Humble Desktop (this takes a while) ==="
sudo apt-get install -y ros-humble-desktop

echo "=== Installing Gazebo / ros_gz packages ==="
sudo apt-get install -y \
  ros-humble-ros-gz \
  ros-humble-gazebo-ros-pkgs \
  python3-colcon-common-extensions \
  python3-rosdep \
  python3-argcomplete \
  python3-vcstool \
  build-essential \
  git

# rosdep
if [ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]; then
  sudo rosdep init
fi
rosdep update

# Shell setup
BASHRC="${HOME}/.bashrc"
MARKER="# >>> ROS 2 Humble >>>"
if ! grep -q "$MARKER" "$BASHRC"; then
  cat >> "$BASHRC" <<'EOF'

# >>> ROS 2 Humble >>>
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=0
# <<< ROS 2 Humble <<<
EOF
fi

# Workspace
mkdir -p "${HOME}/ros2_ws/src"
cd "${HOME}/ros2_ws"
source /opt/ros/humble/setup.bash
colcon build || true

# Verify
source /opt/ros/humble/setup.bash
echo "=== Verification ==="
echo "ROS_DISTRO=${ROS_DISTRO:-unset}"
which ros2
ros2 --help >/dev/null && echo "ros2 CLI: OK"
dpkg -l | grep -E 'ros-humble-desktop|ros-humble-ros-gz|ros-humble-gazebo' | head -20

echo "=== DONE ==="
echo "Open a new WSL terminal, then try:"
echo "  ros2 run demo_nodes_cpp talker"
echo "  ros2 run demo_nodes_py listener"
echo "Workspace: ~/ros2_ws"
