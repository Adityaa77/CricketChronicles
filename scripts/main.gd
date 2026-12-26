extends Control

const SAVE_PATH := "user://save_slot_1.json"
const SETTINGS_PATH := "user://settings.cfg"
const OPENING_BG := "res://assets/backgrounds/opening_school_ground.png"

var player_name := "Aarav"
var appearance := {"preset": "Classic", "skin_tone": "Medium", "hairstyle": "Messy", "hair_colour": "Black"}
var story_flags: Dictionary = {}
var current_line := 0
var current_scene_id := "opening"
var dialogue: Array[Dictionary] = []
var theme_mode := "dark"
var text_speed := 1.0

var background: TextureRect
var tint: ColorRect
var content: VBoxContainer
var settings := ConfigFile.new()
var settings_return_to_dialogue := false

func _ready() -> void:
	_load_settings()
	_build_shell()
	_show_title_screen()

func _build_shell() -> void:
	background = TextureRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.texture = load(OPENING_BG)
	add_child(background)

	tint = ColorRect.new()
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 46)
	safe.add_theme_constant_override("margin_right", 46)
	safe.add_theme_constant_override("margin_top", 30)
	safe.add_theme_constant_override("margin_bottom", 30)
	add_child(safe)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	safe.add_child(content)
	_apply_theme()

func _apply_theme() -> void:
	if theme_mode == "dark":
		tint.color = Color(0.025, 0.045, 0.075, 0.78)
	else:
		tint.color = Color(0.92, 0.88, 0.78, 0.68)

func _load_settings() -> void:
	settings.load(SETTINGS_PATH)
	theme_mode = str(settings.get_value("display", "theme", "dark"))
	text_speed = float(settings.get_value("text", "speed", 1.0))

func _save_settings() -> void:
	settings.set_value("display", "theme", theme_mode)
	settings.set_value("text", "speed", text_speed)
	settings.save(SETTINGS_PATH)
	_apply_theme()

func _clear_content() -> void:
	for child in content.get_children():
		child.queue_free()

func _add_spacer() -> void:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(spacer)

func _make_label(value: String, size: int, colour: Color = Color.WHITE, centered := true) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", colour)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _make_button(value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(240, 52)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(callback)
	return button

func _show_title_screen() -> void:
	settings_return_to_dialogue = false
	_clear_content()
	background.texture = load(OPENING_BG)
	_add_spacer()
	content.add_child(_make_label("THE CRICKET CHRONICLES", 44, Color("#f4c66e")))
	content.add_child(_make_label("A story about family, friendship and the game that changes everything.", 19, Color("#ffffff")))
	content.add_child(_make_button("NEW GAME", _show_character_creation))
	if FileAccess.file_exists(SAVE_PATH):
		content.add_child(_make_button("CONTINUE", _load_game))
	content.add_child(_make_button("SETTINGS", func():
		settings_return_to_dialogue = false
		_show_settings()
	))
	content.add_child(_make_button("QUIT", _quit_game))
	_add_spacer()
	content.add_child(_make_label("SEASON 1  •  THE BEGINNING  •  PROTOTYPE 0.2", 12, Color("#f4c66e")))

func _show_character_creation() -> void:
	_clear_content()
	background.texture = load(OPENING_BG)
	_add_spacer()
	content.add_child(_make_label("CREATE YOUR PLAYER", 36, Color("#f4c66e")))
	content.add_child(_make_label("Choose a name and a starting appearance. More visual presets will be added with character artwork.", 16))
	var name_input := LineEdit.new()
	name_input.text = player_name
	name_input.placeholder_text = "Enter protagonist name"
	name_input.max_length = 18
	name_input.custom_minimum_size = Vector2(440, 48)
	name_input.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(name_input)

	var preset := OptionButton.new()
	preset.add_item("Appearance: Classic schoolboy", 0)
	preset.add_item("Appearance: Sporty schoolboy", 1)
	preset.add_item("Appearance: Quiet schoolboy", 2)
	preset.select(appearance.get("preset_index", 0))
	preset.custom_minimum_size = Vector2(440, 44)
	preset.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(preset)

	var hair := OptionButton.new()
	for option in ["Hairstyle: Messy", "Hairstyle: Short", "Hairstyle: Side-part"]:
		hair.add_item(option)
	hair.select(int(appearance.get("hair_index", 0)))
	hair.custom_minimum_size = Vector2(440, 44)
	hair.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(hair)

	var skin := OptionButton.new()
	for option in ["Skin tone: Light-medium", "Skin tone: Medium", "Skin tone: Deep"]:
		skin.add_item(option)
	skin.select(int(appearance.get("skin_index", 1)))
	skin.custom_minimum_size = Vector2(440, 44)
	skin.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(skin)

	content.add_child(_make_button("CONFIRM AND BEGIN", func():
		player_name = name_input.text.strip_edges()
		if player_name.is_empty():
			player_name = "Aarav"
		appearance = {"preset_index": preset.selected, "hair_index": hair.selected, "skin_index": skin.selected}
		_start_new_game()
	))
	content.add_child(_make_button("BACK", _show_title_screen))
	_add_spacer()

func _start_new_game() -> void:
	story_flags = {"first_cricket_choice": "", "team_trust": 0, "cricket_interest": true}
	current_scene_id = "opening"
	current_line = 0
	_load_opening_dialogue()
	_show_dialogue()

func _load_opening_dialogue() -> void:
	# Every dialogue entry supports its own background, portrait and expression.
	# Add a portrait path when the matching character artwork is ready.
	dialogue = [
		{"speaker": "Narration", "text": "The last bell had rung. Most students were already heading home, but the school ground was still noisy.", "background": OPENING_BG, "portrait": "", "expression": "narration"},
		{"speaker": "Narration", "text": "Near the far boundary, a group of boys had gathered around a battered cricket bat. Their laughter carried across the ground.", "background": OPENING_BG, "portrait": "", "expression": "narration"},
		{"speaker": "Rohan", "text": "Oi, are you coming or just watching again? We need one more player.", "background": OPENING_BG, "portrait": "", "expression": "friendly"},
		{"speaker": player_name, "text": "I was only passing by. I don't even have a proper bat.", "background": OPENING_BG, "portrait": "", "expression": "uncertain"},
		{"speaker": "Rohan", "text": "Since when do you need your own bat to play? Come on.", "background": OPENING_BG, "portrait": "", "expression": "encouraging"},
		{"speaker": "Kabir", "text": "That side of the ground is taken. You two should find somewhere else.", "background": OPENING_BG, "portrait": "", "expression": "hostile"},
		{"speaker": "Narration", "text": "Two boys stand behind Kabir. They have been treating the school ground like their private territory for weeks.", "background": OPENING_BG, "portrait": "", "expression": "narration"},
		{"speaker": "Rohan", "text": "It's the school ground, Kabir. Everyone gets a turn.", "background": OPENING_BG, "portrait": "", "expression": "firm"},
		{"speaker": "Kabir", "text": "I wasn't talking to you.", "background": OPENING_BG, "portrait": "", "expression": "hostile"},
		{"speaker": "Narration", "text": "Rohan glances at you. The ball is still in his hand. You could walk away, but you know this is the sort of thing that happens every day.", "background": OPENING_BG, "portrait": "", "expression": "narration"}
	]

func _show_dialogue() -> void:
	_clear_content()
	if current_line < 0 or current_line >= dialogue.size():
		_show_first_choice()
		return
	var entry: Dictionary = dialogue[current_line]
	var bg_path := str(entry.get("background", OPENING_BG))
	if ResourceLoader.exists(bg_path):
		background.texture = load(bg_path)
	else:
		background.texture = load(OPENING_BG)

	_add_spacer()
	content.add_child(_make_label("AFTER SCHOOL  •  THE SCHOOL GROUND", 14, Color("#f4c66e")))
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 220)
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.085, 0.94) if theme_mode == "dark" else Color(0.97, 0.95, 0.90, 0.96)
	style.border_color = Color("#d8ad55")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	content.add_child(panel)
	var dialogue_row := HBoxContainer.new()
	dialogue_row.add_theme_constant_override("separation", 18)
	panel.add_child(dialogue_row)
	var portrait_path := str(entry.get("portrait", ""))
	if portrait_path != "" and ResourceLoader.exists(portrait_path):
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(132, 160)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		portrait.texture = load(portrait_path)
		dialogue_row.add_child(portrait)
	var panel_content := VBoxContainer.new()
	panel_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_content.add_theme_constant_override("separation", 12)
	dialogue_row.add_child(panel_content)
	var speaker_colour := Color("#f4c66e") if theme_mode == "dark" else Color("#79502b")
	panel_content.add_child(_make_label(str(entry.get("speaker", "Narration")), 23, speaker_colour, false))
	var body_colour := Color("#f4f1e9") if theme_mode == "dark" else Color("#242424")
	var body := _make_label(str(entry.get("text", "")), 23, body_colour, false)
	body.custom_minimum_size = Vector2(0, 115)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_content.add_child(body)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	bottom.add_child(_make_button("SETTINGS", func():
		settings_return_to_dialogue = true
		_show_settings()
	))
	bottom.add_child(_make_button("SAVE", _save_game))
	bottom.add_child(_make_button("NEXT  ›", _advance_dialogue))
	content.add_child(bottom)
	_add_spacer()

func _advance_dialogue() -> void:
	current_line += 1
	if current_line >= dialogue.size():
		_show_first_choice()
	else:
		_show_dialogue()

func _show_first_choice() -> void:
	_clear_content()
	background.texture = load(OPENING_BG)
	_add_spacer()
	content.add_child(_make_label("KABIR IS WAITING FOR YOUR RESPONSE.", 17, Color("#f4c66e")))
	content.add_child(_make_label("What do you do?", 30))
	content.add_child(_make_button("Stand beside Rohan", func(): _finish_first_choice("stood_with_rohan")))
	content.add_child(_make_button("Calmly ask Kabir to let everyone play", func(): _finish_first_choice("calm_response")))
	content.add_child(_make_button("Avoid the argument and watch first", func(): _finish_first_choice("watched")))
	_add_spacer()

func _finish_first_choice(choice: String) -> void:
	story_flags["first_cricket_choice"] = choice
	if choice == "stood_with_rohan":
		story_flags["team_trust"] = 1
	_save_game()
	_clear_content()
	_add_spacer()
	content.add_child(_make_label("A SMALL DECISION. A NEW BEGINNING.", 28, Color("#f4c66e")))
	var result_text := "You step beside Rohan. Kabir rolls his eyes, but his group backs away. Rohan gives you a grateful nod."
	if choice == "calm_response":
		result_text = "You keep your voice steady and ask for a fair turn. Kabir doesn't look pleased, but a couple of nearby students have heard you."
	elif choice == "watched":
		result_text = "You avoid the argument and watch from the boundary. Rohan stays to play, and you begin noticing how the others move around the pitch."
	content.add_child(_make_label(result_text, 21))
	content.add_child(_make_button("RETURN TO TITLE", _show_title_screen))
	_add_spacer()

func _show_settings() -> void:
	_clear_content()
	_add_spacer()
	content.add_child(_make_label("SETTINGS", 36, Color("#f4c66e")))
	content.add_child(_make_label("Choose the presentation that feels comfortable.", 17))
	content.add_child(_make_button("DARK MODE  ✓" if theme_mode == "dark" else "DARK MODE", func():
		theme_mode = "dark"
		_save_settings()
		_show_settings()
	))
	content.add_child(_make_button("LIGHT MODE  ✓" if theme_mode == "light" else "LIGHT MODE", func():
		theme_mode = "light"
		_save_settings()
		_show_settings()
	))
	content.add_child(_make_label("Dialogue text speed", 17))
	var speed := HSlider.new()
	speed.min_value = 0.5
	speed.max_value = 2.0
	speed.step = 0.25
	speed.value = text_speed
	speed.custom_minimum_size = Vector2(420, 36)
	speed.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	speed.value_changed.connect(func(value: float):
		text_speed = value
		_save_settings()
	)
	content.add_child(speed)
	content.add_child(_make_button("BACK", func():
		if settings_return_to_dialogue:
			_show_dialogue()
		else:
			_show_title_screen()
	))
	_add_spacer()

func _save_game() -> void:
	var save_data := {"player_name": player_name, "appearance": appearance, "current_line": current_line, "current_scene_id": current_scene_id, "story_flags": story_flags}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing.")
		return
	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()

func _load_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		_show_title_screen()
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		_show_title_screen()
		return
	player_name = str(parsed.get("player_name", "Aarav"))
	appearance = parsed.get("appearance", {})
	current_line = int(parsed.get("current_line", 0))
	current_scene_id = str(parsed.get("current_scene_id", "opening"))
	story_flags = parsed.get("story_flags", {})
	_load_opening_dialogue()
	current_line = clampi(current_line, 0, dialogue.size() - 1)
	_show_dialogue()

func _quit_game() -> void:
	get_tree().quit()
