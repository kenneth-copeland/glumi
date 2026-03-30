#!/bin/sh
# glumi should succeed with all supported extensions
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"

for ext in ts js py go; do
    setup_test_env
    echo "dummy" > "$TEST_DIR/test.$ext"
    "$GLUMI" "$TEST_DIR/test.$ext" >/dev/null 2>&1
    rc=$?
    if [ $rc -ne 0 ]; then
        echo "Failed for .$ext (exit $rc)"
        cleanup_test_env
        exit 1
    fi
    [ -f "$TEST_DIR/test.yaml.enc" ] || {
        echo "No output for .$ext"
        cleanup_test_env
        exit 1
    }
    cleanup_test_env
done
