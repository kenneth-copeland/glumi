#!/bin/sh
# Should fail when source file doesn't exist
output=$("$GLUMI" nonexistent.ts 2>&1)
rc=$?
[ $rc -ne 0 ] || { echo "Should have failed for nonexistent file"; exit 1; }
echo "$output" | grep -q "not found" || {
    echo "Expected 'not found' error, got: $output"
    exit 1
}
