#!/usr/bin/env bash
# Sync the pinned DuckStation preview AppImage version and hash.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

file=nix/package.nix
api=repos/stenzek/duckstation/releases/tags/preview
asset_name=DuckStation-x64.AppImage

release=$(gh api "$api")
version=$(jq -er '"preview-" + (.updated_at | sub("Z$"; "") | gsub("[T:]"; "-"))' <<<"$release")
current=$(grep -oE '^\s*version = "[^"]+"' "$file" | head -n1 | sed -E 's/.*"([^"]+)"/\1/')

asset_url=$(jq -er --arg name "$asset_name" \
  'first(.assets[] | select(.name == $name) | .browser_download_url)' \
  <<<"$release")

if [[ "$current" == "$version" ]]; then
  echo "already at $version"
  exit 0
fi

hash=$(nix store prefetch-file --json "$asset_url" | jq -er .hash)

sed -i -E "0,/^([[:space:]]*version = \")[^\"]+(\";)/s||\1$version\2|" "$file"
sed -i -E "0,/^([[:space:]]*hash = \")[^\"]+(\";)/s||\1$hash\2|" "$file"

echo "synced DuckStation $version ($hash)"
