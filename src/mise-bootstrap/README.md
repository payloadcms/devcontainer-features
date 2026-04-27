# mise project bootstrap (`mise-bootstrap`)

Bootstraps a project on container create. The mise binary is provided by the upstream [`ghcr.io/devcontainers-extra/features/mise`](https://github.com/devcontainers-extra/features/tree/main/src/mise) feature (declared as a `dependsOn`, so it's installed automatically). On container create, this feature runs in the workspace folder:

1. `mise trust -y` + `mise install -y` against `mise.toml` / `.tool-versions`.
2. Detects the JS package manager from the lockfile and runs its install.

## Example usage

```jsonc
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/payloadcms/devcontainer-features/mise-bootstrap:1": {}
  }
}
```

With a `mise.toml` (or `.tool-versions`) at the workspace root:

```toml
[tools]
node = "20"
pnpm = "9"
```