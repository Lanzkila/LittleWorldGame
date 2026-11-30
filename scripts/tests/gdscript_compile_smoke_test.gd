extends SceneTree

func _initialize() -> void:
    var script_paths: Array[String] = []
    _collect_gdscript_paths("res://scripts", script_paths)
    script_paths.sort()

    var failures: Array[String] = []
    for script_path in script_paths:
        var script_resource: Resource = ResourceLoader.load(script_path)
        if script_resource == null:
            failures.append("%s: failed to load" % script_path)
            continue
        if not script_resource is GDScript:
            failures.append("%s: resource is not a GDScript" % script_path)
            continue
        print("GDSCRIPT_COMPILE_PASS %s" % script_path)

    if not failures.is_empty():
        for failure in failures:
            push_error(failure)
        quit(1)
        return

    print("GDSCRIPT_COMPILE_PASS: loaded %d gameplay/UI scripts" % script_paths.size())
    quit(0)

func _collect_gdscript_paths(directory_path: String, script_paths: Array[String]) -> void:
    var directory := DirAccess.open(directory_path)
    if directory == null:
        push_error("Could not open script directory: " + directory_path)
        return

    directory.list_dir_begin()
    while true:
        var entry: String = directory.get_next()
        if entry.is_empty():
            break
        if entry.begins_with("."):
            continue

        var entry_path := directory_path.path_join(entry)
        if directory.current_is_dir():
            _collect_gdscript_paths(entry_path, script_paths)
        elif entry.ends_with(".gd"):
            script_paths.append(entry_path)
    directory.list_dir_end()
