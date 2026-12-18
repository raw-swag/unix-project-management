#!/bin/bash
# Checks the required commands and prepares the project
cd "$(dirname "$0")" || exit 1

missing=0
for cmd in bash find grep wc awk sort du tar gzip date; do
    if ! command -v "$cmd" > /dev/null 2>&1; then
        echo "Missing command: $cmd"
        missing=1
    fi
done

if [ "$missing" -eq 1 ]; then
    echo "Install the missing commands and run this script again."
    exit 1
fi

mkdir -p workspace backups reports
chmod +x main.sh install.sh
echo "Setup complete. Run the program with: ./main.sh"
