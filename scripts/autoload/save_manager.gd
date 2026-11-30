extends Node

signal wallet_changed(coin: int, diamond: int)

const SAVE_PATH: String = "user://little_world_save.json"
const DEFAULT_DATA: Dictionary = {
    "schema_version": 3,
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
        "seeds": ["carrot_seed"],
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

func _ready() -> void:
    data = DEFAULT_DATA.duplicate(true)
    load_game()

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

    _ensure_required_sections()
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
    data["schema_version"] = 3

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
