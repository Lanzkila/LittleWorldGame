extends SceneTree

const CITY_SCENE: PackedScene = preload("res://scenes/world/main.tscn")
const CITY_DATA_PATH: String = "res://data/world/sandakan_city.json"


func _initialize() -> void:
    call_deferred("_run_test")


func _run_test() -> void:
    if not FileAccess.file_exists(CITY_DATA_PATH):
        _fail("Sandakan OSM dataset is missing.")
        return

    var map_file := FileAccess.open(CITY_DATA_PATH, FileAccess.READ)
    if map_file == null:
        _fail("Sandakan OSM dataset could not be opened.")
        return

    var parsed: Variant = JSON.parse_string(map_file.get_as_text())
    map_file.close()
    if not parsed is Dictionary:
        _fail("Sandakan OSM dataset is not valid JSON.")
        return

    var map_data: Dictionary = parsed
    var stats: Dictionary = map_data.get("stats", {})
    if int(stats.get("road_segments", 0)) <= 0 or int(stats.get("buildings", 0)) <= 0:
        _fail("Sandakan map needs both roads and building footprints.")
        return

    var world := CITY_SCENE.instantiate()
    root.add_child(world)
    await process_frame
    await process_frame
    await process_frame

    var player := world.get_node_or_null("Player")
    var streamer := world.get_node_or_null("CityChunkStreamer")
    if player == null or streamer == null:
        _fail("The Sandakan scene did not create its player and chunk streamer.")
        return

    var streamer_stats: Dictionary = streamer.call("get_debug_stats")
    if int(streamer_stats.get("source_chunks", 0)) <= 0:
        _fail("The city streamer did not receive map chunks.")
        return

    print(
        "SANDAKAN_CITY_SMOKE_PASS chunks=%d roads=%d buildings=%d loaded=%d"
        % [
            int(streamer_stats.get("source_chunks", 0)),
            int(streamer_stats.get("road_segments", 0)),
            int(streamer_stats.get("buildings", 0)),
            int(streamer_stats.get("loaded_chunks", 0))
        ]
    )
    quit(0)


func _fail(message: String) -> void:
    push_error("SANDAKAN_CITY_SMOKE_FAIL " + message)
    quit(1)
