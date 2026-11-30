# Little World Roadmap

The order below prioritizes a small, testable offline game before expanding its content.

## Phase 0 — Project foundation

- [x] Create the Godot project and repository structure.
- [x] Record the one-island-first direction.
- [x] Add the offline-first design and child-friendly principles.
- [x] Add starter catalog data for wardrobe, animals, plants and Store entries.
- [x] Add a local save manager and a first 3D island blockout.
- [ ] Open the project in Godot and fix any editor/runtime issues.
- [ ] Test the prototype on an Android device.

## Phase 1 — First island prototype

- [x] Add the first island blockout with a sand shoreline and grassy center.
- [x] Add tree, rock and cabin collision so solid scenery blocks the player.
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

**Validation note:** The interaction and pause systems are present in source. The project still needs an editor parse and play test in Godot, followed by an Android device test.

## Phase 2 — Character creator

- [x] Replace the temporary capsule visual with a modular low-poly character made from local primitive meshes.
- [x] Add skin tone, hairstyle, hair colour, outfit style, top colour, bottom colour and accessory choices.
- [x] Add a Character Creator screen reachable from the pause menu.
- [x] Apply appearance changes to the live player model.
- [x] Save and restore character appearance and character name locally.
- [ ] Validate all appearance combinations and the creator UI in Godot.
- [ ] Add proper final character models, animations and a dedicated preview camera.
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
- [ ] Validate animal collisions, wandering, adoption and save restoration in Godot.
- [ ] Improve animal meshes, add idle/walk animations and richer habitat behaviour.

## Phase 4 — Farming and crafting

- [x] Add data-driven seed and crop definitions for carrots, tomatoes, strawberries, sunflowers and daisies.
- [x] Replace the decorative starter beds with four interactive garden plots.
- [x] Add seed selection, planting and local seed consumption.
- [x] Add watering-based growth stages and harvesting without real-time deadlines or crop decay.
- [x] Store harvested produce in the local inventory.
- [x] Add the first crafting recipe: Veggie Basket.
- [x] Add a Garden & Inventory pause-menu screen for seed selection, produce and crafting.
- [x] Upgrade local save data to schema version 4 while preserving older character, wallet, animal and world data.
- [ ] Validate planting, watering, harvest, crafting and save migration in Godot.
- [ ] Add more recipes, tools, crop models and visual growth effects.

## Phase 5 — Inventory, Coin, Diamond and Store

- [x] Add data-driven item definitions and a multi-category inventory grid.
- [x] Add local item previews and quantity display for owned wardrobe, furniture, tools, seeds, produce, crafted goods and supplies.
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

- [x] Add two friendly NPCs, Mira and Kai, with low-poly placeholder appearances and interaction prompts.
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

- [ ] Accessibility, localization and audio settings.
- [ ] Save migration and backup/export checks.
- [ ] Device compatibility, performance and memory testing.
- [ ] Android export/signing setup.
- [ ] Windows/PC export validation.

## Later expansion — More islands

Only begin after the first island is stable. New islands must be optional content that reuses the same character, inventory, economy and save systems.

## Later expansion — Island 02 preview

- [x] Define a locked second-island blueprint.
- [x] Add a distant visual-only island silhouette that can be seen from the main island.
- [x] Keep Island 02 non-playable, non-collidable and without travel logic.
- [ ] Replace the preview with a fully designed playable island only after the first island is stable.
