#!/usr/bin/env bash
# Tests for the mise-node devcontainer feature (default options).
#
# The feature itself doesn't install Node — that's the project's job via
# mise.toml / .tool-versions and runs in postCreate. Here we just verify
# that mise is on PATH, the postCreate script is shipped and executable,
# and running it against an empty workspace exits cleanly.

set -e

# shellcheck disable=SC1091
source dev-container-features-test-lib

POSTCREATE="/usr/local/share/mise-node/postCreate.sh"

check "mise on PATH"           bash -lc "command -v mise"
check "mise --version"         bash -lc "mise --version"
check "postCreate.sh exists"   test -x "${POSTCREATE}"
check "postCreate env exists"  test -f /usr/local/share/mise-node/env
check "postCreate no-op runs"  bash -lc "cd /tmp && ${POSTCREATE}"
check "profile.d activates"    bash -lc 'env -i HOME=$HOME PATH=/usr/bin:/bin bash -lc "command -v mise"'

reportResults
