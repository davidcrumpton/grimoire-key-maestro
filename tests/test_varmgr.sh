#!/bin/sh
# SPDX-License-Identifier: MIT
# ========================================
# GKM varmgr Tests
# Tests for varmgr and varmgr.hybrid scripts
# ========================================

# Import test helpers
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

. "$SCRIPT_DIR/test_helpers.sh"

SHELL_NAME="$1"

# Clear positional parameters to avoid passing test arguments to varmgr
set --

# Create test directory
TEST_DIR="/tmp/gkm_varmgr_test_$$"
setup_mock_env "$TEST_DIR" >/dev/null

# Counter for test results
TESTS_PASSED=0
TESTS_FAILED=0

# Test 1: Test varmgr help/usage
TEST_OUTPUT=$(mktemp)
"$PROJECT_DIR/varmgr" --help > "$TEST_OUTPUT" 2>&1 || "$PROJECT_DIR/varmgr" > "$TEST_OUTPUT" 2>&1
if grep -q "Grimoire Key Maestro" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_varmgr_help] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_help] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 2: Test varmgr projects command
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    "$PROJECT_DIR/varmgr" projects > "$TEST_OUTPUT" 2>&1
)
if grep -q "testproject" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_varmgr_projects] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_projects] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 3: Test varmgr init command
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    "$PROJECT_DIR/varmgr" init newtestproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Initialized" "$TEST_OUTPUT" 2>/dev/null && \
   [ -d "$TEST_DIR/gkm/newtestproject/encrypted" ] && \
   [ -d "$TEST_DIR/gkm/newtestproject/plain" ]; then
    echo "  [test_varmgr_init] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_init] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 4: Test varmgr list command
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    "$PROJECT_DIR/varmgr" list -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "testproject" "$TEST_OUTPUT" 2>/dev/null && \
   grep -q "MOCK_DB_PASSWORD" "$TEST_OUTPUT" 2>/dev/null && \
   grep -q "MOCK_USERNAME" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_varmgr_list] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_list] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 5: Test varmgr plain command (store)
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    echo "test_plain_value" | "$PROJECT_DIR/varmgr" plain TEST_PLAIN_VAR -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Stored plain" "$TEST_OUTPUT" 2>/dev/null && \
   [ -f "$TEST_DIR/gkm/testproject/plain/TEST_PLAIN_VAR" ]; then
    echo "  [test_varmgr_plain_store] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_plain_store] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 6: Test varmgr delete command
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    "$PROJECT_DIR/varmgr" delete TEST_PLAIN_VAR -p testproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "Deleted" "$TEST_OUTPUT" 2>/dev/null && \
   [ ! -f "$TEST_DIR/gkm/testproject/plain/TEST_PLAIN_VAR" ]; then
    echo "  [test_varmgr_delete] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_delete] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 7: Test varmgr with -p flag
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    "$PROJECT_DIR/varmgr" list -p anotherproject > "$TEST_OUTPUT" 2>&1
)
if grep -q "anotherproject" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_varmgr_with_p_flag] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_with_p_flag] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 8: Test varmgr auto-sensing
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir/testproject" 2>/dev/null
    export GKM_HOME="$TEST_DIR/gkm"
    "$PROJECT_DIR/varmgr" list > "$TEST_OUTPUT" 2>&1
)
if grep -q "testproject" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_varmgr_auto_sense] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_auto_sense] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 9: Test varmgr.hybrid with system-status
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/gkm"
    export GKM_LOCAL_DIR="$TEST_DIR/local_config"
    "$PROJECT_DIR/varmgr.hybrid" system-status > "$TEST_OUTPUT" 2>&1
)
if grep -q "Storage Mode" "$TEST_OUTPUT" 2>/dev/null && \
   grep -q "hybrid" "$TEST_OUTPUT" 2>/dev/null; then
    echo "  [test_varmgr_hybrid_status] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_hybrid_status] FAIL"
    TESTS_FAILED=$((TESTS_FAILED + 1))
fi
rm -f "$TEST_OUTPUT"

# Test 10: Test varmgr.hybrid init
TEST_OUTPUT=$(mktemp)
(
    set --
    cd "$TEST_DIR/workdir" 2>/dev/null
    export GKM_STORAGE_MODE="hybrid"
    export GKM_CLOUD_HOME="$TEST_DIR/gkm"
    export GKM_LOCAL_DIR="$TEST_DIR/local_config"
    "$PROJECT_DIR/varmgr.hybrid" init hybridtest > "$TEST_OUTPUT" 2>&1
)
if grep -q "Initialized" "$TEST_OUTPUT" 2>/dev/null && \
   [ -d "$TEST_DIR/gkm/hybridtest/encrypted" ] && \
   [ -d "$TEST_DIR/gkm/hybridtest/plain" ]; then
    echo "  [test_varmgr_hybrid_init] PASS"
    TESTS_PASSED=$((TESTS_PASSED + 1))
else
    echo "  [test_varmgr_hybrid_init] FAIL"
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
