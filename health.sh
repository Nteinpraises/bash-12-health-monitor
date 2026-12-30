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

log_check() {
    local level="$1"
    local message="$2"
    local detail="${3:-}"

    printf '%s [%s] %s%s\n' "$(date '+%F %T')" "$level" "$message" "$detail" >> "$LOG_FILE"

    if [[ "$quiet" == false ]]; then
        printf ' %s %s%s\n' "$message" "$level" "$detail"
    fi

    if [[ "$level" == "WARN" ]]; then
        warning=1
    fi
}

validate_limit "DISK_LIMIT" "$DISK_LIMIT"
validate_limit "MEM_LIMIT" "$MEM_LIMIT"

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/health.log"

mkdir -p "$LOG_DIR"

warning=0
quiet=false

if [[ "$#" -eq 1 && "${1:-}" == "--quiet" ]]; then
    quiet=true
elif (( $# != 0 )); then
    printf 'Usage: %s [--quiet]\n' "$0" >&2
    exit 2
fi

disk=$(df -P / | awk 'NR==2 {sub(/%$/, "", $5); print $5}')
memory=$(free -b | awk '/^Mem:/ {printf "%.0f", $3 / $2 * 100}')
load=$(awk '{print $1}' /proc/loadavg)
cores=$(nproc)

if [[ "$quiet" == false ]]; then
    printf 'System health: %s (%s)\n' "$(hostname)" "$(date '+%F %R')"
fi


# for checking disk usage
if (( disk > DISK_LIMIT )); then
    log_check "WARN" "Disk $disk%" " (limit $DISK_LIMIT%)"
else
    log_check "OK" "Disk $disk%"
fi

# for checking memory usage
if (( memory > MEM_LIMIT )); then
    log_check "WARN" "Memory $memory%" " (limit $MEM_LIMIT%)"
else
    log_check "OK" "Memory $memory%"
fi

# for checking system load
if awk -v l="$load" -v n="$cores" 'BEGIN { exit !(l / n > 1.0) }'; then
    log_check "WARN" "Load $load on $cores cores" " (limit 1.0 per core)"
else
    log_check "OK" "Load $load on $cores cores"
fi

exit "$warning"
