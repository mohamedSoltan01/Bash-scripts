#!/bin/bash


# Configurable variables
ALERT_THRESHOLD=80  
EMAIL_ALERTS=false  
EMAIL_RECIPIENT="admin@example.com" 

# Function to display usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo "Options:"
    echo "  -t, --threshold PERCENT    Set alert threshold (default: 80)"
    echo "  -e, --email                Enable email alerts"
    echo "  -r, --recipient EMAIL      Set email recipient"
    echo "  -h, --help                 Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                          # Use default 80% threshold"
    echo "  $0 -t 90                   # Set threshold to 90%"
    echo "  $0 -t 75 -e -r admin@company.com  # 75% threshold with email alerts"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -t|--threshold)
            ALERT_THRESHOLD="$2"
            shift 2
            ;;
        -e|--email)
            EMAIL_ALERTS=true
            shift
            ;;
        -r|--recipient)
            EMAIL_RECIPIENT="$2"
            shift 2
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Validate threshold
if ! [[ "$ALERT_THRESHOLD" =~ ^[0-9]+$ ]] || [ "$ALERT_THRESHOLD" -lt 1 ] || [ "$ALERT_THRESHOLD" -gt 100 ]; then
    echo "Error: Threshold must be a number between 1 and 100"
    exit 1
fi

# Generate report filename with date
REPORT_FILE="disk_report_$(date +%Y%m%d_%H%M%S).log"

# Function to log messages
log_message() {
    local message="$1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $message" >> "$REPORT_FILE"
}

# Function to send email alert (mocked if mail not configured)
send_email_alert() {
    local subject="$1"
    local message="$2"
    
    if [ "$EMAIL_ALERTS" = true ]; then
        if command -v mail >/dev/null 2>&1; then
            echo "$message" | mail -s "$subject" "$EMAIL_RECIPIENT"
            log_message "Email alert sent to $EMAIL_RECIPIENT"
        else
            log_message "WARNING: Email alerts enabled but 'mail' command not found. Alert not sent."
            log_message "Mock email alert - Subject: $subject"
            log_message "Mock email alert - Recipient: $EMAIL_RECIPIENT"
            log_message "Mock email alert - Message: $message"
        fi
    fi
}

# Initialize report file
echo "=== DISK USAGE MONITOR REPORT ===" > "$REPORT_FILE"
echo "Generated on: $(date)" >> "$REPORT_FILE"
echo "Alert threshold: ${ALERT_THRESHOLD}%" >> "$REPORT_FILE"
echo "Email alerts: $EMAIL_ALERTS" >> "$REPORT_FILE"
if [ "$EMAIL_ALERTS" = true ]; then
    echo "Email recipient: $EMAIL_RECIPIENT" >> "$REPORT_FILE"
fi
echo "=================================" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "Starting disk usage monitoring..."
echo "Alert threshold: ${ALERT_THRESHOLD}%"
echo "Report will be saved to: $REPORT_FILE"
echo ""

# Check disk usage for all mounted file systems
log_message "=== DISK USAGE ANALYSIS ==="

# Initialize counters
exceeding_count=0
total_count=0

# Get disk usage information using df command
while IFS= read -r line; do
    # Parse the line
    filesystem=$(echo "$line" | awk '{print $1}')
    size=$(echo "$line" | awk '{print $2}')
    used=$(echo "$line" | awk '{print $3}')
    avail=$(echo "$line" | awk '{print $4}')
    pct_used=$(echo "$line" | awk '{print $5}')
    mountpoint=$(echo "$line" | awk '{print $6}')
    
    # Extract percentage (remove % sign)
    usage_pct=$(echo "$pct_used" | sed 's/%//')
    
    # Increment total count
    ((total_count++))
    
    # Log the disk information
    log_message "Filesystem: $filesystem"
    log_message "  Mount point: $mountpoint"
    log_message "  Total size: $size"
    log_message "  Used: $used"
    log_message "  Available: $avail"
    log_message "  Usage: $pct_used"
    
    # Check if usage exceeds threshold
    if [ "$usage_pct" -ge "$ALERT_THRESHOLD" ]; then
        warning_msg="WARNING: Disk usage on $mountpoint ($filesystem) is ${pct_used} - exceeds ${ALERT_THRESHOLD}% threshold!"
        log_message "$warning_msg"
        
        # Increment exceeding count
        ((exceeding_count++))
        
        # Send email alert
        email_subject="Disk Usage Alert - $mountpoint"
        email_body="Disk usage on $mountpoint ($filesystem) has reached ${pct_used} which exceeds the ${ALERT_THRESHOLD}% threshold. Please take action to free up space."
        send_email_alert "$email_subject" "$email_body"
        
        # Display warning in terminal
        echo "⚠️  $warning_msg"
    else
        log_message "  Status: OK (below ${ALERT_THRESHOLD}% threshold)"
    fi
    
    log_message "----------------------------------------"
done < <(df -h -P | grep -vE '^Filesystem|^tmpfs|^devtmpfs')

# Generate summary statistics
log_message ""
log_message "=== SUMMARY STATISTICS ==="

# Use the counters we tracked
log_message "Total filesystems monitored: $total_count"
log_message "Filesystems exceeding ${ALERT_THRESHOLD}% threshold: $exceeding_count"

# Find filesystem with highest usage
highest_usage=$(df -h -P | grep -vE '^Filesystem|^tmpfs|^devtmpfs' | awk '{gsub(/%/,"",$5); print $5, $6}' | sort -nr | head -1)
if [ -n "$highest_usage" ]; then
    usage_pct=$(echo "$highest_usage" | awk '{print $1}')
    mount_point=$(echo "$highest_usage" | awk '{print $2}')
    log_message "Highest usage: ${usage_pct}% on $mount_point"
fi

log_message ""
log_message "=== MONITORING COMPLETE ==="

echo ""
echo "Disk monitoring completed!"
echo "Report saved to: $REPORT_FILE"
echo "Filesystems exceeding threshold: $exceeding_count" 