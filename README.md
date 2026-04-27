# Payload devcontainer features

A collection of [devcontainer features](https://containers.dev/implementors/features/) published to `ghcr.io/payloadcms/devcontainer-features`.

## Features

| Feature | Reference |
| --- | --- |
| [mise-bootstrap](src/mise-bootstrap) | `ghcr.io/payloadcms/devcontainer-features/mise-bootstrap:1` |

## Usage

Reference a feature in your `.devcontainer/devcontainer.json`:

```jsonc
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/payloadcms/devcontainer-features/mise-bootstrap:1": {}
  }
}
```

## Repo layout

```
src/<feature-id>/
  devcontainer-feature.json   # feature manifest (id, version, options)
  install.sh                  # runs as root in the container at build time
test/<feature-id>/
  test.sh                     # runs in a freshly built devcontainer
.github/workflows/
  release.yaml                # publishes features to ghcr.io on push to main
  test.yaml                   # runs feature tests on PRs
```