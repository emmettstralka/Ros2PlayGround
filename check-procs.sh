#!/usr/bin/env bash
ps -ef | grep -E 'ign|rviz|ros2|parameter_bridge|gz sim' | grep -v grep
echo ----
tail -50 /mnt/wslg/stderr.log 2>/dev/null || true
echo ----WESTON----
tail -40 /mnt/wslg/weston.log 2>/dev/null || true
