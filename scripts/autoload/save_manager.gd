extends Node

signal wallet_changed(coin: int, diamond: int)

const SAVE_PATH: String = "user://little_world_save.json"
const PLANTS_CATALOG_PATH: String = "res://data/catalogs/plants.json"
const RECIPES_CATALOG_PATH: String = "res://data/catalogs/recipes.json"
const DEFAULT_DATA: Dictionary = {
    "schema_version": 4,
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
var _plant_definitions: Dictionary = {}
var _recipe_definitions: Dictionary = {}

func _ready() -> void:
    _load_catalogs()
    data = DEFAULT_DATA.duplicate(true)
    load_game()

func _load_catalogs() -> void:
    _plant_definitions.clear()
    _recipe_definitions.clear()

    var plants_catalog := _read_json_catalog(PLANTS_CATALOG_PATH)
    var plants: Variant = plants_catalog.get("plants", [])
    if plants is Array:
        for value in plants:
            if value is Dictionary:
                var plant_id := str(value.get("id", ""))
                if not plant_id.is_empty():
                    _plant_definitions[plant_id] = value.duplicate(true)

    var recipes_catalog := _read_json_catalog(RECIPES_CATALOG_PATH)
    var recipes: Variant = recipes_catalog.get("recipes", [])
    if recipes is Array:
        for value in recipes:
            if value is Dictionary:
                var recipe_id := str(value.get("id", ""))
                if not recipe_id.is_empty():
                    _recipe_definitions[recipe_id] = value.duplicate(true)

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
        save_game()
        return

    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        push_warning("Little World save could not be opened. Using default data.")
        return

    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary:
        data = parsed
    else:
        push_warning("Little World save is invalid. Using default data.")
        data = DEFAULT_DATA.duplicate(true)

    var previous_schema := int(data.get("schema_version", 0))
    _ensure_required_sections()
    if previous_schema < 4:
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
    for key in ["wardrobe", "animals", "seeds", "furniture"]:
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
    data["schema_version"] = 4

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

    var next_id := max(1, int(animal_data.get("next_companion_id", 1)))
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
    save_game()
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
    var required_waterings := max(1, int(definition.get("waterings_to_harvest", 2)))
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

    var required_waterings := max(1, int(definition.get("waterings_to_harvest", 2)))
    if int(state.get("water_count", 0)) < required_waterings:
        return 0

    var produce_id := str(definition.get("produce_id", crop_id))
    var amount := max(1, int(definition.get("produce_yield", 1)))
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
    save_game()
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
        var needed := max(1, int(ingredients[item_id]))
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
    var output_quantity := max(1, int(recipe.get("output_quantity", 1)))
    if output_id.is_empty():
        return false

    var crafted: Dictionary = inventory.get("crafted", {})
    crafted[output_id] = int(crafted.get(output_id, 0)) + output_quantity
    inventory["produce"] = produce
    inventory["crafted"] = crafted
    data["inventory"] = inventory
    save_game()
    return true

func save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("Little World could not write its local save file.")
        return
    file.store_string(JSON.stringify(data, "\t"))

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
