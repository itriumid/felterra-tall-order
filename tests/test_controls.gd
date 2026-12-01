extends TestCase
## The controls: one key and one button each, rebound by swapping so nothing ends up with two or
## none; the menus keep their own keys whatever's bound; bindings come back from the settings
## file; and each gamepad's buttons are named the way that pad prints them.

const TEST_PATH := "user://test_controls.cfg"


func _fresh() -> void:
	InputActions.claimed.clear()
	InputActions.prompts = "auto"
	InputActions.last_used = "keyboard"
	InputActions.last_pad = -1
	InputActions.take_from({}, {})
	InputActions.register()


func _keys(action: String) -> Array[int]:
	var found: Array[int] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			found.append(event.physical_keycode)
	return found


func _buttons(action: String) -> Array[int]:
	var found: Array[int] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			found.append(event.button_index)
	return found


func test_a_key_taken_from_another_action_swaps_with_it() -> void:
	_fresh()
	var swapped := InputActions.bind_key("dodge", KEY_R)
	check(swapped == "reroll", "binding dodge to R swapped with '%s', not reroll" % swapped)
	check(InputActions.keys.dodge == KEY_R and InputActions.keys.reroll == KEY_SPACE, "dodge and reroll didn't swap keys")
	check(KEY_R in _keys("dodge") and not KEY_SPACE in _keys("dodge"), "dodge still answers to Space, or not to R")
	check(KEY_SPACE in _keys("reroll"), "reroll didn't take dodge's old key")
	_fresh()


func test_the_menus_keys_cant_be_taken() -> void:
	_fresh()
	for fixed: int in [KEY_ESCAPE, KEY_ENTER, KEY_UP, KEY_F11]:
		check(InputActions.bind_key("dodge", fixed) == "fixed", "dodge took a key the menus keep: %d" % fixed)
	check(InputActions.keys.dodge == KEY_SPACE, "dodge lost its key to a refused binding")
	check(InputActions.bind_button("dodge", JOY_BUTTON_START) == "fixed", "dodge took Start")
	check(InputActions.bind_button("move_up", JOY_BUTTON_Y) == "fixed", "walking took a button; it's the stick's")
	_fresh()


func test_the_menus_answer_to_the_arrows_and_the_dpad_whatever_walking_is_bound_to() -> void:
	_fresh()
	InputActions.bind_key("move_up", KEY_I)
	check(KEY_I in _keys("move_up") and KEY_UP in _keys("move_up") and not KEY_W in _keys("move_up"), "walking up didn't move to I, or lost the arrow")
	check(KEY_I in _keys("menu_up") and KEY_UP in _keys("menu_up"), "the menus lost the arrow, or didn't follow walking to I")
	check(JOY_BUTTON_DPAD_UP in _buttons("menu_up"), "the menus don't answer to the D-pad")
	check(JOY_BUTTON_B in _buttons("menu_back") and JOY_BUTTON_START in _buttons("pause"), "the east button or Start doesn't go back")
	InputActions.bind_button("banish", JOY_BUTTON_X)
	check(JOY_BUTTON_B in _buttons("menu_back"), "rebinding banish took the east button off the menus")
	_fresh()


func test_a_button_taken_from_another_action_swaps_with_it() -> void:
	_fresh()
	var swapped := InputActions.bind_button("reroll", JOY_BUTTON_Y)
	check(swapped == "change_gear", "reroll on Y swapped with '%s', not change gear" % swapped)
	check(InputActions.buttons.reroll == JOY_BUTTON_Y and InputActions.buttons.change_gear == JOY_BUTTON_DPAD_DOWN, "reroll and change gear didn't swap buttons")
	check(JOY_BUTTON_Y in _buttons("reroll") and not JOY_BUTTON_Y in _buttons("change_gear"), "the input map didn't follow the swap")
	_fresh()


func test_bindings_come_back_from_the_settings_file() -> void:
	_fresh()
	InputActions.bind_key("dodge", KEY_K)
	InputActions.bind_button("read_cards", JOY_BUTTON_RIGHT_STICK)
	var settings := Settings.new()
	settings.take_bindings()
	settings.set_value("controls", "dead_zone", 35)
	check(settings.save(TEST_PATH), "couldn't save")
	_fresh()
	var loaded := Settings.new()
	loaded.load_from(TEST_PATH)
	loaded.apply()
	check(InputActions.keys.dodge == KEY_K, "dodge came back on %d" % InputActions.keys.dodge)
	check(InputActions.buttons.read_cards == JOY_BUTTON_RIGHT_STICK, "reading the cards came back on %d" % InputActions.buttons.read_cards)
	check(is_equal_approx(InputMap.action_get_deadzone("move_up"), 0.35), "the stick's dead zone came back as %f" % InputMap.action_get_deadzone("move_up"))
	DirAccess.remove_absolute(TEST_PATH)
	_fresh()


func test_a_hand_edited_file_cant_put_two_actions_on_one_key_or_take_the_menus() -> void:
	_fresh()
	InputActions.take_from({"dodge": KEY_R, "reroll": KEY_R, "pick_1": KEY_ESCAPE, "banish": "X"}, {"dodge": JOY_BUTTON_START, "reroll": 999})
	check(InputActions.keys.dodge == KEY_R and InputActions.keys.reroll != KEY_R, "two actions kept one key")
	check(InputActions.keys.pick_1 == KEY_1, "the menus' Escape was taken for a card")
	check(InputActions.keys.banish == KEY_X, "a word was taken for a key")
	check(InputActions.buttons.dodge == JOY_BUTTON_A and InputActions.buttons.reroll == JOY_BUTTON_DPAD_DOWN, "Start or a button that doesn't exist was taken")
	_fresh()


func test_each_family_of_gamepad_is_known_by_its_name() -> void:
	var names := {
		"Xbox Wireless Controller": "xbox", "Steam Deck": "xbox", "Steam Virtual Gamepad": "xbox",
		"Legion Go Controller": "xbox", "ROG Ally": "xbox", "XInput Controller": "xbox",
		"PS5 Controller": "playstation", "DualSense Wireless Controller": "playstation", "PS4 Controller": "playstation",
		"Nintendo Switch Pro Controller": "nintendo", "Joy-Con (L/R)": "nintendo",
	}
	for pad_name: String in names:
		check(InputActions.family_of(pad_name) == names[pad_name], "%s was taken for %s" % [pad_name, InputActions.family_of(pad_name)])


func test_buttons_are_named_as_their_pad_prints_them() -> void:
	check(InputActions.button_name(JOY_BUTTON_A, "xbox") == "A", "Xbox's south button isn't A")
	check(InputActions.button_name(JOY_BUTTON_A, "playstation") == "Cross", "PlayStation's south button isn't Cross")
	check(InputActions.button_name(JOY_BUTTON_A, "nintendo") == "B", "Nintendo's south button isn't B")
	check(InputActions.button_name(JOY_BUTTON_LEFT_SHOULDER, "playstation") == "L1", "PlayStation's left bumper isn't L1")
	check(InputActions.button_name(JOY_BUTTON_START, "nintendo") == "+", "Nintendo's Start isn't +")


func test_prompts_follow_what_was_last_used() -> void:
	_fresh()
	check(InputActions.prompt("dodge") == "Space", "dodge on the keyboard prompts '%s'" % InputActions.prompt("dodge"))
	var pressed := InputEventJoypadButton.new()
	pressed.device = 3
	pressed.button_index = JOY_BUTTON_A
	pressed.pressed = true
	InputActions.note(pressed)
	InputActions.prompts = "playstation"
	check(InputActions.prompt("dodge") == "pad:playstation:%d" % JOY_BUTTON_A, "dodge on a PlayStation pad prompts '%s'" % InputActions.prompt("dodge"))
	check(InputActions.prompt("menu_vertical") == "pad:playstation:dpad_vertical", "the menus on a pad don't prompt the D-pad")
	check(InputActions.words("move") == "the left stick", "walking on a pad isn't the left stick in words")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	InputActions.note(key)
	check(InputActions.prompt("dodge") == "Space", "back on the keyboard, the prompts stayed on the pad")
	_fresh()


func test_controls_settings_step_within_their_choices() -> void:
	var settings := Settings.new()
	for step in 20:
		settings.step("controls", "dead_zone", 1)
	check(settings.get_value("controls", "dead_zone") == Settings.DEAD_ZONE_MOST, "the dead zone went past its most")
	for step in 20:
		settings.step("controls", "dead_zone", -1)
	check(settings.get_value("controls", "dead_zone") == Settings.DEAD_ZONE_LEAST, "the dead zone went below its least")
	settings.step("controls", "read_cards", 1)
	check(settings.get_value("controls", "read_cards") == "toggle", "reading the cards didn't turn to press on, press off")
	var seen: Array[String] = []
	for step in Settings.PROMPT_STYLES.size():
		seen.append(settings.get_value("controls", "prompts"))
		settings.step("controls", "prompts", 1)
	check(seen == Settings.PROMPT_STYLES, "the prompt styles didn't come round in order: %s" % [seen])


func test_a_key_with_its_default_taken_too_still_gets_one() -> void:
	_fresh()
	InputActions.take_from({"dodge": KEY_R, "reroll": KEY_R}, {})
	check(InputActions.keys.reroll != KEY_NONE and InputActions.keys.reroll != KEY_R, "reroll was left with no key, or kept dodge's")
	var keys: Array = InputActions.keys.values()
	for keycode: int in keys:
		check(keys.count(keycode) == 1, "two actions share key %d" % keycode)
	InputActions.register()
	check(not _keys("reroll").is_empty(), "reroll answers to no key")
	_fresh()


func test_the_south_button_counts_as_taken() -> void:
	_fresh()
	InputActions.take_from({}, {"pick_1": JOY_BUTTON_A})
	check(InputActions.buttons.dodge == JOY_BUTTON_A and InputActions.buttons.pick_1 != JOY_BUTTON_A, "dodge and the first card both kept the south button")
	_fresh()


func test_space_never_walks_since_it_also_chooses_in_menus() -> void:
	_fresh()
	check(InputActions.bind_key("move_up", KEY_SPACE) == "fixed", "walking up took Space, which also chooses in menus")
	check(InputActions.bind_key("dodge", KEY_W) == "fixed" and InputActions.keys.move_up == KEY_W, "a swap handed Space to walking up")
	InputActions.take_from({"move_left": KEY_SPACE}, {})
	check(InputActions.keys.move_left == KEY_A, "a saved file put walking on Space")
	_fresh()
