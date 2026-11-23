#!/usr/bin/env bash
# Install a bhc release for this runner and put it on PATH. bhc finds its
# runtime libraries in lib/ next to the binary, so the archive is unpacked
# as it is.
#
# Environment: BHC_VERSION ("latest" or a version, with or without "v"),
# GH_TOKEN (for the GitHub API). Writes the `version` and `path` outputs.
set -euo pipefail

repo=arcanist-sh/bhc

version="${BHC_VERSION:-latest}"
if [ "$version" = latest ]; then
  version=$(curl -fsSL --retry 3 \
    -H "Accept: application/vnd.github+json" \
    ${GH_TOKEN:+-H "Authorization: Bearer $GH_TOKEN"} \
    "https://api.github.com/repos/$repo/releases/latest" \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1)
  [ -n "$version" ] || { echo "::error::could not find the latest bhc release"; exit 1; }
fi
version="${version#v}"

case "$RUNNER_OS/$RUNNER_ARCH" in
  Linux/X64) target=x86_64-linux ;;
  macOS/ARM64) target=aarch64-darwin ;;
  *) echo "::error::bhc has no release for $RUNNER_OS/$RUNNER_ARCH (it ships Linux x64 and macOS ARM64)"; exit 1 ;;
esac

asset="bhc-$target.tar.gz"
dest="${RUNNER_TOOL_CACHE:-$RUNNER_TEMP}/bhc/$version/$target"
if [ ! -x "$dest/bhc" ]; then
  work=$(mktemp -d)
  base="https://github.com/$repo/releases/download/v$version"
  echo "Downloading bhc $version ($asset)"
  curl -fsSL --retry 3 -o "$work/$asset" "$base/$asset"
  curl -fsSL --retry 3 -o "$work/SHA256SUMS.txt" "$base/SHA256SUMS.txt"
  # Older releases (up to 0.2.29) list each archive under its build
  # directory, "bhc-x86_64-linux/bhc-x86_64-linux.tar.gz"; match on the file
  # name either way.
  expected=$(awk -v a="$asset" '{ f = $2; sub(/^\*/, "", f); sub(/.*\//, "", f) } f == a { print $1; exit }' "$work/SHA256SUMS.txt")
  if command -v sha256sum >/dev/null; then
    actual=$(sha256sum "$work/$asset" | awk '{print $1}')
  else
    actual=$(shasum -a 256 "$work/$asset" | awk '{print $1}')
  fi
  if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
    echo "::error::checksum mismatch for $asset: expected '${expected}', got $actual"
    exit 1
  fi
  mkdir -p "$dest"
  tar -xzf "$work/$asset" -C "$dest"
  rm -rf "$work"
fi

echo "$dest" >> "$GITHUB_PATH"
echo "version=$version" >> "$GITHUB_OUTPUT"
echo "path=$dest" >> "$GITHUB_OUTPUT"
echo "Installed bhc $version ($target)"
