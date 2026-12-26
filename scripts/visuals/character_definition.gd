extends Resource
class_name CharacterDefinition

## Art is keyed explicitly so a dramatic pose can use a complete bespoke image.
## `expressions` and `poses` are convenience aliases; explicit `art` keys win.
@export var character_id: StringName
@export var display_name: String
@export var default_art: Texture2D
@export var art: Dictionary = {}
@export var expressions: Dictionary = {}
@export var poses: Dictionary = {}
@export var closeups: Dictionary = {}

func resolve_art(art_key: StringName, expression: StringName = &"neutral", pose: StringName = &"neutral", closeup := false) -> Texture2D:
	var combined_key := StringName("%s__%s" % [pose, expression])
	if art.has(combined_key):
		return art[combined_key] as Texture2D
	if not art_key.is_empty() and art.has(art_key):
		return art[art_key] as Texture2D
	if closeup and closeups.has(expression):
		return closeups[expression] as Texture2D
	if expression != &"neutral" and expressions.has(expression):
		return expressions[expression] as Texture2D
	if poses.has(pose):
		return poses[pose] as Texture2D
	if expressions.has(expression):
		return expressions[expression] as Texture2D
	return default_art
