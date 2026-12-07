# Little World — Game Design

## High concept

Little World is changing from a cozy island-life game into a **3D open-world city-life and driving simulator**. The player explores a real-world-inspired Sandakan map, walks through streets and waterfront areas, drives vehicles, meets simulated residents and completes optional civilian activities.

The experience takes inspiration from the scale, freedom of movement and third-person presentation associated with large open-world games. It must retain its own identity, code, art, characters, map implementation and mission design. It must not reuse GTA assets, extracted GTA map data, trademarks, audio or proprietary game code.

## World and visual direction

- Real-world geography is the base: street alignments, intersections, coastline, building footprints and selected points of interest from OpenStreetMap.
- Buildings generated from map footprints are blockout shells only. Important buildings and recognizable Sandakan landmarks receive custom, higher-quality models and materials.
- The target look is a grounded, modern 3D city simulator, not voxel, Minecraft, Roblox-block or toy-island styling.
- Use cohesive PBR materials, natural lighting, believable proportions, layered street dressing, traffic infrastructure, varied vegetation and animated residents.
- Use original or licensed GLB/glTF assets. Every downloaded asset must have a recorded source, licence, file hash and intended role.
- Low-poly Kenney/Quaternius models are suitable for greybox, distant fill and prototype testing only where their style is visibly acceptable; major landmarks, close-up buildings, main vehicles and characters need a more grounded PBR finish.
- Large urban vistas may use simplified silhouettes and impostor/HLOD representations; the player-facing street uses higher detail.

## First playable region — Sandakan city centre

The first release slice is the central Sandakan urban area, beginning around the city centre and waterfront. Exact coverage is fixed by a reviewed map-data bounding box, not by a whole-district label.

The first slice should include:
- A connected, drivable road network with intersections and sensible road widths.
- Pedestrian routes and sidewalks where source data supports them.
- Building footprints and extruded building shells, with a curated set of recognizable landmarks.
- Coastline/waterfront geometry and visible sea horizon.
- A player spawn, safe walking area, vehicle spawn and basic navigation landmarks.
- Region boundaries that clearly show which surrounding areas are not yet playable.

A map record does not automatically mean a building is enterable. Interiors are hand-authored and introduced selectively after the street-level world is stable.

## Core player loop

1. Spawn in an unlocked Sandakan district.
2. Explore on foot or enter an available vehicle.
3. Find a job, service, point of interest or optional activity.
4. Complete the activity and receive local progression/rewards.
5. Unlock new vehicles, customizations, activities or the next district.
6. Save progress locally and continue offline.

## Player and camera

- Third-person character controller with smooth camera follow, camera collision and mobile-friendly touch controls.
- Walk, run, jump where appropriate, interact and enter/exit compatible vehicles.
- Context-sensitive interaction prompts.
- Separate on-foot and vehicle control profiles.
- Adjustable sensitivity and camera distance.
- Inputs must support both Android touch and PC keyboard/controller.

## Vehicles and driving

The first vehicle milestone focuses on a stable civilian car:
- Enter/exit and seat transition.
- Acceleration, braking, reverse, steering and handbrake.
- Ground contact, suspension response and collision.
- A camera that follows the vehicle without clipping buildings.
- Mobile steering/throttle/brake UI with a configurable layout.
- Save-safe vehicle state; do not save a transient physics state that can trap the player.

Later vehicle types may include motorcycles, vans, buses, pickups, emergency/service vehicles and boats where the map and gameplay justify them. Vehicle models are generic or independently designed; avoid real-world manufacturer logos unless separately licensed.

## City simulation

- Pedestrian NPCs with simple schedules, local navigation and basic reactions.
- Civilian traffic that follows road lanes and obeys intersections.
- Traffic and pedestrian density adjustable for low-end devices.
- Time-of-day and weather simulation with bounded rendering cost.
- Shops, fuel/service points and selected enterable interiors.
- Jobs such as delivery, taxi, courier, driving tasks, errands and location discovery.
- Local map markers, route guidance and a district unlock state.

Traffic, NPC behaviour, weather and time are simulated locally. They are not claims of live real-world traffic or weather feeds.

## Progression and save

- Single-player, offline-first save data.
- Stable IDs for districts, points of interest, vehicles, jobs and unlocks.
- Save schema migrations must preserve existing user data.
- New districts arrive as normal game updates and are unlocked through clear progression.
- No cloud account, backend or always-online requirement for core play.

## Content and safety boundary

The GTA reference is about open-world structure, scale and freedom—not copying protected content. The first gameplay direction is civilian city simulation and driving. Graphic violence, crime systems, weapons and adult content are not part of this initial scope.

## Performance requirements

- Android is the first target; Windows/PC follows without forking gameplay logic.
- Stream world chunks by distance and unload safely.
- Use LOD/HLOD, frustum/occlusion culling, batching/instancing and texture-size budgets.
- Generate collision separately from decorative visuals where possible.
- Keep physics active only for nearby actors and vehicles.
- Avoid loading the complete Sandakan area as one scene.
- Establish measured low/mid/high device profiles before expanding the world.
