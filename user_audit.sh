#!/bin/bash

# Add header to the output file
echo "=== USER AUDIT REPORT ===" >> user_audit.txt
echo "Generated on: $(date)" >> user_audit.txt
echo "Users with UID ≥ 1000:" >> user_audit.txt
echo "========================" >> user_audit.txt
echo "" >> user_audit.txt

# Get users with UID ≥ 1000 and process each one
getent passwd | awk -F: '$3 >= 1000 {print $1, $3, $6, $7}' | while read username uid home_dir shell; do
    echo "Username: $username" >> user_audit.txt
    echo "UID: $uid" >> user_audit.txt
    echo "Home Directory: $home_dir" >> user_audit.txt
    echo "Default Shell: $shell" >> user_audit.txt
    
    # Check if home directory exists and is accessible
    if [ -d "$home_dir" ]; then
        echo "Home Directory Status: EXISTS" >> user_audit.txt
        
        # Check if directory is accessible (readable)
        if [ -r "$home_dir" ]; then
            echo "Accessibility: READABLE" >> user_audit.txt
        else
            echo "Accessibility: NOT READABLE" >> user_audit.txt
        fi
        
        # Check if directory is writable
        if [ -w "$home_dir" ]; then
            echo "Writability: WRITABLE" >> user_audit.txt
        else
            echo "Writability: NOT WRITABLE" >> user_audit.txt
        fi
        
        # Check if directory is executable (can be entered)
        if [ -x "$home_dir" ]; then
            echo "Executability: EXECUTABLE" >> user_audit.txt
        else
            echo "Executability: NOT EXECUTABLE" >> user_audit.txt
        fi
        
    else
        echo "Home Directory Status: DOES NOT EXIST" >> user_audit.txt
        echo "Accessibility: N/A" >> user_audit.txt
    fi
    
    echo "----------------------------------------" >> user_audit.txt
    echo "" >> user_audit.txt
done
