from __future__ import annotations

import unittest

from tools.sandakan_map.export_unity_city_json import convert_payload


def sample_payload() -> dict:
    return {
        "schema": 1,
        "source": "OpenStreetMap",
        "license": "ODbL-1.0",
        "attribution": "© OpenStreetMap contributors",
        "generated_utc": "2026-12-11T00:00:00+00:00",
        "chunk_size": 256.0,
        "origin": {"latitude": 5.8402, "longitude": 118.1179},
        "bounds": {"west": 118.0, "south": 5.8, "east": 118.2, "north": 5.9},
        "stats": {"road_segments": 1, "buildings": 1, "points_of_interest": 1},
        "pois": [
            {"id": "node/1", "name": "Test POI", "category": "amenity", "x": 1.0, "z": 2.0}
        ],
        "chunks": {
            "0_0": {
                "x": 0,
                "z": 0,
                "roads": [
                    {
                        "id": "way/2",
                        "class": "residential",
                        "name": "Test Road",
                        "width": 6.0,
                        "points": [[0.0, 0.0], [10.0, 0.0]],
                    }
                ],
                "buildings": [
                    {
                        "id": "way/3",
                        "name": "Test Building",
                        "kind": "commercial",
                        "height": 9.0,
                        "levels": 3,
                        "area": 100.0,
                        "points": [[2.0, 2.0], [8.0, 2.0], [8.0, 8.0], [2.0, 8.0]],
                    }
                ],
            }
        },
    }


class UnityCityExportTests(unittest.TestCase):
    def test_converts_dynamic_chunk_object_to_array(self) -> None:
        result = convert_payload(sample_payload())
        self.assertEqual(len(result["chunks"]), 1)
        self.assertEqual(result["chunks"][0]["key"], "0_0")
        self.assertEqual(result["chunks"][0]["roads"][0]["roadClass"], "residential")
        self.assertEqual(result["chunks"][0]["roads"][0]["points"][1], {"x": 10.0, "z": 0.0})
        self.assertEqual(result["chunks"][0]["buildings"][0]["points"][2], {"x": 8.0, "z": 8.0})
        self.assertEqual(result["pois"][0]["name"], "Test POI")

    def test_rejects_wrong_map_source_or_licence(self) -> None:
        payload = sample_payload()
        payload["license"] = "unknown"
        with self.assertRaisesRegex(ValueError, "ODbL-1.0"):
            convert_payload(payload)

    def test_rejects_non_finite_geometry(self) -> None:
        payload = sample_payload()
        payload["chunks"]["0_0"]["roads"][0]["points"][1][0] = float("nan")
        with self.assertRaisesRegex(ValueError, "finite"):
            convert_payload(payload)

    def test_rejects_bad_chunk_coordinates(self) -> None:
        payload = sample_payload()
        payload["chunks"]["0_0"]["x"] = 2
        with self.assertRaisesRegex(ValueError, "coordinate mismatch"):
            convert_payload(payload)

    def test_rejects_oversized_building_polygon(self) -> None:
        payload = sample_payload()
        payload["chunks"]["0_0"]["buildings"][0]["points"] = [[0.0, 0.0]] * 513
        with self.assertRaisesRegex(ValueError, "3 to 512"):
            convert_payload(payload)


if __name__ == "__main__":
    unittest.main()
