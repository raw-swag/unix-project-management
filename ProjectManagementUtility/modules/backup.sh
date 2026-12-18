#!/bin/bash
# Backup and project report

# Feature 6A: compressed, timestamped TAR archive
create_backup() {
    local archive

    select_project || return 1
    archive="$BACKUPS/${PROJECT_NAME}_$(date +%Y%m%d_%H%M%S).tar.gz"

    if [ -e "$archive" ]; then
        error "A backup was just made. Wait one second and try again."
        return 1
    fi

    # -C changes into workspace, so the archive holds only the project folder
    if tar -czf "$archive" -C "$WORKSPACE" "$PROJECT_NAME"; then
        success "Backup created: backups/$(basename "$archive")"
    else
        rm -f "$archive"
        error "Backup failed."
        return 1
    fi
}

# Feature 6B: project report saved as a text file
generate_report() {
    local report language files folders usage

    select_project || return 1
    report="$REPORTS/${PROJECT_NAME}_report.txt"

    language=$(grep -m 1 '^Language:' "$PROJECT_DIR/README.md" 2>/dev/null |
        awk -F': ' '{ print $2 }')
    files=$(find "$PROJECT_DIR" -type f | wc -l)
    folders=$(find "$PROJECT_DIR" -mindepth 1 -type d | wc -l)
    usage=$(du -sh "$PROJECT_DIR" | awk '{ print $1 }')

    {
        echo "=============== PROJECT REPORT ==============="
        echo "Project name : $PROJECT_NAME"
        echo "Language     : ${language:-Unknown}"
        echo "Total files  : $files"
        echo "Directories  : $folders"
        echo "Disk usage   : $usage"
        echo "Generated on : $(date '+%Y-%m-%d %H:%M:%S')"
        echo
        echo "Lines of code:"
        line_report "$PROJECT_DIR"
    } > "$report" || { error "Could not save the report."; return 1; }

    cat "$report"
    success "Report saved: reports/${PROJECT_NAME}_report.txt"
}

backup_menu() {
    local option

    echo
    echo "A. Create Backup"
    echo "B. Generate Project Report"
    echo "C. Back"
    read -r -p "Enter your choice: " option

    case "$option" in
        [aA]) create_backup ;;
        [bB]) generate_report ;;
        [cC]) return ;;
        *) error "Invalid choice. Enter A, B or C." ;;
    esac
}
