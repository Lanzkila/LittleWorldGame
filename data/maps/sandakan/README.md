# Sandakan map data

The first region ID is sandakan_downtown. The initial fetch bounds are deliberately limited to the Sandakan city-centre/waterfront starter area; they are not the full administrative district.

## Region manifest

`region.json` defines the provisional region ID, bounds, coordinate origin, chunk size and OSM licence metadata. Its extent is not approved and spawn points intentionally remain empty until the map has been reviewed in QGIS.

## Data preparation

Run from the repository root:

    python3 scripts/maps/fetch_sandakan_osm.py

Optional arguments:

    python3 scripts/maps/fetch_sandakan_osm.py --bbox 5.8300,118.0950,5.8750,118.1400
    python3 scripts/maps/fetch_sandakan_osm.py --origin 5.8525,118.1175 --output data/maps/sandakan/downtown_osm.json

The default output is downtown_osm.json. It is generated from OSM vector geodata before packaging and is not fetched by the game at runtime.

## Output schema

Schema version 1 contains:
- region ID/name, country and state;
- WGS84 origin and requested bounds;
- local metric X/Z coordinates (X east, negative Z north);
- roads with OSM way ID, name, road type, width, surface, one-way flag and chunk keys;
- closed building footprints with OSM way ID, building type, estimated height and chunk keys;
- selected land/water polygons, open coastline lines and named point-of-interest nodes;
- source timestamp, OSM URL, ODbL licence, attribution and raw response SHA-256.

Building heights estimated from tags or defaults are placeholders for blockout generation, not surveyed building heights. Missing tags must not be interpreted as real dimensions. Important landmarks require manual reference/model review.

## Licensing and distribution

OpenStreetMap data is licensed under ODbL 1.0. Public distribution must include appropriate attribution to OpenStreetMap contributors and must comply with ODbL terms, including share-alike where applicable to a derived database.

Required game credit:

    © OpenStreetMap contributors
    https://www.openstreetmap.org/copyright

Do not fetch, cache or redistribute bulk raster/vector tile archives from the public OSM tile servers. Fetch geodata using the Overpass API or an approved extract provider, then create the game's own geometry from that data.

## Snapshot policy

The generated JSON is build input and should not be committed until its schema, source date, source hash, licence decision and region bounds have been reviewed. The first release should use a pinned dataset snapshot so map changes do not happen invisibly between APK builds.


## Current schema limitations

- This first importer reads tagged OSM ways and selected tagged nodes. Multipolygon relations and relation-based building footprints are not assembled yet.
- Open coastlines are retained as lines; a coastline line alone is not yet a watertight sea/terrain mesh.
- Terrain elevation is not included. The city blockout will need a separately prepared elevation/terrain layer.
- Buildings without explicit height/levels use type-based estimates. These are only blockout heights, not verified real-world measurements.
- Ways that touch the query boundary may include nodes just outside the bounding box. Boundary clipping and road-portal stitching must be handled before region streaming.
- The current normalizer is data preparation only. It does not yet create Godot meshes, collisions, roads, vehicles or a playable city scene.
