extends CharacterBody3D

@export var move_speed: float = 5.5
@export var acceleration: float = 18.0
@export var gravity: float = 18.0

@onready var body_visual: MeshInstance3D = $Body
@onready var follow_camera: Camera3D = $SpringArm3D/Camera3D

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
