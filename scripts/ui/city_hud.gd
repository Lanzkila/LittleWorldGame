extends CanvasLayer

const TITLE_SCENE: String = "res://scenes/ui/intro.tscn"

var _is_mobile: bool = false
var _pause_overlay: ColorRect
var _credits_dialog: AcceptDialog


func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _is_mobile = OS.has_feature("mobile")

    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(root)

    _build_city_banner(root)
    _build_pause_button(root)
    if _is_mobile:
        _build_touch_pad(root)
        _build_camera_hint(root)
    else:
        _build_desktop_hint(root)
    _build_attribution(root)
    _build_pause_overlay(root)


func _input(event: InputEvent) -> void:
    if event.is_action_pressed("pause") and not event.is_echo():
        _toggle_pause()
        get_viewport().set_input_as_handled()


func _build_city_banner(parent: Control) -> void:
    var banner := PanelContainer.new()
    banner.anchor_left = 0.02
    banner.anchor_top = 0.025
    banner.anchor_right = 0.53
    banner.anchor_bottom = 0.12
    banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(banner)

    var label := Label.new()
    label.text = "SANDAKAN  •  FREE ROAM"
    label.add_theme_font_size_override("font_size", 19)
    label.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    banner.add_child(label)


func _build_pause_button(parent: Control) -> void:
    var button := Button.new()
    button.text = "Ⅱ"
    button.anchor_left = 0.91
    button.anchor_top = 0.025
    button.anchor_right = 0.98
    button.anchor_bottom = 0.105
    button.custom_minimum_size = Vector2(52.0, 48.0)
    button.focus_mode = Control.FOCUS_NONE
    button.pressed.connect(_toggle_pause)
    parent.add_child(button)


func _build_touch_pad(parent: Control) -> void:
    var pad := GridContainer.new()
    pad.columns = 3
    pad.anchor_left = 0.025
    pad.anchor_top = 0.69
    pad.anchor_right = 0.31
    pad.anchor_bottom = 0.98
    pad.add_theme_constant_override("h_separation", 4)
    pad.add_theme_constant_override("v_separation", 4)
    parent.add_child(pad)

    pad.add_child(_empty_pad_cell())
    pad.add_child(_make_move_button("▲", &"move_forward"))
    pad.add_child(_empty_pad_cell())
    pad.add_child(_make_move_button("◀", &"move_left"))
    pad.add_child(_empty_pad_cell())
    pad.add_child(_make_move_button("▶", &"move_right"))
    pad.add_child(_empty_pad_cell())
    pad.add_child(_make_move_button("▼", &"move_back"))
    pad.add_child(_empty_pad_cell())


func _empty_pad_cell() -> Control:
    var cell := Control.new()
    cell.custom_minimum_size = Vector2(56.0, 54.0)
    return cell


func _make_move_button(label_text: String, action: StringName) -> Button:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(56.0, 54.0)
    button.focus_mode = Control.FOCUS_NONE
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.tree_exiting.connect(func(): Input.action_release(action))
    return button


func _build_camera_hint(parent: Control) -> void:
    var hint := Label.new()
    hint.text = "DRAG RIGHT SIDE TO LOOK"
    hint.anchor_left = 0.62
    hint.anchor_top = 0.84
    hint.anchor_right = 0.96
    hint.anchor_bottom = 0.92
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 12)
    hint.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88, 0.8))
    hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(hint)


func _build_desktop_hint(parent: Control) -> void:
    var hint := Label.new()
    hint.text = "WASD MOVE   •   RIGHT MOUSE DRAG LOOK   •   ESC PAUSE"
    hint.anchor_left = 0.25
    hint.anchor_top = 0.92
    hint.anchor_right = 0.75
    hint.anchor_bottom = 0.98
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size", 14)
    hint.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88, 0.88))
    hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(hint)


func _build_attribution(parent: Control) -> void:
    var attribution := Label.new()
    attribution.text = "Map data © OpenStreetMap contributors"
    attribution.anchor_left = 0.02
    attribution.anchor_top = 0.135
    attribution.anchor_right = 0.48
    attribution.anchor_bottom = 0.17
    attribution.add_theme_font_size_override("font_size", 10)
    attribution.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88, 0.72))
    attribution.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(attribution)


func _build_pause_overlay(parent: Control) -> void:
    _pause_overlay = ColorRect.new()
    _pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _pause_overlay.color = Color(0.025, 0.045, 0.06, 0.78)
    _pause_overlay.visible = false
    _pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    parent.add_child(_pause_overlay)

    var panel := PanelContainer.new()
    panel.anchor_left = 0.5
    panel.anchor_top = 0.5
    panel.anchor_right = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -160.0
    panel.offset_top = -135.0
    panel.offset_right = 160.0
    panel.offset_bottom = 135.0
    _pause_overlay.add_child(panel)

    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 12)
    panel.add_child(content)

    var title := Label.new()
    title.text = "Game Paused"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    content.add_child(title)

    _add_pause_button(content, "Resume", _resume_game)
    _add_pause_button(content, "Map & Data Credits", _show_map_credits)
    _add_pause_button(content, "Return to Title", _return_to_title)

    _credits_dialog = AcceptDialog.new()
    _credits_dialog.title = "Map & Data Credits"
    _credits_dialog.dialog_text = "Map data © OpenStreetMap contributors.\nDatabase licence: Open Database License 1.0 (ODbL 1.0).\nFull licence: https://opendatacommons.org/licenses/odbl/1-0/\n\nThis game uses an offline Sandakan map snapshot generated during the build. It does not provide live traffic or live map updates. Some building heights are estimated where source data has no height/level tags."
    _credits_dialog.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(_credits_dialog)


func _add_pause_button(parent: VBoxContainer, label_text: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(240.0, 48.0)
    button.pressed.connect(callback)
    parent.add_child(button)


func _toggle_pause() -> void:
    if get_tree().paused:
        _resume_game()
    else:
        _pause_overlay.visible = true
        get_tree().paused = true


func _resume_game() -> void:
    get_tree().paused = false
    _pause_overlay.visible = false


func _return_to_title() -> void:
    get_tree().paused = false
    var result := get_tree().change_scene_to_file(TITLE_SCENE)
    if result != OK:
        push_error("Could not return to the title screen. Error: %s" % result)


func _show_map_credits() -> void:
    if _credits_dialog == null:
        return
    _credits_dialog.popup_centered(Vector2i(560, 320))
