extends Node3D
class_name CityChunkStreamer

const CHUNK_SIZE: float = 256.0
const LOAD_RADIUS: int = 2
const BUILDING_PALETTE: Array[Color] = [
    Color(0.68, 0.63, 0.54),
    Color(0.73, 0.70, 0.61),
    Color(0.58, 0.62, 0.61),
    Color(0.76, 0.68, 0.56),
    Color(0.61, 0.57, 0.50),
    Color(0.69, 0.72, 0.68)
]

var _map_chunks: Dictionary = {}
var _loaded_chunks: Dictionary = {}
var _pending_chunk_ids: Array[String] = []
var _player: Node3D
var _last_center_chunk: Vector2i = Vector2i(2147483647, 2147483647)
var _road_material: StandardMaterial3D
var _building_materials: Array[StandardMaterial3D] = []


func _ready() -> void:
    _road_material = StandardMaterial3D.new()
    _road_material.albedo_color = Color(0.105, 0.115, 0.12)
    _road_material.roughness = 0.96
    _road_material.cull_mode = BaseMaterial3D.CULL_DISABLED

    for tint in BUILDING_PALETTE:
        var material := StandardMaterial3D.new()
        material.albedo_color = tint
        material.roughness = 0.91
        material.cull_mode = BaseMaterial3D.CULL_DISABLED
        _building_materials.append(material)


func configure(map_data: Dictionary, player: Node3D) -> bool:
    if player == null or not is_instance_valid(player):
        push_error("CityChunkStreamer requires a valid player node.")
        return false

    var map_chunk_size := float(map_data.get("chunk_size", 0.0))
    if not is_equal_approx(map_chunk_size, CHUNK_SIZE):
        push_error("City map chunk size does not match the runtime streamer.")
        return false

    var chunks: Variant = map_data.get("chunks", {})
    if not chunks is Dictionary or chunks.is_empty():
        push_error("City map does not contain streamable chunks.")
        return false

    _map_chunks = chunks
    _player = player
    _last_center_chunk = Vector2i(2147483647, 2147483647)
    _pending_chunk_ids.clear()
    _refresh_streaming()
    set_process(true)
    return true


func _process(_delta: float) -> void:
    if not is_instance_valid(_player):
        set_process(false)
        return

    var center := _world_to_chunk(_player.global_position)
    if center != _last_center_chunk:
        _refresh_streaming()

    # Build only one chunk per frame. This avoids a large one-frame spike on Android.
    if not _pending_chunk_ids.is_empty():
        var chunk_id := _pending_chunk_ids.pop_front()
        if not _loaded_chunks.has(chunk_id) and _map_chunks.has(chunk_id):
            _create_chunk(chunk_id, _map_chunks[chunk_id])


func get_debug_stats() -> Dictionary:
    var road_total := 0
    var building_total := 0
    for chunk_value in _map_chunks.values():
        if not chunk_value is Dictionary:
            continue
        var roads: Variant = chunk_value.get("roads", [])
        var buildings: Variant = chunk_value.get("buildings", [])
        if roads is Array:
            road_total += roads.size()
        if buildings is Array:
            building_total += buildings.size()
    return {
        "source_chunks": _map_chunks.size(),
        "loaded_chunks": _loaded_chunks.size(),
        "road_segments": road_total,
        "buildings": building_total
    }


func _world_to_chunk(world_position: Vector3) -> Vector2i:
    return Vector2i(
        floori(world_position.x / CHUNK_SIZE),
        floori(world_position.z / CHUNK_SIZE)
    )


func _refresh_streaming() -> void:
    if not is_instance_valid(_player):
        return

    var center := _world_to_chunk(_player.global_position)
    _last_center_chunk = center

    var desired: Dictionary = {}
    for radius in range(LOAD_RADIUS + 1):
        for offset_x in range(-radius, radius + 1):
            for offset_z in range(-radius, radius + 1):
                if maxi(abs(offset_x), abs(offset_z)) != radius:
                    continue
                var chunk_id := "%d_%d" % [center.x + offset_x, center.y + offset_z]
                if _map_chunks.has(chunk_id):
                    desired[chunk_id] = true

    for existing_id in _loaded_chunks.keys():
        if not desired.has(existing_id) and _is_outside_retention(existing_id, center):
            var existing_node: Node3D = _loaded_chunks[existing_id]
            if is_instance_valid(existing_node):
                existing_node.queue_free()
            _loaded_chunks.erase(existing_id)

    _pending_chunk_ids.clear()
    for candidate_id in desired.keys():
        if not _loaded_chunks.has(candidate_id):
            _pending_chunk_ids.append(str(candidate_id))


func _is_outside_retention(chunk_id: String, center: Vector2i) -> bool:
    var parts := chunk_id.split("_")
    if parts.size() != 2:
        return true
    var cx := int(parts[0])
    var cz := int(parts[1])
    return maxi(abs(cx - center.x), abs(cz - center.y)) > LOAD_RADIUS + 1


func _create_chunk(chunk_id: String, chunk_value: Variant) -> void:
    if not chunk_value is Dictionary:
        push_warning("Skipping malformed city chunk: " + chunk_id)
        return

    var chunk_data: Dictionary = chunk_value
    var chunk_x := int(chunk_data.get("x", 0))
    var chunk_z := int(chunk_data.get("z", 0))
    var chunk_origin := Vector3(float(chunk_x) * CHUNK_SIZE, 0.0, float(chunk_z) * CHUNK_SIZE)

    var chunk_root := Node3D.new()
    chunk_root.name = "CityChunk_" + chunk_id.replace("-", "_")
    chunk_root.position = chunk_origin
    add_child(chunk_root)

    _build_roads(chunk_root, chunk_data.get("roads", []), chunk_origin)
    _build_buildings(chunk_root, chunk_data.get("buildings", []), chunk_origin)
    _loaded_chunks[chunk_id] = chunk_root


func _build_roads(parent: Node3D, roads_value: Variant, chunk_origin: Vector3) -> void:
    if not roads_value is Array or roads_value.is_empty():
        return

    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segment_count := 0

    for road_value in roads_value:
        if not road_value is Dictionary:
            continue
        var road: Dictionary = road_value
        var points_value: Variant = road.get("points", [])
        if not points_value is Array or points_value.size() != 2:
            continue

        var first := _to_local_point(points_value[0], chunk_origin)
        var second := _to_local_point(points_value[1], chunk_origin)
        if first.distance_squared_to(second) < 0.04:
            continue

        var direction := (second - first).normalized()
        var side := Vector2(-direction.y, direction.x) * clampf(float(road.get("width", 5.0)) * 0.5, 0.75, 10.0)
        var a_left := Vector3(first.x - side.x, 0.035, first.y - side.y)
        var a_right := Vector3(first.x + side.x, 0.035, first.y + side.y)
        var b_left := Vector3(second.x - side.x, 0.035, second.y - side.y)
        var b_right := Vector3(second.x + side.x, 0.035, second.y + side.y)

        surface.add_vertex(a_left)
        surface.add_vertex(a_right)
        surface.add_vertex(b_left)
        surface.add_vertex(a_right)
        surface.add_vertex(b_right)
        surface.add_vertex(b_left)
        segment_count += 1

    if segment_count == 0:
        return

    surface.generate_normals()
    var road_mesh := surface.commit()
    if road_mesh == null or road_mesh.get_surface_count() == 0:
        return

    var road_instance := MeshInstance3D.new()
    road_instance.name = "RoadSurface"
    road_instance.mesh = road_mesh
    road_instance.material_override = _road_material
    parent.add_child(road_instance)


func _build_buildings(parent: Node3D, buildings_value: Variant, chunk_origin: Vector3) -> void:
    if not buildings_value is Array or buildings_value.is_empty():
        return

    var surfaces: Array[SurfaceTool] = []
    for _index in BUILDING_PALETTE.size():
        var tool := SurfaceTool.new()
        tool.begin(Mesh.PRIMITIVE_TRIANGLES)
        surfaces.append(tool)

    var collision_surface := SurfaceTool.new()
    collision_surface.begin(Mesh.PRIMITIVE_TRIANGLES)

    for building_value in buildings_value:
        if not building_value is Dictionary:
            continue
        var building: Dictionary = building_value
        var polygon := _read_polygon(building.get("points", []), chunk_origin)
        if polygon.size() < 3:
            continue

        var height := clampf(float(building.get("height", 7.5)), 3.0, 180.0)
        var palette_index := posmod(hash(str(building.get("id", ""))), surfaces.size())
        var surface: SurfaceTool = surfaces[palette_index]
        _append_building_mesh(surface, polygon, height)
        _append_building_collision(collision_surface, polygon, height)

    for palette_index in surfaces.size():
        var surface: SurfaceTool = surfaces[palette_index]
        if surface.get_vertex_count() <= 0:
            continue
        surface.generate_normals()
        var mesh := surface.commit()
        if mesh == null or mesh.get_surface_count() == 0:
            continue
        var building_mesh := MeshInstance3D.new()
        building_mesh.name = "BuildingPalette_%d" % palette_index
        building_mesh.mesh = mesh
        building_mesh.material_override = _building_materials[palette_index]
        parent.add_child(building_mesh)

    if collision_surface.get_vertex_count() > 0:
        var collision_mesh := collision_surface.commit()
        if collision_mesh != null:
            var collision_shape := collision_mesh.create_trimesh_shape()
            if collision_shape != null:
                var collision_body := StaticBody3D.new()
                collision_body.name = "BuildingCollisions"
                var collision := CollisionShape3D.new()
                collision.shape = collision_shape
                collision_body.add_child(collision)
                parent.add_child(collision_body)


func _append_building_mesh(surface: SurfaceTool, polygon: PackedVector2Array, height: float) -> void:
    for index in polygon.size():
        var next_index := (index + 1) % polygon.size()
        var first := polygon[index]
        var second := polygon[next_index]
        var bottom_a := Vector3(first.x, 0.045, first.y)
        var bottom_b := Vector3(second.x, 0.045, second.y)
        var top_a := Vector3(first.x, height, first.y)
        var top_b := Vector3(second.x, height, second.y)

        surface.add_vertex(bottom_a)
        surface.add_vertex(top_a)
        surface.add_vertex(bottom_b)
        surface.add_vertex(bottom_b)
        surface.add_vertex(top_a)
        surface.add_vertex(top_b)

    var triangulation := Geometry2D.triangulate_polygon(polygon)
    for index in range(0, triangulation.size(), 3):
        if index + 2 >= triangulation.size():
            break
        var point_a := polygon[triangulation[index]]
        var point_b := polygon[triangulation[index + 1]]
        var point_c := polygon[triangulation[index + 2]]
        surface.add_vertex(Vector3(point_a.x, height, point_a.y))
        surface.add_vertex(Vector3(point_b.x, height, point_b.y))
        surface.add_vertex(Vector3(point_c.x, height, point_c.y))


func _append_building_collision(
    surface: SurfaceTool,
    polygon: PackedVector2Array,
    height: float
) -> void:
    for index in polygon.size():
        var next_index := (index + 1) % polygon.size()
        var first := polygon[index]
        var second := polygon[next_index]
        var bottom_a := Vector3(first.x, 0.045, first.y)
        var bottom_b := Vector3(second.x, 0.045, second.y)
        var top_a := Vector3(first.x, height, first.y)
        var top_b := Vector3(second.x, height, second.y)

        surface.add_vertex(bottom_a)
        surface.add_vertex(top_a)
        surface.add_vertex(bottom_b)
        surface.add_vertex(bottom_b)
        surface.add_vertex(top_a)
        surface.add_vertex(top_b)

    var triangulation := Geometry2D.triangulate_polygon(polygon)
    for index in range(0, triangulation.size(), 3):
        if index + 2 >= triangulation.size():
            break
        var point_a := polygon[triangulation[index]]
        var point_b := polygon[triangulation[index + 1]]
        var point_c := polygon[triangulation[index + 2]]
        surface.add_vertex(Vector3(point_a.x, height, point_a.y))
        surface.add_vertex(Vector3(point_b.x, height, point_b.y))
        surface.add_vertex(Vector3(point_c.x, height, point_c.y))


func _read_polygon(points_value: Variant, chunk_origin: Vector3) -> PackedVector2Array:
    var polygon := PackedVector2Array()
    if not points_value is Array:
        return polygon

    for point_value in points_value:
        if not point_value is Array or point_value.size() < 2:
            continue
        polygon.append(_to_local_point(point_value, chunk_origin))

    if polygon.size() > 3 and polygon[0].distance_squared_to(polygon[polygon.size() - 1]) < 0.01:
        polygon.remove_at(polygon.size() - 1)
    return polygon


func _to_local_point(point_value: Variant, chunk_origin: Vector3) -> Vector2:
    if not point_value is Array or point_value.size() < 2:
        return Vector2.ZERO
    return Vector2(
        float(point_value[0]) - chunk_origin.x,
        float(point_value[1]) - chunk_origin.z
    )
