#!/bin/sh
# Shared setup for glumi integration tests.
# Source this file, then call setup_test_env and cleanup_test_env.

setup_test_env() {
    TEST_DIR=$(mktemp -d "${TMPDIR:-/tmp}/glumi-test.XXXXXX")
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

    # Generate throwaway age key (public key goes to stderr)
    AGE_PUB=$(age-keygen -o "$TEST_DIR/age.key" 2>&1 | grep "Public key:" | awk '{print $NF}')

    # Configure SOPS to use the throwaway key
    export SOPS_AGE_KEY_FILE="$TEST_DIR/age.key"
    cat > "$TEST_DIR/.sops.yaml" <<SOPSYAML
creation_rules:
  - age: '$AGE_PUB'
SOPSYAML

    # Tell glumi where to find .sops.yaml (avoids symlink traversal issues)
    export GLUMI_SOPS_CONFIG="$TEST_DIR/.sops.yaml"

    # Mock pulumi, real sops and yq
    export GLUMI_PULUMI="${SCRIPT_DIR}/mocks/pulumi"
    export GLUMI_MOCK_LOG="$TEST_DIR/calls.log"
}

cleanup_test_env() {
    rm -rf "$TEST_DIR"
}
