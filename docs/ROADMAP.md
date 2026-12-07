# Little World Roadmap

**Current direction:** Third-person 3D open-world city simulator, starting with Sandakan, Sabah. The previous cozy island prototype is retained as legacy source and is no longer the active game world.

## Part 0 — Direction and technical foundation

- [x] Keep Godot 4.7.2 as the only runtime game engine.
- [x] Define Blender as the 3D modelling/optimization tool and QGIS/GDAL as map inspection/preprocessing tools.
- [x] Create a bounded Sandakan OpenStreetMap extraction pipeline.
- [x] Convert road/building geometry to local-metre coordinates and 256 m chunks.
- [x] Validate generated OSM metadata, geometry and required ODbL attribution.
- [x] Add a Godot chunk streamer and procedural road/building massing renderer.
- [x] Preserve the old island scene as scenes/world/legacy_island.tscn.
- [x] Change the main menu route to the Sandakan city scene.
- [x] Add a dedicated city HUD and third-person camera look controls.
- [ ] Run the first complete CI validation against a real Geofabrik extract and fix any reported toolchain/runtime errors.
- [ ] Review the generated city boundary and geometry in QGIS/Godot; verify the map aligns with real Sandakan streets.
- [ ] Verify the first signed Android test APK on a physical device.

## Part 1 — Sandakan starter city

### 1.1 Real map and terrain
- [x] Extract the starter area from the Malaysia/Singapore/Brunei OSM dataset.
- [x] Keep the map build offline after its OSM snapshot is packaged.
- [x] Generate roads, building footprints and named POI nodes from OSM.
- [x] Split road segments and building footprints into streamable chunks.
- [ ] Add OSM multipolygon buildings, land-use polygons and water/coastline features.
- [ ] Add elevation/terrain data and shape the Sandakan hills, coast and waterfront.
- [ ] Validate roads, crossings, building footprints and key intersections against current map imagery/source data.
- [ ] Add verified named landmarks in the first district, with handcrafted geometry where a flat extrusion is not enough.

### 1.2 City art and environment
- [ ] Import the free CC0 Quaternius Downtown City MegaKit standard assets that fit the target art direction.
- [ ] Import the Kenney Car Kit and define a low-poly but detailed vehicle material/scale standard.
- [ ] Integrate selected Poly Haven CC0 PBR materials at 1K/2K mobile texture sizes.
- [ ] Use Blender to clean meshes, create LODs, simplify collisions and export optimized GLB files.
- [ ] Add sidewalks, road markings, lamps, signs, traffic lights, trees, fences and street furniture.
- [ ] Replace generic extruded building shells at important locations with modular authored building models.
- [ ] Add a sea/waterfront visual pass and a coherent Sandakan tropical lighting setup.
- [ ] Confirm no asset is missing, floating, incorrectly scaled, duplicated or using an unverified licence.

### 1.3 Player and driving
- [x] Keep the existing third-person player model and CharacterBody movement controller.
- [x] Remove the island-radius lock when entering the city world.
- [x] Add desktop and Android camera drag/look support.
- [x] Add city-specific on-screen movement and pause controls.
- [ ] Tune movement speed, acceleration, collision and camera follow for urban streets.
- [ ] Add a drivable vehicle with stable steering, braking, reverse and collision.
- [ ] Add enter/exit vehicle logic, player visibility switching and camera handoff.
- [ ] Add touch steering/throttle/brake controls and a customizable control layout.
- [ ] Test driving and collisions at intersections, slopes and narrow streets.

### 1.4 City life simulation
- [ ] Add a small first group of named NPC pedestrians with navigation and safe fallback paths.
- [ ] Add a lightweight traffic controller that follows road segments and activates only near the player.
- [ ] Add traffic lights and basic road priority at key intersections.
- [ ] Add first missions: local delivery, taxi pickup and simple errands.
- [ ] Add shop entrances and a small set of usable interiors.
- [ ] Save mission progress, money, owned vehicles and district unlocks locally.
- [ ] Add day/night, weather and ambient city audio without making either system mandatory.

### 1.5 First district release gate
- [ ] Player can walk around the mapped core without falling, clipping or becoming trapped.
- [ ] Main road layout visibly matches the chosen Sandakan starter boundary.
- [ ] Buildings sit on the ground and have sensible heights, collisions and readable silhouettes.
- [ ] At least one vehicle can be driven using both desktop and Android controls.
- [ ] Traffic and pedestrian simulation remain stable and are capped by distance/active-agent budgets.
- [ ] Save/continue retains player and simulator progress.
- [ ] CI builds a signed APK and validates package ID, version and signature.
- [ ] Physical Android testing verifies touch controls, FPS, memory, heat and 10-minute stability.
- [ ] No known crash, freeze, infinite loop, runaway spawn or blocking collider remains.

## Part 2 — District unlocks and Sandakan expansion

See ROADMAP_PART_2.md. Work starts only after Part 1's first-district release gate is satisfied.

Planned district sequence:
1. Bandar Sandakan — starter city core.
2. Harbour Square and waterfront.
3. Sim-Sim and the coastal settlement roads.
4. Nearby residential districts.
5. Further Sandakan destinations and outer roads.

Districts may be present in the data cache before they are playable, but must remain locked until their gameplay and performance requirements pass.

## Part 3 — Long-term simulator systems

- [ ] Expand NPC variety, schedules, pedestrian navigation and traffic behaviour.
- [ ] Add more jobs, deliveries, taxi routes, vehicle types and customization.
- [ ] Add interiors for selected shops, service buildings and public locations.
- [ ] Add a map screen, navigation markers and saved points of interest.
- [ ] Add optional vehicle ownership, garages and local economy.
- [ ] Expand the same world-building pipeline to additional Sabah towns only after Sandakan is stable.

## Technical rules

- Godot is the only engine shipped in the Android app. Blender, QGIS and GIS utilities are development/build tools.
- The game remains offline-first. OSM data is packaged as a dated snapshot; no live map tiles or live traffic service is assumed.
- Use chunk streaming, LOD, occlusion, MultiMesh and strict active-agent budgets.
- Do not bundle public map tile caches or scrape satellite imagery. Use OSM vector data and assets with explicit reusable licences.
- No GTA/Rockstar game files, models, textures, sounds, code, maps or trademarked assets.
- Do not mark any visual, device or performance gate complete without a real test result.
- Keep version source, synchronized project/export files and release notes updated before APK builds.
