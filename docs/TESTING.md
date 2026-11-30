# Little World — Manual Test Plan

Use this checklist after opening the project in a compatible Godot 4 editor.

## Project startup
- [ ] Import the repository using `project.godot`.
- [ ] Confirm there are no script parse errors or missing resources.
- [ ] Run the main scene and confirm the island, player and HUD appear.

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
- [ ] Open an older version 1 save and confirm it is migrated to version 2 without losing wallet, inventory or world fields.

## Character Creator limitations
The current avatar is made from primitive meshes for the first playable prototype. This test checks the customization logic, not final art quality or animation.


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
- [ ] Feed the farm chicken and confirm the farm-feed count decreases.
- [ ] Confirm that no animal feature requires an internet connection.

## Animal System limitations
Animal bodies are placeholder low-poly meshes generated from primitives. Current wandering is simple and habitat-bounded; it does not yet include navigation around obstacles, animation, breeding, growth stages or advanced pet needs.
