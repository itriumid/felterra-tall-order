class_name InputActions
extends RefCounted
## Every control, for keyboard and gamepad, registered in code so the bindings live in one
## readable place instead of serialized events in project.godot. The left hand never leaves
## movement.
##
## The player's own controls can be rebound in the settings, one key and one button each; what
## they choose is kept with the settings and put into effect here. The menus always answer to the
## arrow keys, Enter and Escape, and on a gamepad to the D-pad, the south button and the east one,
## whatever's bound, so no binding can lock anybody out of the page that fixes it.
##
## Gamepad buttons are named by where they sit, not what's printed on them (JOY_BUTTON_A is the
## south one on every pad), and drawn as the pad in hand prints them: Xbox's letters (a Steam Deck,
## a ROG Ally, a Legion Go and most others print the same), PlayStation's shapes, or Nintendo's
## letters, which sit the other way round.

## Each action's keys before anybody rebinds them. Only the first is the player's to change; the
## rest stay as they are (the arrows always walk).
const BINDINGS := {
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"dodge": [KEY_SPACE],
	"change_gear": [KEY_G],
	"pause": [KEY_ESCAPE],
	"menu_choose": [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE],
	"menu_back": [KEY_ESCAPE],
	"menu_up": [KEY_UP],
	"menu_down": [KEY_DOWN],
	"menu_left": [KEY_LEFT],
	"menu_right": [KEY_RIGHT],
	"change_aim": [KEY_T],
	"toggle_blood": [KEY_B],
	"pick_1": [KEY_1],
	"pick_2": [KEY_2],
	"pick_3": [KEY_3],
	"reroll": [KEY_R],
	"banish": [KEY_X],
	"read_cards": [KEY_TAB],
	"show_kit": [KEY_I],
	"toggle_overlay": [KEY_F3],
	"toggle_fullscreen": [KEY_F11],
}

## Each action's gamepad button before anybody rebinds it; -1 for none.
const GAMEPAD_BUTTONS := {
	"dodge": JOY_BUTTON_A,
	"change_gear": JOY_BUTTON_Y,
	"change_aim": JOY_BUTTON_X,
	"pick_1": JOY_BUTTON_LEFT_SHOULDER,
	"pick_2": JOY_BUTTON_DPAD_UP,
	"pick_3": JOY_BUTTON_RIGHT_SHOULDER,
	"reroll": JOY_BUTTON_DPAD_DOWN,
	"banish": JOY_BUTTON_B,
	"read_cards": JOY_BUTTON_BACK,
	"show_kit": JOY_BUTTON_LEFT_STICK,
	"toggle_blood": -1,
}
## The buttons that are never the player's to rebind: the menus' own, which every pad keeps.
const FIXED_BUTTONS := {
	"pause": [JOY_BUTTON_START],
	"menu_choose": [JOY_BUTTON_A],
	"menu_back": [JOY_BUTTON_B],
	"menu_up": [JOY_BUTTON_DPAD_UP],
	"menu_down": [JOY_BUTTON_DPAD_DOWN],
	"menu_left": [JOY_BUTTON_DPAD_LEFT],
	"menu_right": [JOY_BUTTON_DPAD_RIGHT],
}

## What the player can rebind, in the order the controls page lists them, with its name there.
## Walking has no button of its own: on a gamepad it's always the left stick.
const REBINDABLE: Array[Array] = [
	["move_up", "Walk up"], ["move_down", "Walk down"], ["move_left", "Walk left"], ["move_right", "Walk right"],
	["dodge", "Dodge"], ["pick_1", "Take the first card"], ["pick_2", "Take the second card"],
	["pick_3", "Take the third card"], ["banish", "Banish, with a card"], ["reroll", "Reroll the cards"],
	["read_cards", "Read the cards"], ["change_gear", "Change gear"], ["change_aim", "Change aim"],
	["show_kit", "Gear and stats"], ["toggle_blood", "Blood on or off"],
]
const WALKING: Array[String] = ["move_up", "move_down", "move_left", "move_right"]
## Keys a player can't take for something else: the menus', and the developer's.
const FIXED_KEYS: Array[int] = [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_F3, KEY_F11]
## The menus' own directions also come from wherever walking is bound, and from the stick.
const MENU_FOLLOWS := {"menu_up": "move_up", "menu_down": "move_down", "menu_left": "move_left", "menu_right": "move_right"}

## The actions a player who joined on a gamepad of their own has, as "dodge:1" for player 1 (from
## 0): a fight's controls, and joining or leaving before it.
const PLAYER_ACTIONS: Array[String] = ["move_up", "move_down", "move_left", "move_right", "dodge", "change_gear", "pause", "pick_1", "pick_2", "pick_3", "reroll", "banish", "read_cards"]

## How far a stick has to go before it counts, by default, as a share of the whole way.
const DEAD_ZONE := 0.2

## The player's own bindings, as they stand: one key and one button per action.
static var keys := {}
static var buttons := {}
static var dead_zone := DEAD_ZONE

## Playing together on one screen: each gamepad that has joined, by device, and the player it is.
## Player 0 keeps the keyboard and every gamepad that hasn't joined.
static var claimed := {}

## What the player last used, so prompts show the keys or buttons in their hands: "keyboard" or
## "gamepad", the gamepad's device, and how its buttons are drawn ("auto" works it out from its
## name; "xbox", "playstation" or "nintendo" is the player's own choice).
static var last_used := "keyboard"
static var last_pad := -1
static var prompts := "auto"


static func register() -> void:
	if keys.is_empty():
		reset()
	for action: String in BINDINGS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, dead_zone)
		for keycode: int in _keys_of(action):
			var event := InputEventKey.new()
			event.physical_keycode = keycode as Key
			InputMap.action_add_event(action, event)
	_pads_for_player_zero()
	for device: int in claimed:
		claim(device, claimed[device])


## Every binding back to how it came.
static func reset() -> void:
	keys.clear()
	buttons.clear()
	for entry: Array in REBINDABLE:
		keys[entry[0]] = BINDINGS[entry[0]][0]
		buttons[entry[0]] = GAMEPAD_BUTTONS.get(entry[0], -1)


## The bindings as the settings keep them. Anything missing, unknown or not allowed is left as it
## comes, and two actions on one key or button can't both keep it, so an older or hand-edited file
## still loads. Nothing's put into effect until register().
static func take_from(saved_keys: Dictionary, saved_buttons: Dictionary, stick_dead_zone := DEAD_ZONE) -> void:
	reset()
	for action: String in keys:
		var key: Variant = saved_keys.get(action)
		if key is int and key != KEY_NONE and not int(key) in FIXED_KEYS and not _chooses_in_menus(action, key):
			keys[action] = key
	for action: String in buttons:
		var button: Variant = saved_buttons.get(action)
		if button is int and int(button) >= -1 and int(button) < JOY_BUTTON_SDL_MAX and int(button) != JOY_BUTTON_START:
			buttons[action] = button
	for action in WALKING:
		buttons[action] = -1
	_untangle(keys, false)
	_untangle(buttons, true)
	dead_zone = clampf(stick_dead_zone, 0.05, 0.9)


## Two actions on one binding: the later goes back to how it came. If that's taken too, a button
## goes to none, and a key to the first letter or digit nothing has: a key never goes without.
static func _untangle(bound: Dictionary, pad: bool) -> void:
	var seen := {}
	for entry: Array in REBINDABLE:
		var action: String = entry[0]
		var value: int = bound[action]
		if pad and value < 0:
			continue
		if seen.has(value):
			var default: int = GAMEPAD_BUTTONS.get(action, -1) if pad else BINDINGS[action][0]
			if not seen.has(default) and (pad or not default in bound.values()):
				bound[action] = default
			elif pad:
				bound[action] = -1
			else:
				bound[action] = _free_key(bound)
		# The south button is 0, the same as KEY_NONE: only a key goes without by being 0.
		if pad or bound[action] != KEY_NONE:
			seen[bound[action]] = true


## The first letter or digit no action has.
static func _free_key(bound: Dictionary) -> int:
	for keycode in range(KEY_A, KEY_Z + 1) + range(KEY_0, KEY_9 + 1):
		if not keycode in bound.values() and not keycode in FIXED_KEYS:
			return keycode
	return KEY_NONE


## Binds an action to a key: whatever had that key takes this one's old key instead, so nothing
## ends up with two and nothing that had one is left with none. Returns the action it swapped with,
## "" if none, or "fixed" if the key is the menus' own and can't be taken.
static func bind_key(action: String, keycode: int) -> String:
	if keycode in FIXED_KEYS or keycode == KEY_NONE or not keys.has(action) or _chooses_in_menus(action, keycode):
		return "fixed"
	# Nor through a swap: taking a walking key from Space would hand Space to walking.
	for other: String in keys:
		if other != action and keys[other] == keycode and _chooses_in_menus(other, keys[action]):
			return "fixed"
	var swapped := ""
	for other: String in keys:
		if other != action and keys[other] == keycode:
			keys[other] = keys[action]
			swapped = other
	keys[action] = keycode
	register()
	return swapped


## Whether a key would walk and choose in a menu at once: the menus move wherever walking is
## bound, and Space also chooses, so one press would move the cursor and take the row it lands on.
static func _chooses_in_menus(action: String, keycode: int) -> bool:
	return action in WALKING and keycode in BINDINGS.menu_choose


## Binds an action to a gamepad button, swapping the same way. Start is the pause menu's, always,
## and walking is the stick's.
static func bind_button(action: String, button: int) -> String:
	if button == JOY_BUTTON_START or button < 0 or not buttons.has(action) or action in WALKING:
		return "fixed"
	var swapped := ""
	for other: String in buttons:
		if other != action and buttons[other] == button:
			buttons[other] = buttons[action]
			swapped = other
	buttons[action] = button
	register()
	return swapped


## How far a stick has to go before it counts, for every action a stick moves.
static func set_dead_zone(share: float) -> void:
	dead_zone = clampf(share, 0.05, 0.9)
	register()


## The name of an action for a player: their own copy of it, or for player 0, the shared one.
static func of(action: String, player: int) -> String:
	return action if player == 0 else "%s:%d" % [action, player]


## A gamepad joins as a player of its own: its buttons are that player's, and no longer player 0's.
static func claim(device: int, player: int) -> void:
	claimed[device] = player
	for action in PLAYER_ACTIONS:
		var own := of(action, player)
		if InputMap.has_action(own):
			InputMap.erase_action(own)
		InputMap.add_action(own, dead_zone)
		for event in _pad_events(action, device):
			InputMap.action_add_event(own, event)
	_pads_for_player_zero()


## Every gamepad back to player 0, as before anyone joined.
static func release_all() -> void:
	for device: int in claimed:
		for action in PLAYER_ACTIONS:
			if InputMap.has_action(of(action, claimed[device])):
				InputMap.erase_action(of(action, claimed[device]))
	claimed.clear()
	_pads_for_player_zero()


## Takes note of what the player just used, for the prompts. A stick barely moved, or a gamepad
## an ally has, says nothing about player 0's hands.
static func note(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		last_used = "keyboard"
	elif event is InputEventJoypadButton and event.pressed and not claimed.has(event.device):
		last_used = "gamepad"
		last_pad = event.device
	elif event is InputEventJoypadMotion and absf(event.axis_value) >= 0.5 and not claimed.has(event.device):
		last_used = "gamepad"
		last_pad = event.device


## Whether a menu was asked to move that way ("up", "down", "left" or "right"): by the arrows, the
## D-pad, the stick, or wherever walking is bound.
static func menu(direction: String) -> bool:
	return Input.is_action_just_pressed("menu_" + direction)


## Whether a page was asked to close: Escape, Start, or the east button.
static func back() -> bool:
	return Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("menu_back")


## How a gamepad's buttons are printed, from its name: PlayStation's shapes, Nintendo's letters,
## or Xbox's, which nearly everything else copies (Steam's own pads and handhelds included).
static func family_of(pad_name: String) -> String:
	var lowered := pad_name.to_lower()
	for mark in ["playstation", "dualsense", "dualshock", "ps3", "ps4", "ps5", "sony"]:
		if lowered.contains(mark):
			return "playstation"
	for mark in ["nintendo", "switch", "joy-con", "joycon", "pro controller"]:
		if lowered.contains(mark):
			return "nintendo"
	return "xbox"


## What the prompts should show: "keyboard", or a gamepad's family.
static func shown() -> String:
	if last_used != "gamepad":
		return "keyboard"
	if prompts != "auto":
		return prompts
	return family_of(Input.get_joy_name(last_pad)) if last_pad >= 0 else "xbox"


## How a gamepad's buttons are drawn when it's a gamepad that's meant, whatever was used last: the
## player's choice, or the last gamepad used, or the first plugged in.
static func pad_family() -> String:
	if prompts != "auto":
		return prompts
	var pads := Input.get_connected_joypads()
	var device := last_pad if last_pad >= 0 else (pads[0] if not pads.is_empty() else -1)
	return family_of(Input.get_joy_name(device)) if device >= 0 else "xbox"


## A prompt for an action, as a key cap shows it: the key's name ("W", "Space", "Esc"), or a
## gamepad button as "pad:<family>:<button>", drawn as that pad prints it ("" if it has none). A
## few stand for more than one: "menu_vertical" (up and down), "menu_horizontal" (left and
## right), "menu_all" (all four), and "move" (walking: the keys, or the stick).
static func prompt(action: String, family := "") -> String:
	if family.is_empty():
		family = shown()
	if family == "keyboard":
		match action:
			"menu_vertical": return "%s %s" % [key_name(keys.move_up), key_name(keys.move_down)]
			"menu_horizontal": return "%s %s" % [key_name(keys.move_left), key_name(keys.move_right)]
			"menu_all", "move": return " ".join(WALKING.map(func(walk: String) -> String: return key_name(keys[walk])))
			"pause", "menu_back": return "Esc"
			"menu_choose": return "Enter"
		return key_name(keys.get(action, BINDINGS.get(action, [KEY_NONE])[0]))
	match action:
		"menu_vertical": return "pad:%s:dpad_vertical" % family
		"menu_horizontal": return "pad:%s:dpad_horizontal" % family
		"menu_all": return "pad:%s:dpad" % family
		"move": return "pad:%s:stick" % family
		"pause": return "pad:%s:%d" % [family, JOY_BUTTON_START]
		"menu_choose": return "pad:%s:%d" % [family, JOY_BUTTON_A]
		"menu_back": return "pad:%s:%d" % [family, JOY_BUTTON_B]
	var button: int = buttons.get(action, -1)
	return "" if button < 0 else "pad:%s:%d" % [family, button]


## An action's key or button in words, for a line of text: "W A S D" or "the left stick", "Enter"
## or "A".
static func words(action: String) -> String:
	var family := shown()
	if family == "keyboard":
		return prompt(action, family)
	match action:
		"move": return "the left stick"
		"menu_all", "menu_vertical", "menu_horizontal": return "the D-pad"
		"pause": return button_name(JOY_BUTTON_START, family)
		"menu_choose": return button_name(JOY_BUTTON_A, family)
		"menu_back": return button_name(JOY_BUTTON_B, family)
	var button: int = buttons.get(action, -1)
	return button_name(button, family) if button >= 0 else "no button"


## A key by where it sits, named as the keyboard in use prints it: the key a QWERTY board calls W
## is Z on an AZERTY one.
static func key_name(physical: int) -> String:
	if physical == KEY_NONE:
		return ""
	# Headless, there's no keyboard layout to ask: the key goes by where it sits on a QWERTY one.
	var printed := physical as Key
	if DisplayServer.get_name() != "headless":
		printed = DisplayServer.keyboard_get_keycode_from_physical(physical as Key)
		if printed == KEY_NONE:
			printed = physical as Key
	var name := OS.get_keycode_string(printed)
	return {"Escape": "Esc", "Kp Enter": "Enter", "Backspace": "Bksp", "Capslock": "Caps"}.get(name, name)


## What a button is called on each family's pads, for the prompts and the controls page: its
## letter or shape's name, or the word printed on it.
const BUTTON_NAMES := {
	"xbox": {
		JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
		JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Menu",
		JOY_BUTTON_LEFT_STICK: "LS", JOY_BUTTON_RIGHT_STICK: "RS", JOY_BUTTON_GUIDE: "Guide", JOY_BUTTON_MISC1: "Share",
		JOY_BUTTON_PADDLE1: "P1", JOY_BUTTON_PADDLE2: "P2", JOY_BUTTON_PADDLE3: "P3", JOY_BUTTON_PADDLE4: "P4",
	},
	"playstation": {
		JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle",
		JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1", JOY_BUTTON_BACK: "Create", JOY_BUTTON_START: "Options",
		JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_GUIDE: "PS", JOY_BUTTON_MISC1: "Mic",
		JOY_BUTTON_TOUCHPAD: "Pad",
	},
	"nintendo": {
		JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X",
		JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R", JOY_BUTTON_BACK: "-", JOY_BUTTON_START: "+",
		JOY_BUTTON_LEFT_STICK: "LS", JOY_BUTTON_RIGHT_STICK: "RS", JOY_BUTTON_GUIDE: "Home", JOY_BUTTON_MISC1: "Capture",
	},
}
const DPAD_NAMES := {JOY_BUTTON_DPAD_UP: "Up", JOY_BUTTON_DPAD_DOWN: "Down", JOY_BUTTON_DPAD_LEFT: "Left", JOY_BUTTON_DPAD_RIGHT: "Right"}


## A button's name on a family's pads, in words: "A", "Cross", "LB", "Up".
static func button_name(button: int, family: String) -> String:
	if DPAD_NAMES.has(button):
		return DPAD_NAMES[button]
	return BUTTON_NAMES.get(family, BUTTON_NAMES.xbox).get(button, "Button %d" % button)


## The keys an action answers to: the player's own first, then any that always come with it (the
## arrows walk, whatever walking is bound to).
static func _keys_of(action: String) -> Array[int]:
	var found: Array[int] = []
	var own: String = MENU_FOLLOWS.get(action, action)
	if keys.has(own) and keys[own] != KEY_NONE:
		found.append(keys[own])
	var always: Array = BINDINGS[action] if not keys.has(action) else (BINDINGS[action] as Array).slice(1)
	for keycode: int in always:
		if not keycode in found:
			found.append(keycode)
	return found


## Player 0's gamepad buttons: from any gamepad while none has joined, and from each one that
## hasn't once one has. Called again when a gamepad is plugged in.
static func _pads_for_player_zero() -> void:
	for action: String in BINDINGS:
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				InputMap.action_erase_event(action, event)
	var devices: Array[int] = [-1]
	if not claimed.is_empty():
		devices.clear()
		for device in Input.get_connected_joypads():
			if not claimed.has(device):
				devices.append(device)
	for device in devices:
		for action: String in BINDINGS:
			for event in _pad_events(action, device):
				InputMap.action_add_event(action, event)


## An action's gamepad buttons and stick, on one device (or every device, as -1).
static func _pad_events(action: String, device: int) -> Array[InputEvent]:
	var events: Array[InputEvent] = []
	var pressed: Array[int] = []
	if buttons.get(action, -1) >= 0:
		pressed.append(buttons[action])
	for fixed: int in FIXED_BUTTONS.get(action, []):
		if not fixed in pressed:
			pressed.append(fixed)
	for index in pressed:
		var button := InputEventJoypadButton.new()
		button.button_index = index as JoyButton
		button.device = device
		events.append(button)
	var walking: String = MENU_FOLLOWS.get(action, action)
	if walking in WALKING:
		var stick := InputEventJoypadMotion.new()
		stick.axis = JOY_AXIS_LEFT_X if walking in ["move_left", "move_right"] else JOY_AXIS_LEFT_Y
		stick.axis_value = -1.0 if walking in ["move_left", "move_up"] else 1.0
		stick.device = device
		events.append(stick)
	return events
