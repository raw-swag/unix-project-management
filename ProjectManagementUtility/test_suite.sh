#!/bin/bash
# Automated functional test suite for ProjectManagementUtility

cd "$(dirname "$0")" || exit 1

PASS=0
FAIL=0

assert_contains() {
    local output="$1"
    local expected="$2"
    local label="$3"
    if printf '%s' "$output" | grep -qF "$expected"; then
        echo "[PASS] $label"
        PASS=$((PASS + 1))
    else
        echo "[FAIL] $label (expected: '$expected')"
        FAIL=$((FAIL + 1))
    fi
}

assert_file_exists() {
    local path="$1"
    local label="$2"
    if [ -e "$path" ]; then
        echo "[PASS] $label"
        PASS=$((PASS + 1))
    else
        echo "[FAIL] $label (missing: $path)"
        FAIL=$((FAIL + 1))
    fi
}

# Clean up any leftover DemoProject test data before starting
rm -rf workspace/DemoProject backups/DemoProject_*.tar.gz reports/DemoProject_report.txt

echo "=== 1. Test Main Menu & Invalid Choice ==="
out=$(printf '9\n7\n' | ./main.sh)
assert_contains "$out" "PROJECT MANAGEMENT UTILITY" "Main menu displays"
assert_contains "$out" "Invalid choice. Enter a number from 1 to 7." "Invalid menu choice handled"

echo "=== 2. Test Feature 1: Create New Project (and invalid/duplicate) ==="
out=$(printf '1\nbad name!\n1\nDemoProject\nPython\n1\nDemoProject\n7\n' | ./main.sh)
assert_contains "$out" "Use only letters, digits, _ and - (no spaces)." "Invalid project name rejected"
assert_contains "$out" "Project 'DemoProject' created in workspace/DemoProject" "DemoProject created"
assert_contains "$out" "A project named 'DemoProject' already exists." "Duplicate project rejected"
assert_file_exists "workspace/DemoProject/src" "DemoProject/src created"
assert_file_exists "workspace/DemoProject/docs" "DemoProject/docs created"
assert_file_exists "workspace/DemoProject/tests" "DemoProject/tests created"
assert_file_exists "workspace/DemoProject/README.md" "DemoProject/README.md created"

echo "=== 3. Test Feature 2: Initialize Project Files ==="
out=$(printf '2\n1\n2\n5\nutils.py\n6\nscripts\n7\n7\n' | ./main.sh)
assert_contains "$out" "Created src/main.py" "main.py initialized"
assert_contains "$out" "Created src/utils.py" "utils.py initialized"
assert_contains "$out" "Created folder scripts" "scripts folder created"
assert_file_exists "workspace/DemoProject/src/main.py" "src/main.py exists"
assert_file_exists "workspace/DemoProject/src/utils.py" "src/utils.py exists"
assert_file_exists "workspace/DemoProject/scripts" "scripts/ exists"

# Add sample Python code to utils.py and create a large file (>2KB)
cat << 'EOF' > workspace/DemoProject/src/utils.py
def greet(name):
    return f"Hello, {name}!"

def add(a, b):
    return a + b
EOF

dd if=/dev/zero of=workspace/DemoProject/docs/large_sample.bin bs=1024 count=3 2>/dev/null

echo "=== 4. Test Feature 3: Search Source Code ==="
out=$(printf '3\n1\ngreet\n3\n1\nNONEXISTENT_XYZ\n7\n' | ./main.sh)
assert_contains "$out" "src/utils.py:1:def greet(name):" "Keyword search found greet in utils.py"
assert_contains "$out" "No matches found for 'NONEXISTENT_XYZ'." "No-match search handled"

echo "=== 5. Test Feature 4: Count Lines of Code ==="
out=$(printf '4\n1\n7\n' | ./main.sh)
assert_contains "$out" "src/main.py" "Line count includes main.py"
assert_contains "$out" "src/utils.py" "Line count includes utils.py"
assert_contains "$out" "Total: 10 lines in 2 source file(s)" "Line count total is accurate (10 lines in 2 files)"

echo "=== 6. Test Feature 5: Find Large Files ==="
out=$(printf '5\n1\n2\n7\n' | ./main.sh)
assert_contains "$out" "docs/large_sample.bin" "Large file (>2 KB) detected"

echo "=== 7. Test Feature 6: Backup and Project Report ==="
out=$(printf '6\nA\n1\n6\nB\n1\n7\n' | ./main.sh)
assert_contains "$out" "Backup created: backups/DemoProject_" "Backup archive created"
assert_contains "$out" "Report saved: reports/DemoProject_report.txt" "Project report saved"
assert_file_exists "reports/DemoProject_report.txt" "Report file exists on disk"

# Verify backup archive actually exists
backup_count=$(ls backups/DemoProject_*.tar.gz 2>/dev/null | wc -l)
if [ "$backup_count" -ge 1 ]; then
    echo "[PASS] Backup tar.gz file exists on disk"
    PASS=$((PASS + 1))
else
    echo "[FAIL] Backup tar.gz file missing"
    FAIL=$((FAIL + 1))
fi

# Clean up temporary DemoProject test data
rm -rf workspace/DemoProject backups/DemoProject_*.tar.gz reports/DemoProject_report.txt

echo
echo "========================================"
echo "Test Results: $PASS passed, $FAIL failed"
echo "========================================"

[ "$FAIL" -eq 0 ]
