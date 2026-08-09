#!/usr/bin/env bash
# Install ROS 2 Humble Desktop + Gazebo inside Ubuntu 22.04 WSL (runs as root)
set -euo pipefail

LOG="/root/ros2-install.log"
exec > >(tee -a "$LOG") 2>&1

echo "=== ROS 2 Humble + Gazebo setup $(date) ==="

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y locales curl gnupg lsb-release software-properties-common
locale-gen en_US en_US.UTF-8
update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8

add-apt-repository -y universe

curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
  -o /usr/share/keyrings/ros-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo "$UBUNTU_CODENAME") main" \
  > /etc/apt/sources.list.d/ros2.list

apt-get update
apt-get upgrade -y

echo "=== Installing ROS 2 Humble Desktop (long step) ==="
apt-get install -y ros-humble-desktop

echo "=== Installing Gazebo / ros_gz + build tools ==="
apt-get install -y \
  ros-humble-ros-gz \
  ros-humble-gazebo-ros-pkgs \
  python3-colcon-common-extensions \
  python3-rosdep \
  python3-argcomplete \
  python3-vcstool \
  build-essential \
  git

if [ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]; then
  rosdep init
fi
rosdep update || true

# Shell setup for root (and we'll copy for user later)
if ! grep -q "ROS 2 Humble" /root/.bashrc; then
  cat >> /root/.bashrc <<'EOF'

# >>> ROS 2 Humble >>>
source /opt/ros/humble/setup.bash
export ROS_DOMAIN_ID=0
# <<< ROS 2 Humble <<<
EOF
fi

# Also drop a system-wide profile snippet
cat > /etc/profile.d/ros2-humble.sh <<'EOF'
# shellcheck disable=SC1091
if [ -f /opt/ros/humble/setup.bash ]; then
  # shellcheck source=/dev/null
  . /opt/ros/humble/setup.bash
fi
export ROS_DOMAIN_ID=0
EOF

mkdir -p /root/ros2_ws/src
# shellcheck source=/dev/null
source /opt/ros/humble/setup.bash
cd /root/ros2_ws
colcon build || true

echo "=== Verification ==="
echo "ROS_DISTRO=${ROS_DISTRO:-unset}"
command -v ros2
ros2 --help >/dev/null && echo "ros2 CLI: OK"
dpkg -l 'ros-humble-desktop' 'ros-humble-ros-gz*' 'ros-humble-gazebo*' 2>/dev/null | grep '^ii' | head -30 || true

echo "=== DONE $(date) ==="
