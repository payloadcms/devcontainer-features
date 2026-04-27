#!/usr/bin/env bash
# Tests for the mise-bootstrap devcontainer feature.
#
# This feature only ships postCreate.sh and depends on the upstream mise
# feature for the mise binary itself.

set -e

# shellcheck disable=SC1091
source dev-container-features-test-lib

POSTCREATE="/usr/local/share/mise-bootstrap/postCreate.sh"

check "postCreate.sh exists"  test -x "${POSTCREATE}"
check "mise on PATH"          bash -lc "command -v mise"
check "mise --version"        bash -lc "mise --version"

reportResults
