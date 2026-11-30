extends SceneTree

const MODEL_PATHS: Dictionary = {
    "dog": "res://assets/external/gobkit/animals/Corgi.glb",
    "deer": "res://assets/external/gobkit/animals/Doe.glb",
    "fox": "res://assets/external/gobkit/animals/Fox.glb",
    "rabbit": "res://assets/external/gobkit/animals/Hare.glb",
    "chicken": "res://assets/external/gobkit/animals/Chick.glb",
    "squirrel": "res://assets/external/gobkit/animals/Squirrel.glb",
    "mira_npc": "res://assets/external/gobkit/characters/FarmOwner.glb",
    "kai_npc": "res://assets/external/gobkit/characters/FarmHand.glb"
}

func _initialize() -> void:
    var failures: Array[String] = []
    for asset_id in MODEL_PATHS:
        var model_path: String = str(MODEL_PATHS[asset_id])
        var packed_scene := ResourceLoader.load(model_path) as PackedScene
        if packed_scene == null:
            failures.append("%s: could not load %s" % [asset_id, model_path])
            continue

        var model_instance := packed_scene.instantiate() as Node3D
        if model_instance == null:
            failures.append("%s: imported root is not Node3D" % asset_id)
            continue

        root.add_child(model_instance)
        var animation_player := _find_animation_player(model_instance)
        if animation_player == null:
            failures.append("%s: no AnimationPlayer found in imported GLB" % asset_id)
        else:
            var animation_names: PackedStringArray = animation_player.get_animation_list()
            print("GOBKIT_ASSET_SMOKE %s animations=%s" % [asset_id, ", ".join(animation_names)])
            if animation_names.is_empty():
                failures.append("%s: AnimationPlayer has no animation clips" % asset_id)
            if not _has_clip(animation_names, "idle"):
                failures.append("%s: no idle clip found" % asset_id)
            if not _has_clip(animation_names, "walk"):
                failures.append("%s: no walk clip found" % asset_id)

        model_instance.queue_free()

    if not failures.is_empty():
        for failure in failures:
            push_error(failure)
        quit(1)
        return

    print("GOBKIT_ASSET_SMOKE_PASS: all 8 rigged models have idle and walk clips")
    quit(0)

func _has_clip(animation_names: PackedStringArray, expected_name: String) -> bool:
    for clip_name in animation_names:
        var normalized := str(clip_name).to_lower()
        var separator := maxi(normalized.rfind("|"), normalized.rfind("/"))
        if separator >= 0:
            normalized = normalized.substr(separator + 1)
        if normalized == expected_name.to_lower():
            return true
    return false

func _find_animation_player(node: Node) -> AnimationPlayer:
    if node is AnimationPlayer:
        return node as AnimationPlayer
    for child in node.get_children():
        var found := _find_animation_player(child)
        if found != null:
            return found
    return null
