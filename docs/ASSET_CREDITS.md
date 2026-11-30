# Third-party asset credits

## Quaternius — Stylized Nature MegaKit

Little World uses a selected set of textured environment models from the **Stylized Nature MegaKit** by **Quaternius**: common, birch and cherry-blossom trees; flowered bushes; ferns; flowers; grass; mushrooms; rocks; and stepping-stone path pieces.

- Original pack: https://quaternius.com/packs/stylizednaturemegakit
- License: **CC0 1.0 Universal** (public-domain dedication): https://creativecommons.org/publicdomain/zero/1.0/
- Source mirror used by the asset fetcher: https://github.com/tilakpatell/tilakverse-assets
- Pinned source commit: `85064399bbdacc0e8cc50807179490314bc4ff1c`
- Download script: `scripts/assets/fetch_quaternius_nature.sh`
- Local cache: `assets/external/quaternius/stylized_nature/` (ignored by Git and fetched again when needed)

The script verifies each downloaded file against its Git blob hash. Assets are imported into the Godot project and bundled into the exported APK; they are not downloaded by the game at runtime. The selected Quaternius models remain under their original CC0 license. The rest of Little World is not relicensed by this file.

The project's own player/NPC prototypes, island layout, gameplay scripts and UI are separate Little World work.

## Gobkit — Rigged island residents and animals

Little World selects eight rigged, animated low-poly GLB models from Gobkit's free model library:

- **Mira:** FarmOwner
- **Kai:** FarmHand
- **Dog companion:** Corgi
- **Wildlife:** Doe (deer), Fox, Hare (rabbit) and Squirrel
- **Farm animal:** Chick

- Model library: https://gobkit.com/freebies
- Machine-readable model/URL/licence manifest: https://gobkit.com/api/free
- Direct source URLs:
  - https://gobkit.com/freebies/human017/FarmOwner.glb
  - https://gobkit.com/freebies/human017/FarmHand.glb
  - https://gobkit.com/freebies/animal/Corgi.glb
  - https://gobkit.com/freebies/animal006/Doe.glb
  - https://gobkit.com/freebies/animal006/Fox.glb
  - https://gobkit.com/freebies/animal006/Hare.glb
  - https://gobkit.com/freebies/animal006/Squirrel.glb
  - https://gobkit.com/freebies/animal007/Chick.glb
- License: **CC0 1.0 Universal**: https://creativecommons.org/publicdomain/zero/1.0/
- Download script: `scripts/assets/fetch_gobkit_assets.sh`
- Local cache: `assets/external/gobkit/` (Git-ignored and fetched before Godot import/build)

The Gobkit manifest identifies these models as rigged GLB assets under CC0 1.0. Animal models provide lowercase `idle` and `walk` clips; humanoid models provide `Idle` and `Walk` clips. The runtime matches clip names without depending on case or an AnimationLibrary prefix. These models are downloaded during project preparation and bundled into the APK; the game does not need internet access while playing.

The CC0 models may be used and adapted without attribution. This document records the source as a courtesy. The rest of Little World, including its custom player-character creator and gameplay code, is not relicensed by this file. The custom player avatar, cat and butterfly remain on their existing procedural implementations for now.
