#!/usr/bin/env bash
# Show total CPU and memory usage on Linux.

run_segment() {
	[ -r /proc/stat ] && [ -r /proc/meminfo ] && [ -r /proc/uptime ] || return 1

	local user nice system idle iowait irq softirq steal uptime
	read -r uptime _ < /proc/uptime
	# /proc/uptime uses centiseconds and is unaffected by wall-clock changes.
	local sample_time=${uptime/./}
	read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
	local idle_now=$((idle + iowait))
	local total_now=$((user + nice + system + idle + iowait + irq + softirq + steal))

	local cache_dir="${TMUX_POWERLINE_DIR_TEMPORARY:-${TMPDIR:-/tmp}/tmux-powerline_${UID}}"
	mkdir -p -- "$cache_dir" || return 1
	local cache_file="$cache_dir/system_usage_cpu" cached_sample
	local cpu=-1 save_sample=1
	local sample_pattern='^([0-9]+) ([0-9]+) ([0-9]+) (-1|[0-9]+)$'
	if [ -r "$cache_file" ] && read -r cached_sample < "$cache_file" &&
		[[ "$cached_sample" =~ $sample_pattern ]]; then
		local previous_time=${BASH_REMATCH[1]} previous_total=${BASH_REMATCH[2]}
		local previous_idle=${BASH_REMATCH[3]} previous_cpu=${BASH_REMATCH[4]}
		local elapsed=$((sample_time - previous_time))
		local total_delta=$((total_now - previous_total))
		local idle_delta=$((idle_now - previous_idle))
		if (( elapsed >= 0 && total_delta >= 0 && idle_delta >= 0 &&
			idle_delta <= total_delta && previous_cpu <= 100 )); then
			if (( elapsed < 100 || total_delta == 0 )); then
				# Multiple clients/redraws share a sample; never shrink it below 1s.
				cpu=$previous_cpu
				save_sample=0
			else
				cpu=$(((100 * (total_delta - idle_delta) + total_delta / 2) / total_delta))
			fi
		fi
	fi

	if (( save_sample )); then
		# Atomic replacement prevents concurrent status bars reading partial data.
		local cache_tmp
		cache_tmp=$(mktemp "$cache_file.XXXXXX") || return 1
		printf '%s %s %s %s\n' "$sample_time" "$total_now" "$idle_now" "$cpu" > "$cache_tmp"
		mv -f -- "$cache_tmp" "$cache_file" || return 1
	fi

	local mem_total mem_available
	mem_total=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
	mem_available=$(awk '/^MemAvailable:/ { print $2 }' /proc/meminfo)
	[ -n "$mem_total" ] && [ "$mem_total" -gt 0 ] || return 1
	local mem=$(((100 * (mem_total - mem_available) + mem_total / 2) / mem_total))

	local cpu_text='--'
	(( cpu >= 0 )) && cpu_text="${cpu}%"
	printf 'CPU %s  MEM %d%%' "$cpu_text" "$mem"
}
