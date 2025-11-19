#!/bin/bash

# ======================================================
# Combined Daily User Log Archiver & System Reporter
# Includes:
# - Timestamped logging
# - Log display on screen
# - Archiving logs older than 7 days
# - Weekly compression on Sundays
# - Email sending of the daily log
# - Monthly summary tracking
# Author: Aman Barnwal
# ======================================================

# === Absolute paths (works with .bashrc + cron) ===
USER_HOME="/home/$USER"
LOG_DIR="$USER_HOME/daily_logs"
ARCHIVE_DIR="$LOG_DIR/archive"
MONTHLY_SUMMARY="$LOG_DIR/monthly_summary.txt"

# === Ensure necessary directories exist ===
mkdir -p "$LOG_DIR" "$ARCHIVE_DIR"

# === Create a timestamped log file ===
NOW=$(date +'%Y-%m-%d_%H-%M-%S')
LOG_FILE="$LOG_DIR/log_$NOW.txt"

{
echo "=================================================="
echo "           Daily User Log Archiver"
echo "=================================================="
echo "User: $USER"
echo "Date: $(date)"
echo "--------------------------------------------------"
echo "System Uptime:"
uptime -p
echo "--------------------------------------------------"
echo "Top 5 CPU-consuming processes:"
ps -eo pid,comm,%mem,%cpu --sort=-%cpu | head -n 6
echo "--------------------------------------------------"
echo "Disk Usage:"
df -h
echo "--------------------------------------------------"
echo "Logs currently in: $LOG_DIR"
ls -lh "$LOG_DIR"
echo "=================================================="
} >> "$LOG_FILE"

# === Display today's log on screen ===
cat "$LOG_FILE"

# === Archive logs older than 7 days ===
find "$LOG_DIR" -maxdepth 1 -name "log_*.txt" -mtime +7 -exec mv {} "$ARCHIVE_DIR" \;

# === Weekly compression ONLY on Sundays ===
DAY_OF_WEEK=$(date +%u)   # Sunday = 7
if [ "$DAY_OF_WEEK" -eq 7 ]; then
    if compgen -G "$ARCHIVE_DIR/*.txt" > /dev/null; then
        TAR_NAME="$ARCHIVE_DIR/weekly_archive_$(date +'%Y-%m-%d').tar.gz"
        tar -czf "$TAR_NAME" -C "$ARCHIVE_DIR" . --remove-files
        echo "Weekly archived logs compressed: $TAR_NAME"
    fi
fi

# === Update monthly summary ===
echo "[$(date)] Log created: $LOG_FILE" >> "$MONTHLY_SUMMARY"

# === Email today's log (if mailutils installed) ===
if command -v mail >/dev/null 2>&1; then
    mail -s "Daily Log Report - $(date +'%Y-%m-%d')" "$USER" < "$LOG_FILE"
else
    echo "[WARNING] mail command not found. Install with: sudo apt install mailutils"
fi

exit 0
