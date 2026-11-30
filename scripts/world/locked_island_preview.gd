extends Node3D

# This is a distant visual landmark only. It intentionally has no collision,
# interaction area, player spawn, transport point or playable terrain.
const CLIFF_COLOR := Color(0.36, 0.43, 0.42)
const ROCK_COLOR := Color(0.45, 0.48, 0.45)
const GRASS_COLOR := Color(0.27, 0.48, 0.29)
const TREE_COLOR := Color(0.13, 0.34, 0.21)
const HIGHLIGHT_COLOR := Color(0.42, 0.63, 0.34)
const BEACON_COLOR := Color(0.38, 0.82, 0.91)

func _ready() -> void:
    _create_island_silhouette()
    _create_hill()
    _create_tree_line()
    _create_locked_beacon()
    _create_distant_label()

func _create_island_silhouette() -> void:
    var lower_cliff := MeshInstance3D.new()
    var cliff_mesh := CylinderMesh.new()
    cliff_mesh.top_radius = 11.5
    cliff_mesh.bottom_radius = 15.5
    cliff_mesh.height = 10.0
    cliff_mesh.radial_segments = 48
    lower_cliff.mesh = cliff_mesh
    lower_cliff.position.y = 4.75
    lower_cliff.material_override = _make_material(CLIFF_COLOR, 0.96)
    add_child(lower_cliff)

    var upper_rock := MeshInstance3D.new()
    var upper_mesh := CylinderMesh.new()
    upper_mesh.top_radius = 11.4
    upper_mesh.bottom_radius = 11.8
    upper_mesh.height = 0.8
    upper_mesh.radial_segments = 48
    upper_rock.mesh = upper_mesh
    upper_rock.position.y = 10.15
    upper_rock.material_override = _make_material(ROCK_COLOR, 1.0)
    add_child(upper_rock)

    var grass_cap := MeshInstance3D.new()
    var grass_mesh := CylinderMesh.new()
    grass_mesh.top_radius = 10.7
    grass_mesh.bottom_radius = 11.4
    grass_mesh.height = 0.55
    grass_mesh.radial_segments = 48
    grass_cap.mesh = grass_mesh
    grass_cap.position.y = 10.8
    grass_cap.material_override = _make_material(GRASS_COLOR, 1.0)
    add_child(grass_cap)

    _create_cliff_rocks()

func _create_cliff_rocks() -> void:
    var rock_positions: Array[Vector2] = [
        Vector2(-10.5, -3.0),
        Vector2(-7.0, 7.0),
        Vector2(8.5, 6.0),
        Vector2(11.5, -2.0),
        Vector2(4.0, -10.0),
        Vector2(-3.5, -11.0)
    ]

    for index in rock_positions.size():
        var point := rock_positions[index]
        var rock := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radius = 1.7 + float(index % 3) * 0.35
        mesh.height = 2.2 + float(index % 2) * 0.4
        rock.mesh = mesh
        rock.position = Vector3(point.x, 10.35, point.y)
        rock.scale = Vector3(1.1, 0.85, 1.0)
        rock.material_override = _make_material(ROCK_COLOR, 1.0)
        add_child(rock)

func _create_hill() -> void:
    var hill := MeshInstance3D.new()
    var hill_mesh := CylinderMesh.new()
    hill_mesh.top_radius = 0.25
    hill_mesh.bottom_radius = 7.2
    hill_mesh.height = 8.5
    hill_mesh.radial_segments = 32
    hill.mesh = hill_mesh
    hill.position = Vector3(0.0, 15.25, -0.5)
    hill.material_override = _make_material(HIGHLIGHT_COLOR, 1.0)
    add_child(hill)

    var summit := MeshInstance3D.new()
    var summit_mesh := SphereMesh.new()
    summit_mesh.radius = 1.25
    summit_mesh.height = 2.2
    summit.mesh = summit_mesh
    summit.position = Vector3(0.0, 19.1, -0.5)
    summit.material_override = _make_material(GRASS_COLOR, 1.0)
    add_child(summit)

func _create_tree_line() -> void:
    var tree_positions: Array[Vector2] = [
        Vector2(-7.5, 1.0),
        Vector2(-5.0, 4.0),
        Vector2(-2.5, 6.0),
        Vector2(3.0, 5.8),
        Vector2(6.2, 3.0),
        Vector2(7.0, -2.0)
    ]

    for index in tree_positions.size():
        var point := tree_positions[index]
        var height := 3.0 + float(index % 3) * 0.45
        _create_distant_tree(Vector3(point.x, 10.95, point.y), height)

func _create_distant_tree(origin: Vector3, height: float) -> void:
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.10
    trunk_mesh.bottom_radius = 0.18
    trunk_mesh.height = height * 0.48
    trunk.mesh = trunk_mesh
    trunk.position = origin + Vector3(0.0, height * 0.24, 0.0)
    trunk.material_override = _make_material(CLIFF_COLOR, 1.0)
    add_child(trunk)

    var foliage := MeshInstance3D.new()
    var foliage_mesh := CylinderMesh.new()
    foliage_mesh.top_radius = 0.0
    foliage_mesh.bottom_radius = height * 0.25
    foliage_mesh.height = height * 0.72
    foliage_mesh.radial_segments = 8
    foliage.mesh = foliage_mesh
    foliage.position = origin + Vector3(0.0, height * 0.68, 0.0)
    foliage.material_override = _make_material(TREE_COLOR, 1.0)
    add_child(foliage)

func _create_locked_beacon() -> void:
    var beacon := MeshInstance3D.new()
    var beacon_mesh := CylinderMesh.new()
    beacon_mesh.top_radius = 0.18
    beacon_mesh.bottom_radius = 0.35
    beacon_mesh.height = 5.0
    beacon_mesh.radial_segments = 8
    beacon.mesh = beacon_mesh
    beacon.position = Vector3(0.0, 13.3, 8.0)
    beacon.material_override = _make_material(BEACON_COLOR, 0.35, true)
    add_child(beacon)

    var beacon_top := MeshInstance3D.new()
    var top_mesh := SphereMesh.new()
    top_mesh.radius = 0.75
    top_mesh.height = 1.5
    beacon_top.mesh = top_mesh
    beacon_top.position = Vector3(0.0, 16.0, 8.0)
    beacon_top.material_override = _make_material(BEACON_COLOR, 0.25, true)
    add_child(beacon_top)

    var lock_body := MeshInstance3D.new()
    var lock_mesh := BoxMesh.new()
    lock_mesh.size = Vector3(1.8, 1.4, 0.5)
    lock_body.mesh = lock_mesh
    lock_body.position = Vector3(0.0, 18.1, 8.0)
    lock_body.material_override = _make_material(Color(0.94, 0.78, 0.40), 0.45, true)
    add_child(lock_body)

    var shackle := MeshInstance3D.new()
    var shackle_mesh := TorusMesh.new()
    shackle_mesh.inner_radius = 0.42
    shackle_mesh.outer_radius = 0.62
    shackle.mesh = shackle_mesh
    shackle.position = Vector3(0.0, 19.1, 8.0)
    shackle.rotation_degrees.x = 90.0
    shackle.material_override = _make_material(Color(0.94, 0.78, 0.40), 0.4, true)
    add_child(shackle)

func _create_distant_label() -> void:
    var title := Label3D.new()
    title.text = "ISLAND 02"
    title.position = Vector3(0.0, 23.0, 7.5)
    title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    title.fixed_size = true
    title.font_size = 48
    title.pixel_size = 0.025
    title.modulate = Color(1.0, 1.0, 1.0, 1.0)
    title.outline_size = 12
    title.outline_modulate = Color(0.07, 0.16, 0.18, 1.0)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(title)

    var status := Label3D.new()
    status.text = "LOCKED"
    status.position = Vector3(0.0, 21.2, 7.5)
    status.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    status.fixed_size = true
    status.font_size = 30
    status.pixel_size = 0.025
    status.modulate = Color(1.0, 0.88, 0.52, 1.0)
    status.outline_size = 10
    status.outline_modulate = Color(0.07, 0.16, 0.18, 1.0)
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(status)

func _make_material(color: Color, roughness_value: float, emissive: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness_value
    if emissive:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 0.65
    return material
