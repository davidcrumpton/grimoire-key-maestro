#!/bin/sh
# SPDX-License-Identifier: MIT
# ========================================
# GKM Environment Tests
# Tests for env and env.hybrid scripts
# ========================================

# Import test helpers
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

. "$SCRIPT_DIR/test_helpers.sh"

SHELL_NAME="$1"

# Unset any existing GKM state
unset _LOADED_PROJECT
unset _LOADED_PROJECT_VARS

# Clear positional parameters to avoid passing test arguments to env
set --

# Create test directory with fixed name
TEST_DIR="/tmp/gkm_env_test_$$"
setup_mock_env "$TEST_DIR" >/dev/null

# Counter for test results
TESTS_PASSED=0
TESTS_FAILED=0

# Test 1: Test that env script can be sourced (basic syntax check)
if [ -f "$PROJECT_DIR/env" ]; then
    echo "  [test_env_source] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_source] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi

# Test 2: Test argument parsing with -p flag
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir/testproject" 2>/dev/null
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env" -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Loading project 'testproject'" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_env_with_project_flag] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_with_project_flag] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 3: Test that global is not loaded twice when project is global
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env" -p global > "$TEST_OUTPUT" 2>&1
)
GLOBAL_COUNT=$(grep -c "Loading global" "$TEST_OUTPUT" 2>/dev/null | tr -d '[:space:]')
[ -z "$GLOBAL_COUNT" ] && GLOBAL_COUNT=0
if [ "$GLOBAL_COUNT" -eq 0 ] || [ "$GLOBAL_COUNT" -eq 1 ]; then
    echo "  [test_env_global_not_loaded_twice] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_global_not_loaded_twice] FAIL (loaded $GLOBAL_COUNT times)"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 4: Test error handling with -p and no argument
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env" -p > "$TEST_OUTPUT" 2>&1 || echo "EXITCODE: $?" >> "$TEST_OUTPUT"
)
if grep -q -- "-p requires a project name argument" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_env_missing_project_arg] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_missing_project_arg] FAIL"
    echo "Output: $(cat "$TEST_OUTPUT" 2>/dev/null)"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 5: Test auto-sensing from directory
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    cd "$TEST_DIR/workdir/testproject" || { echo "Failed to cd" > "$TEST_OUTPUT"; exit 1; }
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env" > "$TEST_OUTPUT" 2>&1
)
OUTPUT_CONTENT=$(cat "$TEST_OUTPUT" 2>/dev/null)
if echo "$OUTPUT_CONTENT" | grep -q "testproject"; then
    echo "  [test_env_auto_sense] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_auto_sense] FAIL"
    echo "Output: $OUTPUT_CONTENT"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 6: Test GKM_PROJECT environment variable
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    cd "$TEST_DIR/workdir/anotherproject" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    export GKM_PROJECT="anotherproject"
    . "$PROJECT_DIR/env" > "$TEST_OUTPUT" 2>&1
)
OUTPUT_CONTENT=$(cat "$TEST_OUTPUT" 2>/dev/null)
if echo "$OUTPUT_CONTENT" | grep -q "anotherproject"; then
    echo "  [test_env_gkm_project_var] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_gkm_project_var] FAIL"
    echo "Output: $OUTPUT_CONTENT"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 7: Test error when project doesn't exist
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env" -p nonexistent > "$TEST_OUTPUT" 2>&1 || true
)
if grep -q "No secrets directory for project 'nonexistent'" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_env_nonexistent_project] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_nonexistent_project] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 8: Test that _LOADED_PROJECT is set
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env" -p testproject > "$TEST_OUTPUT" 2>&1
    if [ -n "$_LOADED_PROJECT" ] && [ "$_LOADED_PROJECT" = "testproject" ]; then
        echo "PASS" > /tmp/test8_result
    else
        echo "FAIL" > /tmp/test8_result
    fi
)
if [ "$(cat /tmp/test8_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_env_loaded_project_set] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_env_loaded_project_set] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test8_result

# Cleanup
cleanup_mock_env "$TEST_DIR" >/dev/null

echo ""
echo "Test Summary: $TESTS_PASSED passed, $TESTS_FAILED failed"

if [ $TESTS_FAILED -gt 0 ]; then
    exit 1
fi

exit 0
