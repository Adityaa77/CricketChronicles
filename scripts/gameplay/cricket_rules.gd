extends RefCounted
class_name CricketRules

const SUITABLE_SHOTS := {
	"full": [&"drive", &"flick", &"loft"],
	"yorker": [&"defend", &"drive"],
	"good_length": [&"defend", &"drive", &"flick"],
	"short": [&"pull", &"cut"],
	"wide_off": [&"cut", &"drive"],
	"leg_side": [&"flick", &"pull"]
}

## Deterministic resolution: delivery, chosen shot, timing and field all matter.
static func evaluate(delivery: Dictionary, shot: StringName, timing: StringName, field: StringName) -> Dictionary:
	var kind := StringName(delivery.get("kind", "good_length"))
	var matched: Array = SUITABLE_SHOTS.get(String(kind), [])
	var is_suitable := shot in matched
	var quality := 0
	match timing:
		&"perfect": quality = 3
		&"good": quality = 2
		&"early", &"late": quality = 1
		_: quality = 0
	var contact := quality > 0 and is_suitable
	var result := {
		"timing": timing,
		"shot": shot,
		"suitable": is_suitable,
		"contact": contact,
		"runs": 0,
		"extras": 0,
		"legal_ball": true,
		"balls_faced": true,
		"wicket": false,
		"dismissal": "",
		"boundary": "",
		"bounced": true,
		"runout_risk": field == &"in_ring",
		"message": "The ball passes through untouched."
	}
	if not contact:
		if kind == &"wide_off" and quality == 0:
			result["extras"] = 1
			result["legal_ball"] = false
			result["balls_faced"] = false
			result["message"] = "Wide! It misses the bat and passes outside the marked reach. One extra; the ball does not count."
		elif bool(delivery.get("stumps_in_play", false)) and (shot == &"loft" or timing == &"miss"):
			result["wicket"] = true
			result["dismissal"] = "bowled"
			result["message"] = "The ball beats the bat and clips the stumps. Bowled."
		else:
			result["message"] = "No contact. The ball carries through to the keeper."
		return result
	if shot == &"loft" and quality == 2 and field == &"in_ring":
		result["wicket"] = true
		result["dismissal"] = "caught"
		result["message"] = "The loft carries but hangs over the inner ring. A fielder settles under it — caught."
		return result

	var run_base := int(delivery.get("run_base", 1))
	var runs := run_base
	if not is_suitable:
		runs = 0
	elif quality == 1:
		runs = 0 if shot in [&"loft", &"cut"] else 1
	elif quality == 2:
		runs = 1 if shot in [&"defend", &"flick"] else 2
	else:
		runs = 1 if shot == &"defend" else 2

	if shot == &"loft" and quality == 3 and kind in [&"full", &"good_length"]:
		result["runs"] = 6
		result["boundary"] = "six"
		result["bounced"] = false
		result["message"] = "Sweet contact. It clears the rope without bouncing — six."
		return result
	if runs > 0 and quality >= 2 and kind in [&"full", &"short", &"wide_off", &"leg_side"] and field != &"boundary_guard":
		if shot in [&"drive", &"cut", &"pull"] and quality == 3:
			result["runs"] = 4
			result["boundary"] = "four"
			result["bounced"] = true
			result["message"] = "It races along the ground and reaches the rope after bouncing — four."
			return result

	result["runs"] = runs
	if runs == 0:
		result["message"] = "The fielder cuts it off. Dot ball."
	elif runs == 1:
		result["message"] = "They take one and turn safely."
	else:
		result["message"] = "A clean gap. Two runs."
	return result

static func add_running_run(outcome: Dictionary, timing: StringName, field: StringName) -> Dictionary:
	var updated := outcome.duplicate(true)
	if int(updated.get("runs", 0)) >= 4 or bool(updated.get("wicket", false)):
		return updated
	if field == &"in_ring" and timing in [&"early", &"late"]:
		updated["wicket"] = true
		updated["dismissal"] = "run_out"
		updated["message"] = "The return is quick. The batter is short of the crease — run out."
		return updated
	updated["runs"] = int(updated.get("runs", 0)) + 1
	updated["message"] = "They call quickly and make the extra run."
	return updated
