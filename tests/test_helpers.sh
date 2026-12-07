#!/bin/sh
# SPDX-License-Identifier: MIT
# ========================================
# GKM Test Helpers
# Common functions and setup for tests
# ========================================

# Setup mock environment
setup_mock_env() {
    local test_dir="$1"
    
    # Remove any trailing newlines from test_dir
    test_dir=$(echo "$test_dir" | tr -d '\n')
    
    # Create temporary directories
    mkdir -p "$test_dir/gkm/global/encrypted"
    mkdir -p "$test_dir/gkm/global/plain"
    mkdir -p "$test_dir/gkm/testproject/encrypted"
    mkdir -p "$test_dir/gkm/testproject/plain"
    mkdir -p "$test_dir/gkm/anotherproject/encrypted"
    mkdir -p "$test_dir/gkm/anotherproject/plain"
    
    # Create mock encrypted files (not actually encrypted, just for testing)
    echo "mock_secret_value_1" > "$test_dir/gkm/global/encrypted/MOCK_API_KEY.gpg"
    echo "mock_secret_value_2" > "$test_dir/gkm/testproject/encrypted/MOCK_DB_PASSWORD.gpg"
    
    # Create mock plain files
    echo "mock_plain_value_1" > "$test_dir/gkm/global/plain/MOCK_HOST"
    echo "mock_plain_value_2" > "$test_dir/gkm/testproject/plain/MOCK_USERNAME"
    
    # Set environment variables
    export GKM_HOME="$test_dir/gkm"
    export GKM_STORAGE_MODE="local"
    
    # Create a temporary project directory for auto-sensing tests
    mkdir -p "$test_dir/workdir/testproject"
    mkdir -p "$test_dir/workdir/anotherproject"
    
    echo "$test_dir"
}

# Cleanup mock environment
cleanup_mock_env() {
    local test_dir="$1"
    if [ -d "$test_dir" ]; then
        rm -rf "$test_dir"
    fi
    # Unset environment variables
    unset GKM_HOME
    unset GKM_STORAGE_MODE
    unset GKM_CLOUD_HOME
    unset GKM_LOCAL_DIR
    unset _LOADED_PROJECT
    unset _LOADED_PROJECT_VARS
}

# Assert equality
assert_equal() {
    local actual="$1"
    local expected="$2"
    local message="$3"
    
    if [ "$actual" != "$expected" ]; then
        echo "ASSERT FAILED: $message"
        echo "  Expected: '$expected'"
        echo "  Actual:   '$actual'"
        return 1
    fi
    return 0
}

# Assert not empty
assert_not_empty() {
    local value="$1"
    local message="$2"
    
    if [ -z "$value" ]; then
        echo "ASSERT FAILED: $message (value is empty)"
        return 1
    fi
    return 0
}

# Assert empty
assert_empty() {
    local value="$1"
    local message="$2"
    
    if [ -n "$value" ]; then
        echo "ASSERT FAILED: $message (value is not empty: '$value')"
        return 1
    fi
    return 0
}

# Assert file exists
assert_file_exists() {
    local file="$1"
    local message="$2"
    
    if [ ! -f "$file" ]; then
        echo "ASSERT FAILED: $message (file does not exist: $file)"
        return 1
    fi
    return 0
}

# Assert file does not exist
assert_file_not_exists() {
    local file="$1"
    local message="$2"
    
    if [ -f "$file" ]; then
        echo "ASSERT FAILED: $message (file exists: $file)"
        return 1
    fi
    return 0
}

# Assert directory exists
assert_dir_exists() {
    local dir="$1"
    local message="$2"
    
    if [ ! -d "$dir" ]; then
        echo "ASSERT FAILED: $message (directory does not exist: $dir)"
        return 1
    fi
    return 0
}

# Assert contains substring
assert_contains() {
    local haystack="$1"
    local needle="$2"
    local message="$3"
    
    if ! echo "$haystack" | grep -q "$needle"; then
        echo "ASSERT FAILED: $message"
        echo "  Expected to contain: '$needle'"
        echo "  In: '$haystack'"
        return 1
    fi
    return 0
}

# Run a command and capture output
run_command() {
    local cmd="$1"
    local output_file="$2"
    
    eval "$cmd" > "$output_file" 2>&1
    return $?
}

# Source a file and capture output
source_file() {
    local file="$1"
    local output_file="$2"
    
    # Use a subshell to source and capture output
    (
        . "$file" 2>&1
    ) > "$output_file" 2>&1
    return $?
}

# Create a temporary directory for tests
create_test_dir() {
    local prefix="$1"
    local test_dir=$(mktemp -d "$prefix.XXXXXX" 2>/dev/null | tr -d '\n')
    echo "$test_dir"
}
