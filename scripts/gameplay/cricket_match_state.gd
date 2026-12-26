extends RefCounted
class_name CricketMatchState

var match_id := ""
var score := 0
var wickets := 0
var legal_balls := 0
var balls_faced := 0
var extras := 0
var completed_deliveries := 0
var outcomes: Array[Dictionary] = []

func apply(outcome: Dictionary) -> void:
	completed_deliveries += 1
	if bool(outcome.get("legal_ball", true)):
		legal_balls += 1
	if bool(outcome.get("balls_faced", true)):
		balls_faced += 1
	var extra_runs := int(outcome.get("extras", 0))
	extras += extra_runs
	score += int(outcome.get("runs", 0)) + extra_runs
	if bool(outcome.get("wicket", false)):
		wickets = mini(wickets + 1, 10)
	outcomes.append(outcome.duplicate(true))

func to_dictionary() -> Dictionary:
	return {
		"match_id": match_id,
		"score": score,
		"wickets": wickets,
		"legal_balls": legal_balls,
		"balls_faced": balls_faced,
		"extras": extras,
		"completed_deliveries": completed_deliveries,
		"outcomes": outcomes.duplicate(true)
	}
