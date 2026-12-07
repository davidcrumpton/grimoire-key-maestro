#!/bin/sh
# SPDX-License-Identifier: MIT
# ========================================
# GKM Test Runner
# Runs all tests for both bash and zsh
# ========================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Counter for test results
PASS=0
FAIL=0
TOTAL=0

echo "========================================"
echo "GKM Test Suite"
echo "========================================"
echo ""

# Run tests for each shell
for shell_name in bash zsh; do
    echo "Testing with $shell_name..."
    echo "----------------------------------------"
    
    # Check if shell is available
    if ! command -v "$shell_name" >/dev/null 2>&1; then
        echo "  $shell_name not available, skipping..."
        continue
    fi
    
    # Run each test file
    for test_file in "$SCRIPT_DIR"/test_*.sh; do
        if [ -f "$test_file" ] && [ "$(basename "$test_file")" != "test_runner.sh" ] && [ "$(basename "$test_file")" != "test_helpers.sh" ]; then
            TOTAL=$((TOTAL + 1))
            test_name=$(basename "$test_file" .sh | sed 's/test_//')
            
            # Run the test with the specific shell
            "$shell_name" "$test_file" "$shell_name" >/dev/null 2>&1
            EXIT_CODE=$?
            
            if [ $EXIT_CODE -eq 0 ]; then
                echo "  [PASS] $test_name"
                PASS=$((PASS + 1))
            else
                echo "  [FAIL] $test_name (exit code: $EXIT_CODE)"
                FAIL=$((FAIL + 1))
            fi
        fi
    done
    echo ""
done

echo "========================================"
echo "Test Results"
echo "========================================"
echo "Total: $TOTAL"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo "========================================"

if [ $FAIL -gt 0 ]; then
    exit 1
else
    echo ""
    echo "All tests passed!"
    exit 0
fi
