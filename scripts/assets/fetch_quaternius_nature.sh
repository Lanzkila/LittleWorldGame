#!/usr/bin/env bash
set -euo pipefail

# Fetch a small, pinned subset of Quaternius' CC0 Stylized Nature MegaKit.
# The art is bundled into the game at export time; no runtime network access.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DEST="$ROOT/assets/external/quaternius/stylized_nature"
BASE="https://raw.githubusercontent.com/tilakpatell/tilakverse-assets/85064399bbdacc0e8cc50807179490314bc4ff1c/quaternius/stylized-nature-megakit/glTF"
mkdir -p "$DEST"

download_asset() {
  local file="$1"
  local expected_git_blob="$2"
  local target="$DEST/$file"
  if [[ -s "$target" ]] && [[ "$(git hash-object "$target")" == "$expected_git_blob" ]]; then
    return
  fi

  echo "Downloading Quaternius nature asset: $file"
  curl --fail --location --silent --show-error --retry 3 "$BASE/$file" --output "$target"
  local actual_git_blob
  actual_git_blob="$(git hash-object "$target")"
  if [[ "$actual_git_blob" != "$expected_git_blob" ]]; then
    rm -f "$target"
    echo "::error::Asset hash mismatch for $file (expected $expected_git_blob, got $actual_git_blob)"
    exit 1
  fi
}

# Trees: three distinct silhouettes so the island does not repeat one primitive canopy.
download_asset "CommonTree_1.gltf" "29d47d261ba1920b05d2a19724273d311bef6f75"
download_asset "CommonTree_1.bin" "75aa9558adab7ca8405e90098d305b6db6bdd425"
download_asset "Birch_1.gltf" "6068a2531bf329df33364ea90b2a0f4fa2a7621f"
download_asset "Birch_1.bin" "27afcfe6aa2fd7bf96aeb29eadfc043d04b85a66"
download_asset "CherryBlossom_1.gltf" "9e3227aa6679daa25c36fa71645e5ca128474f64"
download_asset "CherryBlossom_1.bin" "7a16f7b718f0e7c426863e170eaca4e85d039128"

# Low vegetation, flowers, rocks, grass, mushrooms and a natural footpath.
download_asset "Bush_Common_Flowers.gltf" "da4f574cbe737ab818bbb7b9a98422bddff0faf5"
download_asset "Bush_Common_Flowers.bin" "9b3949d7b608f0df90082c83d26c21dea72f8e68"
download_asset "Fern_1.gltf" "2be91c742acf0c19f6b5a5195ac5070e9dbd56b2"
download_asset "Fern_1.bin" "8712382dcdcf5a335e0bba000060acf285e918a0"
download_asset "Flower_1_Group.gltf" "6b0231ca7bf169054ee3d1af64d7fe86b63d5cad"
download_asset "Flower_1_Group.bin" "b25c0c60bc105b2ca8380d3c92bc99ee82eaf7b6"
download_asset "Rock_Medium_1.gltf" "9771563167e576958cfd3815aaf30503dea3435a"
download_asset "Rock_Medium_1.bin" "3b8d132a71b30b62787e206ee6b517097370267a"
download_asset "Grass_Common_Short.gltf" "ae463641600b0da02b8ced864e79e33a84138e60"
download_asset "Grass_Common_Short.bin" "82f7730d7cad83a4ebdeab3810d18ea2c0b0f8a8"
download_asset "Mushroom_Common.gltf" "3d660b26bdf9a7f6cce9e7ca70d7365d799b92cd"
download_asset "Mushroom_Common.bin" "b99724f959a5cb70937d8c6f830484d13e04b100"
download_asset "RockPath_Round_Small_1.gltf" "b28029fce447d47109fb6fcdee3da966bfd07333"
download_asset "RockPath_Round_Small_1.bin" "672cd2b01200efdc25588c7caea9110a2f9c2a23"

# Shared, textured materials used by the selected models.
download_asset "Bark_NormalTree.png" "5f4779bb5ac4b2ca0e4fde10fbe978618701f50a"
download_asset "Bark_NormalTree_Normal.png" "4340b4ceb503c159f3971661c32837d62594c437"
download_asset "Leaves_NormalTree_C.png" "2be63afb03ebca66cedd7a10bb1ea1a39c41851d"
download_asset "Bark_BirchTree.png" "9c2dca2a77df0315a20bd7bf0ed32132bbf13037"
download_asset "Bark_BirchTree_Normal.png" "fd69de80311d6549d103d99b585d4791e58bbf73"
download_asset "Leaves_Birch_C.png" "72a137b4774cf414f7ecaa1d0b211fe0f69f40d8"
download_asset "Leaves_CherryBlossom_C.png" "9ca48ed3a55b5222f30cabb8de7e1dea9489f8ee"
download_asset "Flowers.png" "82204190bd75bbaac6965f6d6e666191ae6b1c12"
download_asset "Leaves.png" "e2bd85a2af2d72434f1417bd401b73f86e7b4e7c"
download_asset "Rocks_Diffuse.png" "fff5ca5c5df17ac2b1166ff14ffbd26306558d2d"
download_asset "Grass.png" "b401c27a22716d76e28a5c29a08c67ded76f437c"
download_asset "Mushrooms.png" "c5d11a30eba20a5659dfbffe8203c7b7d0dd60c5"
download_asset "PathRocks_Diffuse.png" "02bf5f5fdef2c7c0363b259254bb724284c24924"

echo "Quaternius Stylized Nature assets are ready in $DEST"
