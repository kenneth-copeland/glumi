#!/bin/sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

"$GLUMI" -p "$TEST_DIR/infra.ts" >/dev/null 2>&1
rc=$?
[ $rc -eq 0 ] || { echo "glumi -p exited $rc"; exit 1; }

grep -q "pulumi preview" "$GLUMI_MOCK_LOG" || { echo "Missing pulumi preview"; exit 1; }
if grep -q "pulumi up" "$GLUMI_MOCK_LOG"; then
    echo "Should not have run pulumi up in preview mode"; exit 1
fi
[ ! -f "$TEST_DIR/infra.yaml.enc" ] || { echo "yaml.enc should not exist after preview"; exit 1; }
