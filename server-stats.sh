#!/bin/bash

# First reading
read cpu user nice system idle iowait irq softirq steal guest < /proc/stat

total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle1=$((idle + iowait))

sleep 1

# Second reading
read cpu user nice system idle iowait irq softirq steal guest < /proc/stat

total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
idle2=$((idle + iowait))

# Differences
total=$((total2 - total1))
idle=$((idle2 - idle1))

# CPU usage %
usage=$((100 * (total - idle) / total))

echo "=== CPU Usage ==="
echo "CPU Usage: $usage%"
echo
echo

top -bn1 | grep "%Cpu(s):" | cut -d ',' -f 4 | awk '{print "Usage: " 100-$1 "%"}'


free -m | grep "Mem:" | awk '{printf "Free Mem: %.1fGi (%.2f%%)\nUsed Mem: %.1fGi (%.2f%%)\n", $4/1024, $4/$2 * 100, $3/1024, $3/$2 * 100}'


memory_total=$(free -m | grep "Mem:" | awk '{print $2}')
memory_usage=$(free -m | grep "Mem:" | awk '{print $3}')
memory_free=$(free -m | grep "Mem:" | awk '{print $4}')

echo "=== Memory Usage ==="
echo "Memory Free: ${memory_free}MB"
echo "Memory Free Percentage: $((100 * memory_free / memory_total))%"
echo "Memory Usage: ${memory_usage}MB"
echo "Memory Usage Percentage: $((100 * memory_usage / memory_total))%"
echo
echo

disk_total=$(df -h / | tail -1 | awk '{print $2}')
disk_used=$(df -h / | tail -1 | awk '{print $3}')
disk_free=$(df -h / | tail -1 | awk '{print $4}')
disk_usage_percentage=$(df -h / | tail -1 | awk '{print $5}' | tr -d '%')

echo "=== Disk Usage ==="
echo "Disk Free: $disk_free"
echo "Disk Free Percentage: $((100 - $disk_usage_percentage))%"
echo "Disk Usage: $disk_used"
echo "Disk Usage Percentage: $disk_usage_percentage%"
echo
echo

cpu_processes=$(ps -eo pid,user,comm,%cpu --sort=-%cpu | head -n 6 | tail -n 5)
echo "Top 5 CPU-consuming processes:"
echo "$cpu_processes"
echo
echo

mem_processes=$(ps -eo pid,user,comm,%mem --sort=-%mem | head -n 6 | tail -n 5)
echo "Top 5 Memory-consuming processes:"
echo "$mem_processes"
echo
echo