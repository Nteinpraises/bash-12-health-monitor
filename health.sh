#!bin/bash/

df -P / awk 'NR==2{print $5}'

echo "Memory usage:"
free -b | awk '/^Mem:/ {printf "%.0f%%\n", $3 / $2 * 100}'

echo "System load:"
awk '{print $1}' /proc/loadavg

echo "Available processors:"
nproc
