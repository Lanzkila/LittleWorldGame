extends Node3D

const SKIN_COLORS: Dictionary = {
    "light": Color(0.95, 0.76, 0.62),
    "warm": Color(0.78, 0.54, 0.39),
    "tan": Color(0.62, 0.39, 0.26),
    "deep": Color(0.36, 0.22, 0.17)
}
const HAIR_COLORS: Dictionary = {
    "dark_brown": Color(0.16, 0.09, 0.07),
    "black": Color(0.035, 0.03, 0.035),
    "blonde": Color(0.88, 0.67, 0.30),
    "auburn": Color(0.48, 0.16, 0.09),
    "pink": Color(0.82, 0.34, 0.48)
}
const CLOTHING_COLORS: Dictionary = {
    "ocean_blue": Color(0.20, 0.48, 0.78),
    "coral": Color(0.90, 0.38, 0.32),
    "leaf_green": Color(0.28, 0.58, 0.34),
    "sunshine_yellow": Color(0.95, 0.72, 0.22),
    "lavender": Color(0.58, 0.46, 0.78)
}
const BOTTOM_COLORS: Dictionary = {
    "navy": Color(0.12, 0.20, 0.36),
    "denim": Color(0.25, 0.40, 0.58),
    "sand": Color(0.70, 0.57, 0.39),
    "plum": Color(0.38, 0.20, 0.38)
}

var _parts: Dictionary = {}
var _hair_root: Node3D
var _accessory_root: Node3D
var _animation_clock: float = 0.0
var _movement_weight: float = 0.0

func _ready() -> void:
    _build_base_character()
    apply_appearance(SaveManager.get_character_appearance())


func set_movement_speed(speed: float) -> void:
    _movement_weight = clampf(speed / 4.6, 0.0, 1.0)


func _process(delta: float) -> void:
    _animation_clock += delta
    var swing := sin(_animation_clock * 8.2) * 0.52 * _movement_weight
    var idle_breath := sin(_animation_clock * 2.6) * 0.018

    var torso: MeshInstance3D = _parts.get("torso")
    if is_instance_valid(torso):
        torso.position.y = 1.08 + idle_breath

    var left_arm: MeshInstance3D = _parts.get("left_arm")
    var right_arm: MeshInstance3D = _parts.get("right_arm")
    var left_leg: MeshInstance3D = _parts.get("left_leg")
    var right_leg: MeshInstance3D = _parts.get("right_leg")
    if is_instance_valid(left_arm):
        left_arm.rotation.x = -0.06 + swing
    if is_instance_valid(right_arm):
        right_arm.rotation.x = -0.06 - swing
    if is_instance_valid(left_leg):
        left_leg.rotation.x = -swing * 0.66
    if is_instance_valid(right_leg):
        right_leg.rotation.x = swing * 0.66

    var head: MeshInstance3D = _parts.get("head")
    if is_instance_valid(head):
        head.rotation.z = sin(_animation_clock * 1.15) * 0.012

func apply_appearance(appearance: Dictionary) -> void:
    var skin_id := str(appearance.get("skin_tone", "warm"))
    var hair_id := str(appearance.get("hair_color", "dark_brown"))
    var top_id := str(appearance.get("top_color", "ocean_blue"))
    var bottom_id := str(appearance.get("bottom_color", "denim"))

    var skin_color: Color = SKIN_COLORS.get(skin_id, SKIN_COLORS["warm"])
    var hair_color: Color = HAIR_COLORS.get(hair_id, HAIR_COLORS["dark_brown"])
    var top_color: Color = CLOTHING_COLORS.get(top_id, CLOTHING_COLORS["ocean_blue"])
    var bottom_color: Color = BOTTOM_COLORS.get(bottom_id, BOTTOM_COLORS["denim"])

    _set_part_color("head", skin_color)
    _set_part_color("neck", skin_color)
    _set_part_color("left_arm", skin_color)
    _set_part_color("right_arm", skin_color)
    _set_part_color("torso", top_color)
    _set_part_color("left_leg", bottom_color)
    _set_part_color("right_leg", bottom_color)
    _set_part_color("left_shoe", Color(0.22, 0.20, 0.18))
    _set_part_color("right_shoe", Color(0.22, 0.20, 0.18))
    _set_part_color("left_eye_white", Color(1.0, 0.98, 0.92))
    _set_part_color("right_eye_white", Color(1.0, 0.98, 0.92))
    _set_part_color("left_pupil", Color(0.10, 0.08, 0.07))
    _set_part_color("right_pupil", Color(0.10, 0.08, 0.07))

    _build_hair(str(appearance.get("hair_style", "short")), hair_color)
    _build_accessory(str(appearance.get("accessory", "none")), hair_color, top_color)
    _apply_outfit_style(str(appearance.get("outfit", "casual")), bottom_color, top_color)

func _build_base_character() -> void:
    var torso_mesh := CapsuleMesh.new()
    torso_mesh.radius = 0.36
    torso_mesh.height = 0.98
    _parts["torso"] = _add_part(self, "Torso", torso_mesh, Vector3(0.0, 1.08, 0.0), Color.WHITE)

    var neck_mesh := CylinderMesh.new()
    neck_mesh.top_radius = 0.13
    neck_mesh.bottom_radius = 0.15
    neck_mesh.height = 0.22
    _parts["neck"] = _add_part(self, "Neck", neck_mesh, Vector3(0.0, 1.59, 0.0), Color.WHITE)

    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.42
    head_mesh.height = 0.86
    _parts["head"] = _add_part(self, "Head", head_mesh, Vector3(0.0, 1.93, 0.0), Color.WHITE)

    var arm_mesh_left := CapsuleMesh.new()
    arm_mesh_left.radius = 0.145
    arm_mesh_left.height = 0.78
    _parts["left_arm"] = _add_part(self, "LeftArm", arm_mesh_left, Vector3(-0.46, 1.08, 0.0), Color.WHITE, Vector3(0.0, 0.0, -0.16))

    var arm_mesh_right := CapsuleMesh.new()
    arm_mesh_right.radius = 0.145
    arm_mesh_right.height = 0.78
    _parts["right_arm"] = _add_part(self, "RightArm", arm_mesh_right, Vector3(0.46, 1.08, 0.0), Color.WHITE, Vector3(0.0, 0.0, 0.16))

    var leg_mesh_left := CapsuleMesh.new()
    leg_mesh_left.radius = 0.16
    leg_mesh_left.height = 0.74
    _parts["left_leg"] = _add_part(self, "LeftLeg", leg_mesh_left, Vector3(-0.17, 0.39, 0.0), Color.WHITE)

    var leg_mesh_right := CapsuleMesh.new()
    leg_mesh_right.radius = 0.16
    leg_mesh_right.height = 0.74
    _parts["right_leg"] = _add_part(self, "RightLeg", leg_mesh_right, Vector3(0.17, 0.39, 0.0), Color.WHITE)

    var shoe_mesh_left := SphereMesh.new()
    shoe_mesh_left.radius = 0.5
    shoe_mesh_left.height = 1.0
    var left_shoe := _add_part(self, "LeftShoe", shoe_mesh_left, Vector3(-0.17, 0.08, -0.07), Color.WHITE)
    left_shoe.scale = Vector3(0.34, 0.16, 0.44)
    _parts["left_shoe"] = left_shoe

    var shoe_mesh_right := SphereMesh.new()
    shoe_mesh_right.radius = 0.5
    shoe_mesh_right.height = 1.0
    var right_shoe := _add_part(self, "RightShoe", shoe_mesh_right, Vector3(0.17, 0.08, -0.07), Color.WHITE)
    right_shoe.scale = Vector3(0.34, 0.16, 0.44)
    _parts["right_shoe"] = right_shoe

    var eye_white_mesh_left := SphereMesh.new()
    eye_white_mesh_left.radius = 0.061
    eye_white_mesh_left.height = 0.12
    _parts["left_eye_white"] = _add_part(self, "LeftEyeWhite", eye_white_mesh_left, Vector3(-0.145, 1.99, -0.365), Color.WHITE)

    var eye_white_mesh_right := SphereMesh.new()
    eye_white_mesh_right.radius = 0.061
    eye_white_mesh_right.height = 0.12
    _parts["right_eye_white"] = _add_part(self, "RightEyeWhite", eye_white_mesh_right, Vector3(0.145, 1.99, -0.365), Color.WHITE)

    var pupil_mesh_left := SphereMesh.new()
    pupil_mesh_left.radius = 0.032
    pupil_mesh_left.height = 0.064
    _parts["left_pupil"] = _add_part(self, "LeftPupil", pupil_mesh_left, Vector3(-0.145, 1.99, -0.414), Color.WHITE)

    var pupil_mesh_right := SphereMesh.new()
    pupil_mesh_right.radius = 0.032
    pupil_mesh_right.height = 0.064
    _parts["right_pupil"] = _add_part(self, "RightPupil", pupil_mesh_right, Vector3(0.145, 1.99, -0.414), Color.WHITE)

    var highlight_mesh := SphereMesh.new()
    highlight_mesh.radius = 0.014
    highlight_mesh.height = 0.028
    _add_part(self, "EyeHighlightLeft", highlight_mesh, Vector3(-0.159, 2.012, -0.444), Color.WHITE)
    _add_part(self, "EyeHighlightRight", highlight_mesh, Vector3(0.131, 2.012, -0.444), Color.WHITE)

    var cheek_mesh := SphereMesh.new()
    cheek_mesh.radius = 0.5
    cheek_mesh.height = 1.0
    var left_cheek := _add_part(self, "LeftCheek", cheek_mesh, Vector3(-0.255, 1.80, -0.315), Color(0.94, 0.48, 0.44))
    left_cheek.scale = Vector3(0.15, 0.075, 0.045)
    var right_cheek := _add_part(self, "RightCheek", cheek_mesh, Vector3(0.255, 1.80, -0.315), Color(0.94, 0.48, 0.44))
    right_cheek.scale = Vector3(0.15, 0.075, 0.045)

    var eyebrow_mesh := CapsuleMesh.new()
    eyebrow_mesh.radius = 0.026
    eyebrow_mesh.height = 0.14
    _add_part(self, "LeftEyebrow", eyebrow_mesh, Vector3(-0.145, 2.105, -0.36), Color(0.20, 0.13, 0.10), Vector3(0.0, 0.0, -0.12))
    _add_part(self, "RightEyebrow", eyebrow_mesh, Vector3(0.145, 2.105, -0.36), Color(0.20, 0.13, 0.10), Vector3(0.0, 0.0, 0.12))

    var nose_mesh := SphereMesh.new()
    nose_mesh.radius = 0.038
    nose_mesh.height = 0.065
    _add_part(self, "Nose", nose_mesh, Vector3(0.0, 1.82, -0.405), Color(0.88, 0.61, 0.48))

    var mouth_mesh := CapsuleMesh.new()
    mouth_mesh.radius = 0.022
    mouth_mesh.height = 0.11
    _add_part(self, "Smile", mouth_mesh, Vector3(0.0, 1.705, -0.385), Color(0.35, 0.17, 0.15), Vector3(0.0, 0.0, PI * 0.5))

func _build_hair(style: String, color: Color) -> void:
    if is_instance_valid(_hair_root):
        _hair_root.queue_free()

    _hair_root = Node3D.new()
    _hair_root.name = "Hair"
    add_child(_hair_root)

    var crown_mesh := SphereMesh.new()
    crown_mesh.radius = 0.405
    crown_mesh.height = 0.43
    _add_part(_hair_root, "HairCap", crown_mesh, Vector3(0.0, 2.22, 0.015), color)

    match style:
        "bob":
            _add_hair_back(color, 0.48)
            _add_hair_lock(color, -0.30)
            _add_hair_lock(color, 0.30)
        "long":
            _add_hair_back(color, 0.78)
            _add_hair_lock(color, -0.35)
            _add_hair_lock(color, 0.35)
        "curly":
            for point in [
                Vector3(-0.24, 2.28, -0.02),
                Vector3(0.0, 2.34, -0.04),
                Vector3(0.24, 2.28, -0.02),
                Vector3(-0.13, 2.17, 0.20),
                Vector3(0.13, 2.17, 0.20)
            ]:
                var curl_mesh := SphereMesh.new()
                curl_mesh.radius = 0.18
                curl_mesh.height = 0.22
                _add_part(_hair_root, "Curl", curl_mesh, point, color)
        "ponytail":
            _add_hair_lock(color, -0.27)
            _add_hair_lock(color, 0.27)
            var tail_mesh := CapsuleMesh.new()
            tail_mesh.radius = 0.13
            tail_mesh.height = 0.62
            _add_part(_hair_root, "Ponytail", tail_mesh, Vector3(0.0, 1.73, 0.36), color, Vector3(-0.45, 0.0, 0.0))
        _:
            _add_hair_back(color, 0.22)

func _add_hair_back(color: Color, length: float) -> void:
    var back_mesh := SphereMesh.new()
    back_mesh.radius = 0.34
    back_mesh.height = length
    _add_part(_hair_root, "HairBack", back_mesh, Vector3(0.0, 1.89 - length * 0.18, 0.19), color)

func _add_hair_lock(color: Color, side: float) -> void:
    var lock_mesh := CapsuleMesh.new()
    lock_mesh.radius = 0.12
    lock_mesh.height = 0.56
    _add_part(
        _hair_root,
        "HairLock",
        lock_mesh,
        Vector3(side, 1.80, -0.02),
        color,
        Vector3(0.0, 0.0, side * 0.35)
    )

func _build_accessory(accessory: String, hair_color: Color, clothing_color: Color) -> void:
    if is_instance_valid(_accessory_root):
        _accessory_root.queue_free()

    _accessory_root = Node3D.new()
    _accessory_root.name = "Accessory"
    add_child(_accessory_root)

    match accessory:
        "cap":
            var cap_mesh := CylinderMesh.new()
            cap_mesh.top_radius = 0.23
            cap_mesh.bottom_radius = 0.39
            cap_mesh.height = 0.18
            _add_part(_accessory_root, "Cap", cap_mesh, Vector3(0.0, 2.31, 0.0), clothing_color)
            var brim_mesh := CylinderMesh.new()
            brim_mesh.top_radius = 0.24
            brim_mesh.bottom_radius = 0.32
            brim_mesh.height = 0.06
            brim_mesh.radial_segments = 24
            var brim := _add_part(_accessory_root, "CapBrim", brim_mesh, Vector3(0.0, 2.25, -0.25), clothing_color)
            brim.scale = Vector3(1.0, 1.0, 0.72)
        "flower_crown":
            var crown_mesh := TorusMesh.new()
            crown_mesh.inner_radius = 0.31
            crown_mesh.outer_radius = 0.39
            _add_part(_accessory_root, "FlowerCrown", crown_mesh, Vector3(0.0, 2.20, 0.0), Color(0.94, 0.68, 0.75))
            for point in [Vector3(-0.22, 2.24, -0.20), Vector3(0.0, 2.28, -0.28), Vector3(0.22, 2.24, -0.20)]:
                var flower_mesh := SphereMesh.new()
                flower_mesh.radius = 0.09
                flower_mesh.height = 0.10
                _add_part(_accessory_root, "Flower", flower_mesh, point, Color(0.98, 0.78, 0.33))
        _:
            pass

func _apply_outfit_style(style: String, bottom_color: Color, top_color: Color) -> void:
    var old_overlay := get_node_or_null("OutfitOverlay")
    if old_overlay != null:
        old_overlay.queue_free()

    var overlay := Node3D.new()
    overlay.name = "OutfitOverlay"
    add_child(overlay)

    var seam_color := top_color.lightened(0.18)
    var shadow_color := top_color.darkened(0.18)
    if style == "casual":
        var pocket_mesh := SphereMesh.new()
        pocket_mesh.radius = 0.5
        pocket_mesh.height = 1.0
        var pocket := _add_part(overlay, "ShirtPocket", pocket_mesh, Vector3(0.20, 1.16, -0.327), seam_color)
        pocket.scale = Vector3(0.13, 0.16, 0.035)
        var button_mesh := SphereMesh.new()
        button_mesh.radius = 0.026
        button_mesh.height = 0.052
        for button_index in range(2):
            _add_part(overlay, "ShirtButton", button_mesh, Vector3(0.0, 1.16 - float(button_index) * 0.11, -0.354), Color(0.96, 0.85, 0.59))
        var seam := CapsuleMesh.new()
        seam.radius = 0.022
        seam.height = 0.26
        _add_part(overlay, "ShirtSeam", seam, Vector3(0.0, 1.06, -0.33), seam_color)
    elif style == "overalls":
        var bib_mesh := SphereMesh.new()
        bib_mesh.radius = 0.5
        bib_mesh.height = 1.0
        var bib := _add_part(overlay, "OverallBib", bib_mesh, Vector3(0.0, 1.25, -0.29), bottom_color)
        bib.scale = Vector3(0.40, 0.43, 0.10)
        var strap_mesh := CapsuleMesh.new()
        strap_mesh.radius = 0.055
        strap_mesh.height = 0.42
        _add_part(overlay, "OverallStrapLeft", strap_mesh, Vector3(-0.20, 1.43, -0.28), bottom_color)
        _add_part(overlay, "OverallStrapRight", strap_mesh, Vector3(0.20, 1.43, -0.28), bottom_color)
        var buckle_mesh := SphereMesh.new()
        buckle_mesh.radius = 0.045
        buckle_mesh.height = 0.07
        _add_part(overlay, "OverallButtonLeft", buckle_mesh, Vector3(-0.20, 1.42, -0.34), Color(0.91, 0.75, 0.39))
        _add_part(overlay, "OverallButtonRight", buckle_mesh, Vector3(0.20, 1.42, -0.34), Color(0.91, 0.75, 0.39))
        var bib_pocket := SphereMesh.new()
        bib_pocket.radius = 0.5
        bib_pocket.height = 1.0
        var pocket := _add_part(overlay, "OverallPocket", bib_pocket, Vector3(0.0, 1.15, -0.371), bottom_color.lightened(0.12))
        pocket.scale = Vector3(0.18, 0.13, 0.035)
    elif style == "dress":
        var skirt_mesh := CylinderMesh.new()
        skirt_mesh.top_radius = 0.20
        skirt_mesh.bottom_radius = 0.43
        skirt_mesh.height = 0.55
        skirt_mesh.radial_segments = 32
        var skirt := _add_part(overlay, "DressSkirt", skirt_mesh, Vector3(0.0, 0.72, 0.0), top_color)
        skirt.rotation.x = 0.03
        var waistband := _add_part(overlay, "DressWaist", skirt_mesh, Vector3(0.0, 1.00, 0.0), top_color.darkened(0.12))
        waistband.scale = Vector3(1.0, 0.22, 1.0)
        var bow_mesh := SphereMesh.new()
        bow_mesh.radius = 0.10
        bow_mesh.height = 0.10
        var bow := _add_part(overlay, "DressBow", bow_mesh, Vector3(0.0, 1.05, -0.35), seam_color)
        bow.scale = Vector3(1.4, 0.6, 0.5)

    var cuff_mesh := TorusMesh.new()
    cuff_mesh.inner_radius = 0.12
    cuff_mesh.outer_radius = 0.16
    _add_part(overlay, "SleeveCuffLeft", cuff_mesh, Vector3(-0.46, 0.73, 0.0), shadow_color)
    _add_part(overlay, "SleeveCuffRight", cuff_mesh, Vector3(0.46, 0.73, 0.0), shadow_color)
    var shoe_trim_mesh := SphereMesh.new()
    shoe_trim_mesh.radius = 0.5
    shoe_trim_mesh.height = 1.0
    var left_sole := _add_part(overlay, "LeftSole", shoe_trim_mesh, Vector3(-0.17, 0.035, -0.08), Color(0.18, 0.16, 0.15))
    left_sole.scale = Vector3(0.34, 0.045, 0.43)
    var right_sole := _add_part(overlay, "RightSole", shoe_trim_mesh, Vector3(0.17, 0.035, -0.08), Color(0.18, 0.16, 0.15))
    right_sole.scale = Vector3(0.34, 0.045, 0.43)

func _set_part_color(part_name: String, color: Color) -> void:
    var part: MeshInstance3D = _parts.get(part_name)
    if is_instance_valid(part):
        part.material_override = _make_material(color)

func _add_part(
    parent: Node3D,
    part_name: String,
    mesh: Mesh,
    position: Vector3,
    color: Color,
    rotation_value: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
    var part := MeshInstance3D.new()
    part.name = part_name
    part.mesh = mesh
    part.position = position
    part.rotation = rotation_value
    part.material_override = _make_material(color)
    parent.add_child(part)
    return part

func _make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.76
    material.metallic = 0.0
    return material
