extends Control

## Small, quiet bird silhouettes animate in the open sky on outdoor beats.
## They are drawn as a scene effect, not a stand-in for character artwork.
var enabled := false
var elapsed := 0.0

func _draw() -> void:
	if not enabled:
		return
	var frame := size
	if frame.x <= 0.0 or frame.y <= 0.0:
		return
	var ink := Color(0.13, 0.15, 0.18, 0.76)
	for index in range(3):
		var x := fposmod(elapsed * (13.0 + float(index) * 2.0) + float(index) * frame.x * 0.31, frame.x + 80.0) - 40.0
		var y := frame.y * (0.16 + float(index) * 0.055) + sin(elapsed * 0.7 + float(index)) * 4.0
		var wing := 4.5 + float(index % 2) * 1.5
		var flap := sin(elapsed * 3.2 + float(index) * 1.7) * 1.5
		var center := Vector2(x, y)
		draw_line(center + Vector2(-wing, flap), center + Vector2(0.0, 0.0), ink, 1.7, true)
		draw_line(center + Vector2(0.0, 0.0), center + Vector2(wing, flap), ink, 1.7, true)
