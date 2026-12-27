extends Control
class_name BattingMinigame

signal completed(summary: Dictionary)

const SHOTS := ["defend", "drive", "cut", "pull", "flick", "loft"]
const SHOT_LABELS := {"defend": "DEFEND", "drive": "DRIVE", "cut": "CUT", "pull": "PULL", "flick": "FLICK", "loft": "LOFT"}
const NAVY := Color("#101a2b")
const GOLD := Color("#e9bd66")
const IVORY := Color("#f5f1e8")

@export var game_id := "first"

var match_state := CricketMatchState.new()
var deliveries: Array[Dictionary] = []
var delivery_index := 0
var selected_shot: StringName = &""
var phase := "select"
var phase_elapsed := 0.0
var flight_progress := 0.0
var outcome: Dictionary = {}
var pending_outcome: Dictionary = {}
var current_timing: StringName = &""
var current_field: StringName = &"boundary_guard"
var summary_label: Label
var status_label: Label
var score_label: Label
var delivery_label: Label
var timing_label: Label
var hit_button: Button
var run_row: HBoxContainer
var shot_grid: GridContainer
var result_button: Button
var batter_sprite: TextureRect

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(true)
	match_state.match_id = game_id
	deliveries = _make_deliveries()
	_build_ui()
	batter_sprite.pivot_offset = Vector2(batter_sprite.size.x * 0.54, batter_sprite.size.y * 0.75)
	_refresh_delivery()
	_play_ground_transition()

func _make_deliveries() -> Array[Dictionary]:
	if game_id == "second":
		return [
			{"kind": "good_length", "read": "Good length · just outside off", "field": "in_ring", "run_base": 1, "stumps_in_play": true},
			{"kind": "short", "read": "Short · climbing toward the body", "field": "boundary_guard", "run_base": 1, "stumps_in_play": false},
			{"kind": "wide_off", "read": "Wide outside off · reaches away", "field": "in_ring", "run_base": 1, "stumps_in_play": false},
			{"kind": "full", "read": "Full · on the front foot", "field": "boundary_guard", "run_base": 2, "stumps_in_play": true},
			{"kind": "yorker", "read": "Yorker · skidding at the base of the stumps", "field": "in_ring", "run_base": 1, "stumps_in_play": true},
			{"kind": "leg_side", "read": "Leg side · drifting toward the pads", "field": "boundary_guard", "run_base": 2, "stumps_in_play": false},
			{"kind": "short", "read": "Short again · this one stays outside off", "field": "in_ring", "run_base": 1, "stumps_in_play": false},
			{"kind": "good_length", "read": "Good length · held back a fraction", "field": "boundary_guard", "run_base": 1, "stumps_in_play": true}
		]
	return [
		{"kind": "full", "read": "Full · easy pace, middle stump", "field": "boundary_guard", "run_base": 1, "stumps_in_play": true},
		{"kind": "good_length", "read": "Good length · comfortable height", "field": "in_ring", "run_base": 1, "stumps_in_play": true},
		{"kind": "short", "read": "A little short · room to adjust", "field": "boundary_guard", "run_base": 1, "stumps_in_play": false},
		{"kind": "leg_side", "read": "Leg side · moving slowly across", "field": "boundary_guard", "run_base": 1, "stumps_in_play": false},
		{"kind": "full", "read": "Full · slower than the first", "field": "in_ring", "run_base": 1, "stumps_in_play": true},
		{"kind": "good_length", "read": "Good length · a little farther outside off", "field": "boundary_guard", "run_base": 1, "stumps_in_play": true}
	]

func _build_ui() -> void:
	var veil := ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.025, 0.055, 0.07, 0.22)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)
	batter_sprite = TextureRect.new()
	batter_sprite.texture = load("res://assets/characters/protagonist/defensive_batting.png") as Texture2D
	batter_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	batter_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	batter_sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	batter_sprite.anchor_left = 0.45
	batter_sprite.anchor_right = 0.60
	batter_sprite.anchor_top = 0.43
	batter_sprite.anchor_bottom = 0.92
	batter_sprite.offset_left = 0.0
	batter_sprite.offset_right = 0.0
	batter_sprite.offset_top = 0.0
	batter_sprite.offset_bottom = 0.0
	batter_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	batter_sprite.modulate = Color(1.0, 1.0, 1.0, 0.94)
	add_child(batter_sprite)
	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 38)
	safe.add_theme_constant_override("margin_right", 38)
	safe.add_theme_constant_override("margin_top", 22)
	safe.add_theme_constant_override("margin_bottom", 22)
	add_child(safe)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 9)
	safe.add_child(content)
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 12)
	content.add_child(header)
	var heading := _label("THE FIRST BALL" if game_id == "first" else "ANOTHER AFTER-SCHOOL GAME", 20, GOLD)
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	heading.custom_minimum_size = Vector2(300, 28)
	heading.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	header.add_child(heading)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	score_label = _label("0/0", 18, IVORY, HORIZONTAL_ALIGNMENT_RIGHT)
	score_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	score_label.custom_minimum_size = Vector2(270, 28)
	score_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	header.add_child(score_label)
	delivery_label = _label("", 15, IVORY)
	delivery_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	delivery_label.custom_minimum_size = Vector2(0, 24)
	delivery_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(delivery_label)
	var field_stage := Control.new()
	field_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(field_stage)
	var field_caption := _label("NEIGHBOURHOOD PITCH   /   WATCH THE LINE AND LENGTH", 11, Color("#c4d1bf"), HORIZONTAL_ALIGNMENT_CENTER)
	field_caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	field_caption.custom_minimum_size = Vector2(0, 22)
	field_caption.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	field_caption.offset_top = 10
	field_caption.offset_bottom = 32
	field_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field_stage.add_child(field_caption)
	status_label = _label("", 17, IVORY, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(status_label)
	timing_label = _label("Choose a shot before the ball is released.", 14, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(timing_label)
	shot_grid = GridContainer.new()
	shot_grid.columns = 2 if game_id == "first" else 3
	shot_grid.add_theme_constant_override("h_separation", 8)
	shot_grid.add_theme_constant_override("v_separation", 7)
	content.add_child(shot_grid)
	for shot in SHOTS:
		var callback := Callable(self, "_choose_shot").bind(StringName(shot))
		var button := _button(str(SHOT_LABELS[shot]), callback)
		button.name = "Shot_" + shot
		button.custom_minimum_size = Vector2(0, 39)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if game_id == "first" and shot not in ["defend", "drive"]:
			button.visible = false
		shot_grid.add_child(button)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	content.add_child(actions)
	hit_button = _button("HIT", _hit)
	hit_button.custom_minimum_size = Vector2(146, 43)
	hit_button.disabled = true
	actions.add_child(hit_button)
	run_row = actions
	var hold_button := _button("STAY PUT", func(): _finish_run_decision(false))
	hold_button.name = "HoldRunButton"
	hold_button.custom_minimum_size = Vector2(132, 43)
	hold_button.visible = false
	actions.add_child(hold_button)
	var run_button := _button("PUSH FOR ONE", func(): _finish_run_decision(true))
	run_button.name = "RunButton"
	run_button.custom_minimum_size = Vector2(158, 43)
	run_button.visible = false
	actions.add_child(run_button)
	result_button = _button("NEXT DELIVERY", _continue_delivery)
	result_button.custom_minimum_size = Vector2(186, 43)
	result_button.visible = false
	actions.add_child(result_button)
	summary_label = _label("", 13, Color("#c4d1bf"), HORIZONTAL_ALIGNMENT_CENTER)
	content.add_child(summary_label)

func _play_ground_transition() -> void:
	var cover := ColorRect.new()
	cover.name = "GroundTransitionCover"
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.color = Color(0.02, 0.025, 0.04, 1.0)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cover)
	var tween := create_tween()
	tween.tween_property(cover, "color:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(cover.queue_free)

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 0.0 or h <= 0.0:
		return
	var ground_top := h * 0.20
	draw_rect(Rect2(Vector2(0, ground_top), Vector2(w, h - ground_top)), Color(0.075, 0.20, 0.135, 0.52))
	for stripe in range(8):
		var stripe_y := ground_top + float(stripe) * (h - ground_top) / 8.0
		var stripe_color := Color(0.30, 0.48, 0.28, 0.12) if stripe % 2 == 0 else Color(0.02, 0.09, 0.065, 0.10)
		draw_rect(Rect2(Vector2(0, stripe_y), Vector2(w, (h - ground_top) / 8.0)), stripe_color)
	draw_arc(Vector2(w * 0.5, h * 0.67), minf(w * 0.43, h * 0.55), PI, TAU, 72, Color(0.82, 0.83, 0.69, 0.58), 2.0, true)
	draw_arc(Vector2(w * 0.5, h * 0.67), minf(w * 0.27, h * 0.35), PI, TAU, 64, Color(0.82, 0.83, 0.69, 0.28), 1.4, true)
	var pitch_points := PackedVector2Array([
		Vector2(w * 0.425, h * 0.30), Vector2(w * 0.575, h * 0.30),
		Vector2(w * 0.625, h * 0.83), Vector2(w * 0.375, h * 0.83)
	])
	draw_colored_polygon(pitch_points, Color(0.64, 0.49, 0.32, 0.94))
	draw_line(Vector2(w * 0.405, h * 0.55), Vector2(w * 0.595, h * 0.55), Color(0.95, 0.90, 0.75, 0.88), 2.0, true)
	draw_line(Vector2(w * 0.385, h * 0.79), Vector2(w * 0.615, h * 0.79), Color(0.95, 0.90, 0.75, 0.74), 2.0, true)
	for stump_x in [w * 0.46, w * 0.50, w * 0.54]:
		for offset in [-6.0, 0.0, 6.0]:
			draw_line(Vector2(stump_x + offset, h * 0.71), Vector2(stump_x + offset, h * 0.81), Color(0.92, 0.83, 0.60, 0.9), 2.0, true)
	# Temporary low-detail bowler silhouette until the final bowler art arrives.
	# It is staged at the far end of the perspective pitch and animates a small run-up.
	var runup_sway := sin(phase_elapsed * 13.0) * 4.0 if phase == "runup" else 0.0
	var bowler := Vector2(w * 0.50 + runup_sway, h * 0.365)
	draw_circle(bowler + Vector2(0.0, -13.0), 5.0, Color("#d7a57b"))
	draw_colored_polygon(PackedVector2Array([
		bowler + Vector2(-5.0, -7.0), bowler + Vector2(5.0, -7.0),
		bowler + Vector2(7.0, 4.0), bowler + Vector2(-7.0, 4.0)
	]), Color("#315a82"))
	var bowling_arm := bowler + Vector2(8.0, -3.0 + (sin(phase_elapsed * 13.0) * 5.0 if phase == "runup" else 0.0))
	draw_line(bowler + Vector2(5.0, -5.0), bowling_arm, Color("#d7a57b"), 3.0, true)
	draw_line(bowler + Vector2(-4.0, 3.0), bowler + Vector2(-7.0 - runup_sway * 0.4, 12.0), Color("#263547"), 3.0, true)
	draw_line(bowler + Vector2(4.0, 3.0), bowler + Vector2(7.0 + runup_sway * 0.4, 12.0), Color("#263547"), 3.0, true)
	for index in range(5):
		var fielder_x := w * (0.20 + float(index) * 0.15)
		var fielder_y := h * (0.46 + float(index % 2) * 0.20)
		if phase == "shot_flight":
			var chase := clampf(phase_elapsed / 0.72, 0.0, 1.0)
			var chase_direction := signf(_outcome_target(w, h, pending_outcome).x - fielder_x)
			fielder_x += chase_direction * chase * (7.0 + float(index % 3) * 4.0)
		var fielder := Vector2(fielder_x, fielder_y)
		var kit_color := Color("#e6c94b") if index % 2 == 0 else Color("#deede3")
		draw_circle(fielder + Vector2(0.0, -5.0), 4.0, Color("#d7a57b"))
		draw_line(fielder, fielder + Vector2(0.0, 9.0), kit_color, 4.0, true)
		draw_line(fielder + Vector2(0.0, 3.0), fielder + Vector2(-6.0, 8.0), kit_color.darkened(0.08), 2.0, true)
		draw_line(fielder + Vector2(0.0, 3.0), fielder + Vector2(6.0, 8.0), kit_color.darkened(0.08), 2.0, true)
		draw_line(fielder + Vector2(0.0, 8.0), fielder + Vector2(-4.0, 17.0), Color("#233243"), 2.0, true)
		draw_line(fielder + Vector2(0.0, 8.0), fielder + Vector2(4.0, 17.0), Color("#233243"), 2.0, true)
	if phase == "flight":
		var ball_position := Vector2(lerpf(w * 0.50, w * 0.56, flight_progress), lerpf(h * 0.37, h * 0.54, flight_progress) - sin(flight_progress * PI) * h * 0.035)
		var trail_progress := maxf(0.0, flight_progress - 0.10)
		var trail_position := Vector2(lerpf(w * 0.50, w * 0.56, trail_progress), lerpf(h * 0.37, h * 0.54, trail_progress) - sin(trail_progress * PI) * h * 0.035)
		draw_line(trail_position, ball_position, Color(1.0, 0.83, 0.64, 0.72), 3.0, true)
		var ball_radius := lerpf(3.5, 7.0, flight_progress)
		draw_circle(ball_position, ball_radius, Color("#d4473d"))
		draw_arc(ball_position, ball_radius, -0.65, 0.65, 12, Color(1, 0.88, 0.76), 1.4, true)
	elif phase == "shot_flight":
		var progress := clampf(phase_elapsed / 0.72, 0.0, 1.0)
		var target := _outcome_target(w, h, pending_outcome)
		var start := Vector2(w * 0.56, h * 0.54)
		var ball_position := start.lerp(target, progress)
		ball_position.y -= sin(progress * PI) * (24.0 + float(pending_outcome.get("runs", 0)) * 7.0)
		draw_line(start, ball_position, Color(1.0, 0.83, 0.38, 0.55), 4.0, true)
		draw_circle(ball_position, 7.0, Color("#d4473d"))
		draw_arc(ball_position, 7.0, -0.65, 0.65, 12, Color(1, 0.88, 0.76), 1.4, true)

func _process(delta: float) -> void:
	phase_elapsed += delta
	if phase == "runup":
		queue_redraw()
	if phase == "runup" and phase_elapsed >= 0.7:
		phase = "flight"
		phase_elapsed = 0.0
		flight_progress = 0.0
		status_label.text = "Ball released — time your shot."
		hit_button.disabled = true
		for button in shot_grid.get_children():
			button.disabled = false
		queue_redraw()
	elif phase == "flight":
		flight_progress = clampf(phase_elapsed / 1.5, 0.0, 1.0)
		queue_redraw()
		if flight_progress >= 1.0:
			if selected_shot.is_empty():
				selected_shot = &"defend"
			current_timing = &"miss"
			_resolve_delivery()
	elif phase == "shot_flight":
		queue_redraw()
		if phase_elapsed >= 0.72:
			_finish_outcome_animation()

func _refresh_delivery() -> void:
	if delivery_index >= deliveries.size():
		_complete_game()
		return
	var delivery: Dictionary = deliveries[delivery_index]
	current_field = StringName(delivery.get("field", "boundary_guard"))
	selected_shot = &""
	batter_sprite.rotation = 0.0
	phase = "runup"
	phase_elapsed = 0.0
	delivery_label.text = "DELIVERY %d / %d     %s" % [delivery_index + 1, deliveries.size(), str(delivery.get("read", ""))]
	status_label.text = "The bowler is setting. Watch the line and length."
	timing_label.text = "Choose a shot while the ball travels, then time your contact."
	hit_button.disabled = true
	hit_button.text = "HIT"
	hit_button.visible = true
	var hold := run_row.get_node("HoldRunButton")
	var run := run_row.get_node("RunButton")
	hold.visible = false
	run.visible = false
	result_button.visible = false
	for button in shot_grid.get_children():
		button.disabled = true
	_summary()
	queue_redraw()

func _choose_shot(shot: StringName) -> void:
	if phase != "flight":
		return
	selected_shot = shot
	hit_button.disabled = false
	status_label.text = "%s selected. Watch the ball into the hitting zone." % str(SHOT_LABELS.get(String(shot), "SHOT"))
	timing_label.text = "Tap HIT as the ball reaches the batter."
	for button in shot_grid.get_children():
		button.disabled = true

func _hit() -> void:
	if phase != "flight":
		return
	var error := absf(flight_progress - 0.83)
	if error <= 0.045:
		current_timing = &"perfect"
	elif error <= 0.13:
		current_timing = &"good"
	elif flight_progress < 0.83:
		current_timing = &"early"
	else:
		current_timing = &"late"
	_resolve_delivery()

func _resolve_delivery() -> void:
	if phase == "result" or phase == "run_choice" or phase == "shot_flight":
		return
	var delivery: Dictionary = deliveries[delivery_index]
	pending_outcome = CricketRules.evaluate(delivery, selected_shot, current_timing, current_field)
	phase = "shot_flight"
	phase_elapsed = 0.0
	# A short, restrained lean gives the existing batting pose a readable contact action.
	var swing_angle := -0.055 if selected_shot in [&"drive", &"cut"] else 0.055
	var swing := create_tween()
	swing.tween_property(batter_sprite, "rotation", swing_angle, 0.10)
	swing.tween_property(batter_sprite, "rotation", 0.0, 0.22)
	hit_button.visible = false
	status_label.text = "CONTACT — the fielders move."
	timing_label.text = str(pending_outcome.get("message", ""))
	queue_redraw()

func _finish_outcome_animation() -> void:
	outcome = pending_outcome.duplicate(true)
	if game_id == "second" and not bool(outcome.get("wicket", false)) and int(outcome.get("runs", 0)) in [1, 2, 3]:
		phase = "run_choice"
		status_label.text = "The ball is in the gap."
		timing_label.text = "Try for one more, or stay with what you have?"
		run_row.get_node("HoldRunButton").visible = true
		run_row.get_node("RunButton").visible = true
		return
	_apply_result(outcome)

func _finish_run_decision(push: bool) -> void:
	if phase != "run_choice":
		return
	if push:
		outcome = CricketRules.add_running_run(outcome, current_timing, current_field)
	_apply_result(outcome)

func _apply_result(value: Dictionary) -> void:
	phase = "result"
	match_state.apply(value)
	status_label.text = str(value.get("message", ""))
	timing_label.text = "%s timing · %s · %s" % [str(current_timing).to_upper(), str(SHOT_LABELS.get(String(selected_shot), "")), "good choice" if bool(value.get("suitable", false)) else "not the best match"]
	hit_button.visible = false
	run_row.get_node("HoldRunButton").visible = false
	run_row.get_node("RunButton").visible = false
	result_button.text = "FINISH INNINGS" if delivery_index + 1 >= deliveries.size() else "NEXT DELIVERY"
	result_button.visible = true
	_summary()
	queue_redraw()

func _continue_delivery() -> void:
	if phase == "complete":
		result_button.disabled = true
		completed.emit(match_state.to_dictionary())
		return
	if phase != "result":
		return
	delivery_index += 1
	_refresh_delivery()

func _complete_game() -> void:
	phase = "complete"
	status_label.text = "INNINGS COMPLETE  ·  %d/%d" % [match_state.score, match_state.wickets]
	timing_label.text = "Balls faced: %d   ·   Extras: %d" % [match_state.balls_faced, match_state.extras]
	shot_grid.visible = false
	hit_button.visible = false
	run_row.get_node("HoldRunButton").visible = false
	run_row.get_node("RunButton").visible = false
	result_button.text = "BACK TO THE STORY"
	result_button.visible = true
	_summary()

func _summary() -> void:
	if score_label == null:
		return
	score_label.text = "%d/%d   ·   %d legal   ·   %d faced" % [match_state.score, match_state.wickets, match_state.legal_balls, match_state.balls_faced]
	if summary_label != null:
		summary_label.text = "A boundary counts only when it reaches the rope: four after a bounce, six without one."

func _outcome_target(w: float, h: float, result: Dictionary) -> Vector2:
	if bool(result.get("wicket", false)):
		return Vector2(w * 0.58, h * 0.53)
	if str(result.get("boundary", "")) == "six":
		return Vector2(w * 0.83, h * 0.25)
	if str(result.get("boundary", "")) == "four":
		return Vector2(w * 0.88, h * 0.43)
	if int(result.get("runs", 0)) > 0:
		return Vector2(w * 0.74, h * 0.57)
	return Vector2(w * 0.42, h * 0.55)

func _label(text: String, font_size: int, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _button(text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", IVORY)
	button.add_theme_stylebox_override("normal", _button_style(false))
	button.add_theme_stylebox_override("hover", _button_style(true))
	button.add_theme_stylebox_override("pressed", _button_style(true))
	button.add_theme_stylebox_override("disabled", _button_style(false))
	button.pressed.connect(callback)
	return button

func _button_style(hover: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#29394a") if hover else Color("#172739")
	style.border_color = GOLD
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style
