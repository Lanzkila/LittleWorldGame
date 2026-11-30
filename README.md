# Little World

A cozy, offline-friendly 3D island adventure designed to be welcoming to children while remaining enjoyable for the whole family.

## Project direction

- **First target:** Android, with the project structured for a later Windows/PC build.
- **Engine:** Godot 4.x.
- **World plan:** Build and stabilize one large island first. Additional islands are a later expansion, not part of the first milestone. A distant, locked Island 02 landmark is visible from the main island but cannot be reached.
- **Play style:** Single-player, exploration, gentle quests, collecting, gardening, decorating and caring for animals.
- **Player:** Create and customize your own character.
- **Animals:** Wildlife lives in natural habitats; companion animals can be adopted and cared for.
- **Economy:** Earn-only Coins and Diamonds, spent in an in-game Store. No real-money purchases, loot boxes or paid currency.
- **Connectivity:** The core game is designed to work offline. No external server, hosting or backend is required.

## Open the project

1. Install a stable Godot 4.x editor.
2. Import this repository by selecting its `project.godot` file.
3. Press **F6** to run the current scene, or **F5** to run the project.

The current scene is an early blockout prototype with a sandy shoreline, grassy center, solid trees and rocks, a path to the starter cabin and a decorative garden. It uses generated 3D shapes, not final art assets.

## Prototype controls

- **PC:** WASD to move, E to interact, Esc to pause.
- **Settings:** Adjust master volume from the pause menu; the value is saved locally. Open My Animals to view and rename adopted pets.
- **Android:** On-screen directional pad, Interact and Pause buttons are shown on mobile builds.
- The camera follows the player from behind.

## Repository map

- `scenes/` — Godot scenes.
- `scripts/` — gameplay and UI scripts.
- `data/catalogs/` — starter data definitions for wardrobe, animals, plants and the Store.
- `docs/` — design, architecture and roadmap.
- `release notes/` — project change history.

## Current status

Early development. The first interaction signs, pause menu, local master-volume setting and a distant locked Island 02 visual preview have been added. The project has **not yet been opened or run in the Godot editor**. A first Character Creator now changes the player's low-poly avatar and saves appearance choices locally. The first Animal System adds adoptable pets, simple wandering wildlife, farm-animal feeding and a local companion collection. Farming, full inventory and the Store are still planned systems.

See [the roadmap](docs/ROADMAP.md) for the current development order.
