extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/hud.tscn")
const INTERACTABLE_SCRIPT: Script = preload("res://scripts/world/interactable.gd")
const GARDEN_PLOT_SCRIPT: Script = preload("res://scripts/world/garden_plot.gd")
const NPC_AGENT_SCRIPT: Script = preload("res://scripts/world/npc_agent.gd")
const ANIMAL_SCENE: PackedScene = preload("res://scenes/animals/animal.tscn")
const ISLAND_02_PREVIEW_SCENE: PackedScene = preload("res://scenes/world/island_02_preview.tscn")
const ISLAND_RADIUS: float = 32.0
const NATURE_ASSET_ROOT: String = "res://assets/external/quaternius/stylized_nature/"
const NATURE_TREE_MODELS: Array[String] = ["CommonTree_1", "Birch_1", "CherryBlossom_1"]

var _nature_batch_root: Node3D
var _nature_prototype_root: Node3D
var _nature_batches: Dictionary = {}
var _nature_prototypes: Dictionary = {}

func _ready() -> void:
    _create_environment()
    _create_water()
    _create_island_ground()
    _setup_nature_batching()
    _create_scenery()
    _create_path_to_home()
    _create_starter_garden()
    _flush_nature_batches()
    _spawn_npcs()
    _add_locked_island_preview()

    var player := PLAYER_SCENE.instantiate() as CharacterBody3D
    if player == null:
        push_error("The player scene could not be instantiated as CharacterBody3D.")
        return
    player.position = Vector3(0.0, _terrain_height(0.0, 4.0) + 0.05, 4.0)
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
    spawn_position.y = _terrain_height(spawn_position.x, spawn_position.z) + 0.05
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
    spawn_position.y = _terrain_height(spawn_position.x, spawn_position.z) + (0.72 if animal_id == "butterfly" else 0.05)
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
    environment.background_mode = Environment.BG_SKY

    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.24, 0.58, 0.82)
    sky_material.sky_horizon_color = Color(0.96, 0.83, 0.66)
    sky_material.ground_bottom_color = Color(0.17, 0.29, 0.25)
    sky_material.ground_horizon_color = Color(0.78, 0.77, 0.66)
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_color = Color(0.88, 0.94, 1.0)
    environment.ambient_light_energy = 0.94
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.tonemap_exposure = 1.02
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.78, 0.87, 0.89)
    environment.fog_density = 0.00105
    environment.fog_sun_scatter = 0.22
    world_environment.environment = environment
    add_child(world_environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
    sun.light_color = Color(1.0, 0.88, 0.70)
    sun.light_energy = 1.32
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 38.0
    add_child(sun)

func _create_water() -> void:
    var water := MeshInstance3D.new()
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(180.0, 180.0)
    water_mesh.subdivide_width = 40
    water_mesh.subdivide_depth = 40
    water.mesh = water_mesh
    water.position.y = -0.25

    var water_shader := Shader.new()
    water_shader.code = """
shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec3 deep_water : source_color = vec3(0.035, 0.26, 0.43);
uniform vec3 shallow_water : source_color = vec3(0.15, 0.52, 0.63);
uniform vec3 foam_color : source_color = vec3(0.70, 0.88, 0.84);
varying vec2 water_local_position;
void vertex() {
    water_local_position = VERTEX.xz;
    float wave_a = sin(VERTEX.x * 0.12 + TIME * 0.48) * 0.045;
    float wave_b = cos(VERTEX.z * 0.15 - TIME * 0.37) * 0.032;
    VERTEX.y += wave_a + wave_b;
}
void fragment() {
    float ripple = sin(UV.x * 19.0 + TIME * 0.18) * cos(UV.y * 16.0 - TIME * 0.15);
    float blend_value = clamp(0.48 + ripple * 0.15, 0.0, 1.0);
    vec3 water_color = mix(deep_water, shallow_water, blend_value);
    float shore_distance = abs(length(water_local_position) - 31.7);
    float shore_foam = (1.0 - smoothstep(0.0, 1.6, shore_distance)) * (0.17 + 0.05 * sin(TIME * 0.8 + UV.x * 30.0));
    ALBEDO = mix(water_color, foam_color, shore_foam);
    ROUGHNESS = 0.28;
    METALLIC = 0.035;
    SPECULAR = 0.62;
}
"""
    var water_material := ShaderMaterial.new()
    water_material.shader = water_shader
    water.material_override = water_material
    add_child(water)

func _create_island_ground() -> void:
    var ground_body := StaticBody3D.new()
    ground_body.name = "IslandTerrain"
    add_child(ground_body)

    var terrain := MeshInstance3D.new()
    terrain.name = "RollingGrassAndBeach"
    terrain.mesh = _build_grass_surface(ISLAND_RADIUS)
    var terrain_material := StandardMaterial3D.new()
    terrain_material.vertex_color_use_as_albedo = true
    terrain_material.roughness = 1.0
    terrain.material_override = terrain_material
    ground_body.add_child(terrain)

    var terrain_collision := CollisionShape3D.new()
    terrain_collision.name = "WalkableTerrain"
    # Physics uses a deliberately lighter copy of the terrain mesh. Visual detail
    # stays high, while the static collision surface uses far fewer triangles.
    var collision_mesh := _build_grass_surface(ISLAND_RADIUS, 22, 88)
    var collision_shape := collision_mesh.create_trimesh_shape()
    terrain_collision.shape = collision_shape
    ground_body.add_child(terrain_collision)
    print("TERRAIN_COLLISION_PASS shape=%s" % collision_shape.get_class())

    var cliff := MeshInstance3D.new()
    cliff.name = "RockyIslandCliff"
    cliff.mesh = _build_island_cliff()
    var cliff_material := StandardMaterial3D.new()
    cliff_material.vertex_color_use_as_albedo = true
    cliff_material.roughness = 0.98
    cliff.material_override = cliff_material
    ground_body.add_child(cliff)


func _build_grass_surface(radius: float, rings: int = 32, segments: int = 128) -> ArrayMesh:
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)

    # Cache ring vertices once. The original cell loop recalculated each shared
    # corner several times, adding a costly startup spike on mobile devices.
    var ring_points: Array = []
    var ring_colors: Array = []
    for ring in range(rings + 1):
        var ring_point_set := PackedVector3Array()
        var ring_color_set := PackedColorArray()
        var radius_value := radius * float(ring) / float(rings)
        for segment in range(segments):
            var angle := TAU * float(segment) / float(segments)
            ring_point_set.append(_terrain_point(radius_value, angle, radius))
            ring_color_set.append(_grass_color(radius_value, radius, angle))
        ring_points.append(ring_point_set)
        ring_colors.append(ring_color_set)

    var center_height := _terrain_height(0.0, 0.0)
    for ring in range(1, rings + 1):
        var inner_points: PackedVector3Array = ring_points[ring - 1]
        var outer_points: PackedVector3Array = ring_points[ring]
        var inner_colors: PackedColorArray = ring_colors[ring - 1]
        var outer_colors: PackedColorArray = ring_colors[ring]
        for segment in range(segments):
            var next_segment := (segment + 1) % segments
            var a_inner := inner_points[segment]
            var b_inner := inner_points[next_segment]
            var a_outer := outer_points[segment]
            var b_outer := outer_points[next_segment]

            if ring == 1:
                _add_colored_vertex(surface, Vector3(0.0, center_height, 0.0), _grass_color(0.0, radius, 0.0))
                _add_colored_vertex(surface, b_outer, outer_colors[next_segment])
                _add_colored_vertex(surface, a_outer, outer_colors[segment])
            else:
                _add_colored_vertex(surface, a_inner, inner_colors[segment])
                _add_colored_vertex(surface, b_outer, outer_colors[next_segment])
                _add_colored_vertex(surface, a_outer, outer_colors[segment])
                _add_colored_vertex(surface, a_inner, inner_colors[segment])
                _add_colored_vertex(surface, b_inner, inner_colors[next_segment])
                _add_colored_vertex(surface, b_outer, outer_colors[next_segment])

    surface.index()
    surface.generate_normals()
    return surface.commit()

func _build_island_cliff() -> ArrayMesh:
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segments := 96
    var lower_y := -5.8

    for segment in range(segments):
        var angle_a := TAU * float(segment) / float(segments)
        var angle_b := TAU * float(segment + 1) / float(segments)
        var top_a := _terrain_point(ISLAND_RADIUS, angle_a, ISLAND_RADIUS)
        var top_b := _terrain_point(ISLAND_RADIUS, angle_b, ISLAND_RADIUS)
        var bottom_a := Vector3(top_a.x, lower_y, top_a.z)
        var bottom_b := Vector3(top_b.x, lower_y, top_b.z)
        var rock_tone := 0.72 + 0.10 * sin(angle_a * 17.0) + 0.045 * cos(angle_a * 31.0)
        var upper_color := Color(0.48, 0.40, 0.31) * rock_tone
        var lower_color := Color(0.22, 0.25, 0.24) * rock_tone

        _add_colored_vertex(surface, top_a, upper_color)
        _add_colored_vertex(surface, top_b, upper_color)
        _add_colored_vertex(surface, bottom_a, lower_color)
        _add_colored_vertex(surface, top_b, upper_color)
        _add_colored_vertex(surface, bottom_b, lower_color)
        _add_colored_vertex(surface, bottom_a, lower_color)

    surface.index()
    surface.generate_normals()
    return surface.commit()


func _terrain_point(radius_value: float, angle: float, maximum_radius: float) -> Vector3:
    var edge_shape := 1.0 + sin(angle * 3.0 + 0.7) * 0.022 + cos(angle * 5.0 - 0.3) * 0.016 + sin(angle * 9.0) * 0.007
    var distance := radius_value * edge_shape
    var x := cos(angle) * distance
    var z := sin(angle) * distance
    return Vector3(x, _terrain_height(x, z), z)


func _terrain_height(x: float, z: float) -> float:
    var distance := Vector2(x, z).length()
    var hill_mask := _smooth_range(13.0, 20.0, distance)
    var hill_a := 3.8 * exp(-((x + 20.0) * (x + 20.0) + (z + 17.0) * (z + 17.0)) / 76.0)
    var hill_b := 3.15 * exp(-((x - 19.0) * (x - 19.0) + (z + 18.0) * (z + 18.0)) / 66.0)
    var hill_c := 3.25 * exp(-((x + 21.0) * (x + 21.0) + (z - 12.0) * (z - 12.0)) / 82.0)
    var hill_d := 3.65 * exp(-((x - 20.0) * (x - 20.0) + (z - 13.0) * (z - 13.0)) / 70.0)
    var rolling := sin(x * 0.17 + z * 0.11) * 0.10 + cos(z * 0.19 - x * 0.13) * 0.075
    var elevation := 0.16 + rolling + (hill_a + hill_b + hill_c + hill_d) * hill_mask
    var shoreline := _smooth_range(26.0, 31.9, distance)
    return lerpf(elevation, -0.20, shoreline)


func _smooth_range(edge_a: float, edge_b: float, value: float) -> float:
    var blend := clampf((value - edge_a) / maxf(0.001, edge_b - edge_a), 0.0, 1.0)
    return blend * blend * (3.0 - 2.0 * blend)


func _grass_color(radius_value: float, maximum_radius: float, angle: float) -> Color:
    var distance_ratio := clampf(radius_value / maximum_radius, 0.0, 1.0)
    var patch := sin(angle * 7.0 + radius_value * 0.8) * 0.028
    patch += cos(angle * 11.0 - radius_value * 0.55) * 0.018
    var meadow_a := Color(0.26 + patch, 0.48 + patch, 0.22 + patch * 0.55)
    var meadow_b := Color(0.36 + patch, 0.58 + patch, 0.29 + patch * 0.45)
    var forest_tone := 0.5 + 0.5 * sin(radius_value * 0.43 + angle * 5.0) * cos(radius_value * 0.28 - angle * 3.0)
    var grass := meadow_a.lerp(meadow_b, clampf(forest_tone * 0.72, 0.0, 0.85))
    var sand := Color(0.86 + patch * 0.35, 0.76 + patch * 0.30, 0.58 + patch * 0.20)
    var beach_blend := _smooth_range(0.82, 0.995, distance_ratio)
    return grass.lerp(sand, beach_blend)

func _add_colored_vertex(surface: SurfaceTool, position: Vector3, color: Color) -> void:
    surface.set_color(color)
    surface.add_vertex(position)

func _create_scenery() -> void:
    var tree_positions: Array[Vector2] = [
        Vector2(-19.0, -12.0), Vector2(-14.0, -18.0), Vector2(-7.0, -20.0),
        Vector2(4.0, -19.0), Vector2(14.0, -17.0), Vector2(20.0, -8.0),
        Vector2(-22.0, 1.0), Vector2(-18.0, 14.0), Vector2(-10.0, 20.0),
        Vector2(2.0, 21.0), Vector2(15.0, 16.0), Vector2(22.0, 8.0),
        Vector2(11.0, 4.0), Vector2(-14.0, 4.0), Vector2(23.0, -1.0),
        Vector2(-24.0, 9.0)
    ]

    var occupied_points: Array[Vector2] = tree_positions.duplicate()
    for index in tree_positions.size():
        var point: Vector2 = tree_positions[index]
        var scale_factor := 1.00 + float(index % 4) * 0.13
        _create_tree(Vector3(point.x, _terrain_height(point.x, point.y), point.y), scale_factor, index)

    # Build a layered forest ring instead of leaving the playable island as a bare,
    # circular platform. Keep the starter home, garden and NPC routes open.
    var forest_random := RandomNumberGenerator.new()
    forest_random.seed = 907241
    var extra_trees := 0
    for attempt in range(96):
        if extra_trees >= 28:
            break
        var angle := forest_random.randf_range(0.0, TAU)
        var radius := forest_random.randf_range(17.5, 25.8)
        var candidate := Vector2(cos(angle) * radius, sin(angle) * radius)
        if candidate.distance_to(Vector2(-8.0, -6.0)) < 7.0:
            continue
        if candidate.distance_to(Vector2(0.0, 4.0)) < 5.8:
            continue
        if candidate.distance_to(Vector2(9.5, -3.9)) < 6.2:
            continue
        if candidate.distance_to(Vector2(15.0, -2.0)) < 4.8:
            continue
        if candidate.distance_to(Vector2(2.0, -13.0)) < 4.8:
            continue
        var clear_of_other_trees := true
        for existing_point in occupied_points:
            if candidate.distance_to(existing_point) < 4.0:
                clear_of_other_trees = false
                break
        if not clear_of_other_trees:
            continue
        var tree_scale := forest_random.randf_range(0.82, 1.26)
        _create_tree(Vector3(candidate.x, _terrain_height(candidate.x, candidate.y), candidate.y), tree_scale, occupied_points.size())
        occupied_points.append(candidate)
        extra_trees += 1

    var rock_positions: Array[Vector2] = [
        Vector2(-24.0, -5.0), Vector2(-20.0, 20.0), Vector2(24.0, 15.0),
        Vector2(25.0, -13.0), Vector2(7.0, -25.0), Vector2(-5.0, 25.0),
        Vector2(-12.0, -23.0), Vector2(20.0, 22.0)
    ]
    for point in rock_positions:
        _create_rock(Vector3(point.x, 0.0, point.y))

    _create_nature_scatter()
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

func _create_nature_scatter() -> void:
    var bush_positions: Array[Vector3] = [
        Vector3(-12.0, 0.0, -10.0), Vector3(-17.0, 0.0, -4.0),
        Vector3(-20.0, 0.0, 7.0), Vector3(-10.0, 0.0, 14.0),
        Vector3(7.0, 0.0, 17.0), Vector3(18.0, 0.0, 10.0),
        Vector3(19.0, 0.0, -10.0), Vector3(8.0, 0.0, -17.0),
        Vector3(-4.5, 0.0, -17.0), Vector3(13.0, 0.0, -20.0),
        Vector3(-23.0, 0.0, -2.0), Vector3(22.0, 0.0, 4.0)
    ]
    for index in bush_positions.size():
        _create_nature_prop("Bush_Common_Flowers", bush_positions[index], 0.78 + float(index % 3) * 0.12, float(index) * 0.83)

    var fern_positions: Array[Vector3] = [
        Vector3(-14.0, 0.0, -8.0), Vector3(-16.0, 0.0, 1.0),
        Vector3(-12.0, 0.0, 9.0), Vector3(16.0, 0.0, 7.0),
        Vector3(10.0, 0.0, 14.0), Vector3(20.0, 0.0, 2.0),
        Vector3(5.0, 0.0, -16.0), Vector3(-4.0, 0.0, -18.0),
        Vector3(-22.0, 0.0, 12.0), Vector3(23.0, 0.0, -11.0),
        Vector3(11.0, 0.0, 21.0), Vector3(-9.0, 0.0, -22.0)
    ]
    for index in fern_positions.size():
        _create_nature_prop("Fern_1", fern_positions[index], 0.85 + float(index % 3) * 0.16, float(index) * 1.2)

    var flower_positions: Array[Vector3] = [
        Vector3(-4.0, 0.0, 11.0), Vector3(-1.0, 0.0, 13.0),
        Vector3(3.0, 0.0, 12.0), Vector3(5.0, 0.0, 9.0),
        Vector3(-12.0, 0.0, -3.0), Vector3(16.0, 0.0, 2.0),
        Vector3(17.0, 0.0, 5.0), Vector3(-18.0, 0.0, 5.0),
        Vector3(6.0, 0.0, -14.0), Vector3(-5.0, 0.0, -13.0),
        Vector3(-8.0, 0.0, 10.0), Vector3(9.0, 0.0, 8.0),
        Vector3(-21.0, 0.0, -8.0), Vector3(21.0, 0.0, 16.0),
        Vector3(3.0, 0.0, -20.0), Vector3(-2.0, 0.0, 20.0)
    ]
    for index in flower_positions.size():
        _create_nature_prop("Flower_1_Group", flower_positions[index], 0.72 + float(index % 2) * 0.18, float(index) * 0.7)

    var mushroom_positions: Array[Vector3] = [
        Vector3(-16.0, 0.0, -10.0), Vector3(-18.0, 0.0, -8.0),
        Vector3(-13.0, 0.0, -13.0), Vector3(17.0, 0.0, -8.0),
        Vector3(19.0, 0.0, -6.0), Vector3(14.0, 0.0, -12.0)
    ]
    for index in mushroom_positions.size():
        _create_nature_prop("Mushroom_Common", mushroom_positions[index], 0.75 + float(index % 2) * 0.2, float(index))

    var grass_random := RandomNumberGenerator.new()
    grass_random.seed = 481516
    for index in range(64):
        var angle := grass_random.randf_range(0.0, TAU)
        var radius := grass_random.randf_range(10.0, 25.0)
        var position := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
        if position.distance_to(Vector3(0.0, 0.0, 4.0)) < 5.0:
            continue
        _create_nature_prop("Grass_Common_Short", position, grass_random.randf_range(0.75, 1.25), grass_random.randf_range(0.0, TAU))

func _setup_nature_batching() -> void:
    _nature_batch_root = Node3D.new()
    _nature_batch_root.name = "StaticNatureBatches"
    add_child(_nature_batch_root)

    _nature_prototype_root = Node3D.new()
    _nature_prototype_root.name = "NatureMeshPrototypes"
    _nature_prototype_root.visible = false
    _nature_prototype_root.process_mode = Node.PROCESS_MODE_DISABLED
    add_child(_nature_prototype_root)


func _queue_nature_prop(model_name: String, origin: Vector3, scale_value: float, yaw: float = 0.0) -> void:
    if not _nature_batches.has(model_name):
        var scene_path := NATURE_ASSET_ROOT + model_name + ".gltf"
        var packed_scene := ResourceLoader.load(scene_path) as PackedScene
        if packed_scene == null:
            push_warning("Missing stylized nature asset: " + scene_path)
            return

        var prototype := packed_scene.instantiate() as Node3D
        if prototype == null:
            push_warning("Nature asset is not a Node3D scene: " + scene_path)
            return
        _nature_prototype_root.add_child(prototype)

        var entries: Array[Dictionary] = []
        _collect_nature_meshes(prototype, prototype, entries)
        if entries.is_empty():
            push_warning("Nature asset contains no mesh instances: " + scene_path)
            prototype.queue_free()
            return
        _nature_batches[model_name] = entries
        _nature_prototypes[model_name] = prototype

    origin.y += _terrain_height(origin.x, origin.z)
    var instance_transform := Transform3D(
        Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale_value),
        origin
    )
    var entries: Array = _nature_batches[model_name]
    for entry_index in entries.size():
        var entry: Dictionary = entries[entry_index]
        var transforms: Array = entry["transforms"]
        var local_transform: Transform3D = entry["local_transform"]
        transforms.append(instance_transform * local_transform)
        entry["transforms"] = transforms
        entries[entry_index] = entry
    _nature_batches[model_name] = entries


func _collect_nature_meshes(prototype: Node3D, current: Node, entries: Array[Dictionary]) -> void:
    if current is MeshInstance3D:
        var mesh_instance := current as MeshInstance3D
        if mesh_instance.mesh != null:
            var local_transform := prototype.global_transform.affine_inverse() * mesh_instance.global_transform
            entries.append({
                "mesh": mesh_instance.mesh,
                "material_override": mesh_instance.material_override,
                "local_transform": local_transform,
                "transforms": []
            })

    for child in current.get_children():
        _collect_nature_meshes(prototype, child, entries)


func _flush_nature_batches() -> void:
    var total_instances := 0
    var total_draw_batches := 0
    for model_name in _nature_batches:
        var entries: Array = _nature_batches[model_name]
        for entry in entries:
            var transforms: Array = entry["transforms"]
            if transforms.is_empty():
                continue

            var multimesh := MultiMesh.new()
            multimesh.transform_format = MultiMesh.TRANSFORM_3D
            multimesh.mesh = entry["mesh"] as Mesh
            multimesh.instance_count = transforms.size()
            for instance_index in transforms.size():
                multimesh.set_instance_transform(instance_index, transforms[instance_index])

            var batch := MultiMeshInstance3D.new()
            batch.name = "%sBatch%d" % [model_name, total_draw_batches]
            batch.multimesh = multimesh
            var override_material: Material = entry["material_override"]
            if override_material != null:
                batch.material_override = override_material
            if model_name in ["Grass_Common_Short", "Flower_1_Group", "Mushroom_Common", "Fern_1"]:
                batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            _nature_batch_root.add_child(batch)

            total_instances += transforms.size()
            total_draw_batches += 1

    print("NATURE_BATCH_PASS draw_batches=%d instances=%d" % [total_draw_batches, total_instances])
    if is_instance_valid(_nature_prototype_root):
        _nature_prototype_root.queue_free()
    _nature_prototypes.clear()
    _nature_batches.clear()


func _create_nature_prop(model_name: String, origin: Vector3, scale_value: float, yaw: float = 0.0) -> void:
    _queue_nature_prop(model_name, origin, scale_value, yaw)

func _create_interactive_sign(origin: Vector3, title: String, details: String) -> void:
    var sign_area := Area3D.new()
    origin.y += _terrain_height(origin.x, origin.z)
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

func _create_tree(origin: Vector3, scale_factor: float, tree_index: int = 0) -> void:
    var tree_body := StaticBody3D.new()
    origin.y = _terrain_height(origin.x, origin.z)
    tree_body.position = origin
    add_child(tree_body)

    var model_name: String = NATURE_TREE_MODELS[tree_index % NATURE_TREE_MODELS.size()]
    _create_nature_prop(model_name, Vector3(origin.x, 0.0, origin.z), 0.58 * scale_factor, float(tree_index) * 0.73)

    var trunk_collision := CollisionShape3D.new()
    var trunk_shape := CylinderShape3D.new()
    trunk_shape.radius = 0.28 * scale_factor
    trunk_shape.height = 2.0 * scale_factor
    trunk_collision.shape = trunk_shape
    trunk_collision.position = Vector3(0.0, 1.0 * scale_factor, 0.0)
    tree_body.add_child(trunk_collision)

func _create_rock(origin: Vector3) -> void:
    var rock_body := StaticBody3D.new()
    origin.y = _terrain_height(origin.x, origin.z)
    rock_body.position = origin
    add_child(rock_body)

    _create_nature_prop("Rock_Medium_1", Vector3(origin.x, 0.12, origin.z), 0.72, 0.4)

    var rock_collision := CollisionShape3D.new()
    var rock_shape := SphereShape3D.new()
    rock_shape.radius = 0.62
    rock_collision.shape = rock_shape
    rock_collision.position = Vector3(0.0, 0.45, 0.0)
    rock_collision.scale = Vector3(1.2, 0.8, 1.0)
    rock_body.add_child(rock_collision)

func _create_small_cabin() -> void:
    var cabin_body := StaticBody3D.new()
    cabin_body.position = Vector3(0.0, _terrain_height(-8.0, -6.0), 0.0)
    add_child(cabin_body)

    var wall_material := _make_material(Color(0.90, 0.78, 0.60), 0.92)
    var roof_material := _make_material(Color(0.54, 0.25, 0.19), 0.9)
    var trim_material := _make_material(Color(0.38, 0.23, 0.15), 0.92)
    var glass_material := _make_material(Color(0.50, 0.76, 0.82), 0.28)

    var walls := MeshInstance3D.new()
    var walls_mesh := BoxMesh.new()
    walls_mesh.size = Vector3(4.0, 2.6, 3.4)
    walls.mesh = walls_mesh
    walls.position = Vector3(-8.0, 1.3, -6.0)
    walls.material_override = wall_material
    cabin_body.add_child(walls)

    var cabin_collision := CollisionShape3D.new()
    var cabin_shape := BoxShape3D.new()
    cabin_shape.size = Vector3(4.0, 2.6, 3.4)
    cabin_collision.shape = cabin_shape
    cabin_collision.position = Vector3(-8.0, 1.3, -6.0)
    cabin_body.add_child(cabin_collision)

    # A pitched roof, ridge, deep eaves and timber trim give the cabin a cottage silhouette.
    for side in [-1.0, 1.0]:
        var roof_panel := MeshInstance3D.new()
        var roof_mesh := BoxMesh.new()
        roof_mesh.size = Vector3(2.65, 0.22, 3.95)
        roof_panel.mesh = roof_mesh
        roof_panel.position = Vector3(-8.0 + side * 0.94, 2.73, -6.0)
        roof_panel.rotation.z = side * -0.48
        roof_panel.material_override = roof_material
        cabin_body.add_child(roof_panel)

    var ridge := MeshInstance3D.new()
    var ridge_mesh := CylinderMesh.new()
    ridge_mesh.top_radius = 0.13
    ridge_mesh.bottom_radius = 0.13
    ridge_mesh.height = 4.0
    ridge_mesh.radial_segments = 10
    ridge.mesh = ridge_mesh
    ridge.position = Vector3(-8.0, 3.32, -6.0)
    ridge.rotation_degrees.x = 90.0
    ridge.material_override = trim_material
    cabin_body.add_child(ridge)

    var door := MeshInstance3D.new()
    var door_mesh := BoxMesh.new()
    door_mesh.size = Vector3(0.82, 1.72, 0.12)
    door.mesh = door_mesh
    door.position = Vector3(-8.0, 0.86, -7.73)
    door.material_override = trim_material
    cabin_body.add_child(door)

    for window_x in [-9.25, -6.75]:
        var window_frame := MeshInstance3D.new()
        var frame_mesh := BoxMesh.new()
        frame_mesh.size = Vector3(0.92, 0.9, 0.14)
        window_frame.mesh = frame_mesh
        window_frame.position = Vector3(window_x, 1.6, -7.74)
        window_frame.material_override = trim_material
        cabin_body.add_child(window_frame)

        var window_glass := MeshInstance3D.new()
        var glass_mesh := BoxMesh.new()
        glass_mesh.size = Vector3(0.68, 0.66, 0.04)
        window_glass.mesh = glass_mesh
        window_glass.position = Vector3(window_x, 1.6, -7.82)
        window_glass.material_override = glass_material
        cabin_body.add_child(window_glass)

        var window_cross := MeshInstance3D.new()
        var cross_mesh := BoxMesh.new()
        cross_mesh.size = Vector3(0.06, 0.68, 0.05)
        window_cross.mesh = cross_mesh
        window_cross.position = Vector3(window_x, 1.6, -7.86)
        window_cross.material_override = wall_material
        cabin_body.add_child(window_cross)

    var porch := MeshInstance3D.new()
    var porch_mesh := BoxMesh.new()
    porch_mesh.size = Vector3(2.4, 0.24, 1.3)
    porch.mesh = porch_mesh
    porch.position = Vector3(-8.0, 0.12, -8.2)
    porch.material_override = trim_material
    cabin_body.add_child(porch)

    for post_x in [-8.95, -7.05]:
        var porch_post := MeshInstance3D.new()
        var post_mesh := CylinderMesh.new()
        post_mesh.top_radius = 0.07
        post_mesh.bottom_radius = 0.09
        post_mesh.height = 1.9
        post_mesh.radial_segments = 10
        porch_post.mesh = post_mesh
        porch_post.position = Vector3(post_x, 1.0, -8.65)
        porch_post.material_override = trim_material
        cabin_body.add_child(porch_post)
 
    # A few low-cost handcrafted details make the starter cottage feel inhabited.
    var chimney := MeshInstance3D.new()
    var chimney_mesh := BoxMesh.new()
    chimney_mesh.size = Vector3(0.62, 1.14, 0.68)
    chimney.mesh = chimney_mesh
    chimney.position = Vector3(-9.18, 3.08, -5.66)
    chimney.material_override = trim_material
    cabin_body.add_child(chimney)

    var chimney_cap := MeshInstance3D.new()
    var chimney_cap_mesh := BoxMesh.new()
    chimney_cap_mesh.size = Vector3(0.78, 0.13, 0.82)
    chimney_cap.mesh = chimney_cap_mesh
    chimney_cap.position = Vector3(-9.18, 3.70, -5.66)
    chimney_cap.material_override = roof_material
    cabin_body.add_child(chimney_cap)

    var door_handle := MeshInstance3D.new()
    var handle_mesh := SphereMesh.new()
    handle_mesh.radius = 0.055
    handle_mesh.height = 0.11
    door_handle.mesh = handle_mesh
    door_handle.position = Vector3(-7.73, 0.91, -7.81)
    door_handle.material_override = _make_material(Color(0.92, 0.71, 0.35), 0.28)
    cabin_body.add_child(door_handle)

    var lantern_frame := MeshInstance3D.new()
    var lantern_mesh := BoxMesh.new()
    lantern_mesh.size = Vector3(0.20, 0.34, 0.18)
    lantern_frame.mesh = lantern_mesh
    lantern_frame.position = Vector3(-7.18, 1.95, -7.82)
    lantern_frame.material_override = trim_material
    cabin_body.add_child(lantern_frame)

    var lantern_glow := MeshInstance3D.new()
    var glow_mesh := SphereMesh.new()
    glow_mesh.radius = 0.09
    glow_mesh.height = 0.18
    lantern_glow.mesh = glow_mesh
    lantern_glow.position = Vector3(-7.18, 1.95, -7.92)
    var glow_material := StandardMaterial3D.new()
    glow_material.albedo_color = Color(1.0, 0.78, 0.42)
    glow_material.emission_enabled = true
    glow_material.emission = Color(1.0, 0.55, 0.20)
    glow_material.emission_energy_multiplier = 0.55
    lantern_glow.material_override = glow_material
    cabin_body.add_child(lantern_glow)

    for window_x in [-9.25, -6.75]:
        var planter := MeshInstance3D.new()
        var planter_mesh := BoxMesh.new()
        planter_mesh.size = Vector3(0.96, 0.18, 0.28)
        planter.mesh = planter_mesh
        planter.position = Vector3(window_x, 1.10, -7.91)
        planter.material_override = trim_material
        cabin_body.add_child(planter)
        for flower_index in range(3):
            var window_flower := MeshInstance3D.new()
            var flower_mesh := SphereMesh.new()
            flower_mesh.radius = 0.085
            flower_mesh.height = 0.11
            window_flower.mesh = flower_mesh
            window_flower.position = Vector3(window_x - 0.28 + float(flower_index) * 0.28, 1.27, -7.96)
            window_flower.material_override = _make_material(
                Color(0.96, 0.62, 0.68) if flower_index % 2 == 0 else Color(0.98, 0.82, 0.42),
                0.82
            )
            cabin_body.add_child(window_flower)

func _create_path_to_home() -> void:
    for index in range(13):
        var progress := float(index) / 12.0
        var position := Vector3(
            lerpf(0.0, -7.0, progress),
            0.04,
            lerpf(4.0, -4.4, progress)
        )
        var stone_scale := 0.72 + float(index % 3) * 0.12
        _create_nature_prop("RockPath_Round_Small_1", position, stone_scale, -0.62 + float(index % 2) * 0.16)

func _create_starter_garden() -> void:
    var plot_number := 1
    for row in 2:
        for column in 2:
            var plot := Area3D.new()
            plot.set_script(GARDEN_PLOT_SCRIPT)
            plot.set("plot_id", "garden_plot_%02d" % plot_number)
            plot.set("plot_name", "Garden Plot %d" % plot_number)
            var plot_x := 8.0 + float(column) * 3.0
            var plot_z := -5.0 + float(row) * 2.2
            plot.position = Vector3(plot_x, _terrain_height(plot_x, plot_z) + 0.12, plot_z)
            add_child(plot)
            plot_number += 1

func _make_material(color: Color, roughness_value: float) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness_value
    return material
