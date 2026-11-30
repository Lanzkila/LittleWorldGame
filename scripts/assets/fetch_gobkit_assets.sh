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
  local expected_sha256="$4"
  local target="$destination/$filename"

  if [[ -s "$target" ]] && [[ "$(head -c 4 "$target")" == "glTF" ]]; then
    local cached_sha
    cached_sha="$(sha256sum "$target" | awk '{print $1}')"
    if [[ "$cached_sha" == "$expected_sha256" ]]; then
      echo "GOBKIT_ASSET_CACHED file=$filename sha256=$cached_sha"
      return
    fi
    rm -f "$target"
    echo "Cached Gobkit model does not match its pinned SHA-256; downloading again: $filename"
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
  if [[ "$digest" != "$expected_sha256" ]]; then
    rm -f "$target"
    echo "::error::Gobkit asset SHA-256 mismatch for $filename (expected $expected_sha256, got $digest)"
    exit 1
  fi
  echo "GOBKIT_ASSET_READY file=$filename bytes=$bytes sha256=$digest"
}

# Companion animals and island wildlife.
download_asset "$ANIMAL_DEST" "Corgi.glb" "$BASE/animal/Corgi.glb" "7137f257c72d7171ae5416dabf1df75b3b4ebfd5cab226354b14dc0ae720cf68"
download_asset "$ANIMAL_DEST" "Doe.glb" "$BASE/animal006/Doe.glb" "7883b74f80d6044f6867370cbff759310989f9c2562177af4d7283b7754ebe7c"
download_asset "$ANIMAL_DEST" "Fox.glb" "$BASE/animal006/Fox.glb" "6b21cee3fbfc1c84510b020d9bc75e69a4f6401e7715109f25fdcce4fe10f6bf"
download_asset "$ANIMAL_DEST" "Hare.glb" "$BASE/animal006/Hare.glb" "3342949e3b124441d4ac8a7bdffd93835c90752bfe0f3b7785a6cdd8f5b99cfb"
download_asset "$ANIMAL_DEST" "Squirrel.glb" "$BASE/animal006/Squirrel.glb" "3ab524a913649fb08cc1fc264173a21ea04363f6f89d0d128eaaaa1ed714676f"
download_asset "$ANIMAL_DEST" "Chick.glb" "$BASE/animal007/Chick.glb" "c74b1e07f052eb4a75b959abe5691cdf937971c18bfc58fab36536a4abf7c090"

# Friendly island residents: gardener and field explorer.
download_asset "$CHARACTER_DEST" "FarmOwner.glb" "$BASE/human017/FarmOwner.glb" "31ee2df5a7ddbdba7ab1c150c89a80b06af825d8e980cabedc5fd7f1b141a7d3"
download_asset "$CHARACTER_DEST" "FarmHand.glb" "$BASE/human017/FarmHand.glb" "743d9ebadde8dfe6bd1cd8e016a85a8abe36bc606bca6fcda67730ddc94cd7e7"

mkdir -p "$ROOT/build/validation"
{
  sha256sum "$ANIMAL_DEST"/*.glb "$CHARACTER_DEST"/*.glb
} | tee "$ROOT/build/validation/gobkit-assets.sha256"

echo "GOBKIT_ASSETS_PASS: 6 rigged animals and 2 rigged NPCs are ready."
