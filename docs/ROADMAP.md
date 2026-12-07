# Little World Roadmap — Part 1: Sandakan Simulator

**Project direction: [WIP]** The published 0.1.0-dev.18 APK remains the historical cozy-island prototype. This roadmap governs the new open-world city simulator. No new APK is considered ready until the map, city world, driving slice and Android validation gates pass.

## Phase 0 — Direction and technical foundation [WIP]

- [x] Confirm Sandakan as the first real-world-inspired map.
- [x] Confirm Godot as the one runtime engine; Blender and QGIS are content tools.
- [x] Define offline map-data preparation and open geodata licence requirements.
- [x] Define a progressive region-unlock model instead of loading the whole district at once.
- [x] Preserve the published island prototype and its existing save code while replacement systems are developed.
- [x] Write the game design, architecture, engine/tool pipeline, asset provenance, region-expansion and testing documents.
- [x] Add a provisional `sandakan_downtown` region manifest with an explicitly unapproved starter bounding box.
- [ ] Review the complete pivot documentation and approve the first-city coverage boundary in QGIS.

## Phase 1 — Sandakan geodata pipeline [WIP]

- [x] Establish a source/licence policy for OpenStreetMap geodata.
- [x] Implement a bounded fetcher with retry, timeout, explicit user-agent, response-size limit and controlled output path.
- [x] Normalize OSM nodes/ways into a versioned local-metre JSON schema, including roads, building footprints, land/water polygons, open coastline segments and POI nodes.
- [x] Record source timestamp, source endpoint, OSM element IDs, attribution, bbox, origin and raw-response SHA-256.
- [x] Reject empty road datasets, malformed road/building geometry and duplicate road/building/coastline/POI IDs.
- [x] Add an offline map fixture and automated tests for projection, road width, building height, coastline preservation and schema validation; all 9 Python unit tests passed locally; the CLI fixture export was also checked separately.
- [ ] Review the first downtown Sandakan bounding box and inspect the generated road/building layout in QGIS.
- [ ] Decide whether the first dataset will be committed as a pinned snapshot or fetched and checksum-pinned during release preparation.

**Acceptance gate:** reproducible map input, documented ODbL compliance, no dependence on public raster-tile scraping, and a validated offline dataset.

## Phase 2 — First Sandakan city blockout [TODO]

- [x] Add the provisional `sandakan_downtown` region manifest.
- [ ] Confirm safe player/vehicle spawn points against inspected roads and terrain.
- [ ] Replace the circular island world with a city-world scene after the map dataset is ready.
- [ ] Generate connected road strips and intersections from OSM road geometry.
- [ ] Generate building footprints and height-based building shells.
- [ ] Add terrain elevation, coastline, sea plane and waterfront transition.
- [ ] Add road markings, sidewalks, traffic signs, street lights and basic street props.
- [ ] Hand-model or heavily refine the recognizable downtown landmarks.
- [ ] Add collision for streets, sidewalks, building shells and coastline boundaries.
- [ ] Add a minimap/debug overlay that verifies player position against the imported road network.

**Acceptance gate:** the player can walk through a recognizable, connected downtown blockout; geometry aligns with the map data; collision and spawn are valid; the scene opens without missing resources.

## Phase 3 — Open-world player controller [TODO]

- [ ] Replace island-radius movement clamping with region-aware world boundaries and safe recovery.
- [ ] Add a polished third-person camera with collision, smoothing and sensitivity settings.
- [ ] Add walk, run, jump and interaction states with animation-ready interfaces.
- [ ] Keep the existing customizable avatar only if it can be rigged and animated cleanly; otherwise migrate to a compatible rig without deleting the character creator data.
- [ ] Add mobile virtual stick, camera drag, interact and pause controls.
- [ ] Add a PC keyboard/mouse/controller profile.
- [ ] Validate save/restore of player position using a safe spawn fallback.

**Acceptance gate:** stable walking and camera control on Android and PC, with no boundary teleport loops, null references or stuck-player states.

## Phase 4 — First drivable vehicle [TODO]

- [ ] Select a CC0 vehicle model with a suitable glTF/GLB source and record its licence/hash.
- [ ] Implement enter/exit interaction and a reliable seat anchor.
- [ ] Implement acceleration, braking, reverse, steering and handbrake.
- [ ] Implement collision, suspension/ground contact and safe respawn.
- [ ] Add vehicle-follow camera with collision handling.
- [ ] Add mobile throttle, brake, reverse and steering controls.
- [ ] Add keyboard/controller bindings for PC.
- [ ] Save selected vehicle and safe parked position without persisting unstable physics velocity.
- [ ] Add a driving course around the first road loop and automated physics smoke tests.

**Acceptance gate:** a player can enter, drive around a connected city road loop, stop, exit and continue on foot without clipping or losing control.

## Phase 5 — City life simulation [TODO]

- [ ] Add pedestrian NPCs with bounded local navigation and low-cost schedules.
- [ ] Add a lane graph from road data and a small number of traffic vehicles.
- [ ] Add intersection-aware traffic movement, collision avoidance and despawn/respawn by simulation radius.
- [ ] Add a day/night cycle and optional weather.
- [ ] Add a first job/activity loop such as parcel delivery or taxi pickup.
- [ ] Add city services, points of interest, map markers and route hints.
- [ ] Keep all first-release gameplay playable offline.

**Acceptance gate:** NPCs and traffic do not create unbounded per-frame work, overlap the player constantly, or cause frame-time spikes on the target device.

## Phase 6 — Visual quality and performance [TODO]

- [ ] Build a cohesive realistic/stylized-realistic city art direction using curated free assets plus custom Blender work.
- [ ] Replace generic shells at key points with curated landmark models.
- [ ] Add PBR road, concrete, roof, glass, vegetation and waterfront materials with mobile texture budgets.
- [ ] Use LOD/HLOD, occlusion/frustum culling, MultiMesh and spatial chunk streaming.
- [ ] Add low/medium/high graphics profiles for Android hardware.
- [ ] Run scene-level draw-call, triangle, texture and memory diagnostics.
- [ ] Measure FPS, frame pacing, memory, storage, startup time and temperature on physical phones.

**Acceptance gate:** no severe visual pop, broken collision, repeated chunk loads, memory growth or thermal throttling during a representative drive/walk session.

## Phase 7 — Release and quality gate [TODO]

- [ ] Complete the map/asset provenance audit and include all required licences/credits.
- [ ] Run the full Godot import and GDScript compile suite.
- [ ] Run map schema, chunk lifecycle, road geometry, vehicle and save migration tests.
- [ ] Run the full Android signed APK workflow and verify package, version, signature and SHA-256.
- [ ] Install and test the APK on a physical Android device.
- [ ] Validate touch input, camera, driving, collision, save persistence, FPS, RAM, heat and storage.
- [ ] Confirm Windows/PC export separately after Android's city slice is stable.
- [ ] Mark release notes and this roadmap only with evidence-backed [DONE] items.

## Release rule

The next development version must not be built just to display a new label or a placeholder city screenshot. It must contain a real, offline Sandakan region slice with a working player controller. The old 0.1.0-dev.18 release remains unchanged as an archived prototype.
