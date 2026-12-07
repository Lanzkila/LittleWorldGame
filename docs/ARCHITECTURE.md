# Technical Architecture — Sandakan Simulator

## Engine policy

- **Runtime:** Godot 4.7.2 is the single game runtime for the Android-first release.
- **Authoring:** Blender and QGIS are external, free/open-source content tools; they do not ship inside the game.
- **Interchange:** GLB/glTF for static and animated 3D assets; JSON for normalized geospatial metadata and data-driven content.
- **Alternative engines:** Unity and Unreal may be evaluated for isolated comparisons, but must not be embedded into the same game build or become parallel runtime implementations without an explicit migration decision.
- Keep the renderer and scene setup compatible with the Android target; do not move to a more expensive renderer without measured device evidence.

## Runtime modules

- **WorldBootstrap:** loads the selected unlocked region and sets the player's spawn.
- **RegionManager:** validates region IDs, unlock state and data manifests.
- **WorldChunkManager:** loads/unloads fixed-size spatial chunks around the player, with hysteresis to avoid rapid reload loops.
- **MapData:** reads the normalized offline map dataset and exposes roads, building footprints, water and points of interest.
- **RoadBuilder:** creates road meshes and road collision from normalized polylines.
- **BuildingBuilder:** creates lightweight blockout shells from building footprints; custom landmark scenes replace generic shells by stable feature ID.
- **Terrain:** uses prepared elevation/terrain meshes where data is available; do not assume a flat plane represents the full city.
- **Player:** third-person controller, interaction target and on-foot input profile.
- **Vehicle:** enter/exit, driving physics, camera, vehicle state and mobile controls.
- **Traffic:** lane graph, traffic actors, intersections and density budget.
- **Pedestrians:** simplified navigation and local schedules.
- **Activities:** jobs, delivery/taxi loops, services, discoveries and unlock requirements.
- **UI:** HUD, minimap/map screen, district status, route markers and touch controls.
- **SaveManager:** versioned local save data under user://.

Systems must communicate through stable IDs and typed signals rather than scene-name string checks. Large world features must not depend on a network API during gameplay.

## Geospatial import pipeline

1. Fetch a bounded OpenStreetMap data extract for the active city region using the Overpass API or an approved offline extract provider.
2. Preserve the raw response only as a temporary build input; do not bundle it unnecessarily.
3. Normalize node and way geometry into a compact project JSON schema.
4. Convert latitude/longitude to a local metric coordinate system around the region origin. Keep the original OSM element ID and tags for provenance.
5. Partition roads and buildings into 256–512 metre world chunks.
6. Validate feature counts, coordinate ranges, geometry closure, duplicate IDs and map metadata.
7. Build map geometry in the editor/build pipeline or at controlled runtime stages. Do not rebuild every mesh every frame.
8. Bundle the prepared map dataset with the APK so the first region remains playable offline.

OSM-derived data is distributed under ODbL 1.0. Preserve attribution and review share-alike obligations for the exact dataset and derived database being distributed. Never bulk-download public OSM raster/vector tiles to create an offline tile pack; use geodata extracts or a provider that explicitly permits offline distribution.

## World streaming and memory safety

- Chunk coordinates use integer grid keys derived from world-space metres.
- Load within a near radius and unload outside a larger far radius (hysteresis).
- Async loading work must be cancellable and must not add duplicate chunks.
- Keep a bounded queue for chunk generation and release references when unloading.
- Reuse shared materials and meshes; batch repeated static props.
- Keep vehicle and NPC physics active only in the near simulation bubble.
- Persist player/vehicle position only after validating that the destination region is unlocked and the coordinates are inside its bounds.
- Provide a deterministic fallback spawn if a saved coordinate points to missing or invalid map data.

## Region manifest

Each playable region has a stable ID and manifest with:
- display name and country/region.
- geographic bounds and local origin.
- map data schema version, source date and checksum.
- chunk size and available chunk list.
- spawn points and safe zones.
- road/building/landmark asset references.
- unlock requirement and prerequisite region IDs.

The first region uses sandakan_downtown. Later regions are separate manifests and chunks; they do not enlarge one monolithic scene.

## Local save and migration

Preserve the existing SaveManager until the new save model is designed and migration-tested. The city-save schema should store:
- schema version and selected region ID.
- player profile and appearance.
- player transform and last safe spawn.
- unlocked regions and completed activities.
- owned/selected vehicles and safe parked transforms.
- currency/inventory only where it supports actual simulator gameplay.
- settings such as graphics profile, camera sensitivity, control layout and audio.

Never delete the current save format or overwrite an older save during the world pivot. Add explicit migration code and backup/restore tests before switching the default save path.

## Scene migration

The cozy island scenes and systems are legacy prototype material. They remain in the repository until a city-scene replacement passes CI and gameplay review. Do not remove character customization, save utilities or reusable UI code until the replacement has equivalent tested functionality.

## Validation boundaries

CI can prove script parsing, resource imports, map schema checks, scene startup, Android package identity, signature and checksum. It cannot prove realistic vehicle feel, visual quality, touch usability, FPS, memory or thermal performance on a physical phone. Those require an actual device test and must remain visibly open until performed.
