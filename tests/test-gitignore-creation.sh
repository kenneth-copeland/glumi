#!/bin/sh
# glumi should create .gitignore with intermediate patterns
# We can test this by running glumi against a dummy file — it will
# create the .gitignore before checking for pulumi/sops/yq
tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/glumi-test.XXXXXX")
trap "rm -rf $tmpdir" EXIT

echo "console.log('test')" > "$tmpdir/test.ts"

# Run glumi — it will fail (no pulumi) but should create .gitignore first
"$GLUMI" "$tmpdir/test.ts" >/dev/null 2>&1 || true

[ -f "$tmpdir/.gitignore" ] || {
    echo ".gitignore was not created"
    exit 1
}
grep -q "glumi intermediates" "$tmpdir/.gitignore" || {
    echo ".gitignore missing glumi marker"
    exit 1
}
grep -q '\*.yaml' "$tmpdir/.gitignore" || {
    echo ".gitignore missing *.yaml pattern"
    exit 1
}
grep -q '!*.yaml.enc' "$tmpdir/.gitignore" || {
    echo ".gitignore missing yaml.enc exception"
    exit 1
}
