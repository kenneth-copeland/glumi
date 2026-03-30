#!/bin/sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

"$GLUMI" --destroy "$TEST_DIR/infra.ts" >/dev/null 2>&1
rc=$?
[ $rc -eq 0 ] || { echo "glumi --destroy exited $rc"; exit 1; }

grep -q "pulumi destroy" "$GLUMI_MOCK_LOG" || { echo "Missing pulumi destroy"; exit 1; }
if grep -q "pulumi up" "$GLUMI_MOCK_LOG"; then
    echo "Should not have run pulumi up in destroy mode"; exit 1
fi

# Post-destroy state should still be saved
[ -f "$TEST_DIR/infra.yaml.enc" ] || { echo "Post-destroy state should be saved"; exit 1; }
