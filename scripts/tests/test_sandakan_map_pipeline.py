#!/usr/bin/env python3
"""Offline unit tests for the Sandakan OpenStreetMap data pipeline."""
from __future__ import annotations

import argparse
import importlib.util
import json
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "maps" / "fetch_sandakan_osm.py"
SPEC = importlib.util.spec_from_file_location("fetch_sandakan_osm", SCRIPT)
if SPEC is None or SPEC.loader is None:
    raise RuntimeError(f"Cannot import map pipeline: {SCRIPT}")
MAP = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MAP)


class SandakanMapTests(unittest.TestCase):
    def fixture(self) -> dict:
        return {
            "elements": [
                {"type": "node", "id": 1, "lat": 5.8500, "lon": 118.1200},
                {"type": "node", "id": 2, "lat": 5.8500, "lon": 118.1210},
                {"type": "node", "id": 3, "lat": 5.8510, "lon": 118.1210},
                {"type": "node", "id": 4, "lat": 5.8510, "lon": 118.1200},
                {"type": "node", "id": 5, "lat": 5.8500, "lon": 118.1200},
                {"type": "node", "id": 6, "lat": 5.8505, "lon": 118.1205,
                 "tags": {"amenity": "cafe", "name": "Fixture Cafe"}},
                {"type": "way", "id": 100, "nodes": [1, 2],
                 "tags": {"highway": "residential", "width": "6.5", "name": "Fixture Road"}},
                {"type": "way", "id": 200, "nodes": [1, 2, 3, 4, 1],
                 "tags": {"building": "commercial", "building:levels": "2"}},
                {"type": "way", "id": 300, "nodes": [2, 3],
                 "tags": {"natural": "coastline"}},
            ]
        }

    def make_dataset(self) -> dict:
        return MAP.normalize_overpass_data(
            self.fixture(),
            (5.83, 118.095, 5.875, 118.14),
            (5.85, 118.12),
            raw_sha256="test-fixture",
        )

    def test_region_manifest_has_provisional_sandakan_bounds(self) -> None:
        manifest_path = (
            Path(__file__).resolve().parents[2]
            / "data" / "maps" / "sandakan" / "region.json"
        )
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        self.assertEqual(manifest["region_id"], "sandakan_downtown")
        self.assertEqual(manifest["map_data"]["licence"], "ODbL-1.0")
        self.assertEqual(manifest["status"], "provisional_map_scope")
        self.assertEqual(manifest["spawn_points"], [])
        bounds = manifest["bounds_wgs84"]
        self.assertLess(bounds["south"], bounds["north"])
        self.assertLess(bounds["west"], bounds["east"])

    def test_projection_uses_metric_coordinates_and_expected_axes(self) -> None:
        origin = (5.85, 118.12)
        self.assertEqual(MAP.project_to_local_m(*origin, origin), [0.0, 0.0])
        east = MAP.project_to_local_m(5.85, 118.121, origin)
        north = MAP.project_to_local_m(5.851, 118.12, origin)
        self.assertGreater(east[0], 0)
        self.assertLess(north[1], 0)

    def test_bbox_parser_rejects_invalid_and_oversized_bounds(self) -> None:
        with self.assertRaises(argparse.ArgumentTypeError):
            MAP.parse_bbox("5.9,118.1,5.8,118.2")
        with self.assertRaises(Exception):
            MAP.parse_bbox("5.8,118.0,6.2,118.2")

    def test_road_width_uses_explicit_width_and_clamps(self) -> None:
        self.assertEqual(MAP.road_width({"highway": "primary"}), 10.0)
        self.assertEqual(MAP.road_width({"highway": "residential", "width": "6.5 m"}), 6.5)
        self.assertEqual(MAP.road_width({"highway": "residential", "width": "90"}), 24.0)

    def test_building_height_prefers_explicit_height_then_levels(self) -> None:
        self.assertEqual(MAP.building_height({"building": "house", "height": "11 m"}), 11.0)
        self.assertEqual(MAP.building_height({"building": "apartments", "building:levels": "5"}), 15.5)
        self.assertEqual(MAP.building_height({"building": "house"}), 6.5)

    def test_normalization_creates_roads_buildings_and_pois(self) -> None:
        dataset = self.make_dataset()
        self.assertEqual(dataset["region_id"], "sandakan_downtown")
        self.assertEqual(dataset["counts"]["roads"], 1)
        self.assertEqual(dataset["counts"]["buildings"], 1)
        self.assertEqual(dataset["counts"]["points_of_interest"], 1)
        self.assertEqual(dataset["counts"]["coastlines"], 1)
        self.assertEqual(dataset["coastlines"][0]["feature_type"], "coastline")
        self.assertEqual(dataset["roads"][0]["width_m"], 6.5)
        self.assertEqual(dataset["buildings"][0]["height_m"], 6.2)
        self.assertEqual(dataset["source"]["licence"], "ODbL-1.0")

    def test_area_highway_is_not_misclassified_as_road(self) -> None:
        fixture = self.fixture()
        building_way = next(item for item in fixture["elements"] if item.get("id") == 200)
        building_way["tags"] = {"highway": "pedestrian", "area": "yes"}
        building_way["id"] = 400
        dataset = MAP.normalize_overpass_data(
            fixture, (5.83, 118.095, 5.875, 118.14), (5.85, 118.12)
        )
        self.assertEqual(dataset["counts"]["roads"], 1)
        self.assertEqual(dataset["counts"]["buildings"], 0)

    def test_validation_rejects_duplicate_ids_and_open_building_rings(self) -> None:
        dataset = self.make_dataset()
        dataset["roads"].append(dict(dataset["roads"][0]))
        with self.assertRaises(ValueError):
            MAP.validate_dataset(dataset)

        dataset = self.make_dataset()
        dataset["buildings"][0]["points"].pop()
        with self.assertRaises(ValueError):
            MAP.validate_dataset(dataset)

    def test_missing_node_geometry_is_skipped_without_crashing(self) -> None:
        fixture = self.fixture()
        road_way = next(item for item in fixture["elements"] if item.get("id") == 100)
        road_way["nodes"] = [1, 999]
        with self.assertRaisesRegex(ValueError, "At least one valid road"):
            MAP.normalize_overpass_data(
                fixture, (5.83, 118.095, 5.875, 118.14), (5.85, 118.12)
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
