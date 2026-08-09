# Run this AFTER reboot, once Ubuntu username exists.
# Usage (PowerShell, non-admin is fine):
#   powershell -ExecutionPolicy Bypass -File .\continue-after-reboot.ps1

$ErrorActionPreference = "Stop"
$Playground = "C:\Users\Semme\OneDrive\Desktop\ROS2_Playground"

Write-Host "Checking WSL / Ubuntu..."
wsl -l -v

# Ensure Ubuntu-22.04 is present; install if missing
$distros = (wsl -l -q) -replace '\x00','' | ForEach-Object { $_.Trim() } | Where-Object { $_ }
if (-not ($distros | Where-Object { $_ -match 'Ubuntu' })) {
    Write-Host "No Ubuntu found. Installing Ubuntu-22.04..."
    wsl --install -d Ubuntu-22.04
    Write-Host "Open Ubuntu from Start menu, create username/password, then re-run this script."
    exit 0
}

Write-Host "Copying ROS installer into Ubuntu home and running it..."
Write-Host "You will be prompted for your Linux sudo password."

$bash = @'
set -e
cp "/mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground/install-ros2-humble.sh" "$HOME/install-ros2-humble.sh"
chmod +x "$HOME/install-ros2-humble.sh"
bash "$HOME/install-ros2-humble.sh"
'@

wsl -e bash -lc $bash

Write-Host ""
Write-Host "If that completed without errors, ROS 2 Humble + Gazebo are installed."
Write-Host "Test with:  wsl -e bash -lc 'source /opt/ros/humble/setup.bash && ros2 --help'"
