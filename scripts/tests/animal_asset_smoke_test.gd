extends SceneTree

const MODEL_PATHS: Dictionary = {
    "deer": "res://assets/external/quaternius/ultimate_animated_animals/Deer.glb",
    "fox": "res://assets/external/quaternius/ultimate_animated_animals/Fox.glb",
    "dog": "res://assets/external/quaternius/ultimate_animated_animals/ShibaInu.glb"
}

func _initialize() -> void:
    var failures: Array[String] = []
    for species_id in MODEL_PATHS:
        var model_path: String = str(MODEL_PATHS[species_id])
        var packed_scene := ResourceLoader.load(model_path) as PackedScene
        if packed_scene == null:
            failures.append("%s: could not load %s" % [species_id, model_path])
            continue

        var model_instance := packed_scene.instantiate() as Node3D
        if model_instance == null:
            failures.append("%s: imported root is not Node3D" % species_id)
            continue

        root.add_child(model_instance)
        var animation_player := _find_animation_player(model_instance)
        if animation_player == null:
            failures.append("%s: no AnimationPlayer found in imported GLB" % species_id)
        else:
            var animation_names: PackedStringArray = animation_player.get_animation_list()
            print("ANIMAL_ASSET_SMOKE %s animations=%s" % [species_id, ", ".join(animation_names)])
            if animation_names.is_empty():
                failures.append("%s: AnimationPlayer has no animation clips" % species_id)

        model_instance.queue_free()

    if not failures.is_empty():
        for failure in failures:
            push_error(failure)
        quit(1)
        return

    print("ANIMAL_ASSET_SMOKE_PASS: all rigged animal models loaded with animation clips")
    quit(0)

func _find_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null
