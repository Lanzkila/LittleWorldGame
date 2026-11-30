extends Area3D

@export var npc_id: String = "npc"
@export var display_name: String = "Island Friend"
@export_multiline var greeting: String = "Hello! It is lovely to see you."
@export var quest_ids: Array[String] = []
@export var shirt_color: Color = Color(0.24, 0.58, 0.72)
@export var hair_color: Color = Color(0.24, 0.17, 0.12)
@export var skin_color: Color = Color(0.82, 0.61, 0.46)

func _ready() -> void:
    add_to_group("interactable")
    collision_layer = 1
    collision_mask = 2
    monitoring = true
    monitorable = true
    _create_interaction_shape()
    _build_visual()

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
    var target_count := max(1, int(definition.get("target_count", 1)))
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
    add_child(visual)

    _add_box(visual, "Body", Vector3(0.0, 1.00, 0.0), Vector3(0.74, 0.88, 0.42), shirt_color)
    _add_box(visual, "LeftArm", Vector3(-0.49, 0.98, 0.0), Vector3(0.22, 0.78, 0.24), shirt_color, Vector3(0.0, 0.0, -0.12))
    _add_box(visual, "RightArm", Vector3(0.49, 0.98, 0.0), Vector3(0.22, 0.78, 0.24), shirt_color, Vector3(0.0, 0.0, 0.12))
    _add_box(visual, "LeftLeg", Vector3(-0.20, 0.34, 0.02), Vector3(0.25, 0.68, 0.30), Color(0.20, 0.25, 0.34))
    _add_box(visual, "RightLeg", Vector3(0.20, 0.34, 0.02), Vector3(0.25, 0.68, 0.30), Color(0.20, 0.25, 0.34))
    _add_sphere(visual, "Head", Vector3(0.0, 1.68, -0.02), Vector3(0.48, 0.54, 0.44), skin_color)
    _add_sphere(visual, "Hair", Vector3(0.0, 1.92, 0.03), Vector3(0.51, 0.28, 0.47), hair_color)
    _add_sphere(visual, "HairBack", Vector3(0.0, 1.64, 0.22), Vector3(0.46, 0.48, 0.28), hair_color)

    var nameplate := Label3D.new()
    nameplate.name = "Nameplate"
    nameplate.text = display_name
    nameplate.position = Vector3(0.0, 2.35, 0.0)
    nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    nameplate.fixed_size = true
    nameplate.font_size = 28
    nameplate.pixel_size = 0.012
    nameplate.outline_size = 8
    nameplate.outline_modulate = Color(0.08, 0.12, 0.12, 1.0)
    visual.add_child(nameplate)

func _add_box(parent: Node3D, part_name: String, part_position: Vector3, part_size: Vector3, color: Color, rotation_value: Vector3 = Vector3.ZERO) -> void:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = part_size
    mesh_instance.mesh = mesh
    mesh_instance.position = part_position
    mesh_instance.rotation = rotation_value
    mesh_instance.material_override = _make_material(color)
    parent.add_child(mesh_instance)

func _add_sphere(parent: Node3D, part_name: String, part_position: Vector3, part_size: Vector3, color: Color) -> void:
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
    material.roughness = 0.95
    return material
