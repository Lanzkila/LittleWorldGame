#!/usr/bin/env python3
"""Build a bounded, offline-ready Sandakan map dataset from OpenStreetMap data."""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

SCHEMA_VERSION = 1
EARTH_RADIUS_M = 6_378_137.0
CHUNK_SIZE_M = 512.0
MAX_BBOX_SPAN_DEGREES = 0.25
MAX_RESPONSE_BYTES = 80 * 1024 * 1024
DEFAULT_BBOX = (5.8300, 118.0950, 5.8750, 118.1400)
DEFAULT_OUTPUT = Path("data/maps/sandakan/downtown_osm.json")
USER_AGENT = (
    "LittleWorldGameMapBuilder/0.1 "
    "(offline Sandakan game map preparation; github.com/Lanzkila/LittleWorldGame)"
)
OVERPASS_ENDPOINTS = (
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
)

ROAD_WIDTHS = {
    "motorway": 14.0, "motorway_link": 8.0, "trunk": 12.0, "trunk_link": 8.0,
    "primary": 10.0, "primary_link": 7.5, "secondary": 8.0, "secondary_link": 6.5,
    "tertiary": 7.0, "tertiary_link": 6.0, "unclassified": 5.5, "residential": 6.0,
    "living_street": 5.5, "service": 4.0, "road": 5.5, "pedestrian": 3.0,
    "footway": 1.8, "path": 1.5, "cycleway": 2.0, "steps": 1.5,
}
TAG_ALLOWLIST = {
    "name", "name:en", "highway", "surface", "lanes", "maxspeed", "width",
    "oneway", "bridge", "tunnel", "area", "building", "building:levels",
    "height", "roof:shape", "roof:material", "natural", "landuse", "leisure",
    "water", "amenity", "shop", "tourism", "historic", "public_transport",
    "man_made", "place", "access",
}


def parse_bbox(value: str) -> tuple[float, float, float, float]:
    try:
        south, west, north, east = (float(part.strip()) for part in value.split(","))
    except (TypeError, ValueError) as exc:
        raise argparse.ArgumentTypeError("bbox must be south,west,north,east") from exc
    if not (-90 <= south < north <= 90 and -180 <= west < east <= 180):
        raise argparse.ArgumentTypeError("bbox coordinates are outside valid ranges")
    if north - south > MAX_BBOX_SPAN_DEGREES or east - west > MAX_BBOX_SPAN_DEGREES:
        raise argparse.ArgumentTypeError(
            f"bbox span is capped at {MAX_BBOX_SPAN_DEGREES} degrees per side"
        )
    return south, west, north, east


def parse_origin(value: str) -> tuple[float, float]:
    try:
        latitude, longitude = (float(part.strip()) for part in value.split(","))
    except (TypeError, ValueError) as exc:
        raise argparse.ArgumentTypeError("origin must be latitude,longitude") from exc
    if not (-90 <= latitude <= 90 and -180 <= longitude <= 180):
        raise argparse.ArgumentTypeError("origin is outside valid coordinate ranges")
    return latitude, longitude


def project_to_local_m(
    latitude: float, longitude: float, origin: tuple[float, float]
) -> list[float]:
    """Return [X, Z] metres; X is east and north is negative Z."""
    origin_latitude, origin_longitude = origin
    delta_lat = math.radians(latitude - origin_latitude)
    delta_lon = math.radians(longitude - origin_longitude)
    x = EARTH_RADIUS_M * delta_lon * math.cos(math.radians(origin_latitude))
    z = -EARTH_RADIUS_M * delta_lat
    return [round(x, 2), round(z, 2)]


def parse_positive_metres(value: Any) -> float | None:
    if value is None:
        return None
    match = re.search(r"[-+]?\d+(?:[.,]\d+)?", str(value))
    if match is None:
        return None
    try:
        parsed = float(match.group(0).replace(",", "."))
    except ValueError:
        return None
    return parsed if math.isfinite(parsed) and parsed > 0 else None


def road_width(tags: dict[str, str]) -> float:
    explicit = parse_positive_metres(tags.get("width"))
    if explicit is not None:
        return round(min(24.0, max(1.2, explicit)), 2)
    return ROAD_WIDTHS.get(tags.get("highway", "").lower(), 5.0)


def building_height(tags: dict[str, str]) -> float:
    explicit = parse_positive_metres(tags.get("height"))
    if explicit is not None:
        return round(min(120.0, max(3.0, explicit)), 2)
    levels = parse_positive_metres(tags.get("building:levels"))
    if levels is not None:
        return round(min(120.0, max(3.0, levels * 3.1)), 2)
    defaults = {
        "house": 6.5, "detached": 6.5, "terrace": 7.0, "residential": 9.0,
        "apartments": 14.0, "commercial": 12.0, "retail": 8.0,
        "industrial": 9.0, "warehouse": 8.0, "school": 10.0,
        "hospital": 14.0, "hotel": 18.0, "office": 15.0,
        "church": 14.0, "mosque": 12.0,
    }
    return defaults.get(tags.get("building", "").lower(), 8.0)


def chunk_id(point: list[float]) -> str:
    return f"{math.floor(point[0] / CHUNK_SIZE_M)}:{math.floor(point[1] / CHUNK_SIZE_M)}"


def safe_tags(raw: Any) -> dict[str, str]:
    if not isinstance(raw, dict):
        return {}
    return {
        str(key): str(value)
        for key, value in raw.items()
        if key in TAG_ALLOWLIST and value is not None
    }


def normalize_overpass_data(
    raw_data: dict[str, Any],
    bbox: tuple[float, float, float, float],
    origin: tuple[float, float],
    raw_sha256: str = "",
    endpoint: str = "",
) -> dict[str, Any]:
    elements = raw_data.get("elements")
    if not isinstance(elements, list):
        raise ValueError("OSM response has no elements array")

    nodes: dict[int, tuple[float, float]] = {}
    ways: list[dict[str, Any]] = []
    poi_nodes: list[dict[str, Any]] = []
    for element in elements:
        if not isinstance(element, dict):
            continue
        if element.get("type") == "node":
            try:
                node_id = int(element["id"])
                latitude = float(element["lat"])
                longitude = float(element["lon"])
            except (KeyError, TypeError, ValueError):
                continue
            if math.isfinite(latitude) and math.isfinite(longitude):
                nodes[node_id] = (latitude, longitude)
                tags = element.get("tags", {})
                if isinstance(tags, dict) and any(
                    key in tags
                    for key in ("amenity", "shop", "tourism", "historic", "public_transport")
                ):
                    poi_nodes.append(element)
        elif element.get("type") == "way":
            ways.append(element)

    roads: list[dict[str, Any]] = []
    buildings: list[dict[str, Any]] = []
    land_features: list[dict[str, Any]] = []
    coastlines: list[dict[str, Any]] = []
    for way in ways:
        try:
            osm_id = int(way["id"])
            node_ids = [int(value) for value in way.get("nodes", [])]
        except (KeyError, TypeError, ValueError):
            continue
        tags = safe_tags(way.get("tags"))
        if not node_ids:
            continue

        coordinates: list[tuple[float, float]] = []
        for node_id in node_ids:
            coordinate = nodes.get(node_id)
            if coordinate is None:
                coordinates = []
                break
            coordinates.append(coordinate)
        if len(coordinates) < 2:
            continue

        points = [
            project_to_local_m(latitude, longitude, origin)
            for latitude, longitude in coordinates
        ]
        base = {
            "osm_id": osm_id,
            "name": tags.get("name:en") or tags.get("name", ""),
            "tags": tags,
            "points": points,
            "chunk_ids": sorted({chunk_id(point) for point in points}),
        }
        highway = tags.get("highway", "").lower()
        if highway and tags.get("area", "no").lower() != "yes":
            record = dict(base)
            record.update({
                "road_type": highway,
                "width_m": road_width(tags),
                "surface": tags.get("surface", "unknown"),
                "oneway": tags.get("oneway", "no").lower() in ("yes", "1", "true"),
            })
            roads.append(record)
            continue

        natural_type = tags.get("natural", "").lower()
        if natural_type == "coastline":
            record = dict(base)
            record["feature_type"] = "coastline"
            coastlines.append(record)
            continue

        is_closed = len(node_ids) >= 4 and node_ids[0] == node_ids[-1]
        building_type = tags.get("building", "").lower()
        if building_type and is_closed:
            record = dict(base)
            record.update({
                "building_type": building_type,
                "height_m": building_height(tags),
                "levels": int(parse_positive_metres(tags.get("building:levels")) or 0),
            })
            buildings.append(record)
            continue

        feature_type = (
            tags.get("natural") or tags.get("landuse")
            or tags.get("leisure") or tags.get("water")
        )
        if feature_type and is_closed:
            record = dict(base)
            record["feature_type"] = feature_type
            land_features.append(record)

    points_of_interest: list[dict[str, Any]] = []
    for node in poi_nodes:
        try:
            osm_id = int(node["id"])
            latitude = float(node["lat"])
            longitude = float(node["lon"])
        except (KeyError, TypeError, ValueError):
            continue
        tags = safe_tags(node.get("tags"))
        point = project_to_local_m(latitude, longitude, origin)
        points_of_interest.append({
            "osm_id": osm_id,
            "name": tags.get("name:en") or tags.get("name", ""),
            "poi_type": (
                tags.get("amenity") or tags.get("shop") or tags.get("tourism")
                or tags.get("historic") or tags.get("public_transport") or "place"
            ),
            "tags": tags,
            "point": point,
            "chunk_id": chunk_id(point),
        })

    for collection in (roads, buildings, land_features, coastlines, points_of_interest):
        collection.sort(key=lambda item: int(item["osm_id"]))

    dataset = {
        "schema_version": SCHEMA_VERSION,
        "region_id": "sandakan_downtown",
        "region_name": "Sandakan City Centre",
        "country": "Malaysia",
        "state": "Sabah",
        "coordinate_system": "local_equirectangular_metres",
        "axis_note": "X east; negative Z north; Y up",
        "origin": {"latitude": origin[0], "longitude": origin[1]},
        "bounds": {
            "south": bbox[0], "west": bbox[1], "north": bbox[2], "east": bbox[3],
        },
        "chunk_size_m": CHUNK_SIZE_M,
        "source": {
            "name": "OpenStreetMap",
            "url": "https://www.openstreetmap.org/copyright",
            "licence": "ODbL-1.0",
            "attribution": "© OpenStreetMap contributors",
            "retrieved_at": datetime.now(timezone.utc).isoformat(),
            "endpoint": endpoint,
            "raw_sha256": raw_sha256,
        },
        "counts": {
            "roads": len(roads),
            "buildings": len(buildings),
            "land_features": len(land_features),
            "coastlines": len(coastlines),
            "points_of_interest": len(points_of_interest),
        },
        "roads": roads,
        "buildings": buildings,
        "land_features": land_features,
        "coastlines": coastlines,
        "points_of_interest": points_of_interest,
    }
    validate_dataset(dataset)
    return dataset


def validate_dataset(dataset: dict[str, Any]) -> None:
    if dataset.get("schema_version") != SCHEMA_VERSION:
        raise ValueError("Unsupported map schema version")
    if dataset.get("region_id") != "sandakan_downtown":
        raise ValueError("Unexpected map region ID")
    source = dataset.get("source")
    if not isinstance(source, dict):
        raise ValueError("Map source metadata is missing")
    if source.get("name") != "OpenStreetMap" or source.get("licence") != "ODbL-1.0":
        raise ValueError("OpenStreetMap ODbL source metadata is required")

    roads = dataset.get("roads")
    buildings = dataset.get("buildings")
    if not isinstance(roads, list) or not roads:
        raise ValueError("At least one valid road is required")
    if not isinstance(buildings, list):
        raise ValueError("Building records must be an array")

    road_ids: set[int] = set()
    for road in roads:
        osm_id = int(road.get("osm_id", -1))
        if osm_id < 0 or osm_id in road_ids:
            raise ValueError(f"Invalid or duplicate road OSM ID: {osm_id}")
        road_ids.add(osm_id)
        points = road.get("points")
        if not isinstance(points, list) or len(points) < 2:
            raise ValueError(f"Road {osm_id} has invalid point geometry")
        width = float(road.get("width_m", 0.0))
        if not math.isfinite(width) or not 1.2 <= width <= 24.0:
            raise ValueError(f"Road {osm_id} has invalid road width")
        for point in points:
            if not isinstance(point, list) or len(point) != 2:
                raise ValueError(f"Road {osm_id} has invalid local coordinates")
            if not all(math.isfinite(float(value)) for value in point):
                raise ValueError(f"Road {osm_id} has non-finite coordinates")

    building_ids: set[int] = set()
    for building in buildings:
        osm_id = int(building.get("osm_id", -1))
        if osm_id < 0 or osm_id in building_ids:
            raise ValueError(f"Invalid or duplicate building OSM ID: {osm_id}")
        building_ids.add(osm_id)
        points = building.get("points")
        if (
            not isinstance(points, list) or len(points) < 4
            or points[0] != points[-1]
        ):
            raise ValueError(f"Building {osm_id} footprint is not a closed polygon")
        height = float(building.get("height_m", 0.0))
        if not math.isfinite(height) or not 3.0 <= height <= 120.0:
            raise ValueError(f"Building {osm_id} has invalid height")

    coastline_ids: set[int] = set()
    for coastline in dataset.get("coastlines", []):
        osm_id = int(coastline.get("osm_id", -1))
        points = coastline.get("points")
        if osm_id < 0 or osm_id in coastline_ids:
            raise ValueError(f"Invalid or duplicate coastline OSM ID: {osm_id}")
        coastline_ids.add(osm_id)
        if not isinstance(points, list) or len(points) < 2:
            raise ValueError(f"Coastline {osm_id} has invalid line geometry")

    poi_ids = [int(item.get("osm_id", -1)) for item in dataset.get("points_of_interest", [])]
    if any(value < 0 for value in poi_ids) or len(poi_ids) != len(set(poi_ids)):
        raise ValueError("Point-of-interest IDs are invalid or duplicated")


def build_query(bbox: tuple[float, float, float, float]) -> str:
    south, west, north, east = bbox
    box = f"{south},{west},{north},{east}"
    return f"""[out:json][timeout:90];
(
  way["highway"]({box});
  way["building"]({box});
  way["natural"~"water|coastline|wood|wetland"]({box});
  way["landuse"~"residential|commercial|industrial|retail|forest|grass|meadow"]({box});
  way["leisure"~"park|garden|pitch"]({box});
  node["amenity"]({box});
  node["shop"]({box});
  node["tourism"]({box});
  node["historic"]({box});
  node["public_transport"]({box});
);
out body;
>;
out skel qt;"""


def fetch_overpass(
    bbox: tuple[float, float, float, float], timeout: int, retries: int
) -> tuple[dict[str, Any], bytes, str]:
    payload = urllib.parse.urlencode({"data": build_query(bbox)}).encode("utf-8")
    last_error: Exception | None = None
    for attempt in range(retries):
        for endpoint in OVERPASS_ENDPOINTS:
            request = urllib.request.Request(
                endpoint,
                data=payload,
                headers={
                    "User-Agent": USER_AGENT,
                    "Content-Type": "application/x-www-form-urlencoded",
                    "Accept": "application/json",
                },
                method="POST",
            )
            try:
                with urllib.request.urlopen(request, timeout=timeout) as response:
                    raw = response.read(MAX_RESPONSE_BYTES + 1)
                if len(raw) > MAX_RESPONSE_BYTES:
                    raise ValueError("OSM response exceeds the 80 MiB limit")
                parsed = json.loads(raw.decode("utf-8"))
                if not isinstance(parsed, dict) or not isinstance(parsed.get("elements"), list):
                    raise ValueError("Overpass returned an invalid JSON structure")
                return parsed, raw, endpoint
            except urllib.error.HTTPError as exc:
                last_error = exc
                if exc.code not in (408, 425, 429, 500, 502, 503, 504):
                    raise RuntimeError(f"Overpass returned HTTP {exc.code}") from exc
            except (urllib.error.URLError, TimeoutError, OSError, UnicodeDecodeError,
                    json.JSONDecodeError, ValueError) as exc:
                last_error = exc
        if attempt + 1 < retries:
            time.sleep(min(2 ** attempt, 8))
    raise RuntimeError(f"Unable to fetch Sandakan map data: {last_error}")


def write_json_atomic(path: Path, dataset: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + ".tmp")
    try:
        temporary.write_text(
            json.dumps(dataset, ensure_ascii=False, separators=(",", ":")) + "\n",
            encoding="utf-8",
        )
        temporary.replace(path)
    finally:
        if temporary.exists():
            temporary.unlink()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bbox", type=parse_bbox, default=DEFAULT_BBOX)
    parser.add_argument("--origin", type=parse_origin, default=None)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--input", type=Path, default=None,
                        help="normalize saved raw Overpass JSON without internet")
    parser.add_argument("--timeout", type=int, default=120)
    parser.add_argument("--retries", type=int, default=3)
    args = parser.parse_args()

    if not 10 <= args.timeout <= 300:
        parser.error("--timeout must be from 10 to 300 seconds")
    if not 1 <= args.retries <= 5:
        parser.error("--retries must be from 1 to 5")

    origin = args.origin or (
        (args.bbox[0] + args.bbox[2]) / 2.0,
        (args.bbox[1] + args.bbox[3]) / 2.0,
    )
    try:
        if args.input is not None:
            raw = args.input.read_bytes()
            endpoint = f"local-file:{args.input.name}"
            raw_data = json.loads(raw.decode("utf-8"))
        else:
            raw_data, raw, endpoint = fetch_overpass(
                args.bbox, timeout=args.timeout, retries=args.retries
            )
        if not isinstance(raw_data, dict):
            raise ValueError("OSM input must be a JSON object")
        digest = hashlib.sha256(raw).hexdigest()
        dataset = normalize_overpass_data(
            raw_data, args.bbox, origin, raw_sha256=digest, endpoint=endpoint
        )
        write_json_atomic(args.output, dataset)
    except (OSError, RuntimeError, ValueError, UnicodeDecodeError,
            json.JSONDecodeError) as exc:
        print(f"Sandakan map preparation failed: {exc}", file=sys.stderr)
        return 1

    counts = dataset["counts"]
    print(
        "SANDAKAN_MAP_READY "
        f"roads={counts['roads']} buildings={counts['buildings']} "
        f"land_features={counts['land_features']} coastlines={counts['coastlines']} "
        f"points_of_interest={counts['points_of_interest']} output={args.output}"
    )
    print(f"OSM raw response SHA-256: {digest}")
    print("Attribution: © OpenStreetMap contributors")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
