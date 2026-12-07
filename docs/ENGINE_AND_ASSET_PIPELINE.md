# Free Engine, Tools and Asset Pipeline

## Runtime-engine decision

The project keeps **Godot 4.7.2** as its only runtime engine for the Android-first build. Godot is MIT-licensed and does not charge engine royalties. Godot 4.8 is still an RC at the time of this direction reset, so it is not adopted as the production baseline yet.

Other engines are evaluated as alternatives, not mixed into one APK:

| Engine | Free tier / licence | Project decision |
|---|---|---|
| Godot | MIT, free and open source, no engine royalties | **Selected runtime** |
| Unity Personal | Free for eligible individuals/organisations below the current US$200,000 revenue/funding threshold | Alternative only; migration would require a separate port |
| Unreal Engine | Free to start for games; 5% royalty applies to qualifying lifetime gross revenue above US$1 million, subject to its licence terms | Reference/alternative only; likely higher device and pipeline cost for this project's first Android city slice |

An exported game cannot safely mix Godot, Unity and Unreal as interchangeable runtime modules. Each has its own scene format, runtime, import pipeline, physics and build toolchain. The shared asset layer uses open interchange formats so assets can be authored once and imported into the selected engine.

## Free/open content tools

| Tool | Role | Use |
|---|---|---|
| Blender | 3D modelling, retopology, UVs, rigging, animation, materials, LOD and GLB export | Main asset-authoring tool |
| QGIS | Geospatial inspection, clipping, projection, terrain and vector-layer preparation | Sandakan map preparation |
| Python | Repeatable OSM fetch, coordinate conversion, data validation and asset manifest checks | Build/pipeline automation |
| Godot 4.7.2 | Runtime, scene composition, rendering, input, physics, save system and Android export | Main game |

Blender GLB/glTF is the preferred interchange format because it carries mesh, material, texture, skeleton and animation data and is supported by Godot, Unity and Unreal.

## Candidate free asset sources

These sources are candidate pools, not an instruction to download every asset. Kenney and Quaternius packs are useful for fast blockout, secondary scenery and prototype vehicles, but their low-poly/stylized look is not the final visual target for close-up hero vehicles, major landmarks or player-facing buildings. A candidate becomes part of the game only after the exact item page and licence file have been saved in the asset manifest.

| Source | Best use in this game | Licence handling |
|---|---|---|
| Kenney City Kit (Commercial / Suburban / Industrial / Roads) | Modular city buildings, houses, street furniture, signs and road props | The listed City Kit packs use CC0; keep original source URL and pack version |
| Kenney Car Kit | Generic cars, trucks and vans; the pack supplies glTF plus other formats | CC0 1.0; no attribution required, but retain courtesy credits |
| Quaternius Cars Pack / Buildings Pack | Additional vehicle and building silhouettes | The linked packs show CC0; verify the exact downloaded pack page and included licence |
| Quaternius Universal Animation Library | Humanoid locomotion and action clips for compatible rigs | Verify the individual pack licence and retarget compatibility |
| Poly Haven | PBR surfaces, environment models and HDRIs for roads, concrete, metal, glass and lighting | CC0; downscale and compress for mobile |
| ambientCG | PBR materials and texture sets | CC0; record asset ID and source page |

Do not use assets merely because a search result labels them “free”. Check the exact author page, licence file, allowed redistribution, attribution rules and any restrictions on raw asset redistribution. Keep the original archive and a SHA-256 record outside the game if needed for provenance.

## Visual asset tiers

- **Hero landmarks:** custom Blender models or carefully licensed scans, hand-adjusted to verified Sandakan references. Prioritize silhouette, proportions, facade detail and PBR materials.
- **Close-up city assets:** use higher-detail models with verified commercial-use rights, or create original assets in Blender; do not force a low-poly kit to represent every street-level building.
- **Street buildings:** OSM-derived footprint/height shells for broad coverage; replace selected visible structures with curated modular building models.
- **Vehicles:** use a small, coherent set of generic CC0 models. Optimize wheel meshes, materials and collisions; never use real car logos without permission.
- **Characters:** rigged humanoids with a common skeleton and retargetable animation set. Keep polygon and material counts within the mobile budget.
- **Street props:** signs, lamps, bus stops, barriers, benches, bins, poles and traffic lights.
- **Surfaces and lighting:** PBR maps at 1K/2K where possible; use baked lighting or low-cost probes where appropriate; keep texture memory measured.

## Import and optimization rules

1. Prefer GLB/glTF; do not commit unnecessary FBX/Blend working files into the shipped project.
2. Store downloaded source archives in an ignored cache and fetch through hash-verified scripts.
3. Do not repackage third-party assets as a standalone asset library.
4. Use shared materials and atlases where possible.
5. Generate low-poly collision separately from render meshes.
6. Use LOD/HLOD and chunk streaming before increasing distant scene detail.
7. Use MultiMesh for repeated static props, but not for interactive physics actors.
8. Audit draw calls, triangle counts, texture sizes, skeleton counts and APK growth on every major art pass.

## Map-data source and licence

The first map data uses OpenStreetMap geodata under ODbL 1.0. The application must visibly credit “© OpenStreetMap contributors” and link to the OSM copyright page in its credits/about information. Review the ODbL share-alike requirements for any derived database distributed with the game.

Use the raw geodata extract for roads and building footprints. **Do not bulk-download the community OSM raster or vector tile servers to build an offline tile cache**; their tile policies prohibit this. The game should ship a prepared geodata snapshot generated under the applicable ODbL terms, not an offline copy of public map tiles.

Official references:
- [Godot licence](https://godotengine.org/license/)
- [Godot third-party licence guidance](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)
- [Blender download and releases](https://www.blender.org/download/)
- [QGIS](https://www.qgis.org/)
- [OpenStreetMap copyright and ODbL](https://www.openstreetmap.org/copyright)
- [OSM attribution guidance](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines)
- [OSM tile usage policy](https://operations.osmfoundation.org/policies/tiles/)
- [Kenney City Kit Commercial](https://kenney.nl/assets/city-kit-commercial)
- [Kenney City Kit Suburban](https://kenney.nl/assets/city-kit-suburban)
- [Kenney Car Kit](https://kenney-assets.itch.io/car-kit)
- [Quaternius licence](https://quaternius.com/license.html)
- [Poly Haven licence](https://polyhaven.com/license)
- [ambientCG licence](https://docs.ambientcg.com/license/)
