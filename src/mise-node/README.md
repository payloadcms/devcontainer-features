# mise + Node project bootstrap (`mise-node`)

Installs [mise](https://mise.jdx.dev). When the container is created, runs `mise trust` + `mise install` against the workspace and then runs the project's JS package manager install.

The project is the source of truth for which tools (Node, pnpm, bun, etc.) get installed — declare them in `mise.toml` or `.tool-versions`. This feature does **not** pin a Node version itself.

## Example usage

```jsonc
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/payloadcms/devcontainer-features/mise-node:1": {}
  }
}
```

With a `mise.toml` at the workspace root:

```toml
[tools]
node = "20"
pnpm = "9"
```

After container create the workspace will have Node 20 + pnpm 9 installed by mise, and `pnpm install` will have been run.

## Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `miseVersion` | string | `latest` | Version of mise to install. Use `latest` or a specific release like `v2025.1.0`. |
| `skipBootstrap` | boolean | `false` | If `true`, skip the `mise install` + package-manager install on container create. |
| `packageManager` | enum | `auto` | One of `auto`, `pnpm`, `yarn`, `npm`, `bun`, or `none`. `none` runs `mise install` but skips the JS install. |

## How package manager auto-detection works

In order:

1. `pnpm-lock.yaml` → pnpm
2. `bun.lock` / `bun.lockb` → bun
3. `yarn.lock` → yarn
4. `package-lock.json` / `npm-shrinkwrap.json` → npm
5. `package.json#packageManager` field (corepack convention)
6. Fallback: npm

Each manager runs in frozen-lockfile mode and falls back to a regular install if that fails (e.g. lockfile out of sync).

## What the install step does

- Installs `curl`, `ca-certificates`, `git`, `xz-utils` if missing.
- Installs `mise` to `~/.local/bin/mise` for the remote user via `https://mise.run`.
- Adds `eval "$(mise activate <shell>)"` to `~/.bashrc` and `~/.zshrc`.
- Writes `/etc/profile.d/mise-node.sh` so login shells and scripts pick up `~/.local/bin` and `~/.local/share/mise/shims` on `PATH`.
- Ships `/usr/local/share/mise-node/postCreate.sh`, registered as the feature's `postCreateCommand`.

## What postCreate does

In the workspace folder:

1. `mise trust --yes` + `mise install --yes` if there's a `mise.toml`, `.mise.toml`, `.config/mise.toml`, or `.tool-versions`.
2. If a `package.json` exists, picks a package manager (see above) and runs its install.
