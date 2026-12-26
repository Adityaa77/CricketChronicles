extends Control
class_name CharacterStage

## Layout coordinates are normalized to the stage: (0, 0) is top-left.
## Instances are independent; instructions can change any subset without clearing others.
@export var definitions: Array[CharacterDefinition] = []

var _definitions: Dictionary = {}
var _instances: Dictionary = {}
var _layouts: Dictionary = {}

func _ready() -> void:
	resized.connect(_layout_all)
	for definition in definitions:
		register_definition(definition)

func register_definition(definition: CharacterDefinition) -> void:
	if definition != null and not definition.character_id.is_empty():
		_definitions[definition.character_id] = definition

func clear_all() -> void:
	for sprite in _instances.values():
		if is_instance_valid(sprite):
			sprite.queue_free()
	_instances.clear()
	_layouts.clear()

func apply_visuals(visual: Dictionary) -> void:
	for raw_id in visual.get("hide", []):
		_remove_character(StringName(raw_id))
	for exit_instruction in visual.get("exits", []):
		if exit_instruction is Dictionary:
			_exit_character(exit_instruction)
	for change in visual.get("characters", []):
		if change is Dictionary:
			_apply_character(change)

func _apply_character(change: Dictionary) -> void:
	var character_id := StringName(change.get("id", ""))
	var definition: CharacterDefinition = _definitions.get(character_id)
	if definition == null:
		return
	var sprite: TextureRect = _instances.get(character_id)
	if sprite == null:
		sprite = TextureRect.new()
		sprite.name = String(character_id)
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(sprite)
		_instances[character_id] = sprite
	var texture := definition.resolve_art(
		StringName(change.get("art_key", "")),
		StringName(change.get("expression", "neutral")),
		StringName(change.get("pose", "neutral")),
		bool(change.get("closeup", false))
	)
	if texture == null:
		sprite.visible = false
		return
	_layouts[character_id] = change.duplicate(true)
	var previous_texture := sprite.texture
	sprite.texture = texture
	sprite.visible = bool(change.get("visible", true))
	sprite.z_index = int(change.get("z_index", 0))
	var size_fraction: Vector2 = change.get("size", Vector2(0.42, 0.9))
	var anchor: Vector2 = change.get("position", Vector2(0.5, 1.0))
	var target_size := size * size_fraction
	var target_position := size * anchor - Vector2(target_size.x * 0.5, target_size.y)
	sprite.position = target_position
	sprite.size = target_size
	if size == Vector2.ZERO:
		call_deferred("_layout_all")
	var duration := maxf(0.0, float(change.get("duration", 0.2)))
	var transition := StringName(change.get("transition", "none"))
	if transition == &"enter_fade" and previous_texture == null:
		sprite.modulate.a = 0.0
		sprite.visible = true
	if transition == &"enter_left":
		sprite.position.x -= size.x * 0.12
	if transition == &"enter_right":
		sprite.position.x += size.x * 0.12
	if (transition == &"enter_fade" or transition == &"expression_fade") and previous_texture != null and previous_texture != texture:
		sprite.modulate.a = 0.0
	if transition != &"none" and duration > 0.0:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(sprite, "position", target_position, duration)
		tween.tween_property(sprite, "size", target_size, duration)
		tween.tween_property(sprite, "modulate:a", 1.0, duration)
	else:
		sprite.modulate.a = 1.0

func _remove_character(character_id: StringName) -> void:
	var sprite: TextureRect = _instances.get(character_id)
	if sprite == null:
		return
	_instances.erase(character_id)
	_layouts.erase(character_id)
	sprite.queue_free()

func _layout_all() -> void:
	for character_id in _layouts:
		var sprite: TextureRect = _instances.get(character_id)
		if sprite == null:
			continue
		var change: Dictionary = _layouts[character_id]
		var size_fraction: Vector2 = change.get("size", Vector2(0.42, 0.9))
		var anchor: Vector2 = change.get("position", Vector2(0.5, 1.0))
		sprite.size = size * size_fraction
		sprite.position = size * anchor - Vector2(sprite.size.x * 0.5, sprite.size.y)

func _exit_character(instruction: Dictionary) -> void:
	var character_id := StringName(instruction.get("id", ""))
	var sprite: TextureRect = _instances.get(character_id)
	if sprite == null:
		return
	_instances.erase(character_id)
	_layouts.erase(character_id)
	var duration := maxf(0.0, float(instruction.get("duration", 0.2)))
	var direction := StringName(instruction.get("transition", "exit_fade"))
	if duration <= 0.0:
		sprite.queue_free()
		return
	var tween := create_tween().set_parallel(true)
	tween.tween_property(sprite, "modulate:a", 0.0, duration)
	if direction == &"exit_left":
		tween.tween_property(sprite, "position:x", sprite.position.x - size.x * 0.12, duration)
	elif direction == &"exit_right":
		tween.tween_property(sprite, "position:x", sprite.position.x + size.x * 0.12, duration)
	tween.chain().tween_callback(sprite.queue_free)
