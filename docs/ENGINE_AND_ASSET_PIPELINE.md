# Realistic 3D Asset and Production Pipeline

## Non-negotiable visual target

The finished game must look like a grounded, modern 3D city simulator. **No low-poly, flat-shaded, toy-like, voxel, Roblox-like or deliberately faceted art style is allowed in the shipped game.** This applies to every asset category and every viewing distance: player characters, NPCs, animals, vehicles, buildings, landmarks, vegetation, road props, street furniture, terrain, water and environment assets.

Do not ship placeholder geometry or stylized asset packs as distant scenery. Distant objects may use optimized LOD/HLOD meshes and impostors, but they must preserve the same realistic materials, silhouette, proportions and lighting response as their high-detail source assets.

## Runtime and production tools

| Tool | Role | Runtime dependency |
|---|---|---|
| Godot 4.7.2 | Main game engine, rendering, physics, UI, world streaming and Android export | Yes |
| Blender | Modeling, retopology, UVs, rigging, animation cleanup, LOD creation, collision proxies and GLB export | No |
| QGIS | Inspect and validate Sandakan geography, boundaries, road alignment and elevation data | No |
| GDAL / PROJ / Python | Map conversion, data validation, asset manifests and repeatable build preparation | No |
| Poly Haven / ambientCG | Source candidate PBR materials and environment textures; check each asset page and licence | No |

Godot remains the only engine packaged in the Android game. Blender and GIS tools are content-production tools, not additional runtime engines.

## Asset requirements by category

### Player and NPC characters
- Use realistic, rigged humanoid models with natural body proportions, detailed faces, hair, hands, footwear and fitted clothing.
- Use a consistent skeleton and retargetable animation set for idle, walk, run, turn, interact and vehicle entry/exit.
- Avoid primitive-shape assembled bodies and mannequin-like placeholders in the final build.
- Character appearance/customization must modify real mesh materials, clothing meshes, hair and accessories rather than recolouring primitive body parts.

### Buildings and landmarks
- Use PBR facades with believable windows, doors, balconies, roof structures, signage and surface variation.
- Keep OSM footprints and heights as the geographic placement/blockout reference only; generic extruded shells are not final close-range buildings.
- Build recognisable Sandakan landmarks as custom models from verified references. Do not invent landmark details.
- Use modular assets only when their materials, scale, geometry and visual quality match the realistic target.

### Vehicles
- Use detailed civilian cars, vans, buses, motorcycles and service vehicles with realistic proportions, wheel geometry, glass, lights, interiors and PBR paint/rubber/metal materials.
- Use generic/unbranded designs unless a real manufacturer identity is separately licensed.
- Create dedicated simplified collision and suspension geometry; never use the render mesh as the physics chassis.

### Roads, environment and street props
- Use layered asphalt, concrete, curb, sidewalk and road-marking materials with plausible roughness and wear.
- Use realistic street lamps, signs, traffic lights, barriers, benches, bins, bus stops, poles and waterfront objects.
- Use detailed tropical vegetation with varied species, leaf cards/meshes and realistic trunks. Do not use primitive cone trees or toy-like foliage.
- Build coastline, water, terrain and hills from verified geographic/elevation sources, then apply realistic lighting and materials.

## Import, optimization and runtime rules

1. Prefer GLB/glTF for imported meshes, materials, textures, skeletons and animation clips.
2. Keep source archives and provenance outside the shipped asset directory; record the exact source URL, creator, licence, version and SHA-256.
3. Every asset must pass licence review before it enters the game or APK.
4. Optimize without changing the art direction: mesh cleanup, sensible topology, texture atlases, compressed textures, instancing and LOD/HLOD.
5. Lower-detail LODs must preserve the realistic art style. Polygon reduction is a technical optimization, not permission to use low-poly artwork.
6. Create separate simplified collision meshes for buildings, props and vehicles.
7. Use shared materials, batching and MultiMesh for repeated static objects; keep interactive physics actors under a strict distance-based budget.
8. Measure triangle counts, draw calls, texture memory, skeleton count, APK size, frame pacing, RAM and heat on representative Android devices.
9. Do not bundle unused models, duplicate textures, source Blender files or asset archives in the APK.
10. Do not mark an asset integrated until it is downloaded, licence-checked, imported, visually reviewed in Godot and tested in an exported build.

## Visual acceptance gate

- No placeholder, low-poly or stylized model remains in a shipping scene.
- Close, medium and distant views retain a consistent realistic appearance.
- Materials show correct scale, UVs, roughness, normal response and no obvious texture stretching.
- Models have correct real-world scale, grounded placement, working collisions and no floating/intersecting parts.
- Characters and vehicles have complete, stable animations and no visible rig deformation errors.
- All assets have recorded source and licence information.
- Android tests confirm that optimization does not introduce missing textures, broken LOD transitions, stutter, memory growth or crashes.

A model that merely imports or passes a script check is not considered visually complete.
