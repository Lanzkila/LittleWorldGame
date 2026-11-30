# Little World

A cozy, offline-friendly 3D island adventure designed to be welcoming to children while remaining enjoyable for the whole family.

## Project direction

- **First target:** Android, with the project structured for a later Windows/PC build.
- **Engine:** Godot 4.x.
- **Current development version:** `0.1.0-dev.18` (Godot source; signed Android APK builds run through GitHub Actions).
- **World plan:** Build and stabilize one large island first. Additional islands are a later expansion, not part of the first milestone. A distant, locked Island 02 landmark is visible from the main island but cannot be reached.
- **Play style:** Single-player, exploration, gentle quests, collecting, gardening, crafting, decorating and caring for animals.
- **Player:** Create and customize your own character.
- **Animals:** Wildlife lives in natural habitats; companion animals can be adopted and cared for.
- **Economy:** Earn-only Coins and Diamonds in a fixed offline Store. No real-money purchases, loot boxes or paid currency.
- **Connectivity:** The core game is designed to work offline. No external server, hosting or backend is required.

## Open the project

1. Install Godot 4.7.2 and Git.
2. From Git Bash (Windows) or a terminal in the repository, run `bash scripts/assets/fetch_quaternius_nature.sh` and `bash scripts/assets/fetch_gobkit_assets.sh` to fetch the stylized environment and selected CC0 rigged character/animal models.
3. Import this repository by selecting its `project.godot` file and let Godot finish importing the models.
4. Press **F6** to run the current scene, or **F5** to run the project.

On launch, Little World opens its illustrated Press to Play screen. Continue to the main menu to choose New Game, Continue, Settings or Exit; New Game confirms before replacing an existing save. The first island now has a stylized grass-and-sand shoreline, textured trees, flowered bushes, ferns, flowers, rocks, mushrooms and a stepping-stone path around the starter cottage and four garden plots. Water, daylight and the distant locked island have also received a first visual pass. Mira and Kai now use rigged animated Gobkit humanoid models (FarmOwner and FarmHand). The dog, deer, fox, rabbit, chicken and squirrel use rigged Gobkit animal GLBs with idle/walk clips; cat and butterfly remain procedural models for now. The player avatar remains on its existing customizable system so the Character Creator is preserved while a compatible modular player rig is evaluated.

## Prototype controls

- **PC:** WASD to move, E to interact, Esc to pause.
- **Pause menu:** Character Creator, My Animals, Garden & Inventory, Inventory, Store, Quest Journal, Achievements and Settings.
- **NPCs:** Approach Mira by the garden or Kai near the exploration area and press E (or Interact on mobile) to talk and start an optional quest.
- **Quests:** Complete objectives such as harvesting, crafting, discovering wildlife and adopting a companion. Quest progress and one-time rewards are saved locally; there are no daily deadlines.
- **Achievements:** Milestones track your first harvest, gardening, wildlife discoveries, adopting a companion and crafting.
- **Garden:** Choose a seed in Garden & Inventory, approach an empty plot and press E (or Interact on mobile) to plant. Water a crop twice, then harvest it.
- **Crafting:** Harvest two carrots and two tomatoes to craft a Veggie Basket from Garden & Inventory.
- **Inventory:** Browse owned wardrobe, furniture, tools, seeds, produce, crafted items, supplies and animals.
- **Store:** Buy fixed catalog items with earned Coin or Diamond. Every purchase has a confirmation screen; the Store has no real-money transactions.
- **Rewards:** Harvesting grants two Coins per produce unit. First-time discovery of a wildlife species grants one Diamond.
- **Android:** On-screen directional pad, Interact and Pause buttons are shown on mobile builds.
- The camera follows the player from behind.

## Repository map

- `assets/branding/` — Little World logo and title-screen artwork.
- `assets/external/` — downloaded CC0 art cache (Git-ignored and recreated by the asset fetch script).
- `scripts/assets/fetch_quaternius_nature.sh` — pinned, hash-verified environment art download.
- `scripts/assets/fetch_gobkit_assets.sh` — selected CC0 rigged character and animal GLB download.
- `docs/ASSET_CREDITS.md` — creator, source and license notes for third-party art.
- `scenes/` — Godot scenes, including the launch intro and main menu.
- `scripts/` — gameplay and UI scripts.
- `data/catalogs/` — data definitions for wardrobe, animals, plants, the shared six-tier catalog, recipes, items, quests, achievements and the Store.
- `docs/` — design, architecture, roadmap and [Android APK build instructions](docs/ANDROID_BUILD.md).
- `release notes/` — project change history.
- `CHANGELOG.md` — automatically generated recent commit history, separate from versioned release notes.
- `builtsrc/version.kt` — the single source for app version numbers.
- `scripts/build/version.rb` — synchronizes the version across Godot, Android exports and README.
- `docs/ASSET_CREDITS.md` — credits and license details for the environment asset pack.
- `fastlane/` — Android validation, signed APK build and verification lanes.

## Current status

Early development. The first island's primitive blockout has been replaced with a first-pass stylized environment using textured CC0 nature models, a custom grass surface, animated water and a detailed starter cottage. The project also includes a local character creator, companion and wildlife prototype, four locally saved garden plots, a first crafting recipe, category-filtered inventory, offline Store, two friendly NPCs, optional quests and persistent achievements. Quest progress, achievement unlocks, inventory, balances and world progress are stored locally. Island 02 remains a distant locked visual preview only.

Wardrobe pieces, animal species and crops now carry a shared collection tier (Common through Mythic); the rarity label is descriptive and does not change the offline, earn-only economy. Godot 4.7.2 headless import and the signed Android APK export were verified by GitHub Actions run [46446644892](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46446644892). Visual gameplay, touch controls, frame rate, heat, memory and save behaviour still require physical-device testing. The player avatar remains procedural to preserve the current Character Creator. Mira and Kai now use rigged animated Gobkit NPCs; six animal species (dog, deer, fox, rabbit, chicken and squirrel) use rigged Gobkit GLBs with idle/walk clips. Cat and butterfly remain procedural until suitable matching models are selected. Dialogue is linear; NPC schedules, character equipment visuals and furniture placement are future work.

See [Roadmap Part 1](docs/ROADMAP.md) for the current scope and its completion gate. [Roadmap Part 2](docs/ROADMAP_PART_2.md) records future gameplay logic and remains blocked until Part 1 is validated.


### Collection tiers

All current wardrobe pieces, animal species and crops have a tier: Common, Uncommon, Rare, Epic, Legendary or Mythic. Tier labels are shown in the relevant collection views and are descriptive only; they do not add paid random rewards or online requirements.

## Android APK build

The Android release workflow builds a signed APK for ARM64 and ARMv7. Release builds attach the APK and checksum directly to GitHub Releases; Actions artifacts are reserved for internal test builds. See [Android build setup](docs/ANDROID_BUILD.md) for the two GitHub signing secrets, Fastlane commands and release process.

Version source: `builtsrc/version.kt`. Write `release notes/<version>.md` **before** triggering an APK build. You can start **Little World Android Build** manually from Actions, or use the channel trigger files on `main`: update `.github/triggers/prerelease.trigger` for `dev`/`beta`/`rc`, or `.github/triggers/release.trigger` for `stable`. The generic `.github/triggers/android-build.trigger` follows the channel already declared in `version.kt`. Trigger-file commits build automatically; manual runs keep the Publish Release, Release Channel and Run Title inputs.

Recent commit history is generated separately in [CHANGELOG.md](CHANGELOG.md) by [Little World Auto Changelog](.github/workflows/auto-changelog.yml), so changelog updates do not start APK builds.

The `0.1.0-dev.18` art pass replaces the Mira/Kai placeholders and six animal placeholders with selected rigged Gobkit GLB models, keeping the player Character Creator intact. The test run [46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619) and prerelease run [46529333064](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46529333064) passed the eight pinned asset hashes, Godot imports, idle/walk animation smoke tests, all 14 GDScript compile checks, main-island MultiMesh/collision startup, signed Android export and signature verification. [GitHub Pre-release v0.1.0-dev.18](https://github.com/Lanzkila/LittleWorldGame/releases/tag/v0.1.0-dev.18) contains the APK and SHA256SUMS.txt. Physical-device appearance, FPS, heat, memory and save tests remain open.
