#!/bin/sh
# When .yaml.enc exists, glumi should decrypt and import it
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/helpers.sh"
setup_test_env
trap cleanup_test_env EXIT

echo "export const handler = () => {};" > "$TEST_DIR/infra.ts"

# Create a real SOPS-encrypted state file
echo "previous: state" > "$TEST_DIR/infra.plain.yaml"
sops --encrypt "$TEST_DIR/infra.plain.yaml" > "$TEST_DIR/infra.yaml.enc"
rm "$TEST_DIR/infra.plain.yaml"

"$GLUMI" "$TEST_DIR/infra.ts" >/dev/null 2>&1

grep -q "pulumi stack import" "$GLUMI_MOCK_LOG" || {
    echo "Missing stack import when existing state present"
    cat "$GLUMI_MOCK_LOG"
    exit 1
}
