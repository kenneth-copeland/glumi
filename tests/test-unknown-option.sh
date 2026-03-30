#!/bin/sh
# Should reject unknown options
output=$("$GLUMI" --bogus 2>&1)
rc=$?
[ $rc -ne 0 ] || { echo "Should have failed for unknown option"; exit 1; }
echo "$output" | grep -q "unknown option" || {
    echo "Expected 'unknown option' error, got: $output"
    exit 1
}
