#!/bin/sh
# Should reject unsupported file extensions
tmp=$(mktemp -p "${TMPDIR:-/tmp}" glumi-test.XXXXXX.rb)
trap "rm -f $tmp" EXIT
output=$("$GLUMI" "$tmp" 2>&1)
rc=$?
[ $rc -ne 0 ] || { echo "Should have failed for .rb file"; exit 1; }
echo "$output" | grep -q "unsupported file extension" || {
    echo "Expected unsupported extension error, got: $output"
    exit 1
}
