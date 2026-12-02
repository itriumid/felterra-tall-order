class_name Settings
extends RefCounted
## The player's settings: graphics, audio and gameplay. Kept in a file in the player's data
## folder, so they're the same next time, and applied to the window, the audio buses and the run.

const PATH := "user://settings.cfg"
## The audio buses, under the master: the settings set each one's volume.
const BUSES: Array[String] = ["Music", "Effects", "Interface"]
const AIM_MODES: Array[String] = ["nearest", "toughest", "crowd"]
const WINDOW_SCALES: Array[int] = [1, 2, 3, 4]
## How many of the fallen are left lying before the oldest crumble away: fewer is lighter work
## for a slower machine.
const FALLEN: Array[int] = [0, 100, 300, 600]
## How many a handheld starts with: it has less to spare for them than a desktop.
const HANDHELD_FALLEN := 100
## How fast story lines are written out and held, as a share of the usual pace.
const STORY_SPEEDS: Array[String] = ["slow", "normal", "fast"]
const STORY_PACE := {"slow": 0.6, "normal": 1.0, "fast": 1.6}
## How his health shows: as a bar with its number beside it, the bar alone, or the number alone,
## for those who'd rather have less on screen.
const HEALTH_SHOWN: Array[String] = ["both", "bar", "number"]
## How a gamepad's buttons are drawn in the prompts: worked out from the pad, or the player's say.
const PROMPT_STYLES: Array[String] = ["auto", "xbox", "playstation", "nintendo"]
## Holding a key down, or pressing it once to turn it on and again to turn it off: for reading the
## cards whole, and for banishing with a card, both easier pressed once on a handheld's buttons.
const HOLD_OR_TOGGLE: Array[String] = ["hold", "toggle"]
## How far a stick goes before it counts, in hundredths of the whole way: a worn stick drifts.
const DEAD_ZONE_STEP := 5
const DEAD_ZONE_LEAST := 5
const DEAD_ZONE_MOST := 50

## Every setting, its section, and its default. Volumes are 0 to 10.
const DEFAULTS := {
	"graphics": {"full_screen": false, "window_scale": 2, "vsync": true, "fallen": 300, "health": "both"},
	# Whether the sound stops while another window has the keyboard.
	"audio": {"master": 8, "music": 7, "effects": 8, "interface": 6, "mute_away": false},
	# The run log is off unless a playtester turns it on: see RunLog.
	# Pausing when another window takes the keyboard: a run alone stops at the pause menu.
	"gameplay": {"aim": "nearest", "blood": true, "story_waits": false, "story_speed": "normal", "damage_numbers": true, "pause_away": true, "run_log": false},
	# How the controls feel, and how a gamepad's buttons are drawn. Rumble is 0 to 10; 0 is off.
	"controls": {"prompts": "auto", "dead_zone": 20, "rumble": 6, "read_cards": "hold", "banish": "hold"},
	# The player's own bindings, by action: the physical key, and the gamepad button (-1 for none).
	# Empty until something's rebound: InputActions has the rest.
	"bindings": {"keys": {}, "buttons": {}},
	# Whether the title asks if there's a newer version: it sends nothing but the asking. And
	# whether the Discord app on this computer is told what he's playing, for his friends to see.
	"online": {"updates": true, "discord": true},
}

var values := {}


func _init() -> void:
	values = DEFAULTS.duplicate(true)


func get_value(section: String, key: String) -> Variant:
	return values[section][key]


func set_value(section: String, key: String, value: Variant) -> void:
	values[section][key] = value


## Steps a setting to its next or previous value: a switch flips, a choice moves along its list,
## a volume moves by one, within 0 to 10.
func step(section: String, key: String, direction: int) -> void:
	var value: Variant = values[section][key]
	if value is bool:
		values[section][key] = not value
	elif key == "aim":
		values[section][key] = AIM_MODES[wrapi(AIM_MODES.find(value) + direction, 0, AIM_MODES.size())]
	elif key == "window_scale":
		values[section][key] = WINDOW_SCALES[clampi(WINDOW_SCALES.find(value) + direction, 0, WINDOW_SCALES.size() - 1)]
	elif key == "health":
		values[section][key] = HEALTH_SHOWN[wrapi(HEALTH_SHOWN.find(value) + direction, 0, HEALTH_SHOWN.size())]
	elif key == "prompts":
		values[section][key] = PROMPT_STYLES[wrapi(PROMPT_STYLES.find(value) + direction, 0, PROMPT_STYLES.size())]
	elif key in ["read_cards", "banish"]:
		values[section][key] = HOLD_OR_TOGGLE[wrapi(HOLD_OR_TOGGLE.find(value) + direction, 0, HOLD_OR_TOGGLE.size())]
	elif key == "dead_zone":
		values[section][key] = clampi(int(value) + direction * DEAD_ZONE_STEP, DEAD_ZONE_LEAST, DEAD_ZONE_MOST)
	elif key == "story_speed":
		values[section][key] = STORY_SPEEDS[clampi(STORY_SPEEDS.find(value) + direction, 0, STORY_SPEEDS.size() - 1)]
	elif key == "fallen":
		values[section][key] = FALLEN[clampi(FALLEN.find(value) + direction, 0, FALLEN.size() - 1)]
	else:
		values[section][key] = clampi(int(value) + direction, 0, 10)


## A volume from 0 to 10 as the decibels a bus takes: 0 is silence, 10 is full.
static func volume_db(volume: int) -> float:
	return -80.0 if volume <= 0 else linear_to_db(volume / 10.0)


func save(path := PATH) -> bool:
	var file := ConfigFile.new()
	for section: String in values:
		for key: String in values[section]:
			file.set_value(section, key, values[section][key])
	return file.save(path) == OK


## Reads the settings back, keeping the default for anything missing or of the wrong kind, so an
## older or hand-edited file still loads.
func load_from(path := PATH) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		# The first time on a handheld, full screen: a window on a seven-inch screen is no use. And
		# fewer of the fallen left lying, for a frame to spare.
		var on_handheld := handheld()
		values.graphics.full_screen = on_handheld
		if on_handheld:
			values.graphics.fallen = HANDHELD_FALLEN
		return
	for section: String in DEFAULTS:
		for key: String in DEFAULTS[section]:
			var saved: Variant = file.get_value(section, key, DEFAULTS[section][key])
			if typeof(saved) == typeof(DEFAULTS[section][key]):
				values[section][key] = saved
		# A count off the list (hand-edited, say) goes back to its default.
		if section == "graphics" and not values.graphics.fallen in FALLEN:
			values.graphics.fallen = DEFAULTS.graphics.fallen
		if section == "graphics" and not values.graphics.health in HEALTH_SHOWN:
			values.graphics.health = DEFAULTS.graphics.health
		if section == "gameplay" and not values.gameplay.story_speed in STORY_SPEEDS:
			values.gameplay.story_speed = DEFAULTS.gameplay.story_speed
		if section == "controls":
			if not values.controls.prompts in PROMPT_STYLES:
				values.controls.prompts = DEFAULTS.controls.prompts
			for held: String in ["read_cards", "banish"]:
				if not values.controls[held] in HOLD_OR_TOGGLE:
					values.controls[held] = DEFAULTS.controls[held]
			values.controls.dead_zone = clampi(values.controls.dead_zone, DEAD_ZONE_LEAST, DEAD_ZONE_MOST)
			values.controls.rumble = clampi(values.controls.rumble, 0, 10)


## The bindings as InputActions has them now, kept here to be saved.
func take_bindings() -> void:
	values.bindings.keys = InputActions.keys.duplicate()
	values.bindings.buttons = InputActions.buttons.duplicate()


## Whether this is a handheld: a Steam Deck says so, and anything else is a screen less than nine
## inches across.
static func handheld() -> bool:
	if OS.has_environment("SteamDeck"):
		return true
	if DisplayServer.get_name() == "headless":
		return false
	var screen := DisplayServer.screen_get_size()
	var dpi := DisplayServer.screen_get_dpi()
	return dpi > 0 and screen.x > 0 and float(screen.x) / dpi < 9.0


## How fast story lines go, as a share of the usual pace.
func story_pace() -> float:
	return STORY_PACE[get_value("gameplay", "story_speed")]


## Puts the graphics, audio and controls settings into effect. The gameplay ones are read by the
## run.
func apply() -> void:
	InputActions.prompts = get_value("controls", "prompts")
	InputActions.take_from(get_value("bindings", "keys"), get_value("bindings", "buttons"), get_value("controls", "dead_zone") / 100.0)
	InputActions.register()
	var full := bool(get_value("graphics", "full_screen"))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
		if not full:
			var scale: int = get_value("graphics", "window_scale")
			DisplayServer.window_set_size(Vector2i(640, 360) * scale)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if get_value("graphics", "vsync") else DisplayServer.VSYNC_DISABLED)
	# The world changes at the simulation's step, 60 times a second: a frame drawn between two
	# steps would be the same picture again, so no more are drawn. Vertical sync can't be relied on
	# for that (on macOS, Godot's OpenGL ignores it more often than not), so the cap holds either way.
	Engine.max_fps = MOST_FRAMES
	ensure_buses()
	AudioServer.set_bus_volume_db(0, volume_db(get_value("audio", "master")))
	for bus in BUSES:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), volume_db(get_value("audio", bus.to_lower())))


## The most frames drawn a second: as often as the world changes, and no more.
const MOST_FRAMES := 60

## The audio buses, made in code so they live in one readable place: music, effects and the
## interface, each sending to the master.
static func ensure_buses() -> void:
	for bus in BUSES:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus)
			AudioServer.set_bus_send(index, "Master")
