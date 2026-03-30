#!/bin/sh
# Should fail with an error when no source file given
output=$("$GLUMI" 2>&1)
rc=$?
[ $rc -ne 0 ] || { echo "Should have failed with no args"; exit 1; }
echo "$output" | grep -q "missing source file" || {
    echo "Expected 'missing source file' error, got: $output"
    exit 1
}
