extends Control

const MAIN_ISLAND_SCENE: String = "res://scenes/world/main.tscn"

var _panel: PanelContainer
var _content: VBoxContainer
var _new_game_dialog: ConfirmationDialog
var _opening_island: bool = false


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _build_panel()
    _new_game_dialog = ConfirmationDialog.new()
    _new_game_dialog.title = "Start a New Game?"
    _new_game_dialog.dialog_text = "Starting a new game replaces the current saved journey. Your settings will be kept. Continue?"
    _new_game_dialog.confirmed.connect(_start_new_game)
    add_child(_new_game_dialog)
    _apply_master_volume(SaveManager.get_master_volume())
    _show_main_menu()


func _build_panel() -> void:
    _panel = PanelContainer.new()
    var viewport_size := get_viewport_rect().size
    if viewport_size.x < viewport_size.y:
        _panel.anchor_left = 0.06
        _panel.anchor_right = 0.94
        _panel.anchor_top = 0.49
        _panel.anchor_bottom = 0.97
    else:
        _panel.anchor_left = 0.5
        _panel.anchor_right = 0.5
        _panel.anchor_top = 0.43
        _panel.anchor_bottom = 0.97
        _panel.offset_left = -225.0
        _panel.offset_right = 225.0
    _panel.offset_top = 0.0
    _panel.offset_bottom = 0.0
    _panel.add_theme_stylebox_override("panel", _make_panel_style())
    add_child(_panel)

    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 22)
    margin.add_theme_constant_override("margin_right", 22)
    margin.add_theme_constant_override("margin_top", 18)
    margin.add_theme_constant_override("margin_bottom", 16)
    _panel.add_child(margin)

    _content = VBoxContainer.new()
    _content.add_theme_constant_override("separation", 10)
    margin.add_child(_content)


func _make_panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.20, 0.12, 0.07, 0.92)
    style.set_corner_radius_all(24)
    style.set_border_width_all(3)
    style.border_color = Color(0.91, 0.68, 0.36, 0.96)
    style.shadow_color = Color(0.03, 0.04, 0.06, 0.50)
    style.shadow_size = 10
    return style


func _make_button_style(fill_color: Color, border_color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill_color
    style.set_corner_radius_all(15)
    style.set_border_width_all(2)
    style.border_color = border_color
    style.content_margin_left = 14.0
    style.content_margin_right = 14.0
    style.content_margin_top = 7.0
    style.content_margin_bottom = 7.0
    return style


func _clear_content() -> void:
    for child in _content.get_children():
        child.free()


func _add_title(title_text: String, detail_text: String = "") -> void:
    var title := Label.new()
    title.text = title_text
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 29)
    title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.63))
    _content.add_child(title)

    if not detail_text.is_empty():
        var detail := Label.new()
        detail.text = detail_text
        detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        detail.add_theme_font_size_override("font_size", 15)
        detail.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82))
        _content.add_child(detail)


func _add_menu_button(label_text: String, callback: Callable, disabled: bool = false, primary: bool = false) -> Button:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(0.0, 52.0)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.focus_mode = Control.FOCUS_ALL
    button.disabled = disabled
    button.add_theme_font_size_override("font_size", 20)
    button.add_theme_color_override("font_color", Color(0.25, 0.14, 0.07))
    button.add_theme_color_override("font_disabled_color", Color(0.40, 0.36, 0.31))
    var fill := Color(1.0, 0.82, 0.48) if primary else Color(0.98, 0.91, 0.76)
    var hover := Color(1.0, 0.90, 0.64) if primary else Color(1.0, 0.97, 0.88)
    button.add_theme_stylebox_override("normal", _make_button_style(fill, Color(0.70, 0.43, 0.18)))
    button.add_theme_stylebox_override("hover", _make_button_style(hover, Color(0.81, 0.57, 0.27)))
    button.add_theme_stylebox_override("pressed", _make_button_style(Color(0.85, 0.62, 0.34), Color(0.58, 0.34, 0.15)))
    button.add_theme_stylebox_override("disabled", _make_button_style(Color(0.72, 0.68, 0.60), Color(0.50, 0.45, 0.37)))
    button.add_theme_stylebox_override("focus", _make_button_style(hover, Color(0.98, 0.72, 0.31)))
    button.pressed.connect(callback)
    _content.add_child(button)
    return button


func _show_main_menu() -> void:
    _clear_content()
    _add_title("Little World", "A cozy island adventure awaits.")
    _add_menu_button("New Game", _on_new_game_pressed, false, true)
    _add_menu_button("Continue", _continue_game, not SaveManager.has_existing_save)
    if not SaveManager.has_existing_save:
        var empty_save_hint := Label.new()
        empty_save_hint.text = "No saved journey yet"
        empty_save_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        empty_save_hint.add_theme_font_size_override("font_size", 13)
        empty_save_hint.add_theme_color_override("font_color", Color(1.0, 0.92, 0.78))
        _content.add_child(empty_save_hint)
    _add_menu_button("Settings", _show_settings)
    _add_menu_button("Exit", _exit_game)
    var version := Label.new()
    version.text = "v" + str(ProjectSettings.get_setting("application/config/version", ""))
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    version.add_theme_font_size_override("font_size", 12)
    version.add_theme_color_override("font_color", Color(0.94, 0.82, 0.63))
    _content.add_child(version)


func _on_new_game_pressed() -> void:
    if SaveManager.has_existing_save:
        _new_game_dialog.popup_centered()
    else:
        _start_new_game()


func _start_new_game() -> void:
    SaveManager.start_new_game()
    _open_island()


func _continue_game() -> void:
    if not SaveManager.has_existing_save:
        return
    _open_island()


func _open_island() -> void:
    if _opening_island:
        return
    _opening_island = true
    var result: Error = get_tree().change_scene_to_file(MAIN_ISLAND_SCENE)
    if result != OK:
        _opening_island = false
        push_error("Little World could not open the island. Error: %s" % result)


func _show_settings() -> void:
    _clear_content()
    _add_title("Settings", "Adjust your game audio.")
    var volume_label := Label.new()
    volume_label.text = "Master volume"
    volume_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    volume_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82))
    _content.add_child(volume_label)

    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 100.0
    slider.step = 5.0
    slider.value = SaveManager.get_master_volume() * 100.0
    slider.custom_minimum_size = Vector2(0.0, 42.0)
    slider.focus_mode = Control.FOCUS_ALL
    _content.add_child(slider)

    var value_label := Label.new()
    value_label.text = "%d%%" % int(slider.value)
    value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    value_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82))
    _content.add_child(value_label)

    slider.value_changed.connect(func(value: float):
        value_label.text = "%d%%" % int(value)
        SaveManager.set_master_volume(value / 100.0)
        _apply_master_volume(value / 100.0)
    )
    slider.drag_ended.connect(func(_changed: bool):
        SaveManager.save_game()
    )
    _add_menu_button("Back", _show_main_menu)


func _apply_master_volume(value: float) -> void:
    var master_bus := AudioServer.get_bus_index("Master")
    if master_bus < 0:
        return
    var clamped_value := clampf(value, 0.0, 1.0)
    AudioServer.set_bus_mute(master_bus, clamped_value <= 0.001)
    if clamped_value > 0.001:
        AudioServer.set_bus_volume_db(master_bus, linear_to_db(clamped_value))


func _exit_game() -> void:
    SaveManager.save_game()
    get_tree().quit()
