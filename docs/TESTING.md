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
