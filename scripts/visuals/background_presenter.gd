extends Control
class_name BackgroundPresenter

const AMBIENT_BIRDS_SCRIPT := preload("res://scripts/visuals/ambient_birds.gd")

@export var initial_background: Texture2D

var _current: TextureRect
var _next: TextureRect
var _ambience_layer: Control
var _ambience := &"none"
var _elapsed := 0.0

func _ready() -> void:
	set_process(true)
	resized.connect(_update_layer_pivots)
	_current = _make_layer()
	_current.texture = initial_background
	add_child(_current)
	_next = _make_layer()
	_next.modulate.a = 0.0
	add_child(_next)
	_ambience_layer = AMBIENT_BIRDS_SCRIPT.new()
	_ambience_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ambience_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ambience_layer)
	_update_layer_pivots()

func _update_layer_pivots() -> void:
	if _current != null:
		_current.pivot_offset = size * 0.5
	if _next != null:
		_next.pivot_offset = size * 0.5

func set_ambience(value: StringName) -> void:
	_ambience = value
	if _ambience_layer != null:
		_ambience_layer.set("enabled", value in [&"birds", &"outside"])
		_ambience_layer.queue_redraw()

func _process(delta: float) -> void:
	_elapsed += delta
	# A very slow, small camera drift gives outdoor illustrations life without
	# zooming in on characters or distorting the hand-painted scene.
	var drift := Vector2(sin(_elapsed * 0.15) * 2.5, cos(_elapsed * 0.11) * 1.5)
	for layer in [_current, _next]:
		if layer != null:
			layer.position = drift
	if _ambience_layer != null and _ambience in [&"birds", &"outside"]:
		_ambience_layer.set("elapsed", _elapsed)
		_ambience_layer.queue_redraw()

func set_background(path: String, transition: StringName = &"crossfade", duration := 0.45) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	var texture := load(path) as Texture2D
	if texture == null:
		return
	if _current.texture == texture or transition == &"cut":
		_current.texture = texture
		_current.modulate.a = 1.0
		_next.modulate.a = 0.0
		return
	_next.texture = texture
	_next.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	if transition == &"dip_to_black":
		tween.tween_property(_current, "modulate:a", 0.0, duration * 0.5)
		tween.chain().tween_callback(func(): _current.texture = texture)
		tween.chain().tween_property(_current, "modulate:a", 1.0, duration * 0.5)
		_next.modulate.a = 0.0
		return
	tween.tween_property(_next, "modulate:a", 1.0, duration)
	tween.tween_property(_current, "modulate:a", 0.0, duration)
	tween.chain().tween_callback(_swap_layers)

func _swap_layers() -> void:
	var old := _current
	_current = _next
	_next = old
	_next.modulate.a = 0.0

func _make_layer() -> TextureRect:
	var layer := TextureRect.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	layer.scale = Vector2(1.012, 1.012)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return layer
