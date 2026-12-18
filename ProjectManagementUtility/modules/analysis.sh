#!/bin/bash
# Line counting and large file detection

# Print the line count of every source file and the total
line_report() {
    find "$1" "${SOURCE_FILES[@]}" -print0 |
    while IFS= read -r -d '' file; do
        printf '%s\t%s\n' "$(wc -l < "$file")" "${file#"$1"/}"
    done |
    awk -F'\t' '
        { printf "%8d  %s\n", $1, $2; total += $1; count++ }
        END { printf "Total: %d lines in %d source file(s)\n", total, count }'
}

# Feature 4: Count Lines of Code
count_lines() {
    select_project || return 1
    echo
    echo "   Lines  File"
    line_report "$PROJECT_DIR"
}

# Feature 5: Find Large Files
find_large_files() {
    local size results

    select_project || return 1

    read -r -p "Enter minimum size in KB: " size
    if ! [[ "$size" =~ ^[0-9]{1,9}$ ]]; then
        error "Size must be a whole number (0 or more)."
        return 1
    fi

    # %s = size in bytes, %P = path inside the project
    # sort -rn puts the largest file first
    results=$(find "$PROJECT_DIR" -type f -size +"$((10#$size))"k -printf '%s\t%P\n' |
        sort -rn)

    if [ -z "$results" ]; then
        echo "No files larger than $size KB."
        return 0
    fi

    echo
    echo "   Size (KB)  File"
    printf '%s\n' "$results" | awk -F'\t' '{ printf "%12.1f  %s\n", $1 / 1024, $2 }'
}
