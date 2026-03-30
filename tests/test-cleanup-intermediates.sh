#!/bin/sh
# After glumi runs, no temp files should remain in the source directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

"$GLUMI" "$TEST_DIR/infra.ts" >/dev/null 2>&1

# Only expected files should remain — no .pulumi_*, .state_*, .tmp.yaml, Pulumi.yaml
unexpected=$(ls -A "$TEST_DIR" | grep -v -E '^(infra\.ts|infra\.yaml\.enc|\.gitignore|\.sops\.yaml|age\.(key|pub)|calls\.log)$')
[ -z "$unexpected" ] || {
    echo "Unexpected files in source dir: $unexpected"
    exit 1
}
