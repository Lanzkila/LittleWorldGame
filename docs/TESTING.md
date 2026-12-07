# Little World — Manual Test Plan

> Current direction: Sandakan 3D city-life and driving simulator. The default game scene remains the dev.18 island until a reviewed Sandakan data snapshot and city runtime pass validation. Sections explicitly marked legacy below are not acceptance tests for the new city direction.

## Sandakan map pipeline — automated checks

- [ ] Run `python3 scripts/tests/test_sandakan_map_pipeline.py`; all fixture tests must pass without network access.
- [ ] Run `python3 scripts/maps/fetch_sandakan_osm.py --input <saved-overpass-fixture.json> --output /tmp/sandakan-map.json`; confirm the normalized schema and OSM source metadata are valid.
- [ ] Run the default Overpass fetch only during a deliberate data-refresh task; record endpoint, bbox, retrieval timestamp and raw SHA-256.
- [ ] Inspect the generated roads, footprints, coastline/land polygons and POIs in QGIS before accepting a map snapshot.
- [ ] Confirm map features stay inside the approved downtown starter region, with boundary roads handled deliberately.
- [ ] Confirm the visible game credits include © OpenStreetMap contributors and the OSM copyright URL.
- [ ] Do not commit generated `downtown_osm.json` until the map extent, source date, data quality and ODbL distribution obligations are reviewed.

## Sandakan city runtime — not implemented yet

- [ ] Load a pinned `sandakan_downtown` map manifest and show a valid player spawn.
- [ ] Confirm road geometry and intersections align with the inspected OSM data.
- [ ] Confirm building shells use stable OSM IDs and valid, closed footprints.
- [ ] Confirm collision prevents walking/driving through building shells and coastline boundaries.
- [ ] Confirm chunk loading/unloading does not duplicate geometry, leave orphan nodes or grow memory over time.
- [ ] Confirm the first drivable street loop is connected before enabling free-roam driving.
- [ ] Test touch controls, camera movement, pedestrian interactions and vehicle driving on a physical Android device.
- [ ] Measure FPS, frame pacing, RAM, storage, heat and startup time on representative low/mid-range devices.

## Legacy cozy-island prototype — dev.18 regression checklist


Use this checklist after opening the project in a compatible Godot 4 editor.

## Intro and main menu
- [ ] Confirm the illustrated Press to Play screen appears before the main menu.
- [ ] Press the button, a keyboard key, a mouse click, controller button or touchscreen and confirm the main menu opens exactly once.
- [ ] Confirm New Game starts a clean island on the first run when no save exists.
- [ ] Confirm Continue is disabled when no previous game save exists and enabled when a saved journey exists.
- [ ] Confirm Continue loads the existing character, wallet, inventory, animals, garden, quests and world progress.
- [ ] Choose New Game when a save exists, cancel the confirmation and confirm the old save remains intact.
- [ ] Confirm New Game after accepting the warning resets gameplay progress while retaining volume and language settings.
- [ ] Change Master volume in the menu Settings screen and confirm it remains after relaunch.
- [ ] Confirm saving menu settings alone does not enable Continue or create a started-game save marker.
- [ ] Confirm Exit closes the game cleanly.
- [ ] Confirm splash and menu artwork fill phone and desktop aspect ratios without exposing empty borders.

## Project startup
- [ ] Import the repository using `project.godot`.
- [ ] Confirm there are no script parse errors or missing resources.
- [ ] Run the main scene and confirm the island, player and HUD appear.

## Stylized 3D environment — dev.12 (headless import passed; on-device appearance pending)
- [ ] Confirm the fetched asset script creates the local external cache and verifies every file hash.
- [ ] Confirm Godot imports the GLTF trees, bushes, ferns, flower groups, grass, mushrooms, rocks and path pieces without missing textures or materials.
- [ ] View the island from the default camera and verify that the grass surface renders from above with no holes or inverted faces.
- [ ] Confirm the sand shoreline, grass edge and island silhouette look organic rather than like stacked flat cylinders.
- [ ] Walk through the trees, rocks, cabin and path; confirm collisions remain usable and do not snag the player.
- [ ] Confirm trees use visibly varied silhouettes and there are no large obvious gaps in the forest/ground cover.
- [ ] Confirm flowers, bushes, ferns, grass and mushrooms rest on the ground rather than floating or being buried.
- [ ] Confirm water has subtle moving ripples without distracting flicker or shader artifacts.
- [ ] Confirm sunlight, shadows, colours and distance fog remain readable on a phone screen.
- [ ] Confirm the cabin roof, porch, door and windows align correctly from the normal play camera.
- [ ] Inspect Island 02 from the main island and confirm the distant organic landform and trees look coherent.
- [ ] Check frame rate, heat and memory on a modest Android device after the new models are imported.

## Island movement
- [ ] Move in all four directions with WASD.
- [ ] Confirm the player stops at tree trunks, rocks and the cabin.
- [ ] Walk to the island edge and confirm the player cannot walk off.
- [ ] Confirm falling below the world returns the player to the starting point.
- [ ] Confirm the camera follows the player without clipping badly.

## Interactions
- [ ] Walk near the Welcome Board and confirm its prompt appears.
- [ ] Press E and confirm the welcome message is shown.
- [ ] Walk away and confirm the prompt disappears.
- [ ] Walk near the Garden Guide and confirm its message can be opened.
- [ ] Confirm only the nearest in-range object is selected.

## Pause and settings
- [ ] Press Escape and confirm the game pauses.
- [ ] Resume and confirm movement continues.
- [ ] Open Settings and adjust master volume.
- [ ] Close and reopen Settings; confirm the slider value remains correct.
- [ ] Exit and relaunch the game; confirm the volume setting persists.
- [ ] Use Save and Exit and confirm the game closes cleanly.

## Android device
- [ ] Confirm the directional pad responds to touch.
- [ ] Confirm Interact appears only when an object is nearby.
- [ ] Confirm Pause can open and close the pause menu.
- [ ] Confirm the HUD and buttons fit the device screen.
- [ ] Check frame rate, heat and memory usage during a 10-minute session.

## Current limitation
No item above is marked as device-tested until it has actually been run in Godot and checked on hardware. A source commit by itself is not runtime verification.

## Character Creator
- [ ] Open Pause and select Character Creator.
- [ ] Change each skin tone and confirm the character updates.
- [ ] Try all hairstyles and hair colours.
- [ ] Try Casual, Overalls and Dress outfit styles.
- [ ] Change top and bottom colours and choose each accessory.
- [ ] Enter a display name and select Save name and finish.
- [ ] Reopen Character Creator and confirm all choices are retained.
- [ ] Close and relaunch the game and confirm the character appearance and name persist.
- [ ] Open an older save and confirm migration retains wallet, inventory and world fields.

## Legacy Quaternius animal model check — dev.13 (superseded by dev.18)
- [x] Confirm the pinned Deer.glb, Fox.glb and ShibaInu.glb files download and pass Git blob hash verification in Actions run [46450166373](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46450166373).
- [x] Confirm Godot 4.7.2 imports all three GLB models without missing skeleton, mesh, material or animation resources in Actions run [46450166373](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46450166373).
- [x] Run `scripts/tests/animal_asset_smoke_test.gd` headlessly; deer, fox and Shiba Inu each exposed an AnimationPlayer with clips.
- [x] Run `scripts/tests/gdscript_compile_smoke_test.gd` headlessly; all 14 gameplay/UI scripts loaded and compiled.
- [ ] Confirm deer, fox and Shiba Inu appear with the correct model scale and grounded orientation in the island.
- [ ] Inspect the imported AnimationPlayer libraries and confirm each model has an idle and walk/gallop clip.
- [x] Confirm the imported clip names include `AnimalArmature|Idle`, `AnimalArmature|Walk` and `AnimalArmature|Gallop`.
- [ ] Confirm each animal plays an idle clip while waiting and transitions to a locomotion clip while wandering.
- [ ] Confirm companions transition to locomotion when following the player and return to idle when close.
- [ ] Confirm animation transitions do not jitter, slide excessively or rotate the wrong way when changing direction.
- [ ] Confirm animal interaction areas, nameplates, adoption, feeding and discovery continue to work with the GLB hierarchy.
- [ ] Compare model silhouette and camera readability against the remaining procedural animals; record the remaining visual mismatch for the next art pass.

## Gobkit rigged characters and animals — dev.18

- [x] Confirm the Gobkit download script fetches the two NPC and six animal GLBs, validates their binary GLB headers and verifies all eight pinned SHA-256 hashes in [Actions run 46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619).
- [x] Confirm Godot 4.7.2 imports FarmOwner, FarmHand, Corgi, Doe, Fox, Hare, Chick and Squirrel without missing mesh, skeleton, material or animation resources in [Actions run 46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619).
- [x] Run the expanded model smoke test and confirm every imported model exposes an AnimationPlayer with both idle and walk clips in [Actions run 46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619).
- [ ] Confirm Mira and Kai display the imported humanoid models and retain their existing names, dialogue, quests, interaction prompts and collision areas.
- [ ] Confirm the dog, deer, fox, rabbit, chicken and squirrel display their imported GLBs at a sensible size and on the ground.
- [ ] Confirm animals play idle while waiting and transition to walk while wandering or following the player.
- [ ] Confirm the six replacements keep adoption, rename, care, farm feeding, wildlife discovery, rewards and save restoration.
- [ ] Confirm the fallback procedural visuals still load when a model or required animation clip is unavailable.
- [ ] Confirm all bundled models load offline after the Android APK has been installed.
- [x] Compile every GDScript in scripts/; all 14 gameplay/UI scripts loaded successfully in [Actions run 46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619).
- [ ] Inspect model scale, forward-facing direction, animation transitions, touch interaction and frame pacing on an actual Android device.

Actions run [46528889619](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46528889619) passed the pinned SHA-256 checks, Godot import of all eight GLBs, idle/walk clip smoke test, all 14 GDScript compile checks, main-island MultiMesh/collision startup, signed APK export and signature verification. The run uploaded an artifact-only test APK; the matching GitHub Pre-release has a separate publishing step. The dev.18 source maps six existing animal species to Gobkit rigged models and replaces the two NPC placeholder visuals. Cat, butterfly and the player character remain procedural; the player is intentionally unchanged so the current Character Creator is not broken.

## Animal System
- [ ] Confirm the cat, dog and rabbit appear as adoptable companions.
- [ ] Approach a companion and confirm the Adopt prompt appears.
- [ ] Adopt a companion and confirm it follows the player.
- [ ] Open Pause → My Animals and confirm the new companion is listed.
- [ ] Rename a companion and confirm the nameplate and list update immediately, then persist after relaunch.
- [ ] Feed a companion and confirm pet-food count decreases and hunger/happiness increase.
- [ ] Confirm a companion remains adopted after closing and relaunching the game.
- [ ] Confirm deer, fox, squirrel and butterfly wander within their habitat areas.
- [ ] Observe a wildlife animal and confirm it appears in the discovery list only once.
- [ ] Confirm the first discovery of each wildlife species grants one Diamond only once.
- [ ] Feed the farm chicken and confirm the farm-feed count decreases.
- [ ] Confirm that no animal feature requires an internet connection.

## Farming and Crafting
- [ ] Open Pause → Garden & Inventory and confirm the starting seed counts are 2 carrot, 1 tomato and 1 strawberry.
- [ ] Change the selected seed and confirm the selected value is shown.
- [ ] Approach an empty plot and confirm the prompt names the selected seed.
- [ ] Plant a seed and confirm its count decreases exactly once.
- [ ] Water the planted crop once and confirm it reaches the growing stage.
- [ ] Water again and confirm the crop becomes harvestable without waiting for real-world time.
- [ ] Harvest and confirm the plot becomes empty, the correct produce quantity enters inventory and Coins increase by two per item.
- [ ] Attempt to harvest before the crop is ready and confirm it does not grant produce or currency.
- [ ] Use all four plots and verify each plot retains its own crop and water count.
- [ ] Close and relaunch the game; confirm planted, growing and ready plots are restored.
- [ ] Harvest enough carrots and tomatoes, then craft a Veggie Basket.
- [ ] Confirm crafting consumes exactly two carrots and two tomatoes and adds one Veggie Basket.
- [ ] Attempt to craft without enough ingredients and confirm the action is unavailable.
- [ ] Confirm all farming actions work offline and crops never decay while the app is closed.

## Inventory and Store
- [ ] Open Pause → Inventory and verify all nine categories can be selected.
- [ ] Confirm quantities match seed, produce, crafted, supply, wardrobe, furniture and tool save data.
- [ ] Adopt a companion and discover wildlife; confirm both appear under Animals.
- [ ] Open Pause → Store and confirm all offers load from the local catalog.
- [ ] Select an item and confirm the purchase details, cost and current balance are shown.
- [ ] Cancel a purchase and confirm no currency or inventory value changes.
- [ ] Confirm a purchase and verify the correct currency is deducted and the item is added.
- [ ] Try to buy a duplicate non-stackable item and confirm it is blocked.
- [ ] Try to buy an item without sufficient funds and confirm purchase is blocked.
- [ ] Buy a seed/supply bundle and confirm its quantity is added correctly.
- [ ] Close and relaunch the game; confirm purchases, balances and inventory remain saved.
- [ ] Load a dev.7/schema-4 save and confirm character, wallet, animal, garden and crafting progress remain after schema-5 migration.
- [ ] Confirm Store purchases work offline and never request real money.

## NPCs, Quests and Achievements
- [ ] Find Mira near the starter garden and confirm the prompt says Talk to Mira.
- [ ] Talk to Mira and confirm the optional "A Fresh Start" quest appears in Quest Journal.
- [ ] Harvest two produce items after starting the quest and confirm progress updates.
- [ ] Complete the harvest task and confirm the one-time Coin reward is granted.
- [ ] Talk to Mira again and confirm the next available task, "A Basket to Share", starts.
- [ ] Craft a Veggie Basket and confirm the crafting quest completes once.
- [ ] Find Kai near the exploration area and talk to him to start "Little Nature Walk".
- [ ] Discover two different wildlife species after starting the quest and confirm the Diamond quest reward.
- [ ] Talk to Kai again and confirm "A New Friend" can be started.
- [ ] Adopt an animal and confirm the adoption quest completes.
- [ ] Open Achievements and check progress for First Harvest, Garden Helper, Wildlife Watcher, Kind Companion and Little Maker.
- [ ] Confirm an unlocked achievement remains unlocked after closing and relaunching the game.
- [ ] Confirm completed quests cannot be restarted for repeated rewards.
- [ ] Leave a quest unfinished, close the game and relaunch; confirm its active state and progress remain.
- [ ] Confirm there are no daily resets, expiry timers or penalties for leaving a quest unfinished.
- [ ] Load a dev.8/schema-5 save and confirm prior character, wallet, animal, garden, inventory and Store progress remains after schema-6 migration.

## Known prototype limitations
Mira and Kai now use rigged Gobkit GLB character models; dog, deer, fox, rabbit, chicken and squirrel use rigged Gobkit animal GLBs with runtime idle/walk selection. Cat, butterfly and the customizable player avatar remain on their procedural implementations. The new imports and clip names must pass dev.18 headless smoke tests; visual scale, facing, animation transitions and performance still need physical-device verification. Dialogue is short and linear; there are no schedules, voice acting or relationship systems. Quests are one-time local objectives, not daily challenges. Achievement and quest feedback is text-based. The new stylized environment still needs a clean Godot import, visual play-through and Android performance testing.


## Collection tiers — dev.10
- [ ] Confirm `tiers.json` contains Common, Uncommon, Rare, Epic, Legendary and Mythic in ascending order.
- [ ] Confirm My Animals, Garden, Inventory and Store each show the complete six-tier colour guide.
- [ ] Confirm every wardrobe entry has a valid tier and the tier appears on its Inventory and Store cards.
- [ ] Confirm all eight animal species have a valid tier and the full species list shows each tier in My Animals.
- [ ] Adopt a companion and discover wildlife; confirm their tier appears in My Animals and Inventory.
- [ ] Confirm all five plant definitions have a valid tier.
- [ ] Confirm every available seed shows its tier in the seed selector and selected-seed label.
- [ ] Confirm the crop collection guide lists all five crops and their tier colours, including crops for which the player currently has zero seeds.
- [ ] Harvest a crop and confirm the matching produce Inventory item uses the same tier as its plant definition.
- [ ] Confirm all tier labels remain readable on the current UI theme and do not overlap or clip on a narrow phone screen.
- [ ] Load an existing schema-6 save and confirm no wallet, inventory, animal, garden, quest or achievement progress changes; tier data must load from catalogs without a save migration.

These are manual Godot/runtime checks. They are not marked complete by editing catalog files alone.


## Mobile rendering performance and visual polish — dev.16

- [ ] Confirm the world performance smoke test reports at least eight MultiMesh batches and at least 100 batched nature instances.
- [ ] Confirm the terrain uses a separate low-resolution ConcavePolygonShape3D collider and the player can walk across slopes without sinking, bouncing or snagging.
- [ ] Confirm trees and rocks still block the player after their visible meshes move into MultiMesh batches.
- [ ] Confirm static vegetation keeps its imported meshes/materials and no prop is missing, duplicated, floating or incorrectly rotated.
- [ ] Confirm terrain and cliff normals render smoothly without holes, dark seams or inverted faces.
- [ ] Check water movement and shoreline foam for flicker or visible stepping after reducing plane subdivisions.
- [ ] On an Android phone, compare average FPS, frame-time spikes, startup time, RAM and temperature with dev.15 in the same location and camera angle.
- [ ] Test movement around the full island edge, near the dense forest, cabin, rocks, NPCs and animal groups; verify no abrupt vegetation pop-out.
- [ ] Confirm touch controls, player/NPC/animal animations, interaction prompts, collision, saving and offline operation still work.

These device checks remain open until the APK has been installed and measured on physical hardware. A successful headless build is not an FPS benchmark.


## Full in-game visual polish — dev.17

- [ ] Confirm the warm island HUD theme applies to wallet, interaction prompts, pause screen, inventory, Store, character creator and settings controls.
- [ ] Confirm Player casual, overalls and dress styles show the intended stitching, pockets, buttons, trims and shoe soles; change appearance several times and confirm old outfit layers do not accumulate.
- [ ] Confirm Mira and Kai have distinct themed accessories and clothing details and their nameplates remain readable.
- [ ] Confirm cat, rabbit, chicken, squirrel and butterfly show their species details; check procedural idle animation stays anchored and does not drift vertically.
- [ ] Confirm GLB dog, deer and fox continue using their imported animation clips.
- [ ] Check the cottage chimney, door handle, lantern, window planters and flowers from the normal play camera.
- [ ] Plant and water a daisy and sunflower; confirm the bloom petals and center appear only when the crop is ready.
- [ ] Check the revised grass colour variation, flower/fern/bush placement and overall island readability.
- [ ] On the target Android device, compare frame pacing and temperature with dev.16; make sure the extra decorative detail does not reintroduce stutter.
- [ ] Confirm touch controls, collision, interactions, saving and offline operation remain unchanged.

These visual checks remain open until reviewed in an installed Android build.


- [x] Run full visual polish build `0.1.0-dev.17`: [Actions run 46519447998](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46519447998) passed Godot import, all 14 gameplay/UI GDScript compile checks, Deer/Fox/Shiba animation smoke tests, main-island startup with 10 MultiMesh batches / 166 static instances / ConcavePolygonShape3D terrain collision, signed APK export and package/version/signature verification. APK and checksum were published directly to [GitHub Pre-release v0.1.0-dev.17](https://github.com/Lanzkila/LittleWorldGame/releases/tag/v0.1.0-dev.17); Actions artifact upload was skipped and zero artifacts were created.

## Android CI and release pipeline — dev.13

- [x] Run the first signed Android build in GitHub Actions: Godot headless validation, APK export, package/version/signature verification and SHA-256 checksum passed in [run 46440148960](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46440148960).
- [x] Upload and download the resulting Actions artifact; its APK checksum matches the embedded `SHA256SUMS.txt` file.
- [x] Fix the artifact-only trigger override bug with a hard guard that rejects any test-trigger run that could publish a GitHub Release.
- [x] Run the dev.12 artifact-only trigger: Actions run [46446644892](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46446644892) downloaded and hash-verified the environment models, imported the Godot project, exported and verified the signed APK, and uploaded the artifact. The GitHub Release step was skipped; no dev.12 release was created.
- [x] Run the final dev.13 artifact-only build: Actions run [46450166373](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46450166373) passed strict Godot import checks, loaded all 14 GDScripts, found animation clips in Deer/Fox/Shiba GLBs, exported and signature-verified the APK, and uploaded the artifact. The GitHub Release step was skipped; no dev.13 release was created.
- [x] Run `ruby scripts/build/version.rb --check` for dev.12 and dev.13; the Kotlin version source matches `project.godot`, `export_presets.cfg` and README.
- [x] Run `bundle exec fastlane android validate` for dev.12 and dev.13; pinned nature and animated animal assets passed hash checks, Godot 4.7.2 imported the GLTF resources, and the final run compiled every gameplay/UI GDScript.
- [ ] Open **Actions → Little World Android Build → Run workflow** and confirm the form shows Publish Release, Release Channel and optional Run Title.
- [ ] Confirm selecting Pre-release works with `CHANNEL = "dev"`, `"beta"` or `"rc"`; confirm selecting Stable requires `CHANNEL = "stable"` and `BUILD = 0`.
- [ ] Confirm a channel mismatch stops before keystore preparation or APK export.
- [ ] Run once with Publish Release disabled; confirm the signed APK still uploads as an Actions artifact and no GitHub Release is created/updated.
- [ ] Confirm Run Title changes only the Actions run-list title.
- [x] Run the GitHub Actions workflow with both signing secrets configured.
- [ ] Confirm push-triggered builds follow `version.kt` and publish the matching channel automatically.
- [ ] Update only `.github/triggers/prerelease.trigger` with a dev/beta/rc version and confirm an automatic Pre-release build starts.
- [ ] Update only `.github/triggers/release.trigger` with a stable version and confirm an automatic Stable build starts.
- [ ] Confirm the generic `.github/triggers/android-build.trigger` follows the version channel in `version.kt`.
- [ ] Confirm changing both explicit channel trigger files in one push is rejected.
- [ ] Confirm the separate Auto Changelog workflow updates `CHANGELOG.md` after project commits, grouped by Malaysia date, without starting an Android build.
- [ ] Confirm changelog-only and trigger-only commits are excluded from automatic changelog history.
- [x] Confirm the workflow discovers the private-key alias from the supplied keystore and creates a signed APK without requiring additional signing secrets.
- [x] Confirm the APK package is `com.lanzkila.littleworld` and its version matches `builtsrc/version.kt`.
- [x] Confirm `apksigner verify` succeeds and the SHA-256 checksum matches the downloaded artifact.
- [ ] Download artifact `LittleWorld-Android-prerelease-0.1.0-dev.13-11` from Actions run [46450166373](https://github.com/Lanzkila/LittleWorldGame/actions/runs/46450166373) and install the APK on a physical Android device.
- [ ] Confirm the app launches, saves locally, responds to touch controls and can be used offline.

These checks are intentionally unchecked until a workflow run and device test provide evidence. Setup steps and secret requirements are in [Android Build](ANDROID_BUILD.md).
