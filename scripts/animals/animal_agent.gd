extends Area3D

@export var species_id: String = "cat"
@export var display_name: String = "Cat"
@export var role: String = "wildlife"
@export var can_adopt: bool = false
@export var owner_player: Node3D
@export var wander_radius: float = 4.0
@export var move_speed: float = 1.25

const ANIMATED_ANIMAL_ROOT: String = "res://assets/external/gobkit/animals/"
const ANIMATED_ANIMAL_MODELS: Dictionary = {
    "dog": "Corgi",
    "deer": "Doe",
    "fox": "Fox",
    "rabbit": "Hare",
    "chicken": "Chick",
    "squirrel": "Squirrel"
}

var _visual_root: Node3D
var _animal_animation_player: AnimationPlayer
var _current_animal_animation: String = ""
var _nameplate: Label3D
var _origin: Vector3
var _wander_target: Vector3
var _wander_timer: float = 0.0
var _is_companion: bool = false
var _companion_id: String = ""
var _animation_clock: float = 0.0
var _procedural_moving: bool = false
var _body_rest_y: float = 0.0

func setup_companion(owner: Node3D, record: Dictionary) -> void:
    owner_player = owner
    _is_companion = true
    _companion_id = str(record.get("id", ""))
    display_name = str(record.get("name", display_name))

func _ready() -> void:
    add_to_group("interactable")
    collision_layer = 1
    collision_mask = 2
    monitoring = true
    monitorable = true
    _origin = global_position
    _create_interaction_shape()
    _build_visual()
    var fallback_body := _visual_root.get_node_or_null("Body") as MeshInstance3D
    if is_instance_valid(fallback_body):
        _body_rest_y = fallback_body.position.y
    if role == "companion" and not _is_companion:
        _choose_wander_target()

func _physics_process(delta: float) -> void:
    if _is_companion:
        _update_companion_follow(delta)
    elif role == "wildlife" or role == "farm" or role == "companion":
        _update_wandering(delta)

func _process(delta: float) -> void:
    if _animal_animation_player != null or not is_instance_valid(_visual_root):
        return
    _animation_clock += delta
    var speed := 8.0 if _procedural_moving else 2.2
    var bob := absf(sin(_animation_clock * speed)) * (0.055 if _procedural_moving else 0.018)
    var body := _visual_root.get_node_or_null("Body") as MeshInstance3D
    if is_instance_valid(body):
        body.position.y = _body_rest_y + bob * 0.18
    var head := _visual_root.get_node_or_null("Head") as MeshInstance3D
    if is_instance_valid(head):
        head.rotation.x = sin(_animation_clock * 1.4) * 0.035
    var tail := _visual_root.get_node_or_null("Tail") as MeshInstance3D
    if is_instance_valid(tail):
        var tail_sway := sin(_animation_clock * (5.0 if _procedural_moving else 2.0)) * (0.22 if _procedural_moving else 0.10)
        tail.rotation.y = tail_sway
    var left_wing := _visual_root.get_node_or_null("LeftWing") as MeshInstance3D
    var right_wing := _visual_root.get_node_or_null("RightWing") as MeshInstance3D
    if is_instance_valid(left_wing) and is_instance_valid(right_wing):
        var flap := sin(_animation_clock * 13.0) * 0.62
        left_wing.rotation.z = flap
        right_wing.rotation.z = -flap

func _create_interaction_shape() -> void:
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.15
    collision.shape = shape
    collision.position = Vector3(0.0, 0.8, 0.0)
    add_child(collision)

func _build_visual() -> void:
    _visual_root = Node3D.new()
    _visual_root.name = "AnimalVisual"
    add_child(_visual_root)

    if not _build_animated_animal_model():
        match species_id:
            "cat":
                _build_cat()
            "dog":
                _build_dog()
            "rabbit":
                _build_rabbit()
            "chicken":
                _build_chicken()
            "deer":
                _build_deer()
            "fox":
                _build_fox()
            "squirrel":
                _build_squirrel()
            "butterfly":
                _build_butterfly()
            _:
                _add_ellipsoid("Body", Vector3(0.0, 0.55, 0.0), Vector3(0.55, 0.4, 0.72), Color(0.65, 0.64, 0.58))

    if _is_companion:
        add_to_group("adopted_companions")
        _ensure_nameplate()

func _build_animated_animal_model() -> bool:
    var model_name: String = str(ANIMATED_ANIMAL_MODELS.get(species_id, ""))
    if model_name.is_empty():
        return false

    var model_path := ANIMATED_ANIMAL_ROOT + model_name + ".glb"
    var packed_scene := ResourceLoader.load(model_path) as PackedScene
    if packed_scene == null:
        push_warning("Gobkit animal model is missing or could not be imported: " + model_path)
        return false

    var model_instance := packed_scene.instantiate() as Node3D
    if model_instance == null:
        push_warning("Gobkit animal root is not Node3D: " + model_path)
        return false

    var animation_player := _find_animation_player(model_instance)
    if animation_player == null or animation_player.get_animation_list().is_empty():
        push_warning("Gobkit animal has no usable AnimationPlayer clips: " + model_path)
        model_instance.free()
        return false

    model_instance.name = "AnimatedAnimalModel"
    model_instance.scale = Vector3.ONE * _get_animated_animal_scale(species_id)
    # Little World's movement-facing code uses -Z as forward; Gobkit models are authored +Z.
    model_instance.rotation.y = PI
    _visual_root.add_child(model_instance)

    _animal_animation_player = animation_player
    _play_animal_animation(["idle"])
    return true

func _get_animated_animal_scale(animal_species: String) -> float:
    match animal_species:
        "dog":
            return 0.72
        "deer":
            return 0.68
        "fox":
            return 0.68
        "rabbit":
            return 0.58
        "chicken":
            return 0.62
        "squirrel":
            return 0.58
    return 0.7

func _find_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null

func _play_animal_animation(preferred_names: Array[String]) -> void:
    if _animal_animation_player == null:
        return

    var available := _animal_animation_player.get_animation_list()
    for preferred_name in preferred_names:
        var expected := preferred_name.to_lower()
        for clip_name in available:
            var normalized := str(clip_name).to_lower()
            var separator := maxi(normalized.rfind("|"), normalized.rfind("/"))
            if separator >= 0:
                normalized = normalized.substr(separator + 1)
            if normalized == expected:
                if _current_animal_animation != str(clip_name):
                    _animal_animation_player.play(str(clip_name))
                    _current_animal_animation = str(clip_name)
                return

func _set_animal_moving(is_moving: bool) -> void:
    _procedural_moving = is_moving
    if _animal_animation_player == null:
        return
    if is_moving:
        _play_animal_animation(["walk", "run", "gallop"])
    else:
        _play_animal_animation(["idle"])

func _ensure_nameplate() -> void:
    if is_instance_valid(_nameplate) or _visual_root == null:
        return
    _nameplate = Label3D.new()
    _nameplate.text = display_name
    _nameplate.position = Vector3(0.0, _get_nameplate_height(), 0.0)
    _nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    _nameplate.fixed_size = true
    _nameplate.font_size = 24
    _nameplate.pixel_size = 0.012
    _nameplate.outline_size = 8
    _nameplate.outline_modulate = Color(0.08, 0.12, 0.12, 1.0)
    _visual_root.add_child(_nameplate)

func _get_nameplate_height() -> float:
    match species_id:
        "dog":
            return 1.55
        "rabbit":
            return 1.45
        "chicken":
            return 1.25
        "squirrel":
            return 1.45
    return 1.75

func update_companion_name(companion_id: String, new_name: String) -> void:
    if companion_id != _companion_id:
        return
    display_name = new_name
    _ensure_nameplate()
    if _nameplate != null:
        _nameplate.text = display_name

func _build_cat() -> void:
    var fur := Color(0.88, 0.76, 0.59)
    _add_ellipsoid("Body", Vector3(0.0, 0.52, 0.0), Vector3(0.55, 0.42, 0.82), fur)
    _add_ellipsoid("Head", Vector3(0.0, 0.94, -0.55), Vector3(0.43, 0.42, 0.42), fur)
    _add_cone("EarLeft", Vector3(-0.25, 1.30, -0.62), 0.16, 0.42, fur)
    _add_cone("EarRight", Vector3(0.25, 1.30, -0.62), 0.16, 0.42, fur)
    _add_ellipsoid("Muzzle", Vector3(0.0, 0.80, -0.92), Vector3(0.20, 0.13, 0.16), Color(0.98, 0.86, 0.81))
    _add_ellipsoid("ChestPatch", Vector3(0.0, 0.51, -0.38), Vector3(0.25, 0.25, 0.14), Color(0.98, 0.89, 0.73))
    _add_ellipsoid("ForeheadMark", Vector3(0.0, 1.12, -0.88), Vector3(0.09, 0.13, 0.045), Color(0.70, 0.49, 0.30))
    _add_eyes()
    _add_legs(fur, 0.31, 0.48)
    _add_ellipsoid("Tail", Vector3(0.0, 0.93, 0.72), Vector3(0.12, 0.13, 0.52), fur, Vector3(0.0, 0.0, 0.8))
    _add_ellipsoid("Collar", Vector3(0.0, 0.74, -0.38), Vector3(0.26, 0.08, 0.12), Color(0.78, 0.35, 0.42))
    _add_ellipsoid("Bell", Vector3(0.0, 0.69, -0.49), Vector3(0.075, 0.075, 0.06), Color(0.94, 0.75, 0.30))
    for whisker_side in [-1.0, 1.0]:
        _add_ellipsoid("Whisker", Vector3(whisker_side * 0.30, 0.78, -0.96), Vector3(0.22, 0.018, 0.018), Color(0.91, 0.86, 0.77), Vector3(0.0, 0.0, whisker_side * 0.10))

func _build_dog() -> void:
    var fur := Color(0.70, 0.48, 0.29)
    _add_ellipsoid("Body", Vector3(0.0, 0.52, 0.0), Vector3(0.58, 0.43, 0.88), fur)
    _add_ellipsoid("Head", Vector3(0.0, 0.95, -0.58), Vector3(0.43, 0.42, 0.43), fur)
    _add_ellipsoid("EarLeft", Vector3(-0.34, 0.94, -0.54), Vector3(0.16, 0.30, 0.20), fur, Vector3(0.2, 0.0, -0.25))
    _add_ellipsoid("EarRight", Vector3(0.34, 0.94, -0.54), Vector3(0.16, 0.30, 0.20), fur, Vector3(-0.2, 0.0, 0.25))
    _add_ellipsoid("Muzzle", Vector3(0.0, 0.78, -0.92), Vector3(0.23, 0.16, 0.18), Color(0.92, 0.84, 0.72))
    _add_eyes()
    _add_legs(fur, 0.34, 0.52)
    _add_ellipsoid("Tail", Vector3(0.0, 0.78, 0.82), Vector3(0.13, 0.13, 0.40), fur, Vector3(0.7, 0.0, 0.0))

func _build_rabbit() -> void:
    var fur := Color(0.86, 0.84, 0.78)
    _add_ellipsoid("Body", Vector3(0.0, 0.42, 0.0), Vector3(0.48, 0.38, 0.65), fur)
    _add_ellipsoid("Head", Vector3(0.0, 0.88, -0.48), Vector3(0.39, 0.38, 0.38), fur)
    _add_ellipsoid("EarLeft", Vector3(-0.18, 1.32, -0.52), Vector3(0.13, 0.52, 0.15), fur, Vector3(0.0, 0.0, -0.15))
    _add_ellipsoid("EarRight", Vector3(0.18, 1.32, -0.52), Vector3(0.13, 0.52, 0.15), fur, Vector3(0.0, 0.0, 0.15))
    _add_ellipsoid("Tail", Vector3(0.0, 0.45, 0.58), Vector3(0.20, 0.20, 0.20), Color(1.0, 0.97, 0.93))
    _add_ellipsoid("InnerEarLeft", Vector3(-0.18, 1.34, -0.625), Vector3(0.075, 0.34, 0.045), Color(0.93, 0.62, 0.67))
    _add_ellipsoid("InnerEarRight", Vector3(0.18, 1.34, -0.625), Vector3(0.075, 0.34, 0.045), Color(0.93, 0.62, 0.67))
    _add_ellipsoid("Nose", Vector3(0.0, 0.80, -0.69), Vector3(0.075, 0.055, 0.035), Color(0.91, 0.55, 0.63))
    _add_ellipsoid("ChestPatch", Vector3(0.0, 0.46, -0.28), Vector3(0.24, 0.24, 0.12), Color(0.98, 0.94, 0.89))
    _add_eyes()
    _add_legs(fur, 0.25, 0.34)

func _build_chicken() -> void:
    var feather := Color(0.96, 0.91, 0.76)
    _add_ellipsoid("Body", Vector3(0.0, 0.52, 0.0), Vector3(0.48, 0.50, 0.55), feather)
    _add_ellipsoid("Head", Vector3(0.0, 1.02, -0.28), Vector3(0.28, 0.29, 0.28), feather)
    _add_cone("Beak", Vector3(0.0, 0.93, -0.57), 0.10, 0.20, Color(0.95, 0.60, 0.16))
    _add_ellipsoid("Comb", Vector3(0.0, 1.31, -0.25), Vector3(0.12, 0.16, 0.10), Color(0.82, 0.18, 0.18))
    _add_ellipsoid("WingLeft", Vector3(-0.34, 0.57, 0.0), Vector3(0.25, 0.18, 0.35), Color(0.91, 0.84, 0.67))
    _add_ellipsoid("WingRight", Vector3(0.34, 0.57, 0.0), Vector3(0.25, 0.18, 0.35), Color(0.91, 0.84, 0.67))
    _add_ellipsoid("TailFeathers", Vector3(0.0, 0.76, 0.38), Vector3(0.30, 0.18, 0.20), Color(0.86, 0.78, 0.58))
    _add_ellipsoid("Wattle", Vector3(0.0, 0.77, -0.56), Vector3(0.08, 0.14, 0.07), Color(0.82, 0.18, 0.18))
    _add_legs(Color(0.92, 0.55, 0.14), 0.18, 0.26)

func _build_deer() -> void:
    var fur := Color(0.62, 0.42, 0.26)
    _add_ellipsoid("Body", Vector3(0.0, 0.84, 0.0), Vector3(0.54, 0.55, 0.90), fur)
    _add_ellipsoid("Neck", Vector3(0.0, 1.22, -0.48), Vector3(0.28, 0.48, 0.30), fur, Vector3(-0.35, 0.0, 0.0))
    _add_ellipsoid("Head", Vector3(0.0, 1.48, -0.70), Vector3(0.30, 0.31, 0.34), fur)
    _add_ellipsoid("Muzzle", Vector3(0.0, 1.34, -0.97), Vector3(0.18, 0.14, 0.18), Color(0.89, 0.78, 0.66))
    _add_legs(fur, 0.36, 0.57)
    _add_cone("AntlerLeft", Vector3(-0.20, 1.85, -0.65), 0.08, 0.56, Color(0.76, 0.65, 0.48))
    _add_cone("AntlerRight", Vector3(0.20, 1.85, -0.65), 0.08, 0.56, Color(0.76, 0.65, 0.48))
    _add_eyes()

func _build_fox() -> void:
    var fur := Color(0.88, 0.38, 0.16)
    _add_ellipsoid("Body", Vector3(0.0, 0.48, 0.0), Vector3(0.52, 0.40, 0.82), fur)
    _add_ellipsoid("Chest", Vector3(0.0, 0.45, -0.42), Vector3(0.32, 0.32, 0.28), Color(0.97, 0.88, 0.73))
    _add_ellipsoid("Head", Vector3(0.0, 0.91, -0.57), Vector3(0.38, 0.38, 0.40), fur)
    _add_cone("EarLeft", Vector3(-0.23, 1.28, -0.58), 0.13, 0.48, fur)
    _add_cone("EarRight", Vector3(0.23, 1.28, -0.58), 0.13, 0.48, fur)
    _add_cone("Muzzle", Vector3(0.0, 0.78, -0.92), 0.14, 0.34, Color(0.98, 0.88, 0.72))
    _add_legs(fur, 0.30, 0.48)
    _add_ellipsoid("Tail", Vector3(0.0, 0.64, 0.86), Vector3(0.27, 0.28, 0.64), fur)
    _add_ellipsoid("TailTip", Vector3(0.0, 0.62, 1.20), Vector3(0.20, 0.21, 0.22), Color(0.98, 0.95, 0.88))
    _add_eyes()

func _build_squirrel() -> void:
    var fur := Color(0.57, 0.31, 0.16)
    _add_ellipsoid("Body", Vector3(0.0, 0.52, 0.0), Vector3(0.38, 0.52, 0.42), fur)
    _add_ellipsoid("Head", Vector3(0.0, 1.02, -0.18), Vector3(0.32, 0.32, 0.30), fur)
    _add_ellipsoid("Tail", Vector3(0.0, 1.00, 0.48), Vector3(0.34, 0.54, 0.25), fur, Vector3(-0.45, 0.0, 0.0))
    _add_ellipsoid("Belly", Vector3(0.0, 0.48, -0.25), Vector3(0.22, 0.30, 0.12), Color(0.91, 0.75, 0.56))
    _add_ellipsoid("TailLightTip", Vector3(0.0, 1.20, 0.62), Vector3(0.21, 0.30, 0.16), Color(0.91, 0.74, 0.58))
    _add_ellipsoid("EarLeft", Vector3(-0.20, 1.24, -0.18), Vector3(0.12, 0.18, 0.10), fur)
    _add_ellipsoid("EarRight", Vector3(0.20, 1.24, -0.18), Vector3(0.12, 0.18, 0.10), fur)
    _add_legs(fur, 0.22, 0.24)
    _add_eyes()

func _build_butterfly() -> void:
    var wing := Color(0.62, 0.48, 0.91)
    _add_ellipsoid("Body", Vector3(0.0, 0.62, 0.0), Vector3(0.09, 0.34, 0.10), Color(0.20, 0.16, 0.30))
    _add_ellipsoid("LeftWing", Vector3(-0.28, 0.72, 0.0), Vector3(0.32, 0.30, 0.08), wing)
    _add_ellipsoid("RightWing", Vector3(0.28, 0.72, 0.0), Vector3(0.32, 0.30, 0.08), Color(0.94, 0.52, 0.72))
    _add_ellipsoid("Head", Vector3(0.0, 0.91, -0.02), Vector3(0.13, 0.13, 0.13), Color(0.20, 0.16, 0.30))
    _add_ellipsoid("WingSpotLeft", Vector3(-0.33, 0.76, -0.055), Vector3(0.12, 0.12, 0.035), Color(1.0, 0.84, 0.52))
    _add_ellipsoid("WingSpotRight", Vector3(0.33, 0.76, -0.055), Vector3(0.12, 0.12, 0.035), Color(1.0, 0.84, 0.52))
    _add_cone("AntennaLeft", Vector3(-0.045, 1.10, -0.03), 0.018, 0.20, Color(0.20, 0.16, 0.30))
    _add_cone("AntennaRight", Vector3(0.045, 1.10, -0.03), 0.018, 0.20, Color(0.20, 0.16, 0.30))

func _add_eyes() -> void:
    _add_ellipsoid("EyeLeft", Vector3(-0.14, 0.98, -0.88), Vector3(0.055, 0.065, 0.035), Color(0.10, 0.08, 0.07))
    _add_ellipsoid("EyeRight", Vector3(0.14, 0.98, -0.88), Vector3(0.055, 0.065, 0.035), Color(0.10, 0.08, 0.07))

func _add_legs(color: Color, x_span: float, z_span: float) -> void:
    for x_side in [-1.0, 1.0]:
        for z_side in [-1.0, 1.0]:
            _add_ellipsoid(
                "Leg",
                Vector3(x_side * x_span, 0.20, z_side * z_span),
                Vector3(0.12, 0.28, 0.13),
                color
            )

func _add_ellipsoid(part_name: String, position: Vector3, size: Vector3, color: Color, rotation_value: Vector3 = Vector3.ZERO) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0
    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.scale = size
    mesh_instance.rotation = rotation_value
    mesh_instance.material_override = _make_material(color)
    _visual_root.add_child(mesh_instance)

func _add_cone(part_name: String, position: Vector3, radius: float, height: float, color: Color) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.0
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 8
    mesh_instance.mesh = mesh
    mesh_instance.position = position
    mesh_instance.material_override = _make_material(color)
    _visual_root.add_child(mesh_instance)

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
    return material

func get_interaction_prompt() -> String:
    if role == "companion":
        if _is_companion:
            return "Feed " + display_name if SaveManager.get_pet_food_count() > 0 and SaveManager.companion_needs_care(_companion_id) else "Visit " + display_name
        return "Adopt " + display_name
    if role == "farm":
        return "Feed " + display_name if SaveManager.get_animal_feed_count() > 0 else "Visit " + display_name
    return "Observe " + display_name

func interact() -> String:
    if role == "companion":
        if _is_companion:
            if not SaveManager.companion_needs_care(_companion_id):
                return display_name + " is full and happy. Spend some time together!"
            if SaveManager.feed_companion(_companion_id):
                return display_name + " enjoyed a snack! Pet food left: " + str(SaveManager.get_pet_food_count())
            return "You are out of pet snacks. " + display_name + " is happy to see you!"
        var record: Dictionary = SaveManager.adopt_animal(species_id, display_name)
        if record.is_empty():
            return "Your companion collection is full. You can care for up to 12 pets."
        _is_companion = true
        _companion_id = str(record.get("id", ""))
        display_name = str(record.get("name", display_name))
        add_to_group("adopted_companions")
        _ensure_nameplate()
        return "You adopted " + display_name + "! Your new friend will follow you around."

    if role == "farm":
        if SaveManager.feed_farm_animal(species_id):
            return display_name + " enjoyed some food! Farm feed left: " + str(SaveManager.get_animal_feed_count())
        return "You are out of animal feed. You can bring more later."

    var is_new_discovery := SaveManager.discover_animal(species_id)
    if is_new_discovery:
        return "New wildlife discovery: " + display_name + "! You earned 1 Diamond."
    return display_name + " is enjoying its natural habitat."

func _choose_wander_target() -> void:
    var angle := randf_range(0.0, TAU)
    var distance := randf_range(0.8, maxf(1.0, wander_radius))
    _wander_target = _origin + Vector3(cos(angle) * distance, 0.0, sin(angle) * distance)
    _wander_target.y = global_position.y
    _wander_timer = randf_range(2.0, 4.0)

func _update_wandering(delta: float) -> void:
    _wander_timer -= delta
    var distance := Vector2(global_position.x - _wander_target.x, global_position.z - _wander_target.z).length()
    if _wander_timer <= 0.0 or distance < 0.25:
        _set_animal_moving(false)
        _choose_wander_target()
        return

    _set_animal_moving(true)
    var direction := _wander_target - global_position
    direction.y = 0.0
    if direction.length_squared() <= 0.001:
        return
    _face_direction(direction, delta)
    var speed := move_speed * (0.65 if species_id == "butterfly" else 1.0)
    global_position = global_position.move_toward(_wander_target, speed * delta)

func _update_companion_follow(delta: float) -> void:
    if not is_instance_valid(owner_player):
        return

    var offset := Vector3(1.35, 0.0, 1.5)
    var target := owner_player.global_position + offset
    target.y = global_position.y
    var distance := global_position.distance_to(target)
    if distance > 2.2:
        _set_animal_moving(true)
        var direction := target - global_position
        _face_direction(direction, delta)
        global_position = global_position.move_toward(target, 3.1 * delta)
    else:
        _set_animal_moving(false)

func _face_direction(direction: Vector3, delta: float) -> void:
    if _visual_root == null or direction.length_squared() <= 0.001:
        return
    var target_angle := atan2(-direction.x, -direction.z)
    _visual_root.rotation.y = lerp_angle(_visual_root.rotation.y, target_angle, delta * 5.0)
