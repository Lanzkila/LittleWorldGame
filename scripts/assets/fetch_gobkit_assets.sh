#!/usr/bin/env bash
set -euo pipefail

# Gobkit CC0 1.0 rigged GLB models used by Little World.
# Assets are fetched during project import/build and bundled in the APK. Gameplay stays offline.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BASE="https://gobkit.com/freebies"
ANIMAL_DEST="$ROOT/assets/external/gobkit/animals"
CHARACTER_DEST="$ROOT/assets/external/gobkit/characters"
mkdir -p "$ANIMAL_DEST" "$CHARACTER_DEST"

download_asset() {
  local destination="$1"
  local filename="$2"
  local source_url="$3"
  local target="$destination/$filename"

  if [[ -s "$target" ]] && [[ "$(head -c 4 "$target")" == "glTF" ]]; then
    local cached_sha
    cached_sha="$(sha256sum "$target" | awk '{print $1}')"
    echo "GOBKIT_ASSET_CACHED file=$filename sha256=$cached_sha"
    return
  fi

  echo "Downloading Gobkit CC0 model: $filename"
  curl --fail --location --silent --show-error --retry 3 \
    --connect-timeout 20 --max-time 180 "$source_url" --output "$target"

  if [[ ! -s "$target" ]] || [[ "$(head -c 4 "$target")" != "glTF" ]]; then
    rm -f "$target"
    echo "::error::Downloaded file is not a valid binary GLB container: $filename"
    exit 1
  fi

  local bytes
  local digest
  bytes="$(wc -c < "$target" | tr -d ' ')"
  digest="$(sha256sum "$target" | awk '{print $1}')"
  echo "GOBKIT_ASSET_READY file=$filename bytes=$bytes sha256=$digest"
}

# Companion animals and island wildlife.
download_asset "$ANIMAL_DEST" "Corgi.glb" "$BASE/animal/Corgi.glb"
download_asset "$ANIMAL_DEST" "Doe.glb" "$BASE/animal006/Doe.glb"
download_asset "$ANIMAL_DEST" "Fox.glb" "$BASE/animal006/Fox.glb"
download_asset "$ANIMAL_DEST" "Hare.glb" "$BASE/animal006/Hare.glb"
download_asset "$ANIMAL_DEST" "Squirrel.glb" "$BASE/animal006/Squirrel.glb"
download_asset "$ANIMAL_DEST" "Chick.glb" "$BASE/animal007/Chick.glb"

# Friendly island residents: gardener and field explorer.
download_asset "$CHARACTER_DEST" "FarmOwner.glb" "$BASE/human017/FarmOwner.glb"
download_asset "$CHARACTER_DEST" "FarmHand.glb" "$BASE/human017/FarmHand.glb"

mkdir -p "$ROOT/build/validation"
{
  sha256sum "$ANIMAL_DEST"/*.glb "$CHARACTER_DEST"/*.glb
} | tee "$ROOT/build/validation/gobkit-assets.sha256"

echo "GOBKIT_ASSETS_PASS: 6 rigged animals and 2 rigged NPCs are ready."
