# Bash Day 12: System Health Monitor

A Bash script that monitors the health of a Linux system,
displays warnings and saves the results to a log file.

## Features

- Checks disk usage, memory usage and system load.
- Supports configurable warning limits.
- Displays OK or WARN for each check.
- Saves timestamped results to a log file.
- Supports quiet mode.
- Can run automatically every 15 minutes using cron.

## Installation

Make the script executable and create a symbolic link:

```bash
chmod +x health.sh
mkdir -p ~/.local/bin
ln -s "$(realpath health.sh)" ~/.local/bin/health
```

Add the directory to PATH if it is not already configured:

```bash
grep -q 'local/bin' ~/.bashrc || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## Examples

Display system health:

```bash
health
```

Test a memory warning:

```bash
MEM_LIMIT=1 health
```

Enable quiet mode:

```bash
health --quiet
```

## Logging

Each check is recorded with a timestamp and an OK or WARN
level in `~/logs/health.log`.

## Cron Schedule

Open the crontab using `crontab -e` and add:

```cron
*/15 * * * * /home/praises/.local/bin/health --quiet
```

This schedules the monitor to run every 15 minutes.
Adjust the path when installing on another computer.

## Exit Codes

- `0`: All health checks are OK.
- `1`: At least one health warning.
- `2`: Invalid arguments or warning limits.

## Testing

```bash
bash -n health.sh
shellcheck health.sh
MEM_LIMIT=1 health --quiet
echo $?
tail -3 ~/logs/health.log
crontab -l
```

## Author

Ntein Praises Ankinimbom
