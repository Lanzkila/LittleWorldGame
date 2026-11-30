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
    _apply_hud_visual_theme(screen)

    if not SaveManager.wallet_changed.is_connected(_refresh_wallet):
        SaveManager.wallet_changed.connect(_refresh_wallet)
    if not SaveManager.activity_notification.is_connected(_on_activity_notification):
        SaveManager.activity_notification.connect(_on_activity_notification)
    _refresh_wallet(SaveManager.get_coin(), SaveManager.get_diamond())
    _apply_master_volume(SaveManager.get_master_volume())



func _apply_hud_visual_theme(root: Control) -> void:
    var visual_theme := Theme.new()
    visual_theme.default_font_size = 17

    var ink := Color(0.13, 0.20, 0.19)
    var muted_ink := Color(0.36, 0.43, 0.39)
    var cream := Color(0.98, 0.95, 0.86)
    var leaf := Color(0.23, 0.46, 0.34)
    var leaf_hover := Color(0.30, 0.56, 0.41)
    var border := Color(0.70, 0.78, 0.64)

    visual_theme.set_color("font_color", "Label", ink)
    visual_theme.set_color("font_color", "Button", cream)
    visual_theme.set_color("font_hover_color", "Button", Color.WHITE)
    visual_theme.set_color("font_pressed_color", "Button", cream)
    visual_theme.set_color("font_disabled_color", "Button", Color(0.76, 0.79, 0.72))
    visual_theme.set_color("font_color", "LineEdit", ink)
    visual_theme.set_color("font_placeholder_color", "LineEdit", muted_ink)
    visual_theme.set_color("font_color", "OptionButton", cream)
    visual_theme.set_color("font_hover_color", "OptionButton", Color.WHITE)
    visual_theme.set_color("font_color", "PopupMenu", ink)
    visual_theme.set_color("font_hover_color", "PopupMenu", Color.WHITE)
    visual_theme.set_font_size("font_size", "Button", 17)
    visual_theme.set_font_size("font_size", "OptionButton", 16)
    visual_theme.set_font_size("font_size", "LineEdit", 16)

    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.97, 0.94, 0.84, 0.96)
    panel_style.border_color = border
    panel_style.set_border_width_all(1)
    panel_style.set_corner_radius_all(18)
    panel_style.set_content_margin_all(14)
    panel_style.shadow_color = Color(0.04, 0.10, 0.08, 0.22)
    panel_style.shadow_size = 7
    panel_style.shadow_offset = Vector2(0.0, 3.0)
    visual_theme.set_stylebox("panel", "PanelContainer", panel_style)
    visual_theme.set_stylebox("panel", "Panel", panel_style)

    var button_normal := StyleBoxFlat.new()
    button_normal.bg_color = leaf
    button_normal.border_color = Color(0.15, 0.36, 0.27)
    button_normal.set_border_width_all(1)
    button_normal.set_corner_radius_all(14)
    button_normal.set_content_margin_all(10)
    button_normal.shadow_color = Color(0.04, 0.12, 0.08, 0.18)
    button_normal.shadow_size = 3
    button_normal.shadow_offset = Vector2(0.0, 2.0)

    var button_hover := button_normal.duplicate() as StyleBoxFlat
    button_hover.bg_color = leaf_hover
    button_hover.border_color = Color(0.37, 0.64, 0.46)
    button_hover.shadow_size = 5

    var button_pressed := button_normal.duplicate() as StyleBoxFlat
    button_pressed.bg_color = Color(0.16, 0.36, 0.27)
    button_pressed.shadow_size = 0
    button_pressed.content_margin_top = 12.0
    button_pressed.content_margin_bottom = 8.0

    var button_disabled := button_normal.duplicate() as StyleBoxFlat
    button_disabled.bg_color = Color(0.58, 0.66, 0.58, 0.82)
    button_disabled.border_color = Color(0.55, 0.63, 0.55)
    button_disabled.shadow_size = 0

    visual_theme.set_stylebox("normal", "Button", button_normal)
    visual_theme.set_stylebox("hover", "Button", button_hover)
    visual_theme.set_stylebox("pressed", "Button", button_pressed)
    visual_theme.set_stylebox("disabled", "Button", button_disabled)
    visual_theme.set_stylebox("focus", "Button", button_hover)

    var input_style := StyleBoxFlat.new()
    input_style.bg_color = Color(1.0, 0.99, 0.94)
    input_style.border_color = border
    input_style.set_border_width_all(1)
    input_style.set_corner_radius_all(12)
    input_style.set_content_margin_all(10)
    visual_theme.set_stylebox("normal", "LineEdit", input_style)
    var input_focus := input_style.duplicate() as StyleBoxFlat
    input_focus.border_color = leaf_hover
    input_focus.set_border_width_all(2)
    visual_theme.set_stylebox("focus", "LineEdit", input_focus)

    var popup_style := panel_style.duplicate() as StyleBoxFlat
    popup_style.bg_color = Color(0.98, 0.96, 0.89, 0.99)
    visual_theme.set_stylebox("panel", "PopupMenu", popup_style)

    visual_theme.set_constant("separation", "VBoxContainer", 10)
    visual_theme.set_constant("separation", "HBoxContainer", 8)
    root.theme = visual_theme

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
    panel.custom_minimum_size = Vector2(500.0, 590.0)
    center.add_child(panel)

    var scroll := ScrollContainer.new()
    scroll.custom_minimum_size = Vector2(460.0, 550.0)
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_child(scroll)

    pause_content = VBoxContainer.new()
    pause_content.custom_minimum_size = Vector2(430.0, 0.0)
    pause_content.add_theme_constant_override("separation", 12)
    scroll.add_child(pause_content)

func _show_pause_menu() -> void:
    _clear_pause_content()
    var title := Label.new()
    title.text = "Game Paused"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    pause_content.add_child(title)

    _add_menu_button("Resume", _resume_game)
    _add_menu_button("Character Creator", _show_character_creator)
    _add_menu_button("My Animals", _show_animals_menu)
    _add_menu_button("Garden & Inventory", _show_garden_menu)
    _add_menu_button("Inventory", func(): _show_inventory_menu())
    _add_menu_button("Store", func(): _show_store_menu())
    _add_menu_button("Quest Journal", _show_quest_journal)
    _add_menu_button("Achievements", _show_achievements_menu)
    _add_menu_button("Settings", _show_settings_menu)
    _add_menu_button("Save and Exit", _save_and_exit)

func _show_character_creator() -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "Character Creator"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var description := Label.new()
    description.text = "Choose a look that feels like you."
    description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(description)

    var name_label := Label.new()
    name_label.text = "Character name"
    pause_content.add_child(name_label)

    var name_field := LineEdit.new()
    name_field.placeholder_text = "Enter a name"
    name_field.max_length = 18
    name_field.text = SaveManager.get_character_name()
    pause_content.add_child(name_field)

    _add_character_picker("Skin tone", "skin_tone", [
        {"id": "light", "label": "Light"},
        {"id": "warm", "label": "Warm"},
        {"id": "tan", "label": "Tan"},
        {"id": "deep", "label": "Deep"}
    ])
    _add_character_picker("Hairstyle", "hair_style", [
        {"id": "short", "label": "Short"},
        {"id": "bob", "label": "Bob"},
        {"id": "long", "label": "Long"},
        {"id": "curly", "label": "Curly"},
        {"id": "ponytail", "label": "Ponytail"}
    ])
    _add_character_picker("Hair colour", "hair_color", [
        {"id": "dark_brown", "label": "Dark brown"},
        {"id": "black", "label": "Black"},
        {"id": "blonde", "label": "Blonde"},
        {"id": "auburn", "label": "Auburn"},
        {"id": "pink", "label": "Pink"}
    ])
    _add_character_picker("Outfit style", "outfit", [
        {"id": "casual", "label": "Casual"},
        {"id": "overalls", "label": "Overalls"},
        {"id": "dress", "label": "Dress"}
    ])
    _add_character_picker("Top colour", "top_color", [
        {"id": "ocean_blue", "label": "Ocean blue"},
        {"id": "coral", "label": "Coral"},
        {"id": "leaf_green", "label": "Leaf green"},
        {"id": "sunshine_yellow", "label": "Sunshine yellow"},
        {"id": "lavender", "label": "Lavender"}
    ])
    _add_character_picker("Bottom colour", "bottom_color", [
        {"id": "navy", "label": "Navy"},
        {"id": "denim", "label": "Denim"},
        {"id": "sand", "label": "Sand"},
        {"id": "plum", "label": "Plum"}
    ])
    _add_character_picker("Accessory", "accessory", [
        {"id": "none", "label": "None"},
        {"id": "cap", "label": "Cap"},
        {"id": "flower_crown", "label": "Flower crown"}
    ])

    _add_menu_button("Save name and finish", func():
        SaveManager.set_character_name(name_field.text)
        _resume_game()
    )
    _add_menu_button("Back", _show_pause_menu)

func _add_character_picker(label_text: String, key: String, options: Array) -> void:
    var label := Label.new()
    label.text = label_text
    pause_content.add_child(label)

    var selector := OptionButton.new()
    selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var appearance := SaveManager.get_character_appearance()
    var current_value := str(appearance.get(key, ""))

    for index in options.size():
        var option: Dictionary = options[index]
        selector.add_item(str(option.get("label", option.get("id", ""))))
        selector.set_item_metadata(index, str(option.get("id", "")))
        if str(option.get("id", "")) == current_value:
            selector.select(index)

    selector.item_selected.connect(func(index: int):
        _on_character_option_changed(key, str(selector.get_item_metadata(index)))
    )
    pause_content.add_child(selector)

func _on_character_option_changed(key: String, value: String) -> void:
    var appearance := SaveManager.get_character_appearance()
    appearance[key] = value
    SaveManager.set_character_appearance(appearance)
    if is_instance_valid(player_ref) and player_ref.has_method("apply_character_appearance"):
        player_ref.apply_character_appearance(SaveManager.get_character_appearance())

func _show_animals_menu() -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "My Animals"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var companions: Array = SaveManager.get_companions()
    var supplies := Label.new()
    supplies.text = "Pet snacks: %d    Farm feed: %d" % [
        SaveManager.get_pet_food_count(),
        SaveManager.get_animal_feed_count()
    ]
    supplies.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(supplies)

    var collection_label := Label.new()
    collection_label.text = "Companions: %d / 12" % companions.size()
    pause_content.add_child(collection_label)
    _add_tier_legend(pause_content)

    if companions.is_empty():
        var empty_label := Label.new()
        empty_label.text = "No companions yet. Find Milo, Buddy or Clover around the island and interact to adopt one."
        empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        pause_content.add_child(empty_label)
    else:
        for record in companions:
            var companion_id := str(record.get("id", ""))
            var species_id := str(record.get("species_id", "Animal"))
            var pet_title := Label.new()
            pet_title.text = "%s  •  %s" % [
                str(record.get("name", "Buddy")),
                species_id.capitalize()
            ]
            pause_content.add_child(pet_title)
            var animal_definition := SaveManager.get_animal_definition(species_id)
            _add_tier_badge(pause_content, str(animal_definition.get("tier", "common")))

            var status := Label.new()
            status.text = "Hunger: %d%%    Happiness: %d%%" % [
                int(record.get("hunger", 100)),
                int(record.get("happiness", 100))
            ]
            pause_content.add_child(status)

            var rename_row := HBoxContainer.new()
            var name_field := LineEdit.new()
            name_field.placeholder_text = "Give your friend a name"
            name_field.max_length = 16
            name_field.text = str(record.get("name", "Buddy"))
            name_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            rename_row.add_child(name_field)

            var save_name_button := Button.new()
            save_name_button.text = "Save"
            save_name_button.pressed.connect(func():
                if SaveManager.rename_companion(companion_id, name_field.text):
                    var cleaned_name := name_field.text.strip_edges()
                    if cleaned_name.is_empty():
                        cleaned_name = "Buddy"
                    cleaned_name = cleaned_name.substr(0, 16)
                    for pet in get_tree().get_nodes_in_group("adopted_companions"):
                        if pet.has_method("update_companion_name"):
                            pet.update_companion_name(companion_id, cleaned_name)
                _show_animals_menu()
            )
            rename_row.add_child(save_name_button)
            pause_content.add_child(rename_row)

    var farm_care_counts: Dictionary = SaveManager.get_farm_care_counts()
    var farm_care_text := "Farm care: "
    if farm_care_counts.is_empty():
        farm_care_text += "none yet"
    else:
        var first_farm_animal := true
        for species_id in farm_care_counts:
            if not first_farm_animal:
                farm_care_text += ", "
            farm_care_text += "%s (%d)" % [str(species_id).capitalize(), int(farm_care_counts[species_id])]
            first_farm_animal = false

    var farm_care_label := Label.new()
    farm_care_label.text = farm_care_text
    farm_care_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(farm_care_label)

    var discovered: Array = SaveManager.get_discovered_animals()
    var discovered_text := "Wildlife discovered: "
    if discovered.is_empty():
        discovered_text += "none yet"
    else:
        var first := true
        for species in discovered:
            if not first:
                discovered_text += ", "
            discovered_text += str(species).capitalize()
            first = false

    var discovery_label := Label.new()
    discovery_label.text = discovered_text
    discovery_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(discovery_label)

    var species_title := Label.new()
    species_title.text = "Island species collection"
    pause_content.add_child(species_title)
    var known_species: Array = SaveManager.get_discovered_animals()
    for species_definition in SaveManager.get_animal_catalog_records():
        var species_id := str(species_definition.get("id", ""))
        var species_row := HBoxContainer.new()
        species_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var species_label := Label.new()
        var has_species := known_species.has(species_id) or SaveManager.has_companion_species(species_id)
        if str(species_definition.get("role", "")) == "farm":
            has_species = true
        species_label.text = "%s  •  %s" % [
            str(species_definition.get("name", species_id.capitalize())),
            "Collected" if has_species else "Not collected"
        ]
        species_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        species_row.add_child(species_label)
        _add_tier_badge(species_row, str(species_definition.get("tier", "common")))
        pause_content.add_child(species_row)

    _add_menu_button("Back", _show_pause_menu)

func _show_garden_menu() -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "Garden & Inventory"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var description := Label.new()
    description.text = "Choose a seed, then interact with an empty garden plot. Water crops twice to grow them; nothing wilts while you are away."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(description)
    _add_tier_legend(pause_content)

    var seed_title := Label.new()
    seed_title.text = "Seeds"
    pause_content.add_child(seed_title)

    var selector := OptionButton.new()
    selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var available_seeds: Array = SaveManager.get_available_seed_ids()
    var selected_seed := SaveManager.get_selected_seed()
    for index in available_seeds.size():
        var seed_id := str(available_seeds[index])
        var crop_id := SaveManager.get_crop_id_for_seed(seed_id)
        var plant_definition := SaveManager.get_plant_definition(crop_id)
        var tier_name := SaveManager.get_tier_name(str(plant_definition.get("tier", "common")))
        selector.add_item("%s  •  %s  × %d" % [
            SaveManager.get_seed_display_name(seed_id),
            tier_name,
            int(SaveManager.get_seed_counts().get(seed_id, 0))
        ])
        selector.set_item_metadata(index, seed_id)
        if seed_id == selected_seed:
            selector.select(index)
    if available_seeds.is_empty():
        selector.add_item("No seeds available")
        selector.disabled = true
    pause_content.add_child(selector)

    var selected_seed_label := Label.new()
    selected_seed_label.text = _format_selected_seed(selected_seed)
    pause_content.add_child(selected_seed_label)

    selector.item_selected.connect(func(index: int):
        var seed_id := str(selector.get_item_metadata(index))
        if SaveManager.set_selected_seed(seed_id):
            selected_seed_label.text = _format_selected_seed(seed_id)
    )

    var crop_guide_title := Label.new()
    crop_guide_title.text = "Crop collection tiers"
    pause_content.add_child(crop_guide_title)
    for crop_record in SaveManager.get_plant_catalog_records():
        var crop_row := HBoxContainer.new()
        crop_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var crop_label := Label.new()
        crop_label.text = "%s  •  %s" % [
            str(crop_record.get("name", "Crop")),
            str(crop_record.get("category", "plant")).capitalize()
        ]
        crop_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        crop_row.add_child(crop_label)
        _add_tier_badge(crop_row, str(crop_record.get("tier", "common")))
        pause_content.add_child(crop_row)

    var produce_title := Label.new()
    produce_title.text = "Harvested produce"
    pause_content.add_child(produce_title)

    var produce_label := Label.new()
    produce_label.text = _format_inventory_counts(SaveManager.get_produce_counts())
    produce_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(produce_label)

    var crafted_title := Label.new()
    crafted_title.text = "Crafted items"
    pause_content.add_child(crafted_title)

    var crafted_label := Label.new()
    crafted_label.text = _format_inventory_counts(SaveManager.get_crafted_counts())
    crafted_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(crafted_label)

    var recipe := SaveManager.get_recipe_definition("veggie_basket")
    var recipe_name := str(recipe.get("name", "Veggie Basket"))
    var recipe_info := Label.new()
    recipe_info.text = recipe_name + "\nRequires: 2 Carrots + 2 Tomatoes"
    recipe_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(recipe_info)

    var craftable_count := SaveManager.get_recipe_craftable_count("veggie_basket")
    var craft_button := Button.new()
    craft_button.text = "Craft %s  (ready: %d)" % [recipe_name, craftable_count]
    craft_button.custom_minimum_size = Vector2(250.0, 48.0)
    craft_button.disabled = craftable_count <= 0
    craft_button.pressed.connect(func():
        if SaveManager.craft_item("veggie_basket"):
            _show_garden_menu()
    )
    pause_content.add_child(craft_button)

    _add_menu_button("Back", _show_pause_menu)


func _show_inventory_menu(category_filter: String = "All") -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "Inventory"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var balance := Label.new()
    balance.text = "Coin: %d    Diamond: %d" % [SaveManager.get_coin(), SaveManager.get_diamond()]
    balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(balance)

    var category_selector := OptionButton.new()
    category_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var categories: Array = SaveManager.get_inventory_categories()
    for index in categories.size():
        var category := str(categories[index])
        category_selector.add_item(category)
        category_selector.set_item_metadata(index, category)
        if category == category_filter:
            category_selector.select(index)
    category_selector.item_selected.connect(func(index: int):
        _show_inventory_menu(str(category_selector.get_item_metadata(index)))
    )
    pause_content.add_child(category_selector)
    _add_tier_legend(pause_content)

    var items: Array = SaveManager.get_inventory_items(category_filter)
    if items.is_empty():
        var empty_label := Label.new()
        empty_label.text = "Nothing in this category yet. Visit the Store or explore the island to collect more items."
        empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        pause_content.add_child(empty_label)
    else:
        var grid := GridContainer.new()
        grid.columns = 2
        grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        grid.add_theme_constant_override("h_separation", 10)
        grid.add_theme_constant_override("v_separation", 10)
        pause_content.add_child(grid)

        for item in items:
            var card := PanelContainer.new()
            card.custom_minimum_size = Vector2(180.0, 122.0)
            grid.add_child(card)

            var card_content := VBoxContainer.new()
            card_content.add_theme_constant_override("separation", 5)
            card.add_child(card_content)

            var preview_row := HBoxContainer.new()
            card_content.add_child(preview_row)

            var preview := ColorRect.new()
            preview.custom_minimum_size = Vector2(34.0, 34.0)
            preview.color = Color.from_string(str(item.get("color", "#91B8A1")), Color(0.55, 0.72, 0.62))
            preview_row.add_child(preview)

            var item_name := Label.new()
            item_name.text = str(item.get("name", item.get("id", "Item")))
            item_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            item_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            card_content.add_child(item_name)
            _add_tier_badge(card_content, str(item.get("tier", "")))

            var quantity := Label.new()
            quantity.text = "Owned: %d" % int(item.get("quantity", 1))
            card_content.add_child(quantity)

            var description := Label.new()
            description.text = str(item.get("description", ""))
            description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            description.add_theme_font_size_override("font_size", 12)
            card_content.add_child(description)

    _add_menu_button("Back", _show_pause_menu)

func _show_store_menu(category_filter: String = "All", feedback_message: String = "") -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "Island Store"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var balance := Label.new()
    balance.text = "Coin: %d    Diamond: %d" % [SaveManager.get_coin(), SaveManager.get_diamond()]
    balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(balance)

    var description := Label.new()
    description.text = "Use Coin and Diamond earned in the game. Every purchase asks for confirmation; no real-money payments are used."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(description)

    if not feedback_message.is_empty():
        var feedback := Label.new()
        feedback.text = feedback_message
        feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        pause_content.add_child(feedback)

    var category_selector := OptionButton.new()
    category_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var categories: Array = SaveManager.get_store_categories()
    for index in categories.size():
        var category := str(categories[index])
        category_selector.add_item(category)
        category_selector.set_item_metadata(index, category)
        if category == category_filter:
            category_selector.select(index)
    category_selector.item_selected.connect(func(index: int):
        _show_store_menu(str(category_selector.get_item_metadata(index)))
    )
    pause_content.add_child(category_selector)
    _add_tier_legend(pause_content)

    var store_items: Array = SaveManager.get_store_items(category_filter)
    if store_items.is_empty():
        var empty_label := Label.new()
        empty_label.text = "There are no items in this category."
        pause_content.add_child(empty_label)
    else:
        var grid := GridContainer.new()
        grid.columns = 2
        grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        grid.add_theme_constant_override("h_separation", 10)
        grid.add_theme_constant_override("v_separation", 10)
        pause_content.add_child(grid)

        for store_item in store_items:
            var store_id := str(store_item.get("id", ""))
            var target_item_id := str(store_item.get("item_id", ""))
            var card := PanelContainer.new()
            card.custom_minimum_size = Vector2(180.0, 168.0)
            grid.add_child(card)

            var card_content := VBoxContainer.new()
            card_content.add_theme_constant_override("separation", 5)
            card.add_child(card_content)

            var preview := ColorRect.new()
            preview.custom_minimum_size = Vector2(34.0, 34.0)
            var item_definition := SaveManager.get_item_definition(target_item_id)
            preview.color = Color.from_string(
                str(item_definition.get("color", "#91B8A1")),
                Color(0.55, 0.72, 0.62)
            )
            card_content.add_child(preview)

            var item_name := Label.new()
            item_name.text = str(store_item.get("name", target_item_id))
            item_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            card_content.add_child(item_name)
            _add_tier_badge(card_content, str(item_definition.get("tier", "")))

            var currency := str(store_item.get("currency", "coin"))
            var price := int(store_item.get("price", 0))
            var quantity: int = maxi(1, int(store_item.get("quantity", 1)))
            var price_label := Label.new()
            price_label.text = "%s %d  •  Qty %d" % [currency.capitalize(), price, quantity]
            card_content.add_child(price_label)

            var item_description := Label.new()
            item_description.text = str(store_item.get("description", ""))
            item_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            item_description.add_theme_font_size_override("font_size", 12)
            card_content.add_child(item_description)

            var is_owned := not bool(store_item.get("stackable", false)) and SaveManager.is_inventory_item_owned(target_item_id)
            var can_afford := SaveManager.can_afford_store_item(store_id)
            var buy_button := Button.new()
            if is_owned:
                buy_button.text = "Owned"
            elif can_afford:
                buy_button.text = "Buy"
            else:
                buy_button.text = "Not enough " + currency.capitalize()
            buy_button.disabled = is_owned or not can_afford
            buy_button.pressed.connect(func():
                _show_store_confirmation(store_id, category_filter)
            )
            card_content.add_child(buy_button)

    _add_menu_button("Back", _show_pause_menu)

func _show_store_confirmation(store_id: String, category_filter: String) -> void:
    var item := SaveManager.get_store_item(store_id)
    if item.is_empty():
        _show_store_menu(category_filter, "That Store item is unavailable.")
        return

    _clear_pause_content()
    var title := Label.new()
    title.text = "Confirm Purchase"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var item_name := Label.new()
    item_name.text = str(item.get("name", "Item"))
    item_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    item_name.add_theme_font_size_override("font_size", 22)
    pause_content.add_child(item_name)

    var item_description := Label.new()
    item_description.text = str(item.get("description", ""))
    item_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    item_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(item_description)

    var currency := str(item.get("currency", "coin"))
    var price := int(item.get("price", 0))
    var quantity: int = maxi(1, int(item.get("quantity", 1)))
    var balance_value := SaveManager.get_coin() if currency == "coin" else SaveManager.get_diamond()
    var confirmation_details := Label.new()
    confirmation_details.text = "Cost: %s %d\nQuantity: %d\nYour balance: %d" % [
        currency.capitalize(),
        price,
        quantity,
        balance_value
    ]
    confirmation_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(confirmation_details)

    var notice := Label.new()
    notice.text = "This purchase uses only earned in-game currency."
    notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(notice)

    _add_menu_button("Confirm Purchase", func():
        if SaveManager.purchase_store_item(store_id):
            _show_store_menu(category_filter, "Purchase complete: " + str(item.get("name", "Item")) + " added to Inventory.")
        else:
            _show_store_menu(category_filter, "Purchase not completed. Check your balance or inventory.")
    )
    _add_menu_button("Cancel", func():
        _show_store_menu(category_filter)
    )

func _format_inventory_counts(counts: Dictionary) -> String:
    var entries: Array[String] = []
    for item_id in counts:
        var quantity := int(counts[item_id])
        if quantity > 0:
            entries.append("%s × %d" % [str(item_id).replace("_", " ").capitalize(), quantity])
    if entries.is_empty():
        return "None yet"
    var joined := ""
    for entry in entries:
        if not joined.is_empty():
            joined += ", "
        joined += entry
    return joined


func _show_quest_journal() -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "Quest Journal"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var description := Label.new()
    description.text = "These optional island tasks stay in your journal until you finish them. There are no daily deadlines."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(description)

    var records: Array = SaveManager.get_quest_records()
    var active_count := 0
    var completed_count := 0
    for record in records:
        var status := str(record.get("status", "available"))
        if status == "active":
            active_count += 1
        elif status == "completed":
            completed_count += 1

    var summary := Label.new()
    summary.text = "Active: %d    Completed: %d / %d" % [active_count, completed_count, records.size()]
    summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(summary)

    for record in records:
        var quest_card := PanelContainer.new()
        quest_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pause_content.add_child(quest_card)

        var content := VBoxContainer.new()
        content.add_theme_constant_override("separation", 4)
        quest_card.add_child(content)

        var npc_name := "Mira" if str(record.get("npc_id", "")) == "mira" else "Kai"
        var status := str(record.get("status", "available"))
        var status_text := "Available — talk to " + npc_name if status == "available" else status.capitalize()
        var quest_title := Label.new()
        quest_title.text = "%s  •  %s" % [str(record.get("name", "Island Task")), status_text]
        quest_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        content.add_child(quest_title)

        var objective := Label.new()
        objective.text = str(record.get("objective", record.get("description", "")))
        objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        content.add_child(objective)

        if status == "active" or status == "completed":
            var progress := Label.new()
            progress.text = "Progress: %d / %d" % [
                int(record.get("progress", 0)),
                int(record.get("target_count", 1))
            ]
            content.add_child(progress)

        var reward: Dictionary = record.get("reward", {})
        var reward_label := Label.new()
        reward_label.text = "Reward: %d %s" % [
            int(reward.get("amount", 0)),
            str(reward.get("currency", "coin")).capitalize()
        ]
        content.add_child(reward_label)

    _add_menu_button("Achievements", _show_achievements_menu)
    _add_menu_button("Back", _show_pause_menu)

func _show_achievements_menu() -> void:
    _clear_pause_content()

    var title := Label.new()
    title.text = "Achievements"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 26)
    pause_content.add_child(title)

    var records: Array = SaveManager.get_achievement_records()
    var unlocked_count := 0
    for record in records:
        if bool(record.get("unlocked", false)):
            unlocked_count += 1

    var summary := Label.new()
    summary.text = "Unlocked: %d / %d" % [unlocked_count, records.size()]
    summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_content.add_child(summary)

    var description := Label.new()
    description.text = "Small milestones for the things you discover and create around the island."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    pause_content.add_child(description)

    for record in records:
        var achievement_card := PanelContainer.new()
        achievement_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pause_content.add_child(achievement_card)

        var content := VBoxContainer.new()
        content.add_theme_constant_override("separation", 4)
        achievement_card.add_child(content)

        var is_unlocked := bool(record.get("unlocked", false))
        var achievement_title := Label.new()
        achievement_title.text = ("✓ " if is_unlocked else "○ ") + str(record.get("name", "Achievement"))
        achievement_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        content.add_child(achievement_title)

        var detail := Label.new()
        detail.text = str(record.get("description", ""))
        detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        content.add_child(detail)

        if not is_unlocked:
            var progress := Label.new()
            progress.text = "Progress: %d / %d" % [
                int(record.get("progress", 0)),
                int(record.get("target_count", 1))
            ]
            content.add_child(progress)
        else:
            var unlocked_label := Label.new()
            unlocked_label.text = "Unlocked"
            content.add_child(unlocked_label)

    _add_menu_button("Quest Journal", _show_quest_journal)
    _add_menu_button("Back", _show_pause_menu)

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
    _show_feedback_message(message)

func _on_activity_notification(message: String) -> void:
    _show_feedback_message(message)

func _show_feedback_message(message: String) -> void:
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


func _format_selected_seed(seed_id: String) -> String:
    if seed_id.is_empty():
        return "Selected seed: none"
    var crop_id := SaveManager.get_crop_id_for_seed(seed_id)
    var plant_definition := SaveManager.get_plant_definition(crop_id)
    var tier_name := SaveManager.get_tier_name(str(plant_definition.get("tier", "common")))
    return "Selected seed: %s  •  Tier: %s" % [SaveManager.get_seed_display_name(seed_id), tier_name]

func _add_tier_badge(parent: Control, tier_id: String) -> void:
    if tier_id.is_empty():
        return
    var badge := Label.new()
    badge.text = "Tier: " + SaveManager.get_tier_name(tier_id)
    badge.add_theme_font_size_override("font_size", 13)
    badge.add_theme_color_override("font_color", SaveManager.get_tier_color(tier_id))
    parent.add_child(badge)


func _add_tier_legend(parent: Control) -> void:
    var caption := Label.new()
    caption.text = "Tier guide"
    caption.add_theme_font_size_override("font_size", 12)
    parent.add_child(caption)

    var grid := GridContainer.new()
    grid.columns = 3
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 10)
    grid.add_theme_constant_override("v_separation", 3)
    for tier_id in SaveManager.get_tier_ids():
        var tier_label := Label.new()
        tier_label.text = SaveManager.get_tier_name(str(tier_id))
        tier_label.add_theme_font_size_override("font_size", 12)
        tier_label.add_theme_color_override("font_color", SaveManager.get_tier_color(str(tier_id)))
        grid.add_child(tier_label)
    parent.add_child(grid)
