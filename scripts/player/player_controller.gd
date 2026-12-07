extends CharacterBody3D

signal interaction_prompt_changed(prompt: String)
signal interaction_feedback(message: String)

@export var move_speed: float = 5.5
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var enforce_island_boundary: bool = true
@export var island_limit_radius: float = 29.2
@export var fall_recovery_height: float = -8.0
@export_range(0.0005, 0.02, 0.0005) var mouse_look_sensitivity: float = 0.003
@export_range(0.0005, 0.02, 0.0005) var touch_look_sensitivity: float = 0.004

@onready var body_visual: Node3D = $AvatarVisual
@onready var follow_camera: Camera3D = $SpringArm3D/Camera3D
@onready var camera_pivot: Node3D = $SpringArm3D
@onready var interaction_area: Area3D = $InteractionArea

var _spawn_position: Vector3
var _current_interactable: Area3D


func _ready() -> void:
    _spawn_position = global_position


func _unhandled_input(event: InputEvent) -> void:
    var look_delta := Vector2.ZERO
    var sensitivity := mouse_look_sensitivity

    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        look_delta = event.relative
    elif event is InputEventScreenDrag:
        var viewport_width := get_viewport().get_visible_rect().size.x
        if event.position.x >= viewport_width * 0.38:
            look_delta = event.relative
            sensitivity = touch_look_sensitivity

    if look_delta.length_squared() > 0.0 and camera_pivot != null:
        camera_pivot.rotation.y -= look_delta.x * sensitivity
        camera_pivot.rotation.x = clampf(
            camera_pivot.rotation.x - look_delta.y * sensitivity,
            deg_to_rad(-72.0),
            deg_to_rad(-10.0)
        )


func _physics_process(delta: float) -> void:
    var input_vector := Input.get_vector(
        "move_left",
        "move_right",
        "move_forward",
        "move_back"
    )

    var direction := Vector3(input_vector.x, 0.0, -input_vector.y)
    if follow_camera != null:
        var camera_right := follow_camera.global_transform.basis.x
        var camera_forward := -follow_camera.global_transform.basis.z
        camera_right.y = 0.0
        camera_forward.y = 0.0
        camera_right = camera_right.normalized()
        camera_forward = camera_forward.normalized()
        direction = camera_right * input_vector.x + camera_forward * -input_vector.y
        direction.y = 0.0

    direction = direction.normalized()

    if direction.length_squared() > 0.001:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        if body_visual != null:
            var target_angle := atan2(-direction.x, -direction.z)
            body_visual.rotation.y = lerp_angle(body_visual.rotation.y, target_angle, delta * 10.0)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif velocity.y < 0.0:
        velocity.y = 0.0

    move_and_slide()
    if body_visual != null and body_visual.has_method("set_movement_speed"):
        body_visual.set_movement_speed(Vector2(velocity.x, velocity.z).length())
    if enforce_island_boundary:
        _keep_player_inside_island()
    _recover_if_fallen()
    _refresh_interaction_target()

    if Input.is_action_just_pressed("interact"):
        interact_with_current()


func _keep_player_inside_island() -> void:
    var horizontal_position := Vector2(global_position.x, global_position.z)
    var distance_from_center := horizontal_position.length()
    if distance_from_center <= island_limit_radius:
        return

    var inward_position := horizontal_position.normalized() * island_limit_radius
    global_position.x = inward_position.x
    global_position.z = inward_position.y

    var outward_direction := horizontal_position.normalized()
    var horizontal_velocity := Vector2(velocity.x, velocity.z)
    if horizontal_velocity.dot(outward_direction) > 0.0:
        velocity.x = 0.0
        velocity.z = 0.0


func _recover_if_fallen() -> void:
    if global_position.y >= fall_recovery_height:
        return

    global_position = _spawn_position
    velocity = Vector3.ZERO


func _refresh_interaction_target() -> void:
    if interaction_area == null:
        return

    var nearest: Area3D
    var nearest_distance := INF

    for candidate in interaction_area.get_overlapping_areas():
        if not candidate.is_in_group("interactable"):
            continue
        if not candidate.has_method("get_interaction_prompt"):
            continue

        var distance := global_position.distance_squared_to(candidate.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = candidate

    if nearest == _current_interactable:
        return

    _current_interactable = nearest
    var prompt := ""
    if is_instance_valid(_current_interactable):
        prompt = _current_interactable.get_interaction_prompt()
    interaction_prompt_changed.emit(prompt)


func apply_character_appearance(appearance: Dictionary) -> void:
    if body_visual != null and body_visual.has_method("apply_appearance"):
        body_visual.apply_appearance(appearance)


func interact_with_current() -> void:
    if not is_instance_valid(_current_interactable):
        return
    if not _current_interactable.has_method("interact"):
        return

    var message: Variant = _current_interactable.interact()
    if message is String and not message.is_empty():
        interaction_feedback.emit(message)

    if is_instance_valid(_current_interactable) and _current_interactable.has_method("get_interaction_prompt"):
        interaction_prompt_changed.emit(_current_interactable.get_interaction_prompt())
