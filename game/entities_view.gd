class_name EntitiesView
extends Node2D
## Everything standing on the ground: the cats, the horde and the fallen, drawn back to front
## with a shadow under each, so height above the ground reads at a glance. Rounds in the air
## draw as short tracers.

## Muzzle flashes last this long, in seconds.
const FLASH_TIME := 0.05
## A cat hurt flickers red this long, in seconds: on, off, on.
const HURT_TIME := 0.2
## A hit flashes what it lands on white this long, in seconds; where hits have just landed is kept
## by spots this many meters across, so what stands there is drawn flashed.
const HIT_FLASH := 0.08
const HIT_SPOT := 0.4
## A blade's slash across what it hits shows this long, in seconds.
const SLASH_TIME := 0.14
## How hits that land are felt, by what landed them: a blade slashes, a round or a stone strikes
## sparks or grit, fire sheds embers, poison weeps green.
const SLASHING: Array[String] = ["blade", "slash", "riposte", "pounce", "cub", "ankles", "string"]
## A weapon just taken or strengthened: a glint runs along it, this long, in seconds.
const GLINT_TIME := 0.5
## "Level up!" rises over each cat, this long, in seconds, this many pixels.
const LEVEL_UP_TIME := 1.2
const LEVEL_UP_RISE := 14.0
## The colors a card taken throws up round him, by what kind of card it was.
const TAKEN_COLORS := {
	"gear": [Palette.BRASS_LIGHT, Palette.OFF_WHITE], "support": [Palette.LEAF_LIGHT, Palette.OFF_WHITE],
	"mutation": [Palette.PINK, Palette.OFF_WHITE],
}
## Ground covered by one full walk cycle, in meters: the frames step with the feet, so they
## never slide, and a body knocked through the air doesn't run.
const CAT_STRIDE := 0.42
const RAT_STRIDE := 0.24
const DOG_STRIDE := 0.6
## How far the cub runs for each step of its walk; and the colors of each of its elements, for the
## motes about it and what it throws out landing.
const CUB_STRIDE := 0.3
## Where the charm hangs at his collar in each view he's drawn in, on a cat's drawing so wide; from
## behind, it's under his chin, out of sight.
const CHARM_AT := {"front": Vector2(12, 14), "side": Vector2(15, 15)}
const CAT_WIDTH := 24
const ELEMENT_COLORS := {
	"ember": [Palette.SPARK, Palette.HI_VIS, Palette.BRASS_LIGHT],
	"smoke": [Palette.SMOKE, Palette.OFF_WHITE],
	"root": [Palette.LEAF_LIGHT, Palette.MOSS, Palette.BARK_LIGHT],
	"river": [Palette.PAINT_TEAL, Palette.OFF_WHITE],
}
const GIANT_STRIDE := 1.4
## The drone's net: how far apart its mesh is, in pixels; how wide it's opened out in flight, by
## the time it lands; and how high it starts opening, coming down, in meters.
const NET_MESH := 4.0
const NET_FLYING_RADIUS := 10.0
const NET_OPENS_FROM := 1.2

var arena: Arena
## Blood, or with it off, the same hits throwing up dust and fur instead.
var blood := true
## How bright each cat's muzzle is right now, 0 to 1, and the rounds counted at the last frame.
var flash := {}
## How bright each weapon's own muzzle is, 0 to 1, by weapon.
var _weapon_flash := {}
## Each cat's hurt flicker, the time left of it, and the hits he'd taken when last looked.
var _hurt := {}
var _hits_seen := {}
## Each cat's glint along his weapon, the time left of it, and the cards he'd taken when last
## looked; and the level-up word over the crew, the time left of it, and the level last seen.
var _glint := {}
## Where hits have just landed, by spot, and when; and blades' slashes still showing, as
## {at (pixels), across (the way the stroke runs), age}.
var _hit_spots := {}
var _slashes: Array[Dictionary] = []
## Rings going out where a mutation acted, so it's plain when it did: where a roll that does
## something as it starts set off, where a pounce came down, where a riposte answered. Each as
## {at (pixels), color, age}.
var _rings: Array[Dictionary] = []
const RING_TIME := 0.3
const RING_RADIUS := 10.0
## What a fight leaves lying a while, apart from blood: spent cases from the guns, scorch where
## something burst, and arrows, bolts and nails stuck where they struck. Each as {position, height,
## kind, way, age, life}.
var _marks: Array[Dictionary] = []
const MOST_MARKS := 300
## Guns that throw out a spent case each round; what sticks where it strikes; and how each blade
## lands, by weapon: blunt ones thump, the rest cut or stab as they're swung or thrust.
const CASED: Array[String] = ["handgun", "submachine_gun", "rifle", "automatic_rifle", "assault_rifle", "sniper_rifle", "shotgun"]
const STICKS: Array[String] = ["crossbow", "panah", "nail_gun", "sumpit"]
const BLUNT: Array[String] = ["nunchaku", "rattan_staff", "hammer"]
var _cases_seen := {}
var _forms := {}
var _taken_seen := {}
var _level_up := 0.0
var _level_seen := -1
var _rounds_seen := {}
## Droplets in the air, and the stains they leave: real particles, landing where they fall.
var _droplets: Array[Dictionary] = []
## Hits handed over since the last frame, to throw blood or dust for.
var _pending: Array[Dictionary] = []
## The areas already free, for props that show it (the airstrip's ribbon, cut).
var _freed_areas: Array[String] = []
## Chainsaw bars running this frame: their teeth are drawn moving along them.
var _running_chain: Array[Dictionary] = []
var _stains: Array[Dictionary] = []
## What the fight's left on the giants and machines, for the arena it was left in, and the
## giants whose hard hats have been knocked off.
var _wear := Wear.new()
var _worn_for: Arena
var _hatless := {}
## A giant's hard hat goes once he's down to this share of his health.
const HAT_OFF := 0.5
## A machine catches fire once it's down to this share; and a wreck burns this long, in seconds.
const BURNS_BELOW := 0.25
const WRECK_BURNS := 18.0
## How long a hat and a machine's pieces lie where they land, in seconds: the rest of the fight.
const LIES_FOR := 900.0
const MOST_STAINS := 900
const STAIN_DRIES := 15.0
const STAIN_LASTS := 45.0
var _dust: Array[Dictionary] = []
## How long the view has run, for the drone's rotors, and the support rounds counted last frame.
var _clock := 0.0
var _support_rounds := {}
## How far each cat and creature has walked, and where it was last frame.
var _walked := {}
## Each obstacle's picture, drawn once, as {texture, at}, for the arena they were drawn for.
## How long the last frame's drawing took to set out, in milliseconds, for the numbers on screen.
var draw_milliseconds := 0.0
## A dog's pictures, in stride order, for its sheet.
var _dog_arts: Array[String] = []
var _obstacle_pictures := {}
## The spirits' pictures, on one sheet, and where each kind's first frame is on it.
var _spirit_arts: Array[String] = []
var _spirit_first := {}
var _spirit_sheet := {}
var _pictured_for: Arena
var _last := {}


## Hits from the simulation's steps since the last frame.
func take_events(events: Array[Dictionary]) -> void:
	_pending.append_array(events)


func _process(delta: float) -> void:
	for cat in arena.cats:
		# Each gun flashes and kicks for its own rounds, so two held together show their own pace;
		# the cat's flash, for the light on the ground, is the brightest of his.
		var brightest := 0.0
		for weapon in cat.weapons:
			if weapon.rounds_fired != _rounds_seen.get(weapon, weapon.rounds_fired):
				_weapon_flash[weapon] = 1.0
			_rounds_seen[weapon] = weapon.rounds_fired
			_weapon_flash[weapon] = maxf(_weapon_flash.get(weapon, 0.0) - delta / FLASH_TIME, 0.0)
			brightest = maxf(brightest, _weapon_flash[weapon])
		flash[cat] = brightest
		# A gun throws out its spent case, off to the side, to lie where it lands.
		for weapon in cat.weapons:
			if weapon.name in CASED and weapon.rounds_fired != _cases_seen.get(weapon, weapon.rounds_fired) and _droplets.size() < 400:
				var side := Vector2(-cat.aim.y, cat.aim.x) * (1.0 if randf() < 0.5 else -1.0)
				_droplets.append({"position": cat.body.position, "height": Cat.GUN_HEIGHT, "rise": randf_range(0.8, 1.4),
					"velocity": side * randf_range(0.6, 1.2), "color": Palette.BRASS_LIGHT, "stains": false, "mark": "case"})
			_cases_seen[weapon] = weapon.rounds_fired
		if cat.hits_taken != _hits_seen.get(cat, cat.hits_taken):
			_hurt[cat] = HURT_TIME
		_hits_seen[cat] = cat.hits_taken
		_hurt[cat] = maxf(_hurt.get(cat, 0.0) - delta, 0.0)
		if cat.taken != _taken_seen.get(cat, cat.taken):
			_took(cat)
		_taken_seen[cat] = cat.taken
		_glint[cat] = maxf(_glint.get(cat, 0.0) - delta, 0.0)
		if cat.dodging_for > 0.0 and not cat.body.airborne():
			_kick_dust(cat.body)
		var cannon: Support = cat.supports.get("set_down")
		if cannon != null and cannon.weapon != null:
			if cannon.weapon.rounds_fired != _support_rounds.get(cannon, cannon.weapon.rounds_fired):
				_puff(cannon)
			_support_rounds[cannon] = cannon.weapon.rounds_fired
	# Up a level: the word over every cat, and light thrown up round each.
	if _level_seen >= 0 and arena.level > _level_seen:
		_level_up = LEVEL_UP_TIME
		for cat in arena.cats:
			if cat.alive():
				_burst(cat, [Palette.SPARK, Palette.OFF_WHITE, Palette.BRASS_LIGHT], 24, 1.4)
	_level_seen = arena.level
	_level_up = maxf(_level_up - delta, 0.0)
	for machine in arena.machines:
		_exhaust(machine, delta)
	_clock += delta
	_settle_dust(delta)
	if _worn_for != arena:
		_wear = Wear.new()
		_hatless = {}
		_worn_for = arena
	_wear.take(_pending, arena, _clock)
	_wear.keep_only(arena)
	for giant in arena.giants:
		_knock_the_hat_off_when_due(giant)
	_bleed(delta)
	_pace()
	queue_redraw()


## Counts the ground each walker has covered on its feet.
func _pace() -> void:
	var walked := {}
	var last := {}
	var walkers: Array = arena.cats + arena.creatures + arena.giants
	for walker: Object in walkers:
		var body: Body = walker.body
		var moved: float = body.position.distance_to(_last.get(walker, body.position))
		walked[walker] = _walked.get(walker, 0.0) + (0.0 if body.airborne() else moved)
		last[walker] = body.position
	_walked = walked
	_last = last


func _frame(walker: Object, stride: float) -> int:
	if walker.body.velocity.length() < 0.1:
		return 0
	return int(_walked.get(walker, 0.0) / stride * 4.0) % 4


func _draw() -> void:
	var started := Time.get_ticks_usec()
	_draw_all()
	draw_milliseconds = (Time.get_ticks_usec() - started) / 1000.0


## What stands, put in order of depth, nearest the top of the screen first. Each one's depth and
## its place in the list go into one whole number, and the numbers are sorted, which costs far less
## than asking a function about every pair of several hundred; what's level stays in the order it
## came, so nothing flickers.
func _by_depth(standing: Array[Array]) -> Array[Array]:
	var count := standing.size()
	var keys := PackedInt64Array()
	keys.resize(count)
	for index in count:
		keys[index] = int(float(standing[index][0]) * 4096.0) * 65536 + index
	keys.sort()
	var ordered: Array[Array] = []
	ordered.resize(count)
	for index in count:
		ordered[index] = standing[keys[index] & 65535]
	return ordered


## What's on screen, in meters, grown by a margin: only what's in it is drawn. The clearing is a
## few screens each way, so most of the horde, the fallen and what's spattered about is off screen
## at any moment, and drawing it all cost far more than drawing what can be seen.
const SEEN_MARGIN := 1.5
## Tall things (a giant, a machine's boom, a tree) reach further into view from off it.
const SEEN_MARGIN_TALL := 6.0
var _seen := Rect2()
var _seen_tall := Rect2()


func _look() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var meters := Rect2(view.position / World.PIXELS_PER_METER, view.size / World.PIXELS_PER_METER)
	_seen = meters.grow(SEEN_MARGIN)
	_seen_tall = meters.grow(SEEN_MARGIN_TALL)


func _draw_all() -> void:
	_look()
	var standing: Array[Array] = []
	for creature in arena.creatures:
		if _seen.has_point(creature.body.position):
			# Most of a horde is drawn off the rats' sheet: marked so, it skips asking what it is.
			if _plain(creature.kind):
				standing.append([creature.body.position.y, creature, true])
			else:
				standing.append([creature.body.position.y, creature])
	# The fallen lying still are flat on the ground, under everything standing: drawn first, all
	# together, not sorted in among the rest, so a field of them costs little. Only those still
	# flying are sorted in.
	var lying: Array = []
	for body in arena.fallen:
		if not _seen.has_point(body.position):
			continue
		if body.resting():
			lying.append(body)
		else:
			standing.append([body.position.y, body])
	for cat in arena.cats:
		standing.append([cat.body.position.y, cat])
	for giant in arena.giants:
		if _seen_tall.has_point(giant.body.position):
			standing.append([giant.body.position.y, giant])
	for machine in arena.machines:
		if _seen_tall.has_point(machine.body.position):
			standing.append([machine.body.position.y, machine])
	for structure in arena.structures:
		standing.append([structure.body.position.y, structure])
	for obstacle in arena.obstacles:
		if _seen_tall.intersects(obstacle.rect):
			standing.append([obstacle.center.y if obstacle.is_round() else obstacle.rect.end.y, obstacle])
	for lever in arena.levers:
		standing.append([lever.position.y, {"lever": lever}])
	for rolling in arena.logs:
		standing.append([rolling.y, {"rolling": rolling}])
	# A net lies over what it caught: drawn after everything under it.
	for net in arena.nets:
		standing.append([net.position.y + net.radius, {"net": net}])
	for cat in arena.cats:
		for slot: String in cat.supports:
			var support: Support = cat.supports[slot]
			if support.deployed:
				standing.append([support.body.position.y, support])
		if cat.charm != null:
			standing.append([cat.charm.body.position.y, cat.charm])
	# Salvage and cages sorted in with the rest, so a giant in front of one stands in front of it.
	for piece in arena.pickups:
		if _seen.has_point(piece.body.position):
			standing.append([piece.body.position.y, piece])
	for cage in arena.cages:
		standing.append([cage.body.position.y if not cage.opened else cage.runner.position.y, cage])
	_more_standing(standing)
	standing = _by_depth(standing)
	for stain in _stains:
		if _seen.has_point(stain.position):
			draw_rect(Rect2(World.to_screen(stain.position), Vector2.ONE), Palette.BLOOD if stain.age < STAIN_DRIES else Palette.BLOOD_DRY)
	_draw_drains()
	_draw_marks()
	for cat in arena.cats:
		var mines: Support = cat.supports.get("set_down")
		if mines != null:
			for mine in mines.mines:
				var art := Sprites.MINE if mine.armed_in <= 0.0 else Sprites.MINE_ARMING
				draw_texture(Sprites.lit(art), World.to_screen(mine.body.position) - Vector2(4, 3))
	_draw_underfoot()
	_draw_ground_hazards()
	_draw_reaches()
	for remains in arena.fading:
		if _seen.has_point((remains.body as Body).position):
			_draw_remains(remains)
	for body: Body in lying:
		_draw_lying(body)
	_draw_props()
	for entry in standing:
		if entry.size() > 2:
			_draw_body_shadow(entry[1].body)
		else:
			_draw_shadow(entry[1])
	for entry in standing:
		var thing: Variant = entry[1]
		if entry.size() > 2:
			_draw_plain(thing)
		elif thing is Dictionary and thing.has("more"):
			_draw_more(thing.more)
		elif thing is Cat:
			_draw_cat(thing)
			if thing.water:
				_draw_bucket(thing)
		elif thing is Support:
			_draw_support(thing)
		elif thing is Companion:
			_draw_cub(thing)
		elif thing is Machine:
			# Every part of it steps a pixel together as it drives: see World.snap.
			World.snap_to(thing.body.position)
			if thing is LogLoader:
				_draw_loader(thing)
			elif thing is LoggingTruck:
				_draw_truck(thing)
			elif thing is Bulldozer:
				_draw_bulldozer(thing)
			elif thing is Helicopter:
				_draw_helicopter(thing)
			else:
				_draw_machine(thing)
			_draw_machine_wear(thing)
			World.unsnap()
		elif thing is Cage:
			_draw_cage(thing)
		elif thing is Structure:
			_draw_structure(thing)
		elif thing is Obstacle:
			_draw_obstacle(thing, entry[0])
		elif thing is Dictionary and thing.has("lever"):
			_draw_lever(thing.lever)
		elif thing is Dictionary and thing.has("rolling"):
			_draw_rolling(thing.rolling)
		elif thing is Dictionary and thing.has("net"):
			_draw_net(World.to_screen(thing.net.position), roundi(thing.net.radius * World.PIXELS_PER_METER), true)
		elif thing is Pickup:
			var art: String = Sprites.SALVAGE[absi(hash(thing)) % Sprites.SALVAGE.size()]
			var texture := Sprites.lit(art)
			draw_texture(texture, World.to_screen(thing.body.position, thing.body.height) - Vector2(texture.get_width() / 2, texture.get_height() - 1))
		elif thing is Guardian:
			_draw_guardian(thing)
		elif thing is Giant:
			_draw_giant(thing)
			_draw_giant_wear(thing)
			_draw_afflictions(thing, 0.4, false, 6)
		elif thing is Creature:
			# Tripped, it's down on its side, drawn as the fallen are until it's up.
			if thing.kind in ["rat_baron", "chairman"]:
				var chairman: bool = thing.kind == "chairman"
				var art: String = (Sprites.CHAIRMAN_COUNTING if thing.state == Creature.State.COUNTING else Sprites.CHAIRMAN[_frame(thing, RAT_STRIDE * 2.0) % 2]) if chairman \
					else Sprites.RAT_BARON[_frame(thing, RAT_STRIDE * 2.0) % 2]
				var texture := Sprites.lit(art, thing.body.velocity.x < 0.0, thing.tripped())
				var feet := Sprites.CHAIRMAN_FEET if chairman else Sprites.RAT_BARON_FEET
				if thing.body.velocity.x < 0.0:
					feet.x = texture.get_width() - 1 - feet.x
				draw_texture(texture, World.to_screen(thing.body.position, thing.body.height) - feet)
			elif thing.kind == "dog":
				_draw_dog(thing.body, _frame(thing, DOG_STRIDE), thing.tripped(), thing.state == Creature.State.CROUCHING)
			elif SpiritArt.HORDE.has(thing.kind):
				_draw_spirit(thing)
			else:
				_draw_plain(thing)
				continue
			_draw_afflictions(thing, thing.body.height + thing.body.tall, thing.tripped(), 3)
		elif thing is Body:
			_draw_lying(thing)
		else:
			_draw_remains(entry[1])
	for speck in _dust:
		if _seen.has_point(speck.position):
			draw_rect(Rect2(World.to_screen(speck.position, speck.height), Vector2.ONE), Palette.SMOKE)
	_draw_smoke()
	for droplet in _droplets:
		if _seen.has_point(droplet.position):
			# Most are a pixel; a hat or a piece of a machine flies as itself.
			var size: Vector2 = droplet.get("size", Vector2.ONE)
			draw_rect(Rect2(World.to_screen(droplet.position, droplet.height) - (size / 2.0).floor(), size), droplet.color)
	_draw_fireflies()
	for shot in arena.shots:
		if shot.weapon != null and shot.weapon.name == "net_drone":
			# A net in flight: bundled as it goes up, opening out as it comes down, its shadow under
			# it showing where it'll land.
			var opening := 0.0 if shot.vertical_speed > 0.0 else clampf(1.0 - shot.height / NET_OPENS_FROM, 0.0, 1.0)
			var size := roundi(lerpf(2.0, NET_FLYING_RADIUS, opening))
			draw_rect(Rect2(World.to_screen(shot.position) - Vector2(size, 0), Vector2(size * 2 + 1, 1)), Palette.GROUND_SHADOW)
			_draw_net(World.to_screen(shot.position, shot.height), size, false)
			continue
		_draw_shot(shot)
	for ring in _rings:
		var share: float = ring.age / RING_TIME
		draw_arc(ring.at, 2.0 + RING_RADIUS * share, 0.0, TAU, 16, ring.color, 1.0)
	for slash in _slashes:
		# A bright stroke across, thinning as it goes.
		var length: float = 5.0 * (1.0 - slash.age / SLASH_TIME) + 2.0
		var color: Color = Palette.OFF_WHITE if slash.age < SLASH_TIME * 0.5 else Palette.STEEL_LIGHT
		draw_line((slash.at - slash.across * length).floor(), (slash.at + slash.across * length).floor(), color)
	if arena.together():
		for cat in arena.cats:
			_draw_marker(cat)
	else:
		# Alone, he's marked only once the horde has buried him: the pile is drawn over him, and a
		# player who can't find their own cat can't steer it out.
		for cat in arena.cats:
			if cat.alive() and arena.crowding(cat.body.position) >= BURIED_UNDER:
				# He shows through the pile, as he does through what stands in front of him.
				_draw_cat(cat)
				_draw_marker(cat)
	for cat in arena.cats:
		_draw_health(cat)
	if _level_up > 0.0:
		_draw_level_up()
	_draw_goals()
	_draw_paper()


## A shot in flight, drawn as what was fired, so each weapon's can be told apart: bullets as
## streaks of fire, heavier the heavier the gun; pellets as a spray of lead; a nail, a bolt and an
## arrow as what they are, pointing the way they fly; a pebble, a dart with its poisoned tip, a
## burning flare, a bottle of lamp oil, a firecracker. Anything lobbed has its shadow under it.
func _draw_shot(shot: Shot) -> void:
	var at := World.to_screen(shot.position, shot.height)
	var behind := World.to_screen(shot.previous, shot.previous_height)
	var way := (at - behind).normalized() if at != behind else Vector2.RIGHT
	var name := shot.weapon.name if shot.weapon != null else ""
	if shot.falls:
		draw_rect(Rect2(World.to_screen(shot.position), Vector2(2, 1)), Palette.GROUND_SHADOW)
	match name:
		"shotgun":
			_speck(at, Palette.STEEL_LIGHT, 1)
		"nail_gun":
			_shaft(at, way, 4, Palette.STEEL_LIGHT, Palette.STEEL_DARK)
			_speck(at - way * 4.0, Palette.STEEL, 1)
		"crossbow":
			_shaft(at, way, 6, Palette.BARK_LIGHT, Palette.OUTLINE)
			_speck(at, Palette.STEEL_LIGHT, 1)
		"panah":
			_shaft(at, way, 8, Palette.BARK_LIGHT, Palette.OUTLINE)
			_speck(at, Palette.STEEL_LIGHT, 1)
			# Its fletching, at the back.
			var tail := (at - way * 7.0).floor()
			var side := Vector2(-way.y, way.x)
			draw_rect(Rect2((tail + side).floor(), Vector2.ONE), Palette.CLOTH_LIGHT)
			draw_rect(Rect2((tail - side).floor(), Vector2.ONE), Palette.CLOTH_LIGHT)
		"ketapel":
			_pellet(at, Palette.STEEL, 2)
		"sumpit":
			_shaft(at, way, 5, Palette.CREAM, Palette.OUTLINE)
			_speck(at, Palette.LEAF_LIGHT, 1)
		"flare_gun":
			# Burning as it goes, sparks and smoke left behind it.
			_pellet(at, Palette.HI_VIS, 2)
			_speck(at, Palette.BRASS_LIGHT, 1)
			for index in 3:
				_speck(at - way * (3.0 + index * 2.0), Palette.SPARK if index == 0 else Palette.SMOKE, 1)
		"lamp_oil":
			# A bottle, turning over as it flies, its wick alight.
			_pellet(at, Palette.CLOTH_LIGHT, 3)
			_speck(at + (Vector2(0, -2) if int(shot.life * 12.0) % 2 == 0 else Vector2(2, 0)), Palette.HI_VIS, 1)
		"petasan":
			_pellet(at, Palette.SCARF_RED, 2)
			if int(shot.life * 20.0) % 2 == 0:
				_speck(at + Vector2(1, -2), Palette.SPARK, 1)
		"grenade_launcher":
			_pellet(at, Palette.MOSS, 3)
		"sniper_rifle":
			# The heaviest round: a long streak, white-hot down its middle.
			draw_line(behind - way * 6.0, at, Palette.SPARK, 2.0)
			draw_line(behind, at, Palette.OFF_WHITE)
		"rifle", "automatic_rifle", "assault_rifle":
			draw_line(behind - way * 2.0, at, Palette.SPARK, 2.0)
			_speck(at, Palette.OFF_WHITE, 1)
		"gun_drone":
			draw_line(behind, at, Palette.PAINT_TEAL)
		_:
			if shot.falls:
				_pellet(at, Palette.STEEL, 2)
			else:
				# The handgun's and the like: a short streak of fire.
				draw_line(behind, at, Palette.SPARK)
				_speck(at, Palette.BRASS_LIGHT, 1)


## A square of a color, a few pixels across, its middle at a spot.
func _speck(at: Vector2, color: Color, size: int) -> void:
	draw_rect(Rect2((at - Vector2(size, size) / 2.0).floor(), Vector2(size, size)), color)


## Something round, outlined, a few pixels across.
func _pellet(at: Vector2, color: Color, size: int) -> void:
	var box := Rect2((at - Vector2(size, size) / 2.0).floor(), Vector2(size, size))
	draw_rect(box.grow(1), Palette.OUTLINE)
	draw_rect(box, color)


## A straight thing in flight, so many pixels long behind its point, with a darker line under it.
func _shaft(point: Vector2, way: Vector2, length: int, color: Color, under: Color) -> void:
	for step in length:
		var spot := (point - way * step).floor()
		draw_rect(Rect2(spot + Vector2(0, 1), Vector2.ONE), under)
	for step in length:
		draw_rect(Rect2((point - way * step).floor(), Vector2.ONE), color)


## On the ground round each cage still shut and each lever still up: how close he has to stand, a
## ring of dashes, filling in solid as the lock's picked or the lever's pulled.
func _draw_reaches() -> void:
	for cage in arena.cages:
		if not cage.opened:
			_draw_reach(cage.body.position, Cage.PICK_REACH + cage.body.radius, cage.picked)
	for lever in arena.levers:
		if not lever.pulled:
			_draw_reach(lever.position, Arena.LEVER_REACH, lever.picked)
	for drain in arena.drains:
		if not drain.done:
			_draw_reach(drain.position, Arena.DAM_REACH, drain.dammed)


## How long a drain's ditch runs, in meters.
const DRAIN_LENGTH := 3.0
## A grove's drains, flat in the ground: a ditch of dark, oily water running out of the peat, and
## as it's dammed, a bank of earth rising across it, the water backing up behind clear. Dammed,
## it's a pool.
func _draw_drains() -> void:
	for drain in arena.drains:
		var middle := World.to_screen(drain.position).floor()
		var half := int(DRAIN_LENGTH * World.PIXELS_PER_METER / 2.0)
		var dammed: float = drain.dammed if not drain.done else 1.0
		var bank_x := -half + roundi(dammed * half * 2.0)
		for x in range(-half, half + 1):
			var wobble := 1 if posmod(x + int(middle.x), 9) < 4 else 0
			var top := middle + Vector2(x, -3 + wobble)
			# Its banks, dug up and dry; the ditch dark between them.
			draw_rect(Rect2(top, Vector2(1, 1)), Palette.MUD_LIGHT)
			draw_rect(Rect2(top + Vector2(0, 1), Vector2(1, 4)), Palette.MUD_DARK)
			draw_rect(Rect2(top + Vector2(0, 5), Vector2(1, 1)), Palette.MUD)
			var backed := x < bank_x
			draw_rect(Rect2(top + Vector2(0, 2), Vector2(1, 2)), Palette.CLOTH_LIGHT if backed else Palette.GRAPHITE)
			if not backed and posmod(x + int(_clock * 6.0), 7) == 0:
				# The oil on it, catching the light as it runs.
				draw_rect(Rect2(top + Vector2(0, 2), Vector2.ONE), Palette.SMOKE)
		if dammed > 0.0:
			# The bank of earth across it, rising as it's built.
			var height := 2 + roundi(dammed * 3.0)
			draw_rect(Rect2(middle + Vector2(bank_x - 1, 2 - height), Vector2(3, height + 1)), Palette.MUD_LIGHT)
			draw_rect(Rect2(middle + Vector2(bank_x + 1, 3 - height), Vector2(1, height)), Palette.MUD)


func _draw_reach(center: Vector2, reach: float, done: float) -> void:
	var middle := World.to_screen(center)
	var radius := reach * World.PIXELS_PER_METER
	var count := int(TAU * radius / 2.0)
	for index in count:
		var share := float(index) / count
		var filled := share < done
		if not filled and index % 3 == 2:
			continue
		var point := (middle + Vector2.from_angle(share * TAU - PI / 2.0) * radius).floor()
		draw_rect(Rect2(point - Vector2.ONE, Vector2(2, 2)), Palette.LEAF_LIGHT if filled else Palette.BRASS_LIGHT)


## What the area's goal still asks of him, marked: a pointer bobbing over each in sight. The
## overlay points the way to those out of sight.
func _draw_goals() -> void:
	if (arena.goal_done or arena.area.is_empty()) and not (arena.grove and not arena.cleansed):
		return
	var bob := Vector2(0, -1) if fmod(_clock, 0.8) < 0.4 else Vector2.ZERO
	for mark in Overlay.goal_marks(arena):
		InterfaceArt.pointer(self, mark + bob, Vector2.DOWN, Palette.BRASS_LIGHT)


## The area's paper, lying where it is until he takes it: a sheet with a few lines on it and the
## company's red stamp, outlined, as what he can pick up is, with a pointer bobbing over it.
func _draw_paper() -> void:
	if arena.paper.is_empty() or arena.paper_found:
		return
	var at := World.to_screen(arena.paper.position).round() - Vector2(3, 6)
	draw_rect(Rect2(at - Vector2.ONE, Vector2(8, 9)), Palette.OUTLINE)
	draw_rect(Rect2(at, Vector2(6, 7)), Palette.OFF_WHITE)
	for row in 3:
		draw_rect(Rect2(at + Vector2(1, 1 + row * 2), Vector2(4 if row < 2 else 2, 1)), Palette.STEEL)
	draw_rect(Rect2(at + Vector2(3, 4), Vector2(2, 2)), Palette.SCARF_RED)
	var bob := Vector2(0, -1) if fmod(_clock, 0.8) < 0.4 else Vector2.ZERO
	InterfaceArt.pointer(self, at + Vector2(3, -6) + bob, Vector2.DOWN, Palette.OFF_WHITE)


## How far over a cat's feet its player's marker points down, in pixels: just over its ears.
const MARKER_ABOVE := 22.0


## A card he's just taken, shown on him: a weapon glints along its length; anything else throws
## up a ring of its colors round him, rising.
func _took(cat: Cat) -> void:
	if not cat.alive() or cat.last_taken.is_empty():
		return
	var kind: String = Upgrades.describe({"id": cat.last_taken, "rarity": Upgrades.Rarity.COMMON}).kind
	if kind == "weapon":
		_glint[cat] = GLINT_TIME
		_burst(cat, [Palette.OFF_WHITE, Palette.SPARK], 8, 0.6)
	else:
		_burst(cat, TAKEN_COLORS.get(kind, [Palette.PINK, Palette.OFF_WHITE]), 16, 1.0)


## Specks of light thrown up and out round a cat's feet, a ring of them, in turn of these colors.
func _burst(cat: Cat, colors: Array, count: int, strength: float) -> void:
	for index in count:
		_droplets.append({
			"position": cat.body.position, "height": 0.1, "rise": randf_range(1.2, 2.2) * strength,
			"velocity": Vector2.from_angle(index * TAU / count) * 0.8 * strength,
			"color": colors[index % colors.size()], "stains": false,
		})


## "Level up!" over each cat standing, rising, blinking out at the end.
func _draw_level_up() -> void:
	var gone := 1.0 - _level_up / LEVEL_UP_TIME
	if _level_up < 0.3 and int(_level_up / 0.075) % 2 == 1:
		return
	var word := "Level up!"
	var width := InterfaceArt.bold_width(word)
	for cat in arena.cats:
		if not cat.alive():
			continue
		var over := World.to_screen(cat.body.position, cat.body.height) - Vector2(0, MARKER_ABOVE + 8.0 + roundf(LEVEL_UP_RISE * gone))
		var at := (over - Vector2(width / 2.0, 0)).floor()
		for step: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(2, 0)]:
			InterfaceArt.bold(self, at + step, word, Palette.OUTLINE)
		InterfaceArt.bold(self, at, word, Palette.BRASS_LIGHT)


## His health, under his feet, once he's been hurt: where the player is already looking, so
## nobody has to look away to the corner of the screen to learn they're about to go down. Nothing's
## shown while he's whole. It's a bar and its length, never a color alone.
func _draw_health(cat: Cat) -> void:
	if not cat.alive() or cat.health >= cat.max_health:
		return
	var bar := Rect2(World.to_screen(cat.body.position).round() + Vector2(-8, 3), Vector2(16, 2))
	draw_rect(bar.grow(1), Palette.OUTLINE)
	draw_rect(bar, Palette.PANEL_DARK)
	draw_rect(Rect2(bar.position, Vector2(maxf(roundf(bar.size.x * cat.health / cat.max_health), 1.0), bar.size.y)), Palette.SCARF_RED)


## How many of the horde within half a meter or so of him before he counts as buried.
const BURIED_UNDER := 10


## Playing together, whose cat is whose: a pointer in the player's color over each, and over one
## who's down, how long until a life is spent on them, and how far a crewmate has got them up.
func _draw_marker(cat: Cat) -> void:
	var color: Color = Palette.PLAYERS[cat.player % Palette.PLAYERS.size()]
	var over := World.to_screen(cat.body.position, cat.body.height) - Vector2(0, MARKER_ABOVE)
	if cat.alive():
		# A pointer down at them, outlined: rows of 7, 5, 3 and 1 pixels.
		for row in 4:
			draw_rect(Rect2(over + Vector2(-4 + row, row - 5), Vector2(9 - row * 2, 3)), Palette.OUTLINE)
		for row in 4:
			draw_rect(Rect2(over + Vector2(-3 + row, row - 4), Vector2(7 - row * 2, 1)), color)
		return
	var bar := Rect2(over + Vector2(-9, -4), Vector2(18, 3))
	draw_rect(bar.grow(1), Palette.OUTLINE)
	draw_rect(bar, Palette.PANEL_DARK)
	draw_rect(Rect2(bar.position, Vector2(roundf(bar.size.x * cat.down_for / Arena.DOWN_TIME), 1)), Palette.SCARF_RED)
	draw_rect(Rect2(bar.position + Vector2(0, 2), Vector2(roundf(bar.size.x * cat.revived / Arena.REVIVE_TIME), 1)), color)


## What a view drawing a fight somewhere else stands up in it, as [depth, {more: thing}], drawn
## in turn by _draw_more; and what it lays flat on the ground first. The clearing has none.
func _more_standing(_standing: Array[Array]) -> void:
	pass


func _draw_more(_thing: Variant) -> void:
	pass


func _draw_underfoot() -> void:
	pass


## A bucket of water from the well, carried at his side.
func _draw_bucket(cat: Cat) -> void:
	var side := 5.0 if cat.facing.x >= 0.0 else -8.0
	var at := World.to_screen(cat.body.position, cat.body.height + 0.12) + Vector2(side, 0)
	draw_rect(Rect2(at, Vector2(4, 4)), Palette.OUTLINE)
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(2, 2)), Palette.BARK_LIGHT)
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(2, 1)), Palette.CLOTH_LIGHT)
	draw_rect(Rect2(at + Vector2(0, -2), Vector2(4, 1)), Palette.STEEL_DARK)


## Smoke hanging where the monkeys landed: a dithered cloud, thinning as it goes.
func _draw_smoke() -> void:
	for puff in arena.smoke:
		var center := World.to_screen(puff.position, 0.25)
		var radius := Arena.SMOKE_RADIUS * World.PIXELS_PER_METER
		var thick: float = clampf(puff.left / Arena.SMOKE_TIME, 0.0, 1.0)
		for y in range(-int(radius * 0.6), int(radius * 0.6), 2):
			for x in range(-int(radius), int(radius), 2):
				var share := Vector2(x / radius, y / (radius * 0.6)).length()
				if share > 1.0 or fmod(absf(x * 7.0 + y * 13.0 + puff.position.x * 31.0), 10.0) > thick * 10.0 * (1.0 - share * 0.5):
					continue
				draw_rect(Rect2(center + Vector2(x, y), Vector2(2, 2)), Palette.SMOKE if (x + y) % 4 else Palette.GRAY_FUR)


func _draw_shadow(thing: Variant) -> void:
	# What stands for good has its shadow drawn into its picture.
	if thing is Dictionary or thing is Obstacle:
		return
	if thing is Guardian:
		_draw_guardian_shadow(thing)
		return
	if thing is Giant:
		_draw_giant_shadow(thing)
		return
	if thing is Machine:
		World.snap_to(thing.body.position)
		_draw_machine_shadow(thing)
		World.unsnap()
		return
	if thing is Cage:
		var cage: Cage = thing
		if not cage.opened:
			draw_rect(Rect2(World.to_screen(cage.body.position) + Vector2(-12, -1), Vector2(24, 3)), Palette.GROUND_SHADOW)
		return
	# Anything with a body casts a shadow from it: a cat, a creature, salvage, a structure.
	_draw_body_shadow(thing if thing is Body else thing.body)


func _draw_body_shadow(body: Body) -> void:
	# A pixel ellipse on the ground, narrower the higher the body is.
	var width := roundi(body.radius * 2.0 * World.PIXELS_PER_METER * clampf(1.0 - body.height, 0.5, 1.0))
	var center := World.to_screen(body.position)
	draw_rect(Rect2(center + Vector2(-width / 2 + 1, -1), Vector2(maxi(width - 2, 1), 3)), Palette.GROUND_SHADOW)
	draw_rect(Rect2(center + Vector2(-width / 2, 0), Vector2(width, 1)), Palette.GROUND_SHADOW)


## The drone's net: rope in a diamond mesh inside its round rim, weighted at the edge, lit from the
## top left. Bundled, it's a knot of rope. Lying over what it caught, it twitches as they struggle.
func _draw_net(center: Vector2, radius: int, lying: bool) -> void:
	if radius <= 2:
		draw_rect(Rect2(center - Vector2(1, 1), Vector2(3, 3)), Palette.DRY_GRASS)
		draw_rect(Rect2(center - Vector2(1, 1), Vector2(1, 1)), Palette.BRASS_LIGHT)
		draw_rect(Rect2(center + Vector2(1, 1), Vector2(1, 1)), Palette.BARK)
		return
	var shift := Vector2.ZERO
	if lying:
		# A tug from under it now and then, this way or that.
		var beat := int(_clock * 7.0 + center.x * 0.37)
		shift = [Vector2.ZERO, Vector2(1, 0), Vector2.ZERO, Vector2(0, 1), Vector2.ZERO, Vector2(-1, 0)][beat % 6]
	var r := float(radius)
	for along: Vector2 in [Vector2(1, 1).normalized(), Vector2(1, -1).normalized()]:
		var across := along.orthogonal()
		var offset := -r + NET_MESH / 2.0
		while offset < r:
			var half := sqrt(r * r - offset * offset)
			var middle := center + shift + across * offset
			draw_line((middle - along * half).round(), (middle + along * half).round(), Palette.DRY_GRASS)
			offset += NET_MESH
	# The rim: lit along its top left, in shade along its bottom right, and its weights.
	draw_arc(center, r, PI * 0.75, PI * 1.75, 16, Palette.BRASS_LIGHT)
	draw_arc(center, r, PI * -0.25, PI * 0.75, 16, Palette.BARK_LIGHT)
	for weight in 6:
		var at := (center + Vector2.from_angle(TAU * weight / 6.0 + 0.3) * r).round()
		draw_rect(Rect2(at - Vector2(1, 1), Vector2(2, 2)), Palette.STEEL_DARK)


## One of the restless spirits, off one sheet for all of them: a wisp flickering, the rest
## stepping as they go. A pocong knocked flat lies on its back; a tuyul carrying salvage holds it
## over his head.
func _draw_spirit(creature: Creature) -> void:
	if _spirit_sheet.is_empty():
		for kind: String in SpiritArt.HORDE:
			_spirit_first[kind] = _spirit_arts.size()
			for art: String in SpiritArt.HORDE[kind]:
				_spirit_arts.append(art)
		_spirit_sheet = Sprites.sheet(_spirit_arts)
	var kind := creature.kind
	var frames: int = SpiritArt.HORDE[kind].size()
	var frame := 0
	if kind == "wisp":
		frame = (int(_clock * 8.0) + absi(hash(creature)) % 2) % frames
	elif frames > 1:
		frame = _frame(creature, RAT_STRIDE * 1.5) % frames
	var left := creature.body.velocity.x < 0.0 if kind != "tuyul" else false
	var flat := creature.tripped()
	var region: Rect2 = _spirit_sheet.regions["%d|%s|%s" % [_spirit_first[kind] + frame, left, flat]]
	var feet: Vector2 = SpiritArt.FEET[kind]
	if left:
		feet.x = region.size.x - 1 - feet.x
	if flat:
		feet.y = region.size.y - 1 - feet.y
	var corner := World.to_screen(creature.body.position, creature.body.height) - feet
	draw_texture_rect_region(_spirit_sheet.texture, Rect2(corner, region.size), region)
	if creature.carrying > 0:
		var texture := Sprites.lit(Sprites.SALVAGE[0])
		draw_texture(texture, corner + Vector2(region.size.x / 2 - 2, -texture.get_height()))


## The Great Tiger: walking, crouched, in the air, or lying down, a picture each, facing the way it
## goes. With a paw raised for a swipe, it's lifted off the ground a little at the front.
func _draw_guardian(guardian: Guardian) -> void:
	var pose := "walk_%d" % (int(_walked.get(guardian, 0.0) / 0.9) % 2)
	match guardian.move:
		Guardian.Move.CROUCHING, Guardian.Move.GATHERING: pose = "crouch"
		Guardian.Move.POUNCING: pose = "pounce"
		Guardian.Move.LYING: pose = "lying"
		Guardian.Move.ROARING, Guardian.Move.RAISING, Guardian.Move.SWIPING: pose = "walk_0"
	var left := guardian.facing.x < 0.0
	var texture := Sprites.lit(SpiritArt.TIGER[pose], left)
	var feet := SpiritArt.TIGER_FEET
	if left:
		feet.x = texture.get_width() - 1 - feet.x
	var rearing := 2.0 if guardian.move in [Guardian.Move.RAISING, Guardian.Move.ROARING] else 0.0
	draw_texture(texture, World.to_screen(guardian.body.position, guardian.body.height) - feet - Vector2(0, rearing))
	# The fight on him: fur singed and cut. A spirit doesn't bleed.
	# A cut shows pale against the stripes, a scar; fire singes the fur dark.
	var middle := World.to_screen(guardian.body.position, guardian.body.height) + Vector2(0, -17.0 - rearing)
	for mark: Dictionary in _wear.of(guardian):
		var shown := {"kind": "scorch" if mark.kind in ["scorch", "blast"] else "scar", "angle": mark.angle}
		_draw_wear_mark((middle + Vector2(mark.off * 2.0, (mark.along - 0.5) * 4.0)).floor(), shown, true, Vector2.LEFT, false)
	if guardian.move == Guardian.Move.ROARING:
		# The roar going out: rings widening off it.
		var ring := 1.0 - guardian.move_for / Guardian.ROAR_TIME
		draw_arc(World.to_screen(guardian.body.position, 0.6), 10.0 + ring * Guardian.ROAR_REACH * World.PIXELS_PER_METER * 0.5, 0.0, TAU, 32, Palette.CREAM, 1.0)
	if guardian.afflictions.has("burn"):
		_draw_flames(guardian.body.position, 0.8, 8)


## Its shadow, wide and low, smaller the higher it leaps; and the warnings: where a pounce will land,
## marked while it crouches, and the sweep of a raised paw.
func _draw_guardian_shadow(guardian: Guardian) -> void:
	var width := roundi(48.0 * clampf(1.0 - guardian.body.height * 0.3, 0.5, 1.0))
	var center := World.to_screen(guardian.body.position)
	draw_rect(Rect2(center + Vector2(-width / 2 + 2, -2), Vector2(width - 4, 5)), Palette.GROUND_SHADOW)
	draw_rect(Rect2(center + Vector2(-width / 2, -1), Vector2(width, 3)), Palette.GROUND_SHADOW)
	if guardian.move == Guardian.Move.CROUCHING or guardian.move == Guardian.Move.POUNCING:
		var landing := World.to_screen(guardian.pounce_to)
		var radius := Guardian.POUNCE_CRUSH * World.PIXELS_PER_METER
		var angle := 0.0
		while angle < TAU:
			draw_rect(Rect2(landing + Vector2(cos(angle) * radius, sin(angle) * radius * 0.5), Vector2.ONE), Palette.HI_VIS)
			angle += 0.12
	if guardian.move == Guardian.Move.RAISING:
		var angle := guardian.sweep_center - Guardian.SWIPE_ARC * 0.5
		while angle <= guardian.sweep_center + Guardian.SWIPE_ARC * 0.5:
			for reach in [Guardian.SWIPE_REACH, Guardian.SWIPE_REACH * 0.6]:
				draw_rect(Rect2(World.to_screen(guardian.body.position + Vector2.from_angle(angle) * reach), Vector2.ONE), Palette.HI_VIS)
			angle += 0.07


## Whether a kind of creature is drawn off the rats' sheet: everything but the Baron, the Chairman,
## the dogs and the spirits. Asked once a kind, since the horde asks it for every one, every frame.
var _plain_kinds := {}


func _plain(kind: String) -> bool:
	var plain: Variant = _plain_kinds.get(kind)
	if plain == null:
		plain = not kind in ["rat_baron", "chairman", "dog"] and not SpiritArt.HORDE.has(kind)
		_plain_kinds[kind] = plain
	return plain


## One of the horde off the rats' sheet: the rat, its rank, and what's afflicting it.
func _draw_plain(creature: Creature) -> void:
	var tripped := creature.tripped()
	_draw_rat(creature.body, _frame(creature, RAT_STRIDE), tripped)
	_draw_rank(creature)
	# Knocked down, it's dazed: stars over it, afflicted or not.
	if tripped or not creature.afflictions.is_empty():
		_draw_afflictions(creature, creature.body.height + creature.body.tall, tripped, 3)


## The rats' sheet, and the one flashed white for a hit, looked up once; and where each picture is
## on them, by stride, the way it faces and whether it's fallen, so a rat's drawing asks nothing
## it has to work out.
var _rat_sheet := {}
var _rat_flashed := {}
var _rat_regions: Array[Rect2] = []


func _picture_rats() -> void:
	_rat_sheet = Sprites.sheet(Sprites.RAT_STRIDES)
	_rat_flashed = Sprites.sheet(Sprites.flashed(Sprites.RAT_STRIDES))
	for frame in Sprites.RAT_STRIDES.size():
		for facing_left in [false, true]:
			for fallen in [false, true]:
				_rat_regions.append(_rat_sheet.regions["%d|%s|%s" % [frame, facing_left, fallen]])


func _draw_rat(body: Body, frame: int, fallen: bool) -> void:
	var facing_left := body.velocity.x < 0.0
	# The fallen lie belly up. Every rat comes off the one sheet, so the horde is drawn together.
	if _rat_regions.is_empty():
		_picture_rats()
	var sheet: Dictionary = _rat_flashed if not fallen and not _hit_spots.is_empty() and _just_hit(body.position) else _rat_sheet
	var region: Rect2 = _rat_regions[frame * 4 + (2 if facing_left else 0) + (1 if fallen else 0)]
	var feet := Sprites.RAT_FEET
	if facing_left:
		feet.x = region.size.x - 1 - feet.x
	var corner := World.to_screen(body.position, body.height) - feet - Vector2(0, 0 if fallen else Sprites.RAT_LIFT[frame])
	draw_texture_rect_region(sheet.texture, Rect2(corner, region.size), region)


## The Free Float's ranks, over a rat: a torchbearer's lit torch, held up; a foreman's hard hat and
## the hi-vis vest over his back.
func _draw_rank(creature: Creature) -> void:
	if creature.tripped() or not creature.kind in ["torchbearer", "foreman"]:
		return
	var way := -1.0 if creature.body.velocity.x < 0.0 else 1.0
	var top := World.to_screen(creature.body.position, creature.body.height + creature.body.tall).floor()
	if creature.kind == "torchbearer":
		var hand := top + Vector2(2.0 * way, -1)
		draw_rect(Rect2(hand, Vector2(1, 3)), Palette.BARK)
		draw_rect(Rect2(hand + Vector2(0, -2), Vector2(1, 2)), Palette.SPARK)
		if fmod(_clock, 0.3) < 0.15:
			draw_rect(Rect2(hand + Vector2(-1 if way > 0 else 1, -2), Vector2.ONE), Palette.HI_VIS)
	else:
		draw_rect(Rect2(top + Vector2(-2, 1), Vector2(4, 2)), Palette.HI_VIS)
		draw_rect(Rect2(top + Vector2(-1, -1), Vector2(3, 1)), Palette.BRASS_LIGHT)
		draw_rect(Rect2(top + Vector2(-2, 0), Vector2(5, 1)), Palette.BRASS)


## A dog: galloping, or bunched low before a lunge, or fallen on its back.
func _draw_dog(body: Body, frame: int, fallen: bool, crouching: bool) -> void:
	var facing_left := body.velocity.x < 0.0
	if _dog_arts.is_empty():
		for index in 4:
			_dog_arts.append(Sprites.dog_art(index))
	var sheet := Sprites.sheet(Sprites.flashed(_dog_arts) if not fallen and _just_hit(body.position) else _dog_arts)
	var region: Rect2 = sheet.regions["%d|%s|%s" % [(2 if crouching else frame) % 4, facing_left, fallen]]
	var feet := Sprites.DOG_FEET
	if facing_left:
		feet.x = region.size.x - 1 - feet.x
	var corner := World.to_screen(body.position, body.height) - feet
	if crouching:
		# Down on its haunches: the warning before the leap.
		corner.y += 4
	elif not fallen:
		corner.y -= Sprites.DOG_LIFT[frame]
	draw_texture_rect_region(sheet.texture, Rect2(corner, region.size), region)


## Remains crumbling away, a few more pixels gone each stage.
func _draw_remains(remains: Dictionary) -> void:
	var body: Body = remains.body
	var stage := clampi(int((1.0 - remains.left / Arena.FADE_TIME) * Sprites.STAGES), 0, Sprites.STAGES - 1) + 1
	var art: String = Sprites.dog_art(1) if body.kind == "dog" else Sprites.RAT_STRIDES[0]
	var texture := Sprites.crumbled(art, stage, false, true)
	draw_texture(texture, _rat_corner(body, texture, false))


func _rat_corner(body: Body, texture: Texture2D, facing_left: bool) -> Vector2:
	var feet := Sprites.RAT_FEET
	if facing_left:
		feet.x = texture.get_width() - 1 - feet.x
	return World.to_screen(body.position, body.height) - feet


func _draw_cat(cat: Cat) -> void:
	var feet := World.to_screen(cat.body.position, cat.body.height)
	var top_left := feet - Sprites.CAT_FEET
	if cat.downed or not cat.alive():
		# Down: on his back, paws in the air, until a crewmate gets him up.
		draw_texture(Sprites.lit(Sprites.coat(Sprites.cat_body_art("side", 0), cat.coat, "side"), cat.facing.x < 0.0, true), top_left + Vector2(0, 4))
		return
	if cat.dodging_for > 0.0:
		# Tucked into the roll.
		top_left.y += 3.0
	var facing := Sprites.cat_view(cat.facing)
	var view: String = facing[0]
	var flip: bool = facing[1]
	var frame := _frame(cat, CAT_STRIDE)
	var holds := _pose_holds(cat, view, flip, frame, top_left)
	for hold in holds:
		if hold.behind:
			_draw_hold(hold)
	_draw_pack(cat, view, flip, top_left, "behind")
	var body_art := Sprites.coat(Sprites.cat_body_art(view, frame, Sprites.FEET.get(cat.gear.get("feet", ""), ""), Sprites.PAWS.get(cat.gear.get("paws", ""), "")), cat.coat, view)
	draw_texture(Sprites.lit(body_art, flip), top_left)
	var worn_on_body: String = cat.gear.get("body", "")
	if Sprites.BODIES.has(worn_on_body):
		draw_texture(Sprites.lit(Sprites.BODIES[worn_on_body][view], flip), top_left)
	if cat.coat == "tompel" and Sprites.TOMPEL_COLLAR.has(view):
		# His own collar, always: red, white-dotted, with a little bell. What he wears at his neck
		# goes over it.
		draw_texture(Sprites.lit(Sprites.TOMPEL_COLLAR[view], flip), top_left)
	for slot in ["neck", "waist", "eyes"]:
		var item: String = cat.gear.get(slot, "")
		if Sprites.WORN.has(item):
			draw_texture(Sprites.lit(Sprites.WORN[item][view], flip), top_left)
	if cat.charm != null and CHARM_AT.has(view):
		# The charm at his collar: a sliver of carved bone, beside where a bell would hang.
		var spot: Vector2 = CHARM_AT[view]
		if flip:
			spot.x = CAT_WIDTH - 1 - spot.x
		draw_rect(Rect2(top_left + spot, Vector2(1, 2)), Palette.CREAM)
		draw_rect(Rect2(top_left + spot + Vector2(0, 2), Vector2.ONE), Palette.OUTLINE)
	_draw_pack(cat, view, flip, top_left, "over")
	var hat: String = cat.gear.get("head", "")
	if Sprites.HATS.has(hat):
		draw_texture(Sprites.lit(Sprites.HATS[hat]), top_left + Sprites.cat_anchor(view, flip, "head"))
	for hold in holds:
		if not hold.behind:
			_draw_hold(hold)
	# Hurt: his body flickers red over everything he wears, on, off, on.
	var hurt: float = _hurt.get(cat, 0.0)
	if hurt > 0.0 and int(hurt / (HURT_TIME / 3.0)) % 2 == 0:
		draw_texture(Sprites.lit(Sprites.hurt(body_art), flip), top_left)
	# A weapon just taken: a glint, a little cross of light, runs along it from grip to tip.
	var glint: float = _glint.get(cat, 0.0)
	if glint > 0.0:
		for hold in holds:
			if hold.weapon == null or (hold.drawing as Dictionary).is_empty():
				continue
			var drawing: Dictionary = hold.drawing
			var size: Vector2 = (drawing.texture as Texture2D).get_size()
			var along := 1.0 - glint / GLINT_TIME
			var spot: Vector2 = (hold.at - drawing.grip + Vector2(size.x * along, size.y / 2.0)).floor()
			draw_rect(Rect2(spot - Vector2(2, 0), Vector2(5, 1)), Palette.OFF_WHITE)
			draw_rect(Rect2(spot - Vector2(0, 2), Vector2(1, 5)), Palette.OFF_WHITE)
			draw_rect(Rect2(spot, Vector2.ONE), Palette.SPARK)


## The machine's shadow, its footprint on the ground; and while the boom swings out to bite, the
## head's shadow where it will come down, rimmed in hi-vis: the warning, like a boot's.
func _draw_machine_shadow(machine: Machine) -> void:
	if machine is Helicopter:
		# A shadow far below, smaller the higher it flies; its strafe marked on the ground.
		var shrink := clampf(1.0 - machine.body.height * 0.15, 0.5, 1.0)
		draw_colored_polygon(_footprint(machine, machine.body.position, machine.length * shrink, machine.width * shrink, 0.0), Palette.GROUND_SHADOW)
		if machine.state == Machine.State.AIMING:
			_draw_warning_strip(machine.strafe_from, machine.strafe_to, Helicopter.STRAFE_WIDTH * 2.0)
		return
	var corners := _footprint(machine, machine.body.position, machine.length + 0.2, machine.width + 0.2, 0.0)
	draw_colored_polygon(corners, Palette.GROUND_SHADOW)
	if machine is LoggingTruck and machine.state == Machine.State.AIMING:
		var line: PackedVector2Array = machine.charge_line()
		_draw_warning_strip(line[0], line[1], machine.width)
		return
	if machine is Bulldozer and machine.state == Machine.State.AIMING:
		_draw_warning_strip(machine.point(machine.length * 0.5, 0.0), machine.point(machine.length * 0.5 + Bulldozer.RAM_LENGTH, 0.0), machine.width + 0.4)
		return
	if machine is LogLoader and (machine.state == Machine.State.AIMING or machine.log_flying > 0.0):
		var center := World.to_screen(machine.bite_at)
		var across := LogLoader.SLAM_RADIUS * World.PIXELS_PER_METER
		var angle := 0.0
		while angle < TAU:
			draw_rect(Rect2((center + Vector2(cos(angle) * across, sin(angle) * across * 0.5)).round(), Vector2.ONE), Palette.HI_VIS)
			angle += 0.18
		return
	if machine.state in [Machine.State.AIMING, Machine.State.BITING]:
		var share := 1.0 - (machine.state_for / Machine.AIM_TIME if machine.state == Machine.State.AIMING else 0.0)
		# The shadow grows as the head closes in over him; its rim is dotted, like the saw's arc.
		var center := World.to_screen(machine.bite_at)
		var across := Machine.JAW_RADIUS * World.PIXELS_PER_METER * lerpf(0.6, 1.0, share)
		var down := across * 0.5
		for row in range(-int(down), int(down) + 1):
			var half := roundf(across * sqrt(maxf(1.0 - pow(row / down, 2.0), 0.0)))
			draw_rect(Rect2(center + Vector2(-half, row), Vector2(half * 2.0 + 1.0, 1)), Palette.GROUND_SHADOW)
		var angle := 0.0
		while angle < TAU:
			draw_rect(Rect2((center + Vector2(cos(angle) * (across + 1.0), sin(angle) * (down + 1.0))).round(), Vector2.ONE), Palette.HI_VIS)
			angle += 0.22


## A feller buncher, as boxes projected the way the scene is: two tracks, the deck over them, the
## engine housing behind and the cab in front, then the boom out to its head. Each box shows the
## faces turned toward the viewer, its left faces lit and its right ones shaded, light coming from
## the top left, and draws far to near. The treads step with the ground the tracks have run.
func _draw_machine(machine: Machine) -> void:
	var parts: Array[Dictionary] = []
	for across in [-0.75, 0.75]:
		parts.append({"box": [machine.point(0.0, across), Machine.LENGTH, 0.5, 0.0, 0.5], "colors": [Palette.STEEL, Palette.STEEL_DARK, Palette.STEEL_DARK], "treads": true})
	parts.append({"box": [machine.point(0.0, 0.0), 2.6, 1.7, 0.5, 1.05], "colors": [Palette.BRASS_LIGHT, Palette.BRASS, Palette.LEATHER_LIGHT], "stripes": true})
	parts.append({"box": [machine.point(-0.85, 0.0), 0.9, 1.5, 1.05, 1.6], "colors": [Palette.BRASS_LIGHT, Palette.BRASS, Palette.LEATHER_LIGHT]})
	parts.append({"box": [machine.point(-1.05, 0.5), 0.15, 0.15, 1.6, 2.0], "colors": [Palette.OUTLINE, Palette.STEEL_DARK, Palette.STEEL_DARK]})
	parts.append({"box": [machine.point(0.45, -0.35), 1.0, 0.95, 1.05, 2.0], "colors": [Palette.BRASS_LIGHT, Palette.STEEL_LIGHT, Palette.STEEL], "cab": true})
	# Lower boxes first, so what sits on the deck draws over it; at the same level, far to near.
	for part in parts:
		part.depth = float(part.box[3]) * 100.0 + (part.box[0] as Vector2).y
	parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.depth < b.depth)
	var boom_drawn := false
	var root_depth := 105.0 + machine.root().y
	for part in parts:
		# The boom rises from the deck's front: it draws among what's on the deck, by depth.
		if not boom_drawn and part.depth > root_depth:
			_draw_boom(machine)
			boom_drawn = true
		var face := _box(machine, part.box, part.colors, part.get("treads", false), part.get("cab", false), part.get("stripes", false))
		if part.get("cab", false) and machine.standing() and not face.is_empty():
			# The operator, in hi-vis, behind the glass of the face turned toward the viewer.
			var seat := World.to_screen(face.ground, 1.5)
			draw_rect(Rect2(seat + Vector2(-2, -5), Vector2(4, 4)), Palette.SKIN)
			draw_rect(Rect2(seat + Vector2(-3, -1), Vector2(6, 5)), Palette.HI_VIS)
			_crack_the_glass(machine, seat)
	if not boom_drawn:
		_draw_boom(machine)


## The boom from its root on the deck, up over an elbow and down to the head; the head with its
## saw disc and its jaws, open as it swings and shut once it's bitten; and the hydraulic joint on
## top, its hoses red, flashing while it's open to hits.
func _draw_boom(machine: Machine) -> void:
	var root := World.to_screen(machine.root(), Machine.ROOT_HEIGHT)
	var top := machine.head_height + 0.6
	var elbow_ground := machine.root().lerp(machine.head, 0.45)
	var elbow := World.to_screen(elbow_ground, maxf(Machine.ROOT_HEIGHT, top) + 0.5)
	var head_top := World.to_screen(machine.head, top)
	_thick(root, elbow, 5, Palette.BRASS, 0.0)
	_thick(elbow, head_top, 4, Palette.BRASS, 0.0)
	# The hydraulic ram along the boom's back.
	_thick(root + Vector2(0, -3), elbow + Vector2(0, -3), 2, Palette.STEEL_LIGHT, 0.0)
	var head_bottom := World.to_screen(machine.head, machine.head_height)
	_thick(head_top, head_bottom + Vector2(0, -3), 8, Palette.STEEL_DARK, 0.0)
	var shut := machine.state in [Machine.State.STUCK] or not machine.standing()
	var spread := 3 if shut else 9
	for side in [-1, 1]:
		_thick(head_bottom + Vector2(side * 3, -4), head_bottom + Vector2(side * spread, 0), 2, Palette.STEEL, 0.0)
	draw_rect(Rect2(head_bottom + Vector2(-4, -1), Vector2(8, 2)), Palette.STEEL_LIGHT)
	var joint := head_top + Vector2(0, -2)
	draw_rect(Rect2(joint - Vector2(3, 2), Vector2(6, 4)), Palette.OUTLINE)
	draw_rect(Rect2(joint - Vector2(2, 1), Vector2(4, 2)), Palette.SCARF_RED)
	if machine.exposed() and int(_clock * 8.0) % 2 == 0:
		draw_rect(Rect2(joint - Vector2(4, 3), Vector2(8, 6)), Palette.SPARK, false, 1.0)


## One box of the machine: [center over the ground, length along its heading, width across,
## bottom, top], in colors [top, lit side, shaded side]. Returns the face most turned toward the
## viewer, as {ground: its middle over the ground}, or nothing if none shows.
func _box(machine: Machine, box: Array, colors: Array, treads := false, glazed := false, striped := false) -> Dictionary:
	var center: Vector2 = box[0]
	var bottom: float = box[3]
	var top: float = box[4]
	var ground := _footprint_ground(machine, center, box[1], box[2])
	var nearest := {}
	var nearest_y := 0.001
	for index in 4:
		var a: Vector2 = ground[index]
		var b: Vector2 = ground[(index + 1) % 4]
		var outward := (a + b) / 2.0 - center
		# Only the faces turned toward the viewer show.
		if outward.y <= 0.001:
			continue
		if outward.normalized().y > nearest_y:
			nearest_y = outward.normalized().y
			nearest = {"ground": (a + b) / 2.0}
		var face := PackedVector2Array([World.to_screen(a, bottom), World.to_screen(b, bottom), World.to_screen(b, top), World.to_screen(a, top)])
		var color: Color = colors[1] if outward.x < 0.0 else colors[2]
		draw_colored_polygon(face, color)
		_detail_face(a, b, bottom, top, color, glazed, striped)
		draw_polyline(face + PackedVector2Array([face[0]]), Palette.OUTLINE)
	var lid := PackedVector2Array()
	for point in ground:
		lid.append(World.to_screen(point, top))
	draw_colored_polygon(lid, colors[0])
	draw_polyline(lid + PackedVector2Array([lid[0]]), Palette.OUTLINE)
	if treads:
		var along := machine.facing()
		var across := along.orthogonal() * (float(box[2]) * 0.5)
		var spacing := 0.25
		var shift := fposmod(machine.tracks_run, spacing)
		var offset := -float(box[1]) * 0.5 + shift
		while offset < float(box[1]) * 0.5:
			var at := center + along * offset
			draw_line(World.to_screen(at - across, top), World.to_screen(at + across, top), Palette.STEEL_DARK)
			offset += spacing
	return nearest


## What's on a face of a machine besides its paint: a lit edge along its top, where the light from
## the top left catches it; a seam across a tall one; glass in a cab, dark with a glint; and on the
## hull, the company's hazard stripes, hi-vis and graphite, along its foot.
const STRIPE_LENGTH := 0.22
const STRIPE_HEIGHT := 0.12


func _detail_face(a: Vector2, b: Vector2, bottom: float, top: float, color: Color, glazed: bool, striped: bool) -> void:
	var at := func(along: float, height: float) -> Vector2: return World.to_screen(a.lerp(b, along), height).round()
	var tones: Array = Palette.TONES.get(color, [])
	if not tones.is_empty():
		draw_line(at.call(0.0, top) + Vector2(0, 1), at.call(1.0, top) + Vector2(0, 1), tones[0])
		if top - bottom >= 0.45 and not glazed:
			var middle := (bottom + top) / 2.0
			draw_line(at.call(0.06, middle), at.call(0.94, middle), tones[1])
	if glazed:
		var low := lerpf(bottom, top, 0.4)
		var high := top - 0.1
		var glass := PackedVector2Array([at.call(0.15, low), at.call(0.85, low), at.call(0.85, high), at.call(0.15, high)])
		draw_colored_polygon(glass, Palette.STEEL_DARK)
		draw_polyline(glass + PackedVector2Array([glass[0]]), Palette.OUTLINE)
		draw_line(at.call(0.25, low + 0.05), at.call(0.4, high - 0.05), Palette.STEEL_LIGHT)
	if striped:
		var length := a.distance_to(b)
		var count := maxi(roundi(length / STRIPE_LENGTH), 1)
		for index in count:
			var from := float(index) / count
			var to := float(index + 1) / count
			var band := PackedVector2Array([at.call(from, bottom), at.call(to, bottom), at.call(to, bottom + STRIPE_HEIGHT), at.call(from, bottom + STRIPE_HEIGHT)])
			draw_colored_polygon(band, Palette.HI_VIS if index % 2 == 0 else Palette.GRAPHITE)


func _footprint_ground(machine: Machine, center: Vector2, length: float, width: float) -> Array[Vector2]:
	var along := machine.facing() * length * 0.5
	var across := machine.facing().orthogonal() * width * 0.5
	return [center + along + across, center + along - across, center - along - across, center - along + across]


func _footprint(machine: Machine, center: Vector2, length: float, width: float, height: float) -> PackedVector2Array:
	var corners := PackedVector2Array()
	for point in _footprint_ground(machine, center, length, width):
		corners.append(World.to_screen(point, height))
	return corners


## Exhaust out of the stack while it works: thicker and darker once it's broken, then thinning out.
func _exhaust(machine: Machine, delta: float) -> void:
	var working := machine.standing()
	var share := machine.health / maxf(machine.most_health, 0.001)
	# Running, it smokes more and darker the worse it's hurt; broken, black, thinning as it burns out.
	var rate := 14.0 * clampf(1.0 - machine.broken_for / 20.0, 0.0, 1.0)
	var color := Palette.BURNT
	if working:
		rate = 6.0 if share > 0.7 else (12.0 if share > 0.4 else 22.0)
		color = Palette.SMOKE if share > 0.4 else (Palette.GRAPHITE if share > BURNS_BELOW else Palette.BURNT)
	var stack := _stack(machine)
	if randf() < rate * delta:
		# Hurt, it pours out thick: bigger puffs, grey among the black so they show on the jungle.
		var thick := not working or share <= 0.4
		_droplets.append({
			"position": stack[0], "height": stack[1], "rise": randf_range(0.4, 1.0),
			"velocity": Vector2(randf_range(-0.2, 0.2), randf_range(-0.3, -0.1)),
			"color": (Palette.SMOKE if randf() < 0.4 else color) if thick else color, "stains": false, "floats": true,
			"life": randf_range(1.0, 2.0) * (1.6 if thick else 1.0), "size": Vector2(2, 2) if thick else Vector2.ONE,
		})
	# Badly hurt and still going, it throws sparks off its hull now and then.
	if working and share <= 0.4 and randf() < 3.0 * delta:
		var hull := Wear.hull(machine)
		_droplets.append({
			"position": machine.point(hull.along + randf_range(-0.4, 0.4) * hull.length, randf_range(-0.4, 0.4) * hull.width),
			"height": hull.top + machine.body.height, "rise": randf_range(0.8, 1.6),
			"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0), "color": Palette.SPARK, "stains": false,
		})


## Where a machine's smoke comes out, as [point on the ground, height]: its exhaust stack, the
## truck's cab roof, or the helicopter's engine.
func _stack(machine: Machine) -> Array:
	if machine is Helicopter:
		return [machine.point(-0.3, 0.0), machine.body.height + 1.25]
	if machine is LoggingTruck:
		return [machine.point(1.4, 0.5), 1.9]
	if machine is LogLoader or machine is Bulldozer:
		return [machine.point(-machine.length * 0.35, machine.width * 0.25), 2.05]
	return [machine.point(-1.05, 0.5), 2.05]


## A machine's marks, where they show, and fire once it's badly hurt or broken: on its engine
## while it's going, all over the wreck for a while after.
func _draw_machine_wear(machine: Machine) -> void:
	var lifted := machine.body.height
	# A truck tipped over and a helicopter down on its side aren't the shape their marks were on.
	if machine.standing() or not (machine is LoggingTruck or machine is Helicopter):
		for mark: Dictionary in _wear.of(machine):
			if Wear.shows(machine, mark):
				var forward := machine.facing()
				var face: Vector2 = mark.face
				var out := forward * face.x + forward.orthogonal() * face.y
				_draw_wear_mark(World.to_screen(machine.point(mark.along, mark.across), mark.up + lifted).floor(), mark, false,
					Vector2(out.x, out.y * 0.5).normalized() if face != Vector2.ZERO else Vector2.UP)
	var hull := Wear.hull(machine)
	var share := machine.health / maxf(machine.most_health, 0.001)
	if machine.standing() and share < BURNS_BELOW:
		_draw_fire(machine.point(hull.along - hull.length * 0.25, hull.width * 0.1), hull.top + lifted, 13)
	elif not machine.standing() and machine.broken_for < WRECK_BURNS:
		var dying := 1.0 - machine.broken_for / WRECK_BURNS
		for spot in [-0.3, 0.05, 0.3]:
			_draw_fire(machine.point(hull.along + hull.length * spot, hull.width * 0.15 * signf(spot)), hull.top * 0.7 + lifted, maxi(roundi(11.0 * dying), 3))


## A cab's glass cracked once the machine's half gone: a star of cracks off one side of the
## operator, more as it gets worse.
func _crack_the_glass(machine: Machine, seat: Vector2) -> void:
	var share := machine.health / maxf(machine.most_health, 0.001)
	if share >= 0.5:
		return
	var center := seat + Vector2(4, -6)
	var arms := 3 if share >= BURNS_BELOW else 5
	for arm in arms:
		var way := Vector2.from_angle(TAU * arm / arms + 0.4)
		for step in range(1, 4):
			draw_rect(Rect2((center + way * step).round(), Vector2.ONE), Palette.OFF_WHITE if step < 3 else Palette.STEEL_LIGHT)
	draw_rect(Rect2(center, Vector2.ONE), Palette.OFF_WHITE)


## A fire burning on something: tongues of flame, tallest in the middle, flickering, red at the
## root, then orange and yellow, sparks at the tips. Palette pixels, like every effect.
func _draw_fire(at: Vector2, height: float, width: int) -> void:
	var base := World.to_screen(at, height).floor()
	var half := width / 2
	# What it's burning on, scorched black under it, so the flames show on any paint.
	draw_rect(Rect2(base + Vector2(-half - 1, -1), Vector2(width + 2, 3)), Palette.BURNT)
	draw_rect(Rect2(base + Vector2(-half, -2), Vector2(width, 1)), Palette.GRAPHITE)
	for x in range(-half, half + 1):
		var flicker := (int(_clock * 11.0) + x * 5 + absi(int(at.x * 7.0))) % 4
		var tall := int((width * 0.9 + flicker * 2.0) * (1.0 - absf(x) / (half + 1.0)) + 1.5)
		for y in tall:
			var color := Palette.SCARF_RED
			if y < maxi(tall / 4, 1) or x == -half or x == half:
				color = Palette.SCARF_RED
			elif y >= tall - 1:
				color = Palette.SPARK if flicker % 2 == 0 else Palette.BRASS_LIGHT
			elif y >= tall * 3 / 4:
				color = Palette.BRASS_LIGHT
			else:
				color = Palette.HI_VIS
			draw_rect(Rect2(base + Vector2(x, -y - 1), Vector2.ONE), color)


## A machine breaking: a burst of black smoke and sparks, its pieces thrown off to come down where
## they come down and lie there, scorched ground round it, and its hull blackened as it burns out.
func _break_up(machine: Machine) -> void:
	var hull := Wear.hull(machine)
	var middle := machine.point(hull.along, 0.0)
	var height: float = hull.top + machine.body.height
	for index in 36:
		_droplets.append({
			"position": middle + Vector2.from_angle(randf() * TAU) * randf() * 0.6, "height": height * randf_range(0.4, 1.0),
			"rise": randf_range(0.6, 1.6), "velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.2),
			"color": Palette.BURNT if index % 3 else Palette.GRAPHITE, "stains": false, "floats": true, "life": randf_range(1.6, 3.0),
		})
	for index in 18:
		_droplets.append({
			"position": middle, "height": height, "rise": randf_range(1.0, 3.0),
			"velocity": Vector2.from_angle(randf() * TAU) * randf_range(1.0, 3.5), "color": Palette.SPARK if index % 2 else Palette.HI_VIS, "stains": false,
		})
	var paint: Array = PAINT.get(machine.kind, [Palette.STEEL, Palette.STEEL_DARK])
	for index in 9:
		_droplets.append({
			"position": middle + Vector2.from_angle(randf() * TAU) * 0.4, "height": height, "rise": randf_range(2.0, 4.0),
			"velocity": Vector2.from_angle(randf() * TAU) * randf_range(1.2, 3.0), "color": paint[index % paint.size()],
			"stains": false, "mark": "piece", "lies_for": LIES_FOR, "size": [Vector2(2, 1), Vector2(3, 2), Vector2(2, 2)][index % 3],
		})
	_mark(machine.body.position, 0.0, "scorch", Vector2(hull.length * 0.6, 0.0), 40.0)
	_wear.burn_out(machine)


## Each machine's own paint, for the pieces it throws when it breaks.
const PAINT := {
	"feller_buncher": [Palette.BRASS, Palette.STEEL, Palette.STEEL_DARK],
	"log_loader": [Palette.HI_VIS, Palette.SCARF_RED, Palette.STEEL],
	"logging_truck": [Palette.HI_VIS, Palette.STEEL_DARK, Palette.BARK_LIGHT],
	"bulldozer": [Palette.BRASS_LIGHT, Palette.STEEL, Palette.STEEL_DARK],
	"helicopter": [Palette.CREAM, Palette.HI_VIS, Palette.STEEL],
}


## A giant's marks on his vest, along it from hip to shoulder however he's standing or fallen.
func _draw_giant_wear(giant: Giant) -> void:
	if giant.fallen_for > Arena.FELLED_LASTS - 1.5:
		return
	var hip := _giant_point(giant, 0.0, 0.95, 0.0)
	var shoulder := _giant_point(giant, 0.0, 1.38, 0.0)
	var up := shoulder - hip
	var across := up.normalized().orthogonal() if up.length() > 1.0 else Vector2.RIGHT
	for mark: Dictionary in _wear.of(giant):
		var from: Vector2 = mark.get("from", Vector2.ZERO)
		_draw_wear_mark((hip.lerp(shoulder, mark.along) + across * mark.off).floor(), mark, true,
			Vector2(from.x, from.y * 0.5).normalized() if from != Vector2.ZERO else Vector2.LEFT)


## His hard hat knocked off once he's badly hurt, or as he goes down: thrown off his head, it
## comes down where it comes down and lies there.
func _knock_the_hat_off_when_due(giant: Giant) -> void:
	if giant is Guardian or _hatless.has(giant):
		return
	if giant.standing() and giant.health > giant.most_health * HAT_OFF:
		return
	_hatless[giant] = true
	var falling := giant.fall_direction if not giant.standing() else Vector2.from_angle(randf() * TAU)
	_droplets.append({
		"position": _giant_ground(giant, 0.0, 1.68, 0.02), "height": 1.68 * cos(giant.fall_angle), "rise": randf_range(1.6, 2.4),
		"velocity": falling * randf_range(0.8, 1.6), "color": _hat_color(giant), "stains": false,
		"mark": "piece", "lies_for": LIES_FOR, "size": Vector2(5, 2),
	})


func _hat_color(giant: Giant) -> Color:
	if giant.kind == "handler":
		return Palette.CLOTH_SHADOW
	return Palette.LEAF_LIGHT if giant.kind == "planter" else Palette.BRASS_LIGHT


## One mark: on a machine's paint, bare steel where it's cut or dented, a dark hole lit at its
## lower edge where a round went in, soot where it burned; on cloth, a tear showing skin, a hole,
## dirt, soot. What stuck in it sticks out the way it came, `out` on the screen.
func _draw_wear_mark(at: Vector2, mark: Dictionary, cloth: bool, out: Vector2, bleeds := true) -> void:
	match mark.kind:
		"hole":
			# Punched in: dark, its rim lit along the lower edge where the metal's pushed in.
			draw_rect(Rect2(at, Vector2(2, 2)), Palette.OUTLINE)
			if not cloth:
				draw_rect(Rect2(at + Vector2(0, 2), Vector2(2, 1)), Palette.STEEL_LIGHT)
		"dent":
			if cloth:
				draw_rect(Rect2(at, Vector2(3, 2)), Palette.MUD_LIGHT)
				draw_rect(Rect2(at + Vector2(1, 1), Vector2(1, 1)), Palette.MUD)
			else:
				# The paint knocked off: bare steel, shaded in the hollow.
				draw_rect(Rect2(at, Vector2(3, 2)), Palette.STEEL)
				draw_rect(Rect2(at + Vector2(0, 0), Vector2(3, 1)), Palette.STEEL_DARK)
				draw_rect(Rect2(at + Vector2(1, 1), Vector2(1, 1)), Palette.STEEL_LIGHT)
		"gash":
			var step := Vector2.from_angle(snappedf(mark.angle, PI / 4.0)).round()
			if step == Vector2.ZERO:
				step = Vector2.RIGHT
			for index in 4:
				draw_rect(Rect2(at + step * index, Vector2.ONE), Palette.OUTLINE if cloth else Palette.STEEL_LIGHT)
			if not cloth:
				# The scratch's shadow side, so it reads as cut into the paint.
				for index in 4:
					draw_rect(Rect2(at + step * index + Vector2(0, 1), Vector2.ONE), Palette.STEEL_DARK)
			elif bleeds:
				draw_rect(Rect2(at + step, Vector2(1, 1)), Palette.SKIN)
				draw_rect(Rect2(at + step * 2, Vector2(1, 1)), Palette.SKIN)
				if blood:
					draw_rect(Rect2(at + step + Vector2(0, 1), Vector2.ONE), Palette.BLOOD)
		"scorch", "blast":
			var reach := 2 if mark.kind == "scorch" else 3
			for x in range(-reach, reach + 1):
				for y in range(-1, 2):
					if absi(x) + absi(y) <= reach:
						draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), Palette.BURNT if (x + y) % 2 == 0 else Palette.GRAPHITE)
			if mark.kind == "blast" and not cloth:
				draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), Palette.OUTLINE)
		"scar":
			var across := Vector2.from_angle(snappedf(mark.angle, PI / 4.0)).round()
			if across == Vector2.ZERO:
				across = Vector2.RIGHT
			for index in 3:
				draw_rect(Rect2(at + across * index, Vector2.ONE), Palette.CREAM)
		"nail":
			draw_rect(Rect2(at, Vector2.ONE), Palette.OUTLINE)
			draw_rect(Rect2((at + out).round(), Vector2.ONE), Palette.STEEL_LIGHT)
			draw_rect(Rect2((at + out * 2.0).round(), Vector2.ONE), Palette.STEEL)
		"shaft":
			draw_rect(Rect2(at, Vector2.ONE), Palette.OUTLINE)
			for index in range(1, 5):
				draw_rect(Rect2((at + out * index).round(), Vector2.ONE), Palette.BARK_LIGHT)
			draw_rect(Rect2((at + out * 5.0).round(), Vector2.ONE), Palette.CLOTH_LIGHT)


## A cage: the cat inside seen through its bars, a padlock on the front, and while the lock is
## being picked, how far along it is. Opened, the cat running home, its legs stepping with the
## ground it covers.
func _draw_cage(cage: Cage) -> void:
	if cage.opened:
		var running := Sprites.cat_view(cage.runner.velocity)
		var stride := Sprites.cat_body_art(running[0], int(cage.ran / CAT_STRIDE * 4.0) % 4)
		draw_texture(Sprites.lit(Sprites.coat(stride, cage.prisoner.coat), running[1]), World.to_screen(cage.runner.position) - Sprites.CAT_FEET)
		return
	var feet := World.to_screen(cage.body.position)
	var inside := Sprites.lit(Sprites.coat(Sprites.cat_body_art("side", 0), cage.prisoner.coat), absi(hash(cage)) % 2 == 0)
	draw_texture(inside, feet - Sprites.CAT_FEET)
	var box := Rect2(feet + Vector2(-13, -20), Vector2(26, 21))
	draw_rect(box.grow(1), Palette.OUTLINE, false, 1.0)
	draw_rect(Rect2(box.position, Vector2(box.size.x, 2)), Palette.STEEL_LIGHT)
	draw_rect(Rect2(box.position + Vector2(0, box.size.y - 2), Vector2(box.size.x, 2)), Palette.STEEL_DARK)
	var x := box.position.x
	while x <= box.end.x - 1:
		draw_rect(Rect2(Vector2(x, box.position.y + 2), Vector2(1, box.size.y - 4)), Palette.STEEL)
		x += 3
	# The padlock.
	draw_rect(Rect2(feet + Vector2(-3, -11), Vector2(6, 6)), Palette.OUTLINE)
	draw_rect(Rect2(feet + Vector2(-2, -10), Vector2(4, 4)), Palette.BRASS)
	draw_rect(Rect2(feet + Vector2(-2, -10), Vector2(4, 1)), Palette.BRASS_LIGHT)
	draw_rect(Rect2(feet + Vector2(-1, -13), Vector2(2, 2)), Palette.STEEL)
	if cage.picked > 0.0:
		var bar := Rect2(feet + Vector2(-12, -26), Vector2(24, 3))
		draw_rect(bar, Palette.GRAPHITE)
		draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(roundf(22 * cage.picked), 1)), Palette.LEAF_LIGHT)


## The log loader: tracks, deck and cab like the feller buncher's, and an arm out to its grapple,
## holding a log until it throws one; a thrown log arcs through the air to where it lands.
func _draw_loader(machine: LogLoader) -> void:
	_draw_tracked_body(machine, Palette.HI_VIS, Palette.HI_VIS, Palette.SCARF_RED)
	var root := World.to_screen(machine.root(), Machine.ROOT_HEIGHT)
	var grip := World.to_screen(machine.head, machine.head_height + 0.3)
	var elbow := World.to_screen(machine.root().lerp(machine.head, 0.5), maxf(Machine.ROOT_HEIGHT, machine.head_height) + 0.8)
	_thick(root, elbow, 5, Palette.SCARF_RED, 0.0)
	_thick(elbow, grip, 4, Palette.SCARF_RED, 0.0)
	var holding := machine.state in [Machine.State.DRIVING, Machine.State.AIMING, Machine.State.RAISING] and machine.standing()
	if holding:
		_draw_log(machine.head, machine.head_height, machine.facing().orthogonal())
	for side in [-1, 1]:
		_thick(grip, grip + Vector2(side * 4, 5), 2, Palette.STEEL, 0.0)
	if machine.log_flying > 0.0:
		var done := 1.0 - machine.log_flying / LogLoader.FLIGHT
		var at: Vector2 = machine.thrown_from.lerp(machine.bite_at, done)
		_draw_log(at, lerpf(LogLoader.LIFT_HEIGHT, 0.2, done) + sin(done * PI) * 1.5, Vector2.RIGHT.rotated(done * 6.0))
	_draw_joint(machine)


## A log: a trunk section, its end showing its rings.
func _draw_log(at: Vector2, height: float, across: Vector2) -> void:
	var from := World.to_screen(at - across * 0.7, height)
	var to := World.to_screen(at + across * 0.7, height)
	_thick(from, to, 5, Palette.BARK_LIGHT, 0.0)
	draw_rect(Rect2(to - Vector2(1, 1), Vector2(3, 3)), Palette.DRY_GRASS)


## The logging truck: its cab in front, the trailer behind stacked with trunks, on wheels. Wrecked,
## it's tipped over on its side, its load spilled.
func _draw_truck(machine: LoggingTruck) -> void:
	var tipped := not machine.standing()
	var lift := 0.0 if tipped else 0.35
	var parts: Array[Dictionary] = []
	for along in [-1.6, -0.4, 1.6]:
		for across in [-0.7, 0.7]:
			parts.append({"box": [machine.point(along, across), 0.6, 0.2, 0.0, 0.45], "colors": [Palette.STEEL_DARK, Palette.OUTLINE, Palette.OUTLINE]})
	parts.append({"box": [machine.point(-0.6, 0.0), 3.4, 1.5, lift, lift + 0.25], "colors": [Palette.STEEL, Palette.STEEL_DARK, Palette.STEEL_DARK]})
	parts.append({"box": [machine.point(1.6, 0.0), 1.3, 1.6, lift, lift + (0.9 if tipped else 1.5)], "colors": [Palette.HI_VIS, Palette.HI_VIS, Palette.SCARF_RED], "cab": true})
	for row in (0 if tipped else 2):
		for across in [-0.45, 0.0, 0.45]:
			parts.append({"box": [machine.point(-0.6, across + (0.22 if row == 1 else 0.0)), 3.2, 0.42, lift + 0.25 + row * 0.42, lift + 0.67 + row * 0.42], "colors": [Palette.BARK_LIGHT, Palette.BARK, Palette.BARK]})
	_draw_parts(machine, parts)
	if tipped:
		# Spilled trunks lying across the road.
		for index in 4:
			_draw_log(machine.point(-1.2 + index * 0.7, 1.4 + index * 0.2), 0.15, machine.facing())
	_draw_joint(machine)


## The bulldozer: tracks, a body and cab, the blade in front (raised as it warns), the exhaust
## stack, and its engine's grille at the back.
func _draw_bulldozer(machine: Bulldozer) -> void:
	_draw_tracked_body(machine, Palette.BRASS_LIGHT, Palette.BRASS_LIGHT, Palette.BRASS)
	var raised := 0.35 if machine.state == Machine.State.AIMING else 0.0
	var blade: Array[Dictionary] = [{"box": [machine.point(machine.length * 0.5 + 0.2, 0.0), 0.25, machine.width + 0.5, raised, raised + 0.7], "colors": [Palette.STEEL_LIGHT, Palette.STEEL, Palette.STEEL_DARK]}]
	_draw_parts(machine, blade)
	_draw_joint(machine)


## The helicopter: its shadow far below, the fuselage, the cockpit's glass, its tail boom, skids,
## and the rotor's blur. Shot down, it lies wrecked on its side.
func _draw_helicopter(machine: Helicopter) -> void:
	var height := machine.body.height
	var parts: Array[Dictionary] = []
	parts.append({"box": [machine.point(0.2, 0.0), 2.6, 1.2, height + 0.2, height + 1.2], "colors": [Palette.CREAM, Palette.CREAM, Palette.SMOKE]})
	parts.append({"box": [machine.point(1.4, 0.0), 0.5, 1.0, height + 0.35, height + 1.0], "colors": [Palette.STEEL_LIGHT, Palette.STEEL_LIGHT, Palette.STEEL]})
	parts.append({"box": [machine.point(-1.8, 0.0), 1.8, 0.25, height + 0.7, height + 0.95], "colors": [Palette.CREAM, Palette.CREAM, Palette.SMOKE]})
	parts.append({"box": [machine.point(0.2, 0.0), 2.6, 0.2, height + 0.55, height + 0.7], "colors": [Palette.HI_VIS, Palette.HI_VIS, Palette.SCARF_RED]})
	for across in [-0.55, 0.55]:
		parts.append({"box": [machine.point(0.2, across), 2.4, 0.08, height, height + 0.08], "colors": [Palette.STEEL_DARK, Palette.STEEL_DARK, Palette.STEEL_DARK]})
	_draw_parts(machine, parts)
	if machine.standing():
		# The main rotor, a ring of blur turning.
		var hub := World.to_screen(machine.point(0.2, 0.0), height + 1.35)
		var turn := _clock * 18.0
		for index in 24:
			var angle := turn + TAU * index / 24.0
			if index % 3 != 0:
				draw_rect(Rect2((hub + Vector2(cos(angle) * 46.0, sin(angle) * 18.0)).round(), Vector2.ONE), Palette.SMOKE)
		draw_line(hub - Vector2(cos(turn) * 46.0, sin(turn) * 18.0), hub + Vector2(cos(turn) * 46.0, sin(turn) * 18.0), Palette.STEEL_DARK)
	_draw_joint(machine)


## A tracked body for any machine: two tracks, a deck, the engine housing, and the cab with its
## operator, in the machine's own paint.
func _draw_tracked_body(machine: Machine, top: Color, lit: Color, shaded: Color) -> void:
	var length := machine.length
	var width := machine.width
	var parts: Array[Dictionary] = []
	for across in [-width * 0.375, width * 0.375]:
		parts.append({"box": [machine.point(0.0, across), length, width * 0.25, 0.0, 0.5], "colors": [Palette.STEEL, Palette.STEEL_DARK, Palette.STEEL_DARK], "treads": true})
	parts.append({"box": [machine.point(0.0, 0.0), length * 0.85, width * 0.85, 0.5, 1.05], "colors": [top, lit, shaded], "stripes": true})
	parts.append({"box": [machine.point(-length * 0.28, 0.0), length * 0.3, width * 0.75, 1.05, 1.6], "colors": [top, lit, shaded]})
	parts.append({"box": [machine.point(-length * 0.35, width * 0.25), 0.15, 0.15, 1.6, 2.0], "colors": [Palette.OUTLINE, Palette.STEEL_DARK, Palette.STEEL_DARK]})
	parts.append({"box": [machine.point(length * 0.15, -width * 0.18), length * 0.33, width * 0.48, 1.05, 2.0], "colors": [top, Palette.STEEL_LIGHT, Palette.STEEL], "cab": true})
	_draw_parts(machine, parts)


## Boxes drawn lower ones first, then far to near; a cab gets its operator behind the glass.
func _draw_parts(machine: Machine, parts: Array[Dictionary]) -> void:
	for part in parts:
		part.depth = float(part.box[3]) * 100.0 + (part.box[0] as Vector2).y
	parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.depth < b.depth)
	for part in parts:
		var face := _box(machine, part.box, part.colors, part.get("treads", false))
		if part.get("cab", false) and machine.standing() and not face.is_empty():
			var seat := World.to_screen(face.ground, float(part.box[3]) + 0.45)
			draw_rect(Rect2(seat + Vector2(-2, -5), Vector2(4, 4)), Palette.SKIN)
			draw_rect(Rect2(seat + Vector2(-3, -1), Vector2(6, 5)), Palette.HI_VIS)
			_crack_the_glass(machine, seat)


## A machine's weak joint: red hoses, flashing while it's open to hits.
func _draw_joint(machine: Machine) -> void:
	if not machine.standing():
		return
	var at := World.to_screen(machine.joint.body.position, machine.joint.body.height + 0.2)
	draw_rect(Rect2(at - Vector2(3, 2), Vector2(6, 4)), Palette.OUTLINE)
	draw_rect(Rect2(at - Vector2(2, 1), Vector2(4, 2)), Palette.SCARF_RED)
	if machine.exposed() and int(_clock * 8.0) % 2 == 0:
		draw_rect(Rect2(at - Vector2(4, 3), Vector2(8, 6)), Palette.SPARK, false, 1.0)


## A warning marked on the ground in dotted hi-vis: a strip from one point to another, this wide.
func _draw_warning_strip(from: Vector2, to: Vector2, width: float) -> void:
	var along := to - from
	var across := along.orthogonal().normalized() * width * 0.5
	var steps := int(along.length() / 0.15)
	for step in steps:
		var at := from + along * float(step) / steps
		for side in [-1.0, 1.0]:
			if step % 2 == 0:
				draw_rect(Rect2(World.to_screen(at + across * side), Vector2.ONE), Palette.HI_VIS)


## An area's props: signs on their posts, and the airstrip's ribbon, strung for the ceremony and,
## once the area's free, hanging cut.
func _draw_props() -> void:
	if arena.area.is_empty():
		return
	for prop: Dictionary in arena.area.get("props", []):
		var at: Vector2 = prop.at
		if prop.kind == "sign":
			var lines: Array = prop.lines
			var width := 0
			for line: String in lines:
				width = maxi(width, PixelFont.width(line))
			var base := World.to_screen(at)
			var box := Rect2(base + Vector2(-width / 2 - 6, -30 - lines.size() * PixelFont.LINE_HEIGHT), Vector2(width + 12, lines.size() * PixelFont.LINE_HEIGHT + 6))
			for post_x in [box.position.x + 4, box.end.x - 6]:
				draw_rect(Rect2(Vector2(post_x, box.end.y), Vector2(2, base.y - box.end.y)), Palette.BARK)
			draw_rect(box.grow(1), Palette.OUTLINE)
			draw_rect(box, Palette.CREAM)
			draw_rect(Rect2(box.position, Vector2(box.size.x, 2)), Palette.HI_VIS)
			for index in lines.size():
				var text: String = lines[index]
				PixelFont.draw(self, Vector2(floorf(base.x - PixelFont.width(text) / 2.0), box.position.y + 4 + index * PixelFont.LINE_HEIGHT), text, Palette.CLOTH_SHADOW if index == 0 else Palette.STEEL_DARK)
		elif prop.kind == "ribbon":
			var left := World.to_screen(at + Vector2(-3.0, 0.0))
			var right := World.to_screen(at + Vector2(3.0, 0.0))
			for post in [left, right]:
				draw_rect(Rect2(post + Vector2(-1, -24), Vector2(2, 24)), Palette.STEEL)
			if arena.liberated or arena.area.id in _freed_areas:
				# Cut: each half hanging from its post.
				draw_line(left + Vector2(0, -22), left + Vector2(10, -2), Palette.SCARF_RED)
				draw_line(right + Vector2(0, -22), right + Vector2(-10, -2), Palette.SCARF_RED)
			else:
				draw_line(left + Vector2(0, -22), right + Vector2(0, -22), Palette.SCARF_RED)
				var middle := (left + right) / 2.0 + Vector2(0, -22)
				draw_colored_polygon(PackedVector2Array([middle, middle + Vector2(-5, -3), middle + Vector2(-5, 3)]), Palette.SCARF_RED)
				draw_colored_polygon(PackedVector2Array([middle, middle + Vector2(5, -3), middle + Vector2(5, 3)]), Palette.SCARF_RED)


## One of the fallen, on its side.
func _draw_lying(body: Body) -> void:
	if body.kind == "rat_baron":
		var texture := Sprites.lit(Sprites.RAT_BARON[0], false, true)
		draw_texture(texture, World.to_screen(body.position, body.height) - Sprites.RAT_BARON_FEET)
	elif body.kind == "chairman":
		var texture := Sprites.lit(Sprites.CHAIRMAN_COUNTING, false, true)
		draw_texture(texture, World.to_screen(body.position, body.height) - Sprites.CHAIRMAN_FEET)
	elif body.kind == "dog":
		_draw_dog(body, 1, true, false)
	else:
		_draw_rat(body, 0, true)


## Something standing in the area. One tall enough to hide him, when he's behind it, lets him show
## through.
func _draw_obstacle(obstacle: Obstacle, depth: float) -> void:
	# What's drawn by something else: the village's walls, a river's edge.
	if obstacle.kind in ["wall", "water"]:
		return
	if _pictured_for != arena:
		_obstacle_pictures.clear()
		_pictured_for = arena
	if not _obstacle_pictures.has(obstacle):
		var picture := ObstacleArt.picture(obstacle, _obstacle_pictures.size() * 7 + 39)
		_obstacle_pictures[obstacle] = {"texture": ImageTexture.create_from_image(picture.image), "at": picture.at}
	var drawn: Dictionary = _obstacle_pictures[obstacle]
	var tint := Color.WHITE
	if obstacle.tall >= 1.0 and obstacle.kind != "tree":
		var covers := Rect2(drawn.at, drawn.texture.get_size())
		for cat in arena.cats:
			if cat.body.position.y < depth and covers.has_point(World.to_screen(cat.body.position, 0.2)):
				tint = Color(1.0, 1.0, 1.0, 0.45)
	draw_texture(drawn.texture, drawn.at, tint)


## A structure of an area's goal: its art, a saw's blade spinning over its bench, and how much of
## it is left once it's hit.
func _draw_structure(structure: Structure) -> void:
	if not structure.alive():
		# Broken: a heap of what it was.
		var heap := World.to_screen(structure.body.position)
		for index in 10:
			draw_rect(Rect2(heap + Vector2((index * 7) % 15 - 7, -(index % 3)), Vector2(3, 1)), [Palette.BARK, Palette.STEEL_DARK, Palette.BURNT][index % 3])
		return
	var art: String = Sprites.STRUCTURES[structure.kind]
	var texture := Sprites.lit(art)
	var at := World.to_screen(structure.body.position) - Vector2(texture.get_width() / 2, texture.get_height() - 1)
	draw_texture(texture, at)
	if structure.kind == "saw":
		var hub := at + Vector2(texture.get_width() / 2, 0)
		var turn := structure.spun
		for tooth in 8:
			var angle := turn + TAU * tooth / 8.0
			draw_rect(Rect2((hub + Vector2(cos(angle) * 7.0, sin(angle) * 3.0)).round(), Vector2.ONE), Palette.STEEL_LIGHT)
		draw_rect(Rect2(hub - Vector2(1, 1), Vector2(3, 2)), Palette.STEEL)
	if structure.health < structure.most_health:
		var top := at + Vector2(texture.get_width() / 2 - 10, -5)
		draw_rect(Rect2(top, Vector2(20, 3)), Palette.GRAPHITE)
		draw_rect(Rect2(top + Vector2(1, 1), Vector2(roundf(18 * structure.health / structure.most_health), 1)), Palette.LEAF_LIGHT)


## A lever at the top of the slide, its stack of logs behind it: thrown as he pulls it.
func _draw_lever(lever: Dictionary) -> void:
	var base := World.to_screen(lever.position)
	for index in 3:
		_draw_log(lever.position + Vector2(0.0, -0.5 - index * 0.3), 0.15 + index * 0.05, Vector2.RIGHT * 3.0)
	var tilt: float = lever.picked if not lever.pulled else 1.0
	_thick(base, base + Vector2(lerpf(-6.0, 6.0, tilt), -14), 2, Palette.STEEL, 0.0)
	draw_rect(Rect2(base + Vector2(lerpf(-7.0, 5.0, tilt), -16), Vector2(3, 3)), Palette.SCARF_RED)
	if lever.picked > 0.0 and not lever.pulled:
		var bar := Rect2(base + Vector2(-12, -24), Vector2(24, 3))
		draw_rect(bar, Palette.GRAPHITE)
		draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(roundf(22 * lever.picked), 1)), Palette.LEAF_LIGHT)


## Logs let go: shifting before they roll, then rolling down the slope.
func _draw_rolling(rolling: Dictionary) -> void:
	var shake := Vector2((int(_clock * 30.0) % 2) * 2 - 1, 0) if rolling.wait > 0.0 else Vector2.ZERO
	for index in 3:
		var y: float = rolling.y - index * 0.25
		var from := World.to_screen(Vector2(rolling.from, y), 0.25) + shake
		var to := World.to_screen(Vector2(rolling.to, y), 0.25) + shake
		_thick(from, to, 6, Palette.BARK_LIGHT if index % 2 == 0 else Palette.BARK, 0.0)
		draw_rect(Rect2(to - Vector2(2, 2), Vector2(4, 4)), Palette.DRY_GRASS)


## His pack and what's on it, at one depth: behind him or over him. The cannon's tube shows only
## while it's on his back, and the drone only while it's docked on top.
func _draw_pack(cat: Cat, view: String, flip: bool, at: Vector2, depth: String) -> void:
	if cat.supports.is_empty():
		return
	var drone: Support = cat.supports.get("drone")
	# Docked, the drone sits on top of the pack: behind his head unless he's turned away.
	var drone_depth := "over" if view == "back" else "behind"
	if drone != null and drone.name == "layang_layang":
		drone = null
	if drone != null and not drone.deployed and depth == drone_depth and depth == "behind":
		_draw_docked(drone, view, flip, at)
	if Sprites.PACK[view].has(depth):
		draw_texture(Sprites.lit(Sprites.PACK[view][depth], flip), at)
	for slot: String in cat.supports:
		var support: Support = cat.supports[slot]
		if not Sprites.MOUNTS.has(support.name) or not Sprites.MOUNTS[support.name][view].has(depth):
			continue
		if support.name == "meriam_bambu" and (support.deployed or support.rebuilt_in > 0.0):
			continue
		draw_texture(Sprites.lit(Sprites.MOUNTS[support.name][view][depth], flip), at)
	if drone != null and not drone.deployed and depth == drone_depth and depth == "over":
		_draw_docked(drone, view, flip, at)


func _draw_docked(drone: Support, view: String, flip: bool, at: Vector2) -> void:
	# The bees' hive sits where a drone would dock.
	var art := Sprites.BEE_HIVE if drone.name == "bee_swarm" else Sprites.DRONE_DOCKED
	var dock: Vector2 = Sprites.DOCK[view]
	if flip:
		dock.x = 24 - dock.x - Sprites.image(art).get_width()
	draw_texture(Sprites.lit(art), at + dock)


## A support out on its own: the drone in the air, rotors spinning, or the cannon on its stand
## facing what it last fired at.
func _draw_support(support: Support) -> void:
	if support.name in ["gun_drone", "net_drone"]:
		var frame := int(_clock * 30.0) % 2
		var art: String = Sprites.DRONE_FRAMES[frame] if support.name == "gun_drone" else Sprites.swapped(Sprites.DRONE_FRAMES[frame], Sprites.NET_DRONE_COLORS)
		draw_texture(Sprites.lit(art), World.to_screen(support.body.position, support.body.height) - Vector2(5, 5))
	elif support.name == "layang_layang":
		# The string from his paw up to the kite, then the kite, tilting as it flies.
		var holder: Cat = null
		for cat in arena.cats:
			if cat.supports.get("drone") == support:
				holder = cat
		var kite_at := World.to_screen(support.body.position, support.body.height)
		if holder != null:
			# The string sagging from his paw to the kite.
			var points := PackedVector2Array()
			for share in range(0, 9):
				var along := share / 8.0
				points.append(World.to_screen(holder.body.position.lerp(support.body.position, along), Support.string_height_at(along)))
			draw_polyline(points, Palette.CREAM)
		draw_texture(Sprites.lit(Sprites.KITE, int(_clock * 2.0) % 2 == 0), kite_at - Vector2(4, 4))
	elif support.name == "bee_swarm":
		# The swarm in the air: bees, each a pixel or two of yellow and black, buzzing about where it is.
		var at := World.to_screen(support.body.position, support.body.height)
		for bee in 7:
			var wobble := Vector2(sin(_clock * 9.0 + bee * 2.1), cos(_clock * 11.0 + bee * 1.7)) * (2.0 + bee % 3)
			draw_rect(Rect2((at + wobble).round(), Vector2(2, 1)), Palette.BRASS_LIGHT if bee % 2 == 0 else Palette.OUTLINE)
	elif support.name == "alarm_drum":
		var art := Sprites.lit(Sprites.ALARM_DRUM)
		# Each beat jolts it.
		var jolt := Vector2(0, -1) if support.beats % 2 == 1 and fmod(_clock, 0.2) < 0.1 else Vector2.ZERO
		draw_texture(art, World.to_screen(support.body.position) - Vector2(art.get_width() / 2, art.get_height() - 1) + jolt)
	elif support.name == "snare":
		if support.snare_at.is_finite():
			var art := Sprites.lit(Sprites.SNARE)
			draw_texture(art, World.to_screen(support.snare_at) - Vector2(art.get_width() / 2, art.get_height() / 2))
	elif support.name == "radio":
		var at := World.to_screen(support.body.position) - Vector2(4, 8)
		draw_texture(Sprites.lit(Sprites.RADIO), at)
		# The sound going out: rings of notes, widening.
		var ring := fmod(_clock * 2.0, 1.0)
		for side in [-1, 1]:
			draw_rect(Rect2(at + Vector2(4 + side * (6 + ring * 8), -2 - ring * 4), Vector2(1, 2)), Palette.PINK)
	elif support.name == "meriam_bambu":
		var left := support.weapon.aim.x < 0.0
		var texture := Sprites.lit(Sprites.MERIAM_BAMBU, left)
		var feet := Vector2(texture.get_width() - 11, 10) if left else Vector2(10, 10)
		draw_texture(texture, World.to_screen(support.body.position) - feet)


## What lies on the ground: burning oil, nails, caltrops, and spike beds.
func _draw_ground_hazards() -> void:
	for fire in arena.fires:
		var count := int(fire.radius * 14.0)
		for index in count:
			var angle: float = TAU * index / count + fire.position.x
			var at: Vector2 = fire.position + Vector2.from_angle(angle) * fire.radius * (0.3 + 0.7 * fmod(index * 0.37, 1.0))
			_draw_flames(at, 0.0, 2)
	for hazard in arena.hazards:
		if hazard.kind == "nail":
			var at := World.to_screen(hazard.position)
			draw_rect(Rect2(at, Vector2(2, 1)), Palette.STEEL_LIGHT)
		elif hazard.kind == "caltrop":
			# A bent nail twisted into four points: one up, lit, and three splayed on the ground.
			var at := World.to_screen(hazard.position).floor()
			draw_rect(Rect2(at + Vector2(-1, 0), Vector2(3, 1)), Palette.STEEL)
			draw_rect(Rect2(at + Vector2(0, -1), Vector2(1, 1)), Palette.STEEL_LIGHT)
			draw_rect(Rect2(at + Vector2(0, 1), Vector2(1, 1)), Palette.STEEL_DARK)
		else:
			var art := Sprites.lit(Sprites.SPIKES)
			draw_texture(art, World.to_screen(hazard.position) - Vector2(art.get_width() / 2, art.get_height() - 1))


## Flames, flickering: a few palette pixels of fire rising off something burning.
## What's ailing something, shown on it while it lasts: burning, flames; poisoned, green bubbles
## rising; bleeding, drips falling; dazed (down and senseless), stars going round over it;
## slowed, a smear left behind it. Each a few pixels, drawn only while it ails it.
func _draw_afflictions(thing: Object, height: float, dazed: bool, size: int) -> void:
	var afflictions: Dictionary = thing.afflictions
	var at: Vector2 = thing.body.position
	var over := World.to_screen(at, height)
	var beat := int(_clock * 8.0 + at.x * 5.0)
	if afflictions.has("burn"):
		_draw_flames(at, height, size)
	if afflictions.has("poison"):
		for bubble in 2:
			var rise := (beat + bubble * 3) % 6
			draw_rect(Rect2(over + Vector2(-1 + bubble * 3, -2 - rise), Vector2.ONE), Palette.LEAF_LIGHT if rise < 4 else Palette.MOSS)
	if afflictions.has("bleed"):
		var fall := (beat * 2) % 7
		draw_rect(Rect2(World.to_screen(at, height * 0.5) + Vector2(1, fall), Vector2(1, 2)), Palette.BLOOD if blood else Palette.SMOKE)
	if afflictions.has("slow"):
		var behind: Vector2 = -(thing.body.velocity as Vector2).normalized() if (thing.body.velocity as Vector2).length() > 0.05 else Vector2.LEFT
		for smear in 3:
			draw_rect(Rect2(World.to_screen(at + behind * (0.12 + smear * 0.08), 0.05).floor(), Vector2.ONE), Palette.SMOKE)
	if dazed and thing.alive():
		for star in 2:
			var turn := _clock * 6.0 + star * PI
			draw_rect(Rect2((over + Vector2(cos(turn) * 4.0, -3.0 + sin(turn) * 1.5)).floor(), Vector2.ONE), Palette.BRASS_LIGHT)


func _draw_flames(at: Vector2, height: float, size: int) -> void:
	var base := World.to_screen(at, height)
	for flame in size:
		var flicker := (int(_clock * 12.0) + flame * 7 + int(at.x * 10.0)) % 4
		var x := (flame * 3) % (size * 2 + 1) - size
		draw_rect(Rect2(base + Vector2(x, -flicker - 1), Vector2(1, flicker + 1)), [Palette.SPARK, Palette.BRASS_LIGHT, Palette.HI_VIS, Palette.SCARF_RED][flicker])


## The cub, the spirits' gift: walking at his heel, or in the air on its way down onto something,
## with a few motes of its element about it.
func _draw_cub(cub: Companion) -> void:
	var pose := "leap" if cub.body.airborne() else "walk_%d" % (int(cub.ran / CUB_STRIDE) % 2)
	var left := cub.facing.x < 0.0
	var texture := Sprites.lit(SpiritArt.CUB[pose], left)
	var feet := SpiritArt.CUB_FEET
	if left:
		feet.x = texture.get_width() - 1 - feet.x
	var at := World.to_screen(cub.body.position, cub.body.height)
	draw_texture(texture, (at - feet).round())
	var colors: Array = ELEMENT_COLORS[cub.element]
	for mote in 3:
		# Each mote drifts up off its back and goes out, then starts again lower.
		var rise := fmod(_clock * 6.0 + mote * 3.7, 9.0)
		var x := ((mote * 5 + int(cub.ran * 3.0)) % 11) - 5
		draw_rect(Rect2((at + Vector2(x, -6.0 - rise)).round(), Vector2.ONE), colors[mote % colors.size()])


## Smoke out of the cannon's mouth as it fires.
func _puff(cannon: Support) -> void:
	var mouth := cannon.body.position + cannon.weapon.aim * 0.3
	for index in 10:
		_droplets.append({
			"position": mouth, "height": 0.25, "rise": randf_range(0.6, 1.6),
			"velocity": cannon.weapon.aim * randf_range(0.5, 1.5) + Vector2(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4)),
			"color": Palette.SMOKE if index % 3 else Palette.SPARK, "stains": false,
		})


## Where each arm reaches, and what it holds. A paw with a gun reaches toward what he's aiming at
## and jolts back as it fires; one with a blade follows the blade round its swing; an empty one
## swings against the stride.
## What he's holding and how. His first weapon is in his mouth, pointing where he aims (or where
## its blade is swinging). His tail curls up from its base and reaches out to hold the second; with
## nothing to hold, or bracing a two-handed weapon, it sways with his walk. Each is drawn behind him
## or over him, as the view puts it.
func _pose_holds(cat: Cat, view: String, flip: bool, frame: int, top_left: Vector2) -> Array[Dictionary]:
	var holds: Array[Dictionary] = []
	var mouth := top_left + Sprites.hold(view, flip, "mouth")
	var held: Weapon = cat.weapons[0] if not cat.weapons.is_empty() else null
	if held != null:
		var pointing := Vector2.from_angle(held.blade_angle) if held.swinging() else cat.aim
		# A gun in his mouth jolts back as its own round goes, as the one in his tail does.
		var kicked := -1.0 if held.kind == Weapon.Kind.RANGED and _weapon_flash.get(held, 0.0) > 0.5 else 0.0
		holds.append({"at": (mouth + pointing * (2.0 if held.swinging() else kicked)).round(), "weapon": held,
			"drawing": Sprites.gun_toward(held.name, pointing), "behind": view == "back" or pointing.y < -0.5, "tail": []})
	# The tail: up and back from its base, then out to what it holds, or swaying.
	var base := top_left + Sprites.hold(view, flip, "tail")
	var back := -1.0 if (view == "side" and not flip) else (1.0 if view == "side" else 0.0)
	var curl := base + Vector2(back * 2.0, -4.0)
	var gripped: Weapon = cat.weapons[1] if cat.weapons.size() > 1 else null
	var tip: Vector2
	if gripped != null:
		var aimed := Vector2.from_angle(gripped.blade_angle) if gripped.swinging() else cat.aim
		tip = (curl + aimed * (Sprites.TAIL_REACH - (2.0 if gripped.kind == Weapon.Kind.RANGED and _weapon_flash.get(gripped, 0.0) > 0.5 else 0.0))).round()
	else:
		var sway: float = [0.0, 1.0, 0.0, -1.0][frame] + sin(_clock * 2.0)
		tip = (curl + Vector2(back * 2.0 + sway, -3.0)).round()
	var tail := {"at": tip, "weapon": gripped, "drawing": Sprites.gun_toward(gripped.name, cat.aim) if gripped != null else {},
		"behind": view != "back", "tail": _limb(base, curl) + _limb(curl, tip), "fur": _tail_fur(cat), "plumed": cat.coat == "tompel"}
	holds.append(tail)
	return holds


## His tail's fur: his coat's, and black for Tompel, whose tail is.
func _tail_fur(cat: Cat) -> Color:
	if cat.coat == "tompel":
		return Palette.BLACK_FUR
	return Sprites.LEGEND[(Sprites.COATS.get(cat.coat, Sprites.COATS.orange) as String)[1]]


func _draw_hold(hold: Dictionary) -> void:
	var points: Array = hold.tail
	# Tompel's tail is a plume: thin where it leaves him, fuller along its length, white at its
	# base and black the rest of the way.
	var plumed: bool = hold.get("plumed", false)
	for index in points.size():
		var thick := _plume(index, points.size()) if plumed else 1
		draw_rect(Rect2(points[index] - Vector2.ONE, Vector2(thick + 2, thick + 2)), Palette.OUTLINE)
	for index in points.size():
		var thick := _plume(index, points.size()) if plumed else 1
		var fur: Color = Palette.WHITE_FUR if plumed and index < 2 else hold.fur
		draw_rect(Rect2(points[index], Vector2(thick, thick)), fur)
	var weapon: Weapon = hold.weapon
	if weapon == null:
		return
	var drawing: Dictionary = hold.drawing
	var at: Vector2 = hold.at - drawing.grip
	draw_texture(drawing.texture, at)
	# Evolved, it shows: a brass band at the grip for its first evolution, and a pink one beside it
	# for its second.
	if weapon.evolved >= 1:
		draw_rect(Rect2(hold.at.floor(), Vector2.ONE), Palette.BRASS_LIGHT)
	if weapon.evolved >= 2:
		draw_rect(Rect2(hold.at.floor() + Vector2(1, 0), Vector2.ONE), Palette.PINK)
	if weapon.swinging():
		_draw_smear(weapon, hold.at)
	elif weapon.kind == Weapon.Kind.RANGED and _weapon_flash.get(weapon, 0.0) > 0.0:
		draw_rect(Rect2(at + drawing.muzzle - Vector2.ONE, Vector2(3, 3)), Palette.SPARK)


## How thick a plumed tail is, so far along it: one pixel at the base, two most of the way.
func _plume(index: int, count: int) -> int:
	return 1 if index < count / 4 else 2


## The pixels of a limb from one point to another, one per step along it.
func _limb(from: Vector2, to: Vector2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var steps := maxi(int(from.distance_to(to)), 1)
	for step in steps + 1:
		points.append(from.lerp(to, float(step) / steps).round())
	return points


## The blade's path through the air, the last stretch of it: bright at the edge, fading back
## along the arc in palette steps.
func _draw_smear(weapon: Weapon, paw: Vector2) -> void:
	var radius := weapon.reach * World.PIXELS_PER_METER * 0.8
	var trail := 0.9
	var step := 0.07
	var traveled := 0.0
	while traveled < trail:
		var angle := weapon.blade_angle - weapon.swing_direction * traveled
		if weapon.swing_direction * (angle - weapon.swing_start) < 0.0:
			break
		var color := Palette.STEEL_LIGHT if traveled < 0.3 else (Palette.STEEL if traveled < 0.6 else Palette.SMOKE)
		draw_rect(Rect2((paw + Vector2.from_angle(angle) * radius).round(), Vector2.ONE), color)
		traveled += step


## Hits that land, felt where they land: what's hit flashes white, a blade's stroke slashes across
## it, a round strikes sparks, fire sheds embers and poison weeps green.
func _feel_hits(delta: float) -> void:
	for spot: Vector2i in _hit_spots.keys():
		if _hit_spots[spot] < _clock - HIT_FLASH:
			_hit_spots.erase(spot)
	for slash in _slashes:
		slash.age += delta
	_slashes = _slashes.filter(func(slash: Dictionary) -> bool: return slash.age < SLASH_TIME)
	for ring in _rings:
		ring.age += delta
	_rings = _rings.filter(func(ring: Dictionary) -> bool: return ring.age < RING_TIME)
	for event in _pending:
		var ring_color: Variant = {"roll_start": Palette.STEEL_LIGHT, "landing": Palette.PINK, "strike_back": Palette.SPARK}.get(event.by)
		if ring_color != null and _rings.size() < 24:
			_rings.append({"at": World.to_screen(event.position, event.height), "color": ring_color, "age": 0.0})
	# A mutation that acts all through the roll leaves a streak along it while it does.
	for cat in arena.cats:
		if cat.dodging_for > 0.0 and cat.mutations.keys().any(func(mutation: String) -> bool: return Upgrades.MUTATION_WHEN.get(mutation, "") == "through"):
			_droplets.append({"position": cat.body.position, "height": cat.body.height + 0.1, "rise": 0.0,
				"velocity": Vector2.ZERO, "color": Palette.PINK, "stains": false})
	for event in _pending:
		if event.get("damage", 0.0) <= 0.0:
			continue
		_hit_spots[_spot_of(event.position)] = _clock
		var by: String = event.by
		var source: String = event.get("source", "")
		var direction: Vector2 = event.direction if event.direction != Vector2.ZERO else Vector2.RIGHT
		if by == "blade" and source in BLUNT:
			# A blunt blow thumps: a ring of dust off what it hit, no cut.
			if _rings.size() < 24:
				_rings.append({"at": World.to_screen(event.position, event.height), "color": Palette.DRY_GRASS, "age": 0.0})
		elif by == "blade" and _form(source) == "thrust" and _slashes.size() < 60:
			# A thrust stabs straight through, along the way it went in.
			_slashes.append({"at": World.to_screen(event.position, event.height), "across": direction, "age": 0.0, "thrust": true})
		elif by in SLASHING and _slashes.size() < 60:
			# A cut runs across the way the blade swept.
			_slashes.append({"at": World.to_screen(event.position, event.height), "across": direction.orthogonal(), "age": 0.0})
		if source in STICKS and by == "round":
			_mark(event.position, event.height, "stuck:" + source, direction, 0.5)
		var specks: Array = []
		match by:
			"round": specks = [Palette.SPARK, Palette.STEEL_LIGHT]
			"fire": specks = [Palette.HI_VIS, Palette.SPARK]
			"poison": specks = [Palette.LEAF_LIGHT, Palette.MOSS]
			"bleed": specks = [Palette.BLOOD if blood else Palette.SMOKE]
		for color: Color in specks:
			_droplets.append({
				"position": event.position, "height": maxf(event.height, 0.05), "rise": randf_range(0.6, 1.4),
				"velocity": (-direction).rotated(randf_range(-1.0, 1.0)) * randf_range(0.3, 0.9), "color": color, "stains": false,
			})


## How a weapon fights, by name, worked out once.
func _form(weapon_name: String) -> String:
	if weapon_name.is_empty() or not Upgrades.WEAPON_NAMES.has(weapon_name):
		return ""
	if not _forms.has(weapon_name):
		_forms[weapon_name] = Upgrades.form_of(Weapon.named(weapon_name))
	return _forms[weapon_name]


## Something left lying a while, or sticking out of where it struck.
func _mark(position: Vector2, height: float, kind: String, way: Vector2, life: float, color := Palette.OUTLINE, size := Vector2.ONE) -> void:
	_marks.append({"position": position, "height": height, "kind": kind, "way": way, "age": 0.0, "life": life, "color": color, "size": size})
	if _marks.size() > MOST_MARKS:
		_marks.pop_front()


## Fireflies: each rises from where something fell to hang a little off the ground, bobbing and
## blinking in its own time, a bigger worth a bigger light; one coming to a cat streaks in, lit
## up. Only those on screen are drawn, a pixel or a few each, so a field of hundreds is cheap.
const FIREFLY_RISES := 0.6
const FIREFLY_HANGS := 0.35


func _draw_fireflies() -> void:
	var lights := arena.fireflies
	if _firefly_sheet == null:
		_firefly_sheet = ImageTexture.create_from_image(firefly_sheet())
	var across := FIREFLY_MIDDLE.x * 2.0 + 1.0
	var size := Vector2(across, across)
	var seen := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var area := Rect2(seen.position / World.PIXELS_PER_METER, seen.size / World.PIXELS_PER_METER).grow(1.0)
	for slot in lights.within(area):
		var worth := lights.worth[slot]
		var ground := World.to_screen(lights.at[slot])
		var coming := lights.speed[slot] > 0.0
		var risen := clampf((arena.time - lights.born[slot]) / FIREFLY_RISES, 0.0, 1.0)
		var phase := slot * 1.7
		var height := FIREFLY_HANGS * (1.0 - (1.0 - risen) * (1.0 - risen))
		if not coming:
			height += sin(_clock * 2.3 + phase) * 0.04
		var spot := World.to_screen(lights.at[slot], height).round()
		if not coming:
			spot.x += roundf(sin(_clock * 1.1 + phase * 0.6) * 1.0)
		draw_rect(Rect2(ground, Vector2.ONE), Palette.GROUND_SHADOW)
		# Lit, a square of glow with the light at its middle (a big one's reaching further); dimmed,
		# a cross of it. Either way outlined, as everything he can pick up is, so it stands off the
		# fallen it rose from.
		var bright := coming or sin(_clock * 3.0 + phase) > -0.4
		var picture := 2 if not bright else (1 if worth >= Fireflies.SPLIT_FROM else 0)
		draw_texture_rect_region(_firefly_sheet, Rect2(spot - FIREFLY_MIDDLE, size), Rect2(Vector2(picture * across, 0.0), size))


## A firefly's three pictures (lit, lit and big, dimmed), drawn once, side by side on one sheet:
## each firefly is a single draw off it, however many are out.
const FIREFLY_MIDDLE := Vector2(3, 3)
var _firefly_sheet: ImageTexture


static func firefly_sheet() -> Image:
	var square: Array[Vector2i] = []
	var cross: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for x in range(-1, 2):
		for y in range(-1, 2):
			square.append(Vector2i(x, y))
	var reaching := square.duplicate()
	reaching.append_array([Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)])
	var across := int(FIREFLY_MIDDLE.x) * 2 + 1
	var sheet := Image.create(across * 3, across, false, Image.FORMAT_RGBA8)
	var pictures: Array = [[square, true], [reaching, true], [cross, false]]
	for index in pictures.size():
		var middle := Vector2i(FIREFLY_MIDDLE) + Vector2i(index * across, 0)
		var glow: Array[Vector2i] = pictures[index][0]
		# The outline one pixel round the glow, the glow, and its light at the middle while it's lit.
		for pixel in glow:
			for beside: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				sheet.set_pixelv(middle + pixel + beside, Palette.OUTLINE)
		for pixel in glow:
			sheet.set_pixelv(middle + pixel, Palette.FIREFLY_GLOW)
		if pictures[index][1]:
			sheet.set_pixelv(middle, Palette.FIREFLY)
	return sheet


## What's lying about from the fight: spent cases glinting, scorch fading from black to earth, and
## arrows, bolts, nails and darts stuck where they struck, their ends out.
func _draw_marks() -> void:
	for mark in _marks:
		if not _seen.has_point(mark.position):
			continue
		var kind: String = mark.kind
		var at := World.to_screen(mark.position, mark.height)
		if kind == "case":
			draw_rect(Rect2(at, Vector2.ONE), Palette.BRASS_LIGHT if mark.age < 1.0 else Palette.BRASS)
		elif kind == "piece":
			# A hard hat knocked off, or a piece of a machine, lying where it came down.
			var size: Vector2 = mark.size
			var box := Rect2((at - (size / 2.0).floor()), size)
			draw_rect(box.grow(1), Palette.OUTLINE)
			draw_rect(box, mark.color)
		elif kind.begins_with("scorch"):
			var radius: float = mark.way.x * World.PIXELS_PER_METER
			var color := Palette.BURNT if mark.age < mark.life * 0.6 else Palette.MUD_DARK
			var count := int(TAU * radius / 2.0)
			for index in count:
				var angle: float = TAU * index / count + mark.position.x
				var reach: float = radius * (0.4 + 0.6 * fmod(index * 0.618, 1.0))
				draw_rect(Rect2((at + Vector2.from_angle(angle) * reach).floor(), Vector2.ONE), color)
		elif kind.begins_with("stuck:"):
			# Its end sticking out back the way it came.
			var back: Vector2 = -mark.way
			var length: int = 4 if kind == "stuck:nail_gun" else (3 if kind == "stuck:sumpit" else 6)
			var shaft: Color = Palette.STEEL if kind == "stuck:nail_gun" else (Palette.CREAM if kind == "stuck:sumpit" else Palette.BARK_LIGHT)
			for step in length:
				draw_rect(Rect2((at + back * step).floor(), Vector2.ONE), shaft)
			if kind == "stuck:panah":
				draw_rect(Rect2((at + back * (length - 1) + Vector2(-back.y, back.x)).floor(), Vector2.ONE), Palette.CLOTH_LIGHT)


## The spot a place falls in, for the hits just landed there.
static func _spot_of(position: Vector2) -> Vector2i:
	return Vector2i((position / HIT_SPOT).floor())


## Whether something standing there was just hit.
func _just_hit(position: Vector2) -> bool:
	return _hit_spots.has(_spot_of(position))


## What happening to a cat bleeds: a saw or the Great Tiger's claws catching them, or going down.
## Bites bleed whoever's bitten.
const CAT_HURT: Array[String] = ["saw", "claws", "downed"]


## Each hit throws droplets out along it and up. They fall under gravity and stain the ground
## where they land; stains dry, and in time are gone. With blood off, the same hits throw up
## dust and fur, which leave nothing.
func _bleed(delta: float) -> void:
	_feel_hits(delta)
	for event in _pending:
		if event.by in ["lunge", "rev", "cut", "leap", "poison", "fire", "trampled", "crouch", "pounce", "swipe", "roar", "roof_alight", "stolen", "escaped", "bucket"]:
			continue
		if event.by in ["smoke", "doused"] or Creature.KINDS.has(event.get("kind", "")) and Creature.KINDS[event.kind].get("spirit", false) and event.by != "bite":
			# A spirit hit throws embers and ash, never blood; gone, it goes out in a puff. Smoke
			# where a monkey lands, and steam off a fire put out.
			var color: Color = Palette.SPARK
			var count := 3
			if event.by == "smoke" or event.by == "doused":
				color = Palette.SMOKE if event.by == "smoke" else Palette.OFF_WHITE
				count = 24
			elif event.killed:
				count = 10
			for index in count:
				_droplets.append({
					"position": event.position + Vector2.from_angle(randf() * TAU) * randf() * event.get("radius", 0.1) * 0.5,
					"height": maxf(event.height, 0.05), "rise": randf_range(0.6, 1.8),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.2, 0.9),
					"color": color if index % 3 else (Palette.HI_VIS if color == Palette.SPARK else Palette.SMOKE), "stains": false,
				})
			continue
		if event.by == "up":
			# Back on their feet: a ring of light thrown up round them.
			for index in 12:
				_droplets.append({
					"position": event.position, "height": 0.1, "rise": randf_range(1.0, 1.8),
					"velocity": Vector2.from_angle(index * TAU / 12.0) * 0.9,
					"color": Palette.SPARK if index % 2 else Palette.OFF_WHITE, "stains": false,
				})
			continue
		if event.by.begins_with("cub_"):
			# The cub coming down: its element thrown out round it, as wide as it reaches.
			var reach: float = event.get("radius", 0.7)
			var colors: Array = ELEMENT_COLORS[event.by.trim_prefix("cub_")]
			for index in int(18 * reach):
				var angle := TAU * index / int(18 * reach)
				_droplets.append({
					"position": event.position + Vector2.from_angle(angle) * 0.15, "height": 0.05, "rise": randf_range(0.3, 1.4),
					"velocity": Vector2.from_angle(angle) * reach * randf_range(1.2, 2.0), "color": colors[index % colors.size()], "stains": false,
				})
			continue
		if event.by == "thud":
			# An arrow, a bolt or a nail into something standing stays in it a while.
			if event.get("source", "") in STICKS:
				_mark(event.position, event.height, "stuck:" + event.source, event.direction, 3.0)
			# A round into something standing: a few chips off it.
			for index in 3:
				_droplets.append({
					"position": event.position, "height": event.height, "rise": randf_range(0.4, 1.0),
					"velocity": -event.direction * randf_range(0.3, 0.9) + Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3)),
					"color": Palette.SMOKE if index % 2 else Palette.BARK_LIGHT, "stains": false,
				})
			continue
		if event.by == "snap" or event.by == "ignite":
			# A bamboo spear splitting, or oil catching: splinters or sparks thrown up.
			for index in 8:
				_droplets.append({
					"position": event.position, "height": 0.2, "rise": randf_range(0.6, 1.8),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.2),
					"color": (Palette.DRY_GRASS if index % 2 else Palette.MOSS) if event.by == "snap" else (Palette.SPARK if index % 2 else Palette.HI_VIS), "stains": false,
				})
			continue
		if event.by == "dust":
			# The dust he kicks up: a low cloud of it, as wide as it reaches, slow to settle.
			var radius: float = event.get("radius", 1.0)
			for index in int(26 * radius):
				_droplets.append({
					"position": event.position + Vector2.from_angle(randf() * TAU) * randf() * radius * 0.6, "height": 0.02,
					"rise": randf_range(0.3, 0.9), "velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.2, 0.9) * radius,
					"color": Palette.DRY_GRASS if index % 3 == 0 else Palette.SMOKE, "stains": false,
				})
			continue
		if event.by == "beat":
			# A beat of the drum: a ring of dust thrown up off the ground, as wide as it shoves.
			var reach: float = event.get("radius", 1.5)
			for index in 20:
				var angle := TAU * index / 20.0
				_droplets.append({
					"position": event.position + Vector2.from_angle(angle) * 0.3, "height": 0.02, "rise": randf_range(0.2, 0.6),
					"velocity": Vector2.from_angle(angle) * reach * randf_range(1.6, 2.2), "color": Palette.SMOKE if index % 2 else Palette.DRY_GRASS, "stains": false,
				})
			continue
		if event.by == "snared":
			# The loop pulled tight: rattan fibers thrown up.
			for index in 6:
				_droplets.append({
					"position": event.position, "height": 0.05, "rise": randf_range(0.4, 1.0),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.3, 0.8), "color": Palette.LEATHER_LIGHT, "stains": false,
				})
			continue
		if event.by == "slipstream":
			# A crewmate caught in his wake: a streak of air pulled along behind them.
			for index in 5:
				_droplets.append({
					"position": event.position - event.direction * (0.1 + index * 0.08), "height": 0.15 + (index % 2) * 0.1,
					"rise": 0.1, "velocity": event.direction * randf_range(1.0, 2.0), "color": Palette.OFF_WHITE, "stains": false,
				})
			continue
		if event.by == "strike_back":
			# Steel meeting what came for him: sparks all round, nothing that stains.
			for index in 14:
				_droplets.append({
					"position": event.position, "height": event.height, "rise": randf_range(0.2, 1.4),
					"velocity": Vector2.from_angle(TAU * index / 14.0) * randf_range(1.5, 3.0),
					"color": Palette.SPARK if index % 2 else Palette.STEEL_LIGHT, "stains": false,
				})
			continue
		if event.by == "blast":
			# Scorched where it burst, black, fading to earth.
			_mark(event.position, 0.0, "scorch", Vector2(event.get("radius", 0.5) * 0.8, 0.0), 20.0)
			# Earth and smoke thrown up, and a flash, as wide as the blast; no blood of its own.
			var radius: float = event.get("radius", 1.0)
			for index in int(16 * radius) + 6:
				_droplets.append({
					"position": event.position, "height": 0.02, "rise": randf_range(1.0, 3.0),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.5, 2.5) * radius,
					"color": [Palette.SMOKE, Palette.MUD_LIGHT, Palette.SPARK][index % 3], "stains": false,
				})
			continue
		if event.by == "crack" or event.by == "set_down":
			# Bamboo splitting, or set down on the ground: splinters, or a little dust.
			var cracking: bool = event.by == "crack"
			for index in 12 if cracking else 5:
				_droplets.append({
					"position": event.position, "height": 0.1, "rise": randf_range(0.5, 1.8),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.2),
					"color": (Palette.DRY_GRASS if index % 2 else Palette.MOSS) if cracking else Palette.SMOKE, "stains": false,
				})
			continue
		if event.by == "jaws_shut":
			# Wood chips and earth thrown up where the jaws came down.
			for index in 16:
				_droplets.append({
					"position": event.position, "height": 0.05, "rise": randf_range(0.8, 2.4),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.4, 1.6),
					"color": [Palette.DRY_GRASS, Palette.MUD_LIGHT, Palette.BARK_LIGHT][index % 3], "stains": false,
				})
			continue
		if (event.get("kind", "") == "machine" or event.get("kind", "") == "joint") and event.killed:
			var broken := Wear.target_of(event, arena) as Machine
			if broken != null:
				_break_up(broken)
		if event.get("kind", "") == "machine" or event.get("kind", "") == "joint":
			# Steel throws sparks, not blood; the open joint bleeds dark hydraulic fluid.
			var fluid: bool = event.kind == "joint"
			for index in 6 if fluid else 4:
				_droplets.append({
					"position": event.position, "height": event.height, "rise": randf_range(0.3, 1.4),
					"velocity": event.direction * randf_range(-1.2, -0.3) + Vector2(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8)),
					"color": Palette.BURNT if fluid else (Palette.SPARK if index % 2 else Palette.STEEL_LIGHT), "stains": false,
				})
			continue
		if event.by == "cage_open":
			for index in 8:
				_droplets.append({
					"position": event.position, "height": 0.3, "rise": randf_range(0.6, 1.6),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.4, 1.2),
					"color": Palette.STEEL_LIGHT if index % 2 else Palette.SPARK, "stains": false,
				})
			continue
		if event.by == "firefly":
			for index in 2:
				_droplets.append({
					"position": event.position, "height": 0.25, "rise": randf_range(0.6, 1.0),
					"velocity": Vector2(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4)), "color": Palette.FIREFLY, "stains": false,
				})
			continue
		if event.by == "pickup" or event.by == "paper":
			for index in 3:
				_droplets.append({
					"position": event.position, "height": 0.15, "rise": randf_range(0.8, 1.4),
					"velocity": Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3)), "color": Palette.SPARK, "stains": false,
				})
			continue
		if event.by == "landing":
			for index in 8:
				_droplets.append({
					"position": event.position, "height": 0.02, "rise": randf_range(0.4, 1.0),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.4, 1.2),
					"color": Palette.SMOKE, "stains": false,
				})
			continue
		if event.by == "stomp" or event.by == "fall":
			# The ground thrown up: dust and clods, no blood.
			for index in 18:
				_droplets.append({
					"position": event.position, "height": 0.02, "rise": randf_range(0.8, 2.0),
					"velocity": Vector2.from_angle(randf() * TAU) * randf_range(0.5, 2.0),
					"color": Palette.SMOKE if index % 3 else Palette.MUD_LIGHT, "stains": false,
				})
			continue
		if event.get("kind", "") == "structure" or event.by == "structure_down":
			# What the goal asks him to break bleeds nothing: a crate or a saw's bench throws
			# splinters, a generator or a fuel drum sparks, a handful at a hit and a burst as it goes.
			var steel: bool = event.get("structure", event.get("kind", "")) in ["generator", "fuel"]
			for index in 16 if event.by == "structure_down" else 4:
				_droplets.append({
					"position": event.position, "height": maxf(event.height, 0.1), "rise": randf_range(0.6, 1.8),
					"velocity": -event.direction * randf_range(0.3, 0.9) + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6)),
					"color": (Palette.SPARK if index % 2 else Palette.STEEL_LIGHT) if steel else (Palette.BARK_LIGHT if index % 2 else Palette.SMOKE),
					"stains": false,
				})
			continue
		# Only a hit bleeds: one that did damage, a bite, or a cat caught by a saw or the Great
		# Tiger's claws, or going down. The rest is the fight going on (a call, a fire set, a boss
		# arriving, a ledger opened, a roll starting), and throws nothing.
		if not (event.has("damage") or event.by == "bite" or (event.get("kind", "") == "cat" and event.by in CAT_HURT)):
			continue
		var count := 6 if event.killed else 3
		for index in count:
			var spray: Vector2 = event.direction * randf_range(0.4, 1.4) + Vector2(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))
			_droplets.append({
				"position": event.position, "height": event.height, "velocity": spray, "rise": randf_range(0.4, 1.6),
				"color": Palette.BLOOD if blood else (Palette.RAT_LIGHT if index % 2 == 0 else Palette.SMOKE),
				"stains": blood,
			})
	_pending.clear()
	var flying: Array[Dictionary] = []
	for droplet in _droplets:
		if droplet.get("floats", false):
			# Smoke rises on warm air, drifts, and thins out.
			droplet.life -= delta
			droplet.height += droplet.rise * delta
			droplet.position += droplet.velocity * delta
			if droplet.life > 0.0:
				flying.append(droplet)
			continue
		droplet.rise -= Body.GRAVITY * delta
		droplet.height += droplet.rise * delta
		droplet.position += droplet.velocity * delta
		if droplet.height > 0.0:
			flying.append(droplet)
		elif droplet.stains:
			_stains.append({"position": droplet.position, "age": 0.0})
		elif droplet.has("mark") and droplet.height <= 0.0:
			_mark(droplet.position, 0.0, droplet.mark, Vector2.RIGHT, droplet.get("lies_for", 6.0), droplet.color, droplet.get("size", Vector2.ONE))
	_droplets = flying
	for mark in _marks:
		mark.age += delta
	_marks = _marks.filter(func(mark: Dictionary) -> bool: return mark.age < mark.life)
	var lasting: Array[Dictionary] = []
	for stain in _stains:
		stain.age += delta
		if stain.age < STAIN_LASTS:
			lasting.append(stain)
	_stains = lasting
	while _stains.size() > MOST_STAINS:
		_stains.pop_front()


func _kick_dust(body: Body) -> void:
	for index in 2:
		_dust.append({
			"position": body.position + Vector2(randf_range(-0.08, 0.08), randf_range(-0.03, 0.03)),
			"height": 0.01, "velocity": Vector2(randf_range(-0.4, 0.4), randf_range(-0.2, 0.2)),
			"rise": randf_range(0.3, 0.8), "life": randf_range(0.25, 0.5),
		})


## Dust from a roll is real particles: thrown up, falling back, gone when it settles.
func _settle_dust(delta: float) -> void:
	var settling: Array[Dictionary] = []
	for speck in _dust:
		speck.life -= delta
		speck.rise -= Body.GRAVITY * 0.3 * delta
		speck.height = maxf(speck.height + speck.rise * delta, 0.0)
		speck.position += speck.velocity * delta
		if speck.life > 0.0:
			settling.append(speck)
	_dust = settling


## A giant's shadow, stretched along the ground as he falls; and while he winds up a stomp, the
## boot's shadow where it will land, rimmed in hi-vis: the warning.
func _draw_giant_shadow(giant: Giant) -> void:
	var feet := World.to_screen(giant.body.position)
	var lean := giant.fall_direction * Giant.TALL * sin(giant.fall_angle)
	var end := World.to_screen(giant.body.position + lean)
	_thick(feet, end, 8, Palette.GROUND_SHADOW, 0)
	draw_rect(Rect2(feet + Vector2(-11, -2), Vector2(22, 4)), Palette.GROUND_SHADOW)
	if giant.state == Giant.State.REVVING:
		# The saw's arc marked on the ground while he revs: the warning, like the boot's shadow.
		var angle := giant.sweep_center - Giant.SAW_ARC * 0.5
		while angle <= giant.sweep_center + Giant.SAW_ARC * 0.5:
			for reach in [Giant.SAW_REACH, Giant.SAW_REACH * 0.55]:
				draw_rect(Rect2(World.to_screen(giant.body.position + Vector2.from_angle(angle) * reach), Vector2.ONE), Palette.HI_VIS)
			angle += 0.07
	if giant.state == Giant.State.WINDING:
		var boot := World.to_screen(giant.foot)
		var size := Vector2(14, 6) * (1.0 - giant.foot_height / Giant.BOOT_HEIGHT * 0.3)
		draw_rect(Rect2(boot - size / 2.0 - Vector2.ONE, size + Vector2(2, 2)), Palette.HI_VIS, false, 1.0)
		draw_rect(Rect2(boot - size / 2.0, size), Palette.GROUND_SHADOW)


## A logging worker, built as a rig of joints in three dimensions (across his body, up it, and
## forward along the way he faces) and projected the way the scene is. The same rig shows his
## front walking toward the viewer, his back walking away, his side walking across, and
## foreshortens as he topples. Parts draw far to near, so the nearer leg covers the further.
## Legs stride with the ground he covers; arms swing against them.
## How far under the rest of a giant his legs are put, in depth.
const LEGS_UNDER := 10.0


func _draw_giant(giant: Giant) -> void:
	var phase: float = _walked.get(giant, 0.0) / GIANT_STRIDE * TAU
	var walking := giant.body.velocity.length() > 0.05
	var stride := sin(phase) * 0.32 if walking else 0.0
	var lift := maxf(cos(phase), 0.0) * 0.06 if walking else 0.0
	var dissolve := clampf((giant.fallen_for - (Arena.FELLED_LASTS - 1.5)) / 1.5, 0.0, 1.0)
	var hip := 0.92
	var shoulder := 1.42
	# Each foot: [across, up, forward]. The right boot comes up for a stomp.
	var right_foot := [0.12, lift, stride]
	var left_foot := [-0.12, maxf(-cos(phase), 0.0) * 0.06 if walking else 0.0, -stride]
	if giant.state == Giant.State.WINDING:
		right_foot = [0.12, giant.foot_height, 0.4]
	var parts: Array[Dictionary] = []
	for leg: Array in [[0.12, right_foot, Palette.CLOTH], [-0.12, left_foot, Palette.CLOTH_SHADOW]]:
		var foot: Array = leg[1]
		# His legs go under the rest of him, whichever way he faces: the vest hangs over the tops of
		# his trousers, never the other way about. Between the two legs, the nearer is over.
		parts.append(_part(giant, [leg[0], hip, 0.0], foot, 6, leg[2], -LEGS_UNDER))
		parts.append(_part(giant, foot, [foot[0], foot[1], foot[2] + 0.14], 5, Palette.LEATHER_LIGHT if leg[0] > 0.0 else Palette.LEATHER, -LEGS_UNDER))
	for arm: Array in [[0.25, -1.0, Palette.SKIN], [-0.25, 1.0, Palette.SKIN_SHADOW]]:
		# With a chainsaw, both hands are on it, held in front of him.
		var hand: Array = [arm[0] * 0.35, 0.95, 0.35] if giant.has_chainsaw() and giant.standing() else [arm[0] * 1.1, 0.86, stride * 0.6 * arm[1]]
		parts.append(_part(giant, [arm[0], shoulder, 0.0], hand, 4, arm[2]))
		# A hand at the end of it, a little wider than the arm, in a work glove.
		parts.append(_part(giant, hand, hand, 5, Palette.LEATHER_LIGHT if arm[0] > 0.0 else Palette.LEATHER, 0.01))
	if giant.has_chainsaw():
		_add_chainsaw(giant, parts)
		# Ear defenders over the hard hat's straps.
		for across in [-0.1, 0.1]:
			parts.append(_part(giant, [across, 1.57, 0.02], [across, 1.57, 0.02], 3, Palette.STEEL_DARK, 0.05, 4))
	# A planter's clean green shirt, no reflective band; everyone else's hi-vis vest with one.
	var planter := giant.kind == "planter"
	parts.append(_part(giant, [0.0, hip, 0.0], [0.0, shoulder, 0.0], 14, Palette.LEAF if planter else Palette.HI_VIS))
	# His belt, where his trousers meet the vest, with its buckle in front.
	parts.append(_part(giant, [0.0, hip + 0.02, 0.0], [0.0, hip + 0.02, 0.0], 14, Palette.LEATHER, 0.01, 2))
	parts.append(_part(giant, [0.0, hip + 0.02, 0.08], [0.0, hip + 0.02, 0.08], 2, Palette.BRASS_LIGHT, 0.02, 2))
	if planter:
		parts.append(_part(giant, [0.06, 1.3, 0.07], [0.06, 1.3, 0.07], 2, Palette.CREAM, 0.02))
	else:
		parts.append(_part(giant, [0.0, 1.15, 0.0], [0.0, 1.15, 0.0], 14, Palette.STEEL_LIGHT, 0.01, 2))
	parts.append(_part(giant, [0.0, 1.5, 0.02], [0.0, 1.62, 0.02], 9, Palette.SKIN, 0.02))
	if not _hatless.has(giant):
		parts.append(_part(giant, [0.0, 1.66, 0.02], [0.0, 1.7, 0.02], 11, _hat_color(giant), 0.03, 5))
		parts.append(_part(giant, [0.0, 1.64, -0.06], [0.0, 1.64, 0.16], 3, Palette.CLOTH if giant.kind == "handler" else Palette.BRASS, 0.04))
	else:
		# Bare-headed: his hair.
		parts.append(_part(giant, [0.0, 1.64, 0.0], [0.0, 1.66, 0.0], 9, Palette.CLOTH_SHADOW, 0.03, 3))
	if giant.kind == "handler":
		# The whistle on its cord at his chest.
		parts.append(_part(giant, [0.0, 1.4, 0.12], [0.0, 1.32, 0.12], 2, Palette.STEEL_LIGHT, 0.05))
	parts.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.depth < b.depth)
	for part in parts:
		_thick(part.from, part.to, part.width, part.color, dissolve, part.tall)
	for bar in _running_chain:
		var points := _limb(bar.from, bar.to)
		var shift := int(Time.get_ticks_msec() / 30) % 2
		for index in points.size():
			if (index + shift) % 2 == 0:
				draw_rect(Rect2(points[index] - Vector2(0, 2), Vector2.ONE), Palette.STEEL_LIGHT)
	_running_chain.clear()
	# Seen from the front, his eyes under the brim.
	if giant.facing.y > 0.35 and giant.standing():
		for across in [-0.04, 0.04]:
			draw_rect(Rect2(_giant_point(giant, across, 1.6, 0.09), Vector2.ONE), Palette.OUTLINE)
	if giant.standing() and giant.health < giant.most_health:
		var top := _giant_point(giant, 0.0, 1.88, 0.0)
		var share := giant.health / giant.most_health
		draw_rect(Rect2(top + Vector2(-12, 0), Vector2(24, 3)), Palette.GRAPHITE)
		draw_rect(Rect2(top + Vector2(-11, 1), Vector2(roundf(22 * share), 1)), Palette.HI_VIS)


## The chainsaw, from his hands to the tip of its bar: forward and down as he walks, raised as he
## revs, and low along the ground, following the sweep, as he cuts. The chain's teeth run along
## the bar while it's going.
func _add_chainsaw(giant: Giant, parts: Array[Dictionary]) -> void:
	if not giant.standing():
		return
	var handle_ground := _giant_ground(giant, 0.0, 0.95, 0.35)
	var handle_height := 0.95
	var tip_ground: Vector2
	var tip_height: float
	match giant.state:
		Giant.State.SWEEPING:
			var along := Vector2.from_angle(giant.saw_angle)
			handle_ground = giant.body.position + along * 0.4
			handle_height = 0.7
			tip_ground = giant.body.position + along * Giant.SAW_REACH
			tip_height = 0.2
		Giant.State.REVVING:
			tip_ground = _giant_ground(giant, 0.0, 1.25, 0.9)
			tip_height = 1.25
		_:
			tip_ground = _giant_ground(giant, 0.0, 0.7, 1.0)
			tip_height = 0.7
	var handle := World.to_screen(handle_ground, handle_height)
	var tip := World.to_screen(tip_ground, tip_height)
	var body_end := handle.lerp(tip, 0.25)
	var depth := (handle_ground.y + tip_ground.y) / 2.0 + 0.06
	parts.append({"from": handle, "to": body_end, "width": 6, "tall": 6, "color": Palette.HI_VIS, "depth": depth})
	parts.append({"from": body_end, "to": tip, "width": 3, "tall": 3, "color": Palette.STEEL, "depth": depth + 0.001})
	if giant.state in [Giant.State.REVVING, Giant.State.SWEEPING]:
		_running_chain.append({"from": body_end, "to": tip})


## A limb of the rig between two joints, with how near the viewer it is: further down the ground
## is nearer.
func _part(giant: Giant, from: Array, to: Array, width: int, color: Color, bias := 0.0, tall := 0) -> Dictionary:
	var middle := (_giant_ground(giant, from[0], from[1], from[2]) + _giant_ground(giant, to[0], to[1], to[2])) / 2.0
	return {
		"from": _giant_point(giant, from[0], from[1], from[2]), "to": _giant_point(giant, to[0], to[1], to[2]),
		"width": width, "tall": tall if tall > 0 else width, "color": color, "depth": middle.y + bias,
	}


## Where a joint stands over the ground: across his body, forward along his facing, and tipped
## over by his fall.
func _giant_ground(giant: Giant, across: float, up: float, forward: float) -> Vector2:
	var side := giant.facing.orthogonal()
	if side.y < 0.0:
		side = -side
	return giant.body.position + giant.facing * forward + side * across + giant.fall_direction * up * sin(giant.fall_angle)


func _giant_point(giant: Giant, across: float, up: float, forward: float) -> Vector2:
	return World.to_screen(_giant_ground(giant, across, up, forward), up * cos(giant.fall_angle))


## A thick limb from one point to another, outlined. Remains dissolving drop pixels in a fixed
## scatter as the stage goes from 0 to 1.
func _thick(from: Vector2, to: Vector2, width: int, color: Color, dissolve: float, tall := 0) -> void:
	var points := _limb(from, to)
	var size := Vector2(width, tall if tall > 0 else width)
	var half := size / 2.0
	for point in points:
		draw_rect(Rect2((point - half - Vector2.ONE).round(), size + Vector2(2, 2)), Palette.OUTLINE)
	# Three tones, where the material has them and the stroke is wide enough to show them: the
	# whole of it in shadow, then lit short of its bottom and right edges, then its own color short
	# of every edge. What's left is lit along the top and left and in shadow along the bottom and
	# right, over the stroke as a whole and not each step of it.
	var tones: Array = Palette.TONES.get(color, [])
	var shaded := not tones.is_empty() and size.x >= 4.0 and size.y >= 4.0
	var layers: Array = [[color, Vector2.ZERO, Vector2.ZERO]]
	if shaded:
		layers = [[tones[1], Vector2.ZERO, Vector2.ZERO], [tones[0], Vector2.ZERO, -Vector2.ONE], [color, Vector2.ONE, -Vector2(2, 2)]]
	for layer: Array in layers:
		for point in points:
			if dissolve > 0.0 and float(int(point.x * 7 + point.y * 13) % 17) / 17.0 < dissolve:
				continue
			draw_rect(Rect2((point - half).round() + layer[1], size + layer[2]), layer[0])