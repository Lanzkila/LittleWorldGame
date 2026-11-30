extends SceneTree

const WORLD_SCENE: PackedScene = preload("res://scenes/world/main.tscn")

func _initialize() -> void:
    call_deferred("_run_world_smoke_test")


func _run_world_smoke_test() -> void:
    var world := WORLD_SCENE.instantiate() as Node3D
    if world == null:
        push_error("WORLD_PERF_SMOKE_FAIL: main island scene could not instantiate")
        quit(1)
        return

    root.add_child(world)
    await process_frame

    var batch_root := world.find_child("StaticNatureBatches", true, false) as Node3D
    var collision := world.find_child("WalkableTerrain", true, false) as CollisionShape3D
    if batch_root == null:
        push_error("WORLD_PERF_SMOKE_FAIL: static nature batch root is missing")
        world.queue_free()
        quit(1)
        return
    if collision == null or collision.shape == null or not collision.shape is ConcavePolygonShape3D:
        push_error("WORLD_PERF_SMOKE_FAIL: low-resolution terrain collision was not created")
        world.queue_free()
        quit(1)
        return

    var batch_count := 0
    var total_instances := 0
    for child in batch_root.get_children():
        if child is not MultiMeshInstance3D:
            continue
        var batch := child as MultiMeshInstance3D
        if batch.multimesh == null:
            continue
        batch_count += 1
        total_instances += batch.multimesh.instance_count

    if batch_count < 8:
        push_error("WORLD_PERF_SMOKE_FAIL: expected at least 8 static MultiMesh batches, got %d" % batch_count)
        world.queue_free()
        quit(1)
        return
    if total_instances < 100:
        push_error("WORLD_PERF_SMOKE_FAIL: expected at least 100 batched props, got %d" % total_instances)
        world.queue_free()
        quit(1)
        return

    print("WORLD_PERF_SMOKE_PASS batches=%d instances=%d lowres_collision=%s" % [
        batch_count,
        total_instances,
        collision.shape.get_class()
    ])
    world.queue_free()
    quit(0)
