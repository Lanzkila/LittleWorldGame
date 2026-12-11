#!/usr/bin/env python3
"""Export the generated local-metre Sandakan city data as WGS84 GeoJSON for QGIS."""

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
from typing import Any


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="Generated Sandakan city JSON")
    parser.add_argument("output", type=Path, help="Output GeoJSON file")
    return parser.parse_args()


def local_to_wgs84(x: float, z: float, origin_lat: float, origin_lon: float) -> list[float]:
    x_value = float(x)
    z_value = float(z)
    if not math.isfinite(x_value) or not math.isfinite(z_value):
        raise ValueError("Local coordinate contains a non-finite value.")
    lon = origin_lon + x_value / (111_320.0 * math.cos(math.radians(origin_lat)))
    lat = origin_lat - z_value / 111_320.0
    if not (-180.0 <= lon <= 180.0 and -90.0 <= lat <= 90.0):
        raise ValueError("Converted coordinate is outside valid WGS84 bounds.")
    return [round(lon, 7), round(lat, 7)]


def export_geojson(input_path: Path, output_path: Path) -> int:
    if not input_path.is_file():
        raise FileNotFoundError(f"City JSON does not exist: {input_path}")
    with input_path.open("r", encoding="utf-8") as source:
        city_data: Any = json.load(source)
    if not isinstance(city_data, dict) or city_data.get("schema") != 1:
        raise ValueError("Unsupported Sandakan city JSON schema.")

    origin = city_data.get("origin", {})
    origin_lat = float(origin.get("latitude", 0.0))
    origin_lon = float(origin.get("longitude", 0.0))
    if not math.isfinite(origin_lat) or not math.isfinite(origin_lon):
        raise ValueError("City map origin is invalid.")

    features: list[dict[str, Any]] = []
    chunks = city_data.get("chunks", {})
    if not isinstance(chunks, dict):
        raise ValueError("City map chunks must be an object.")

    for chunk_id, chunk in chunks.items():
        if not isinstance(chunk, dict):
            continue
        for road in chunk.get("roads", []):
            if not isinstance(road, dict):
                continue
            points = road.get("points", [])
            if not isinstance(points, list) or len(points) != 2:
                continue
            coordinates = [
                local_to_wgs84(point[0], point[1], origin_lat, origin_lon)
                for point in points
            ]
            features.append({
                "type": "Feature",
                "properties": {
                    "osm_id": road.get("id", ""),
                    "feature": "road",
                    "highway": road.get("class", ""),
                    "name": road.get("name", ""),
                    "width_m": road.get("width", 0),
                    "chunk": chunk_id,
                },
                "geometry": {"type": "LineString", "coordinates": coordinates},
            })

        for building in chunk.get("buildings", []):
            if not isinstance(building, dict):
                continue
            points = building.get("points", [])
            if not isinstance(points, list) or len(points) < 3:
                continue
            ring = [
                local_to_wgs84(point[0], point[1], origin_lat, origin_lon)
                for point in points
            ]
            if ring[0] != ring[-1]:
                ring.append(ring[0])
            features.append({
                "type": "Feature",
                "properties": {
                    "osm_id": building.get("id", ""),
                    "feature": "building",
                    "building": building.get("kind", ""),
                    "name": building.get("name", ""),
                    "height_m": building.get("height", 0),
                    "levels": building.get("levels", 0),
                    "chunk": chunk_id,
                },
                "geometry": {"type": "Polygon", "coordinates": [ring]},
            })

    pois = city_data.get("pois", [])
    if isinstance(pois, list):
        for poi in pois:
            if not isinstance(poi, dict):
                continue
            coordinate = local_to_wgs84(
                poi.get("x", 0.0), poi.get("z", 0.0), origin_lat, origin_lon
            )
            features.append({
                "type": "Feature",
                "properties": {
                    "osm_id": poi.get("id", ""),
                    "feature": "poi",
                    "category": poi.get("category", ""),
                    "name": poi.get("name", ""),
                },
                "geometry": {"type": "Point", "coordinates": coordinate},
            })

    if not features:
        raise ValueError("No map features were found to export.")

    output = {
        "type": "FeatureCollection",
        "name": "Sandakan OSM city data",
        "license": city_data.get("license", ""),
        "attribution": city_data.get("attribution", ""),
        "features": features,
    }
    output_path.parent.mkdir(parents=True, exist_ok=True)
    temporary_path = output_path.with_suffix(output_path.suffix + ".tmp")
    with temporary_path.open("w", encoding="utf-8", newline="\n") as target:
        json.dump(output, target, ensure_ascii=False, separators=(",", ":"), allow_nan=False)
        target.write("\n")
    temporary_path.replace(output_path)
    return len(features)


if __name__ == "__main__":
    arguments = parse_args()
    try:
        count = export_geojson(arguments.input, arguments.output)
    except (OSError, TypeError, ValueError, json.JSONDecodeError) as error:
        raise SystemExit(f"ERROR: {error}") from error
    print(f"SANDAKAN_QGIS_EXPORT_PASS features={count} output={arguments.output}")
