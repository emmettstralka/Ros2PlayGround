#!/usr/bin/env bash
set -euo pipefail
cd "/mnt/c/Users/Semme/OneDrive/Desktop/ROS2_Playground"

export GIT_AUTHOR_NAME="stremme1"
export GIT_AUTHOR_EMAIL="stremme1@users.noreply.github.com"
export GIT_COMMITTER_NAME="stremme1"
export GIT_COMMITTER_EMAIL="stremme1@users.noreply.github.com"
export GIT_EDITOR=true

git add -A
git commit -m "Initial commit of ROS 2 playground."
git branch -M main
git remote remove origin 2>/dev/null || true
git remote add origin https://github.com/stremme1/Ros2PlayGround.git

git status -sb
git log -1 --oneline
git remote -v
