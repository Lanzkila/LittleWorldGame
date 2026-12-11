# Little World — City Simulator Test Plan

This plan replaces the old island-focused manual checklist for the active game world. The archived island scene is not part of the normal startup route.

## 1. Map data preparation

- [ ] Confirm osmium-tool is available in the build environment.
- [ ] Run scripts/assets/fetch_sandakan_osm.sh from a clean checkout.
- [ ] Confirm the generated data/world/sandakan_city.json is non-empty.
- [ ] Confirm the generated JSON declares OpenStreetMap, ODbL-1.0 and © OpenStreetMap contributors.
- [ ] Confirm the starter data contains road segments, building footprints and chunk metadata.
- [ ] Check the generated geometry boundary in QGIS before treating the area as verified.
- [ ] Compare road intersections, building footprints and named POIs with the current Sandakan map source.

## 2. Automated checks

Run the Python fixture tests:

    PYTHONPATH=tools/sandakan_map python3 -m unittest discover -s tools/sandakan_map/tests -p 'test_*.py' -v

Run the real data build:

    bash scripts/assets/fetch_sandakan_osm.sh

Then open/import the project with Godot 4.7.2 and run:

    godot --headless --editor --quit
    godot --headless --script scripts/tests/gdscript_compile_smoke_test.gd
    godot --headless --script scripts/tests/sandakan_city_smoke_test.gd

The city smoke test must report SANDAKAN_CITY_SMOKE_PASS. The scene startup log should include SANDAKAN_CITY_PASS with non-zero road/building counts. These tests run in GitHub Actions through Fastlane before APK export.

## 3. Sandakan world visual review

- [ ] Confirm the player spawns on a road-side position near the configured Sandakan map origin.
- [ ] Confirm the main road layout corresponds to the selected Sandakan starter boundary.
- [ ] Confirm road meshes have no obvious gaps, flipped faces or severe z-fighting.
- [ ] Confirm building footprints align with the source map and do not float or sink.
- [ ] Confirm building heights stay within reasonable limits and do not become extreme because of malformed tags.
- [ ] Confirm building collisions block the player without trapping the player in the road.
- [ ] Confirm nearby chunks load as the player moves and distant chunks unload.
- [ ] Confirm chunk streaming does not create repeated duplicate geometry or steadily increasing memory usage.
- [ ] Inspect fog, daylight, ground material and object silhouettes on a phone-sized viewport.
- [ ] Confirm OSM attribution remains visible and readable.

## 4. Player, camera and UI

- [ ] Move in all four directions using WASD.
- [ ] Rotate the camera using right-mouse drag.
- [ ] Confirm camera pitch cannot flip upside down or point directly through the ground.
- [ ] Confirm movement remains camera-relative after rotating the view.
- [ ] Confirm the player is not constrained by the previous island radius.
- [ ] Confirm falling below the world returns the player to the initial spawn.
- [ ] Confirm mobile directional buttons press/release without leaving a movement action stuck.
- [ ] Confirm dragging the right side of the screen rotates the camera without triggering the movement pad.
- [ ] Confirm Pause and Return to Title work and pause state is cleared after leaving the world.

## 5. Android hardware gate

- [ ] Install the signed APK on a physical Android phone.
- [ ] Check touch button sizing, camera look sensitivity and screen-safe areas.
- [ ] Check frame rate in the starter district while moving and turning the camera.
- [ ] Check memory growth while walking across multiple chunks and returning to the spawn.
- [ ] Check device temperature and battery drain over a 10-minute session.
- [ ] Confirm no crash, black screen, missing resource, freeze or accidental pause-state lock.
- [ ] Confirm the APK installs and opens on both arm64-v8a and armeabi-v7a export targets, where supported.
- [ ] Capture screenshots/video evidence of city alignment and player controls.

## 6. Known implementation gaps

The current city scene is a foundation pass. It does not yet include surveyed elevation, realistic coastal terrain, OSM multipolygon buildings, authored landmarks, polished city assets, drivable cars, NPC pedestrians, traffic AI, jobs, interiors or district unlocking. The generated OSM data is an offline snapshot, not a live map or live traffic service.

No physical-device test is marked passed until a real device run has been completed and recorded. CI success alone does not prove visual quality, mobile performance or gameplay feel.
