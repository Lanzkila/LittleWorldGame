extends Node

signal wallet_changed(coin: int, diamond: int)
signal activity_notification(message: String)

const SAVE_PATH: String = "user://little_world_save.json"
const PLANTS_CATALOG_PATH: String = "res://data/catalogs/plants.json"
const ANIMALS_CATALOG_PATH: String = "res://data/catalogs/animals.json"
const TIERS_CATALOG_PATH: String = "res://data/catalogs/tiers.json"
const RECIPES_CATALOG_PATH: String = "res://data/catalogs/recipes.json"
const ITEMS_CATALOG_PATH: String = "res://data/catalogs/items.json"
const STORE_CATALOG_PATH: String = "res://data/catalogs/store.json"
const QUEST_CATALOG_PATH: String = "res://data/catalogs/quests.json"
const ACHIEVEMENT_CATALOG_PATH: String = "res://data/catalogs/achievements.json"
const DEFAULT_DATA: Dictionary = {
    "schema_version": 6,
    "game_started": false,
    "profile": {"display_name": "Island Friend"},
    "character": {
        "display_name": "Island Friend",
        "skin_tone": "warm",
        "hair_style": "short",
        "hair_color": "dark_brown",
        "outfit": "casual",
        "top_color": "ocean_blue",
        "bottom_color": "denim",
        "accessory": "none"
    },
    "wallet": {"coin": 250, "diamond": 10},
    "inventory": {
        "wardrobe": ["starter_field_outfit"],
        "animals": [],
        "tools": ["watering_can"],
        "seeds": ["carrot_seed", "tomato_seed", "strawberry_seed", "sunflower_seed", "daisy_seed"],
        "seed_counts": {
            "carrot_seed": 2,
            "tomato_seed": 1,
            "strawberry_seed": 1,
            "sunflower_seed": 0,
            "daisy_seed": 0
        },
        "produce": {},
        "crafted": {},
        "furniture": []
    },
    "animal_data": {
        "companions": [],
        "discovered_species": [],
        "farm_care_counts": {},
        "next_companion_id": 1
    },
    "supplies": {
        "pet_food": 5,
        "animal_feed": 8
    },
    "garden": {
        "plots": {},
        "selected_seed": "carrot_seed"
    },
    "quest_data": {
        "states": {}
    },
    "achievement_data": {
        "unlocked": [],
        "progress": {}
    },
    "world": {
        "unlocked_islands": ["main_island"],
        "unlocked_areas": ["home_beach"],
        "last_position": [0.0, 0.05, 4.0]
    },
    "settings": {
        "music_volume": 0.8,
        "sfx_volume": 0.8,
        "master_volume": 0.8,
        "language": "en"
    }
}

const CHARACTER_OPTIONS: Dictionary = {
    "skin_tone": ["light", "warm", "tan", "deep"],
    "hair_style": ["short", "bob", "long", "curly", "ponytail"],
    "hair_color": ["dark_brown", "black", "blonde", "auburn", "pink"],
    "outfit": ["casual", "overalls", "dress"],
    "top_color": ["ocean_blue", "coral", "leaf_green", "sunshine_yellow", "lavender"],
    "bottom_color": ["navy", "denim", "sand", "plum"],
    "accessory": ["none", "cap", "flower_crown"]
}

const MAX_COMPANIONS: int = 12

var data: Dictionary = {}
var has_existing_save: bool = false
var _plant_definitions: Dictionary = {}
var _animal_definitions: Dictionary = {}
var _tier_definitions: Dictionary = {}
var _tier_order: Array[String] = []
var _recipe_definitions: Dictionary = {}
var _item_definitions: Dictionary = {}
var _store_items: Array[Dictionary] = []
var _quest_definitions: Dictionary = {}
var _achievement_definitions: Dictionary = {}

func _ready() -> void:
    _load_catalogs()
    data = DEFAULT_DATA.duplicate(true)
    load_game()

func _load_catalogs() -> void:
    _plant_definitions.clear()
    _animal_definitions.clear()
    _tier_definitions.clear()
    _tier_order.clear()
    _recipe_definitions.clear()
    _item_definitions.clear()
    _store_items.clear()
    _quest_definitions.clear()
    _achievement_definitions.clear()

    var plants_catalog := _read_json_catalog(PLANTS_CATALOG_PATH)
    var plants: Variant = plants_catalog.get("plants", [])
    if plants is Array:
        for value in plants:
            if value is Dictionary:
                var plant_id := str(value.get("id", ""))
                if not plant_id.is_empty():
                    _plant_definitions[plant_id] = value.duplicate(true)

    var animals_catalog := _read_json_catalog(ANIMALS_CATALOG_PATH)
    var animals: Variant = animals_catalog.get("animals", [])
    if animals is Array:
        for value in animals:
            if value is Dictionary:
                var animal_id := str(value.get("id", ""))
                if not animal_id.is_empty():
                    _animal_definitions[animal_id] = value.duplicate(true)

    var tiers_catalog := _read_json_catalog(TIERS_CATALOG_PATH)
    var tiers: Variant = tiers_catalog.get("tiers", [])
    if tiers is Array:
        for value in tiers:
            if value is Dictionary:
                var tier_id := str(value.get("id", ""))
                if not tier_id.is_empty():
                    _tier_definitions[tier_id] = value.duplicate(true)
    var tier_order: Variant = tiers_catalog.get("order", [])
    if tier_order is Array:
        for tier_id in tier_order:
            var normalized_tier := str(tier_id)
            if _tier_definitions.has(normalized_tier):
                _tier_order.append(normalized_tier)

    var recipes_catalog := _read_json_catalog(RECIPES_CATALOG_PATH)
    var recipes: Variant = recipes_catalog.get("recipes", [])
    if recipes is Array:
        for value in recipes:
            if value is Dictionary:
                var recipe_id := str(value.get("id", ""))
                if not recipe_id.is_empty():
                    _recipe_definitions[recipe_id] = value.duplicate(true)

    var items_catalog := _read_json_catalog(ITEMS_CATALOG_PATH)
    var items: Variant = items_catalog.get("items", [])
    if items is Array:
        for value in items:
            if value is Dictionary:
                var item_id := str(value.get("id", ""))
                if not item_id.is_empty():
                    _item_definitions[item_id] = value.duplicate(true)

    var store_catalog := _read_json_catalog(STORE_CATALOG_PATH)
    var store_items: Variant = store_catalog.get("items", [])
    if store_items is Array:
        for value in store_items:
            if value is Dictionary and not str(value.get("id", "")).is_empty():
                _store_items.append(value.duplicate(true))

    var quests_catalog := _read_json_catalog(QUEST_CATALOG_PATH)
    var quests: Variant = quests_catalog.get("quests", [])
    if quests is Array:
        for value in quests:
            if value is Dictionary:
                var quest_id := str(value.get("id", ""))
                if not quest_id.is_empty():
                    _quest_definitions[quest_id] = value.duplicate(true)

    var achievements_catalog := _read_json_catalog(ACHIEVEMENT_CATALOG_PATH)
    var achievements: Variant = achievements_catalog.get("achievements", [])
    if achievements is Array:
        for value in achievements:
            if value is Dictionary:
                var achievement_id := str(value.get("id", ""))
                if not achievement_id.is_empty():
                    _achievement_definitions[achievement_id] = value.duplicate(true)

func _read_json_catalog(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        push_warning("Catalog file is missing: " + path)
        return {}
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        push_warning("Catalog file could not be opened: " + path)
        return {}
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary:
        return parsed
    push_warning("Catalog JSON is invalid: " + path)
    return {}

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        has_existing_save = false
        return

    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        push_warning("Little World save could not be opened. Using default data.")
        return

    var parsed: Variant = JSON.parse_string(file.get_as_text())
    var migrated_save_marker := false
    if parsed is Dictionary:
        data = parsed
        if not data.has("game_started"):
            data["game_started"] = true
            migrated_save_marker = true
        has_existing_save = bool(data.get("game_started", false))
    else:
        push_warning("Little World save is invalid. Using default data.")
        data = DEFAULT_DATA.duplicate(true)
        has_existing_save = false

    var previous_schema := int(data.get("schema_version", 0))
    _ensure_required_sections()
    if previous_schema < 6 or migrated_save_marker:
        save_game()
    wallet_changed.emit(get_coin(), get_diamond())

func _ensure_required_sections() -> void:
    for key in DEFAULT_DATA:
        if not data.has(key):
            data[key] = DEFAULT_DATA[key].duplicate(true) if DEFAULT_DATA[key] is Dictionary else DEFAULT_DATA[key]

    var wallet_value: Variant = data.get("wallet", {})
    if not (wallet_value is Dictionary):
        data["wallet"] = DEFAULT_DATA["wallet"].duplicate(true)
    var wallet: Dictionary = data["wallet"]
    wallet["coin"] = max(0, int(wallet.get("coin", 0)))
    wallet["diamond"] = max(0, int(wallet.get("diamond", 0)))
    data["wallet"] = wallet

    var settings_value: Variant = data.get("settings", {})
    if not (settings_value is Dictionary):
        data["settings"] = DEFAULT_DATA["settings"].duplicate(true)
    var settings: Dictionary = data["settings"]
    settings["master_volume"] = clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0)
    data["settings"] = settings

    var character_value: Variant = data.get("character", {})
    if not (character_value is Dictionary):
        data["character"] = DEFAULT_DATA["character"].duplicate(true)
    var character: Dictionary = data["character"]
    for key in DEFAULT_DATA["character"]:
        if not character.has(key):
            character[key] = DEFAULT_DATA["character"][key]
    for key in CHARACTER_OPTIONS:
        var allowed_values: Array = CHARACTER_OPTIONS[key]
        if not allowed_values.has(str(character.get(key, ""))):
            character[key] = DEFAULT_DATA["character"][key]
    character["display_name"] = _sanitize_character_name(str(character.get("display_name", "Island Friend")))
    data["character"] = character

    var inventory_value: Variant = data.get("inventory", {})
    if not (inventory_value is Dictionary):
        data["inventory"] = DEFAULT_DATA["inventory"].duplicate(true)
    var inventory: Dictionary = data["inventory"]
    for key in ["wardrobe", "animals", "seeds", "furniture", "tools"]:
        if not (inventory.get(key, []) is Array):
            inventory[key] = DEFAULT_DATA["inventory"][key].duplicate(true)
    for key in ["seed_counts", "produce", "crafted"]:
        if not (inventory.get(key, {}) is Dictionary):
            inventory[key] = DEFAULT_DATA["inventory"][key].duplicate(true)
        var counts: Dictionary = inventory[key]
        for item_id in counts.keys():
            counts[item_id] = max(0, int(counts[item_id]))
        inventory[key] = counts
    data["inventory"] = inventory

    var animal_data_value: Variant = data.get("animal_data", {})
    if not (animal_data_value is Dictionary):
        data["animal_data"] = DEFAULT_DATA["animal_data"].duplicate(true)
    var animal_data: Dictionary = data["animal_data"]
    if not (animal_data.get("companions", []) is Array):
        animal_data["companions"] = []
    if not (animal_data.get("discovered_species", []) is Array):
        animal_data["discovered_species"] = []
    if not (animal_data.get("farm_care_counts", {}) is Dictionary):
        animal_data["farm_care_counts"] = {}
    animal_data["next_companion_id"] = max(1, int(animal_data.get("next_companion_id", 1)))
    data["animal_data"] = animal_data

    var supplies_value: Variant = data.get("supplies", {})
    if not (supplies_value is Dictionary):
        data["supplies"] = DEFAULT_DATA["supplies"].duplicate(true)
    var supplies: Dictionary = data["supplies"]
    supplies["pet_food"] = max(0, int(supplies.get("pet_food", 5)))
    supplies["animal_feed"] = max(0, int(supplies.get("animal_feed", 8)))
    data["supplies"] = supplies

    var garden_value: Variant = data.get("garden", {})
    if not (garden_value is Dictionary):
        data["garden"] = DEFAULT_DATA["garden"].duplicate(true)
    var garden: Dictionary = data["garden"]
    if not (garden.get("plots", {}) is Dictionary):
        garden["plots"] = {}
    var selected_seed := str(garden.get("selected_seed", "carrot_seed"))
    var seed_counts: Dictionary = inventory.get("seed_counts", {})
    if int(seed_counts.get(selected_seed, 0)) <= 0:
        selected_seed = _first_available_seed_id()
    garden["selected_seed"] = selected_seed
    data["garden"] = garden

    var quest_data_value: Variant = data.get("quest_data", {})
    if not (quest_data_value is Dictionary):
        data["quest_data"] = DEFAULT_DATA["quest_data"].duplicate(true)
    var quest_data: Dictionary = data["quest_data"]
    if not (quest_data.get("states", {}) is Dictionary):
        quest_data["states"] = {}
    data["quest_data"] = quest_data

    var achievement_data_value: Variant = data.get("achievement_data", {})
    if not (achievement_data_value is Dictionary):
        data["achievement_data"] = DEFAULT_DATA["achievement_data"].duplicate(true)
    var achievement_data: Dictionary = data["achievement_data"]
    if not (achievement_data.get("unlocked", []) is Array):
        achievement_data["unlocked"] = []
    if not (achievement_data.get("progress", {}) is Dictionary):
        achievement_data["progress"] = {}
    data["achievement_data"] = achievement_data
    data["schema_version"] = 6

func get_character_appearance() -> Dictionary:
    var character: Dictionary = data.get("character", {})
    return character.duplicate(true)

func set_character_appearance(appearance: Dictionary) -> void:
    var current := get_character_appearance()
    for key in CHARACTER_OPTIONS:
        var candidate := str(appearance.get(key, current.get(key, "")))
        var allowed_values: Array = CHARACTER_OPTIONS[key]
        if allowed_values.has(candidate):
            current[key] = candidate
    data["character"] = current
    save_game()

func get_character_name() -> String:
    var character: Dictionary = data.get("character", {})
    return str(character.get("display_name", "Island Friend"))

func set_character_name(value: String) -> void:
    var character := get_character_appearance()
    character["display_name"] = _sanitize_character_name(value)
    data["character"] = character
    var profile: Dictionary = data.get("profile", {})
    profile["display_name"] = character["display_name"]
    data["profile"] = profile
    save_game()

func _sanitize_character_name(value: String) -> String:
    var cleaned := value.strip_edges()
    if cleaned.is_empty():
        return "Island Friend"
    return cleaned.substr(0, 18)

func _sanitize_animal_name(value: String) -> String:
    var cleaned := value.strip_edges()
    if cleaned.is_empty():
        return "Buddy"
    return cleaned.substr(0, 16)

func get_companions() -> Array:
    var animal_data: Dictionary = data.get("animal_data", {})
    var companions: Array = animal_data.get("companions", [])
    return companions.duplicate(true)

func has_companion_species(species_id: String) -> bool:
    for companion in get_companions():
        if str(companion.get("species_id", "")) == species_id:
            return true
    return false

func adopt_animal(species_id: String, default_name: String) -> Dictionary:
    if species_id.is_empty():
        return {}
    var animal_data: Dictionary = data.get("animal_data", {})
    var companions: Array = animal_data.get("companions", [])
    if companions.size() >= MAX_COMPANIONS:
        return {}

    var next_id: int = maxi(1, int(animal_data.get("next_companion_id", 1)))
    var record: Dictionary = {
        "id": "companion_%03d" % next_id,
        "species_id": species_id,
        "name": _sanitize_animal_name(default_name),
        "hunger": 60,
        "happiness": 70
    }
    companions.append(record)
    animal_data["companions"] = companions
    animal_data["next_companion_id"] = next_id + 1
    data["animal_data"] = animal_data
    save_game()
    record_game_event("animal_adopted", species_id, 1)
    return record.duplicate(true)

func rename_companion(companion_id: String, new_name: String) -> bool:
    var animal_data: Dictionary = data.get("animal_data", {})
    var companions: Array = animal_data.get("companions", [])
    for index in companions.size():
        var record: Dictionary = companions[index]
        if str(record.get("id", "")) != companion_id:
            continue
        record["name"] = _sanitize_animal_name(new_name)
        companions[index] = record
        animal_data["companions"] = companions
        data["animal_data"] = animal_data
        save_game()
        return true
    return false

func get_companion_record(companion_id: String) -> Dictionary:
    for record in get_companions():
        if str(record.get("id", "")) == companion_id:
            return record.duplicate(true)
    return {}

func companion_needs_care(companion_id: String) -> bool:
    var record := get_companion_record(companion_id)
    if record.is_empty():
        return false
    return int(record.get("hunger", 100)) < 100 or int(record.get("happiness", 100)) < 100

func feed_companion(companion_id: String) -> bool:
    var supplies: Dictionary = data.get("supplies", {})
    var food_count := int(supplies.get("pet_food", 0))
    if food_count <= 0:
        return false

    var animal_data: Dictionary = data.get("animal_data", {})
    var companions: Array = animal_data.get("companions", [])
    for index in companions.size():
        var record: Dictionary = companions[index]
        if str(record.get("id", "")) != companion_id:
            continue
        if int(record.get("hunger", 100)) >= 100 and int(record.get("happiness", 100)) >= 100:
            return false
        supplies["pet_food"] = food_count - 1
        record["hunger"] = min(100, int(record.get("hunger", 0)) + 40)
        record["happiness"] = min(100, int(record.get("happiness", 0)) + 10)
        companions[index] = record
        animal_data["companions"] = companions
        data["animal_data"] = animal_data
        data["supplies"] = supplies
        save_game()
        return true
    return false

func feed_farm_animal(species_id: String) -> bool:
    var supplies: Dictionary = data.get("supplies", {})
    var food_count := int(supplies.get("animal_feed", 0))
    if food_count <= 0:
        return false

    var animal_data: Dictionary = data.get("animal_data", {})
    var care_counts: Dictionary = animal_data.get("farm_care_counts", {})
    supplies["animal_feed"] = food_count - 1
    care_counts[species_id] = int(care_counts.get(species_id, 0)) + 1
    animal_data["farm_care_counts"] = care_counts
    data["animal_data"] = animal_data
    data["supplies"] = supplies
    save_game()
    return true

func discover_animal(species_id: String) -> bool:
    if species_id.is_empty():
        return false
    var animal_data: Dictionary = data.get("animal_data", {})
    var discovered: Array = animal_data.get("discovered_species", [])
    if discovered.has(species_id):
        return false
    discovered.append(species_id)
    animal_data["discovered_species"] = discovered
    data["animal_data"] = animal_data
    var wallet: Dictionary = data.get("wallet", {})
    wallet["diamond"] = int(wallet.get("diamond", 0)) + 1
    data["wallet"] = wallet
    save_game()
    wallet_changed.emit(get_coin(), get_diamond())
    record_game_event("wildlife_discovered", species_id, 1)
    return true

func get_discovered_animals() -> Array:
    var animal_data: Dictionary = data.get("animal_data", {})
    var discovered: Array = animal_data.get("discovered_species", [])
    return discovered.duplicate(true)

func get_pet_food_count() -> int:
    var supplies: Dictionary = data.get("supplies", {})
    return int(supplies.get("pet_food", 0))

func get_animal_feed_count() -> int:
    var supplies: Dictionary = data.get("supplies", {})
    return int(supplies.get("animal_feed", 0))

func get_farm_care_counts() -> Dictionary:
    var animal_data: Dictionary = data.get("animal_data", {})
    var care_counts: Dictionary = animal_data.get("farm_care_counts", {})
    return care_counts.duplicate(true)

func get_plant_definition(crop_id: String) -> Dictionary:
    var definition: Dictionary = _plant_definitions.get(crop_id, {})
    return definition.duplicate(true)

func get_plant_catalog_records() -> Array:
    var records: Array = []
    for crop_id in _plant_definitions:
        records.append(_plant_definitions[crop_id].duplicate(true))
    return records

func get_animal_definition(species_id: String) -> Dictionary:
    var definition: Dictionary = _animal_definitions.get(species_id, {})
    return definition.duplicate(true)

func get_animal_catalog_records() -> Array:
    var records: Array = []
    for species_id in _animal_definitions:
        records.append(_animal_definitions[species_id].duplicate(true))
    return records

func get_tier_definition(tier_id: String) -> Dictionary:
    var definition: Dictionary = _tier_definitions.get(tier_id, {})
    return definition.duplicate(true)

func get_tier_name(tier_id: String) -> String:
    var definition := get_tier_definition(tier_id)
    return str(definition.get("name", tier_id.replace("_", " ").capitalize()))

func get_tier_color(tier_id: String) -> Color:
    var definition := get_tier_definition(tier_id)
    return Color.from_string(str(definition.get("color", "#AEB7C2")), Color(0.68, 0.72, 0.76))

func get_tier_ids() -> Array:
    return _tier_order.duplicate()

func get_seed_display_name(seed_id: String) -> String:
    for crop_id in _plant_definitions:
        var definition: Dictionary = _plant_definitions[crop_id]
        if str(definition.get("seed_id", "")) == seed_id:
            return str(definition.get("name", crop_id.capitalize())) + " Seed"
    return seed_id.replace("_", " ").capitalize()

func get_crop_id_for_seed(seed_id: String) -> String:
    for crop_id in _plant_definitions:
        var definition: Dictionary = _plant_definitions[crop_id]
        if str(definition.get("seed_id", "")) == seed_id:
            return str(crop_id)
    return ""

func get_seed_counts() -> Dictionary:
    var inventory: Dictionary = data.get("inventory", {})
    var counts: Dictionary = inventory.get("seed_counts", {})
    return counts.duplicate(true)

func get_available_seed_ids() -> Array:
    var available: Array = []
    var counts := get_seed_counts()
    for crop_id in _plant_definitions:
        var definition: Dictionary = _plant_definitions[crop_id]
        var seed_id := str(definition.get("seed_id", ""))
        if not seed_id.is_empty() and int(counts.get(seed_id, 0)) > 0:
            available.append(seed_id)
    return available

func _first_available_seed_id() -> String:
    var available := get_available_seed_ids()
    if available.is_empty():
        return ""
    return str(available[0])

func get_selected_seed() -> String:
    var garden: Dictionary = data.get("garden", {})
    var selected_seed := str(garden.get("selected_seed", ""))
    var counts := get_seed_counts()
    if int(counts.get(selected_seed, 0)) > 0:
        return selected_seed
    return _first_available_seed_id()

func set_selected_seed(seed_id: String) -> bool:
    var counts := get_seed_counts()
    if int(counts.get(seed_id, 0)) <= 0 or get_crop_id_for_seed(seed_id).is_empty():
        return false
    var garden: Dictionary = data.get("garden", {})
    garden["selected_seed"] = seed_id
    data["garden"] = garden
    save_game()
    return true

func get_produce_counts() -> Dictionary:
    var inventory: Dictionary = data.get("inventory", {})
    var counts: Dictionary = inventory.get("produce", {})
    return counts.duplicate(true)

func get_crafted_counts() -> Dictionary:
    var inventory: Dictionary = data.get("inventory", {})
    var counts: Dictionary = inventory.get("crafted", {})
    return counts.duplicate(true)

func get_garden_plot_state(plot_id: String) -> Dictionary:
    var garden: Dictionary = data.get("garden", {})
    var plots: Dictionary = garden.get("plots", {})
    var state: Variant = plots.get(plot_id, {})
    if state is Dictionary:
        return state.duplicate(true)
    return {"crop_id": "", "water_count": 0}

func get_garden_plot_states() -> Dictionary:
    var garden: Dictionary = data.get("garden", {})
    var plots: Dictionary = garden.get("plots", {})
    return plots.duplicate(true)

func plant_garden_plot(plot_id: String, crop_id: String) -> bool:
    var definition := get_plant_definition(crop_id)
    if plot_id.is_empty() or definition.is_empty():
        return false

    var current := get_garden_plot_state(plot_id)
    if not str(current.get("crop_id", "")).is_empty():
        return false

    var seed_id := str(definition.get("seed_id", ""))
    var inventory: Dictionary = data.get("inventory", {})
    var seeds: Dictionary = inventory.get("seed_counts", {})
    var seed_count := int(seeds.get(seed_id, 0))
    if seed_id.is_empty() or seed_count <= 0:
        return false

    seeds[seed_id] = seed_count - 1
    inventory["seed_counts"] = seeds
    data["inventory"] = inventory

    var garden: Dictionary = data.get("garden", {})
    var plots: Dictionary = garden.get("plots", {})
    plots[plot_id] = {"crop_id": crop_id, "water_count": 0}
    garden["plots"] = plots
    data["garden"] = garden
    save_game()
    return true

func water_garden_plot(plot_id: String) -> bool:
    var state := get_garden_plot_state(plot_id)
    var crop_id := str(state.get("crop_id", ""))
    var definition := get_plant_definition(crop_id)
    if definition.is_empty():
        return false

    var water_count := int(state.get("water_count", 0))
    var required_waterings: int = maxi(1, int(definition.get("waterings_to_harvest", 2)))
    if water_count >= required_waterings:
        return false

    state["water_count"] = water_count + 1
    var garden: Dictionary = data.get("garden", {})
    var plots: Dictionary = garden.get("plots", {})
    plots[plot_id] = state
    garden["plots"] = plots
    data["garden"] = garden
    save_game()
    return true

func harvest_garden_plot(plot_id: String) -> int:
    var state := get_garden_plot_state(plot_id)
    var crop_id := str(state.get("crop_id", ""))
    var definition := get_plant_definition(crop_id)
    if definition.is_empty():
        return 0

    var required_waterings: int = maxi(1, int(definition.get("waterings_to_harvest", 2)))
    if int(state.get("water_count", 0)) < required_waterings:
        return 0

    var produce_id := str(definition.get("produce_id", crop_id))
    var amount: int = maxi(1, int(definition.get("produce_yield", 1)))
    var inventory: Dictionary = data.get("inventory", {})
    var produce: Dictionary = inventory.get("produce", {})
    produce[produce_id] = int(produce.get(produce_id, 0)) + amount
    inventory["produce"] = produce
    data["inventory"] = inventory

    var garden: Dictionary = data.get("garden", {})
    var plots: Dictionary = garden.get("plots", {})
    plots[plot_id] = {"crop_id": "", "water_count": 0}
    garden["plots"] = plots
    data["garden"] = garden
    var wallet: Dictionary = data.get("wallet", {})
    var coin_reward: int = amount * 2
    wallet["coin"] = int(wallet.get("coin", 0)) + coin_reward
    data["wallet"] = wallet
    save_game()
    wallet_changed.emit(get_coin(), get_diamond())
    record_game_event("crop_harvested", produce_id, amount)
    return amount

func get_recipe_definition(recipe_id: String) -> Dictionary:
    var definition: Dictionary = _recipe_definitions.get(recipe_id, {})
    return definition.duplicate(true)

func get_recipe_craftable_count(recipe_id: String) -> int:
    var recipe := get_recipe_definition(recipe_id)
    var ingredients: Dictionary = recipe.get("ingredients", {})
    if ingredients.is_empty():
        return 0

    var produce := get_produce_counts()
    var craftable := 2147483647
    for item_id in ingredients:
        var needed: int = maxi(1, int(ingredients[item_id]))
        var available := int(produce.get(item_id, 0))
        craftable = min(craftable, floori(float(available) / float(needed)))
    if craftable == 2147483647:
        return 0
    return max(0, craftable)

func craft_item(recipe_id: String) -> bool:
    var recipe := get_recipe_definition(recipe_id)
    if recipe.is_empty() or get_recipe_craftable_count(recipe_id) < 1:
        return false

    var ingredients: Dictionary = recipe.get("ingredients", {})
    var inventory: Dictionary = data.get("inventory", {})
    var produce: Dictionary = inventory.get("produce", {})
    for item_id in ingredients:
        produce[item_id] = int(produce.get(item_id, 0)) - max(1, int(ingredients[item_id]))

    var output_id := str(recipe.get("output_id", ""))
    var output_quantity: int = maxi(1, int(recipe.get("output_quantity", 1)))
    if output_id.is_empty():
        return false

    var crafted: Dictionary = inventory.get("crafted", {})
    crafted[output_id] = int(crafted.get(output_id, 0)) + output_quantity
    inventory["produce"] = produce
    inventory["crafted"] = crafted
    data["inventory"] = inventory
    save_game()
    record_game_event("item_crafted", recipe_id, 1)
    return true



func get_quest_definition(quest_id: String) -> Dictionary:
    var definition: Dictionary = _quest_definitions.get(quest_id, {})
    return definition.duplicate(true)

func get_quest_status(quest_id: String) -> String:
    if not _quest_definitions.has(quest_id):
        return "unavailable"
    var quest_data: Dictionary = data.get("quest_data", {})
    var states: Dictionary = quest_data.get("states", {})
    var state: Dictionary = states.get(quest_id, {})
    return str(state.get("status", "available"))

func start_quest(quest_id: String) -> bool:
    if not _quest_definitions.has(quest_id) or get_quest_status(quest_id) != "available":
        return false
    var quest_data: Dictionary = data.get("quest_data", {})
    var states: Dictionary = quest_data.get("states", {})
    states[quest_id] = {"status": "active", "progress": 0}
    quest_data["states"] = states
    data["quest_data"] = quest_data
    save_game()
    var definition := get_quest_definition(quest_id)
    activity_notification.emit("Quest started: " + str(definition.get("name", quest_id)))
    return true

func get_quest_records() -> Array:
    var records: Array = []
    var quest_data: Dictionary = data.get("quest_data", {})
    var states: Dictionary = quest_data.get("states", {})
    for quest_id in _quest_definitions:
        var definition: Dictionary = _quest_definitions[quest_id].duplicate(true)
        var state: Dictionary = states.get(quest_id, {})
        definition["status"] = str(state.get("status", "available"))
        definition["progress"] = max(0, int(state.get("progress", 0)))
        definition["target_count"] = max(1, int(definition.get("target_count", 1)))
        records.append(definition)
    return records

func get_achievement_records() -> Array:
    var records: Array = []
    var achievement_data: Dictionary = data.get("achievement_data", {})
    var unlocked: Array = achievement_data.get("unlocked", [])
    var progress: Dictionary = achievement_data.get("progress", {})
    for achievement_id in _achievement_definitions:
        var definition: Dictionary = _achievement_definitions[achievement_id].duplicate(true)
        definition["unlocked"] = unlocked.has(achievement_id)
        definition["progress"] = max(0, int(progress.get(achievement_id, 0)))
        definition["target_count"] = max(1, int(definition.get("target_count", 1)))
        records.append(definition)
    return records

func record_game_event(event_id: String, target_id: String = "", amount: int = 1) -> void:
    if event_id.is_empty() or amount <= 0:
        return

    var changed := false
    var currency_changed := false
    var quest_data: Dictionary = data.get("quest_data", {})
    var quest_states: Dictionary = quest_data.get("states", {})

    for quest_id in _quest_definitions:
        var definition: Dictionary = _quest_definitions[quest_id]
        if str(definition.get("event", "")) != event_id:
            continue
        var required_target := str(definition.get("target_id", ""))
        if not required_target.is_empty() and required_target != target_id:
            continue

        var state: Dictionary = quest_states.get(quest_id, {})
        if str(state.get("status", "available")) != "active":
            continue

        var target_count: int = maxi(1, int(definition.get("target_count", 1)))
        var progress: int = mini(target_count, int(state.get("progress", 0)) + amount)
        state["progress"] = progress

        if progress >= target_count:
            state["status"] = "completed"
            var reward: Dictionary = definition.get("reward", {})
            var currency := str(reward.get("currency", ""))
            var reward_amount: int = maxi(0, int(reward.get("amount", 0)))
            if reward_amount > 0 and (currency == "coin" or currency == "diamond"):
                var wallet: Dictionary = data.get("wallet", {})
                wallet[currency] = int(wallet.get(currency, 0)) + reward_amount
                data["wallet"] = wallet
                currency_changed = true
                activity_notification.emit(
                    "Quest complete: %s! +%d %s" % [
                        str(definition.get("name", quest_id)),
                        reward_amount,
                        currency.capitalize()
                    ]
                )
            else:
                activity_notification.emit("Quest complete: " + str(definition.get("name", quest_id)) + "!")
        else:
            activity_notification.emit(
                "%s: %d/%d" % [
                    str(definition.get("name", quest_id)),
                    progress,
                    target_count
                ]
            )
        quest_states[quest_id] = state
        changed = true

    quest_data["states"] = quest_states
    data["quest_data"] = quest_data

    var achievement_data: Dictionary = data.get("achievement_data", {})
    var unlocked: Array = achievement_data.get("unlocked", [])
    var achievement_progress: Dictionary = achievement_data.get("progress", {})

    for achievement_id in _achievement_definitions:
        if unlocked.has(achievement_id):
            continue
        var achievement_definition: Dictionary = _achievement_definitions[achievement_id]
        if str(achievement_definition.get("event", "")) != event_id:
            continue
        var achievement_target := str(achievement_definition.get("target_id", ""))
        if not achievement_target.is_empty() and achievement_target != target_id:
            continue

        var achievement_target_count: int = maxi(1, int(achievement_definition.get("target_count", 1)))
        var achievement_value: int = mini(
            achievement_target_count,
            int(achievement_progress.get(achievement_id, 0)) + amount
        )
        achievement_progress[achievement_id] = achievement_value
        changed = true
        if achievement_value >= achievement_target_count:
            unlocked.append(achievement_id)
            activity_notification.emit(
                "Achievement unlocked: " + str(achievement_definition.get("name", achievement_id)) + "!"
            )

    achievement_data["unlocked"] = unlocked
    achievement_data["progress"] = achievement_progress
    data["achievement_data"] = achievement_data

    if changed:
        save_game()
    if currency_changed:
        wallet_changed.emit(get_coin(), get_diamond())

func get_item_definition(item_id: String) -> Dictionary:
    var definition: Dictionary = _item_definitions.get(item_id, {})
    return definition.duplicate(true)

func get_store_items(category_filter: String = "All") -> Array:
    var results: Array = []
    for item in _store_items:
        if category_filter != "All" and str(item.get("category", "")) != category_filter:
            continue
        results.append(item.duplicate(true))
    return results

func get_store_item(item_id: String) -> Dictionary:
    for item in _store_items:
        if str(item.get("id", "")) == item_id:
            return item.duplicate(true)
    return {}

func get_store_categories() -> Array:
    var categories: Array = ["All"]
    for item in _store_items:
        var category := str(item.get("category", ""))
        if not category.is_empty() and not categories.has(category):
            categories.append(category)
    return categories

func get_inventory_categories() -> Array:
    return ["All", "Wardrobe", "Furniture", "Tools", "Seeds", "Produce", "Crafted", "Supplies", "Animals"]

func _get_inventory_item_count(item_id: String, count_source: String) -> int:
    var inventory: Dictionary = data.get("inventory", {})
    match count_source:
        "wardrobe", "furniture", "tools":
            var owned: Array = inventory.get(count_source, [])
            return 1 if owned.has(item_id) else 0
        "seed_counts", "produce", "crafted":
            var counts: Dictionary = inventory.get(count_source, {})
            return max(0, int(counts.get(item_id, 0)))
        "supplies":
            var supplies: Dictionary = data.get("supplies", {})
            return max(0, int(supplies.get(item_id, 0)))
        _:
            return 0

func is_inventory_item_owned(item_id: String) -> bool:
    var definition := get_item_definition(item_id)
    if definition.is_empty():
        return false
    var source := str(definition.get("count_source", ""))
    return _get_inventory_item_count(item_id, source) > 0 and not bool(definition.get("stackable", false))

func get_inventory_items(category_filter: String = "All") -> Array:
    var results: Array = []
    for item_id in _item_definitions:
        var definition: Dictionary = _item_definitions[item_id]
        var category := str(definition.get("category", ""))
        if category_filter != "All" and category != category_filter:
            continue
        var quantity := _get_inventory_item_count(
            str(item_id),
            str(definition.get("count_source", ""))
        )
        if quantity <= 0:
            continue
        var item_view := definition.duplicate(true)
        item_view["quantity"] = quantity
        results.append(item_view)

    if category_filter == "All" or category_filter == "Animals":
        for companion in get_companions():
            var companion_species_id := str(companion.get("species_id", ""))
            var companion_definition := get_animal_definition(companion_species_id)
            var companion_view: Dictionary = {
                "id": str(companion.get("id", "")),
                "name": str(companion.get("name", "Companion")),
                "category": "Animals",
                "description": str(companion_definition.get("name", companion_species_id.capitalize())) + " companion",
                "color": "#9AC6A0",
                "tier": str(companion_definition.get("tier", "common")),
                "quantity": 1
            }
            results.append(companion_view)
        for species_id in get_discovered_animals():
            var wildlife_definition := get_animal_definition(str(species_id))
            var wildlife_view: Dictionary = {
                "id": "wildlife_" + str(species_id),
                "name": str(wildlife_definition.get("name", str(species_id).capitalize())),
                "category": "Animals",
                "description": "Wildlife discovered on the island.",
                "color": "#83B6A0",
                "tier": str(wildlife_definition.get("tier", "common")),
                "quantity": 1
            }
            results.append(wildlife_view)
    return results

func can_afford_store_item(item_id: String) -> bool:
    var item := get_store_item(item_id)
    if item.is_empty():
        return false
    var currency := str(item.get("currency", ""))
    var price := int(item.get("price", -1))
    if price < 0 or (currency != "coin" and currency != "diamond"):
        return false
    if currency == "coin":
        return get_coin() >= price
    return get_diamond() >= price

func purchase_store_item(item_id: String) -> bool:
    var store_item := get_store_item(item_id)
    if store_item.is_empty():
        return false

    var target_item_id := str(store_item.get("item_id", ""))
    var definition := get_item_definition(target_item_id)
    if target_item_id.is_empty() or definition.is_empty():
        return false

    var count_source := str(definition.get("count_source", ""))
    var stackable := bool(store_item.get("stackable", definition.get("stackable", false)))
    var quantity: int = maxi(1, int(store_item.get("quantity", 1)))
    if not stackable and _get_inventory_item_count(target_item_id, count_source) > 0:
        return false

    var currency := str(store_item.get("currency", ""))
    var price := int(store_item.get("price", -1))
    if price < 0 or (currency != "coin" and currency != "diamond"):
        return false
    if not can_afford_store_item(item_id):
        return false

    var inventory: Dictionary = data.get("inventory", {})
    match count_source:
        "wardrobe", "furniture", "tools":
            var owned: Array = inventory.get(count_source, [])
            if owned.has(target_item_id):
                return false
            owned.append(target_item_id)
            inventory[count_source] = owned
        "seed_counts":
            var seed_counts: Dictionary = inventory.get("seed_counts", {})
            seed_counts[target_item_id] = int(seed_counts.get(target_item_id, 0)) + quantity
            inventory["seed_counts"] = seed_counts
        "supplies":
            var supplies: Dictionary = data.get("supplies", {})
            supplies[target_item_id] = int(supplies.get(target_item_id, 0)) + quantity
            data["supplies"] = supplies
        _:
            return false

    var wallet: Dictionary = data.get("wallet", {})
    wallet[currency] = int(wallet.get(currency, 0)) - price
    data["wallet"] = wallet
    data["inventory"] = inventory
    save_game()
    wallet_changed.emit(get_coin(), get_diamond())
    return true

func start_new_game() -> void:
    var saved_settings: Dictionary = DEFAULT_DATA["settings"].duplicate(true)
    var current_settings: Variant = data.get("settings", {})
    if current_settings is Dictionary:
        saved_settings = current_settings.duplicate(true)

    data = DEFAULT_DATA.duplicate(true)
    data["settings"] = saved_settings
    data["game_started"] = true
    save_game()
    wallet_changed.emit(get_coin(), get_diamond())

func save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("Little World could not write its local save file.")
        return
    file.store_string(JSON.stringify(data, "\t"))
    has_existing_save = bool(data.get("game_started", false))

func get_coin() -> int:
    var wallet: Dictionary = data.get("wallet", {})
    return int(wallet.get("coin", 0))

func get_diamond() -> int:
    var wallet: Dictionary = data.get("wallet", {})
    return int(wallet.get("diamond", 0))

func get_master_volume() -> float:
    var settings: Dictionary = data.get("settings", {})
    return clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0)

func set_master_volume(value: float) -> void:
    var settings: Dictionary = data.get("settings", {})
    settings["master_volume"] = clampf(value, 0.0, 1.0)
    data["settings"] = settings

func add_currency(currency_id: StringName, amount: int) -> bool:
    if amount <= 0:
        return false

    var key := String(currency_id)
    if key != "coin" and key != "diamond":
        return false

    var wallet: Dictionary = data.get("wallet", {})
    wallet[key] = int(wallet.get(key, 0)) + amount
    data["wallet"] = wallet
    save_game()
    wallet_changed.emit(get_coin(), get_diamond())
    return true

func spend_currency(currency_id: StringName, amount: int) -> bool:
    if amount <= 0:
        return false

    var key := String(currency_id)
    if key != "coin" and key != "diamond":
        return false

    var wallet: Dictionary = data.get("wallet", {})
    var balance := int(wallet.get(key, 0))
    if balance < amount:
        return false

    wallet[key] = balance - amount
    data["wallet"] = wallet
    save_game()
    wallet_changed.emit(get_coin(), get_diamond())
    return true

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        save_game()
