#!/usr/bin/env bash
set -euo pipefail

# Fetch a pinned, hash-verified subset of Quaternius' CC0 Ultimate Animated Animal Pack.
# GLB files include the animal skeleton and animation clips; they are bundled offline.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DEST="$ROOT/assets/external/quaternius/ultimate_animated_animals"
BASE="https://raw.githubusercontent.com/trebeljahr/quaternius-showcase/0128ca510d653bb04d6d1e4885bd8890b5050b4f/public/glb/animals_pack"
mkdir -p "$DEST"

download_asset() {
  local file="$1"
  local expected_git_blob="$2"
  local target="$DEST/$file"
  if [[ -s "$target" ]] && [[ "$(git hash-object "$target")" == "$expected_git_blob" ]]; then
    return
  fi

  echo "Downloading Quaternius animated animal: $file"
  curl --fail --location --silent --show-error --retry 3 "$BASE/$file" --output "$target"
  local actual_git_blob
  actual_git_blob="$(git hash-object "$target")"
  if [[ "$actual_git_blob" != "$expected_git_blob" ]]; then
    rm -f "$target"
    echo "::error::Animal asset hash mismatch for $file (expected $expected_git_blob, got $actual_git_blob)"
    exit 1
  fi
}

download_asset "Deer.glb" "0c1a5a5d55ec13ca7899dd3a57256724cd9fca4e"
download_asset "Fox.glb" "4b9e53701955206f394e3ebfd12831d74e0e3d31"
download_asset "ShibaInu.glb" "021a72f7b781bf7a0e62a6000966c253970e5897"

echo "Quaternius animated animal GLB models are ready in $DEST"
