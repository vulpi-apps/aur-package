# Vulpi — Arch Linux AUR Packages

[![CI](https://github.com/vulpi-apps/aur-package/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/vulpi-apps/aur-package/actions/workflows/ci.yml)
[![AUR vulpi](https://img.shields.io/aur/version/vulpi?style=flat&color=1793D1&label=AUR%20vulpi)](https://aur.archlinux.org/packages/vulpi)
[![AUR vulpi-bin](https://img.shields.io/aur/version/vulpi-bin?style=flat&color=1793D1&label=AUR%20vulpi-bin)](https://aur.archlinux.org/packages/vulpi-bin)
[![Vulpi Release](https://img.shields.io/github/v/release/vulpi-apps/vulpi?include_prereleases&style=flat&color=EA580C&label=vulpi)](https://github.com/vulpi-apps/vulpi/releases/latest)

Official GitHub repository and CI mirror for the Arch Linux AUR definitions of
the [Vulpi](https://github.com/vulpi-apps/vulpi) CLI.

| Package | Type | Architecture | Command |
|---------|------|--------------|---------|
| `vulpi` | Source build (`vlang`) | `x86_64`, `aarch64` | `yay -S vulpi` |
| `vulpi-bin` | Prebuilt binary tarball | `x86_64`, `aarch64` | `yay -S vulpi-bin` |

Both packages provide `vulpi` and conflict with each other — install one.

## Install

With [yay](https://github.com/Jguer/yay) or [paru](https://github.com/Morganamilo/paru):

```bash
yay -S vulpi-bin   # prebuilt binary (faster, no vlang compiler needed)
yay -S vulpi       # build from source (requires vlang)
```

## Local Build & Verification

```bash
cd vulpi-bin
makepkg -si
vulpi info
vulpi --help
```

## Automated Release Sync & AUR Publishing

[`.github/workflows/sync-release.yml`](.github/workflows/sync-release.yml)
triggers on `repository_dispatch` (`new-release`), a daily `schedule`, or
manual `workflow_dispatch` (defaulting to `latest`), updates both `vulpi` and
`vulpi-bin` (including `aarch64` binary sources), regenerates `.SRCINFO` inside
`archlinux:latest`, and opens a release PR from `release/<version>`.

### External AUR Registration Status

- Both [`vulpi`](https://aur.archlinux.org/packages/vulpi) and
  [`vulpi-bin`](https://aur.archlinux.org/packages/vulpi-bin) are live on
  `aur.archlinux.org`.
- When `AUR_SSH_PRIVATE_KEY` is configured in repository/organization secrets,
  `sync-release.yml` also pushes updates directly to
  `ssh://aur@aur.archlinux.org/<pkg>.git`.
