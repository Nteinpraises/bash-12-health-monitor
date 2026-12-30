#!/bin/bash
set -euo pipefail

export LC_ALL=C
DISK_LIMIT="${DISK_LIMIT:-85}"
MEM_LIMIT="${MEM_LIMIT:-80}"

validate_limit() {
    local name="$1"
    local value="$2"

    if [[ ! "$value" =~ ^(0|[1-9][0-9]?|100)$ ]]; then
        printf 'Error: %s must be a whole number between 0 and 100.\n' "$name" >&2
        exit 2
    fi
}

validate_limit "DISK_LIMIT" "$DISK_LIMIT"
validate_limit "MEM_LIMIT" "$MEM_LIMIT"

disk=$(df -P / | awk 'NR==2 {sub(/%$/, "", $5); print $5}')
memory=$(free -b | awk '/^Mem:/ {printf "%.0f", $3 / $2 * 100}')
load=$(awk '{print $1}' /proc/loadavg)
cores=$(nproc)

printf 'System health: %s (%s)\n' "$(hostname)" "$(date '+%F %R')"

# for checking disk usage
if (( disk > DISK_LIMIT )); then
    printf ' Disk     %s%%   WARN (limit %s%%)\n' "$disk" "$DISK_LIMIT"
else
    printf ' Disk     %s%%   OK\n' "$disk"
fi

# for Checking memory usage
if (( memory > MEM_LIMIT )); then
    printf ' Memory   %s%%   WARN (limit %s%%)\n' "$memory" "$MEM_LIMIT"
else
    printf ' Memory   %s%%   OK\n' "$memory"
fi
          #sytemload verify
if awk -v l="$load" -v n="$cores" 'BEGIN { exit !(l / n > 1.0) }'; then
    printf ' Load     %s on %s cores   WARN (limit 1.0 per core)\n' "$load" "$cores"
else
    printf ' Load     %s on %s cores   OK\n' "$load" "$cores"
fi
