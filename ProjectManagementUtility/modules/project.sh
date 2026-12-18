#!/bin/bash
# Common helper functions, project creation and file initialization

# Colors are used only when output goes to a terminal
if [ -t 1 ]; then
    RED=$'\e[31m'; GREEN=$'\e[32m'; BLUE=$'\e[34m'; RESET=$'\e[0m'
else
    RED=""; GREEN=""; BLUE=""; RESET=""
fi

error()   { printf '%sError: %s%s\n' "$RED" "$1" "$RESET"; }
success() { printf '%s%s%s\n' "$GREEN" "$1" "$RESET"; }

# A name must start with a letter or digit; then letters, digits, _ or -
valid_name() {
    [[ "$1" =~ ^[A-Za-z0-9][A-Za-z0-9_-]*$ ]]
}

# Show all projects and let the user pick one.
# Sets PROJECT_NAME and PROJECT_DIR. Returns 1 on failure.
select_project() {
    local projects=() dir number i

    for dir in "$WORKSPACE"/*/; do
        [ -d "$dir" ] && projects+=("$(basename "$dir")")
    done

    if [ "${#projects[@]}" -eq 0 ]; then
        error "No projects found. Create a project first (option 1)."
        return 1
    fi

    echo
    echo "Available projects:"
    for i in "${!projects[@]}"; do
        echo "  $((i + 1)). ${projects[$i]}"
    done

    read -r -p "Select project number: " number
    # 10# forces decimal, so input like 08 does not cause an error
    if ! [[ "$number" =~ ^[0-9]{1,4}$ ]] ||
       (( 10#$number < 1 || 10#$number > ${#projects[@]} )); then
        error "Invalid project number."
        return 1
    fi

    PROJECT_NAME="${projects[$((10#$number - 1))]}"
    PROJECT_DIR="$WORKSPACE/$PROJECT_NAME"
}

# Feature 1: Create New Project
create_project() {
    local name language dir

    read -r -p "Enter project name: " name
    if ! valid_name "$name"; then
        error "Use only letters, digits, _ and - (no spaces)."
        return 1
    fi

    dir="$WORKSPACE/$name"
    if [ -e "$dir" ]; then
        error "A project named '$name' already exists."
        return 1
    fi

    read -r -p "Enter programming language (C, Python, Java, HTML...): " language
    if [ -z "$language" ]; then
        error "Language cannot be empty."
        return 1
    fi

    if ! mkdir -p "$dir/src" "$dir/docs" "$dir/tests"; then
        error "Could not create the project folders."
        return 1
    fi

    printf '# %s\n\nLanguage: %s\nCreated: %s\n' \
        "$name" "$language" "$(date '+%Y-%m-%d %H:%M')" > "$dir/README.md"

    success "Project '$name' created in workspace/$name"
}

# Write starter code into a file, based on its name
write_template() {
    case "$(basename "$1")" in
        main.c)
            printf '#include <stdio.h>\n\nint main(void) {\n    printf("Hello, World!\\n");\n    return 0;\n}\n' > "$1" ;;
        main.py)
            printf 'def main():\n    print("Hello, World!")\n\nif __name__ == "__main__":\n    main()\n' > "$1" ;;
        index.html)
            printf '<!DOCTYPE html>\n<html>\n<head>\n    <title>My Project</title>\n</head>\n<body>\n    <h1>Hello, World!</h1>\n</body>\n</html>\n' > "$1" ;;
        Main.java)
            printf 'public class Main {\n    public static void main(String[] args) {\n        System.out.println("Hello, World!");\n    }\n}\n' > "$1" ;;
        *)
            : > "$1" ;;   # empty file
    esac
}

# Create a file inside src/, asking before overwriting
create_file() {
    local file="$PROJECT_DIR/src/$1" answer

    mkdir -p "$PROJECT_DIR/src" || return 1
    if [ -d "$file" ]; then
        error "A folder with that name already exists."
        return 1
    fi
    if [ -e "$file" ]; then
        read -r -p "src/$1 already exists. Overwrite? (y/n): " answer
        if [[ "$answer" != [yY] ]]; then
            echo "File kept unchanged."
            return 0
        fi
    fi

    write_template "$file" && success "Created src/$1"
}

# Feature 2: Initialize Project Files
init_files() {
    local option name

    select_project || return 1

    while true; do
        echo
        echo "--- Files for $PROJECT_NAME ---"
        echo "1. main.c"
        echo "2. main.py"
        echo "3. index.html"
        echo "4. Main.java"
        echo "5. Other file"
        echo "6. New folder"
        echo "7. Back"
        read -r -p "Enter your choice: " option || return

        case "$option" in
            1) create_file "main.c" ;;
            2) create_file "main.py" ;;
            3) create_file "index.html" ;;
            4) create_file "Main.java" ;;
            5)
                read -r -p "Enter file name (example: utils.c): " name
                if [[ "$name" =~ ^[A-Za-z0-9_][A-Za-z0-9._-]*$ ]]; then
                    create_file "$name"
                else
                    error "Invalid file name."
                fi ;;
            6)
                read -r -p "Enter folder name: " name
                if ! valid_name "$name"; then
                    error "Invalid folder name."
                elif [ -e "$PROJECT_DIR/$name" ]; then
                    error "'$name' already exists."
                else
                    mkdir "$PROJECT_DIR/$name" && success "Created folder $name"
                fi ;;
            7) return ;;
            *) error "Invalid choice." ;;
        esac
    done
}
