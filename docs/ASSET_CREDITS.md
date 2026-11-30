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

## Quaternius — Ultimate Animated Animal Pack

The dog, fox and deer species use selected rigged, animated GLB models from **Ultimate Animated Animal Pack** by **Quaternius** (Shiba Inu, Fox and Deer). The source pack page lists 12 animated animals, more than 12 animations per model, glTF support and CC0 licensing.

- Original pack and license: https://quaternius.com/packs/ultimateanimatedanimals.html
- License: **CC0 1.0 Universal**: https://creativecommons.org/publicdomain/zero/1.0/
- GLB conversion/source mirror: https://github.com/trebeljahr/quaternius-showcase
- Pinned mirror commit: `0128ca510d653bb04d6d1e4885bd8890b5050b4f`
- Download script: `scripts/assets/fetch_quaternius_animals.sh`
- Local cache: `assets/external/quaternius/ultimate_animated_animals/` (ignored by Git and fetched again when needed)

The source mirror's `LICENSES.md` identifies the model files as Quaternius CC0 assets and distinguishes them from the MIT-licensed showcase code. The fetch script verifies every selected GLB against its Git blob hash before Godot imports it. The APK bundles these models; gameplay does not download them at runtime. The rest of Little World is not relicensed by this file.

The other animal species continue using Little World's temporary procedural models until matching final assets are integrated.
