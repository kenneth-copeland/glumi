#!/bin/sh
# When no .yaml.enc exists, glumi should NOT try to decrypt/import
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

"$GLUMI" "$TEST_DIR/infra.ts" >/dev/null 2>&1

if grep -q "pulumi stack import" "$GLUMI_MOCK_LOG"; then
    echo "Should not import when no state exists"; exit 1
fi
