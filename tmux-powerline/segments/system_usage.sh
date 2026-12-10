#!/usr/bin/env bash
# Show total CPU and memory usage on Linux.

run_segment() {
	[ -r /proc/stat ] && [ -r /proc/meminfo ] || return 1

	read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
	local idle_before=$((idle + iowait))
	local total_before=$((user + nice + system + idle + iowait + irq + softirq + steal))

	sleep 0.1

	read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
	local idle_after=$((idle + iowait))
	local total_after=$((user + nice + system + idle + iowait + irq + softirq + steal))
	local total_delta=$((total_after - total_before))
	local idle_delta=$((idle_after - idle_before))
	local cpu=0
	(( total_delta > 0 )) && cpu=$(((100 * (total_delta - idle_delta) + total_delta / 2) / total_delta))

	local mem_total mem_available
	mem_total=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
	mem_available=$(awk '/^MemAvailable:/ { print $2 }' /proc/meminfo)
	[ -n "$mem_total" ] && [ "$mem_total" -gt 0 ] || return 1
	local mem=$(((100 * (mem_total - mem_available) + mem_total / 2) / mem_total))

	printf 'CPU %d%%  MEM %d%%' "$cpu" "$mem"
}
