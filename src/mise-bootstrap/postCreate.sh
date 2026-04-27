#!/usr/bin/env bash
# postCreateCommand body
set -euo pipefail

# Tools pinned by mise.toml / .tool-versions at the repo root.
mise trust -y
mise install -y

if [ ! -f package.json ]; then
    echo "mise-bootstrap: no package.json — done."
    exit 0
fi

detect_pm() {
    [ -f pnpm-lock.yaml ]      && { echo pnpm; return; }
    [ -f bun.lock ]            && { echo bun;  return; }
    [ -f bun.lockb ]           && { echo bun;  return; }
    [ -f yarn.lock ]           && { echo yarn; return; }
    [ -f package-lock.json ]   && { echo npm;  return; }
    [ -f npm-shrinkwrap.json ] && { echo npm;  return; }
    echo npm
}

PM="$(detect_pm)"
echo "mise-bootstrap: package manager: ${PM}"

case "${PM}" in
    pnpm)
        # Project-local pnpm store inside node_modules so named-volume mounts
        # of node_modules don't lose the cache.
        mise exec -- pnpm config set store-dir "$(pwd)/node_modules/.pnpm-store"

        # PNPM_HOME holds globally-installed pnpm bins; ensure it's on PATH.
        export PNPM_HOME="$HOME/.local/share/pnpm"
        export PATH="$PNPM_HOME:$PATH"
        mkdir -p "$PNPM_HOME"

        # node-gyp globally so native deps (e.g. sqlite) can build
        # against newer Node releases that ship without prebuilt binaries.
        mise exec -- pnpm add -g node-gyp

        mise exec -- pnpm install --config.confirm-modules-purge=false
        ;;
    bun)  mise exec -- bun install ;;
    yarn) mise exec -- yarn install ;;
    npm)
        if [ -f package-lock.json ] || [ -f npm-shrinkwrap.json ]; then
            mise exec -- npm ci
        else
            mise exec -- npm install
        fi
        ;;
esac
