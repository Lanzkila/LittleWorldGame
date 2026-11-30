extends Control

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"

var _opening_menu: bool = false


func _ready() -> void:
    _build_press_to_play_button()


func _input(event: InputEvent) -> void:
    if _opening_menu:
        return

    if event is InputEventKey and event.pressed and not event.echo:
        _open_main_menu()
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _open_main_menu()
    elif event is InputEventScreenTouch and event.pressed:
        _open_main_menu()
    elif event is InputEventJoypadButton and event.pressed:
        _open_main_menu()


func _build_press_to_play_button() -> void:
    var button := Button.new()
    button.text = "Press to Play"
    button.focus_mode = Control.FOCUS_ALL
    button.custom_minimum_size = Vector2(280.0, 58.0)
    button.anchor_left = 0.5
    button.anchor_right = 0.5
    button.anchor_top = 0.62
    button.anchor_bottom = 0.62
    button.offset_left = -140.0
    button.offset_right = 140.0
    button.offset_top = -29.0
    button.offset_bottom = 29.0
    button.add_theme_font_size_override("font_size", 23)
    button.add_theme_color_override("font_color", Color(0.27, 0.15, 0.07))
    button.add_theme_stylebox_override("normal", _make_button_style(Color(1.0, 0.84, 0.54)))
    button.add_theme_stylebox_override("hover", _make_button_style(Color(1.0, 0.91, 0.68)))
    button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.88, 0.62, 0.31)))
    button.pressed.connect(_open_main_menu)
    add_child(button)


func _make_button_style(fill_color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill_color
    style.set_corner_radius_all(18)
    style.set_border_width_all(2)
    style.border_color = Color(0.43, 0.25, 0.12, 0.95)
    style.shadow_color = Color(0.12, 0.08, 0.04, 0.30)
    style.shadow_size = 4
    style.content_margin_left = 16.0
    style.content_margin_right = 16.0
    style.content_margin_top = 8.0
    style.content_margin_bottom = 8.0
    return style


func _open_main_menu() -> void:
    if _opening_menu:
        return
    _opening_menu = true
    var result: Error = get_tree().change_scene_to_file(MAIN_MENU_SCENE)
    if result != OK:
        _opening_menu = false
        push_error("Little World could not open the main menu. Error: %s" % result)
