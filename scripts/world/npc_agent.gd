extends Area3D

@export var npc_id: String = "npc"
@export var display_name: String = "Island Friend"
@export_multiline var greeting: String = "Hello! It is lovely to see you."
@export var quest_ids: Array = []
@export var shirt_color: Color = Color(0.24, 0.58, 0.72)
@export var hair_color: Color = Color(0.24, 0.17, 0.12)
@export var skin_color: Color = Color(0.82, 0.61, 0.46)

const GOBKIT_CHARACTER_ROOT: String = "res://assets/external/gobkit/characters/"
const GOBKIT_NPC_MODELS: Dictionary = {
    "mira": "FarmOwner",
    "kai": "FarmHand"
}

var _visual_root: Node3D
var _npc_animation_player: AnimationPlayer
var _current_npc_animation: String = ""
var _idle_clock: float = 0.0

func _ready() -> void:
    add_to_group("interactable")
    collision_layer = 1
    collision_mask = 2
    monitoring = true
    monitorable = true
    _create_interaction_shape()
    _build_visual()

func _process(delta: float) -> void:
    if not is_instance_valid(_visual_root):
        return
    _idle_clock += delta
    _visual_root.position.y = sin(_idle_clock * 1.7) * 0.022
    _visual_root.rotation.y = sin(_idle_clock * 0.75) * 0.035
    if _npc_animation_player != null:
        return

    var idle_sway := sin(_idle_clock * 1.9) * 0.055
    var left_arm := _visual_root.get_node_or_null("LeftArm") as MeshInstance3D
    var right_arm := _visual_root.get_node_or_null("RightArm") as MeshInstance3D
    var left_leg := _visual_root.get_node_or_null("LeftLeg") as MeshInstance3D
    var right_leg := _visual_root.get_node_or_null("RightLeg") as MeshInstance3D
    if is_instance_valid(left_arm):
        left_arm.rotation.x = idle_sway
    if is_instance_valid(right_arm):
        right_arm.rotation.x = -idle_sway
    if is_instance_valid(left_leg):
        left_leg.rotation.x = sin(_idle_clock * 1.9 + PI) * 0.018
    if is_instance_valid(right_leg):
        right_leg.rotation.x = sin(_idle_clock * 1.9) * 0.018

func get_interaction_prompt() -> String:
    return "Talk to " + display_name

func interact() -> String:
    for quest_id in quest_ids:
        if SaveManager.get_quest_status(quest_id) == "active":
            return _describe_active_quest(quest_id)

    for quest_id in quest_ids:
        if SaveManager.get_quest_status(quest_id) != "available":
            continue
        var definition := SaveManager.get_quest_definition(quest_id)
        if definition.is_empty():
            continue
        if SaveManager.start_quest(quest_id):
            return "%s: %s\n\nNew optional quest: %s\n%s" % [
                display_name,
                greeting,
                str(definition.get("name", "Island Task")),
                str(definition.get("objective", definition.get("description", "")))
            ]

    return "%s: %s\n\nYou have completed all the little tasks I had for you. Thank you for helping our island!" % [
        display_name,
        greeting
    ]

func _describe_active_quest(quest_id: String) -> String:
    var definition := SaveManager.get_quest_definition(quest_id)
    if definition.is_empty():
        return greeting
    var records := SaveManager.get_quest_records()
    var progress := 0
    var target_count: int = maxi(1, int(definition.get("target_count", 1)))
    for record in records:
        if str(record.get("id", "")) == quest_id:
            progress = int(record.get("progress", 0))
            target_count = int(record.get("target_count", target_count))
            break
    return "%s: %s\n\n%s\nProgress: %d/%d" % [
        display_name,
        greeting,
        str(definition.get("objective", definition.get("description", ""))),
        progress,
        target_count
    ]

func _create_interaction_shape() -> void:
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 1.65
    collision.shape = shape
    collision.position = Vector3(0.0, 0.95, 0.0)
    add_child(collision)

func _build_visual() -> void:
    var visual := Node3D.new()
    visual.name = "NPCVisual"
    _visual_root = visual
    add_child(visual)

    if _build_animated_npc_model(visual):
        _add_nameplate(visual)
        return

    _build_procedural_visual(visual)

func _build_animated_npc_model(visual: Node3D) -> bool:
    var model_name: String = str(GOBKIT_NPC_MODELS.get(npc_id, ""))
    if model_name.is_empty():
        return false

    var model_path := GOBKIT_CHARACTER_ROOT + model_name + ".glb"
    var packed_scene := ResourceLoader.load(model_path) as PackedScene
    if packed_scene == null:
        push_warning("Gobkit NPC model is missing or could not be imported: " + model_path)
        return false

    var model_instance := packed_scene.instantiate() as Node3D
    if model_instance == null:
        push_warning("Gobkit NPC root is not Node3D: " + model_path)
        return false

    var animation_player := _find_npc_animation_player(model_instance)
    if animation_player == null or animation_player.get_animation_list().is_empty():
        push_warning("Gobkit NPC has no usable AnimationPlayer clips: " + model_path)
        model_instance.free()
        return false

    model_instance.name = "AnimatedNPCModel"
    model_instance.scale = Vector3.ONE
    # Little World's NPC artwork faces -Z; Gobkit character models are authored +Z.
    model_instance.rotation.y = PI
    visual.add_child(model_instance)

    _npc_animation_player = animation_player
    _play_npc_animation(["Idle"])
    return true

func _find_npc_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_npc_animation_player(child)
        if found != null:
            return found
    return null

func _play_npc_animation(preferred_names: Array[String]) -> void:
    if _npc_animation_player == null:
        return
    var available := _npc_animation_player.get_animation_list()
    for preferred_name in preferred_names:
        var expected := preferred_name.to_lower()
        for clip_name in available:
            var normalized := str(clip_name).to_lower()
            var separator := maxi(normalized.rfind("|"), normalized.rfind("/"))
            if separator >= 0:
                normalized = normalized.substr(separator + 1)
            if normalized == expected:
                if _current_npc_animation != str(clip_name):
                    _npc_animation_player.play(str(clip_name))
                    _current_npc_animation = str(clip_name)
                return

func _add_nameplate(visual: Node3D) -> void:
    var nameplate := Label3D.new()
    nameplate.name = "Nameplate"
    nameplate.text = display_name
    nameplate.position = Vector3(0.0, 2.58, 0.0)
    nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    nameplate.fixed_size = true
    nameplate.font_size = 30
    nameplate.pixel_size = 0.011
    nameplate.modulate = Color(1.0, 0.98, 0.88)
    nameplate.outline_size = 10
    nameplate.outline_modulate = Color(0.08, 0.12, 0.12, 1.0)
    visual.add_child(nameplate)

func _build_procedural_visual(visual: Node3D) -> void:
    # Rounded proportions replace the old cuboid Roblox-like body and limbs.
    _add_capsule(visual, "Body", Vector3(0.0, 1.12, 0.0), 0.39, 1.04, shirt_color)
    _add_capsule(visual, "LeftArm", Vector3(-0.46, 1.05, 0.0), 0.15, 0.82, shirt_color, Vector3(0.0, 0.0, -0.22))
    _add_capsule(visual, "RightArm", Vector3(0.46, 1.05, 0.0), 0.15, 0.82, shirt_color, Vector3(0.0, 0.0, 0.22))
    _add_capsule(visual, "LeftLeg", Vector3(-0.18, 0.37, 0.02), 0.15, 0.70, Color(0.22, 0.27, 0.36))
    _add_capsule(visual, "RightLeg", Vector3(0.18, 0.37, 0.02), 0.15, 0.70, Color(0.22, 0.27, 0.36))
    _add_ellipsoid(visual, "LeftShoe", Vector3(-0.17, 0.11, -0.08), Vector3(0.19, 0.12, 0.28), Color(0.34, 0.25, 0.19))
    _add_ellipsoid(visual, "RightShoe", Vector3(0.17, 0.11, -0.08), Vector3(0.19, 0.12, 0.28), Color(0.34, 0.25, 0.19))

    _add_ellipsoid(visual, "Head", Vector3(0.0, 1.83, -0.015), Vector3(0.48, 0.53, 0.45), skin_color)
    _add_ellipsoid(visual, "HairCap", Vector3(0.0, 2.08, 0.035), Vector3(0.51, 0.29, 0.48), hair_color)
    _add_ellipsoid(visual, "HairBack", Vector3(0.0, 1.72, 0.20), Vector3(0.45, 0.44, 0.30), hair_color)
    _add_ellipsoid(visual, "HairLockLeft", Vector3(-0.39, 1.84, -0.03), Vector3(0.13, 0.31, 0.16), hair_color)
    _add_ellipsoid(visual, "HairLockRight", Vector3(0.39, 1.84, -0.03), Vector3(0.13, 0.31, 0.16), hair_color)

    _add_ellipsoid(visual, "EyeWhiteLeft", Vector3(-0.15, 1.90, -0.405), Vector3(0.08, 0.10, 0.04), Color(1.0, 0.97, 0.88))
    _add_ellipsoid(visual, "EyeWhiteRight", Vector3(0.15, 1.90, -0.405), Vector3(0.08, 0.10, 0.04), Color(1.0, 0.97, 0.88))
    _add_ellipsoid(visual, "PupilLeft", Vector3(-0.15, 1.89, -0.438), Vector3(0.042, 0.060, 0.03), Color(0.12, 0.09, 0.08))
    _add_ellipsoid(visual, "PupilRight", Vector3(0.15, 1.89, -0.438), Vector3(0.042, 0.060, 0.03), Color(0.12, 0.09, 0.08))
    _add_ellipsoid(visual, "EyeHighlightLeft", Vector3(-0.165, 1.914, -0.456), Vector3(0.022, 0.025, 0.018), Color.WHITE)
    _add_ellipsoid(visual, "EyeHighlightRight", Vector3(0.135, 1.914, -0.456), Vector3(0.022, 0.025, 0.018), Color.WHITE)
    _add_ellipsoid(visual, "CheekLeft", Vector3(-0.255, 1.76, -0.355), Vector3(0.12, 0.06, 0.035), Color(0.94, 0.52, 0.48))
    _add_ellipsoid(visual, "CheekRight", Vector3(0.255, 1.76, -0.355), Vector3(0.12, 0.06, 0.035), Color(0.94, 0.52, 0.48))
    _add_ellipsoid(visual, "Nose", Vector3(0.0, 1.75, -0.444), Vector3(0.055, 0.045, 0.035), skin_color.darkened(0.06))
    _add_ellipsoid(visual, "Mouth", Vector3(0.0, 1.68, -0.432), Vector3(0.10, 0.025, 0.018), Color(0.35, 0.16, 0.14))
    _add_ellipsoid(visual, "Collar", Vector3(0.0, 1.52, -0.31), Vector3(0.36, 0.11, 0.10), Color(0.96, 0.88, 0.70))
    var sleeve_trim_color := shirt_color.lightened(0.20)
    _add_ellipsoid(visual, "LeftSleeveTrim", Vector3(-0.46, 0.77, -0.015), Vector3(0.17, 0.09, 0.16), sleeve_trim_color)
    _add_ellipsoid(visual, "RightSleeveTrim", Vector3(0.46, 0.77, -0.015), Vector3(0.17, 0.09, 0.16), sleeve_trim_color)
    _add_ellipsoid(visual, "WaistBelt", Vector3(0.0, 0.76, -0.02), Vector3(0.36, 0.07, 0.34), Color(0.39, 0.27, 0.17))
    _add_ellipsoid(visual, "BeltBuckle", Vector3(0.0, 0.76, -0.365), Vector3(0.09, 0.08, 0.035), Color(0.91, 0.72, 0.36))

    if npc_id == "mira":
        _add_ellipsoid(visual, "GardenApron", Vector3(0.0, 0.82, -0.32), Vector3(0.31, 0.40, 0.075), Color(0.94, 0.83, 0.64))
        _add_ellipsoid(visual, "ApronPocket", Vector3(0.0, 0.78, -0.397), Vector3(0.15, 0.11, 0.025), Color(0.74, 0.57, 0.39))
        _add_ellipsoid(visual, "ApronStitch", Vector3(0.0, 0.98, -0.398), Vector3(0.22, 0.018, 0.018), Color(0.98, 0.91, 0.77))
        _add_ellipsoid(visual, "GardenHatBrim", Vector3(0.0, 2.24, 0.0), Vector3(0.65, 0.075, 0.60), Color(0.83, 0.68, 0.43))
        _add_ellipsoid(visual, "GardenHatCrown", Vector3(0.0, 2.36, 0.035), Vector3(0.40, 0.23, 0.39), Color(0.91, 0.78, 0.55))
        _add_ellipsoid(visual, "HatFlower", Vector3(-0.24, 2.35, -0.23), Vector3(0.12, 0.12, 0.08), Color(0.96, 0.57, 0.65))
        _add_ellipsoid(visual, "SeedPouch", Vector3(0.27, 0.78, -0.30), Vector3(0.17, 0.21, 0.12), Color(0.63, 0.43, 0.25))
    else:
        _add_ellipsoid(visual, "ExplorerPack", Vector3(0.0, 1.08, 0.29), Vector3(0.35, 0.42, 0.20), Color(0.44, 0.35, 0.24))
        _add_ellipsoid(visual, "PackStrapLeft", Vector3(-0.22, 1.19, -0.30), Vector3(0.075, 0.42, 0.05), Color(0.63, 0.48, 0.30))
        _add_ellipsoid(visual, "PackStrapRight", Vector3(0.22, 1.19, -0.30), Vector3(0.075, 0.42, 0.05), Color(0.63, 0.48, 0.30))
        _add_ellipsoid(visual, "ExplorerScarf", Vector3(0.0, 1.51, -0.32), Vector3(0.39, 0.12, 0.09), Color(0.91, 0.66, 0.38))
        _add_ellipsoid(visual, "ScarfTail", Vector3(0.24, 1.33, -0.34), Vector3(0.10, 0.25, 0.06), Color(0.91, 0.66, 0.38))

    var nameplate := Label3D.new()
    nameplate.name = "Nameplate"
    nameplate.text = display_name
    nameplate.position = Vector3(0.0, 2.58, 0.0)
    nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    nameplate.fixed_size = true
    nameplate.font_size = 30
    nameplate.pixel_size = 0.011
    nameplate.modulate = Color(1.0, 0.98, 0.88)
    nameplate.outline_size = 10
    nameplate.outline_modulate = Color(0.08, 0.12, 0.12, 1.0)
    visual.add_child(nameplate)
func _add_capsule(
    parent: Node3D,
    part_name: String,
    part_position: Vector3,
    radius: float,
    height: float,
    color: Color,
    rotation_value: Vector3 = Vector3.ZERO
) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh_instance.mesh = mesh
    mesh_instance.position = part_position
    mesh_instance.rotation = rotation_value
    mesh_instance.material_override = _make_material(color)
    parent.add_child(mesh_instance)

func _add_ellipsoid(
    parent: Node3D,
    part_name: String,
    part_position: Vector3,
    part_size: Vector3,
    color: Color
) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0
    mesh_instance.mesh = mesh
    mesh_instance.scale = part_size
    mesh_instance.position = part_position
    mesh_instance.material_override = _make_material(color)
    parent.add_child(mesh_instance)

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.80
    return material
