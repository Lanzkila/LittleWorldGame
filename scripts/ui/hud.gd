extends CanvasLayer

var wallet_label: Label
var prompt_panel: PanelContainer
var prompt_label: Label
var feedback_panel: PanelContainer
var feedback_label: Label
var interact_button: Button
var pause_overlay: ColorRect
var pause_content: VBoxContainer
var player_ref: Node
var _is_mobile: bool = false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _is_mobile = OS.has_feature("mobile")

    var screen := Control.new()
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(screen)

    _build_wallet(screen)
    _build_prompt(screen)
    _build_feedback(screen)
    _build_pause_ui(screen)

    if _is_mobile:
        _build_touch_pad(screen)

    if not SaveManager.wallet_changed.is_connected(_refresh_wallet):
        SaveManager.wallet_changed.connect(_refresh_wallet)
    _refresh_wallet(SaveManager.get_coin(), SaveManager.get_diamond())
    _apply_master_volume(SaveManager.get_master_volume())

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("pause") and not event.is_echo():
        toggle_pause()
        get_viewport().set_input_as_handled()

func set_player(value: Node) -> void:
    player_ref = value
    if not player_ref.is_connected("interaction_prompt_changed", Callable(self, "_on_interaction_prompt_changed")):
        player_ref.connect("interaction_prompt_changed", Callable(self, "_on_interaction_prompt_changed"))
    if not player_ref.is_connected("interaction_feedback", Callable(self, "_on_interaction_feedback")):
        player_ref.connect("interaction_feedback", Callable(self, "_on_interaction_feedback"))

func _build_wallet(parent: Control) -> void:
    var wallet_panel := PanelContainer.new()
    wallet_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
    wallet_panel.offset_left = 22.0
    wallet_panel.offset_top = 22.0
    wallet_panel.offset_right = 360.0
    wallet_panel.offset_bottom = 76.0
    parent.add_child(wallet_panel)

    wallet_label = Label.new()
    wallet_label.add_theme_font_size_override("font_size", 20)
    wallet_panel.add_child(wallet_label)

    var pause_button := Button.new()
    pause_button.text = "Pause"
    pause_button.custom_minimum_size = Vector2(104.0, 54.0)
    pause_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
    pause_button.offset_left = -126.0
    pause_button.offset_top = 22.0
    pause_button.offset_right = -22.0
    pause_button.offset_bottom = 76.0
    pause_button.pressed.connect(toggle_pause)
    parent.add_child(pause_button)

func _build_prompt(parent: Control) -> void:
    prompt_panel = PanelContainer.new()
    prompt_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
    prompt_panel.offset_left = -220.0
    prompt_panel.offset_top = -112.0
    prompt_panel.offset_right = 220.0
    prompt_panel.offset_bottom = -62.0
    prompt_panel.visible = false
    parent.add_child(prompt_panel)

    prompt_label = Label.new()
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.add_theme_font_size_override("font_size", 18)
    prompt_panel.add_child(prompt_label)

    if _is_mobile:
        interact_button = Button.new()
        interact_button.text = "Interact"
        interact_button.custom_minimum_size = Vector2(132.0, 58.0)
        interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
        interact_button.offset_left = -158.0
        interact_button.offset_top = -220.0
        interact_button.offset_right = -22.0
        interact_button.offset_bottom = -150.0
        interact_button.visible = false
        interact_button.pressed.connect(_on_interact_pressed)
        parent.add_child(interact_button)

func _build_feedback(parent: Control) -> void:
    feedback_panel = PanelContainer.new()
    feedback_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
    feedback_panel.offset_left = -240.0
    feedback_panel.offset_top = 96.0
    feedback_panel.offset_right = 240.0
    feedback_panel.offset_bottom = 176.0
    feedback_panel.visible = false
    parent.add_child(feedback_panel)

    feedback_label = Label.new()
    feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    feedback_label.add_theme_font_size_override("font_size", 18)
    feedback_panel.add_child(feedback_label)

func _build_pause_ui(parent: Control) -> void:
    pause_overlay = ColorRect.new()
    pause_overlay.color = Color(0.03, 0.05, 0.08, 0.72)
    pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_overlay.visible = false
    pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    parent.add_child(pause_overlay)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_overlay.add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(340.0, 280.0)
    center.add_child(panel)

    pause_content = VBoxContainer.new()
    pause_content.add_theme_constant_override("separation", 12)
    panel.add_child(pause_content)

func _show_pause_menu() -> void:
    _clear_pause_content()
    var title := Label.new()
    title.text = "Game Paused"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    pause_content.add_child(title)

    _add_menu_button("Resume", _resume_game)
    _add_menu_button("Settings", _show_settings_menu)
    _add_menu_button("Save and Exit", _save_and_exit)

func _show_settings_menu() -> void:
    _clear_pause_content()
    var title := Label.new()
    title.text = "Settings"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    pause_content.add_child(title)

    var volume_label := Label.new()
    volume_label.text = "Master volume"
    pause_content.add_child(volume_label)

    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 100.0
    slider.step = 5.0
    slider.value = SaveManager.get_master_volume() * 100.0
    slider.value_changed.connect(_on_master_volume_changed)
    slider.drag_ended.connect(_on_master_volume_drag_ended)
    slider.focus_exited.connect(func(): SaveManager.save_game())
    pause_content.add_child(slider)

    var volume_value := Label.new()
    volume_value.text = "%d%%" % int(slider.value)
    slider.value_changed.connect(func(value: float): volume_value.text = "%d%%" % int(value))
    pause_content.add_child(volume_value)

    _add_menu_button("Back", _show_pause_menu)

func _clear_pause_content() -> void:
    for child in pause_content.get_children():
        child.queue_free()

func _add_menu_button(label_text: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(250.0, 48.0)
    button.pressed.connect(callback)
    pause_content.add_child(button)

func toggle_pause() -> void:
    if get_tree().paused:
        _resume_game()
        return

    pause_overlay.visible = true
    get_tree().paused = true
    _show_pause_menu()

func _resume_game() -> void:
    get_tree().paused = false
    pause_overlay.visible = false

func _save_and_exit() -> void:
    SaveManager.save_game()
    get_tree().paused = false
    get_tree().quit()

func _on_master_volume_changed(value: float) -> void:
    SaveManager.set_master_volume(value / 100.0)
    _apply_master_volume(value / 100.0)

func _on_master_volume_drag_ended(_value_changed: bool) -> void:
    SaveManager.save_game()

func _apply_master_volume(value: float) -> void:
    var master_bus := AudioServer.get_bus_index("Master")
    if master_bus < 0:
        return
    var clamped_value := clampf(value, 0.0, 1.0)
    AudioServer.set_bus_mute(master_bus, clamped_value <= 0.001)
    if clamped_value > 0.001:
        AudioServer.set_bus_volume_db(master_bus, linear_to_db(clamped_value))

func _refresh_wallet(_coin: int, _diamond: int) -> void:
    if wallet_label == null:
        return
    wallet_label.text = "Coin: %d    Diamond: %d" % [
        SaveManager.get_coin(),
        SaveManager.get_diamond()
    ]

func _on_interaction_prompt_changed(prompt: String) -> void:
    prompt_panel.visible = not prompt.is_empty()
    if prompt.is_empty():
        prompt_label.text = ""
    elif _is_mobile:
        prompt_label.text = "Nearby: " + prompt
    else:
        prompt_label.text = "Press E to interact: " + prompt

    if interact_button != null:
        interact_button.visible = _is_mobile and not prompt.is_empty()

func _on_interaction_feedback(message: String) -> void:
    feedback_label.text = message
    feedback_panel.visible = true
    get_tree().create_timer(4.0).timeout.connect(func():
        if is_instance_valid(feedback_panel):
            feedback_panel.visible = false
    )

func _on_interact_pressed() -> void:
    if is_instance_valid(player_ref) and player_ref.has_method("interact_with_current"):
        player_ref.interact_with_current()

func _build_touch_pad(parent: Control) -> void:
    var pad := GridContainer.new()
    pad.columns = 3
    pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    pad.offset_left = 22.0
    pad.offset_top = -210.0
    pad.offset_right = 222.0
    pad.offset_bottom = -20.0
    pad.add_theme_constant_override("h_separation", 5)
    pad.add_theme_constant_override("v_separation", 5)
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
    cell.custom_minimum_size = Vector2(60.0, 60.0)
    return cell

func _make_move_button(label_text: String, action: StringName) -> Button:
    var button := Button.new()
    button.text = label_text
    button.custom_minimum_size = Vector2(60.0, 60.0)
    button.focus_mode = Control.FOCUS_NONE
    button.button_down.connect(func(): Input.action_press(action))
    button.button_up.connect(func(): Input.action_release(action))
    button.tree_exiting.connect(func(): Input.action_release(action))
    return button
