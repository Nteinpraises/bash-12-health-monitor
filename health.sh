#!/bin/bash
set -euo pipefail

export LC_ALL=C

disk=$(df -P / | awk 'NR==2 {sub(/%$/, "", $5); print $5}')
memory=$(free -b | awk '/^Mem:/ {printf "%.0f", $3 / $2 * 100}')
load=$(awk '{print $1}' /proc/loadavg)
cores=$(nproc)

printf 'Disk usage: %s%%\n' "$disk"
printf 'Memory usage: %s%%\n' "$memory"
printf 'System load: %s\n' "$load"
printf 'Available processors: %s\n' "$cores"
