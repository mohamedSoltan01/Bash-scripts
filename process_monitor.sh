#!/bin/bash

# Process Monitor Script
# Monitors a given process and logs warnings when it's not running

# Check if process name is provided as argument
if [ $# -eq 0 ]; then
    echo "Usage: $0 <process_name>"
    echo "Example: $0 nginx"
    echo "Example: $0 apache2"
    exit 1
fi

PROCESS_NAME="$1"
LOG_FILE="monitor.log"

# Function to log messages with timestamp
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Function to send desktop notification (Linux only)
send_notification() {
    local message="$1"
    
    # Check if we're on Linux with notify-send available
    if command -v notify-send >/dev/null 2>&1; then
        notify-send "Process Monitor" "$message"
    fi
}

# Initialize log file with header
echo "=== PROCESS MONITOR LOG ===" > "$LOG_FILE"
echo "Monitoring process: $PROCESS_NAME" >> "$LOG_FILE"
echo "Started monitoring at: $(date)" >> "$LOG_FILE"
echo "=================================" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

echo "Starting process monitor for: $PROCESS_NAME"
echo "Log file: $LOG_FILE"
echo "Press Ctrl+C to stop monitoring"
echo ""

# Main monitoring loop
while true; do
    # Check if process is running
    if pgrep -x "$PROCESS_NAME" >/dev/null 2>&1; then
        # Process is running
        log_message "INFO: $PROCESS_NAME is running"
    else
        # Process is not running - log warning
        warning_msg="WARNING: $PROCESS_NAME is not running!"
        log_message "$warning_msg"
        
        # Send desktop notification
        send_notification "$warning_msg"
        
        # Also display on terminal
        echo "$(date '+%H:%M:%S') - $warning_msg"
    fi
    
    # Wait 10 seconds before next check
    sleep 10
done 