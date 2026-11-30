# Little World Roadmap — Part 1

Part 1 covers the first playable island, its core offline gameplay systems and release validation. Part 2 is planned separately and must not begin until the Part 1 completion gate at the end of this document is passed.

## Phase 0 — Project foundation

- [x] Create the Godot project and repository structure.
- [x] Record the one-island-first direction.
- [x] Add the offline-first design and child-friendly principles.
- [x] Add starter catalog data for wardrobe, animals, plants and Store entries.
- [x] Add a local save manager and a first 3D island blockout.
- [ ] Open the project in Godot and fix any editor/runtime issues.
- [ ] Test the prototype on an Android device.

## Phase 1 — First island prototype

- [x] Build the initial island blockout with a sand shoreline and grassy center.
- [x] Replace primitive tree/rock placeholders with pinned, textured Quaternius CC0 nature models.
- [x] Add flowers, bushes, ferns, grass, mushrooms and a textured stepping-stone path.
- [x] Replace the flat grass disc with a softly varied radial mesh and add animated water, warmer lighting and distance fog.
- [x] Rebuild the starter cabin roof, porch, windows and entry as a small cottage silhouette.
- [x] Keep tree and rock collision so solid scenery blocks the player.
- [ ] Validate the imported models, scene appearance and performance on a real Android device.
- [x] Add a visible path to the starter home and a decorative starter garden.
- [x] Add a circular movement limit and recovery if the player falls below the island.
- [x] Add a simple control hint and mobile directional pad source.
- [x] Add a reusable interaction-area component and nearby-object prompt.
- [x] Add welcome and garden information signs as the first usable objects.
- [x] Add PC keyboard and mobile touch interaction input.
- [x] Add a pause menu with Resume, Settings and Save and Exit.
- [x] Add a locally saved master-volume setting.
- [ ] Open the project in Godot and validate the scene, scripts and collisions.
- [ ] Test on a modest Android device and profile performance.

**Validation note:** The first stylized environment-art pass and pinned model importer passed a clean Godot 4.7.2 headless import in Actions run [46446644892](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46446644892). In-editor visual review, actual gameplay and Android device tests remain open.

## Phase 1 — Mobile rendering performance follow-up (dev.16)

- [x] Batch repeated static nature meshes with MultiMesh rendering to reduce per-prop scene nodes and draw calls.
- [x] Preserve tree and rock collision while rendering their visible meshes through the shared static batches.
- [x] Keep the high-detail terrain mesh while generating a separate, lighter collision mesh for mobile physics.
- [x] Cache shared terrain ring vertices during generation and smooth terrain/cliff normals after indexing.
- [x] Reduce animated water mesh subdivisions and fragment/vertex shader work.
- [x] Shorten directional shadow distance and disable small ground-cover shadows.
- [ ] Confirm terrain collision fidelity and prop collisions in actual gameplay.
- [ ] Measure frame rate, frame-time consistency, memory and temperature on the target Android phone.
- [ ] Compare the visual result on-device and adjust vegetation density, camera and material quality without reintroducing lag.

Validation note: Code and a headless world-performance smoke test are prepared for version 0.1.0-dev.16. Device performance has not yet been benchmarked.


## Phase 1 — Full in-game visual polish (dev.17)

- [x] Apply a consistent warm island style to HUD and gameplay menus using inherited Godot theme styles.
- [x] Add detail layers to the player clothing styles and fix immediate replacement of old appearance layers.
- [x] Give Mira and Kai distinct garden/explorer accessories and outfit accents.
- [x] Add species-specific visual details and simple procedural idle animation to non-rigged animals.
- [x] Add low-cost cottage details, planter flowers and richer meadow colour variation.
- [x] Improve raised garden beds and create separate flower-bloom visuals for daisies and sunflowers.
- [x] Keep decorative nature inside MultiMesh batches and avoid adding new physics bodies for small props.
- [ ] Review the complete gameplay presentation on an Android device and check for clipping, missing models or mismatched colours.
- [ ] Confirm FPS, frame pacing, RAM and heat remain acceptable after the visual polish.

Validation note: The dev.16 headless world startup check passed with 10 MultiMesh draw batches, 152 static nature instances and a ConcavePolygonShape3D terrain collider. The dev.17 build passed Godot import, all 14 GDScript compile checks, three rigged-animal animation smoke tests, main-island startup with 10 MultiMesh batches / 166 static nature instances / terrain collider, signed APK export and direct Pre-release publication in run [46519447998](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46519447998). Physical-device review and performance measurements remain open.

## Phase 1 — Rigged residents and animal art pass (dev.18)

- [x] Select CC0 rigged GLB models that fit the cozy island theme rather than unrelated superhero/fantasy assets.
- [x] Replace Mira and Kai's procedural NPC visuals with FarmOwner and FarmHand while retaining their quest/dialogue scripts and interaction areas.
- [x] Replace dog, deer, fox, rabbit, chicken and squirrel placeholder visuals with Corgi, Doe, Fox, Hare, Chick and Squirrel.
- [x] Match the Gobkit humanoid and animal animation clip names case-insensitively and retain procedural fallbacks for missing assets.
- [x] Keep the player Character Creator, cat and butterfly implementations intact.
- [x] Download the selected GLBs during validation/import and bundle them into the offline APK, with source/licence details documented.
- [x] Pass Godot import and the expanded 8-model idle/walk smoke test in GitHub Actions run [46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619).
- [ ] Verify each model's camera-facing direction, ground contact, size, animation playback and gameplay interactions in the Android build.
- [ ] Measure frame pacing, RAM, heat and storage impact on the target phone.

Validation note: The artifact-only test in [Actions run 46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619) and final signed prerelease build in [Actions run 46529333064](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46529333064) both passed all eight pinned model SHA-256 checks, Godot 4.7.2 imports, idle/walk smoke tests, 14 GDScript compiles, main-island startup with 10 MultiMesh batches / 166 static instances / ConcavePolygonShape3D terrain collider, APK export and signature verification. [Pre-release v0.1.0-dev.18](https://github.com/Lanzkila/LittleWorldGame/releases/tag/v0.1.0-dev.18) is published with the APK and SHA256SUMS.txt. Physical-device appearance and performance checks remain open.

## Phase 2 — Character creator

- [x] Replace the temporary capsule visual with a rounded, customizable procedural avatar; remove box-shaped shoes and outfit details.
- [x] Add skin tone, hairstyle, hair colour, outfit style, top colour, bottom colour and accessory choices.
- [x] Add a Character Creator screen reachable from the pause menu.
- [x] Apply appearance changes to the live player model.
- [x] Save and restore character appearance and character name locally.
- [ ] Validate all appearance combinations and the creator UI in Godot.
- [ ] Replace only the customizable player avatar with a rigged base model after confirming all existing skin, hair, outfit, colour and accessory options can still be applied; add a dedicated preview camera.
- [ ] Add unlockable wardrobe pieces and connect them to character equipment.

## Phase 3 — Animals

- [x] Add a reusable animal agent with low-poly placeholder models.
- [x] Spawn cat, dog and rabbit as adoptable companions on the first island.
- [x] Spawn chicken as a farm animal and deer, fox, squirrel and butterfly as wildlife.
- [x] Add simple habitat-bounded wandering for non-adopted animals.
- [x] Add adoption and follow behaviour for companion animals.
- [x] Add pet-food and farm-feed supplies with local consumption.
- [x] Save adopted companion names, hunger, happiness and IDs offline.
- [x] Add wildlife discovery collection and local persistence.
- [x] Add a My Animals pause-menu screen with rename and care-status overview.
- [x] Assign collection tiers to every animal species and display them in My Animals and the animal collection.
- [ ] Validate animal collisions, wandering, adoption and save restoration in Godot.
- [x] Replace dog, deer, fox, rabbit, chicken and squirrel placeholders with selected Gobkit rigged GLB models and select idle/walk animations at runtime.
- [x] Add a headless smoke test for the six animal GLBs and the two rigged NPC GLBs, including idle/walk clip presence.
- [x] Compile all 14 gameplay/UI GDScripts during strict CI validation so parser errors block an Android build.
- [ ] Replace the remaining cat and butterfly placeholders with cohesive final models.
- [ ] Verify animal animation clip names, scale, facing, collisions and performance in the Android build.
- [ ] Add richer habitat behaviour and species-specific interactions.

## Phase 4 — Farming and crafting

- [x] Add data-driven seed and crop definitions for carrots, tomatoes, strawberries, sunflowers and daisies.
- [x] Replace the decorative starter beds with four interactive garden plots.
- [x] Add seed selection, planting and local seed consumption.
- [x] Add watering-based growth stages and harvesting without real-time deadlines or crop decay.
- [x] Store harvested produce in the local inventory.
- [x] Add the first crafting recipe: Veggie Basket.
- [x] Add a Garden & Inventory pause-menu screen for seed selection, produce and crafting.
- [x] Assign collection tiers to every crop and display them in the seed selector and crop collection guide.
- [x] Upgrade local save data to schema version 4 while preserving older character, wallet, animal and world data.
- [ ] Validate planting, watering, harvest, crafting and save migration in Godot.
- [ ] Add more recipes, tools, crop models and visual growth effects.

## Phase 5 — Inventory, Coin, Diamond and Store

- [x] Add data-driven item definitions and a multi-category inventory grid.
- [x] Add local item previews and quantity display for owned wardrobe, furniture, tools, seeds, produce, crafted goods and supplies.
- [x] Add the shared six-level tier catalog and assign a tier to every current wardrobe entry.
- [x] Display tier labels and tier colours in Inventory and Store item cards.
- [x] Include adopted companions and discovered wildlife in the inventory collection.
- [x] Connect the Store to its item catalog and local Coin/Diamond prices.
- [x] Add an explicit purchase confirmation step.
- [x] Prevent duplicate purchases of non-stackable items and reject purchases with insufficient balance.
- [x] Add seed bundles and animal-care supply bundles to the Store.
- [x] Reward Coin for harvesting and Diamond for first-time wildlife discoveries.
- [x] Upgrade SaveManager to schema version 5 while preserving existing progress.
- [ ] Validate inventory categories, item counts, purchase confirmation, balance checks and save migration in Godot.
- [ ] Add character equipment visuals and in-world furniture placement.
- [ ] Add more earned-currency activities and item previews.

## Phase 6 — NPCs, quests and island activities

- [x] Add two friendly NPCs, Mira and Kai, with rigged Gobkit models, idle animation and interaction prompts.
- [x] Add optional quests that begin by talking to the relevant NPC.
- [x] Track crop harvest, Veggie Basket crafting, wildlife discovery and companion adoption objectives.
- [x] Award one-time Coin or Diamond quest rewards.
- [x] Add a Quest Journal with available, active and completed quest states.
- [x] Add persistent achievements for harvesting, wildlife discovery, adoption and crafting.
- [x] Add local progress notifications and upgrade SaveManager to schema version 6.
- [x] Keep all quests optional, one-time and free of daily timers or expiry.
- [ ] Validate NPC interaction, quest progress, rewards, achievement unlocks and save migration in Godot.
- [ ] Add NPC animation, richer dialogue, more residents and additional island activities.

## Phase 7 — Polish and release preparation

- [x] Add first-pass Little World logo artwork, a Press to Play splash screen and a main menu with New Game, Continue, Settings and Exit.
- [x] Set the cozy stylized 3D art direction and integrate a hash-pinned CC0 nature-model subset.
- [ ] Finish a rigged player base model and connect its animation set to the current character creator without losing appearance customization.
- [ ] Finish final models for remaining cat, rabbit, chicken, squirrel and butterfly species.
- [ ] Review the new island art on Android and adjust model density, texture memory and frame time.
- [ ] Accessibility, localization and audio settings.
- [ ] Save migration and backup/export checks.
- [ ] Device compatibility, performance and memory testing.
- [x] Add the versioned Android export preset, two-secret keystore workflow, Fastlane lanes and Ruby/Kotlin version synchronization.
- [x] Run the first GitHub Actions Android build and verify its APK artifact/signature.
- [x] Re-run the stylized-art dev.12 build, verify the pinned assets and APK signature, and confirm artifact-only publishing does not create a GitHub Release.
- [x] Build dev.13 with the new rigged deer, fox and Shiba Inu GLBs; verify import, animation availability, all 14 GDScripts, APK signature and artifact-only publishing in run [46450166373](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46450166373).
- [ ] Install and test the signed APK on a real Android device.
- [ ] Windows/PC export validation.

**Build pipeline note:** The first signed Android APK for `0.1.0-dev.11` was exported and verified in run [46440148960](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46440148960). The stylized-art update `0.1.0-dev.12` passed pinned nature-asset hash checks, Godot 4.7.2 headless import, signed APK export, package/version/signature verification and artifact upload in run [46446644892](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46446644892). The rigged-animal update `0.1.0-dev.13` passed strict GDScript compilation, animated GLB smoke tests, signed APK export, package/version/signature verification and artifact upload in run [46450166373](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46450166373); its GitHub Release step was skipped. Physical-device visuals, in-game animation playback, interactive gameplay and performance checks remain open; Part 2 stays blocked.

## Part 1 completion gate

**Status: In progress — Part 2 is blocked.** Source features and catalog work are not the same as a verified playable release. Part 1 is only complete after the following checks are actually performed and recorded:

- [x] Import the project in Godot 4.7.2 headless editor with no parse errors, missing resources or import failures.
- [ ] Play through the existing first-island loops: character save/restore, companion adoption and care, wildlife discovery, planting/watering/harvesting, inventory, Store, NPC quests, achievements and tier display.
- [ ] Verify local save migration and backup/restore with older save files; confirm existing progress is retained.
- [ ] Build and install an Android test APK, then check touch controls, UI fit, stability, frame rate, heat and memory on a real device.
- [ ] Produce and smoke-test a Windows/PC export.
- [ ] Complete the Phase 7 accessibility, localization, audio, compatibility and export preparation checklist.

The current source update does not close these runtime or export checks. Do not start implementing Part 2 gameplay logic until every gate item above is checked with real test evidence.

See [Roadmap Part 2](ROADMAP_PART_2.md) for the queued feature plan. It is planning only, not active development.

## Later expansion — More islands

Only begin after the first island is stable. New islands must be optional content that reuses the same character, inventory, economy and save systems.

## Later expansion — Island 02 preview

- [x] Define a locked second-island blueprint.
- [x] Add a distant visual-only island silhouette that can be seen from the main island.
- [x] Keep Island 02 non-playable, non-collidable and without travel logic.
- [ ] Replace the preview with a fully designed playable island only after the first island is stable.
