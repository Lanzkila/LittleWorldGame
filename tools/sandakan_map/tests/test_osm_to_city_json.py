from __future__ import annotations
import tempfile
import unittest
from pathlib import Path
from osm_to_city_json import build_city_data
from validate_city_json import validate


class CityMapBuilderTests(unittest.TestCase):
    def test_builds_road_building_and_poi_chunks(self) -> None:
        source_xml = """<?xml version="1.0" encoding="UTF-8"?>
<osm version="0.6" generator="test">
  <node id="1" lat="5.84020" lon="118.11790"/>
  <node id="2" lat="5.84020" lon="118.11800"/>
  <node id="3" lat="5.84010" lon="118.11800"/>
  <node id="4" lat="5.84010" lon="118.11790"/>
  <node id="5" lat="5.83990" lon="118.11810">
    <tag k="name" v="Test Clinic"/><tag k="amenity" v="clinic"/>
  </node>
  <way id="100"><nd ref="1"/><nd ref="2"/><tag k="highway" v="residential"/><tag k="name" v="Test Road"/></way>
  <way id="200"><nd ref="1"/><nd ref="2"/><nd ref="3"/><nd ref="4"/><nd ref="1"/><tag k="building" v="commercial"/><tag k="building:levels" v="3"/></way>
</osm>
"""
        with tempfile.TemporaryDirectory() as temp_dir:
            root = Path(temp_dir)
            source, output = root / "fixture.osm", root / "city.json"
            source.write_text(source_xml, encoding="utf-8")
            result = build_city_data(source, output, (118.09, 5.82, 118.14, 5.86), 256.0)
            summary = validate(output)
        self.assertEqual(result["stats"]["road_segments"], 1)
        self.assertEqual(result["stats"]["buildings"], 1)
        self.assertEqual(result["stats"]["points_of_interest"], 1)
        self.assertGreaterEqual(summary["chunks"], 1)
        building = next(item for chunk in result["chunks"].values() for item in chunk["buildings"])
        self.assertAlmostEqual(building["height"], 9.6, places=1)
        road = next(item for chunk in result["chunks"].values() for item in chunk["roads"])
        self.assertEqual(road["name"], "Test Road")
        self.assertEqual(road["class"], "residential")

    def test_rejects_invalid_chunk_size(self) -> None:
        with tempfile.TemporaryDirectory() as temp_dir:
            source, output = Path(temp_dir) / "fixture.osm", Path(temp_dir) / "city.json"
            source.write_text("<osm/>", encoding="utf-8")
            with self.assertRaises(ValueError):
                build_city_data(source, output, (118.09, 5.82, 118.14, 5.86), 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
