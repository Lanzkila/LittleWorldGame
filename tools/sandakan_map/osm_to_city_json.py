#!/usr/bin/env python3
"""Convert a bounded OSM XML extract into compact, streamed Godot city chunks."""
from __future__ import annotations
import argparse
import json
import math
import re
import sys
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ORIGIN_LAT = 5.84020
ORIGIN_LON = 118.11790
METERS_PER_DEGREE = 111_320.0
DEFAULT_CHUNK_SIZE = 256.0
ROAD_WIDTHS = {
    "motorway": 13.0, "motorway_link": 8.0, "trunk": 11.0, "trunk_link": 7.0,
    "primary": 10.0, "primary_link": 7.0, "secondary": 8.5, "secondary_link": 6.5,
    "tertiary": 7.0, "tertiary_link": 6.0, "unclassified": 6.0, "residential": 6.0,
    "living_street": 5.0, "service": 4.0, "track": 3.5, "pedestrian": 3.5,
    "footway": 2.0, "path": 1.8, "steps": 1.8, "cycleway": 2.2,
}
POI_TAGS = ("amenity", "shop", "tourism", "historic", "leisure", "public_transport")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--west", required=True, type=float)
    parser.add_argument("--south", required=True, type=float)
    parser.add_argument("--east", required=True, type=float)
    parser.add_argument("--north", required=True, type=float)
    parser.add_argument("--chunk-size", type=float, default=DEFAULT_CHUNK_SIZE)
    return parser.parse_args()


def in_bounds(lat: float, lon: float, bounds: tuple[float, float, float, float]) -> bool:
    west, south, east, north = bounds
    return west <= lon <= east and south <= lat <= north


def to_world(lat: float, lon: float) -> tuple[float, float]:
    x = (lon - ORIGIN_LON) * METERS_PER_DEGREE * math.cos(math.radians(ORIGIN_LAT))
    z = -(lat - ORIGIN_LAT) * METERS_PER_DEGREE
    return round(x, 2), round(z, 2)


def parse_positive_number(value: str | None) -> float | None:
    if not value:
        return None
    match = re.search(r"[-+]?\d+(?:[.,]\d+)?", value)
    if not match:
        return None
    try:
        number = float(match.group(0).replace(",", "."))
    except ValueError:
        return None
    return number if math.isfinite(number) and number > 0 else None


def infer_building_height(tags: dict[str, str]) -> tuple[float, int]:
    direct_height = parse_positive_number(tags.get("height"))
    levels_value = parse_positive_number(tags.get("building:levels"))
    levels = int(min(50, max(1, round(levels_value or 0))))
    if direct_height is not None:
        return min(180.0, max(3.0, direct_height)), levels
    if levels > 0:
        return min(150.0, max(3.0, levels * 3.2)), levels
    defaults = {
        "house": 6.5, "residential": 9.0, "apartments": 15.0, "commercial": 12.0,
        "office": 16.0, "retail": 8.0, "industrial": 9.0, "warehouse": 8.0,
        "church": 13.0, "school": 9.0, "hospital": 14.0,
    }
    return defaults.get(tags.get("building", "").lower(), 7.5), levels


def chunk_for(x: float, z: float, chunk_size: float) -> tuple[int, int]:
    return math.floor(x / chunk_size), math.floor(z / chunk_size)


def ensure_chunk(chunks: dict[str, dict[str, Any]], cx: int, cz: int) -> dict[str, Any]:
    key = f"{cx}_{cz}"
    if key not in chunks:
        chunks[key] = {"x": cx, "z": cz, "roads": [], "buildings": []}
    return chunks[key]


def signed_area(points: list[tuple[float, float]]) -> float:
    return sum(
        points[index][0] * points[(index + 1) % len(points)][1]
        - points[(index + 1) % len(points)][0] * points[index][1]
        for index in range(len(points))
    ) * 0.5


def build_city_data(
    input_path: Path,
    output_path: Path,
    bounds: tuple[float, float, float, float],
    chunk_size: float,
) -> dict[str, Any]:
    if chunk_size <= 0 or not math.isfinite(chunk_size):
        raise ValueError("chunk-size must be a finite positive number")
    if not input_path.is_file():
        raise FileNotFoundError(f"OSM XML input does not exist: {input_path}")

    nodes: dict[str, tuple[float, float]] = {}
    pois: list[dict[str, Any]] = []
    chunks: dict[str, dict[str, Any]] = {}
    road_count = 0
    building_count = 0

    try:
        for _, element in ET.iterparse(input_path, events=("end",)):
            if element.tag == "node":
                node_id, lat_text, lon_text = element.get("id"), element.get("lat"), element.get("lon")
                if node_id and lat_text and lon_text:
                    try:
                        lat, lon = float(lat_text), float(lon_text)
                    except ValueError:
                        element.clear()
                        continue
                    if math.isfinite(lat) and math.isfinite(lon):
                        nodes[node_id] = (lat, lon)
                        tags = {tag.get("k", ""): tag.get("v", "") for tag in element.findall("tag")}
                        name = tags.get("name", "").strip()
                        category = next((tags.get(key, "") for key in POI_TAGS if tags.get(key)), "")
                        if name and category and in_bounds(lat, lon, bounds):
                            x, z = to_world(lat, lon)
                            pois.append({"id": f"node/{node_id}", "name": name, "category": category, "x": x, "z": z})
                element.clear()
            elif element.tag == "way":
                tags = {tag.get("k", ""): tag.get("v", "") for tag in element.findall("tag")}
                refs = [node.get("ref", "") for node in element.findall("nd")]
                coordinates = [nodes[ref] for ref in refs if ref in nodes]
                element_id = element.get("id", "")
                if len(coordinates) >= 2 and element_id:
                    highway = tags.get("highway", "")
                    if highway:
                        for first, second in zip(coordinates, coordinates[1:]):
                            mid_lat = (first[0] + second[0]) * 0.5
                            mid_lon = (first[1] + second[1]) * 0.5
                            if not in_bounds(mid_lat, mid_lon, bounds):
                                continue
                            first_world, second_world = to_world(*first), to_world(*second)
                            cx, cz = chunk_for(
                                (first_world[0] + second_world[0]) * 0.5,
                                (first_world[1] + second_world[1]) * 0.5,
                                chunk_size,
                            )
                            lanes = parse_positive_number(tags.get("lanes"))
                            width = parse_positive_number(tags.get("width"))
                            if width is None:
                                width = ROAD_WIDTHS.get(highway, 5.0)
                                if lanes:
                                    width = min(18.0, max(width, lanes * 3.1))
                            ensure_chunk(chunks, cx, cz)["roads"].append({
                                "id": f"way/{element_id}", "class": highway,
                                "name": tags.get("name", ""),
                                "width": round(min(20.0, max(1.5, width)), 2),
                                "points": [list(first_world), list(second_world)],
                            })
                            road_count += 1

                    building_type = tags.get("building", "")
                    if building_type and building_type.lower() not in ("no", "false"):
                        if len(coordinates) >= 4 and refs[0] == refs[-1]:
                            polygon = [to_world(lat, lon) for lat, lon in coordinates]
                            if len(polygon) > 3 and polygon[0] == polygon[-1]:
                                polygon = polygon[:-1]
                            center_lat = sum(point[0] for point in coordinates) / len(coordinates)
                            center_lon = sum(point[1] for point in coordinates) / len(coordinates)
                            if len(polygon) >= 3 and in_bounds(center_lat, center_lon, bounds):
                                centroid_x = sum(point[0] for point in polygon) / len(polygon)
                                centroid_z = sum(point[1] for point in polygon) / len(polygon)
                                cx, cz = chunk_for(centroid_x, centroid_z, chunk_size)
                                height, levels = infer_building_height(tags)
                                ensure_chunk(chunks, cx, cz)["buildings"].append({
                                    "id": f"way/{element_id}", "name": tags.get("name", ""),
                                    "kind": building_type, "height": round(height, 2),
                                    "levels": levels, "area": round(abs(signed_area(polygon)), 2),
                                    "points": [list(point) for point in polygon],
                                })
                                building_count += 1
                element.clear()
    except ET.ParseError as error:
        raise ValueError(f"Invalid OSM XML: {error}") from error

    if not chunks:
        raise ValueError("No usable road or building geometry was found inside the configured Sandakan boundary.")

    ordered_chunks: dict[str, dict[str, Any]] = {}
    for key in sorted(chunks, key=lambda value: tuple(int(part) for part in value.split("_"))):
        chunk = chunks[key]
        chunk["roads"].sort(key=lambda item: (item["id"], item["points"][0]))
        chunk["buildings"].sort(key=lambda item: item["id"])
        ordered_chunks[key] = chunk

    payload: dict[str, Any] = {
        "schema": 1, "source": "OpenStreetMap", "license": "ODbL-1.0",
        "attribution": "© OpenStreetMap contributors",
        "generated_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "origin": {
            "latitude": ORIGIN_LAT, "longitude": ORIGIN_LON,
            "projection": "local equirectangular metres", "crs": "EPSG:4326",
        },
        "bounds": {"west": bounds[0], "south": bounds[1], "east": bounds[2], "north": bounds[3]},
        "chunk_size": chunk_size,
        "stats": {
            "chunks": len(ordered_chunks), "road_segments": road_count,
            "buildings": building_count, "points_of_interest": len(pois),
        },
        "pois": sorted(pois, key=lambda item: (item["name"].casefold(), item["id"])),
        "chunks": ordered_chunks,
    }
    output_path.parent.mkdir(parents=True, exist_ok=True)
    temporary_path = output_path.with_suffix(output_path.suffix + ".tmp")
    with temporary_path.open("w", encoding="utf-8", newline="\n") as handle:
        json.dump(payload, handle, ensure_ascii=False, separators=(",", ":"), allow_nan=False)
        handle.write("\n")
    temporary_path.replace(output_path)
    return payload


def main() -> int:
    args = parse_args()
    bounds = (args.west, args.south, args.east, args.north)
    if not (args.west < args.east and args.south < args.north):
        print("ERROR: invalid bounding box.", file=sys.stderr)
        return 2
    try:
        result = build_city_data(args.input, args.output, bounds, args.chunk_size)
    except (OSError, ValueError, ET.ParseError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    stats = result["stats"]
    print(
        "SANDAKAN_OSM_BUILD_PASS "
        f"chunks={stats['chunks']} roads={stats['road_segments']} "
        f"buildings={stats['buildings']} pois={stats['points_of_interest']}"
    )
    print(f"Generated: {args.output} ({args.output.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
