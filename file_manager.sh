#!/bin/bash

# File Manager Script
# A comprehensive file management system with menu-driven interface

# Initialize current directory
CURRENT_DIR=$(pwd)

# Function to display the main menu
show_menu() {
    clear
    echo "=========================================="
    echo "           FILE MANAGER MENU"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    echo "1. List files in current directory"
    echo "2. Copy file"
    echo "3. Move file"
    echo "4. Delete file"
    echo "5. Change directory"
    echo "6. Show current directory info"
    echo "7. Exit"
    echo "=========================================="
    echo -n "Please select an option (1-7): "
}

# Function to list files in current directory
list_files() {
    clear
    echo "=========================================="
    echo "           FILES IN DIRECTORY"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    
    if [ -z "$(ls -A "$CURRENT_DIR" 2>/dev/null)" ]; then
        echo "Directory is empty."
    else
        echo "Files and Directories:"
        echo "------------------------------------------"
        # List files with details
        ls -la "$CURRENT_DIR" | grep -v "^total"
    fi
    
    echo ""
    echo "Press Enter to continue..."
    read -r
}

# Function to copy file
copy_file() {
    clear
    echo "=========================================="
    echo "              COPY FILE"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    
    # Show available files
    echo "Available files in current directory:"
    echo "------------------------------------------"
    if [ -z "$(ls -A "$CURRENT_DIR" 2>/dev/null)" ]; then
        echo "No files in current directory."
        echo ""
        echo "Press Enter to continue..."
        read -r
        return
    fi
    
    ls -1 "$CURRENT_DIR" | nl
    
    echo ""
    echo -n "Enter source file name (or full path): "
    read -r source_file
    
    if [ -z "$source_file" ]; then
        echo "No file specified. Press Enter to continue..."
        read -r
        return
    fi
    
    # Handle relative paths
    if [[ "$source_file" != /* ]]; then
        source_file="$CURRENT_DIR/$source_file"
    fi
    
    if [ ! -f "$source_file" ]; then
        echo "Error: File '$source_file' does not exist or is not a file."
        echo "Press Enter to continue..."
        read -r
        return
    fi
    
    echo -n "Enter destination path (or just filename for current directory): "
    read -r dest_path
    
    if [ -z "$dest_path" ]; then
        echo "No destination specified. Press Enter to continue..."
        read -r
        return
    fi
    
    # Handle relative destination paths
    if [[ "$dest_path" != /* ]]; then
        dest_path="$CURRENT_DIR/$dest_path"
    fi
    
    # Check if destination is a directory
    if [ -d "$dest_path" ]; then
        dest_path="$dest_path/$(basename "$source_file")"
    fi
    
    # Confirm copy operation
    echo ""
    echo "About to copy:"
    echo "  From: $source_file"
    echo "  To:   $dest_path"
    echo -n "Proceed? (y/N): "
    read -r confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        if cp "$source_file" "$dest_path" 2>/dev/null; then
            echo "File copied successfully!"
        else
            echo "Error: Failed to copy file."
        fi
    else
        echo "Copy operation cancelled."
    fi
    
    echo "Press Enter to continue..."
    read -r
}

# Function to move file
move_file() {
    clear
    echo "=========================================="
    echo "              MOVE FILE"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    
    # Show available files
    echo "Available files in current directory:"
    echo "------------------------------------------"
    if [ -z "$(ls -A "$CURRENT_DIR" 2>/dev/null)" ]; then
        echo "No files in current directory."
        echo ""
        echo "Press Enter to continue..."
        read -r
        return
    fi
    
    ls -1 "$CURRENT_DIR" | nl
    
    echo ""
    echo -n "Enter source file name (or full path): "
    read -r source_file
    
    if [ -z "$source_file" ]; then
        echo "No file specified. Press Enter to continue..."
        read -r
        return
    fi
    
    # Handle relative paths
    if [[ "$source_file" != /* ]]; then
        source_file="$CURRENT_DIR/$source_file"
    fi
    
    if [ ! -f "$source_file" ]; then
        echo "Error: File '$source_file' does not exist or is not a file."
        echo "Press Enter to continue..."
        read -r
        return
    fi
    
    echo -n "Enter destination path (or just filename for current directory): "
    read -r dest_path
    
    if [ -z "$dest_path" ]; then
        echo "No destination specified. Press Enter to continue..."
        read -r
        return
    fi
    
    # Handle relative destination paths
    if [[ "$dest_path" != /* ]]; then
        dest_path="$CURRENT_DIR/$dest_path"
    fi
    
    # Check if destination is a directory
    if [ -d "$dest_path" ]; then
        dest_path="$dest_path/$(basename "$source_file")"
    fi
    
    # Confirm move operation
    echo ""
    echo "About to move:"
    echo "  From: $source_file"
    echo "  To:   $dest_path"
    echo -n "Proceed? (y/N): "
    read -r confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        if mv "$source_file" "$dest_path" 2>/dev/null; then
            echo "File moved successfully!"
        else
            echo "Error: Failed to move file."
        fi
    else
        echo "Move operation cancelled."
    fi
    
    echo "Press Enter to continue..."
    read -r
}

# Function to delete file
delete_file() {
    clear
    echo "=========================================="
    echo "             DELETE FILE"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    
    # Show available files
    echo "Available files in current directory:"
    echo "------------------------------------------"
    if [ -z "$(ls -A "$CURRENT_DIR" 2>/dev/null)" ]; then
        echo "No files in current directory."
        echo ""
        echo "Press Enter to continue..."
        read -r
        return
    fi
    
    ls -1 "$CURRENT_DIR" | nl
    
    echo ""
    echo -n "Enter file name to delete (or full path): "
    read -r file_to_delete
    
    if [ -z "$file_to_delete" ]; then
        echo "No file specified. Press Enter to continue..."
        read -r
        return
    fi
    
    # Handle relative paths
    if [[ "$file_to_delete" != /* ]]; then
        file_to_delete="$CURRENT_DIR/$file_to_delete"
    fi
    
    if [ ! -f "$file_to_delete" ]; then
        echo "Error: File '$file_to_delete' does not exist or is not a file."
        echo "Press Enter to continue..."
        read -r
        return
    fi
    
    # Confirm deletion
    echo ""
    echo "WARNING: You are about to delete:"
    echo "  File: $file_to_delete"
    echo "  Size: $(du -h "$file_to_delete" | cut -f1)"
    echo ""
    echo -n "Are you sure you want to delete this file? (y/N): "
    read -r confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        # Double confirmation for deletion
        echo -n "Type 'DELETE' to confirm deletion: "
        read -r final_confirm
        
        if [ "$final_confirm" = "DELETE" ]; then
            if rm "$file_to_delete" 2>/dev/null; then
                echo "File deleted successfully!"
            else
                echo "Error: Failed to delete file."
            fi
        else
            echo "Deletion cancelled."
        fi
    else
        echo "Deletion cancelled."
    fi
    
    echo "Press Enter to continue..."
    read -r
}

# Function to change directory
change_directory() {
    clear
    echo "=========================================="
    echo "          CHANGE DIRECTORY"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    
    # Show current directory contents
    echo "Current directory contents:"
    echo "------------------------------------------"
    if [ -z "$(ls -A "$CURRENT_DIR" 2>/dev/null)" ]; then
        echo "Directory is empty."
    else
        echo "Directories and files:"
        ls -la "$CURRENT_DIR" | grep -v "^total"
    fi
    
    echo ""
    echo "Navigation options:"
    echo "  - Enter a directory name to navigate to it"
    echo "  - Enter '..' to go to parent directory"
    echo "  - Enter '/' to go to root directory"
    echo "  - Enter '~' to go to home directory"
    echo "  - Enter full path to navigate directly"
    echo "  - Press Enter to stay in current directory"
    echo ""
    echo -n "Enter directory path: "
    read -r new_dir
    
    if [ -z "$new_dir" ]; then
        echo "Staying in current directory."
    else
        # Handle special cases
        case "$new_dir" in
            "~")
                new_dir="$HOME"
                ;;
            "..")
                new_dir="$(dirname "$CURRENT_DIR")"
                ;;
            "/")
                new_dir="/"
                ;;
        esac
        
        # Handle relative paths
        if [[ "$new_dir" != /* ]]; then
            new_dir="$CURRENT_DIR/$new_dir"
        fi
        
        # Check if directory exists and is accessible
        if [ -d "$new_dir" ] && [ -r "$new_dir" ]; then
            if cd "$new_dir" 2>/dev/null; then
                CURRENT_DIR=$(pwd)
                echo "Changed to directory: $CURRENT_DIR"
            else
                echo "Error: Cannot access directory '$new_dir'"
            fi
        else
            echo "Error: Directory '$new_dir' does not exist or is not accessible."
        fi
    fi
    
    echo "Press Enter to continue..."
    read -r
}

# Function to show current directory info
show_directory_info() {
    clear
    echo "=========================================="
    echo "         DIRECTORY INFORMATION"
    echo "=========================================="
    echo "Current Directory: $CURRENT_DIR"
    echo "=========================================="
    
    # Get directory statistics
    total_files=$(find "$CURRENT_DIR" -maxdepth 1 -type f | wc -l)
    total_dirs=$(find "$CURRENT_DIR" -maxdepth 1 -type d | wc -l)
    total_dirs=$((total_dirs - 1))  # Subtract current directory
    
    # Get disk usage
    disk_usage=$(du -sh "$CURRENT_DIR" 2>/dev/null | cut -f1)
    
    # Get permissions
    permissions=$(ls -ld "$CURRENT_DIR" | awk '{print $1}')
    owner=$(ls -ld "$CURRENT_DIR" | awk '{print $3}')
    group=$(ls -ld "$CURRENT_DIR" | awk '{print $4}')
    
    echo "Directory Statistics:"
    echo "  Total files: $total_files"
    echo "  Total subdirectories: $total_dirs"
    echo "  Disk usage: $disk_usage"
    echo ""
    echo "Directory Permissions:"
    echo "  Permissions: $permissions"
    echo "  Owner: $owner"
    echo "  Group: $group"
    echo ""
    echo "Parent Directory: $(dirname "$CURRENT_DIR")"
    
    echo ""
    echo "Press Enter to continue..."
    read -r
}

# Main program loop
while true; do
    show_menu
    read -r choice
    
    case $choice in
        1)
            list_files
            ;;
        2)
            copy_file
            ;;
        3)
            move_file
            ;;
        4)
            delete_file
            ;;
        5)
            change_directory
            ;;
        6)
            show_directory_info
            ;;
        7)
            echo ""
            echo "Thank you for using File Manager!"
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo ""
            echo "Invalid option. Please select a number between 1 and 7."
            echo "Press Enter to continue..."
            read -r
            ;;
    esac
done 