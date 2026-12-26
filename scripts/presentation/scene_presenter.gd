extends Node
class_name ScenePresenter

## Applies presentation instructions separately from story text and branching.
var background_presenter: BackgroundPresenter
var character_stage: CharacterStage

func present(visual: Dictionary) -> void:
	if background_presenter != null and visual.has("background"):
		var background: Dictionary = visual["background"]
		background_presenter.set_background(
			str(background.get("path", "")),
			StringName(background.get("transition", "crossfade")),
			float(background.get("duration", 0.45))
		)
		background_presenter.set_ambience(StringName(visual.get("ambience", "none")))
	if character_stage != null:
		character_stage.apply_visuals(visual)
