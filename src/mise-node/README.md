
# mise + Node project bootstrap (mise-node)

Installs mise (https://mise.jdx.dev). On container create, runs `mise trust` + `mise install` in the workspace, detects the JS package manager (pnpm / yarn / npm / bun) from the lockfile or package.json, and runs the corresponding install.

## Example Usage

```json
"features": {
    "ghcr.io/payloadcms/devcontainer-features/mise-node:1": {}
}
```





---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/payloadcms/devcontainer-features/blob/main/src/mise-node/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
