extends Node

signal wallet_changed(coin: int, diamond: int)

const SAVE_PATH: String = "user://little_world_save.json"
const DEFAULT_DATA: Dictionary = {
    "schema_version": 1,
    "profile": {"display_name": "Island Friend"},
    "wallet": {"coin": 250, "diamond": 10},
    "inventory": {
        "wardrobe": ["starter_field_outfit"],
        "animals": [],
        "seeds": ["carrot_seed"],
        "furniture": []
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
