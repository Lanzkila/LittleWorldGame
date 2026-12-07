# Little World — Sandakan Simulator

Little World is transitioning into a third-person 3D open-world city simulator. The first region is based on the real street and building layout of central Sandakan, Sabah, Malaysia. New districts are planned to unlock one at a time after they are built and tested.

## Project direction

- **First platform:** Android. Windows/PC remains a planned target.
- **Runtime engine:** Godot 4.7.2.
- **Current development version:** `0.1.0-dev.19` (Sandakan city-world foundation).
- **Gameplay target:** Third-person exploration, walking, driving, city traffic, pedestrians, jobs, errands and district progression.
- **World source:** OpenStreetMap vector data, converted into offline 3D roads and building footprints.
- **Production tools:** Blender for 3D modelling/optimization; QGIS and GDAL/PROJ for map inspection and geospatial preparation.
- **Asset direction:** Free, licence-checked CC0 packs such as Quaternius Downtown City MegaKit, Kenney Car Kit and Poly Haven materials.
- **Offline support:** The city map is packaged into the game as a dated OSM snapshot. The game does not need to stream public map tiles at runtime.

Godot is the only engine shipped in the APK. Blender and QGIS are content-production tools, not extra runtime engines.

## First map: Sandakan

The first development boundary covers the central city-core and harbour-side urban area around Sandakan. The initial area is intentionally limited; it is not the whole Sandakan municipal district.

The map build extracts OSM data from Geofabrik, clips it to the starter boundary, converts road segments and building footprints into local metre coordinates, and groups geometry into 256 m chunks. Godot loads nearby chunks around the player and unloads distant chunks.

The current renderer uses road meshes and extruded building massing as the first geometry pass. Building heights are estimated when OSM does not provide height/level tags. Elevation, coastlines, high-detail landmarks, vehicles and traffic are still being developed.

## Prepare the map

On Ubuntu/Debian, install the map extraction dependency and generate the current Sandakan data:

    sudo apt-get update
    sudo apt-get install --yes osmium-tool python3
    bash scripts/assets/fetch_sandakan_osm.sh

The script creates data/world/sandakan_city.json for Godot and removes its temporary PBF/XML work files. The generated JSON is ignored by Git and recreated during Android CI before project import/export.

To inspect the converted street/building geometry in QGIS, export the local-metre runtime data back to WGS84 GeoJSON:

    python3 tools/sandakan_map/export_qgis_geojson.py data/world/sandakan_city.json build/sandakan-inspection.geojson

Open build/sandakan-inspection.geojson in QGIS to review the starter boundary and feature alignment.

Open project.godot with Godot 4.7.2 after map data generation. Press F5 to run the project. The illustrated intro remains the launch screen; the main menu now opens the Sandakan city scene.

## Controls

- **PC:** WASD to walk, right mouse button + drag to rotate the camera, Escape to pause.
- **Android:** On-screen directional pad to walk, drag the right side of the screen to rotate the camera, pause button at the upper-right.
- **Driving:** Vehicle controls and enter/exit support are planned for a later city milestone and are not yet complete.

## Current implementation status

- Sandakan OSM boundary and PBF extraction script added.
- Python converter and map-data validation added, with fixture-based unit tests.
- Road segments and building footprints split into 256 m chunks.
- Godot city scene, chunk streamer, road mesh, extruded building mesh and simplified building collision added.
- New city HUD and free-look third-person camera controls added.
- Main menu route changed from the island to Sandakan.
- Previous island scene preserved at scenes/world/legacy_island.tscn for reference and rollback.

This is a foundation build, not a finished GTA-scale simulator. Terrain elevation, coastline shaping, authored city assets, drivable vehicles, NPC/traffic simulation, jobs, interiors and district unlocking remain on the roadmap. No Android device performance or visual test is claimed until the APK has actually been installed and tested on hardware.

## Free asset and map licences

- OpenStreetMap data: ODbL 1.0; show the required © OpenStreetMap contributors attribution. See licenses/OSM_ODbL_1.0.md.
- Quaternius Downtown City MegaKit: pack page identifies CC0; free Standard download contains a subset of the full pack.
- Kenney Car Kit: CC0 1.0 Universal.
- Poly Haven: CC0 for its published models, textures and HDRIs.

The selected packs are planned for integration. They are not described as bundled until the specific files have been downloaded, licence-checked, imported and tested. See docs/ASSET_CREDITS.md and docs/SANDAKAN_SIMULATOR.md.

## Repository structure

- scenes/ — main intro, menu, player, legacy island and Sandakan city scenes.
- scripts/world/city/ — city chunk streaming and 3D geometry generation.
- scripts/assets/ — OSM and existing asset preparation scripts.
- tools/sandakan_map/ — OSM XML converter, data validator and unit tests.
- data/catalogs/ — retained legacy catalog/save definitions.
- docs/ — city architecture, test plan, roadmap, asset credits and Android build instructions.
- release notes/ — versioned change notes.
- builtsrc/version.kt — single source for app version numbers.
- scripts/build/version.rb — checks and synchronizes Godot, Android export and README version values.
- fastlane/ — Android validation, signed APK build and verification lanes.

## Build and release

The GitHub Actions workflow installs Godot 4.7.2, Android SDK/NDK, Ruby/Fastlane and osmium-tool. It builds the Sandakan OSM data, runs Python tests, imports the Godot project, compiles GDScript, runs a city-world smoke test, exports a signed APK, verifies package/version/signature and creates SHA-256 checksums.

Use the existing two signing secrets only:

- LITTLEWORLD_KEYSTORE_BASE64
- LITTLEWORLD_KEYSTORE_PASSWORD

See docs/ANDROID_BUILD.md for the release workflow and signing details. See docs/ROADMAP.md for the completion gates before calling the city simulator playable.
