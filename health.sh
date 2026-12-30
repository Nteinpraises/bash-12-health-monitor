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

printf 'System health: %s (%s)\n' "$(hostname)" "$(date '+%F %R')"

# for checking disk usage
if (( disk > DISK_LIMIT )); then
    log_check "WARN" "Disk $disk%" " (limit $DISK_LIMIT%)"
else
    log_check "OK" "Disk $disk%"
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



exit "$warning"




