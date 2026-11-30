extends CanvasLayer

var wallet_label: Label

func _ready() -> void:
    var screen := Control.new()
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    screen.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(screen)

    var wallet_panel := PanelContainer.new()
    wallet_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
    wallet_panel.offset_left = 22.0
    wallet_panel.offset_top = 22.0
    wallet_panel.offset_right = 360.0
    wallet_panel.offset_bottom = 76.0
    screen.add_child(wallet_panel)

    wallet_label = Label.new()
    wallet_label.add_theme_font_size_override("font_size", 20)
    wallet_panel.add_child(wallet_label)

    if not SaveManager.wallet_changed.is_connected(_refresh_wallet):
        SaveManager.wallet_changed.connect(_refresh_wallet)
    _refresh_wallet(SaveManager.get_coin(), SaveManager.get_diamond())

    var help_label := Label.new()
    help_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    help_label.offset_left = -260.0
    help_label.offset_top = -48.0
    help_label.offset_right = -22.0
    help_label.offset_bottom = -18.0
    help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    help_label.add_theme_font_size_override("font_size", 16)
    help_label.text = "Use the arrows to explore" if OS.has_feature("mobile") else "W A S D  •  Move around"
    screen.add_child(help_label)

    if OS.has_feature("mobile"):
        _build_touch_pad(screen)

func _refresh_wallet(_coin: int, _diamond: int) -> void:
    if wallet_label == null:
        return
    wallet_label.text = "Coin: %d    Diamond: %d" % [
        SaveManager.get_coin(),
        SaveManager.get_diamond()
    ]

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
