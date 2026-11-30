extends Area3D

var plot_id: String = "garden_plot"
var plot_name: String = "Garden Plot"

func _ready() -> void:
    add_to_group("interactable")
    collision_layer = 1
    collision_mask = 1
    monitoring = true
    monitorable = true
    _build_plot()
    _refresh_crop_visual()

func get_interaction_prompt() -> String:
    var state := SaveManager.get_garden_plot_state(plot_id)
    var crop_id := str(state.get("crop_id", ""))
    if crop_id.is_empty():
        var seed_id := SaveManager.get_selected_seed()
        if seed_id.is_empty():
            return plot_name + " — No seeds"
        return plot_name + " — Plant " + SaveManager.get_seed_display_name(seed_id)

    var definition := SaveManager.get_plant_definition(crop_id)
    var crop_name := str(definition.get("name", crop_id.capitalize()))
    var water_count := int(state.get("water_count", 0))
    var required_waterings: int = maxi(1, int(definition.get("waterings_to_harvest", 2)))
    if water_count >= required_waterings:
        return plot_name + " — Harvest " + crop_name
    return plot_name + " — Water " + crop_name + " (%d/%d)" % [water_count, required_waterings]

func interact() -> String:
    var state := SaveManager.get_garden_plot_state(plot_id)
    var crop_id := str(state.get("crop_id", ""))

    if crop_id.is_empty():
        var seed_id := SaveManager.get_selected_seed()
        crop_id = SaveManager.get_crop_id_for_seed(seed_id)
        if seed_id.is_empty() or crop_id.is_empty():
            return "You do not have any seeds yet. Check Garden & Inventory."
        if not SaveManager.plant_garden_plot(plot_id, crop_id):
            return "This plot could not be planted. Check your seed count."
        _refresh_crop_visual()
        var planted_definition := SaveManager.get_plant_definition(crop_id)
        var planted_name := str(planted_definition.get("name", crop_id.capitalize()))
        return "You planted %s. Water this plot twice to help it grow." % planted_name

    var definition := SaveManager.get_plant_definition(crop_id)
    if definition.is_empty():
        return "This crop could not be found in the plant catalog."

    var crop_name := str(definition.get("name", crop_id.capitalize()))
    var water_count := int(state.get("water_count", 0))
    var required_waterings: int = maxi(1, int(definition.get("waterings_to_harvest", 2)))

    if water_count < required_waterings:
        if not SaveManager.water_garden_plot(plot_id):
            return "This crop does not need more water right now."
        _refresh_crop_visual()
        var new_water_count := water_count + 1
        if new_water_count >= required_waterings:
            return "%s is ready! Come back to harvest it." % crop_name
        return "You watered %s (%d/%d). Give it one more watering." % [
            crop_name,
            new_water_count,
            required_waterings
        ]

    var harvested_amount := SaveManager.harvest_garden_plot(plot_id)
    if harvested_amount <= 0:
        return "This crop is not ready to harvest yet."
    _refresh_crop_visual()
    var produce_name := str(definition.get("produce_id", crop_id)).replace("_", " ").capitalize()
    var coin_reward := harvested_amount * 2
    return "You harvested %d %s and earned %d Coins!" % [
        harvested_amount,
        produce_name,
        coin_reward
    ]

func _build_plot() -> void:
    var soil := MeshInstance3D.new()
    var soil_mesh := BoxMesh.new()
    soil_mesh.size = Vector3(2.3, 0.18, 1.5)
    soil.mesh = soil_mesh
    soil.material_override = _make_material(Color(0.34, 0.22, 0.13))
    add_child(soil)

    var soil_mound := MeshInstance3D.new()
    var mound_mesh := SphereMesh.new()
    mound_mesh.radius = 0.5
    mound_mesh.height = 1.0
    soil_mound.mesh = mound_mesh
    soil_mound.scale = Vector3(2.08, 0.12, 1.26)
    soil_mound.position.y = 0.095
    soil_mound.material_override = _make_material(Color(0.27, 0.16, 0.09))
    add_child(soil_mound)

    var inner_soil := MeshInstance3D.new()
    var inner_soil_mesh := BoxMesh.new()
    inner_soil_mesh.size = Vector3(2.08, 0.055, 1.24)
    inner_soil.mesh = inner_soil_mesh
    inner_soil.position.y = 0.105
    inner_soil.material_override = _make_material(Color(0.40, 0.27, 0.16))
    add_child(inner_soil)

    _add_border_piece(Vector3(2.48, 0.18, 0.14), Vector3(0.0, -0.06, -0.81))
    _add_border_piece(Vector3(2.48, 0.18, 0.14), Vector3(0.0, -0.06, 0.81))
    _add_border_piece(Vector3(0.14, 0.18, 1.5), Vector3(-1.18, -0.06, 0.0))
    _add_border_piece(Vector3(0.14, 0.18, 1.5), Vector3(1.18, -0.06, 0.0))

    for rail_z in [-0.81, 0.81]:
        var rail_highlight := MeshInstance3D.new()
        var rail_mesh := BoxMesh.new()
        rail_mesh.size = Vector3(2.32, 0.035, 0.025)
        rail_highlight.mesh = rail_mesh
        rail_highlight.position = Vector3(0.0, 0.035, rail_z - 0.012)
        rail_highlight.material_override = _make_material(Color(0.72, 0.53, 0.32))
        add_child(rail_highlight)

    var interaction_shape := CollisionShape3D.new()
    var interaction_box := BoxShape3D.new()
    interaction_box.size = Vector3(2.7, 1.5, 1.9)
    interaction_shape.shape = interaction_box
    interaction_shape.position = Vector3(0.0, 0.7, 0.0)
    add_child(interaction_shape)

func _add_border_piece(piece_size: Vector3, piece_position: Vector3) -> void:
    var border := MeshInstance3D.new()
    var border_mesh := BoxMesh.new()
    border_mesh.size = piece_size
    border.mesh = border_mesh
    border.position = piece_position
    border.material_override = _make_material(Color(0.48, 0.31, 0.18))
    add_child(border)

func _refresh_crop_visual() -> void:
    var existing := get_node_or_null("CropVisual")
    if existing != null:
        existing.free()

    var state := SaveManager.get_garden_plot_state(plot_id)
    var crop_id := str(state.get("crop_id", ""))
    if crop_id.is_empty():
        return

    var definition := SaveManager.get_plant_definition(crop_id)
    if definition.is_empty():
        return

    var water_count := int(state.get("water_count", 0))
    var required_waterings: int = maxi(1, int(definition.get("waterings_to_harvest", 2)))
    var stage := clampi(1 + water_count, 1, required_waterings + 1)

    var visual := Node3D.new()
    visual.name = "CropVisual"
    visual.position = Vector3(0.0, 0.13, 0.0)
    add_child(visual)

    var stem_height := 0.24 + float(stage - 1) * 0.16
    var stem := MeshInstance3D.new()
    var stem_mesh := CylinderMesh.new()
    stem_mesh.top_radius = 0.045
    stem_mesh.bottom_radius = 0.075
    stem_mesh.height = stem_height
    stem_mesh.radial_segments = 6
    stem.mesh = stem_mesh
    stem.position.y = stem_height * 0.5
    stem.material_override = _make_material(Color(0.20, 0.48, 0.20))
    visual.add_child(stem)

    var leaf_count := 2 + stage
    for index in leaf_count:
        var angle := TAU * float(index) / float(leaf_count)
        var leaf := MeshInstance3D.new()
        var leaf_mesh := SphereMesh.new()
        leaf_mesh.radius = 0.20
        leaf_mesh.height = 0.22
        leaf.mesh = leaf_mesh
        leaf.scale = Vector3(1.0, 0.45, 1.8)
        leaf.position = Vector3(cos(angle) * 0.16, stem_height * 0.72, sin(angle) * 0.16)
        leaf.rotation.y = angle
        leaf.material_override = _make_material(Color(0.25, 0.58, 0.25))
        visual.add_child(leaf)

    if stage >= required_waterings + 1:
        var fruit_color := _get_crop_color(crop_id)
        var is_flower := str(definition.get("category", "")) == "flower"
        if is_flower:
            var petal_color := Color(0.98, 0.94, 0.80) if crop_id == "daisy" else Color(1.0, 0.72, 0.18)
            for petal_index in range(8):
                var angle := TAU * float(petal_index) / 8.0
                var petal := MeshInstance3D.new()
                var petal_mesh := SphereMesh.new()
                petal_mesh.radius = 0.5
                petal_mesh.height = 1.0
                petal.mesh = petal_mesh
                petal.scale = Vector3(0.11, 0.075, 0.19)
                petal.position = Vector3(cos(angle) * 0.13, stem_height + 0.12, sin(angle) * 0.13)
                petal.rotation.y = -angle
                petal.material_override = _make_material(petal_color)
                visual.add_child(petal)

            var flower_center := MeshInstance3D.new()
            var center_mesh := SphereMesh.new()
            center_mesh.radius = 0.11
            center_mesh.height = 0.14
            flower_center.mesh = center_mesh
            flower_center.position.y = stem_height + 0.14
            flower_center.material_override = _make_material(
                Color(0.94, 0.65, 0.17) if crop_id == "daisy" else Color(0.52, 0.30, 0.12)
            )
            visual.add_child(flower_center)
        else:
            var fruit_count := 3 if crop_id == "strawberry" else 2
            for index in fruit_count:
                var fruit := MeshInstance3D.new()
                var fruit_mesh := SphereMesh.new()
                fruit_mesh.radius = 0.17 if stage < 3 else 0.23
                fruit_mesh.height = fruit_mesh.radius * 2.0
                fruit_mesh.radial_segments = 12
                fruit_mesh.rings = 6
                fruit.mesh = fruit_mesh
                var angle := TAU * float(index) / float(fruit_count)
                fruit.position = Vector3(cos(angle) * 0.16, stem_height + 0.05, sin(angle) * 0.16)
                fruit.material_override = _make_material(fruit_color)
                visual.add_child(fruit)

func _get_crop_color(crop_id: String) -> Color:
    match crop_id:
        "carrot":
            return Color(1.0, 0.43, 0.12)
        "tomato":
            return Color(0.88, 0.16, 0.14)
        "strawberry":
            return Color(0.92, 0.20, 0.38)
        "sunflower":
            return Color(1.0, 0.76, 0.12)
        "daisy":
            return Color(0.96, 0.95, 0.82)
        _:
            return Color(0.86, 0.55, 0.25)

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.94
    return material
