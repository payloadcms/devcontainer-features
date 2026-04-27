#!/usr/bin/env bash
#
# mise-node devcontainer feature — postCreate step.
#
# Runs in the workspace folder after the container is created. Trusts and
# installs the project's mise tools, then runs the appropriate JS package
# manager install based on the lockfile or package.json's `packageManager`
# field.

set -euo pipefail

# Load options written by install.sh.
ENV_FILE="/usr/local/share/mise-node/env"
if [ -f "${ENV_FILE}" ]; then
    # shellcheck disable=SC1090
    . "${ENV_FILE}"
fi

USER_HOME="${MISE_NODE_USER_HOME:-${HOME}}"


# mise was installed per-user; make sure it's discoverable regardless of how
# postCreateCommand was invoked.
export PATH="${USER_HOME}/.local/bin:${USER_HOME}/.local/share/mise/shims:${PATH}"

if ! command -v mise >/dev/null 2>&1; then
    echo "mise-node: ERROR — mise is not on PATH (looked in ${USER_HOME}/.local/bin)."
    exit 1
fi

WORKSPACE="${PWD}"
echo "mise-node: bootstrapping ${WORKSPACE}"

# Trust + install tools declared by the project (mise.toml / .tool-versions).
if [ -f "${WORKSPACE}/mise.toml" ] \
   || [ -f "${WORKSPACE}/.mise.toml" ] \
   || [ -f "${WORKSPACE}/.config/mise.toml" ] \
   || [ -f "${WORKSPACE}/.tool-versions" ]; then
    echo "mise-node: mise trust ${WORKSPACE}"
    mise trust --yes "${WORKSPACE}" || true
    echo "mise-node: mise install"
    mise install --yes
else
    echo "mise-node: no mise config found — skipping 'mise install'."
fi

# Refresh PATH after `mise install` so just-installed shims resolve.
export PATH="${USER_HOME}/.local/share/mise/shims:${PATH}"



if [ ! -f "${WORKSPACE}/package.json" ]; then
    echo "mise-node: no package.json in ${WORKSPACE} — skipping JS install."
    exit 0
fi

detect_pm() {
    [ -f "${WORKSPACE}/pnpm-lock.yaml" ]      && { echo "pnpm"; return; }
    [ -f "${WORKSPACE}/bun.lock" ]            && { echo "bun";  return; }
    [ -f "${WORKSPACE}/bun.lockb" ]           && { echo "bun";  return; }
    [ -f "${WORKSPACE}/yarn.lock" ]           && { echo "yarn"; return; }
    [ -f "${WORKSPACE}/package-lock.json" ]   && { echo "npm";  return; }
    [ -f "${WORKSPACE}/npm-shrinkwrap.json" ] && { echo "npm";  return; }

    # Fall back to package.json's `packageManager` field (corepack convention).
    if command -v node >/dev/null 2>&1; then
        local pm
        pm="$(node -e '
            try {
                const p = require(process.argv[1]).packageManager || "";
                process.stdout.write(p.split("@")[0]);
            } catch (_) {}
        ' "${WORKSPACE}/package.json" 2>/dev/null || true)"
        if [ -n "${pm}" ]; then echo "${pm}"; return; fi
    fi

    echo "npm"
}

PM="$(detect_pm)"
echo "mise-node: detected package manager: ${PM}"

run_install() {
    local pm="$1"
    case "${pm}" in
        pnpm) pnpm install --frozen-lockfile || pnpm install ;;
        bun)  bun install --frozen-lockfile  || bun install  ;;
        yarn) yarn install --immutable       || yarn install ;;
        npm)
            if [ -f "${WORKSPACE}/package-lock.json" ] || [ -f "${WORKSPACE}/npm-shrinkwrap.json" ]; then
                npm ci || npm install
            else
                npm install
            fi
            ;;
        *)
            echo "mise-node: ERROR — unknown package manager '${pm}'."
            return 1
            ;;
    esac
}

if ! command -v "${PM}" >/dev/null 2>&1; then
    echo "mise-node: ERROR — '${PM}' is not on PATH."
    echo "mise-node: declare it in mise.toml / .tool-versions, or pre-install it."
    exit 1
fi

echo "mise-node: ${PM} install in ${WORKSPACE}"
run_install "${PM}"

echo "mise-node: bootstrap complete."
