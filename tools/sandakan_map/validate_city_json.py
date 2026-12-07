#!/usr/bin/env python3
"""Validate the generated Sandakan city dataset before Godot imports or packages it."""
from __future__ import annotations
import json
import math
import sys
from pathlib import Path
from typing import Any


def _valid_point(point: Any) -> bool:
    if not isinstance(point, list) or len(point) != 2:
        return False
    try:
        return all(math.isfinite(float(value)) for value in point)
    except (TypeError, ValueError):
        return False


def validate(path: Path) -> dict[str, int]:
    if not path.is_file() or path.stat().st_size == 0:
        raise ValueError(f"City map JSON is missing or empty: {path}")
    with path.open("r", encoding="utf-8") as handle:
        data = json.load(handle)
    if not isinstance(data, dict) or data.get("schema") != 1:
        raise ValueError("Unsupported city map schema.")
    if data.get("source") != "OpenStreetMap" or data.get("license") != "ODbL-1.0":
        raise ValueError("The city map source or licence metadata is missing.")
    if data.get("attribution") != "© OpenStreetMap contributors":
        raise ValueError("The required OpenStreetMap attribution is missing.")
    if not isinstance(data.get("chunks"), dict) or not data["chunks"]:
        raise ValueError("The city map has no streamable chunks.")

    roads = buildings = 0
    for key, chunk in data["chunks"].items():
        if not isinstance(chunk, dict):
            raise ValueError(f"Chunk {key} is not an object.")
        for road in chunk.get("roads", []):
            points = road.get("points", [])
            if len(points) != 2 or not all(_valid_point(point) for point in points):
                raise ValueError(f"Chunk {key} contains an invalid road segment.")
            width = float(road.get("width", 0))
            if not math.isfinite(width) or not 1.0 <= width <= 20.0:
                raise ValueError(f"Chunk {key} contains an invalid road width.")
            roads += 1
        for building in chunk.get("buildings", []):
            points = building.get("points", [])
            height = float(building.get("height", 0))
            if len(points) < 3 or not all(_valid_point(point) for point in points):
                raise ValueError(f"Chunk {key} contains an invalid building footprint.")
            if not math.isfinite(height) or not 3.0 <= height <= 180.0:
                raise ValueError(f"Chunk {key} contains an invalid building height.")
            buildings += 1
    stats = data.get("stats", {})
    if int(stats.get("road_segments", -1)) != roads:
        raise ValueError("Road segment count does not match the generated chunks.")
    if int(stats.get("buildings", -1)) != buildings:
        raise ValueError("Building count does not match the generated chunks.")
    if roads == 0 or buildings == 0:
        raise ValueError("The starter city requires both road and building geometry.")
    return {"chunks": len(data["chunks"]), "roads": roads, "buildings": buildings, "pois": len(data.get("pois", []))}


if __name__ == "__main__":
    try:
        summary = validate(Path(sys.argv[1]))
    except (IndexError, OSError, ValueError, json.JSONDecodeError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        raise SystemExit(1)
    print(
        "SANDAKAN_CITY_JSON_VALID "
        f"chunks={summary['chunks']} roads={summary['roads']} "
        f"buildings={summary['buildings']} pois={summary['pois']}"
    )
