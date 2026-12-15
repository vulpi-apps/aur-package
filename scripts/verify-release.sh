#!/usr/bin/env bash
# Download and cryptographically verify a vulpi release, then print
# "<sha256>  <asset>" lines (SHA256SUMS format) for the requested assets.
#
# Usage: scripts/verify-release.sh <tag> <asset-name>...
#
# Verification performed, fail closed on any error:
#   1. SHA256SUMS is verified with its Sigstore bundle (cosign keyless; the
#      signer must be the vulpi release workflow run by GitHub Actions).
#   2. Every requested archive is verified against SHA256SUMS (sha256sum -c).
#   3. Every requested archive's own Sigstore bundle is verified with cosign.
#   4. Every requested archive's SLSA build provenance is verified with
#      `gh attestation verify`.
# Digests are therefore never taken from a bare download of the archive.
#
# Requires: gh (authenticated via GH_TOKEN), cosign, sha256sum.
# Env: VULPI_REPO (default vulpi-apps/vulpi), VERIFY_DIR (keep downloads).
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "usage: $0 <tag> <asset-name>..." >&2
  exit 2
fi

tag="$1"
shift
repo="${VULPI_REPO:-vulpi-apps/vulpi}"
issuer="https://token.actions.githubusercontent.com"
escaped_repo="${repo//./[.]}"
identity_re="^https://github[.]com/${escaped_repo}/[.]github/workflows/release[.]yml@"

if ! [[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+([-.][0-9A-Za-z.-]+)?$ ]]; then
  echo "invalid tag: $tag" >&2
  exit 2
fi
for tool in gh cosign sha256sum; do
  command -v "$tool" >/dev/null || { echo "missing required tool: $tool" >&2; exit 2; }
done

workdir="${VERIFY_DIR:-$(mktemp -d)}"
mkdir -p "$workdir"
if [[ -z "${VERIFY_DIR:-}" ]]; then
  trap 'rm -rf "$workdir"' EXIT
fi

patterns=(-p SHA256SUMS -p SHA256SUMS.sigstore.json)
for asset in "$@"; do
  [[ "$asset" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "invalid asset name: $asset" >&2; exit 2; }
  patterns+=(-p "$asset" -p "${asset}.sigstore.json")
done
gh release download "$tag" -R "$repo" -D "$workdir" --clobber "${patterns[@]}" >&2

verify_bundle() {
  cosign verify-blob \
    --bundle "$1.sigstore.json" \
    --certificate-identity-regexp "$identity_re" \
    --certificate-oidc-issuer "$issuer" \
    "$1" >&2
}

(cd "$workdir" && verify_bundle SHA256SUMS)

for asset in "$@"; do
  [[ -f "$workdir/$asset" ]] || { echo "asset not found in release $tag: $asset" >&2; exit 1; }
  grep -F -- "  ${asset}" "$workdir/SHA256SUMS" | awk -v a="$asset" '$2 == a' > "$workdir/$asset.sum"
  [[ "$(wc -l < "$workdir/$asset.sum")" -eq 1 ]] || { echo "$asset missing from SHA256SUMS" >&2; exit 1; }
  (cd "$workdir" && sha256sum -c "$asset.sum" >&2)
  (cd "$workdir" && verify_bundle "$asset")
  gh attestation verify "$workdir/$asset" \
    --repo "$repo" \
    --signer-workflow "${repo}/.github/workflows/release.yml" >&2
  cat "$workdir/$asset.sum"
done
