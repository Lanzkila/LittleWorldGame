extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const CITY_HUD_SCENE: PackedScene = preload("res://scenes/ui/city_hud.tscn")
const CITY_CHUNK_STREAMER_SCRIPT: Script = preload("res://scripts/world/city/city_chunk_streamer.gd")
const CITY_DATA_PATH: String = "res://data/world/sandakan_city.json"

var _map_data: Dictionary = {}
var _player: CharacterBody3D
var _save_timer: float = 0.0


func _ready() -> void:
    _create_environment()
    _create_ground()

    if not _load_city_data():
        return

    var player := PLAYER_SCENE.instantiate() as CharacterBody3D
    if player == null:
        push_error("The player scene could not be instantiated as CharacterBody3D.")
        return
    player.set("enforce_island_boundary", false)
    player.position = _load_saved_city_position()
    player.name = "Player"
    var save_manager := get_node_or_null("/root/SaveManager")
    if save_manager != null and player.has_method("apply_character_appearance"):
        var save_data: Variant = save_manager.get("data")
        if save_data is Dictionary:
            var appearance_value: Variant = save_data.get("character", {})
            if appearance_value is Dictionary:
                player.call("apply_character_appearance", appearance_value)
    _player = player
    add_child(player)

    var streamer := Node3D.new()
    streamer.name = "CityChunkStreamer"
    streamer.set_script(CITY_CHUNK_STREAMER_SCRIPT)
    add_child(streamer)
    if not streamer.call("configure", _map_data, player):
        streamer.queue_free()
        push_error("Sandakan map chunks could not be configured.")
        return

    var hud := CITY_HUD_SCENE.instantiate()
    if hud == null:
        push_error("The city HUD scene could not be instantiated.")
        return
    add_child(hud)

    var stats: Dictionary = _map_data.get("stats", {})
    print(
        "SANDAKAN_CITY_PASS chunks=%d roads=%d buildings=%d pois=%d"
        % [
            int(stats.get("chunks", 0)),
            int(stats.get("road_segments", 0)),
            int(stats.get("buildings", 0)),
            int(stats.get("points_of_interest", 0))
        ]
    )


func _load_city_data() -> bool:
    if not FileAccess.file_exists(CITY_DATA_PATH):
        push_error(
            "Sandakan OSM data is missing. Run scripts/assets/fetch_sandakan_osm.sh before importing or exporting."
        )
        return false

    var file := FileAccess.open(CITY_DATA_PATH, FileAccess.READ)
    if file == null:
        push_error("Unable to open Sandakan map data.")
        return false

    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if not parsed is Dictionary:
        push_error("Sandakan map data is not a valid JSON object.")
        return false

    var candidate: Dictionary = parsed
    if int(candidate.get("schema", 0)) != 1:
        push_error("Unsupported Sandakan map schema.")
        return false
    if str(candidate.get("source", "")) != "OpenStreetMap":
        push_error("Sandakan map does not declare OpenStreetMap as its source.")
        return false

    var chunks: Variant = candidate.get("chunks", {})
    if not chunks is Dictionary or chunks.is_empty():
        push_error("Sandakan map contains no city chunks.")
        return false

    _map_data = candidate
    return true


func _find_spawn_position() -> Vector3:
    var nearest_distance := INF
    var nearest_position := Vector2.ZERO

    var chunks: Dictionary = _map_data.get("chunks", {})
    for chunk_value in chunks.values():
        if not chunk_value is Dictionary:
            continue
        var roads: Variant = chunk_value.get("roads", [])
        if not roads is Array:
            continue
        for road_value in roads:
            if not road_value is Dictionary:
                continue
            var points: Variant = road_value.get("points", [])
            if not points is Array or points.size() != 2:
                continue
            var first := Vector2(float(points[0][0]), float(points[0][1]))
            var second := Vector2(float(points[1][0]), float(points[1][1]))
            var midpoint := (first + second) * 0.5
            var distance := midpoint.length_squared()
            if distance < nearest_distance:
                nearest_distance = distance
                var direction := (second - first).normalized()
                var side := Vector2(-direction.y, direction.x)
                nearest_position = midpoint + side * clampf(float(road_value.get("width", 5.0)) * 0.32, 1.0, 3.0)

    return Vector3(nearest_position.x, 0.08, nearest_position.y)


func _create_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "CityGround"
    add_child(ground)

    var ground_mesh := MeshInstance3D.new()
    ground_mesh.name = "GroundVisual"
    var plane := PlaneMesh.new()
    plane.size = Vector2(6000.0, 6000.0)
    ground_mesh.mesh = plane
    var ground_material := StandardMaterial3D.new()
    ground_material.albedo_color = Color(0.36, 0.37, 0.34)
    ground_material.roughness = 1.0
    ground_mesh.material_override = ground_material
    ground_mesh.position.y = -0.12
    ground.add_child(ground_mesh)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(6000.0, 0.24, 6000.0)
    collision.shape = shape
    collision.position.y = -0.12
    ground.add_child(collision)


func _create_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY

    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.18, 0.39, 0.58)
    sky_material.sky_horizon_color = Color(0.72, 0.78, 0.78)
    sky_material.ground_bottom_color = Color(0.25, 0.29, 0.27)
    sky_material.ground_horizon_color = Color(0.54, 0.58, 0.55)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_color = Color(0.82, 0.88, 0.92)
    environment.ambient_light_energy = 0.85
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.65, 0.73, 0.76)
    environment.fog_density = 0.00035
    world_environment.environment = environment
    add_child(world_environment)

    var sun := DirectionalLight3D.new()
    sun.name = "Sun"
    sun.rotation_degrees = Vector3(-48.0, -30.0, 0.0)
    sun.light_color = Color(1.0, 0.91, 0.78)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 140.0
    add_child(sun)


func _process(delta: float) -> void:
    _save_timer += delta
    if _save_timer >= 8.0:
        _save_timer = 0.0
        _save_city_progress()


func _exit_tree() -> void:
    _save_city_progress()


func _load_saved_city_position() -> Vector3:
    var save_manager := get_node_or_null("/root/SaveManager")
    if save_manager != null:
        var save_data: Variant = save_manager.get("data")
        if save_data is Dictionary:
            var world_value: Variant = save_data.get("world", {})
            if world_value is Dictionary:
                var saved_value: Variant = world_value.get("last_city_position", [])
                if saved_value is Array and saved_value.size() == 3:
                    var candidate := Vector3(
                        float(saved_value[0]),
                        float(saved_value[1]),
                        float(saved_value[2])
                    )
                    if (
                        is_finite(candidate.x)
                        and is_finite(candidate.y)
                        and is_finite(candidate.z)
                        and absf(candidate.x) <= 4000.0
                        and absf(candidate.z) <= 4000.0
                    ):
                        return candidate
    return _find_spawn_position()

func _save_city_progress() -> void:
    if not is_instance_valid(_player):
        return

    var save_manager := get_node_or_null("/root/SaveManager")
    if save_manager == null:
        return
    var save_value: Variant = save_manager.get("data")
    if not save_value is Dictionary:
        return

    var save_data: Dictionary = save_value
    var world_value: Variant = save_data.get("world", {})
    var world_data: Dictionary = world_value if world_value is Dictionary else {}
    var position := _player.global_position
    world_data["last_city_position"] = [
        snappedf(position.x, 0.01),
        snappedf(position.y, 0.01),
        snappedf(position.z, 0.01)
    ]
    world_data["active_region"] = "sandakan_core"
    save_data["world"] = world_data
    save_manager.set("data", save_data)
    save_manager.call("save_game")
