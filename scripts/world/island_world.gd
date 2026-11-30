extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/hud.tscn")
const INTERACTABLE_SCRIPT: Script = preload("res://scripts/world/interactable.gd")
const GARDEN_PLOT_SCRIPT: Script = preload("res://scripts/world/garden_plot.gd")
const NPC_AGENT_SCRIPT: Script = preload("res://scripts/world/npc_agent.gd")
const ANIMAL_SCENE: PackedScene = preload("res://scenes/animals/animal.tscn")
const ISLAND_02_PREVIEW_SCENE: PackedScene = preload("res://scenes/world/island_02_preview.tscn")
const ISLAND_RADIUS: float = 32.0

func _ready() -> void:
    _create_environment()
    _create_water()
    _create_island_ground()
    _create_scenery()
    _create_path_to_home()
    _create_starter_garden()
    _spawn_npcs()
    _add_locked_island_preview()

    var player := PLAYER_SCENE.instantiate() as CharacterBody3D
    if player == null:
        push_error("The player scene could not be instantiated as CharacterBody3D.")
        return
    player.position = Vector3(0.0, 0.05, 4.0)
    add_child(player)
    _spawn_animals(player)

    var hud := HUD_SCENE.instantiate()
    add_child(hud)
    if hud.has_method("set_player"):
        hud.set_player(player)


func _spawn_npcs() -> void:
    _spawn_npc(
        "mira",
        "Mira",
        "Hello, neighbour! I look after the island garden. Would you help me grow a little harvest?",
        ["mira_first_harvest", "mira_veggie_basket"],
        Vector3(15.0, 0.05, -2.0),
        Color(0.28, 0.62, 0.55),
        Color(0.30, 0.19, 0.12),
        Color(0.88, 0.67, 0.52)
    )
    _spawn_npc(
        "kai",
        "Kai",
        "Hi there! I love exploring the island and learning about its wildlife. Want to join me?",
        ["kai_wildlife_walk", "kai_new_friend"],
        Vector3(2.0, 0.05, -13.0),
        Color(0.34, 0.48, 0.78),
        Color(0.16, 0.13, 0.11),
        Color(0.70, 0.48, 0.34)
    )

func _spawn_npc(
    npc_id: String,
    npc_name: String,
    npc_greeting: String,
    quest_list: Array,
    spawn_position: Vector3,
    shirt: Color,
    hair: Color,
    skin: Color
) -> void:
    var npc := Area3D.new()
    npc.set_script(NPC_AGENT_SCRIPT)
    npc.set("npc_id", npc_id)
    npc.set("display_name", npc_name)
    npc.set("greeting", npc_greeting)
    npc.set("quest_ids", quest_list)
    npc.set("shirt_color", shirt)
    npc.set("hair_color", hair)
    npc.set("skin_color", skin)
    npc.position = spawn_position
    add_child(npc)

func _spawn_animals(player: Node3D) -> void:
    var saved_companions: Array = SaveManager.get_companions()
    for index in saved_companions.size():
        var record: Dictionary = saved_companions[index]
        var species_id := str(record.get("species_id", "cat"))
        var pet_position := player.global_position + Vector3(1.4 + float(index) * 0.45, 0.0, 1.6 + float(index) * 0.4)
        _spawn_animal(
            species_id,
            str(record.get("name", species_id.capitalize())),
            "companion",
            pet_position,
            player,
            true,
            record
        )

    var adoptable_animals: Array[Dictionary] = [
        {"id": "cat", "name": "Milo", "position": Vector3(-4.0, 0.05, 1.5), "radius": 3.0},
        {"id": "dog", "name": "Buddy", "position": Vector3(5.0, 0.05, -10.0), "radius": 3.5},
        {"id": "rabbit", "name": "Clover", "position": Vector3(14.0, 0.05, 8.0), "radius": 3.0}
    ]
    for animal_data in adoptable_animals:
        var animal_id := str(animal_data["id"])
        if SaveManager.has_companion_species(animal_id):
            continue
        _spawn_animal(
            animal_id,
            str(animal_data["name"]),
            "companion",
            animal_data["position"],
            player,
            true
        )

    _spawn_animal("chicken", "Pip the Chicken", "farm", Vector3(10.0, 0.05, -9.0), player, false, {}, 2.0)
    _spawn_animal("deer", "Forest Deer", "wildlife", Vector3(-16.0, 0.05, -12.0), player, false, {}, 4.5)
    _spawn_animal("fox", "Red Fox", "wildlife", Vector3(-18.0, 0.05, 12.0), player, false, {}, 4.0)
    _spawn_animal("squirrel", "Squirrel", "wildlife", Vector3(17.0, 0.05, 13.0), player, false, {}, 3.0)
    _spawn_animal("butterfly", "Butterfly", "wildlife", Vector3(6.0, 0.70, 18.0), player, false, {}, 3.5, 1.0)

func _spawn_animal(
    animal_id: String,
    animal_name: String,
    animal_role: String,
    spawn_position: Vector3,
    player: Node3D,
    adoptable: bool,
    saved_record: Dictionary = {},
    habitat_radius: float = 3.5,
    animal_speed: float = 1.25
) -> void:
    var animal := ANIMAL_SCENE.instantiate() as Area3D
    if animal == null:
        push_error("An animal scene could not be instantiated.")
        return

    animal.set("species_id", animal_id)
    animal.set("display_name", animal_name)
    animal.set("role", animal_role)
    animal.set("can_adopt", adoptable)
    animal.set("owner_player", player)
    animal.set("wander_radius", habitat_radius)
    animal.set("move_speed", animal_speed)
    animal.position = spawn_position

    if not saved_record.is_empty():
        animal.call("setup_companion", player, saved_record)

    add_child(animal)

func _add_locked_island_preview() -> void:
    var preview := ISLAND_02_PREVIEW_SCENE.instantiate()
    add_child(preview)

func _create_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.52, 0.78, 0.96)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.88, 0.93, 1.0)
    environment.ambient_light_energy = 0.8
    world_environment.environment = environment
    add_child(world_environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
    sun.light_energy = 1.1
    sun.shadow_enabled = true
    add_child(sun)

func _create_water() -> void:
    var water := MeshInstance3D.new()
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(180.0, 180.0)
    water.mesh = water_mesh
    water.position.y = -0.25
    water.material_override = _make_material(Color(0.12, 0.48, 0.68), 0.28)
    add_child(water)

func _create_island_ground() -> void:
    var ground_body := StaticBody3D.new()
    ground_body.position.y = -0.6
    add_child(ground_body)

    var sand_mesh_instance := MeshInstance3D.new()
    var sand_mesh := CylinderMesh.new()
    sand_mesh.top_radius = ISLAND_RADIUS
    sand_mesh.bottom_radius = ISLAND_RADIUS
    sand_mesh.height = 1.2
    sand_mesh.radial_segments = 64
    sand_mesh_instance.mesh = sand_mesh
    sand_mesh_instance.material_override = _make_material(Color(0.82, 0.72, 0.52), 0.98)
    ground_body.add_child(sand_mesh_instance)

    var grass_mesh_instance := MeshInstance3D.new()
    var grass_mesh := CylinderMesh.new()
    grass_mesh.top_radius = ISLAND_RADIUS - 3.5
    grass_mesh.bottom_radius = ISLAND_RADIUS - 3.5
    grass_mesh.height = 0.08
    grass_mesh.radial_segments = 64
    grass_mesh_instance.mesh = grass_mesh
    grass_mesh_instance.position.y = 0.56
    grass_mesh_instance.material_override = _make_material(Color(0.32, 0.58, 0.30), 0.95)
    ground_body.add_child(grass_mesh_instance)

    var collision := CollisionShape3D.new()
    var cylinder_shape := CylinderShape3D.new()
    cylinder_shape.radius = ISLAND_RADIUS
    cylinder_shape.height = 1.2
    collision.shape = cylinder_shape
    ground_body.add_child(collision)

func _create_scenery() -> void:
    var tree_positions: Array[Vector2] = [
        Vector2(-19.0, -12.0),
        Vector2(-14.0, -18.0),
        Vector2(-7.0, -20.0),
        Vector2(4.0, -19.0),
        Vector2(14.0, -17.0),
        Vector2(20.0, -8.0),
        Vector2(-22.0, 1.0),
        Vector2(-18.0, 14.0),
        Vector2(-10.0, 20.0),
        Vector2(2.0, 21.0),
        Vector2(15.0, 16.0),
        Vector2(22.0, 8.0),
        Vector2(11.0, 4.0),
        Vector2(-14.0, 4.0)
    ]

    for index in tree_positions.size():
        var point: Vector2 = tree_positions[index]
        var scale_factor := 0.85 + float(index % 4) * 0.12
        _create_tree(Vector3(point.x, 0.0, point.y), scale_factor)

    var rock_positions: Array[Vector2] = [
        Vector2(-24.0, -5.0),
        Vector2(-20.0, 20.0),
        Vector2(24.0, 15.0),
        Vector2(25.0, -13.0),
        Vector2(7.0, -25.0),
        Vector2(-5.0, 25.0)
    ]
    for point in rock_positions:
        _create_rock(Vector3(point.x, 0.0, point.y))

    _create_small_cabin()
    _create_interactive_sign(
        Vector3(2.4, 0.0, 2.4),
        "Welcome Board",
        "Welcome to Little World!\n\nExplore the island, visit the village and discover friendly animals.\n\nTake your time and enjoy the journey."
    )
    _create_interactive_sign(
        Vector3(11.0, 0.0, -3.0),
        "Garden Guide",
        "This is your starter garden.\n\nChoose a seed in Pause → Garden & Inventory, then interact with an empty plot to plant it. Water a crop twice and harvest it when it is ready."
    )

func _create_interactive_sign(origin: Vector3, title: String, details: String) -> void:
    var sign_area := Area3D.new()
    sign_area.position = origin
    sign_area.collision_layer = 1
    sign_area.collision_mask = 1
    sign_area.set_script(INTERACTABLE_SCRIPT)
    sign_area.set("display_name", title)
    sign_area.set("interaction_description", details)
    add_child(sign_area)

    var interaction_shape := CollisionShape3D.new()
    var interaction_sphere := SphereShape3D.new()
    interaction_sphere.radius = 3.0
    interaction_shape.shape = interaction_sphere
    interaction_shape.position = Vector3(0.0, 1.0, 0.0)
    sign_area.add_child(interaction_shape)

    var post := MeshInstance3D.new()
    var post_mesh := CylinderMesh.new()
    post_mesh.top_radius = 0.10
    post_mesh.bottom_radius = 0.14
    post_mesh.height = 1.8
    post_mesh.radial_segments = 8
    post.mesh = post_mesh
    post.position = Vector3(0.0, 0.9, 0.0)
    post.material_override = _make_material(Color(0.38, 0.24, 0.14), 1.0)
    sign_area.add_child(post)

    var board := MeshInstance3D.new()
    var board_mesh := BoxMesh.new()
    board_mesh.size = Vector3(2.0, 1.0, 0.16)
    board.mesh = board_mesh
    board.position = Vector3(0.0, 1.65, 0.0)
    board.material_override = _make_material(Color(0.66, 0.43, 0.24), 1.0)
    sign_area.add_child(board)

func _create_tree(origin: Vector3, scale_factor: float) -> void:
    var tree_body := StaticBody3D.new()
    tree_body.position = origin
    add_child(tree_body)

    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.16 * scale_factor
    trunk_mesh.bottom_radius = 0.28 * scale_factor
    trunk_mesh.height = 2.5 * scale_factor
    trunk_mesh.radial_segments = 8

    var trunk := MeshInstance3D.new()
    trunk.mesh = trunk_mesh
    trunk.position = Vector3(0.0, 1.25 * scale_factor, 0.0)
    trunk.material_override = _make_material(Color(0.40, 0.25, 0.14), 1.0)
    tree_body.add_child(trunk)

    var trunk_collision := CollisionShape3D.new()
    var trunk_shape := CylinderShape3D.new()
    trunk_shape.radius = 0.28 * scale_factor
    trunk_shape.height = 2.5 * scale_factor
    trunk_collision.shape = trunk_shape
    trunk_collision.position = Vector3(0.0, 1.25 * scale_factor, 0.0)
    tree_body.add_child(trunk_collision)

    var canopy_mesh := SphereMesh.new()
    canopy_mesh.radius = 1.25 * scale_factor
    canopy_mesh.height = 2.5 * scale_factor

    var canopy := MeshInstance3D.new()
    canopy.mesh = canopy_mesh
    canopy.position = Vector3(0.0, 2.75 * scale_factor, 0.0)
    canopy.material_override = _make_material(Color(0.17, 0.43, 0.22), 0.95)
    tree_body.add_child(canopy)

    var canopy_top := MeshInstance3D.new()
    var top_mesh := SphereMesh.new()
    top_mesh.radius = 0.82 * scale_factor
    top_mesh.height = 1.64 * scale_factor
    canopy_top.mesh = top_mesh
    canopy_top.position = Vector3(0.0, 3.45 * scale_factor, 0.0)
    canopy_top.material_override = _make_material(Color(0.24, 0.54, 0.25), 0.95)
    tree_body.add_child(canopy_top)

func _create_rock(origin: Vector3) -> void:
    var rock_body := StaticBody3D.new()
    rock_body.position = origin
    add_child(rock_body)

    var rock_mesh := SphereMesh.new()
    rock_mesh.radius = 0.65
    rock_mesh.height = 1.1

    var rock := MeshInstance3D.new()
    rock.mesh = rock_mesh
    rock.position = Vector3(0.0, 0.42, 0.0)
    rock.scale = Vector3(1.2, 0.8, 1.0)
    rock.material_override = _make_material(Color(0.48, 0.51, 0.53), 1.0)
    rock_body.add_child(rock)

    var rock_collision := CollisionShape3D.new()
    var rock_shape := SphereShape3D.new()
    rock_shape.radius = 0.62
    rock_collision.shape = rock_shape
    rock_collision.position = Vector3(0.0, 0.48, 0.0)
    rock_collision.scale = Vector3(1.2, 0.8, 1.0)
    rock_body.add_child(rock_collision)

func _create_small_cabin() -> void:
    var cabin_body := StaticBody3D.new()
    add_child(cabin_body)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(4.0, 2.6, 3.4)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(-8.0, 1.3, -6.0)
    cabin.material_override = _make_material(Color(0.78, 0.67, 0.48), 0.95)
    cabin_body.add_child(cabin)

    var cabin_collision := CollisionShape3D.new()
    var cabin_shape := BoxShape3D.new()
    cabin_shape.size = Vector3(4.0, 2.6, 3.4)
    cabin_collision.shape = cabin_shape
    cabin_collision.position = Vector3(-8.0, 1.3, -6.0)
    cabin_body.add_child(cabin_collision)

    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(4.6, 0.28, 4.0)
    roof.mesh = roof_mesh
    roof.position = Vector3(-8.0, 2.75, -6.0)
    roof.material_override = _make_material(Color(0.48, 0.25, 0.18), 0.95)
    cabin_body.add_child(roof)

func _create_path_to_home() -> void:
    var path_material := _make_material(Color(0.72, 0.61, 0.43), 1.0)
    for index in 9:
        var progress := float(index) / 8.0
        var segment := MeshInstance3D.new()
        var segment_mesh := BoxMesh.new()
        segment_mesh.size = Vector3(1.45, 0.035, 1.35)
        segment.mesh = segment_mesh
        segment.position = Vector3(
            lerpf(0.0, -7.0, progress),
            0.035,
            lerpf(4.0, -4.4, progress)
        )
        segment.rotation.y = -0.62
        segment.material_override = path_material
        add_child(segment)

func _create_starter_garden() -> void:
    var plot_number := 1
    for row in 2:
        for column in 2:
            var plot := Area3D.new()
            plot.set_script(GARDEN_PLOT_SCRIPT)
            plot.set("plot_id", "garden_plot_%02d" % plot_number)
            plot.set("plot_name", "Garden Plot %d" % plot_number)
            plot.position = Vector3(8.0 + float(column) * 3.0, 0.12, -5.0 + float(row) * 2.2)
            add_child(plot)
            plot_number += 1

func _make_material(color: Color, roughness_value: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness_value
    return material
