# Technical Architecture

## Engine and targets

- Godot 4.x.
- Android is the first target.
- Keep input, UI and rendering adaptable for a later Windows/PC export.
- The current project uses the GL Compatibility renderer as a conservative starting point for broad device support. Performance must still be checked on real target phones.

## Offline-first structure

The game is split into local modules:

- **World:** island scene, environment, areas and world props.
- **Player:** movement, appearance and character state.
- **Animals:** wildlife, companions, needs and habitat behaviours.
- **Farming:** interactive plots, seed selection, crop growth, watering and harvest.
- **Items:** reusable definitions for clothing, furniture, seeds, tools and decorations.
- **Inventory and Store:** owned items, produce, crafted goods, prices, purchase validation and equip/use actions.
- **Economy:** Coin and Diamond balance changes.
- **SaveManager:** versioned local save data in `user://little_world_save.json`.

Gameplay systems should not call a remote API. Content definitions should be data-driven so adding an item does not require rewriting the Store.

## Local save rules

The save is stored in the app's user-data directory. The save format includes a schema version so future updates can migrate old saves safely.

SaveManager currently persists character appearance and name, wallet balances, companion records, wildlife discoveries, animal-care supplies, seed/produce/crafted-item counts, garden plot states and the selected seed. Schema version 4 adds inventory counts and garden state while retaining existing profile, character, wallet, animal, supply, world and settings fields. Older saves are filled with missing defaults instead of being replaced wholesale.

The offline-only game has no authoritative server-side anti-cheat. This is acceptable for the intended single-player experience.

## Content catalog conventions

Catalog entries use stable IDs, not display names, as their identifiers. Prices identify a currency and a non-negative integer amount. A catalog definition is data only; a feature is not considered implemented until it is connected to its runtime system and tested in-game.

Catalog files live in `data/catalogs/`:

- `wardrobe.json`
- `animals.json`
- `plants.json`
- `store.json`
- `recipes.json`

## Future island expansion

Each island should eventually be a separate scene with a stable island ID. The save should store unlocked island IDs and the player's last location. The first milestone deliberately contains only one island and does not implement travel between islands.

## Island preview architecture

The distant second-island landmark is an independent scene at `scenes/world/island_02_preview.tscn`, driven by `scripts/world/locked_island_preview.gd`. It is instantiated by the main island scene but deliberately has no physics bodies, colliders, interactable groups, player spawn or travel logic.

Its metadata lives in `data/islands/island_02.json`. When the expansion is ready, the preview can be replaced by a separate playable scene using the stable ID `island_02`. Do not implement travel or unlock behaviour in the first-island milestone.

## Character appearance

The player scene contains an `AvatarVisual` Node3D that builds its low-poly prototype appearance from primitive meshes. Appearance is data-driven and applied through `apply_appearance()`. The current options include skin tone, hairstyle, hair colour, outfit style, top colour, bottom colour and accessory.

SaveManager stores the selected character values in the local save and validates each value against an allowed option list. The Character Creator UI is reachable from the pause menu and applies changes to the in-world avatar immediately.

This is a functional placeholder system, not final character art. Dedicated character meshes, animation, a front-facing preview stage, unlockable wardrobe inventory and store integration remain later tasks.

## Animal system

Animal instances use a reusable Area3D scene and `animal_agent.gd`. Each instance is data-configured with a stable species ID, display name, role, habitat radius and optional adoption behaviour.

- Wildlife and farm animals wander within a small local habitat radius.
- Adoptable companions become saved local records and follow the player.
- Pet snacks and farm feed are local supplies consumed by care interactions.
- First-time wildlife observation records the species in the local discovery collection.
- The pause-menu My Animals screen lists companions, displays care values and allows local renaming.

## Farming and crafting

Each starter garden plot is an Area3D interactable using `garden_plot.gd`. Four plots are created in the main island garden without altering the island boundary or the distant Island 02 preview.

Plant definitions in `plants.json` map crop IDs to seed IDs, produce IDs, harvest quantities and required watering interactions. Players select an available seed in Garden & Inventory, then use the in-world plot to plant, water and harvest. Growth is interaction-based rather than real-time: crops do not wilt, decay or impose deadlines while the player is away.

Harvested produce and crafted goods are kept in local inventory dictionaries. `recipes.json` provides the first recipe, Veggie Basket, and crafting validates all ingredient counts before consuming them. SaveManager schema version 4 migrates older saves by adding the missing seed counts, inventory sections and garden data while preserving existing progress.

Crop visuals are low-poly meshes generated at runtime. Final models, animations, more recipes and a complete inventory grid remain future work.
