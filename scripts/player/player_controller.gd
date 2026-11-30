extends CharacterBody3D

@export var move_speed: float = 5.5
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var island_limit_radius: float = 29.2
@export var fall_recovery_height: float = -8.0

@onready var body_visual: MeshInstance3D = $Body
@onready var follow_camera: Camera3D = $SpringArm3D/Camera3D

var _spawn_position: Vector3

func _ready() -> void:
    _spawn_position = global_position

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
    _keep_player_inside_island()
    _recover_if_fallen()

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
