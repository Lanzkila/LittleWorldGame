#!/usr/bin/env python3
"""Convert the engine-neutral Sandakan map JSON into Unity JsonUtility data.

The Godot-era source format uses an object keyed by chunk IDs and nested point
arrays. Unity's built-in JsonUtility is intentionally used without a third-party
JSON dependency, so this exporter converts those structures into serializable
arrays and named point objects.
"""
from __future__ import annotations

import argparse
import json
import math
import os
import re
import sys
from pathlib import Path
from typing import Any

CHUNK_SIZE = 256.0
CHUNK_KEY = re.compile(r"^-?\d+_-?\d+$")


def _finite_number(value: Any, label: str) -> float:
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ValueError(f"{label} must be a number")
    number = float(value)
    if not math.isfinite(number):
        raise ValueError(f"{label} must be finite")
    return number


def _point(value: Any, label: str) -> dict[str, float]:
    if not isinstance(value, list) or len(value) != 2:
        raise ValueError(f"{label} must be a two-number [x, z] array")
    return {
        "x": _finite_number(value[0], f"{label}[0]"),
        "z": _finite_number(value[1], f"{label}[1]"),
    }


def convert_payload(payload: dict[str, Any]) -> dict[str, Any]:
    if not isinstance(payload, dict):
        raise ValueError("Source map must be a JSON object")
    if payload.get("schema") != 1:
        raise ValueError("Unsupported source map schema")
    if payload.get("source") != "OpenStreetMap":
        raise ValueError("Source map must declare OpenStreetMap")
    if payload.get("license") != "ODbL-1.0":
        raise ValueError("Source map must declare the ODbL-1.0 licence")
    if payload.get("attribution") != "© OpenStreetMap contributors":
        raise ValueError("Required OpenStreetMap attribution is missing")
    chunk_size = _finite_number(payload.get("chunk_size"), "chunk_size")
    if not math.isclose(chunk_size, CHUNK_SIZE, rel_tol=0.0, abs_tol=0.001):
        raise ValueError(f"Expected {CHUNK_SIZE:g} metre chunks")

    source_chunks = payload.get("chunks")
    if not isinstance(source_chunks, dict) or not source_chunks:
        raise ValueError("Source map contains no chunks")
    if len(source_chunks) > 5000:
        raise ValueError("Source map exceeds the 5,000 chunk safety limit")

    chunks: list[dict[str, Any]] = []
    for key in sorted(source_chunks, key=lambda item: tuple(int(v) for v in item.split("_"))):
        if not isinstance(key, str) or not CHUNK_KEY.fullmatch(key):
            raise ValueError(f"Invalid chunk key: {key!r}")
        source_chunk = source_chunks[key]
        if not isinstance(source_chunk, dict):
            raise ValueError(f"Chunk {key} must be an object")
        try:
            expected_x, expected_z = (int(value) for value in key.split("_"))
        except (TypeError, ValueError) as error:
            raise ValueError(f"Invalid chunk coordinates for {key}") from error
        chunk_x = source_chunk.get("x")
        chunk_z = source_chunk.get("z")
        if chunk_x != expected_x or chunk_z != expected_z:
            raise ValueError(f"Chunk coordinate mismatch for {key}")

        roads_source = source_chunk.get("roads", [])
        buildings_source = source_chunk.get("buildings", [])
        if not isinstance(roads_source, list) or not isinstance(buildings_source, list):
            raise ValueError(f"Chunk {key} roads/buildings must be arrays")
        if len(roads_source) > 10000 or len(buildings_source) > 5000:
            raise ValueError(f"Chunk {key} exceeds geometry safety limits")

        roads: list[dict[str, Any]] = []
        for index, road in enumerate(roads_source):
            label = f"chunks.{key}.roads[{index}]"
            if not isinstance(road, dict):
                raise ValueError(f"{label} must be an object")
            points_source = road.get("points")
            if not isinstance(points_source, list) or len(points_source) != 2:
                raise ValueError(f"{label}.points must contain exactly two points")
            width = _finite_number(road.get("width", 5.0), f"{label}.width")
            if width < 1.5 or width > 20.0:
                raise ValueError(f"{label}.width is outside the supported range")
            roads.append({
                "id": str(road.get("id", "")),
                "roadClass": str(road.get("class", "")),
                "name": str(road.get("name", "")),
                "width": width,
                "points": [
                    _point(points_source[0], f"{label}.points[0]"),
                    _point(points_source[1], f"{label}.points[1]"),
                ],
            })

        buildings: list[dict[str, Any]] = []
        for index, building in enumerate(buildings_source):
            label = f"chunks.{key}.buildings[{index}]"
            if not isinstance(building, dict):
                raise ValueError(f"{label} must be an object")
            points_source = building.get("points")
            if not isinstance(points_source, list) or not 3 <= len(points_source) <= 512:
                raise ValueError(f"{label}.points must contain 3 to 512 points")
            height = _finite_number(building.get("height", 7.5), f"{label}.height")
            if not 3.0 <= height <= 180.0:
                raise ValueError(f"{label}.height is outside the supported range")
            buildings.append({
                "id": str(building.get("id", "")),
                "name": str(building.get("name", "")),
                "kind": str(building.get("kind", "")),
                "height": height,
                "levels": max(0, int(building.get("levels", 0))),
                "area": max(0.0, _finite_number(building.get("area", 0.0), f"{label}.area")),
                "points": [
                    _point(point, f"{label}.points[{point_index}]")
                    for point_index, point in enumerate(points_source)
                ],
            })

        chunks.append({
            "key": key,
            "x": expected_x,
            "z": expected_z,
            "roads": roads,
            "buildings": buildings,
        })

    pois_source = payload.get("pois", [])
    if not isinstance(pois_source, list) or len(pois_source) > 100000:
        raise ValueError("POI list is invalid or exceeds the 100,000 entry limit")
    pois: list[dict[str, Any]] = []
    for index, poi in enumerate(pois_source):
        label = f"pois[{index}]"
        if not isinstance(poi, dict):
            raise ValueError(f"{label} must be an object")
        pois.append({
            "id": str(poi.get("id", "")),
            "name": str(poi.get("name", "")),
            "category": str(poi.get("category", "")),
            "x": _finite_number(poi.get("x"), f"{label}.x"),
            "z": _finite_number(poi.get("z"), f"{label}.z"),
        })

    origin = payload.get("origin", {})
    bounds = payload.get("bounds", {})
    stats = payload.get("stats", {})
    return {
        "schema": 1,
        "source": "OpenStreetMap",
        "license": "ODbL-1.0",
        "attribution": "© OpenStreetMap contributors",
        "generated_utc": str(payload.get("generated_utc", "")),
        "chunk_size": chunk_size,
        "origin": origin if isinstance(origin, dict) else {},
        "bounds": bounds if isinstance(bounds, dict) else {},
        "stats": stats if isinstance(stats, dict) else {},
        "pois": pois,
        "chunks": chunks,
    }


def convert_file(input_path: Path, output_path: Path) -> dict[str, Any]:
    if not input_path.is_file():
        raise FileNotFoundError(f"Input map does not exist: {input_path}")
    with input_path.open("r", encoding="utf-8") as handle:
        payload = json.load(handle)
    result = convert_payload(payload)

    output_path.parent.mkdir(parents=True, exist_ok=True)
    temporary_path = output_path.with_suffix(output_path.suffix + ".tmp")
    try:
        with temporary_path.open("w", encoding="utf-8", newline="\n") as handle:
            json.dump(result, handle, ensure_ascii=False, separators=(",", ":"), allow_nan=False)
            handle.write("\n")
        os.replace(temporary_path, output_path)
    finally:
        if temporary_path.exists():
            temporary_path.unlink()
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    try:
        result = convert_file(args.input, args.output)
    except (OSError, json.JSONDecodeError, ValueError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 1
    stats = result["stats"]
    print(
        "UNITY_CITY_JSON_PASS "
        f"chunks={len(result['chunks'])} "
        f"roads={stats.get('road_segments', 0)} "
        f"buildings={stats.get('buildings', 0)} "
        f"pois={len(result['pois'])}"
    )
    print(f"Generated: {args.output} ({args.output.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
