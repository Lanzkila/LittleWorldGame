# Technical Architecture

## Engine and targets

- Godot 4.x.
- Android is the first target.
- Keep input, UI and rendering adaptable for a later Windows/PC export.
- The current project uses the GL Compatibility renderer as a conservative starting point for broad device support. Performance must still be checked on real target phones.

## Offline-first structure

The game is split into local modules:

- **World:** island scene, environment, NPCs, areas and world props.
- **Player:** movement, appearance and character state.
- **Animals:** wildlife, companions, needs and habitat behaviours.
- **Farming:** interactive plots, seed selection, crop growth, watering and harvest.
- **Items:** data-driven definitions for clothing, furniture, seeds, tools, supplies, produce and crafted goods.
- **Inventory and Store:** owned-item views, category filters, prices, purchase confirmation and ownership validation.
- **Economy:** local Coin and Diamond balance changes and activity rewards.
- **Quests and Achievements:** data-defined optional tasks and milestone progress based on in-game events.
- **SaveManager:** versioned local save data in `user://little_world_save.json`.

Gameplay systems should not call a remote API. Content definitions should be data-driven so adding an item, quest or achievement does not require rewriting its UI.

## Local save rules

The save is stored in the app's user-data directory. The save format includes a schema version so future updates can migrate old saves safely.

SaveManager persists character appearance and name, wallet balances, companion records, wildlife discoveries, animal-care supplies, seed/produce/crafted-item counts, garden plot states, selected seed, owned wardrobe items, furniture, tools, quest states, achievement progress and unlocked achievements. Schema version 6 adds quest and achievement data while retaining earlier profile, character, wallet, animal, supply, garden, inventory, world and settings fields. Older saves receive missing defaults instead of being replaced wholesale.

Coin rewards are local: harvesting adds two Coins for each produce unit collected. A first-time wildlife discovery adds one Diamond. Repeated observations do not grant repeat Diamond rewards. Store purchases subtract the listed earned currency and add the owned item or stack quantity in the same local transaction.

The offline-only game has no authoritative server-side anti-cheat. This is acceptable for the intended single-player experience.

## Content catalog conventions

Catalog entries use stable IDs, not display names, as their identifiers. Prices identify a currency and a non-negative integer amount. A catalog definition is data only; a feature is not considered implemented until it is connected to its runtime system and tested in-game.

Catalog files live in `data/catalogs/`:

- `wardrobe.json`
- `animals.json`
- `plants.json`
- `store.json`
- `recipes.json`
- `items.json`
- `quests.json`
- `achievements.json`
- `tiers.json` — shared tier names, order, ranks and display colours for collection entries.

`items.json` defines display names, categories, preview colours, descriptions and the save-data source used to count owned items. `store.json` lists fixed, local Store offers with stable offer IDs, target item IDs, currency, price and quantity. Quest definitions declare their source event, optional target ID, objective count and one-time reward. Achievement definitions declare a source event and unlock threshold. The Store does not use random offers, network services or real-money purchases.

## Future island expansion

Each island should eventually be a separate scene with a stable island ID. The save should store unlocked island IDs and the player's last location. The first milestone deliberately contains only one island and does not implement travel between islands.

## Island preview architecture

The distant second-island landmark is an independent scene at `scenes/world/island_02_preview.tscn`, driven by `scripts/world/locked_island_preview.gd`. It is instantiated by the main island scene but deliberately has no physics bodies, colliders, interactable groups, player spawn or travel logic.

Its metadata lives in `data/islands/island_02.json`. When the expansion is ready, the preview can be replaced by a separate playable scene using the stable ID `island_02`. Do not implement travel or unlock behaviour in the first-island milestone.

## Character appearance

The player scene contains an `AvatarVisual` Node3D that builds its low-poly prototype appearance from primitive meshes. Appearance is data-driven and applied through `apply_appearance()`. The current options include skin tone, hairstyle, hair colour, outfit style, top colour, bottom colour and accessory.

SaveManager stores the selected character values in the local save and validates each value against an allowed option list. The Character Creator UI is reachable from the pause menu and applies changes to the in-world avatar immediately.

This is a functional placeholder system, not final character art. Dedicated character meshes, animation, a front-facing preview stage, equipping purchased wardrobe items and furniture placement remain later tasks.

## Animal system

Animal instances use a reusable Area3D scene and `animal_agent.gd`. Each instance is data-configured with a stable species ID, display name, role, habitat radius and optional adoption behaviour.

- Wildlife and farm animals wander within a small local habitat radius.
- Adoptable companions become saved local records and follow the player.
- Pet snacks and farm feed are local supplies consumed by care interactions.
- First-time wildlife observation records the species in the local discovery collection and grants one Diamond.
- The pause-menu My Animals screen lists companions, displays care values and allows local renaming.

## Farming and crafting

Each starter garden plot is an Area3D interactable using `garden_plot.gd`. Four plots are created in the main island garden without altering the island boundary or the distant Island 02 preview.

Plant definitions in `plants.json` map crop IDs to seed IDs, produce IDs, harvest quantities and required watering interactions. Players select an available seed in Garden & Inventory, then use the in-world plot to plant, water and harvest. Growth is interaction-based rather than real-time: crops do not wilt, decay or impose deadlines while the player is away.

Harvested produce and crafted goods are kept in local inventory dictionaries. `recipes.json` provides the first recipe, Veggie Basket, and crafting validates all ingredient counts before consuming them. Harvesting also grants two Coins per produce unit. SaveManager schema version 4 introduced garden data and preserves older progress.

Crop visuals are low-poly meshes generated at runtime. Final models, animations, more recipes and a complete inventory grid remain future work.

## Inventory and Store

The pause menu exposes Inventory and Store separately from Garden & Inventory. Inventory builds a category-filtered grid from the item catalog and local ownership data. Preview swatches are generated from catalog colours; no remote image requests are required.

Inventory categories include Wardrobe, Furniture, Tools, Seeds, Produce, Crafted, Supplies and Animals. Quantities are read from their corresponding saved arrays or dictionaries; companion and wildlife entries are built from local animal records.

Store offers are loaded from the local `store.json` catalog. Every purchase requires a separate confirmation screen. SaveManager validates the offer ID, target item definition, currency, price, available balance and duplicate ownership before subtracting currency and granting the item. Stackable seed and supply bundles add their listed quantity. Schema version 5 adds the tools inventory section and keeps older saves intact.

The current inventory uses text and colour swatches rather than final item artwork. Drag-and-drop, character equipment visuals, furniture placement in the 3D world and more Store items remain future work.

## NPC, quest and achievement system

NPCs use an Area3D interactable with the `npc_agent.gd` script. Mira stands beside the starter garden and offers harvest and crafting tasks. Kai stands near the island exploration area and offers wildlife and companion tasks. The NPCs are stationary for now and use simple procedural low-poly character placeholders.

Quest definitions are loaded from `quests.json`. Talking to an NPC starts the next available task in that NPC's list; active tasks show their current objective and progress. SaveManager listens for game events from harvesting, crafting, wildlife discovery and companion adoption. Only active quests advance. A completed quest is permanently recorded and pays its configured Coin or Diamond reward once.

Achievements are defined in `achievements.json` and unlock from the same event stream. Their progress and unlocked IDs are saved locally. The pause menu includes separate Quest Journal and Achievements screens, while the HUD displays brief progress and unlock notifications.

There are no daily quests, expiry timers, login streaks or penalties for taking a break. NPC schedules, branching conversations, voice acting, final character models and more residents remain future work. SaveManager schema version 6 adds quest states and achievement progress without replacing earlier save sections.


## Collection tier system

The shared catalog at `data/catalogs/tiers.json` defines six ordered tiers: Common, Uncommon, Rare, Epic, Legendary and Mythic. Current wardrobe entries, all animal species and all crop definitions carry a stable `tier` ID. The tier metadata is also surfaced on wardrobe, seed, produce and animal inventory entries, plus Store, My Animals and Garden views.

Tier is descriptive collection metadata. It does not change purchase prices, crop growth, animal behaviour, rewards or discovery odds. Higher tiers do not require paid currency, random draws, timed events or an online service. The SaveManager reads this catalog at startup; player save schema remains version 6 because these values belong to static catalog data, not player progress.


## Launch flow and local save selection

The app starts at the illustrated Press to Play splash, then opens a separate main menu. New Game asks for confirmation before replacing an existing local journey and retains audio/language settings. Continue is enabled only when a game has actually been started. The `game_started` marker distinguishes a settings-only save from a real game save; older saves without the marker are treated as existing journeys so progress is preserved. Settings exposes the saved master-volume control, and Exit saves before closing.
