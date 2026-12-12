# Vulpi — Arch Linux AUR Packages

Official GitHub repository and CI mirror for the Arch Linux AUR definitions of
the [Vulpi](https://github.com/vulpi-apps/vulpi) CLI.

| Package | Type | Architecture | Command |
|---------|------|--------------|---------|
| `vulpi` | Source build (`vlang`) | `x86_64`, `aarch64` | `yay -S vulpi` |
| `vulpi-bin` | Prebuilt binary tarball | `x86_64` (`aarch64` planned for `v0.14.0+`) | `yay -S vulpi-bin` |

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
updates both `vulpi` and `vulpi-bin` (including `aarch64` binary sources when
published in `v0.14.0+`), regenerates `.SRCINFO` inside `archlinux:latest`, and
opens a release PR from `release/<version>`.

### External AUR Registration Status

- Publishing packages to `aur.archlinux.org` requires the packages (`vulpi` and
  `vulpi-bin`) to be pushed over AUR SSH and `AUR_SSH_PRIVATE_KEY` to be
  configured in repository/organization secrets.
- As of initial scaffolding (`v0.13.0`), `vulpi` and `vulpi-bin` are not yet
  published on `aur.archlinux.org`, and `AUR_SSH_PRIVATE_KEY` is not yet stored
  in `vulpi-apps` GitHub Actions secrets. Once configured, `sync-release.yml`
  supports pushing updates to `ssh://aur@aur.archlinux.org/<pkg>.git`.
