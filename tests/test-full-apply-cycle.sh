#!/bin/sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

"$GLUMI" "$TEST_DIR/infra.ts" >/dev/null 2>&1
rc=$?
[ $rc -eq 0 ] || { echo "glumi exited $rc"; cat "$GLUMI_MOCK_LOG" 2>/dev/null; exit 1; }

# .yaml.enc should exist and be SOPS-encrypted
[ -f "$TEST_DIR/infra.yaml.enc" ] || { echo "infra.yaml.enc not created"; exit 1; }
grep -q "sops" "$TEST_DIR/infra.yaml.enc" || { echo "Output doesn't look SOPS-encrypted"; exit 1; }

# Should be decryptable back to valid YAML
sops --input-type yaml --output-type yaml --decrypt "$TEST_DIR/infra.yaml.enc" >/dev/null 2>&1 || {
    echo "Cannot decrypt infra.yaml.enc with test key"
    exit 1
}

# Verify pulumi call sequence
grep -q "pulumi login" "$GLUMI_MOCK_LOG" || { echo "Missing pulumi login"; exit 1; }
grep -q "pulumi up" "$GLUMI_MOCK_LOG" || { echo "Missing pulumi up"; exit 1; }
grep -q "pulumi stack export" "$GLUMI_MOCK_LOG" || { echo "Missing stack export"; exit 1; }
