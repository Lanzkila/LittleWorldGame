# Little World — Sandakan Simulator

A single-player 3D open-world city-life and driving simulator. The first playable region is planned around **Sandakan, Sabah, Malaysia**, with new districts and surrounding areas introduced progressively.

## Project direction

- **Current development version:** `0.1.0-dev.18` (last published APK is the legacy island prototype; Sandakan simulator is under development).

- **Game style:** third-person open-world exploration and civilian life simulation, with free-roam driving, traffic, pedestrians, jobs, deliveries, shops and discoverable locations.
- **First region:** Sandakan city centre. The road layout and building footprints will be generated from licensed geospatial data; important local landmarks will receive hand-authored 3D treatment.
- **Expansion:** additional Sandakan districts/areas are separate unlockable world regions. The first release is not the entire Sandakan administrative district.
- **Primary runtime engine:** Godot 4.7.2, targeting Android first and Windows/PC later.
- **Free content pipeline:** Blender for original and adapted 3D models; QGIS for geospatial preparation; CC0/QAL asset sources for vehicles, buildings, characters, props, PBR materials and audio.
- **World streaming:** the city is split into spatial chunks and loaded around the player. Distant buildings use lower-detail representations; repeated scenery uses batching.
- **Offline-first:** gameplay and the first city map are intended to work without a live map connection. Map data is prepared before a game build, not fetched while playing.
- **Original work:** the game uses GTA as a high-level reference for open-world scale and camera/gameplay language only. No GTA code, models, textures, map data, logos or audio are used.

## Current repository state

0.1.0-dev.18 is the last published cozy-island prototype. It is retained as historical development work and is **not** the new Sandakan simulator. The new direction is being developed on a separate feature branch. Do not publish a new APK until the Sandakan map pipeline, city scene, controls, driving prototype and CI checks are ready.

## Technical pipeline

1. Obtain OpenStreetMap geodata for the provisional downtown bounding box using `python3 scripts/maps/fetch_sandakan_osm.py`.
2. Convert latitude/longitude into a local metric coordinate system and normalize roads, building footprints and useful land/water features.
3. Prepare terrain, road surfaces, building shells and landmark references with QGIS and Blender.
4. Import optimized GLB/glTF models into Godot.
5. Stream city chunks around the player and keep gameplay resources local.
6. Validate import, scripts, scene startup, map schema, Android export and signed APK before release.

See:
- [Game Design](docs/GAME_DESIGN.md)
- [Technical Architecture](docs/ARCHITECTURE.md)
- [Roadmap — Part 1](docs/ROADMAP.md)
- [Roadmap — Part 2](docs/ROADMAP_PART_2.md)
- [Engine and Asset Pipeline](docs/ENGINE_AND_ASSET_PIPELINE.md)
- [Asset Credits and Licences](docs/ASSET_CREDITS.md)
- [Android Build](docs/ANDROID_BUILD.md)

## Repository map

- assets/branding/ — original Little World branding.
- assets/external/ — downloaded third-party asset cache; excluded from Git and rebuilt from pinned manifests.
- data/maps/sandakan/ — provisional `region.json`, source notes and generated OSM-derived game data.
- scripts/maps/ — geodata fetch, normalization and map validation utilities.
- scenes/ — Godot scenes.
- scripts/ — world, player, UI, save and gameplay systems.
- docs/ — design, architecture, roadmap, testing and asset provenance.
- release notes/ — versioned release records.
- builtsrc/version.kt — single source for Android version numbers.
- fastlane/ — Godot validation, Android build and APK verification.

## Development and release rules

- Keep the currently published 0.1.0-dev.18 release immutable.
- Write the next version's release notes before changing the version source or running an APK build.
- Run Godot headless import, script compilation, map-data validation, scene startup, Android export, package/version checks, signing verification and SHA-256 generation.
- A successful headless build does not count as a physical-device test. FPS, frame pacing, memory, heat, touch controls, vehicle handling and save persistence must be marked device-tested only after an actual Android test.
- Do not mark a roadmap item [DONE] without corresponding validation evidence.

The full scope and acceptance gates are maintained in [Roadmap — Part 1](docs/ROADMAP.md).
