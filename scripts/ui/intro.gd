extends Control

const MAIN_SCENE: String = "res://scenes/world/main.tscn"

var _launching: bool = false


func _input(event: InputEvent) -> void:
    if _launching:
        return

    if event is InputEventKey and event.pressed and not event.echo:
        _launch_game()
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _launch_game()
    elif event is InputEventScreenTouch and event.pressed:
        _launch_game()
    elif event is InputEventJoypadButton and event.pressed:
        _launch_game()


func _launch_game() -> void:
    _launching = true
    var result: Error = get_tree().change_scene_to_file(MAIN_SCENE)
    if result != OK:
        _launching = false
        push_error("Little World could not open the main island scene. Error: %s" % result)
