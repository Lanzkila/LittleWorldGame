#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "\${BASH_SOURCE[0]}")/../.." && pwd)"
OUTPUT_DIR="$ROOT/data/world"
TOOLS_DIR="$ROOT/tools/sandakan_map"
WORK_DIR="\${TMPDIR:-/tmp}/littleworld-sandakan-osm"
PBF_URL="\${SANDAKAN_OSM_PBF_URL:-https://download.geofabrik.de/asia/malaysia-singapore-brunei-latest.osm.pbf}"
WEST="118.0950"; SOUTH="5.8250"; EAST="118.1450"; NORTH="5.8650"

command -v curl >/dev/null 2>&1 || { echo "ERROR: curl is required." >&2; exit 1; }
command -v osmium >/dev/null 2>&1 || { echo "ERROR: osmium-tool is required. Install with: sudo apt-get install osmium-tool" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: Python 3 is required." >&2; exit 1; }

mkdir -p "$OUTPUT_DIR"
rm -rf "$WORK_DIR"; mkdir -p "$WORK_DIR"
trap 'rm -rf "$WORK_DIR"' EXIT
SOURCE_PBF="$WORK_DIR/malaysia-singapore-brunei.osm.pbf"
CITY_PBF="$WORK_DIR/sandakan-center.osm.pbf"
CITY_XML="$WORK_DIR/sandakan-center.osm"
OUTPUT_JSON="$OUTPUT_DIR/sandakan_city.json"

echo "Downloading the current Geofabrik Malaysia/Singapore/Brunei extract..."
curl --fail --location --retry 3 --retry-delay 2 --connect-timeout 30 "$PBF_URL" --output "$SOURCE_PBF"
test -s "$SOURCE_PBF"

echo "Extracting the Sandakan starter boundary..."
osmium extract --bbox="$WEST,$SOUTH,$EAST,$NORTH" --strategy=complete_ways --overwrite --output="$CITY_PBF" "$SOURCE_PBF"
test -s "$CITY_PBF"

echo "Converting the bounded PBF extract to OSM XML..."
osmium cat --overwrite --output="$CITY_XML" "$CITY_PBF"
test -s "$CITY_XML"

echo "Building optimized 3D city data..."
python3 "$TOOLS_DIR/osm_to_city_json.py" --input "$CITY_XML" --output "$OUTPUT_JSON" --west "$WEST" --south "$SOUTH" --east "$EAST" --north "$NORTH"
python3 "$TOOLS_DIR/validate_city_json.py" "$OUTPUT_JSON"
echo "Sandakan city data ready: $OUTPUT_JSON"
