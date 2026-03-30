#!/bin/sh
# Running glumi twice should not duplicate .gitignore entries
tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/glumi-test.XXXXXX")
trap "rm -rf $tmpdir" EXIT

echo "console.log('test')" > "$tmpdir/test.ts"

"$GLUMI" "$tmpdir/test.ts" >/dev/null 2>&1 || true
"$GLUMI" "$tmpdir/test.ts" >/dev/null 2>&1 || true

count=$(grep -c "glumi intermediates" "$tmpdir/.gitignore")
[ "$count" -eq 1 ] || {
    echo ".gitignore has $count copies of the glumi block (expected 1)"
    exit 1
}
