extends SceneTree
## Plays every path through the menus the way a player would, pressing the keys, and fails if any
## step doesn't land where it should or a script error is raised. Screenshots only show a page;
## this chooses from them. Run with:
## timeout 120 godot --headless --path . --script tools/check_menus.gd -- --title

## Each step: the action to press (or a note to act on), the page it should land on ("" while
## playing), and, for some, what else should hold after it: where he is, and where the reset of
## all progress stands.
const STEPS := [
	# Play, then the walk into the village: a line hurried along, then the whole scene skipped.
	["menu_choose", "", {"_place": "arriving"}], ["menu_choose", "", {"_place": "arriving"}],
	["pause", "news", {"_place": "village"}], ["menu_choose", ""],
	["pause", "village_pause"], ["menu_choose", "", {"_place": "village"}],
	# A ruin's door does nothing yet: only the story brings it back, never salvage.
	["grant_salvage", ""], ["to_smithy", ""], ["menu_choose", "", {"village.restored": []}],
	# Out through the gate to the first area: seen off with a word, hurried and skipped; its story
	# told as he walks in, skipped, and he's there; then a run.
	["leave_village", "", {"_place": "leaving"}], ["menu_choose", "", {"_place": "leaving"}],
	["pause", "", {"_place": "run", "_briefing": true}],
	# Another window takes the keyboard: the story waits, Escape or not, until he's back.
	["away", "", {"_briefing": true}], ["pause", "", {"_briefing": true}], ["back", "", {"_briefing": true}],
	["pause", "", {"_briefing": false}], ["pick_1", ""],
	# Salvage thrown out around him, drawn as it flies and lands.
	["drop_salvage", ""],
	["pause", "pause"], ["menu_choose", ""],
	# The damage table, from the pause menu, and back to it.
	["pause", "pause"], ["menu_down", "pause"], ["menu_choose", "damage"], ["pause", "pause"], ["pause", ""],
	["pause", "pause"], ["menu_down", "pause"], ["menu_down", "pause"], ["menu_choose", "settings"], ["menu_down", "settings"],
	["menu_right", "settings"],
	# Fewer of the fallen left lying, there and then in the run.
	["menu_down", "settings"], ["menu_down", "settings"], ["menu_left", "settings", {"arena.most_fallen": 100}],
	["pause", "pause"], ["pause", ""],
	# Down, and home to the village (the summary offers nowhere else to go); the walk home skipped.
	["down", "summary"], ["menu_choose", "", {"_place": "arriving"}], ["pause", "", {"_place": "village"}],
	# Out again, seen off without a word this time (skipped all the same), and the first area
	# freed: the boss down, the freeing told and skipped, the area free in the village's record.
	# Home, the smithy stands again.
	["leave_village", "", {"_place": "leaving"}], ["pause", "", {"_place": "run", "_briefing": false, "_entering": true}],
	["pause", "", {"_entering": false}], ["pick_1", ""],
	["free_area", "", {"_freeing": true}],
	# The freeing waits too, while another window has the keyboard: never a menu out of it unrecorded.
	["away", "", {"_freeing": true}], ["pause", "", {"_freeing": true, "village.liberated": []}], ["back", "", {"_freeing": true}],
	["pause", "summary", {"village.liberated": ["edge"]}],
	# Home: the Elder's lesson and the smithy told on the way in, skipped. What's new waits where
	# it's told: at the smithy, what it does and Uncle Anvil's word on the pack; and with Jogiboy, the
	# salvage he dug up, handed over.
	["menu_choose", "", {"_place": "arriving"}],
	["pause", "", {"_place": "village", "village.restored": ["home", "smithy"], "village.told": ["send_off:edge", "intro:edge", "outro:edge", "teach:edge"]}],
	["to_smithy", ""], ["menu_choose", "news"], ["menu_choose", "", {"village.told": ["send_off:edge", "intro:edge", "outro:edge", "teach:edge", "teach:pack"]}],
	["to_jogiboy", ""], ["menu_choose", "news", {"village.jogiboy_found": 0}], ["menu_choose", ""],
	# Cats rescued, and the next areas freed, as the story would: the weaver's hut, the longhouse,
	# the watchtower, the market and the healer's hut come back, and the rescued build their huts.
	["catch_up", "", {"village.restored": ["home", "smithy", "longhouse", "hut_0", "hut_1", "hut_2", "hut_3", "hut_4", "watchtower", "market", "healer"]}],
	# The smithy: forge the first piece of gear, the vest.
	["to_smithy", ""], ["menu_choose", "forge"], ["menu_right", "forge"],
	["menu_choose", "forge", {"village.forged": ["gear:vest"]}], ["pause", ""],
	# His pack at home: the vest worn from the start, then not left home but back in the pack, with
	# too little gear packed to leave any home; then a weapon left home, since Uncle Anvil's hammer
	# makes seven.
	# Home first tells what it's for, the first time; then it's his pack.
	["to_house", ""], ["menu_choose", "news"], ["menu_choose", ""], ["menu_choose", "pack"], ["menu_right", "pack"],
	["menu_choose", "pack", {"village.starting_piece": "gear:vest"}],
	["menu_choose", "pack", {"village.left_home": [], "village.starting_piece": ""}],
	["menu_left", "pack"], ["menu_down", "pack"], ["menu_down", "pack"], ["menu_choose", "pack", {"village.left_home": ["weapon:handgun"]}],
	# The nunchaku is in the pack like anything else now, but with only six weapons left packed, it
	# can't be left home too.
	["menu_up", "pack"], ["menu_up", "pack"], ["menu_choose", "pack", {"village.left_home": ["weapon:handgun"]}], ["pause", ""],
	# The weaver's hut: buy a gray coat, and wear it.
	["to_weaver", ""], ["menu_choose", "looks"], ["menu_down", "looks"], ["menu_down", "looks"], ["menu_choose", "looks", {"village.coat": "gray"}], ["pause", ""],
	# The market: salvage traded for cloth. The healer's hut: a tonic brewed for the next run.
	["to_market", ""], ["menu_choose", "market"], ["menu_choose", "market", {"village.cloth": 45}], ["pause", ""],
	["to_healer", ""], ["menu_choose", "healer"], ["menu_choose", "healer", {"village.tonic_ready": true}], ["pause", ""],
	# The book of stories at the longhouse.
	["to_longhouse", ""], ["menu_choose", "book"], ["menu_down", "book"], ["pause", ""],
	# The map board: it opens on the next area, the airstrip; up and back down to it, then on to
	# Endless.
	["to_board", ""], ["menu_choose", "news"], ["menu_choose", ""], ["menu_choose", "board", {"village.next_run": "airstrip"}], ["menu_up", "board"], ["menu_right", "board"],
	["menu_down", "board"], ["menu_choose", "board", {"village.next_run": "endless"}],
	["pause", ""], ["to_home", ""],
	# Out to Endless, back down the forest path this time, then giving the run up: back to the
	# village from the pause menu, the way he went.
	["leave_village_west", "", {"_place": "leaving", "_went_west": true}], ["pause", "", {"_place": "run", "_run_kind": "endless"}],
	["pause", "", {"_entering": false}],
	# Empty-pawed, his first level-up deals him a weapon from the pack, and he takes the first.
	["level_up", "", {"cat.weapons.size": 0, "cat.offers.size": 1}], ["pick_1", "", {"cat.weapons.size": 1}],
	# An ally joins on a gamepad of their own: out of the run while they choose a coat, in once they
	# press A, empty-pawed too. Down, he's waiting on a crewmate, not out.
	["join_pad", "", {"arena.leash": Vector2(13.0, 5.5), "arena.cats.size": 1}], ["dodge:1", "", {"arena.cats.size": 2}],
	["down", "", {"cat.downed": true, "arena.lives": 9}],
	# Another gamepad drops in to the run under way, the same way.
	["join_pad_8", "", {"arena.cats.size": 2}], ["dodge:2", "", {"arena.cats.size": 3}],
	["pause", "pause"], ["menu_down", "pause"], ["menu_down", "pause"], ["menu_down", "pause"], ["menu_down", "pause"],
	# Home, with the lessons of the two areas freed meanwhile told on the way in; what's new waits.
	["menu_choose", "", {"_place": "arriving", "village_map.walking_to": VillageMap.RETURN_WEST}], ["pause", "", {"_place": "village"}],
	# Peace with the forest, and the cub given: at the shrine, a rank for offerings, then smoke woken.
	["grant_gift", "", {"village.cub_rank": 1}], ["to_shrine", ""], ["menu_choose", "shrine"],
	["menu_down", "shrine"], ["menu_choose", "shrine", {"village.cub_rank": 2}],
	["menu_down", "shrine"], ["menu_down", "shrine"], ["menu_choose", "shrine", {"village.cub_element": "smoke", "village.offerings": 62}], ["pause", ""],
	# From the village's pause menu: the run history, then back to the title.
	["pause", "village_pause"], ["menu_down", "village_pause"], ["menu_down", "village_pause"],
	["menu_choose", "history"], ["menu_down", "history"], ["pause", "village_pause"], ["menu_down", "village_pause"],
	["menu_choose", "title", {"_place": "title"}],
	# Playing together online: its page, joining a host by address, and back out of both.
	["menu_down", "title"], ["menu_choose", "together"], ["menu_down", "together"], ["menu_choose", "join"],
	["pause", "title"], ["menu_down", "title"], ["menu_choose", "together"], ["pause", "title"],
	# The run history from the title, and back.
	["menu_down", "title"], ["menu_down", "title"], ["menu_down", "title"], ["menu_choose", "history"], ["menu_choose", "title"],
	["menu_up", "title"], ["menu_choose", "settings"],
	# Up from the top wraps to Back, then up again to Reset all progress: asked, then done.
	["menu_up", "settings"], ["menu_up", "settings"], ["menu_choose", "settings", {"_reset_state": "asking"}],
	["menu_choose", "settings", {"_reset_state": "done"}],
	# Up to the run log's folder (shown only with a screen to show it on); the privacy page, read and
	# left back to the settings; Discord, off and on again; and the run log, on and off again.
	["menu_up", "settings", {"_reset_state": ""}], ["menu_choose", "settings"],
	["menu_up", "settings"], ["menu_choose", "privacy"], ["menu_down", "privacy", {"_shop_choice": 1}], ["pause", "settings"],
	["menu_up", "settings"], ["menu_left", "settings", {"settings.values.online.discord": false}],
	["menu_right", "settings", {"settings.values.online.discord": true}],
	["menu_up", "settings"], ["menu_up", "settings"], ["menu_right", "settings", {"settings.values.gameplay.run_log": true}],
	["menu_left", "settings", {"settings.values.gameplay.run_log": false}],
	# Pausing in another window, off and on again; and up past the controls to the sound in
	# another window, on and off again.
	["menu_up", "settings"], ["menu_left", "settings", {"settings.values.gameplay.pause_away": false}],
	["menu_right", "settings", {"settings.values.gameplay.pause_away": true}],
	["menu_up", "settings"], ["menu_up", "settings"], ["menu_up", "settings"], ["menu_up", "settings"], ["menu_up", "settings"],
	["menu_up", "settings"], ["menu_up", "settings"], ["menu_up", "settings"], ["menu_up", "settings"], ["menu_up", "settings"],
	["menu_up", "settings"], ["menu_right", "settings", {"settings.values.audio.mute_away": true}],
	["menu_left", "settings", {"settings.values.audio.mute_away": false}],
	# The keys and buttons, from the settings: Enter is the menus' own and can't be taken, so it
	# waits on; walking up goes to K; then all put back as they came, and back to the settings.
	["keyboard_in_hand", "settings"], ["to_rebind", "settings"], ["menu_choose", "controls", {"_control_choice": 0, "_control_column": 0}],
	["menu_choose", "controls", {"_listening": "move_up"}],
	["press_enter", "controls", {"_listening": "move_up"}],
	["press_k", "controls", {"_listening": "", "settings.values.bindings.keys.move_up": KEY_K}],
	["menu_up", "controls"], ["menu_up", "controls"], ["menu_choose", "controls", {"settings.values.bindings.keys.move_up": KEY_W}],
	["menu_back", "settings"],
	["pause", "title"],
	# On a gamepad, the join page's letters: A types the one chosen, the D-pad moves along, Back
	# takes one back; the east button leaves.
	["pad_in_hand", "title"], ["menu_up", "title"], ["menu_choose", "together"], ["menu_down", "together"], ["menu_choose", "join"],
	["menu_choose", "join", {"_address": "A"}], ["menu_right", "join"], ["menu_choose", "join", {"_address": "AB"}],
	["menu_up", "join"], ["menu_right", "join"], ["menu_right", "join"], ["menu_right", "join"],
	["menu_choose", "join", {"_address": "A"}], ["menu_back", "title"], ["keyboard_in_hand", "title"],
]

## Hears every error the engine reports while the menus are played, script errors among them: an
## error can strike after a step has already landed on the right page.
class ErrorCounter extends Logger:
	var errors: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		errors.append("%s:%d in %s: %s" % [file, line, function, rationale if not rationale.is_empty() else code])


var _main: Node
var _errors := ErrorCounter.new()
var _frame := 0
var _step := 0
var _failures: Array[String] = []


func _init() -> void:
	OS.add_logger(_errors)
	_main = load("res://game/main.tscn").instantiate()
	root.add_child(_main)


func _process(_delta: float) -> bool:
	_frame += 1
	# A key goes down for a frame, then the game gets a few frames to act on it.
	var phase := _frame % 6
	if _frame < 12:
		return false
	if _step >= STEPS.size():
		_finish()
		return true
	var action: String = STEPS[_step][0]
	if phase == 0:
		if action == "down":
			_main.cat.health = 0.0
		elif action == "leave_village":
			# Walked to the end of the path out.
			_main.village_map.cat.body.position = Vector2(VillageMap.SIZE.x - 0.1, VillageMap.RETURN_SPOT.y)
		elif action == "leave_village_west":
			# Walked back down the forest path, to its end.
			_main.village_map.cat.body.position = Vector2(VillageMap.EXIT_WEST - 0.3, VillageMap.RETURN_WEST.y)
		elif action == "grant_salvage":
			_main.village.salvage = 200
			_main.village.cloth = 50
		elif action == "catch_up":
			for index in 6:
				_main.village.cats.append({"name": Cage.NAMES[index], "coat": "gray"})
			for area_id in ["deep", "sawpits", "clearing", "slide", "offices"]:
				_main.village.liberate(area_id)
			for building in _main.village.catch_up():
				_main.village_map.show_restored(building)
		elif action == "grant_gift":
			_main.village.liberated.append("siege")
			for building in _main.village.catch_up():
				_main.village_map.show_restored(building)
			_main.village.give_cub()
			_main.village.offerings = 100
		elif action == "to_rebind":
			_main._setting_choice = _main.SETTING_ROWS.map(func(row: Array) -> String: return row[1]).find("rebind")
		elif action in ["press_enter", "press_k"]:
			_main._input(_key(KEY_ENTER if action == "press_enter" else KEY_K))
		elif action == "pad_in_hand":
			InputActions.last_used = "gamepad"
		elif action == "keyboard_in_hand":
			InputActions.last_used = "keyboard"
		elif action == "join_pad":
			_main._input(_pad_a(true))
		elif action == "join_pad_8":
			_main._input(_pad_a(true, 8))
		elif action == "away":
			_main.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		elif action == "back":
			_main.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		elif action == "drop_salvage":
			_main.arena.drop_salvage(_main.cat.body.position + Vector2(1.5, 0.0), 6)
		elif action == "free_area":
			# The area's goal done and its boss down.
			_main.arena.goal_done = true
			if _main.arena.boss == null:
				_main.arena._bring_in_the_boss()
			_main.arena.strike(_main.arena.boss, 1.0e7, Vector2.ZERO, 0.0, 0.0, "round")
		elif action == "level_up":
			# The head start's experience, all at once: the first level, and its hand.
			_main.arena.head_start = false
			_main.arena._gain_experience(Arena.experience_needed(_main.arena.level) - _main.arena.experience)
		elif action == "to_jogiboy":
			_main.village_map.cat.body.position = _main.village_map.jogi.body.position + Vector2(0.3, 0.0)
		elif action in ["to_smithy", "to_weaver", "to_home", "to_board", "to_house", "to_longhouse", "to_market", "to_healer", "to_shrine"]:
			# Walked up to a door, or back into the open.
			var spots := {"to_smithy": VillageMap.SMITHY, "to_weaver": VillageMap.HUTS[0], "to_board": VillageMap.BOARD, "to_house": VillageMap.HOME, "to_longhouse": VillageMap.LONGHOUSE, "to_market": VillageMap.MARKET, "to_healer": VillageMap.HEALER, "to_shrine": VillageMap.SHRINE}
			var footprint: Rect2 = spots.get(action, Rect2(VillageMap.HOME_SPOT, Vector2.ZERO))
			_main.village_map.cat.body.position = VillageMap.door_step(footprint) if action != "to_home" else VillageMap.HOME_SPOT
		else:
			Input.action_press(action)
	elif phase == 2 and action == "down" and _main._down_for >= 0.0:
		# He's down and the fight's being watched in slow motion: seen to have begun, then hurried.
		_main._down_for = _main.DOWN_PAUSE
	elif phase == 1 and action == "join_pad":
		_main._input(_pad_a(false))
	elif phase == 1 and action == "join_pad_8":
		_main._input(_pad_a(false, 8))
	elif phase == 1 and InputMap.has_action(action):
		Input.action_release(action)
	elif phase == 5:
		var wanted: String = STEPS[_step][1]
		if _main._page != wanted:
			_failures.append("step %d (%s): on '%s', wanted '%s'" % [_step + 1, action, _main._page, wanted])
		if STEPS[_step].size() > 2:
			var expected: Dictionary = STEPS[_step][2]
			for property: String in expected:
				var found: Variant = _main
				for part in property.split("."):
					found = found.size() if part == "size" else found.get(part)
				if found != expected[property]:
					_failures.append("step %d (%s): %s is '%s', wanted '%s'" % [_step + 1, action, property, found, expected[property]])
		_step += 1
	return false


## A key going down, as the keyboard sends it.
func _key(physical: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = physical
	event.pressed = true
	return event


## The A button on a gamepad he isn't using, going down or coming up.
func _pad_a(pressed: bool, device := 7) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = JOY_BUTTON_A
	event.pressed = pressed
	return event


func _finish() -> void:
	for failure in _failures:
		print("FAIL  ", failure)
	for error in _errors.errors:
		print("FAIL  error while playing the menus: ", error)
	print("%d of %d menu steps landed where they should, with %d errors." % [STEPS.size() - _failures.size(), STEPS.size(), _errors.errors.size()])
	quit(1 if not _failures.is_empty() or not _errors.errors.is_empty() else 0)
