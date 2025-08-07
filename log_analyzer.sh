#!/bin/bash



# Check if log file path is provided as argument
if [ $# -eq 0 ]; then
    echo "Usage: $0 <log_file_path>"
    echo "Example: $0 /var/log/syslog"
    echo "Example: $0 /var/log/auth.log"
    exit 1
fi

LOG_FILE="$1"
SUMMARY_FILE="log_summary.txt"

# Check if log file exists and is readable
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file '$LOG_FILE' does not exist or is not accessible."
    exit 1
fi

if [ ! -r "$LOG_FILE" ]; then
    echo "Error: Log file '$LOG_FILE' is not readable."
    exit 1
fi

echo "Starting log analysis for: $LOG_FILE"
echo "Summary will be saved to: $SUMMARY_FILE"
echo ""

# Initialize summary file
echo "=== LOG ANALYSIS SUMMARY ===" > "$SUMMARY_FILE"
echo "Analyzed file: $LOG_FILE" >> "$SUMMARY_FILE"
echo "Analysis date: $(date)" >> "$SUMMARY_FILE"
echo "=============================" >> "$SUMMARY_FILE"
echo "" >> "$SUMMARY_FILE"

# Function to extract and count unique IP addresses
analyze_ip_addresses() {
    echo "Extracting IP addresses..."
    
    # Extract all IP addresses (IPv4) from the log file
    # Pattern matches: 1-3 digits, dot, 1-3 digits, dot, 1-3 digits, dot, 1-3 digits
    grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' "$LOG_FILE" | sort | uniq -c | sort -nr > temp_ip_counts.txt
    
    # Get total unique IPs
    total_unique_ips=$(wc -l < temp_ip_counts.txt)
    
    echo "Total unique IP addresses found: $total_unique_ips" >> "$SUMMARY_FILE"
    echo "" >> "$SUMMARY_FILE"
    
    # Get top 5 most frequent IPs
    echo "=== TOP 5 MOST FREQUENT IP ADDRESSES ===" >> "$SUMMARY_FILE"
    head -5 temp_ip_counts.txt | while read count ip; do
        echo "IP: $ip - Count: $count" >> "$SUMMARY_FILE"
    done
    echo "" >> "$SUMMARY_FILE"
    
    # Display top 5 in terminal
    echo "Top 5 most frequent IP addresses:"
    head -5 temp_ip_counts.txt | while read count ip; do
        echo "  $ip - $count occurrences"
    done
    echo ""
}

# Function to detect failed SSH login attempts
detect_ssh_failures() {
    echo "Detecting failed SSH login attempts..."
    
    # Look for common SSH failure patterns
    # This covers various SSH failure messages across different systems
    ssh_failures=$(grep -i "sshd.*failed\|sshd.*invalid\|sshd.*authentication failure\|sshd.*connection closed\|sshd.*disconnected" "$LOG_FILE" 2>/dev/null | wc -l)
    
    echo "Total SSH failures detected: $ssh_failures" >> "$SUMMARY_FILE"
    echo "" >> "$SUMMARY_FILE"
    
    if [ $ssh_failures -gt 0 ]; then
        echo "=== FAILED SSH LOGIN ATTEMPTS (Last 10) ===" >> "$SUMMARY_FILE"
        
        # Extract timestamps and details of SSH failures
        grep -i "sshd.*failed\|sshd.*invalid\|sshd.*authentication failure\|sshd.*connection closed\|sshd.*disconnected" "$LOG_FILE" 2>/dev/null | \
        tail -10 | while read line; do
            # Extract timestamp (assuming standard log format)
            timestamp=$(echo "$line" | grep -oE '^[A-Za-z]{3}\s+[0-9]{1,2}\s+[0-9]{2}:[0-9]{2}:[0-9]{2}' || echo "$line" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}[T\s][0-9]{2}:[0-9]{2}:[0-9]{2}' || echo "No timestamp found")
            echo "Timestamp: $timestamp - $line" >> "$SUMMARY_FILE"
        done
        
        echo "" >> "$SUMMARY_FILE"
        
        # Display in terminal
        echo "Failed SSH login attempts (last 10):"
        grep -i "sshd.*failed\|sshd.*invalid\|sshd.*authentication failure\|sshd.*connection closed\|sshd.*disconnected" "$LOG_FILE" 2>/dev/null | \
        tail -10 | while read line; do
            timestamp=$(echo "$line" | grep -oE '^[A-Za-z]{3}\s+[0-9]{1,2}\s+[0-9]{2}:[0-9]{2}:[0-9]{2}' || echo "$line" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}[T\s][0-9]{2}:[0-9]{2}:[0-9]{2}' || echo "No timestamp found")
            echo "  $timestamp - $line"
        done
    else
        echo "No SSH failures detected." >> "$SUMMARY_FILE"
        echo "No SSH failures detected."
    fi
    echo ""
}



# Main execution
echo "=== LOG ANALYSIS STARTED ===" >> "$SUMMARY_FILE"

# Run analysis functions
analyze_ip_addresses
detect_ssh_failures

# Clean up temporary files
rm -f temp_ip_counts.txt

echo "=== ANALYSIS COMPLETE ===" >> "$SUMMARY_FILE"
echo "Analysis completed successfully!"
echo "Summary saved to: $SUMMARY_FILE" 