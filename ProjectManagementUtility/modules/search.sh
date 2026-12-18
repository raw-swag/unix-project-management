#!/bin/bash
# Source code search

# find conditions that match source files (also used by analysis.sh)
SOURCE_FILES=( -type f '(' -name '*.c' -o -name '*.h' -o -name '*.cpp'
    -o -name '*.py' -o -name '*.java' -o -name '*.sh'
    -o -name '*.html' -o -name '*.css' -o -name '*.js' ')' )

# Feature 3: Search Source Code
search_code() {
    local keyword results

    select_project || return 1

    read -r -p "Enter keyword to search: " keyword
    if [ -z "$keyword" ]; then
        error "Keyword cannot be empty."
        return 1
    fi

    # grep: -n line number, -H file name, -F plain text (not a pattern)
    results=$(find "$PROJECT_DIR" "${SOURCE_FILES[@]}" \
        -exec grep -nHF -- "$keyword" {} +)

    if [ -z "$results" ]; then
        echo "No matches found for '$keyword'."
        return 0
    fi

    echo
    echo "Matches (file:line:text):"
    # Remove the long project path from the start of each line
    while IFS= read -r line; do
        printf '%s\n' "${line#"$PROJECT_DIR"/}"
    done <<< "$results"
}
