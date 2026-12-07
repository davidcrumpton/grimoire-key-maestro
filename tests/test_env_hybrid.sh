#!/bin/sh
# SPDX-License-Identifier: MIT
# ========================================
# GKM Environment Hybrid Tests
# Tests for env.hybrid script
# ========================================

# Import test helpers
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

. "$SCRIPT_DIR/test_helpers.sh"

SHELL_NAME="$1"

# Clear positional parameters to avoid passing test arguments to env.hybrid
set --

# Create test directory
TEST_DIR="/tmp/gkm_env_hybrid_test_$$"
setup_mock_env "$TEST_DIR" >/dev/null

# Add hybrid-specific directories
# Copy the gkm structure to cloud_gkm for hybrid mode
mkdir -p "$TEST_DIR/cloud_gkm/global/encrypted" "$TEST_DIR/cloud_gkm/global/plain"
mkdir -p "$TEST_DIR/cloud_gkm/testproject/encrypted" "$TEST_DIR/cloud_gkm/testproject/plain"
mkdir -p "$TEST_DIR/cloud_gkm/anotherproject/encrypted" "$TEST_DIR/cloud_gkm/anotherproject/plain"
# Copy mock files to cloud_gkm
cp "$TEST_DIR/gkm/global/encrypted/"* "$TEST_DIR/cloud_gkm/global/encrypted/" 2>/dev/null || true
cp "$TEST_DIR/gkm/global/plain/"* "$TEST_DIR/cloud_gkm/global/plain/" 2>/dev/null || true
cp "$TEST_DIR/gkm/testproject/encrypted/"* "$TEST_DIR/cloud_gkm/testproject/encrypted/" 2>/dev/null || true
cp "$TEST_DIR/gkm/testproject/plain/"* "$TEST_DIR/cloud_gkm/testproject/plain/" 2>/dev/null || true
mkdir -p "$TEST_DIR/local_config"

# Counter for test results
TESTS_PASSED=0
TESTS_FAILED=0

# Test 1: Test hybrid mode with cloud storage
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/cloud_gkm"
    export GKM_LOCAL_DIR="$TEST_DIR/local_config"
    export GKM_HOME="$TEST_DIR/cloud_gkm"
    . "$PROJECT_DIR/env.hybrid" -p testproject > "$TEST_OUTPUT" 2>&1
)
OUTPUT_CONTENT=$(cat "$TEST_OUTPUT" 2>/dev/null)
if echo "$OUTPUT_CONTENT" | grep -q "Storage mode 'hybrid'" && \
   echo "$OUTPUT_CONTENT" | grep -q "Loading project 'testproject'"
then
    echo "  [test_hybrid_mode] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_hybrid_mode] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 2: Test local mode
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="local"
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env.hybrid" -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Storage mode 'local'" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_local_mode] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_local_mode] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 3: Test cloud mode
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="cloud"
    export GKM_CLOUD_HOME="$TEST_DIR/cloud_gkm"
    export GKM_HOME="$TEST_DIR/cloud_gkm"
    . "$PROJECT_DIR/env.hybrid" -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Storage mode 'cloud'" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_cloud_mode] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_cloud_mode] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 4: Test default storage mode (should be local)
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    unset GKM_STORAGE_MODE
    unset GKM_CLOUD_HOME
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env.hybrid" -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Storage mode 'local'" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_default_mode] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_default_mode] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 5: Test that global is not loaded twice in hybrid mode
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/cloud_gkm"
    export GKM_LOCAL_DIR="$TEST_DIR/local_config"
    export GKM_HOME="$TEST_DIR/cloud_gkm"
    . "$PROJECT_DIR/env.hybrid" -p global > "$TEST_OUTPUT" 2>&1
)
GLOBAL_COUNT=$(grep -c "Loading global" "$TEST_OUTPUT" 2>/dev/null | tr -d '[:space:]')
[ -z "$GLOBAL_COUNT" ] && GLOBAL_COUNT=0
if [ "$GLOBAL_COUNT" -eq 0 ] || [ "$GLOBAL_COUNT" -eq 1 ]; then
    echo "  [test_hybrid_global_not_loaded_twice] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_hybrid_global_not_loaded_twice] FAIL (loaded $GLOBAL_COUNT times)"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 6: Test invalid storage mode
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="invalid"
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/env.hybrid" -p testproject > "$TEST_OUTPUT" 2>&1
    EXIT_CODE=$?
    echo "$EXIT_CODE" > /tmp/test6_exit
)
EXIT_CODE=$(cat /tmp/test6_exit 2>/dev/null | tr -d '[:space:]')
[ -z "$EXIT_CODE" ] && EXIT_CODE=0
if [ "$EXIT_CODE" -ne 0 ]; then
    echo "  [test_invalid_mode] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_invalid_mode] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test6_exit

# Test 7: Test that GKM_HOME is set correctly in hybrid mode
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/cloud_gkm"
    export GKM_LOCAL_DIR="$TEST_DIR/local_config"
    . "$PROJECT_DIR/env.hybrid" -p testproject > "$TEST_OUTPUT" 2>&1
    if [ "$GKM_HOME" = "$TEST_DIR/cloud_gkm" ]; then
        echo "PASS" > /tmp/test7_result
    else
        echo "FAIL" > /tmp/test7_result
    fi
)
if [ "$(cat /tmp/test7_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_hybrid_gkm_home] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_hybrid_gkm_home] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test7_result

# Test 8: Test argument parsing with missing -p argument in hybrid
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/cloud_gkm"
    export GKM_LOCAL_DIR="$TEST_DIR/local_config"
    . "$PROJECT_DIR/env.hybrid" -p > "$TEST_OUTPUT" 2>&1 || true
)
if grep -q -- "-p requires a project name argument" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_hybrid_missing_arg] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_hybrid_missing_arg] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Cleanup
cleanup_mock_env "$TEST_DIR" >/dev/null

echo ""
echo "Test Summary: $TESTS_PASSED passed, $TESTS_FAILED failed"

if [ $TESTS_FAILED -gt 0 ]; then
    exit 1
fi

exit 0
