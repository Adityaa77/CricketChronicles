extends Resource
class_name DialogueBeat

## Story content is kept separate from the instructions that stage its visuals.
@export var story: Dictionary = {
	"speaker_id": "",
	"speaker": "Narration",
	"text": ""
}
@export var visual: Dictionary = {
	"background": {},
	"characters": [],
	"exits": [],
	"hide": []
}
