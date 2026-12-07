#!/bin/sh
# SPDX-License-Identifier: MIT
# ========================================
# GKM Shell Profile Tests
# Tests for shell_profile_snippet.sh and shell_profile_snippet.hybrid.sh
# ========================================

# Import test helpers
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

. "$SCRIPT_DIR/test_helpers.sh"

SHELL_NAME="$1"

# Clear positional parameters
set --

# Create test directory
TEST_DIR="/tmp/gkm_shell_profile_test_$$"
setup_mock_env "$TEST_DIR" >/dev/null

# Counter for test results
TESTS_PASSED=0
TESTS_FAILED=0

# Test 1: Test that shell_profile_snippet.sh defines load_project
TEST_OUTPUT=$(mktemp)
(
    set --
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > "$TEST_OUTPUT" 2>&1
    if command -v load_project >/dev/null 2>&1; then
        echo "PASS" > /tmp/test1_result
    else
        echo "FAIL" > /tmp/test1_result
    fi
)
if [ "$(cat /tmp/test1_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_snippet_defines_load_project] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_snippet_defines_load_project] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test1_result

# Test 2: Test that shell_profile_snippet.sh defines unload_project
TEST_OUTPUT=$(mktemp)
(
    set --
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > "$TEST_OUTPUT" 2>&1
    if command -v unload_project >/dev/null 2>&1; then
        echo "PASS" > /tmp/test2_result
    else
        echo "FAIL" > /tmp/test2_result
    fi
)
if [ "$(cat /tmp/test2_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_snippet_defines_unload_project] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_snippet_defines_unload_project] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test2_result

# Test 3: Test that shell_profile_snippet.sh defines reload_project
TEST_OUTPUT=$(mktemp)
(
    set --
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > "$TEST_OUTPUT" 2>&1
    if command -v reload_project >/dev/null 2>&1; then
        echo "PASS" > /tmp/test3_result
    else
        echo "FAIL" > /tmp/test3_result
    fi
)
if [ "$(cat /tmp/test3_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_snippet_defines_reload_project] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_snippet_defines_reload_project] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test3_result

# Test 4: Test that shell_profile_snippet.sh defines project_status
TEST_OUTPUT=$(mktemp)
(
    set --
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > "$TEST_OUTPUT" 2>&1
    if command -v project_status >/dev/null 2>&1; then
        echo "PASS" > /tmp/test4_result
    else
        echo "FAIL" > /tmp/test4_result
    fi
)
if [ "$(cat /tmp/test4_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_snippet_defines_project_status] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_snippet_defines_project_status] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test4_result

# Test 5: Test that shell_profile_snippet.hybrid.sh defines the same functions
TEST_OUTPUT=$(mktemp)
(
    set --
    export GKM_HOME="$TEST_DIR/gkm"
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.hybrid.sh" > "$TEST_OUTPUT" 2>&1
    
    FAILED=0
    for func in load_project unload_project reload_project project_status; do
        if ! command -v "$func" >/dev/null 2>&1; then
            FAILED=1
            break
        fi
    done
    
    if [ $FAILED -eq 0 ]; then
        echo "PASS" > /tmp/test5_result
    else
        echo "FAIL" > /tmp/test5_result
    fi
)
if [ "$(cat /tmp/test5_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_snippet_hybrid_defines_functions] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_snippet_hybrid_defines_functions] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test5_result

# Test 6: Test project_status when no project is loaded
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > /dev/null 2>&1
    if project_status | grep -q "No project loaded" >/dev/null 2>&1; then
        echo "PASS" > /tmp/test6_result
    else
        echo "FAIL" > /tmp/test6_result
    fi
)
if [ "$(cat /tmp/test6_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_project_status_no_project] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_project_status_no_project] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test6_result

# Test 7: Test unload_project when no project is loaded
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > /dev/null 2>&1
    if unload_project | grep -q "No project currently loaded" >/dev/null 2>&1; then
        echo "PASS" > /tmp/test7_result
    else
        echo "FAIL" > /tmp/test7_result
    fi
)
if [ "$(cat /tmp/test7_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_unload_no_project] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_unload_no_project] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test7_result

# Test 8: Test that load_project calls env with correct arguments
TEST_OUTPUT=$(mktemp)
(
    set --
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > /dev/null 2>&1
    
    # Create a mock env script to capture arguments
    echo '#!/bin/sh
    echo "Args: $@" > /tmp/test_args
export _LOADED_PROJECT="mocked"
export _LOADED_PROJECT_VARS=""' > /tmp/mock_env
    chmod +x /tmp/mock_env
    
    # Temporarily replace env with mock
    cp "$GKM_HOME/env" "$GKM_HOME/env.bak" 2>/dev/null || true
    cp /tmp/mock_env "$GKM_HOME/env"
    
    # Test load_project with -p flag
    load_project -p testproject >/dev/null 2>&1
    
    # Restore original env
    mv "$GKM_HOME/env.bak" "$GKM_HOME/env" 2>/dev/null || true
    
    # Check if arguments were passed correctly
    if [ -f /tmp/test_args ] && grep -q "Args: -p testproject" /tmp/test_args; then
        echo "PASS" > /tmp/test8_result
    else
        echo "FAIL" > /tmp/test8_result
    fi
    
    rm -f /tmp/test_args /tmp/mock_env
)
if [ "$(cat /tmp/test8_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_load_project_passes_args] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_load_project_passes_args] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test8_result

# Test 9: Test auto-detection setup in snippet
TEST_OUTPUT=$(mktemp)
(
    set --
    export GKM_HOME="$TEST_DIR/gkm"
    . "$PROJECT_DIR/shell_profile_snippet.sh" > "$TEST_OUTPUT" 2>&1
    # The snippet should set up _gkm_autodetect function
    if type _gkm_autodetect >/dev/null 2>&1; then
        echo "PASS" > /tmp/test9_result
    else
        echo "FAIL" > /tmp/test9_result
    fi
)
if [ "$(cat /tmp/test9_result 2>/dev/null)" = "PASS" ]; then
    echo "  [test_snippet_defines_autodetect] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_snippet_defines_autodetect] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT" /tmp/test9_result

# Cleanup
cleanup_mock_env "$TEST_DIR" >/dev/null

echo ""
echo "Test Summary: $TESTS_PASSED passed, $TESTS_FAILED failed"

if [ $TESTS_FAILED -gt 0 ]; then
    exit 1
fi

exit 0
