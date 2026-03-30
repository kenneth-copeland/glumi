#!/bin/sh
# -s flag should pass the stack name to pulumi
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

"$GLUMI" -s prod "$TEST_DIR/infra.ts" >/dev/null 2>&1

grep -q "prod" "$GLUMI_MOCK_LOG" || {
    echo "Stack 'prod' not found in pulumi calls"
    cat "$GLUMI_MOCK_LOG"
    exit 1
}
