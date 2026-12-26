extends RefCounted
class_name EpisodeOneOpening

const TITLE_BG := "res://assets/backgrounds/opening_school_ground.png"
const COURTYARD_BG := "res://assets/backgrounds/school_ground_dialogue_dusk.png"
# TEMP ART: the neighbourhood ground still uses the existing school-ground image;
# the batting scene adds its own perspective pitch until distinct art is supplied.
const GROUND_BG := "res://assets/backgrounds/school_ground_dialogue_dusk.png"
const CORRIDOR_BG := "res://assets/backgrounds/school_corridor_dusk.png"
const CLASSROOM_BG := "res://assets/backgrounds/classroom_dusk.png"
const HOME_BG := "res://assets/backgrounds/home_interior_evening.png"

static func get_beats(player_name: String, _flags: Dictionary = {}) -> Array[DialogueBeat]:
	var beats: Array[DialogueBeat] = []
	# Scene 1: the invitation. The invitation choice changes how the friendship begins.
	beats.append_array([
		_beat("narration", "Narration", "The final bell dragged its last note through the corridor. You waited for the crowd to thin before shouldering your schoolbag and heading toward the courtyard.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "establish"),
		_beat("narration", "Narration", "The game always looked easier from the boundary. You had watched enough to follow the ball; you weren't sure your hands could do what your eyes understood.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "wide"),
		_beat("narration", "Narration", "A rubber ball bounced off the wall, tapped the toe of your shoe, and rolled beneath the noticeboard. Someone called from the far end of the courtyard.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "wide"),
		_beat("rohan", "Rohan", "Hey, can you kick that back? The ball, not the noticeboard. We'd like to keep both.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("protagonist", player_name, "You could have asked before nearly bowling it at me.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("rohan", "Rohan", "That was a warm-up delivery. The actual one would've been much worse.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("narration", "Narration", "Rohan jogged over with a female friend from your class; another classmate followed with the ball. You knew Rohan well enough to share lunch and complain about homework. You had never joined his after-school cricket games.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("rohan", "Rohan", "We're one player short. Come to the lane ground with us.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("protagonist", player_name, "I don't play properly.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"),
		_beat("classmate", "Classmate", "Nobody here plays properly. Yesterday the boundary was a drain cover. Today it's the tea stall. The tea stall owner has not agreed to this.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("rohan", "Rohan", "And you don't have to own a bat. We have a spare one. It's old, but it hasn't complained yet.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("protagonist", player_name, "I don't have a bat. I don't know the rules. If I get out on the first ball, everyone will remember.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"),
		_beat("rohan", "Rohan", "We might remember. We won't make it a court case. Probably.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("friend", "Friend", "You watch cricket clips whenever the internet works. That's practically research.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("protagonist", player_name, "Watching someone do it and doing it are not exactly the same thing.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"),
		_beat("rohan", "Rohan", "Fair. But you can still come. First game is about finding out if you like it.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_choice("invite", "What do you tell them?", [
			{"id": "accept", "label": "All right. I'll come and try."},
			{"id": "nervous", "label": "I'm nervous. But… I'll come."},
			{"id": "excuse", "label": "Make an excuse and see if they still want you there."}
		], COURTYARD_BG, "SCENE 01   /   YOUR ANSWER", "outside")
	])
	if not str(_flags.get("invite_response", "")).is_empty():
		_insert_after_choice(beats, "invite", resolve_choice("invite", str(_flags["invite_response"]), player_name))
	# Scene 2: home and family pressure.
	beats.append_array([
		_beat("narration", "Narration", "Your friends waited while you adjusted the bag strap digging into your shoulder. The lane ground was close enough to walk to. Home was in the other direction.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"),
		_beat("narration", "Narration", "At home, the kitchen fan clicked once every turn. Your sister had spread NEET notes across the table, leaving a careful strip of space for the dinner plates.", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("sister", "Sister", "You're back early. Did the bus come on time, or did you finally outrun it?", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("protagonist", player_name, "Walked. Rohan asked me to go play cricket with them.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("sister", "Sister", "And are you going?", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("protagonist", player_name, "I don't know. I don't even have a bat.", HOME_BG, "SCENE 02   /   HOME", "inside", "close"),
		_beat("sister", "Sister", "They have one. You told me that part before you told me why you were worried.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("narration", "Narration", "Your sister returned to a page crowded with diagrams. Her exam guides were stacked beside a school fee receipt and the grocery list. She moved the receipt under the books before the ink could smear.", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("sister", "Sister", "The bus money went up again this month. Dad's trying to cover everything. A game with a borrowed bat doesn't add a new expense.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("protagonist", player_name, "He'll still say cricket takes time away from studying.", HOME_BG, "SCENE 02   /   HOME", "inside", "close"),
		_beat("sister", "Sister", "Maybe. He worries about what happens after school. He worries about money now, and about us later. Both can be true.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("father", "Father", "What's this about cricket?", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("narration", "Narration", "Your father had come in quietly. He set his work bag beside the door and looked first at you, then at the books on the table.", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("protagonist", player_name, "Rohan invited me to play for a little while. I haven't said yes yet.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("father", "Father", "A little while becomes evenings. Evening becomes missed homework. Then somebody tells you there is a fee for coaching, equipment, travel. We have to think ahead.", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("sister", "Sister", "They are playing nearby. He can go once and come back before dinner.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("father", "Father", "I know what one game can turn into. Your brother thought the same at first.", HOME_BG, "SCENE 02   /   HOME", "inside", "close"),
		_beat("narration", "Narration", "He stopped there. No explanation followed. He picked up the grocery list, checked the total, and folded it into his pocket.", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_beat("father", "Father", "Do what you need to do today. Don't make promises about tomorrow before you know what it costs.", HOME_BG, "SCENE 02   /   HOME", "inside", "wide"),
		_choice("family", "What do you say?", [
			{"id": "school_first", "label": "Promise to finish your schoolwork before playing."},
			{"id": "honest", "label": "Tell him honestly that you still want to try cricket."},
			{"id": "brother", "label": "Ask what he meant about your older brother."}
		], HOME_BG, "SCENE 02   /   AT THE TABLE", "inside"),
		_beat("sister", "Sister", "Go if you want to. You can decide what it means after you've actually played.", HOME_BG, "SCENE 02   /   HOME", "inside", "two_shot"),
		_beat("protagonist", player_name, "I'll come back before dinner.", HOME_BG, "SCENE 02   /   HOME", "inside", "close")
	])
	if not str(_flags.get("family_response", "")).is_empty():
		_insert_after_choice(beats, "family", resolve_choice("family", str(_flags["family_response"]), player_name))
	# Scene 3: informal cricket, local rules and first innings.
	beats.append_array([
		_beat("narration", "Narration", "The lane ground was a patch of open earth between a low wall and a row of shops. A drain cover marked one side. A parked scooter marked the other. Everyone agreed the scooter was not in play.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "wide"),
		_beat("rohan", "Rohan", "We use a tennis ball. One tip-and-run if it stays on the ground. If it clears the wall, six. If it hits the wall first, four. Don't hit the scooter.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_beat("classmate", "Classmate", "If it hits the tea stall, we all say it was already cracked.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_beat("rohan", "Rohan", "We do not say that. We retrieve the ball and apologise.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_beat("narration", "Narration", "A small group had already started. Someone was keeping score in the dust with a piece of chalk. Two boys argued about whether a bounce off the wall counted as a catch. The argument ended when nobody could remember who had bowled.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "wide"),
		_beat("protagonist", player_name, "How do I know where to stand?", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "close"),
		_beat("rohan", "Rohan", "Behind the crease. Feet apart, eyes on the ball. If you don't know the shot, keep it safe. A dot ball is not a disaster.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_beat("protagonist", player_name, "And if I miss?", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "close"),
		_beat("rohan", "Rohan", "Then we get the ball and try again. That's why we brought more than one.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_beat("narration", "Narration", "They handed you the worn spare. Its handle was wrapped in tape and its blade had a shallow crack. It was lighter than you expected. Your hands were not sure what to do with it.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "close"),
		_beat("classmate", "Classmate", "You can start at the other end. I'll bowl slowly. This is a tennis ball, not a dramatic film scene.", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_beat("rohan", "Rohan", "Watch the line and the bounce. Pick defend or drive before it gets to you. Tap when it reaches you. Ready?", GROUND_BG, "SCENE 03   /   THE LANE GROUND", "outside", "two_shot"),
		_game("first", GROUND_BG, "SCENE 04   /   YOUR FIRST INNINGS", "outside")
	])
	if _flags.has("first_match"):
		beats.append_array(game_result_lines("first", _flags["first_match"], player_name))
	# Scene 5: next day, school teasing and a choice that carries forward.
	beats.append_array([
		_beat("rohan", "Rohan", "How's the hand? No blisters?", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("protagonist", player_name, "Just a red mark. I kept thinking about the ball on the walk home.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "close"),
		_beat("friend", "Friend", "Was it a good shot or a good dodge? I heard there was some disagreement about that.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("protagonist", player_name, "It was a shot. I think. The ball went somewhere useful.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("rohan", "Rohan", "It went between two fielders. That's useful. You'll get better at knowing what you meant to do.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("narration", "Narration", "Three boys from the cricket group came down the corridor. The tallest one had a team list folded in his pocket. He glanced at the bag strap on your shoulder.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "wide"),
		_beat("kabir", "Kabir", "So you're the new batter. Rohan's collecting beginners now?", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("rohan", "Rohan", "He played one evening. You don't need to make it a title.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("kabir", "Kabir", "I asked him. Not you.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "two_shot"),
		_beat("protagonist", player_name, "The corridor got quieter around you. You could let the comment pass, answer lightly, or tell him to stop speaking for you.", CORRIDOR_BG, "SCENE 05   /   NEXT MORNING", "inside", "close"),
		_choice("bully", "How do you answer Kabir?", [
			{"id": "ignore", "label": "Let the comment pass and keep walking."},
			{"id": "humour", "label": "Use a light joke and don't give him a fight."},
			{"id": "stand_up", "label": "Tell him you can answer for yourself."}
		], CORRIDOR_BG, "SCENE 05   /   YOUR RESPONSE", "inside"),
	])
	if not str(_flags.get("bully_response", "")).is_empty():
		beats.append_array(resolve_choice("bully", str(_flags["bully_response"]), player_name))
	beats.append_array([
		_beat("narration", "Narration", "A notice on the courtyard board listed the dates for school cricket practice. It was not a selection form yet, just a schedule and a reminder to bring permission slips.", CLASSROOM_BG, "SCENE 05   /   THE NOTICE", "inside", "wide"),
		_beat("rohan", "Rohan", "That's school practice next month. Different thing from the lane game. You don't have to decide today.", CLASSROOM_BG, "SCENE 05   /   THE NOTICE", "inside", "two_shot"),
		_beat("protagonist", player_name, "I didn't know there was a school team.", CLASSROOM_BG, "SCENE 05   /   THE NOTICE", "inside", "two_shot"),
		_beat("rohan", "Rohan", "There is. Whether everyone gets the same chance is another question. For now, we can just play.", CLASSROOM_BG, "SCENE 05   /   THE NOTICE", "inside", "two_shot")
	])
	# Scene 6: a second game with all six shots and a running decision in play.
	beats.append_array([
		_beat("narration", "Narration", "The next afternoon the lane was louder. A breeze moved the dust across the chalk score. The same patched bat waited beside the wall. This time, you picked it up without asking.", GROUND_BG, "SCENE 06   /   ANOTHER GAME", "outside", "wide"),
		_beat("rohan", "Rohan", "You remember where you stood yesterday? Good. Today the bowling won't all come to the same place. Look at the line, look at the bounce, then commit to a shot.", GROUND_BG, "SCENE 06   /   ANOTHER GAME", "outside", "two_shot"),
		_beat("protagonist", player_name, "And if we hit into a gap?", GROUND_BG, "SCENE 06   /   ANOTHER GAME", "outside", "close"),
		_beat("rohan", "Rohan", "Call early. Don't run because the bat made a nice sound. Watch the ball and the fielder. If you hesitate, stay.", GROUND_BG, "SCENE 06   /   ANOTHER GAME", "outside", "two_shot"),
		_beat("classmate", "Classmate", "I will call. You will listen. We will both try not to blame the chalk if it goes wrong.", GROUND_BG, "SCENE 06   /   ANOTHER GAME", "outside", "two_shot"),
		_beat("narration", "Narration", "The bowler took the ball. The fielders shifted, one closer to the pitch and another toward the wall. You had seen these deliveries before, but now you had a little time to think about what each one asked of you.", GROUND_BG, "SCENE 06   /   ANOTHER GAME", "outside", "two_shot"),
		_game("second", GROUND_BG, "SCENE 06   /   THE NEXT INNINGS", "outside")
	])
	if _flags.has("second_match"):
		beats.append_array(game_result_lines("second", _flags["second_match"], player_name))
	# Scene 7: quiet ending; the brother stays a mystery and the next episode hook is small.
	beats.append_array([
		_beat("narration", "Narration", "On the walk home, you replayed the deliveries. The ones you met. The ones you reached for too soon. The call to run that you nearly missed.", HOME_BG, "SCENE 07   /   THE WALK HOME", "inside", "close"),
		_beat("sister", "Sister", "You look like someone just told you the exam was cancelled.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "wide"),
		_beat("protagonist", player_name, "Better. They asked me back tomorrow.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "two_shot"),
		_beat("sister", "Sister", "Then you have something to look forward to. I have another practice paper. We can both pretend not to be nervous.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "two_shot"),
		_beat("father", "Father", "You were at the ground again?", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "wide"),
		_beat("protagonist", player_name, "Yes. I wanted to play again. I don't know what comes after that.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "close"),
		_beat("father", "Father", "You don't have to know tonight. Keep up with school. We'll talk about the rest when there's something to talk about.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "wide"),
	])
	if not str(_flags.get("family_response", "")).is_empty():
		if str(_flags["family_response"]) == "school_first":
			beats.append(_beat("father", "Father", "You said you would keep school first. I noticed you came back when you said you would.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "wide"))
		elif str(_flags["family_response"]) == "honest":
			beats.append(_beat("father", "Father", "I heard you. Wanting to play is one thing. What it asks of you is another. We can talk when there's more than one evening to judge.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "wide"))
		else:
			beats.append(_beat("father", "Father", "I don't want to explain it tonight. I am not angry that you asked. Just give me time.", HOME_BG, "SCENE 07   /   HOME AGAIN", "inside", "wide"))
	beats.append_array([
		_beat("narration", "Narration", "Until that afternoon, cricket had always been something you watched from a distance. You didn't know what you were doing. You didn't know if you were any good. But for the first time, you weren't watching someone else play. You were out there.", HOME_BG, "EPISODE 01   /   THE FIRST BALL", "inside", "close"),
		_beat("narration", "Narration", "Tomorrow, you would find out whether the invitation was still open — and what it might cost to keep saying yes.", HOME_BG, "EPISODE 01 COMPLETE   /   TO BE CONTINUED", "inside", "close")
	])
	return beats

## Playable milestone: the school invitation through the first lane-ground innings.
## Later family and school-day scenes stay in get_beats() for subsequent work.
static func get_first_match_beats(player_name: String, flags: Dictionary = {}) -> Array[DialogueBeat]:
	var result: Array[DialogueBeat] = []
	for beat in get_beats(player_name, flags):
		var story: Dictionary = beat.story
		var scene_label := str(beat.visual.get("scene_label", ""))
		if str(story.get("kind", "")) == "gameplay" and str(story.get("game_id", "")) == "first":
			result.append(beat)
			if flags.has("first_match") and flags["first_match"] is Dictionary:
				result.append_array(game_result_lines("first", flags["first_match"], player_name))
			break
		if scene_label.begins_with("SCENE 01") or scene_label.begins_with("SCENE 03"):
			result.append(beat)
	return result

## Approval-gated opening slice. The fuller episode data stays available for
## later milestones, while New Game currently exposes only these two beats.
static func get_opening_beats(player_name: String) -> Array[DialogueBeat]:
	var beats: Array[DialogueBeat] = []
	var establish := DialogueBeat.new()
	establish.story = {
		"kind": "dialogue",
		"speaker_id": "narration",
		"speaker": "Narration",
		"text": "The last bell had just sounded. At the edge of the school courtyard, you paused with your bag still over one shoulder."
	}
	establish.visual = {
		"background": {"path": COURTYARD_BG, "transition": "crossfade", "duration": 0.75},
		"scene_label": "EPISODE 01   /   AFTER SCHOOL",
		"ambience": "outside",
		"composition": "courtyard_establishing",
		"characters": [
			{"id": "protagonist", "art_key": "neutral", "pose": "neutral", "expression": "neutral", "position": Vector2(0.29, 1.0), "size": Vector2(0.40, 0.83), "transition": "enter_left", "duration": 0.65}
		]
	}
	beats.append(establish)
	var rohan_line := DialogueBeat.new()
	rohan_line.story = {
		"kind": "dialogue",
		"speaker_id": "rohan",
		"speaker": "Rohan",
		"text": "Oi! What are you doing after school?",
		"hold_after": true
	}
	rohan_line.visual = {
		"background": {"path": COURTYARD_BG, "transition": "cut", "duration": 0.0},
		"scene_label": "EPISODE 01   /   AFTER SCHOOL",
		"ambience": "outside",
		"composition": "first_meeting_two_shot",
		"characters": [
			{"id": "rohan", "art_key": "friendly", "pose": "neutral", "expression": "friendly", "position": Vector2(0.73, 1.0), "size": Vector2(0.39, 0.84), "transition": "enter_right", "duration": 0.55}
		]
	}
	beats.append(rohan_line)
	return beats

static func resolve_choice(choice_id: String, value: String, player_name: String) -> Array[DialogueBeat]:
	var lines: Array[DialogueBeat] = []
	if choice_id == "invite":
		if value == "accept":
			lines.append(_beat("protagonist", player_name, "All right. I'll come and try. But if I trip over the crease, nobody saw it.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"))
			lines.append(_beat("rohan", "Rohan", "Agreed. We saw nothing. The ball, however, keeps a detailed record.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"))
		elif value == "nervous":
			lines.append(_beat("protagonist", player_name, "I'm nervous. But I want to try, so… I'll come.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"))
			lines.append(_beat("rohan", "Rohan", "That is a much better reason to come than pretending you aren't nervous.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"))
		else:
			lines.append(_beat("protagonist", player_name, "I should probably go home first. I might come by if I finish everything.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"))
			lines.append(_beat("friend", "Friend", "That is the longest excuse for 'I might be scared' I've heard this week.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"))
			lines.append(_beat("rohan", "Rohan", "Come if you can. We'll save the spare bat. No pressure.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "two_shot"))
		lines.append(_beat("narration", "Narration", "You tell yourself you are only going to watch. By the time you reach home, the bat and the dusty ground are already on your mind.", COURTYARD_BG, "SCENE 01   /   THE INVITATION", "outside", "close"))
	elif choice_id == "family":
		if value == "school_first":
			lines.append(_beat("protagonist", player_name, "I'll finish my homework before I go. I don't want cricket to become an excuse to fall behind.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "close"))
			lines.append(_beat("father", "Father", "Then keep that promise to yourself. I don't want you saying yes to me just to end this conversation.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "wide"))
		elif value == "honest":
			lines.append(_beat("protagonist", player_name, "I still want to try. I don't know if I'll be good, or if it will become anything. I just want one game.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "close"))
			lines.append(_beat("father", "Father", "One game is still one game. Don't turn it into a promise about the rest of your life.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "wide"))
		else:
			lines.append(_beat("protagonist", player_name, "What happened with my brother? You always stop when you mention him.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "close"))
			lines.append(_beat("father", "Father", "I can't talk about that properly tonight. It isn't a story for you to carry before you even know whether you like playing.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "wide"))
			lines.append(_beat("narration", "Narration", "Your father looked away first. Whatever the rest of the story was, he was not ready to hand it to you in pieces.", HOME_BG, "SCENE 02   /   AT THE TABLE", "inside", "close"))
	elif choice_id == "bully":
		if value == "ignore":
			lines.append(_beat("narration", "Narration", "You let the comment pass. The boys laugh among themselves, but you keep walking. Rohan catches up without demanding an explanation.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "two_shot"))
			lines.append(_beat("rohan", "Rohan", "You don't owe him a reply every time he asks for one.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "two_shot"))
		elif value == "humour":
			lines.append(_beat("protagonist", player_name, "If beginners are a problem, you might want to stop standing so close to my first innings.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "close"))
			lines.append(_beat("narration", "Narration", "A couple of students snort. Kabir gives you a long look, then moves on. Rohan hides a grin behind his hand.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "two_shot"))
		else:
			lines.append(_beat("protagonist", player_name, "If you want to talk to me, talk to me. Rohan doesn't have to answer for me.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "close"))
			lines.append(_beat("narration", "Narration", "Kabir's friends watch him. He shrugs as if the exchange bored him, but his jaw tightens before he looks away.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "two_shot"))
			lines.append(_beat("rohan", "Rohan", "You said what you needed to. We can leave it there.", CORRIDOR_BG, "SCENE 05   /   AFTER THE COMMENT", "inside", "two_shot"))
	return lines

static func game_result_lines(game_id: String, result: Dictionary, player_name: String) -> Array[DialogueBeat]:
	var lines: Array[DialogueBeat] = []
	var score := int(result.get("score", 0))
	var wickets := int(result.get("wickets", 0))
	var had_run_out := false
	for delivery_result in result.get("outcomes", []):
		if str(delivery_result.get("dismissal", "")) == "run_out":
			had_run_out = true
		if bool(delivery_result.get("wicket", false)):
			lines.append(_beat("rohan", "Rohan", "Bad luck. Take a breath before the next one; that ball got past you quickly.", GROUND_BG, "CRICKET   /   AFTER THE DELIVERY", "outside", "two_shot"))
		elif str(delivery_result.get("boundary", "")) == "six":
			lines.append(_beat("classmate", "Friend", "That cleared the wall! We said six. The tea stall is still safe, so nobody has to apologise.", GROUND_BG, "CRICKET   /   AFTER THE DELIVERY", "outside", "two_shot"))
		elif str(delivery_result.get("boundary", "")) == "four":
			lines.append(_beat("rohan", "Rohan", "Good placement. It bounced before the wall, so that is four by our ground rules.", GROUND_BG, "CRICKET   /   AFTER THE DELIVERY", "outside", "two_shot"))
		elif int(delivery_result.get("runs", 0)) > 0:
			lines.append(_beat("rohan", "Rohan", "You found a safe gap. One run is still a useful start.", GROUND_BG, "CRICKET   /   AFTER THE DELIVERY", "outside", "two_shot"))
		elif str(delivery_result.get("timing", "")) == "miss":
			lines.append(_beat("rohan", "Rohan", "It rushed you. You saw the length, but the tap came after it had passed.", GROUND_BG, "CRICKET   /   AFTER THE DELIVERY", "outside", "two_shot"))
		else:
			lines.append(_beat("friend", "Friend", "Dot ball. Nobody has to score from every delivery. Get set for the next one.", GROUND_BG, "CRICKET   /   AFTER THE DELIVERY", "outside", "two_shot"))
	if game_id == "first":
		lines.append(_beat("narration", "Narration", "The chalk score settled at %d for %d. The number mattered less than the last clean sound of the bat meeting the ball." % [score, wickets], GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "wide"))
		if score >= 4:
			lines.append(_beat("rohan", "Rohan", "That last one was proper contact. You waited for it and put it into the gap.", GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "two_shot"))
		elif wickets > 0:
			lines.append(_beat("rohan", "Rohan", "Getting out on your first go isn't a verdict. You stayed in there and tried to read the ball.", GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "two_shot"))
		else:
			lines.append(_beat("rohan", "Rohan", "You found the middle once. The rest is just learning when to wait and when to move.", GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "two_shot"))
		lines.append(_beat("protagonist", player_name, "I thought I would be thinking about everyone watching. I was thinking about the ball instead.", GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "close"))
		lines.append(_beat("friend", "Friend", "That is usually where the ball is. You can keep looking there next time.", GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "two_shot"))
		lines.append(_beat("rohan", "Rohan", "Same ground tomorrow? Only if you want. We can practise without keeping score.", GROUND_BG, "SCENE 04   /   AFTER YOUR FIRST INNINGS", "outside", "two_shot"))
	else:
		lines.append(_beat("narration", "Narration", "The second innings ended at %d for %d. You faced more kinds of deliveries, made one call to run, and understood a little sooner when to leave the ball alone." % [score, wickets], GROUND_BG, "SCENE 06   /   AFTER THE GAME", "outside", "wide"))
		if score >= 6:
			lines.append(_beat("rohan", "Rohan", "You picked the short one early and got it away. That was a real improvement.", GROUND_BG, "SCENE 06   /   AFTER THE GAME", "outside", "two_shot"))
		elif had_run_out:
			lines.append(_beat("rohan", "Rohan", "That run-out was close. Next time, call sooner and watch the fielder. You were still reading the ball better.", GROUND_BG, "SCENE 06   /   AFTER THE GAME", "outside", "two_shot"))
		elif wickets > 0:
			lines.append(_beat("rohan", "Rohan", "Getting out didn't erase what improved. You noticed more deliveries and chose a shot before they reached you.", GROUND_BG, "SCENE 06   /   AFTER THE GAME", "outside", "two_shot"))
		else:
			lines.append(_beat("rohan", "Rohan", "You changed shots when the line changed. Yesterday you were still deciding whether to hold the bat.", GROUND_BG, "SCENE 06   /   AFTER THE GAME", "outside", "two_shot"))
		lines.append(_beat("protagonist", player_name, "I want another turn. Not because I think I'll suddenly be good. I want to understand what I missed.", GROUND_BG, "SCENE 06   /   AFTER THE GAME", "outside", "close"))
	return lines

static func _choice(choice_id: String, prompt: String, options: Array[Dictionary], background: String, scene_label: String, ambience: String) -> DialogueBeat:
	var beat := DialogueBeat.new()
	beat.story = {"kind": "choice", "choice_id": choice_id, "speaker_id": "narration", "speaker": "Your choice", "text": prompt, "options": options}
	beat.visual = {"background": {"path": background, "transition": "crossfade", "duration": 0.35}, "scene_label": scene_label, "ambience": ambience, "characters": []}
	return beat

static func _game(game_id: String, background: String, scene_label: String, ambience: String) -> DialogueBeat:
	var beat := DialogueBeat.new()
	beat.story = {"kind": "gameplay", "game_id": game_id, "speaker_id": "narration", "speaker": "Cricket", "text": ""}
	beat.visual = {"background": {"path": background, "transition": "crossfade", "duration": 0.35}, "scene_label": scene_label, "ambience": ambience, "characters": [{"id": "protagonist", "art_key": "defensive_batting", "pose": "batting_defence", "expression": "neutral", "position": Vector2(0.78, 1.0), "size": Vector2(0.34, 0.76), "transition": "enter_right", "duration": 0.3}]}
	return beat

static func _beat(speaker_id: String, speaker: String, text: String, background: String, scene_label: String, ambience: String, composition: String) -> DialogueBeat:
	var beat := DialogueBeat.new()
	beat.story = {"kind": "dialogue", "speaker_id": speaker_id, "speaker": speaker, "text": text}
	var visuals: Array[Dictionary] = []
	if composition == "establish":
		visuals.append(_character_visual("protagonist", "neutral", Vector2(0.23, 1.0), Vector2(0.37, 0.8), "enter_left"))
	elif speaker_id == "protagonist":
		visuals.append(_character_visual("protagonist", "uncertain" if composition == "close" else "neutral", Vector2(0.23, 1.0), Vector2(0.37, 0.8), "enter_left", composition == "close"))
	elif speaker_id == "rohan":
		visuals.append(_character_visual("rohan", "friendly", Vector2(0.75, 1.0), Vector2(0.34, 0.77), "enter_right"))
	elif speaker_id == "kabir":
		visuals.append(_character_visual("kabir", "hostile", Vector2(0.78, 1.0), Vector2(0.34, 0.77), "enter_right"))
	if composition == "two_shot" and (scene_label.begins_with("SCENE 01") or scene_label.begins_with("SCENE 03") or scene_label.begins_with("SCENE 05") or scene_label.begins_with("SCENE 06")):
		if visuals.is_empty() or visuals[0].get("id") != "protagonist":
			visuals.append(_character_visual("protagonist", "neutral", Vector2(0.23, 1.0), Vector2(0.37, 0.8), "enter_left"))
		if speaker_id != "rohan" and speaker_id != "kabir":
			visuals.append(_character_visual("rohan", "friendly", Vector2(0.75, 1.0), Vector2(0.34, 0.77), "enter_right"))
	var visual_data := {"background": {"path": background, "transition": "crossfade", "duration": 0.42}, "scene_label": scene_label, "ambience": ambience, "composition": composition, "characters": visuals}
	if scene_label.begins_with("SCENE 02") or scene_label.begins_with("SCENE 07"):
		visual_data["hide"] = ["rohan", "kabir"]
	beat.visual = visual_data
	return beat

static func _character_visual(character_id: String, expression: String, position: Vector2, size: Vector2, transition: String, closeup := false) -> Dictionary:
	return {"id": character_id, "expression": expression, "pose": "neutral", "closeup": closeup, "position": position, "size": size, "transition": transition, "duration": 0.3}

static func _insert_after_choice(beats: Array[DialogueBeat], choice_id: String, branch: Array[DialogueBeat]) -> void:
	var insertion_index := -1
	for index in range(beats.size()):
		var story: Dictionary = beats[index].story
		if str(story.get("kind", "")) == "choice" and str(story.get("choice_id", "")) == choice_id:
			insertion_index = index + 1
			break
	if insertion_index < 0:
		return
	for branch_index in range(branch.size() - 1, -1, -1):
		beats.insert(insertion_index, branch[branch_index])
