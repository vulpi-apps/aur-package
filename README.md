# Vulpi — Arch Linux AUR Packages

[![CI](https://github.com/vulpi-apps/aur-package/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/vulpi-apps/aur-package/actions/workflows/ci.yml)
[![AUR vulpi](https://img.shields.io/aur/version/vulpi?style=flat&color=1793D1&label=AUR%20vulpi)](https://aur.archlinux.org/packages/vulpi)
[![AUR vulpi-bin](https://img.shields.io/aur/version/vulpi-bin?style=flat&color=1793D1&label=AUR%20vulpi-bin)](https://aur.archlinux.org/packages/vulpi-bin)
[![Vulpi Release](https://img.shields.io/github/v/release/vulpi-apps/vulpi?include_prereleases&style=flat&color=EA580C&label=vulpi)](https://github.com/vulpi-apps/vulpi/releases/latest)

Official GitHub repository and CI mirror for the Arch Linux AUR definitions of
the [Vulpi](https://github.com/vulpi-apps/vulpi) CLI.

| Package | Type | Architecture | Command |
|---------|------|--------------|---------|
| `vulpi` | Source build (pinned V compiler) | `x86_64`, `aarch64` | `yay -S vulpi` |
| `vulpi-bin` | Prebuilt binary tarball | `x86_64`, `aarch64` | `yay -S vulpi-bin` |

Both packages provide `vulpi` and conflict with each other — install one.

## Install

With [yay](https://github.com/Jguer/yay) or [paru](https://github.com/Morganamilo/paru):

```bash
yay -S vulpi-bin   # prebuilt binary (faster, no vlang compiler needed)
yay -S vulpi       # build from source (bootstraps the pinned V compiler; takes a few minutes)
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

### Checksum verification

- `vulpi-bin`: checksums come only from the release's signed `SHA256SUMS`.
  `scripts/verify-release.sh` (used by the sync workflow and by CI) fails closed
  unless `SHA256SUMS` verifies against its Sigstore bundle (cosign keyless,
  signer is the `vulpi` release workflow), each archive matches `SHA256SUMS`,
  and each archive's Sigstore bundle and SLSA provenance verify
  (`gh attestation verify`). CI re-verifies the committed checksums on every PR.
  To check by hand (needs `gh` and `cosign`):
  `scripts/verify-release.sh v0.16.11 vulpi-cli-v0.16.11-linux-x86_64.tar.gz`.
- `vulpi` (source): the V compiler is built from the exact commit pinned in the
  release pipeline (`V_PIN` in vulpi's release workflow), bootstrapped offline
  from the matching pinned `vlang/vc` snapshot (`make local=1`), rather than the
  rolling distro `vlang` package. The sync workflow and CI fail if `_vcommit`
  drifts from `V_PIN` of the packaged release; bump `_vcommit`/`_vccommit` and
  their checksums in `.github/workflows/sync-release.yml` first.
  The source tarball is GitHub's archive of the release tag, which is not
  covered by `SHA256SUMS`; its digest is recorded at sync time and checked by
  `makepkg`, but it is not independently signed.

### External AUR Registration Status

- Both [`vulpi`](https://aur.archlinux.org/packages/vulpi) and
  [`vulpi-bin`](https://aur.archlinux.org/packages/vulpi-bin) are live on
  `aur.archlinux.org`.
- When `AUR_SSH_PRIVATE_KEY` is configured in repository/organization secrets,
  `sync-release.yml` also pushes updates directly to
  `ssh://aur@aur.archlinux.org/<pkg>.git`.
