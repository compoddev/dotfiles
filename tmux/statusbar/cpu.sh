#!/usr/bin/env bash
# Fast, nonblocking macOS CPU indicator; tolerate unavailable process metrics.
export LC_ALL=en_US.UTF-8
cores=$(sysctl -n hw.logicalcpu 2>/dev/null) || exit 0
[[ "$cores" =~ ^[1-9][0-9]*$ ]] || exit 0
ps -A -o %cpu= 2>/dev/null | awk -v cores="$cores" '{sum += $1} END {printf " %.0f%%\n", sum / cores}'
