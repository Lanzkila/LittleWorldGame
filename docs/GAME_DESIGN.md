# Little World — Game Design

## High concept

Little World is a gentle 3D island-life adventure. Players create a character, explore a welcoming island, meet its residents, care for animals, grow plants, decorate a home and complete optional activities at their own pace.

The game should be approachable for players under 10 without feeling like a school exercise or a game made only for very young children. Its tone should remain enjoyable for older siblings, parents and other family members.

## Visual direction

Little World uses a **cozy stylized 3D** art direction: rounded silhouettes, readable proportions, lush natural spaces, textured foliage, warm daylight, soft shadows and bright but controlled colours. The visual quality bar should feel comparable to polished cozy life-simulation adventures, while the island layout, characters, interface and identity remain original.

Avoid voxel/brick construction, block-limbed avatars, primitive cone-tree forests and flat placeholder scenery as the finished look. The island should feel organic and lived in: irregular planting groups, mixed tree silhouettes, flowers, shoreline detail, curved paths, small cottages and varied ground cover. Models must stay efficient enough for Android hardware; visual polish should come from cohesive shapes, materials, lighting and animation rather than excessive polygon counts.

The current art pass replaces the first island's placeholder trees, rocks and path with selected textured models from Quaternius' CC0 Stylized Nature MegaKit. See [asset credits](ASSET_CREDITS.md). This is the environment-art foundation, not the final character/animal art pass.

## First release boundary

The first playable milestone contains **one large island**. It is divided into themed areas that can be opened and developed over time:

- Sunny Beach
- Meadow
- Forest
- Village
- Farm
- Lake and hidden discovery spots

The first release must not depend on additional islands. The world and save formats should allow new islands to be added in a later update without replacing the original island.

## Player character

Players will be able to create and customize their own character. Planned options include:

- Skin tone, face and hairstyle.
- Hair colour.
- Tops, bottoms, shoes and hats.
- Bags and friendly accessories.
- Saved outfit presets.

The first Character Creator prototype replaces the temporary capsule with a modular low-poly avatar. Players can choose a display name, skin tone, hairstyle, hair colour, outfit style, clothing colours and a simple accessory. The selected appearance updates the in-world avatar and is saved locally. Final character art, animations, wardrobe equipment visuals and a dedicated preview room remain future work.

## Residents, quests and achievements

The first island now has two friendly residents:

- **Mira:** A garden helper who offers a harvest task and a Veggie Basket crafting task.
- **Kai:** An island explorer who offers a wildlife discovery task and a companion adoption task.

Players start optional tasks by talking to the relevant resident. The Quest Journal lists available, active and completed tasks, with visible objective counts and one-time rewards. Progress is triggered by actual gameplay events such as harvesting, crafting, discovering wildlife and adopting a companion.

The first achievement set recognises a first harvest, a larger harvest, wildlife discoveries, adopting a companion and crafting an item. Achievements unlock automatically and remain saved locally.

These tasks are designed to be relaxed and finite. There are no daily quest resets, login streaks, real-world expiry timers, forced quest chains or penalties for ignoring an activity. Players can stop and return whenever they like.

Mira and Kai now use rounded procedural first-pass avatars with simple facial details and gentle idle motion rather than block-shaped bodies. These are still interim models: rigged character meshes, expressive animation, schedules, branching conversations, voice acting, relationships and more island residents remain future work.

## Animals

Animals have two roles:

1. **Wildlife:** Animals live in suitable habitats and can be observed or discovered while exploring.
2. **Companions and farm animals:** These can be adopted or cared for, fed and given a suitable place to live.

Animal interactions should be gentle. The game will not use frightening or graphic animal harm.

The first animal prototype includes adoptable cats, dogs and rabbits; a farm chicken; and wildlife such as deer, foxes, squirrels and butterflies. Fox, deer and the Shiba Inu dog now use rigged models with their included idle, walk and gallop animation clips. Cat, rabbit, chicken, squirrel and butterfly still use procedural gameplay placeholders; matching rigged art and species-specific idle, walk and interaction animations remain art tasks. Wildlife can be discovered and observed, pets can be adopted and followed, and farm animals can be fed. Pet snacks and farm feed are managed locally; there are no purchases or timers in this care loop. First-time discovery of a wildlife species grants one Diamond; repeated observations do not repeat the reward.

## Plants, gardening and crafting

The starter garden contains four interactive plots. Players choose one of their available seeds from Garden & Inventory, plant it in an empty plot, water it twice and harvest the crop when it is ready. The initial plant catalog includes carrots, tomatoes, strawberries, sunflowers and daisies.

Growth is based on friendly player interactions rather than real-world time. Crops do not wilt, disappear or decay when the player closes the game. Harvests are added to the local produce inventory and grant two Coins per produce unit. The first recipe combines two carrots and two tomatoes into a Veggie Basket. More crops, decorations, recipes and crafting stations can be added later.

## Inventory and Store

The Inventory screen groups owned items into Wardrobe, Furniture, Tools, Seeds, Produce, Crafted, Supplies and Animals. Each entry has a generated colour preview, a description and an owned quantity. The Store uses fixed catalog entries and requires a confirmation before currency is spent.

Players earn Coin from harvesting and Diamond from first-time wildlife discoveries in this prototype. Future activities and quests can add more reward sources.

The Store is entirely offline. It does not use real-money payments, ads, random paid rewards, loot boxes or external services. Purchased wardrobe and furniture entries are stored locally; applying outfits to the character and placing furniture in the 3D world are later features.

## Store and currencies

The in-game Store uses two earn-only currencies:

- **Coin:** Common currency earned from activities such as harvesting, helping residents and completing quests. The current harvest reward is two Coins per produce unit.
- **Diamond:** Special currency earned through milestones, discoveries and selected challenges. The current first-time wildlife discovery reward is one Diamond.

Currency is earned through play; there are no real-money top-ups, loot boxes, gambling mechanics, paid random rewards or purchase pressure. Store prices and item availability are controlled by local game data.

## Child-friendly design principles

- No public chat or contact with strangers.
- No ads, external purchase prompts or manipulative timers.
- No gambling, loot boxes or paid currency.
- No graphic violence, sexual content or frightening monetization.
- Clear controls, readable text and forgiving early activities.
- Optional goals; players are not punished for taking a break.
- Audio and screen effects should be comfortable and adjustable.

## Offline-first rule

The core game must remain playable with the device in airplane mode. Player profile, wallet, inventory, discoveries, garden plots, quest progress, achievements and animal companion progress are stored locally. No account, external hosting, backend or cloud service is required for the planned single-player experience.

This means cloud sync, online multiplayer and remote content delivery are outside the first release scope. New content will be delivered through normal game updates.

## Distant island preview

A second island is visible from the north-facing side of the first island as a distant locked landmark. In the first release it is only a visual silhouette with cliffs, a green summit, a few tree shapes and a locked beacon label. It has no collision, interaction, transport or playable terrain. The preview must never replace or distract from the first-island playable boundary.

The blueprint ID is `island_02`. Its future planned biomes are coastal cliffs, pinewood, high meadow and a hidden cove. The second island can only become playable after the main island is stable and the expansion is developed.


## Collection tiers

Wardrobe pieces, island animals and crops use the same ordered collection tiers:

1. Common
2. Uncommon
3. Rare
4. Epic
5. Legendary
6. Mythic

Every currently defined wardrobe item, animal species and crop has one tier ID in its local catalog. The tier is shown as a coloured label in the relevant collection screens. Legendary and Mythic are part of the shared system and can be used by future entries; current content is not artificially promoted just to fill every tier.

Tiers are only a way to describe collection entries. They do not create drop-rate rolls, loot boxes, paid unlocks, limited-time pressure, or gameplay penalties. All collection and discovery remains offline and child-friendly.
