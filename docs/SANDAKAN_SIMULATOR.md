# Sandakan 3D City Simulator

## Target experience

Little World is moving from a small cozy-island prototype to a third-person open-world city simulator. The experience takes inspiration from the freedom of large city-driving games, while using original project code and legally reusable assets. It does not use GTA game files, Rockstar models, maps, textures, audio or trademarks.

The first mapped region is a bounded central Sandakan area. The complete Sandakan municipal district is not loaded at once. Additional areas are planned as separate districts that become available one at a time.

## Engine and free production tools

| Tool | Role | Runtime dependency |
|---|---|---|
| Godot 4.7.2 | Main 3D game engine, Android runtime, physics, UI and world streaming | Yes |
| Blender | Model creation, cleanup, LOD generation, collision simplification and GLB export | No |
| QGIS | Inspect OSM geometry, validate the starter boundary, inspect elevation and plan district splits | No |
| GDAL / PROJ | GIS conversion and projection support when required by the map pipeline | No |
| OpenStreetMap + Geofabrik | Road, building footprint, land-use and POI source data | No; data is packaged for offline play |

Only Godot runs inside the Android game. Blender, QGIS and GIS command-line tools are build-time/editor tools, not extra game engines bundled into the APK. This avoids paying for or shipping several runtime engines.

## First map area

The initial OSM extract uses this starter bounding box:

- West: 118.0950° E
- East: 118.1450° E
- South: 5.8250° N
- North: 5.8650° N
- Local projection origin: 5.84020° N, 118.11790° E
- Chunk size: 256 × 256 metres

This is a starter city-core boundary around central Sandakan and the harbour-side urban area, not a claim that the whole municipality is finished. The boundary and visible geometry must be inspected in QGIS/Godot before the first playable-zone gate is signed off.

## Map build pipeline

1. Download the Malaysia/Singapore/Brunei OSM PBF extract from Geofabrik.
2. Use osmium-tool to clip the dataset to the Sandakan starter boundary and retain complete ways.
3. Convert the bounded PBF to OSM XML.
4. Run tools/sandakan_map/osm_to_city_json.py.
5. Validate the generated data with tools/sandakan_map/validate_city_json.py.
6. Godot reads data/world/sandakan_city.json and streams nearby 256 m chunks.
7. Road segments become road meshes; building footprints become extruded 3D shells with simplified collision.

For geographic inspection, run tools/sandakan_map/export_qgis_geojson.py to convert the generated local-metre data back to WGS84 GeoJSON, then open the result in QGIS.

The generated JSON is deliberately not committed because it is regenerated from the current OSM source for the build. It is included in the Android export after the build pipeline creates it. The PBF and intermediate XML are temporary files and are removed after conversion.

### Local preparation

On Ubuntu/Debian:

    sudo apt-get update
    sudo apt-get install --yes osmium-tool python3
    bash scripts/assets/fetch_sandakan_osm.sh

Then open project.godot with Godot 4.7.2 and run the project. The generated file can be deleted at any time and recreated with the same script.

## World rendering strategy

- Load only chunks near the player; unload distant chunks and keep a small retention ring to reduce repeated load/unload churn.
- Build road meshes and building shells per chunk to reduce the number of scene nodes and draw calls.
- Use simplified convex collision for building shells; do not use detailed render meshes as high-cost collision.
- Use MultiMesh for repeated small props such as lamps, bollards, street signs and vegetation once those assets are introduced.
- Keep imported building/vehicle meshes at mobile-friendly texture sizes and provide LOD variants.
- Do not create thousands of independent physics bodies for traffic or decoration.
- Maintain a low-cost GL Compatibility rendering path for Android.

## Data and licensing

OpenStreetMap data is licensed under ODbL 1.0. The game must retain the visible © OpenStreetMap contributors credit and include source/licence information in project documentation and packaged notices. The repository notice is licenses/OSM_ODbL_1.0.md. OSM data is a snapshot at build time. It does not provide live road closures, live traffic, live building changes or live satellite imagery.

The converter currently uses roads, closed building ways, selected named POI nodes and OSM height/level tags. When OSM has no building height, the converter estimates a plausible massing height. Those estimated heights are visual approximations, not surveyed building measurements. Multipolygon building relations, full elevation and terrain contours are not yet part of the first converter pass.

## Art direction and selected free assets

The target is a detailed but mobile-optimized city-simulator look rather than a blocky voxel world. The map geometry supplies the true street and building layout; authored 3D models provide richer facades, roof details, street furniture, cars, people and landmarks.

Selected CC0 sources for upcoming integration:

- Quaternius Downtown City MegaKit — modular city structures and street pieces.
- Kenney Car Kit — unbranded cars, vans and trucks for traffic and driving prototypes.
- Poly Haven — CC0 PBR materials, environment textures and selected props.

Each downloaded pack must be checked against its own licence file and exact pack page. Free standard downloads may contain fewer files than paid source bundles. Only files actually downloaded, imported, optimized and checked are marked integrated in docs/ASSET_CREDITS.md.

## Gameplay milestones

1. Third-person walking and camera control in the Sandakan street map.
2. Drivable vehicle prototype with enter/exit and a camera that switches between on-foot and driving modes.
3. Basic road-following traffic and pedestrian schedules, with distance-based activation.
4. City activities such as delivery, taxi, errands and shop interactions.
5. District unlocks and saved progress.
6. Day/night, weather, ambient sound and higher-detail landmarks.
7. District expansion beyond the starter city core.

A feature is not considered done merely because its script compiles. It must be exercised in Godot, checked in the exported Android APK and visually reviewed on a physical phone.
