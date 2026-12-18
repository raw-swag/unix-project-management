#!/bin/bash
# Project Management Utility - main program
# Usage: ./main.sh

# Folder where this script is stored (so it works from any location)
BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
WORKSPACE="$BASE_DIR/workspace"
BACKUPS="$BASE_DIR/backups"
REPORTS="$BASE_DIR/reports"

# Load the modules
for module in project search analysis backup; do
    if [ ! -f "$BASE_DIR/modules/$module.sh" ]; then
        echo "Error: modules/$module.sh is missing."
        exit 1
    fi
    source "$BASE_DIR/modules/$module.sh"
done

# Create required folders if they are missing
mkdir -p "$WORKSPACE" "$BACKUPS" "$REPORTS" || exit 1

show_menu() {
    printf '\n%s========================================%s\n' "$BLUE" "$RESET"
    printf '       PROJECT MANAGEMENT UTILITY\n'
    printf '%s========================================%s\n\n' "$BLUE" "$RESET"
    echo "1. Create New Project"
    echo "2. Initialize Project Files"
    echo "3. Search Source Code"
    echo "4. Count Lines of Code"
    echo "5. Find Large Files"
    echo "6. Backup and Project Report"
    echo "7. Exit"
    echo
}

while true; do
    show_menu
    # "|| break" stops the loop if input ends (Ctrl+D)
    read -r -p "Enter your choice: " choice || break

    case "$choice" in
        1) create_project ;;
        2) init_files ;;
        3) search_code ;;
        4) count_lines ;;
        5) find_large_files ;;
        6) backup_menu ;;
        7) echo "Goodbye!"; break ;;
        *) error "Invalid choice. Enter a number from 1 to 7." ;;
    esac
done
