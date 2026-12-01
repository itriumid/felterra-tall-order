class_name Rumble
extends RefCounted
## The gamepad in each player's hands shakes because the simulation did something, never on a
## timer, the way a sound plays: a hit taken, a giant's foot or a log coming down close by, a
## blast, a machine breaking or a boss beaten. A keyboard player feels nothing; an ally feels it on
## their own gamepad. How hard is the player's setting, 0 (off) to 10.

## How near something heavy has to land to be felt, in meters.
const FELT_WITHIN := 3.5
## Each kind of thing felt: how hard on the light motor and the heavy one (0 to 1), and how long,
## in seconds.
const FEELS := {
	"hurt": [0.5, 0.15, 0.12],
	"downed": [0.6, 1.0, 0.5],
	"heavy": [0.3, 0.8, 0.22],
	"broken": [0.5, 0.9, 0.45],
}
## The events the heavy shake is for, close by.
const HEAVY: Array[String] = ["stomp", "log_lands", "jaws_shut", "fall", "blast", "roar", "pounce", "landing"]

## The setting, 0 to 10.
var strength := 6
var _seen := {}


## Looks over a frame's events and the crew, and shakes whoever should feel it. `device_of` gives
## the gamepad a player is holding, or -1 for none.
func feel(arena: Arena, events: Array[Dictionary], device_of: Callable) -> void:
	if strength <= 0 or arena == null:
		return
	for cat in arena.cats:
		var hits_before: int = _seen.get(cat, cat.hits_taken)
		_seen[cat] = cat.hits_taken
		if cat.hits_taken > hits_before:
			shake(device_of.call(cat.player), "hurt")
	for event in events:
		var by: String = event.get("by", "")
		if by == "downed":
			var nearest := arena.nearest_cat(event.position)
			if nearest != null:
				shake(device_of.call(nearest.player), "downed")
		elif by in ["liberated", "chairman_down"] or (event.get("kind", "") == "machine" and event.get("killed", false)):
			for cat in arena.cats:
				shake(device_of.call(cat.player), "broken")
		elif by in HEAVY:
			for cat in arena.cats:
				if cat.alive() and cat.body.position.distance_to(event.position) <= FELT_WITHIN:
					shake(device_of.call(cat.player), "heavy")


## One shake on a gamepad, scaled by the setting.
func shake(device: int, kind: String) -> void:
	if device < 0 or strength <= 0:
		return
	var feels: Array = FEELS[kind]
	var share := strength / 10.0
	Input.start_joy_vibration(device, feels[0] * share, feels[1] * share, feels[2])


## A new run: nothing counted yet.
func forget() -> void:
	_seen.clear()
