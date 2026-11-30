# Little World

A cozy, offline-friendly 3D island adventure designed to be welcoming to children while remaining enjoyable for the whole family.

## Project direction

- **First target:** Android, with the project structured for a later Windows/PC build.
- **Engine:** Godot 4.x.
- **World plan:** Build and stabilize one large island first. Additional islands are a later expansion, not part of the first milestone.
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

- **PC:** WASD to move.
- **Android:** A simple on-screen directional pad is shown on mobile builds.
- The camera follows the player from behind.

## Repository map

- `scenes/` — Godot scenes.
- `scripts/` — gameplay and UI scripts.
- `data/catalogs/` — starter data definitions for wardrobe, animals, plants and the Store.
- `docs/` — design, architecture and roadmap.
- `release notes/` — project change history.

## Current status

Early development. The project scaffold and expanded first-island blockout are committed, but the scene has **not yet been opened or run in the Godot editor**. Character creation, animal behaviour, farming, inventory and the Store are planned systems and are not implemented yet.

See [the roadmap](docs/ROADMAP.md) for the current development order.
