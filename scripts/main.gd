extends Control

const TITLE_BG := EpisodeOneOpening.TITLE_BG
const CHARACTER_DEFINITIONS: Array[CharacterDefinition] = [
	preload("res://resources/characters/protagonist.tres"),
	preload("res://resources/characters/rohan.tres"),
	preload("res://resources/characters/kabir.tres")
]
const SAVE_PATH := "user://save_slot_1.json"
const SETTINGS_PATH := "user://settings.cfg"
const NAVY := Color("#101a2b")
const GOLD := Color("#e9bd66")
const IVORY := Color("#f5f1e8")
const MUTED := Color("#b9c1cb")
const FADE_TIME := 0.45

var player_name := "Aarav"
var story_flags: Dictionary = {}
var current_line := 0
var dialogue: Array[DialogueBeat] = []
var opening_stopped := false
var text_speed := 1.0
var auto_advance := false
var is_skipping := false
var theme_mode := "dark"
var history: Array[String] = []
var settings := ConfigFile.new()

var background_presenter: BackgroundPresenter
var character_stage: CharacterStage
var scene_presenter: ScenePresenter
var shade: ColorRect
var root_layer: Control
var screen: VBoxContainer
var dialogue_panel: PanelContainer
var speaker_label: Label
var body_label: Label
var advance_button: Button
var auto_timer: Timer
var text_timer: Timer
var full_text := ""
var revealed_chars := 0
var settings_return_to_dialogue := false
var active_game_id := ""
var active_game: BattingMinigame

func _ready() -> void:
	_load_settings()
	_build_shell()
	_show_title_screen()

func _build_shell() -> void:
	background_presenter = BackgroundPresenter.new()
	background_presenter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background_presenter.initial_background = load(TITLE_BG)
	add_child(background_presenter)
	shade = ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_apply_theme()
	character_stage = CharacterStage.new()
	character_stage.definitions = CHARACTER_DEFINITIONS
	character_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	character_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(character_stage)
	scene_presenter = ScenePresenter.new()
	scene_presenter.background_presenter = background_presenter
	scene_presenter.character_stage = character_stage

	root_layer = Control.new()
	root_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root_layer)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 48)
	safe.add_theme_constant_override("margin_right", 48)
	safe.add_theme_constant_override("margin_top", 34)
	safe.add_theme_constant_override("margin_bottom", 30)
	root_layer.add_child(safe)
	screen = VBoxContainer.new()
	screen.add_theme_constant_override("separation", 18)
	safe.add_child(screen)

	auto_timer = Timer.new()
	auto_timer.one_shot = true
	auto_timer.timeout.connect(_on_auto_timeout)
	add_child(auto_timer)
	text_timer = Timer.new()
	text_timer.wait_time = 0.025
	text_timer.timeout.connect(_reveal_character)
	add_child(text_timer)

func _load_settings() -> void:
	settings.load(SETTINGS_PATH)
	theme_mode = str(settings.get_value("display", "theme", "dark"))
	text_speed = clampf(float(settings.get_value("text", "speed", 1.0)), 0.5, 2.0)
	auto_advance = bool(settings.get_value("text", "auto_advance", false))

func _save_settings() -> void:
	settings.set_value("display", "theme", theme_mode)
	settings.set_value("text", "speed", text_speed)
	settings.set_value("text", "auto_advance", auto_advance)
	settings.save(SETTINGS_PATH)
	_apply_theme()

func _apply_theme() -> void:
	if shade == null:
		return
	shade.color = Color(0.025, 0.04, 0.075, 0.34) if theme_mode == "dark" else Color(0.82, 0.82, 0.78, 0.08)

func _clear_screen() -> void:
	auto_timer.stop()
	text_timer.stop()
	for child in screen.get_children():
		child.queue_free()

func _add_flex() -> void:
	var flex := Control.new()
	flex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(flex)

func _label(text: String, size: int, color: Color = IVORY, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", size)
	if theme_mode == "light":
		if color == IVORY:
			color = NAVY
		elif color == MUTED:
			color = Color("#596574")
		elif color == GOLD:
			color = Color("#8a642b")
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _button(text: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 46)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", NAVY if primary or theme_mode == "light" else IVORY)
	button.add_theme_color_override("font_hover_color", NAVY if primary or theme_mode == "light" else GOLD)
	button.add_theme_stylebox_override("normal", _button_style(primary, false))
	button.add_theme_stylebox_override("hover", _button_style(primary, true))
	button.add_theme_stylebox_override("pressed", _button_style(primary, true))
	button.add_theme_stylebox_override("focus", _button_style(primary, true))
	button.pressed.connect(callback)
	return button

func _button_style(primary: bool, hover: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = GOLD if primary or hover else (Color(0.93, 0.92, 0.87, 0.96) if theme_mode == "light" else Color(0.055, 0.085, 0.13, 0.88))
	style.border_color = GOLD if not primary else GOLD.lightened(0.12)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 17
	style.content_margin_right = 17
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _panel_style(alpha := 0.96) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var base := NAVY if theme_mode == "dark" else IVORY
	style.bg_color = Color(base.r, base.g, base.b, alpha)
	style.border_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.82)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	return style

func _dialogue_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.085, 0.91) if theme_mode == "dark" else Color(0.96, 0.94, 0.87, 0.96)
	style.border_color = Color(0.78, 0.65, 0.39, 0.94)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 26
	style.content_margin_right = 20
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	return style

func _speaker_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#71313b") if theme_mode == "dark" else Color("#302c3c")
	style.border_color = Color("#c8a458")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _small_button(text: String, callback: Callable) -> Button:
	var button := _button(text, callback)
	button.custom_minimum_size = Vector2(0, 36)
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_stylebox_override("normal", _small_button_style(false))
	button.add_theme_stylebox_override("hover", _small_button_style(true))
	button.add_theme_stylebox_override("pressed", _small_button_style(true))
	return button

func _small_button_style(active: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#162136") if theme_mode == "dark" else Color("#ece8dd")
	if active:
		style.bg_color = Color("#263653") if theme_mode == "dark" else Color("#dfd7c1")
	style.border_color = Color("#b69a62")
	style.set_border_width_all(1)
	style.set_corner_radius_all(15)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	return style

func _show_title_screen() -> void:
	_clear_screen()
	character_stage.clear_all()
	_set_background(TITLE_BG, false)
	var composition := HBoxContainer.new()
	composition.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(composition)
	var image_space := Control.new()
	image_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	composition.add_child(image_space)
	var menu := VBoxContainer.new()
	menu.custom_minimum_size = Vector2(370, 0)
	menu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu.add_theme_constant_override("separation", 13)
	composition.add_child(menu)
	menu.add_child(_label("AN ORIGINAL CRICKET VISUAL NOVEL", 11, GOLD))
	var title := _label("THE CRICKET\nCHRONICLES", 43, IVORY)
	title.add_theme_color_override("font_shadow_color", Color(0.025, 0.035, 0.055, 0.9))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	menu.add_child(title)
	menu.add_child(_label("A story about family, friendship\nand the game that changes everything.", 15, IVORY))
	var rule := ColorRect.new()
	rule.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.82)
	rule.custom_minimum_size = Vector2(240, 2)
	menu.add_child(rule)
	var new_game_button := _button("▶   NEW GAME", _show_name_entry, true)
	new_game_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.add_child(new_game_button)
	if FileAccess.file_exists(SAVE_PATH):
		var continue_button := _button("▣   CONTINUE", _load_game)
		continue_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		menu.add_child(continue_button)
	settings_return_to_dialogue = false
	var settings_button := _button("⚙   SETTINGS", _show_settings)
	settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.add_child(settings_button)
	var quit_button := _button("QUIT", _quit_game)
	quit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu.add_child(quit_button)
	menu.add_child(_label("SEASON ONE   •   THE BEGINNING", 11, GOLD))

func _show_name_entry() -> void:
	_clear_screen()
	character_stage.apply_visuals({"characters": [{
		"id": "protagonist", "position": Vector2(0.78, 1.0), "size": Vector2(0.42, 0.92),
		"transition": "none"
	}]})
	_add_flex()
	var composition := HBoxContainer.new()
	composition.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(composition)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(480, 0)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.add_theme_stylebox_override("panel", _panel_style(0.94))
	composition.add_child(card)
	var card_margin := MarginContainer.new()
	card_margin.add_theme_constant_override("margin_left", 26)
	card_margin.add_theme_constant_override("margin_right", 26)
	card_margin.add_theme_constant_override("margin_top", 26)
	card_margin.add_theme_constant_override("margin_bottom", 26)
	card.add_child(card_margin)
	var form := VBoxContainer.new()
	form.add_theme_constant_override("separation", 13)
	card_margin.add_child(form)
	form.add_child(_label("NEW GAME   /   NAME", 11, GOLD))
	form.add_child(_label("NAME YOUR PLAYER", 30, IVORY))
	form.add_child(_label("What should we call our young cricketer?", 16, MUTED))
	var name_input := LineEdit.new()
	name_input.text = player_name
	name_input.placeholder_text = "Enter protagonist name"
	name_input.max_length = 18
	name_input.custom_minimum_size = Vector2(390, 50)
	name_input.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	name_input.add_theme_font_size_override("font_size", 20)
	name_input.add_theme_color_override("font_color", IVORY if theme_mode == "dark" else NAVY)
	name_input.add_theme_color_override("font_placeholder_color", MUTED)
	name_input.add_theme_stylebox_override("normal", _panel_style(0.92))
	form.add_child(name_input)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	form.add_child(actions)
	var begin_button := _button("BEGIN STORY", func():
		player_name = name_input.text.strip_edges()
		if player_name.is_empty():
			player_name = "Aarav"
		_start_new_game()
	)
	begin_button.add_theme_stylebox_override("normal", _button_style(true, false))
	actions.add_child(begin_button)
	var back_button := _button("BACK", _show_title_screen)
	actions.add_child(back_button)
	begin_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add_flex()

func _start_new_game() -> void:
	story_flags = {
		"invite_response": "",
		"bully_response": "",
		"team_trust": 0,
		"confidence": 0,
		"fairness": 0,
		"observation": 0,
		"cricket_interest": true,
		"opening_complete": false
	}
	current_line = 0
	character_stage.clear_all()
	dialogue = EpisodeOneOpening.get_first_match_beats(player_name, story_flags)
	history.clear()
	_save_game()
	_show_dialogue()

func _show_dialogue() -> void:
	_clear_screen()
	if current_line < 0 or current_line >= dialogue.size():
		_show_episode_complete()
		return
	var entry: DialogueBeat = dialogue[current_line]
	var story: Dictionary = entry.story
	var visual: Dictionary = entry.visual
	opening_stopped = bool(story.get("hold_after", false))
	var event_kind := str(story.get("kind", "dialogue"))
	if event_kind == "choice":
		scene_presenter.present(visual)
		_show_choice_event(story)
		return
	if event_kind == "gameplay":
		scene_presenter.present(visual)
		_launch_batting_game(str(story.get("game_id", "first")))
		return
	var history_item := "%s\n%s" % [story.get("speaker", "Narration"), story.get("text", "")]
	if history.is_empty() or history.back() != history_item:
		history.append(history_item)
	scene_presenter.present(visual)
	var dialogue_root := Control.new()
	dialogue_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialogue_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(dialogue_root)
	var topbar := HBoxContainer.new()
	topbar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	topbar.offset_left = 22
	topbar.offset_right = -22
	topbar.offset_top = 14
	topbar.offset_bottom = 52
	topbar.add_theme_constant_override("separation", 8)
	dialogue_root.add_child(topbar)
	var scene_title := _label(str(visual.get("scene_label", "EPISODE 01   /   AFTER SCHOOL")), 12, GOLD)
	scene_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	scene_title.custom_minimum_size = Vector2(270, 36)
	scene_title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	topbar.add_child(scene_title)
	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(top_spacer)
	for control in [
		_small_button("AUTO " + ("✓" if auto_advance else ""), _toggle_auto),
		_small_button("SKIP " + ("✓" if is_skipping else ""), _toggle_skip),
		_small_button("HISTORY", _show_history),
		_small_button("MENU", _show_menu)
	]:
		control.custom_minimum_size = Vector2(76, 36)
		control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		topbar.add_child(control)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.add_theme_stylebox_override("panel", _dialogue_panel_style())
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	var available_width := maxf(320.0, get_viewport_rect().size.x - 112.0)
	var estimated_chars_per_line := maxf(34.0, available_width / 13.0)
	var body_lines := ceili(float(str(story.get("text", "")).length()) / estimated_chars_per_line)
	var panel_height := clampf(92.0 + float(body_lines) * 31.0, 126.0, 178.0)
	dialogue_panel.offset_left = 26
	dialogue_panel.offset_right = -26
	dialogue_panel.offset_top = -panel_height - 14.0
	dialogue_panel.offset_bottom = -18
	dialogue_root.add_child(dialogue_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	dialogue_panel.add_child(row)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 6)
	row.add_child(content)
	var name_row := HBoxContainer.new()
	name_row.custom_minimum_size = Vector2(0, 38)
	content.add_child(name_row)
	speaker_label = _label(str(story.get("speaker", "Narration")).to_upper(), 14, IVORY)
	speaker_label.add_theme_color_override("font_color", IVORY)
	speaker_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var speaker_chip := PanelContainer.new()
	speaker_chip.custom_minimum_size = Vector2(158, 36)
	speaker_chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	speaker_chip.add_theme_stylebox_override("panel", _speaker_style())
	speaker_chip.add_child(speaker_label)
	name_row.add_child(speaker_chip)
	body_label = _label("", 23, IVORY)
	body_label.add_theme_color_override("font_color", IVORY if theme_mode == "dark" else NAVY)
	body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_constant_override("line_spacing", 5)
	content.add_child(body_label)
	if opening_stopped:
		var next_mark := _label("◆", 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		next_mark.custom_minimum_size = Vector2(42, 42)
		next_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(next_mark)
	else:
		var next_button := _button("›", _advance_dialogue, true)
		next_button.custom_minimum_size = Vector2(54, 56)
		next_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		next_button.add_theme_font_size_override("font_size", 30)
		row.add_child(next_button)
	_set_dialogue_text(str(story.get("text", "")))

func _set_dialogue_text(value: String) -> void:
	full_text = value
	revealed_chars = 0
	body_label.text = ""
	text_timer.wait_time = (0.004 if is_skipping else 0.025) / maxf(text_speed, 0.1)
	text_timer.start()

func _reveal_character() -> void:
	revealed_chars += 1
	body_label.visible_characters = revealed_chars
	body_label.text = full_text
	if revealed_chars >= full_text.length():
		text_timer.stop()
		body_label.visible_characters = -1
		_schedule_auto_advance()

func _schedule_auto_advance() -> void:
	if not opening_stopped and (auto_advance or is_skipping):
		auto_timer.start(0.28 if is_skipping else 1.35)

func _on_auto_timeout() -> void:
	_advance_dialogue()

func _advance_dialogue() -> void:
	if opening_stopped:
		return
	if text_timer.time_left > 0.0:
		text_timer.stop()
		body_label.text = full_text
		body_label.visible_characters = -1
		_schedule_auto_advance()
		return
	current_line += 1
	_save_game()
	_show_dialogue()

func _toggle_auto() -> void:
	auto_advance = not auto_advance
	_save_settings()
	_show_dialogue()

func _toggle_skip() -> void:
	is_skipping = not is_skipping
	_show_dialogue()

func _show_history() -> void:
	settings_return_to_dialogue = true
	_clear_screen()
	_add_flex()
	screen.add_child(_label("DIALOGUE HISTORY", 30, GOLD))
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	scroll.add_child(list)
	for line in history:
		var parts := line.split("\n", true, 1)
		list.add_child(_label(parts[0].to_upper(), 14, GOLD))
		list.add_child(_label(parts[1] if parts.size() > 1 else "", 17, IVORY))
	screen.add_child(_button("BACK TO STORY", _show_dialogue, true))
	_add_flex()

func _show_menu() -> void:
	settings_return_to_dialogue = true
	_clear_screen()
	_add_flex()
	screen.add_child(_label("STORY MENU", 32, GOLD))
	screen.add_child(_label("Your place in the story is saved as you play.", 16, MUTED))
	screen.add_child(_button("RESUME STORY", _show_dialogue, true))
	screen.add_child(_button("SETTINGS", _show_settings))
	screen.add_child(_button("SAVE PROGRESS", _save_game))
	screen.add_child(_button("RETURN TO TITLE", _show_title_screen))
	_add_flex()

func _set_background(path: String, fade: bool) -> void:
	background_presenter.set_background(path, &"crossfade" if fade else &"cut", FADE_TIME)

func _show_choice_event(story: Dictionary) -> void:
	_clear_screen()
	# Let the protagonist and the decision card share a clean composition.
	# Interlocutors are staged again by the next dialogue beat.
	character_stage.apply_visuals({"hide": ["rohan", "classmate", "friend", "sister", "father", "kabir"]})
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(overlay)
	var topbar := HBoxContainer.new()
	topbar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	topbar.offset_left = 22
	topbar.offset_right = -22
	topbar.offset_top = 14
	topbar.offset_bottom = 52
	topbar.add_theme_constant_override("separation", 8)
	overlay.add_child(topbar)
	var decision_title := _label("EPISODE 01   /   DECISION", 12, GOLD)
	decision_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	decision_title.custom_minimum_size = Vector2(270, 36)
	decision_title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	topbar.add_child(decision_title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topbar.add_child(spacer)
	for control in [
		_small_button("HISTORY", _show_history),
		_small_button("MENU", _show_menu)
	]:
		control.custom_minimum_size = Vector2(76, 36)
		control.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		topbar.add_child(control)
	var choice_row := HBoxContainer.new()
	choice_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	choice_row.offset_left = 34
	choice_row.offset_right = -34
	choice_row.offset_top = 82
	choice_row.offset_bottom = -82
	overlay.add_child(choice_row)
	var balance := Control.new()
	balance.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_row.add_child(balance)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(440, 0)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.add_theme_stylebox_override("panel", _panel_style(0.95))
	choice_row.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	card.add_child(margin)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	margin.add_child(list)
	list.add_child(_label(str(story.get("speaker", "Your choice")).to_upper(), 11, GOLD))
	list.add_child(_label(str(story.get("text", "")), 22, IVORY))
	for option in story.get("options", []):
		var choice_id := str(story.get("choice_id", ""))
		var value := str(option.get("id", ""))
		var callback := Callable(self, "_resolve_episode_choice").bind(choice_id, value)
		var button := _button(str(option.get("label", "Choose")), callback)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(0, 50)
		list.add_child(button)
func _resolve_episode_choice(choice_id: String, value: String) -> void:
	if choice_id == "invite":
		story_flags["invite_response"] = value
		story_flags["team_trust"] = int(story_flags.get("team_trust", 0)) + (1 if value == "nervous" else 0)
		story_flags["confidence"] = int(story_flags.get("confidence", 0)) + (1 if value == "accept" else 0)
		story_flags["honesty"] = 1 if value == "nervous" else 0
		story_flags["friendship"] = int(story_flags.get("friendship", 0)) + (1 if value in ["accept", "nervous"] else 0)
	elif choice_id == "family":
		story_flags["family_response"] = value
		if value == "school_first":
			story_flags["father_trust"] = int(story_flags.get("father_trust", 0)) + 1
		elif value == "honest":
			story_flags["honesty"] = int(story_flags.get("honesty", 0)) + 1
		else:
			story_flags["family_curiosity"] = true
	elif choice_id == "bully":
		story_flags["bully_response"] = value
		if value == "humour":
			story_flags["confidence"] = int(story_flags.get("confidence", 0)) + 1
		elif value == "stand_up":
			story_flags["confidence"] = int(story_flags.get("confidence", 0)) + 2
			story_flags["kabir_impression"] = int(story_flags.get("kabir_impression", 0)) - 1
		else:
			story_flags["observation"] = int(story_flags.get("observation", 0)) + 1
	var branch := EpisodeOneOpening.resolve_choice(choice_id, value, player_name)
	var selected_label := value.replace("_", " ").capitalize()
	history.append("CHOICE\n" + selected_label)
	_insert_beats_after_current(branch)
	current_line += 1
	_save_game()
	_show_dialogue()

func _launch_batting_game(game_id: String) -> void:
	_clear_screen()
	character_stage.clear_all()
	active_game_id = game_id
	var game_scene: PackedScene = preload("res://scenes/batting_minigame.tscn")
	var game := game_scene.instantiate() as BattingMinigame
	game.game_id = game_id
	game.completed.connect(_on_batting_completed)
	active_game = game
	root_layer.add_child(game)

func _on_batting_completed(result: Dictionary) -> void:
	if active_game != null and is_instance_valid(active_game):
		active_game.queue_free()
	active_game = null
	if active_game_id == "first":
		story_flags["first_match"] = result
	else:
		story_flags["second_match"] = result
	var target := 4 if active_game_id == "first" else 6
	var confidence_delta := 1 if int(result.get("score", 0)) >= target else 0
	if int(result.get("wickets", 0)) > 0:
		story_flags["learned_from_wicket"] = true
	story_flags["confidence"] = int(story_flags.get("confidence", 0)) + confidence_delta
	_insert_beats_after_current(EpisodeOneOpening.game_result_lines(active_game_id, result, player_name))
	current_line += 1
	_save_game()
	_show_dialogue()

func _insert_beats_after_current(beats: Array[DialogueBeat]) -> void:
	for index in range(beats.size() - 1, -1, -1):
		dialogue.insert(current_line + 1, beats[index])

func _show_episode_complete() -> void:
	_clear_screen()
	story_flags["opening_complete"] = true
	_save_game()
	_add_flex()
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(580, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.add_theme_stylebox_override("panel", _panel_style(0.94))
	screen.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	card.add_child(margin)
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 12)
	margin.add_child(contents)
	contents.add_child(_label("OPENING SEQUENCE COMPLETE", 12, GOLD))
	contents.add_child(_label("THE FIRST BALL", 32, IVORY))
	contents.add_child(_label("Your first neighbourhood innings is in the scorebook. The rest of Episode 1 will continue in a later build.", 17, MUTED))
	contents.add_child(_label("CONFIDENCE  %d     ROHAN TRUST  %d" % [int(story_flags.get("confidence", 0)), int(story_flags.get("team_trust", 0))], 13, GOLD))
	contents.add_child(_button("RETURN TO TITLE", _show_title_screen, true))
	_add_flex()

func _show_settings() -> void:
	_clear_screen()
	_add_flex()
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.add_theme_stylebox_override("panel", _panel_style(0.96))
	screen.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	card.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 13)
	margin.add_child(content)
	content.add_child(_label("PRESENTATION", 11, GOLD))
	content.add_child(_label("SETTINGS", 32, IVORY))
	content.add_child(_label("Choose how the story feels and reads.", 15, MUTED))
	content.add_child(_label("THEME", 12, GOLD))
	var themes := HBoxContainer.new()
	themes.add_theme_constant_override("separation", 10)
	content.add_child(themes)
	var dark_button := _button("DARK", func(): _set_theme("dark"))
	dark_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if theme_mode == "dark":
		dark_button.add_theme_stylebox_override("normal", _button_style(true, false))
	themes.add_child(dark_button)
	var light_button := _button("LIGHT", func(): _set_theme("light"))
	light_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if theme_mode == "light":
		light_button.add_theme_stylebox_override("normal", _button_style(true, false))
	themes.add_child(light_button)
	content.add_child(_label("TEXT SPEED", 12, GOLD))
	var speed := HSlider.new()
	speed.min_value = 0.5
	speed.max_value = 2.0
	speed.step = 0.25
	speed.value = text_speed
	speed.custom_minimum_size = Vector2(0, 34)
	speed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed.value_changed.connect(func(value: float):
		text_speed = value
		_save_settings()
	)
	content.add_child(speed)
	var auto_check := CheckButton.new()
	auto_check.text = "Auto advance dialogue"
	auto_check.button_pressed = auto_advance
	auto_check.add_theme_color_override("font_color", IVORY if theme_mode == "dark" else NAVY)
	auto_check.toggled.connect(func(value: bool):
		auto_advance = value
		_save_settings()
	)
	content.add_child(auto_check)
	var back_button := _button("BACK", func():
		if settings_return_to_dialogue:
			_show_dialogue()
		else:
			_show_title_screen()
	)
	back_button.add_theme_stylebox_override("normal", _button_style(true, false))
	content.add_child(back_button)
	_add_flex()

func _set_theme(value: String) -> void:
	theme_mode = value
	_save_settings()
	_show_settings()

func _quit_game() -> void:
	get_tree().quit()

func _save_game() -> void:
	var data := {"save_version": 2, "episode_id": "episode_01_the_first_ball", "player_name": player_name, "current_line": current_line, "story_flags": story_flags, "history": history}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing.")
		return
	file.store_string(JSON.stringify(data, "\t"))

func _load_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		_show_title_screen()
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		_show_title_screen()
		return
	player_name = str(parsed.get("player_name", "Aarav"))
	current_line = int(parsed.get("current_line", 0))
	var loaded_flags = parsed.get("story_flags", {})
	story_flags = loaded_flags if loaded_flags is Dictionary else {}
	history.assign(parsed.get("history", []))
	dialogue = EpisodeOneOpening.get_first_match_beats(player_name, story_flags)
	if bool(story_flags.get("opening_complete", false)):
		_show_episode_complete()
		return
	current_line = clampi(current_line, 0, dialogue.size() - 1)
	_restore_visual_state()
	_show_dialogue()

func _restore_visual_state() -> void:
	character_stage.clear_all()
	for index in range(current_line):
		var visual: Dictionary = dialogue[index].visual.duplicate(true)
		visual.erase("background")
		for character in visual.get("characters", []):
			character["transition"] = "none"
			character["duration"] = 0.0
		for exit_instruction in visual.get("exits", []):
			exit_instruction["duration"] = 0.0
		character_stage.apply_visuals(visual)
