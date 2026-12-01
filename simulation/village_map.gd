class_name VillageMap
extends RefCounted
## The cats' village at the forest's edge, as a place to walk: a forest path coming in from the
## left, the village itself, and on its far side the path out to the clearing. Everything
## between runs happens here. The cats he's rescued live in it.
##
## When the story starts, the company's machines have already been through: every building is a
## ruin. Bringing them back, one by one, is how the village grows, and each opens what it holds.
## Runs headless at the arena's step, in meters and seconds.

## The whole of it, in meters: the forest path to the left of VILLAGE_FROM, the village to the
## right, two screens tall. The path runs along the middle, between PATH_TOP and PATH_BOTTOM, and
## on through the village as its road; the houses stand off it, up and down their own footpaths.
const SIZE := Vector2(37.0, 18.0)
const VILLAGE_FROM := 12.0
const PATH_TOP := 7.6
const PATH_BOTTOM := 10.4
## Where he stands on the title, on the forest path, and where he walks in to, in the village.
const TITLE_SPOT := Vector2(5.0, 9.0)
const HOME_SPOT := Vector2(19.0, 9.2)
## Where the Elder meets him, the first time he walks in: just inside the village.
const MEETING_SPOT := Vector2(14.6, 9.0)
## The exit: walking out through the gate, on the path, starts a run: he's seen off, and walks on
## off the village's right edge, into the forest. Off the path, the edge is trees. Coming home
## from a run, he walks back in from there.
const EXIT_FROM := 35.6
const RETURN_SPOT := Vector2(33.5, 9.0)
## Where he walks on to as he's seen off, past the edge and out of sight; where a villager with a
## word for him on the way stands, beside the path inside the gate; and how fast whoever has that
## word trots over.
const OFF_INTO_THE_FOREST := Vector2(38.6, 9.0)
const SEE_OFF_SPOT := Vector2(33.0, 11.0)
## The other way out: back down the forest path he first came in by, off the village's left edge.
## Where it starts, where he walks on to, where whoever sees him off stands on the path, and where
## he walks back in to, coming home that way.
const EXIT_WEST := 1.0
const OFF_TO_THE_WEST := Vector2(-1.6, 9.0)
const SEE_OFF_WEST := Vector2(4.6, 10.0)
const ELDER_AT_THE_WEST := Vector2(3.6, 8.0)
const RETURN_WEST := Vector2(6.5, 9.0)
const TROT_SPEED := 1.8
## How close to a door he has to be to use it, past a share of the building's width.
const DOOR_REACH := 0.7
## How fast he walks in a cutscene with a story to tell over it, how fast with none (his own
## full pace: nothing to wait for), and how fast the villagers amble.
const STROLL_SPEED := 1.4
const WALK_IN_SPEED := Cat.SPEED
const AMBLE_SPEED := 0.7
## Where the Elder keeps, in the square before the longhouse; where he stands to see him off, at
## the gate; and how far from him he stops when he walks out to meet him.
const ELDER_SPOT := Vector2(18.0, 4.2)
const ELDER_AT_THE_GATE := Vector2(34.6, 7.2)
const ELDER_MEETS := 1.0
## How far behind Tompel Jogiboy keeps, and how fast he trots to catch up.
const JOGI_HEEL := 0.9
const JOGI_SPEED := 3.0
## More than this far behind Tompel, in meters, he runs at this pace to catch up.
const JOGI_BEHIND := 1.5
const JOGI_CATCH_UP := 4.2
## How far from his spot he lets Tompel get before setting off, and how close he comes to settle.
const JOGI_SET_OFF := 1.2
const JOGI_SETTLE := 0.25
## His play: what he can get up to, how long he stands before he's bored (from, to), how fast he
## plays, how wide and fast his zoomies go round Tompel, and how long a sniff and a dig take.
const JOGI_PLAYS: Array[String] = ["zoomies", "chase", "dig"]
const JOGI_BORED := Vector2(2.5, 6.0)
const JOGI_PLAY_SPEED := 4.5
const ZOOMIES_RADIUS := 1.4
const ZOOMIES_TURN := 3.2
const JOGI_SNIFF_TIME := 0.9
const JOGI_DIG_TIME := 1.8
## How far outside a wall something pushed out of it ends up, in meters.
const EDGE_GAP := 0.001
## The buildings, by name: his home, the Elder's longhouse, the smithy, the huts, and the
## watchtower, the market and the healer's hut. Each is a ruin until
## it's restored, and stays solid either way: a ruin is still in the way.
## The longhouse heads the village square, and the smithy stands at its side.
const LONGHOUSE := Rect2(16.8, 2.0, 5.0, 1.6)
const SMITHY := Rect2(23.6, 4.6, 3.2, 1.5)
const SQUARE := Rect2(16.4, 3.6, 6.4, 4.0)
## The map of the forest, carved on a board at the gate: where the next run goes. It was never a
## ruin.
const BOARD := Rect2(34.3, 10.9, 1.2, 0.45)
## What the cats freed in the story bring back: Saffron's watchtower, Coffee and Cream's market stall
## across the road from the square, and Auntie Clove's healer's hut by the gate.
const WATCHTOWER := Rect2(31.0, 3.0, 1.4, 1.2)
const MARKET := Rect2(20.0, 11.4, 2.4, 1.2)
const HEALER := Rect2(32.8, 4.8, 2.0, 1.3)
## His own home: the first house in from the forest.
const HOME := Rect2(12.6, 4.6, 2.0, 1.3)
## The shrine the Great Tiger raises by the gate once there's peace with the forest: the way to the
## groves still sick from the company. It's never a ruin; until then, it isn't there at all.
const SHRINE := Rect2(33.4, 14.2, 1.6, 1.2)
## The huts, each at its own depth off the road: the weaver's first, by the way in.
const HUTS: Array[Rect2] = [
	Rect2(13.8, 12.0, 2.0, 1.4), Rect2(17.2, 14.4, 2.0, 1.4), Rect2(24.0, 12.4, 2.0, 1.4),
	Rect2(27.6, 14.8, 2.0, 1.4), Rect2(28.4, 1.6, 2.0, 1.3),
]
## What makes it a village and not a row of huts, each in the way where it stands, but for
## what's flat on the ground or overhead: the well in the square and a bench by it, the gardens
## behind the houses, the woodpile by the smithy, a washing line, rice drying on its mat, and the
## coconut palms; and by the gate, the statue of the Great Tiger.
const WELL := Rect2(18.9, 5.2, 0.9, 0.7)
const PROPS: Array[Dictionary] = [
	{"kind": "well", "footprint": WELL},
	{"kind": "bench", "footprint": Rect2(21.0, 6.2, 1.2, 0.35)},
	{"kind": "garden", "footprint": Rect2(12.4, 2.2, 2.6, 1.6)},
	{"kind": "garden", "footprint": Rect2(13.4, 14.8, 2.6, 1.6)},
	{"kind": "garden", "footprint": Rect2(30.4, 15.0, 2.4, 1.6)},
	{"kind": "woodpile", "footprint": Rect2(27.1, 5.4, 1.1, 0.5)},
	{"kind": "washing", "footprint": Rect2(21.0, 15.0, 2.6, 0.1), "flat": true},
	{"kind": "mat", "footprint": Rect2(30.0, 12.0, 1.8, 1.0), "flat": true},
	{"kind": "palm", "footprint": Rect2(15.5, 0.9, 0.3, 0.3)},
	{"kind": "palm", "footprint": Rect2(23.0, 1.6, 0.3, 0.3)},
	{"kind": "palm", "footprint": Rect2(16.6, 11.4, 0.3, 0.3)},
	{"kind": "palm", "footprint": Rect2(26.8, 16.4, 0.3, 0.3)},
	{"kind": "palm", "footprint": Rect2(32.6, 12.8, 0.3, 0.3)},
	# The Great Tiger, as the village's carvers saw him, generations ago, by the gate.
	{"kind": "statue", "footprint": Rect2(34.5, 6.9, 0.7, 0.45)},
]

var cat := Cat.new()
## The Elder, who has always been here, ruin or no ruin: gray, in his batik headcloth. He keeps by
## the longhouse, walks out to meet him when there's something to say, and comes to the gate to see
## him off. Where he's walking to, or nowhere (INF).
var elder := Cat.new()
var elder_to := Vector2.INF
## Jogiboy, who lives next door to the Elder and has decided Tompel is his friend: in Felterra
## everyone is equal, a dog as much as anyone. He goes everywhere Tompel goes in the village,
## trotting after him, and stands by him when he stops.
var jogi := Cat.new()
## Held at the Elder's door, for the story's opening: he trots up only once the story says he does.
var jogi_held := false
## Where there's something new for him, the nearest, or nowhere (INF): Jogiboy leads him there,
## a little way ahead along the road, and waits looking back, barking now and then to call him on.
## When Tompel walks the other way, he gives up and comes to heel, until Tompel stands still a
## moment and he tries again. Each bark counts up, for the view to hear and show.
var leads_to := Vector2.INF
var jogi_leading := false
var _gave_up_on := Vector2.INF
var _stood_for := 0.0
var _away_for := 0.0
var jogi_barks := 0
var _bark_in := 0.0
## What Jogiboy has to say about it, as Tompel comes and goes: "nearing" as he walks up to it,
## "lingering" when he's there and doesn't go in, "leaving" when he walks off from it. Each said
## counts up, for the view to put words to.
var jogi_moment := ""
var jogi_moments := 0
var _watching := Vector2.INF
var _was_near := false
var _said_nearing := false
var _lingered := 0.0
## How near counts as near, how far past it counts as walking off, how long at the door before he
## nudges, and how long between nudges.
const NEAR := 3.2
const WALKED_OFF := 5.0
const LINGER_NUDGE := 4.0
const LINGER_AGAIN := 7.0
## How soon he barks once he's waiting, and how often after, while Tompel doesn't come.
const BARK_FIRST := 0.4
const BARK_AGAIN := 2.6
## How far ahead of Tompel he leads, how close is there already, how long Tompel walks the other
## way before he gives up, and how long Tompel stands still before he tries again.
const LEAD_AHEAD := 2.2
const LEAD_THERE := 1.6
const LEAD_GIVES_UP := 0.6
const LEAD_AGAIN_AFTER := 1.5
var _jogi_trotting := false
## What Jogiboy's playing at ("" for nothing: following Tompel), and whether he's digging now; how
## long he's stood, and how long before he's bored of it; and where his play has got to.
var jogi_playing := ""
var jogi_digging := false
var _jogi_idle := 0.0
var _jogi_bored_after := 3.0
var _jogi_play_for := 0.0
var _jogi_dug_for := 0.0
var _jogi_lap := 0.0
var _jogi_spot := Vector2.ZERO
## The cats he's rescued, ambling about: each a Cat in its own coat, with where it's going.
var villagers: Array[Cat] = []
var names: Array[String] = []
var buildings: Array[Dictionary] = []
var random := RandomNumberGenerator.new()
var time := 0.0
## Where he's being walked to in a cutscene, or nowhere (INF): while he is, steering is ignored.
## And how fast: slower while a story is told over the walk.
var walking_to := Vector2.INF
var stroll_speed := STROLL_SPEED
## Whether he's being seen off, walking out of the village: whoever has a word for him on the way
## comes to the gate, and stays there, watching him go.
var seeing_off := false
## Seen off down the forest path, west, not out through the gate.
var going_west := false
var _amble_to: Array[Vector2] = []
## The villagers called over to say something, by index: they stay put until let go.
var _staying := {}
var _solids: Array[Rect2] = []
## The way to where each villager is going, around everything, and where it was found for; the
## Elder's the same; and the ground they're found over, walls and all.
var _ways: Array[FlowField] = []
var _ways_for: Array[Vector2] = []
var _elder_way: FlowField
var _elder_way_for := Vector2.INF
var _ground_plan: FlowField
## How long each villager has gone without getting nearer to where it's going, and the nearest
## it's been: one that can't get there goes somewhere else.
var _held_up: Array[float] = []
var _nearest: Array[float] = []
const GIVES_UP := 3.0


## Every building's name, in the order they stand.
static func building_names() -> Array[String]:
	var names_in_order: Array[String] = ["home", "longhouse", "smithy"]
	for index in HUTS.size():
		names_in_order.append("hut_%d" % index)
	names_in_order.append_array(["watchtower", "market", "healer", "shrine"])
	return names_in_order


## Where each building stands, by name.
static func footprint_of(building_name: String) -> Rect2:
	match building_name:
		"home": return HOME
		"longhouse": return LONGHOUSE
		"smithy": return SMITHY
		"watchtower": return WATCHTOWER
		"market": return MARKET
		"healer": return HEALER
		"shrine": return SHRINE
	return HUTS[building_name.trim_prefix("hut_").to_int()]


## The village as somewhere to fight in: its buildings, its props that aren't flat, and the forest
## either side of the path in, all standing for good.
static func standing() -> Array[Obstacle]:
	var walls: Array[Obstacle] = []
	for building_name in building_names():
		if building_name != "shrine":
			walls.append(Obstacle.from({"kind": "wall", "rect": footprint_of(building_name)}))
	walls.append(Obstacle.from({"kind": "wall", "rect": BOARD}))
	for prop: Dictionary in PROPS:
		if not prop.get("flat", false):
			walls.append(Obstacle.from({"kind": "wall", "rect": prop.footprint}))
	walls.append(Obstacle.from({"kind": "wall", "rect": Rect2(-1.0, -1.0, VILLAGE_FROM + 1.0, PATH_TOP + 1.0)}))
	walls.append(Obstacle.from({"kind": "wall", "rect": Rect2(-1.0, PATH_BOTTOM, VILLAGE_FROM + 1.0, SIZE.y - PATH_BOTTOM + 1.0)}))
	return walls


## What each of the cast wears, so they're told from the rescued, and from one another, at a
## glance: the smith his goggles, gloves and belt; the weaver her glasses and lace; the scout a
## lamp and a scarf; and so on. The rescued wear nothing.
const CAST_WEARS := {
	"Uncle Anvil": {"eyes": "goggles", "paws": "gloves", "waist": "tool_belt"},
	"Granny Whiskers": {"eyes": "safety_glasses", "body": "kebaya"},
	"Patch": {"neck": "bandana", "paws": "wristbands"},
	"Saffron": {"eyes": "headlamp", "neck": "scarf"},
	"Coffee": {"head": "peci"},
	"Cream": {"body": "batik_shirt"},
	"Auntie Clove": {"head": "caping", "waist": "jamu_flask"},
	"Skipper": {"body": "life_jacket"},
}


## The company's hard hats, brought home in a crate from the sawpits: once they're here, whoever
## the village rescued wears one, unless they've a hat of their own. It's what the Keepers see when
## they come for the village, a village of cats dressed like the men with the saws.
func _init(rescued: Array = [], restored: Array = [], seed_value := 39, hard_hats := false) -> void:
	random.seed = seed_value
	cat.weapons.clear()
	cat.body.position = TITLE_SPOT
	elder.weapons.clear()
	elder.coat = "gray"
	elder.gear = {"head": "batik_headcloth"}
	elder.body.position = ELDER_SPOT
	elder.facing = Vector2.DOWN
	jogi.weapons.clear()
	jogi.body.position = ELDER_SPOT + Vector2(-1.2, 0.5)
	buildings.append({"name": "home", "kind": "home", "footprint": HOME, "paint": 5})
	buildings.append({"name": "longhouse", "kind": "longhouse", "footprint": LONGHOUSE})
	buildings.append({"name": "smithy", "kind": "smithy", "footprint": SMITHY})
	for index in HUTS.size():
		buildings.append({"name": "hut_%d" % index, "kind": "hut", "footprint": HUTS[index], "paint": index})
	buildings.append({"name": "watchtower", "kind": "watchtower", "footprint": WATCHTOWER})
	buildings.append({"name": "market", "kind": "market", "footprint": MARKET})
	buildings.append({"name": "healer", "kind": "healer", "footprint": HEALER, "paint": 5})
	for building in buildings:
		building.restored = building.name in restored
	if "shrine" in restored:
		buildings.append({"name": "shrine", "kind": "shrine", "footprint": SHRINE, "restored": true})
	buildings.append({"name": "board", "kind": "board", "footprint": BOARD, "restored": true})
	for each: Dictionary in rescued:
		var villager := Cat.new()
		villager.weapons.clear()
		villager.coat = each.get("coat", "orange")
		villager.gear = (CAST_WEARS.get(each.get("name", ""), {}) as Dictionary).duplicate()
		if hard_hats and not villager.gear.has("head"):
			villager.gear.head = "hard_hat"
		villager.body.position = _somewhere_in_the_village()
		villagers.append(villager)
		names.append(each.get("name", ""))
		_amble_to.append(_somewhere_in_the_village())


## The building he's at the door of, by name, or "" if he isn't at one: close to the middle of
## the side facing the road, where its door is.
func at_door() -> String:
	for building in buildings:
		var footprint: Rect2 = building.footprint
		if cat.body.position.distance_to(door_of(footprint)) <= DOOR_REACH + footprint.size.x * 0.25:
			return building.name
	return ""


## Whether a building stands below the road, its door on its far side so it faces the road like
## the rest; but the map board, a sign, faces the village.
static func faces_up(footprint: Rect2) -> bool:
	return footprint.position.y > PATH_BOTTOM and footprint != BOARD


## The middle of a building's side that faces the road: its door.
static func door_of(footprint: Rect2) -> Vector2:
	return Vector2(footprint.get_center().x, footprint.position.y if faces_up(footprint) else footprint.end.y)


## Where he stands at a building's door, a step out from it.
static func door_step(footprint: Rect2) -> Vector2:
	return door_of(footprint) + Vector2(0.0, -0.45 if faces_up(footprint) else 0.45)


## The ground worn bare by feet: the square, and a footpath from every door to the road.
static func worn_ground() -> Array[Rect2]:
	var worn: Array[Rect2] = [SQUARE]
	var footprints: Array[Rect2] = [HOME, LONGHOUSE, SMITHY, WATCHTOWER, MARKET, HEALER]
	footprints.append_array(HUTS)
	for footprint in footprints:
		var door := door_of(footprint)
		var road := PATH_BOTTOM if faces_up(footprint) else PATH_TOP
		worn.append(Rect2(door.x - 0.45, minf(door.y, road), 0.9, absf(road - door.y)))
	return worn


## Everything in the way: the buildings, and the props that aren't flat. Nothing moves once
## built, so it's gathered once.
func _solid() -> Array[Rect2]:
	if _solids.is_empty():
		for building in buildings:
			_solids.append(building.footprint)
		for prop: Dictionary in PROPS:
			if not prop.get("flat", false):
				_solids.append(prop.footprint)
	return _solids


## Marks a building restored, as he sees it: the village keeps the record.
func show_restored(building_name: String) -> void:
	for building in buildings:
		if building.name == building_name:
			building.restored = true
			return
	# The shrine isn't a ruin brought back: it's raised where nothing stood.
	if building_name == "shrine":
		buildings.insert(buildings.size() - 1, {"name": "shrine", "kind": "shrine", "footprint": SHRINE, "restored": true})


## Walks him to a spot on his own, for a cutscene.
func walk_to(spot: Vector2) -> void:
	walking_to = spot


func walking() -> bool:
	return walking_to.is_finite()


## He walks on out of the village. Whoever has a word for him on the way, by who they are (see
## speaker_named), comes to the gate to say it; everyone else goes on with their day.
func see_off(speakers: Array = [], west := false) -> void:
	seeing_off = true
	going_west = west
	if "elder" in speakers:
		elder_to = ELDER_AT_THE_WEST if west else ELDER_AT_THE_GATE
	var others := 0
	for who in speakers:
		var index := names.find(who)
		if index >= 0:
			_amble_to[index] = (SEE_OFF_WEST + Vector2(0.8 * others, -0.3 * (others % 2))) if west else (SEE_OFF_SPOT + Vector2(-0.8 * others, 0.3 * (others % 2)))
			_staying[index] = true
			others += 1
	walk_to(OFF_TO_THE_WEST if west else OFF_INTO_THE_FOREST)


## The Elder walks out to meet him where he's going, stopping a step short of it and facing him.
func elder_meets(spot: Vector2) -> void:
	elder_to = spot + (ELDER_SPOT - spot).normalized() * ELDER_MEETS


## A villager with something to say comes over to where he'll be, and stays there until let go.
func call_over(who: String, spot: Vector2) -> void:
	var index := names.find(who)
	if index < 0:
		return
	_amble_to[index] = spot + Vector2(1.0, -0.6)
	_staying[index] = true


## Everyone who was called over goes about their day again.
func let_go() -> void:
	for index in _staying:
		_amble_to[index] = _somewhere_in_the_village()
	_staying.clear()


## The Elder goes back to his place by the longhouse.
func elder_home() -> void:
	elder_to = ELDER_SPOT


## Who's speaking a line, by who they are: "elder", "tompel", "jogiboy", or a villager's name. Nobody, if
## they aren't in the village.
func speaker_named(who: String) -> Cat:
	match who:
		"elder": return elder
		"tompel": return cat
		"jogiboy": return jogi
	var index := names.find(who)
	return villagers[index] if index >= 0 else null


## Whether he's out of sight past the village's edge, seen off.
func gone() -> bool:
	return cat.body.position.x >= SIZE.x + 1.0


## Whether he's walked out through the gate onto the path to the forest: he's seen off.
func leaving() -> bool:
	var at := cat.body.position
	return (at.x >= EXIT_FROM or leaving_west()) and at.y > PATH_TOP and at.y < PATH_BOTTOM


## Whether he's walked off down the forest path the other way, west: that's a way out too.
func leaving_west() -> bool:
	var at := cat.body.position
	return at.x <= EXIT_WEST and at.y > PATH_TOP and at.y < PATH_BOTTOM


func step(delta: float) -> void:
	time += delta
	_step_elder(delta)
	_step_jogi(delta)
	if walking():
		var toward := walking_to - cat.body.position
		if toward.length() < 0.05:
			walking_to = Vector2.INF
			cat.steering = Vector2.ZERO
		else:
			cat.steering = toward.normalized() * minf(stroll_speed / Cat.SPEED, 1.0)
	_move(cat, cat.steering * Cat.SPEED, delta)
	for index in villagers.size():
		var villager := villagers[index]
		var toward := _amble_to[index] - villager.body.position
		if toward.length() < 0.2:
			# A moment's pause, then somewhere else.
			if _staying.has(index):
				# At the gate watching him go, or by him, talking.
				villager.facing = (cat.body.position - villager.body.position).normalized()
			elif random.randf() < delta * 0.5:
				_amble_to[index] = _somewhere_in_the_village()
			_move(villager, Vector2.ZERO, delta)
		else:
			# The way round whatever's between, not straight into it.
			while _ways.size() <= index:
				_ways.append(null)
				_ways_for.append(Vector2.INF)
				_held_up.append(0.0)
				_nearest.append(INF)
			if _ways_for[index] != _amble_to[index]:
				_ways[index] = _way_to(_amble_to[index])
				_ways_for[index] = _amble_to[index]
				_nearest[index] = INF
			if toward.length() < _nearest[index] - 0.05:
				_held_up[index] = 0.0
				_nearest[index] = toward.length()
			else:
				_held_up[index] += delta
			if _held_up[index] >= GIVES_UP and not _staying.has(index):
				# It can't get there from here: somewhere else, then.
				_held_up[index] = 0.0
				_amble_to[index] = _somewhere_in_the_village()
			var going := _ways[index].way(villager.body.position, _amble_to[index])
			villager.steering = going
			_move(villager, going * (TROT_SPEED if seeing_off and _staying.has(index) else AMBLE_SPEED), delta)


## The Elder walks where he's going, at a trot to the gate and an old cat's pace otherwise; there,
## he turns to him.
func _step_elder(delta: float) -> void:
	var toward := (elder_to - elder.body.position) if elder_to.is_finite() else Vector2.ZERO
	if toward.length() < 0.05:
		elder_to = Vector2.INF
		_move(elder, Vector2.ZERO, delta)
		if elder.body.position.distance_to(cat.body.position) < 4.0:
			elder.facing = (cat.body.position - elder.body.position).normalized()
		return
	if _elder_way_for != elder_to:
		_elder_way = _way_to(elder_to)
		_elder_way_for = elder_to
	_move(elder, _elder_way.way(elder.body.position, elder_to) * (TROT_SPEED if seeing_off else AMBLE_SPEED * 1.6), delta)


## Jogiboy follows Tompel at his heels, a step behind and to the side. While Tompel walks, he keeps
## pace with him, smoothly, catching up a little faster when he's fallen behind; when Tompel stops,
## he comes up and stands by him, and only sets off again once Tompel has got well ahead. Not
## fussing at every step keeps him from stopping and starting. Seeing him off, he waits at the gate.
func _step_jogi(delta: float) -> void:
	if jogi_held:
		_move(jogi, Vector2.ZERO, delta)
		var to_them := cat.body.position - jogi.body.position
		if absf(to_them.x) > 0.3:
			jogi.facing = Vector2(signf(to_them.x), 0.0)
		return
	_watch_him(delta)
	if _lead(delta):
		return
	var goal := cat.body.position - cat.facing * JOGI_HEEL + cat.facing.orthogonal() * 0.35
	if seeing_off:
		goal = Vector2(EXIT_WEST + 1.4, PATH_BOTTOM - 0.4) if going_west else Vector2(EXIT_FROM - 0.6, PATH_BOTTOM - 0.4)
	var toward := goal - jogi.body.position
	var walking := cat.body.velocity.length() > 0.2 and not seeing_off
	if walking or seeing_off:
		jogi_playing = ""
		jogi_digging = false
		_jogi_idle = 0.0
	if walking:
		# Keeping pace: going the way Tompel goes, as fast, and closing on his spot a little more
		# for every step behind, never past a trot.
		_jogi_trotting = true
		var way := _jogi_way_to(goal)
		# Well behind, he runs to catch up: a dog's faster than a cat when he means it.
		var pace := JOGI_CATCH_UP if toward.length() > JOGI_BEHIND else JOGI_SPEED
		if way.dot(toward.normalized()) > 0.95:
			_move(jogi, (cat.body.velocity + toward * 2.0).limit_length(pace), delta)
		else:
			# A house between them: round it, not into its wall after him.
			_move(jogi, way * pace, delta)
		return
	if not jogi_playing.is_empty():
		_jogi_play(delta)
		return
	if _jogi_trotting and toward.length() < JOGI_SETTLE:
		_jogi_trotting = false
	elif not _jogi_trotting and toward.length() > JOGI_SET_OFF:
		_jogi_trotting = true
	if not _jogi_trotting:
		_move(jogi, Vector2.ZERO, delta)
		# Standing, he turns to Tompel, once he's clearly to one side.
		var to_him := cat.body.position - jogi.body.position
		if absf(to_him.x) > 0.4:
			jogi.facing = Vector2(signf(to_him.x), 0.0)
		# Left standing a while, he finds something to play at.
		_jogi_idle += delta
		if _jogi_idle >= _jogi_bored_after and not seeing_off:
			_start_playing()
		return
	# Coming up to him: slowing as he arrives, not stopping dead, and round whatever's between.
	_move(jogi, _jogi_way_to(goal) * minf(JOGI_SPEED, maxf(toward.length() * 3.0, 0.8)), delta)


## The way Jogiboy goes to get to a spot by Tompel: straight at it when nothing stands between,
## and round the houses and props when something does. The way to Tompel is kept up as he moves, a
## little a step.
var _jogi_way: FlowField


func _jogi_way_to(goal: Vector2) -> Vector2:
	if _jogi_way == null:
		_jogi_way = FlowField.sharing(_plan())
	var toward: Array[Vector2] = [cat.body.position]
	_jogi_way.toward(toward, true)
	var way := _jogi_way.way(jogi.body.position, goal)
	return way if way.is_finite() and way != Vector2.ZERO else (goal - jogi.body.position).normalized()


## Jogiboy leading him to what's new: a little way ahead along the way there, then waiting by it,
## turned back to him. Whether he's leading this step.
func _lead(delta: float) -> bool:
	_stood_for = _stood_for + delta if cat.body.velocity.length() < 0.2 else 0.0
	if _gave_up_on.is_finite() and (_stood_for >= LEAD_AGAIN_AFTER or _gave_up_on.distance_to(leads_to) > 0.5):
		_gave_up_on = Vector2.INF
	var wants := leads_to.is_finite() and not seeing_off and not _gave_up_on.is_finite() \
		and cat.body.position.distance_to(leads_to) > LEAD_THERE
	# Walking away from it, not toward: a moment of that and Jogiboy lets it go, for now.
	var going := cat.body.velocity
	var away := wants and going.length() > 0.2 and going.normalized().dot((along_the_way(cat.body.position, leads_to, 0.5) - cat.body.position).normalized()) < -0.2
	_away_for = _away_for + delta if away else 0.0
	if _away_for >= LEAD_GIVES_UP:
		_gave_up_on = leads_to
		_away_for = 0.0
		wants = false
	jogi_leading = wants
	if not wants:
		return false
	jogi_playing = ""
	jogi_digging = false
	_jogi_idle = 0.0
	var spot := along_the_way(cat.body.position, leads_to, LEAD_AHEAD)
	var toward := spot - jogi.body.position
	if toward.length() < JOGI_SETTLE:
		_move(jogi, Vector2.ZERO, delta)
		# Waiting, he looks back at him, and while Tompel stays put, barks to call him on.
		var to_him := cat.body.position - jogi.body.position
		if absf(to_him.x) > 0.3:
			jogi.facing = Vector2(signf(to_him.x), 0.0)
		if cat.body.velocity.length() < 0.2:
			_bark_in -= delta
			if _bark_in <= 0.0:
				jogi_barks += 1
				_bark_in = BARK_AGAIN
	else:
		_bark_in = BARK_FIRST
		_move(jogi, toward.normalized() * minf(JOGI_SPEED, maxf(toward.length() * 3.0, 0.8)), delta)
	return true


## Jogiboy watching Tompel with the news: a word as he comes up to it, a nudge if he stands there
## and doesn't go in, and a call after him if he walks off from it.
func _watch_him(delta: float) -> void:
	if not leads_to.is_finite() or seeing_off:
		_watching = Vector2.INF
		return
	if not _watching.is_finite() or _watching.distance_to(leads_to) > 0.5:
		_watching = leads_to
		_was_near = false
		_said_nearing = false
		_lingered = 0.0
	var apart := cat.body.position.distance_to(leads_to)
	var walking := cat.body.velocity.length() > 0.2
	if apart <= NEAR:
		if not _said_nearing and walking and cat.body.velocity.dot(leads_to - cat.body.position) > 0.0:
			_said_nearing = true
			_say("nearing")
		_was_near = true
		_lingered = _lingered + delta if not walking else 0.0
		if _lingered >= LINGER_NUDGE:
			_lingered -= LINGER_AGAIN
			_say("lingering")
	elif _was_near and apart >= WALKED_OFF:
		_was_near = false
		_said_nearing = false
		_say("leaving")


func _say(moment: String) -> void:
	jogi_moment = moment
	jogi_moments += 1


## A spot so far along the way from one place to another in the village: along the road while the
## two are apart along it, then off it to the door; never past where it's going.
static func along_the_way(from: Vector2, to: Vector2, distance: float) -> Vector2:
	var road := (PATH_TOP + PATH_BOTTOM) / 2.0
	var points: Array[Vector2] = [from]
	if absf(from.x - to.x) > 2.0 and (absf(from.y - road) > 1.0 or absf(to.y - road) > 1.0):
		points.append(Vector2(from.x, road))
		points.append(Vector2(to.x, road))
	points.append(to)
	var left := distance
	for index in range(1, points.size()):
		var leg := points[index] - points[index - 1]
		if leg.length() >= left:
			return points[index - 1] + leg.normalized() * left
		left -= leg.length()
	return to


## Bored of standing, Jogiboy plays: zoomies round Tompel, a dash after something only he can see
## and a sniff at it, or a dig a little way off.
func _start_playing() -> void:
	jogi_playing = JOGI_PLAYS[random.randi_range(0, JOGI_PLAYS.size() - 1)]
	_jogi_idle = 0.0
	_jogi_bored_after = random.randf_range(JOGI_BORED.x, JOGI_BORED.y)
	_jogi_play_for = 0.0
	_jogi_lap = (jogi.body.position - cat.body.position).angle()
	var away := Vector2.from_angle(random.randf() * TAU) * random.randf_range(1.2, 2.6)
	_jogi_spot = (cat.body.position + away).clamp(Vector2(VILLAGE_FROM + 0.6, 0.8), SIZE - Vector2(0.8, 0.8))


func _jogi_play(delta: float) -> void:
	_jogi_play_for += delta
	match jogi_playing:
		"zoomies":
			# Round and round him, flat out, twice.
			_jogi_lap += ZOOMIES_TURN * delta
			var round_him := cat.body.position + Vector2.from_angle(_jogi_lap) * ZOOMIES_RADIUS
			_move(jogi, (round_him - jogi.body.position).limit_length(1.0) * JOGI_PLAY_SPEED, delta)
			if _jogi_play_for >= TAU * 2.0 / ZOOMIES_TURN:
				jogi_playing = ""
		"chase", "dig":
			var toward := _jogi_spot - jogi.body.position
			if toward.length() > 0.2 and _jogi_play_for < 3.0:
				_move(jogi, toward.normalized() * JOGI_PLAY_SPEED, delta)
				_jogi_dug_for = 0.0
				return
			# There: a sniff, or a dig, then back to Tompel.
			_move(jogi, Vector2.ZERO, delta)
			_jogi_dug_for += delta
			jogi_digging = jogi_playing == "dig"
			if _jogi_dug_for >= (JOGI_DIG_TIME if jogi_playing == "dig" else JOGI_SNIFF_TIME):
				jogi_playing = ""
				jogi_digging = false


## Moves a cat at a pace, facing the way it goes, kept out of the buildings and on the ground
## there is: the path, in the forest, and the whole village beyond it.
func _move(walker: Cat, velocity: Vector2, delta: float) -> void:
	walker.body.velocity = velocity
	if velocity.length_squared() > 0.0001:
		walker.facing = velocity.normalized()
	var next := walker.body.position + velocity * delta
	for solid in _solid():
		var footprint := solid.grow(walker.body.radius)
		if footprint.has_point(next):
			# Against a wall, he slides along it, the way that's still open; failing that, out.
			if walker != cat:
				# A villager has its way round already: it keeps what part of its going still
				# fits, at its full pace, or it would creep along the wall.
				var pace := velocity.length()
				var first := Vector2(signf(velocity.x) * pace, 0.0) if absf(velocity.x) >= absf(velocity.y) else Vector2(0.0, signf(velocity.y) * pace)
				var second := Vector2(0.0, signf(velocity.y) * pace) if first.x != 0.0 else Vector2(signf(velocity.x) * pace, 0.0)
				if first != Vector2.ZERO and not footprint.has_point(walker.body.position + first * delta):
					next = walker.body.position + first * delta
				elif second != Vector2.ZERO and not footprint.has_point(walker.body.position + second * delta):
					next = walker.body.position + second * delta
				else:
					next = _push_out(next, footprint)
				continue
			var across := walker.body.position + Vector2(velocity.x, 0.0) * delta
			var along := walker.body.position + Vector2(0.0, velocity.y) * delta
			if not footprint.has_point(along) and absf(velocity.y) > 0.0001:
				next = along
			elif not footprint.has_point(across) and absf(velocity.x) > 0.0001:
				next = across
			else:
				next = _push_out(next, footprint)
	var top := PATH_TOP if next.x < VILLAGE_FROM else 0.4
	var bottom := PATH_BOTTOM if next.x < VILLAGE_FROM else SIZE.y - 0.4
	# Off the right edge only along the path: that's the way out. Seen off, he walks on out of
	# sight.
	var right := SIZE.x if next.y > PATH_TOP and next.y < PATH_BOTTOM else SIZE.x - 0.4
	var left := 0.4
	if walker == cat and seeing_off:
		right = OFF_INTO_THE_FOREST.x
		if going_west:
			left = OFF_TO_THE_WEST.x
	walker.body.position = Vector2(clampf(next.x, left, right), clampf(next.y, top, bottom))


## The way to a spot from anywhere in the village, around the buildings, the props, and the forest
## either side of the path.
func _way_to(spot: Vector2) -> FlowField:
	var field := FlowField.sharing(_plan())
	var toward: Array[Vector2] = [spot]
	field.toward(toward)
	return field


## The village's ground, walls and all, for the ways over it: found once.
func _plan() -> FlowField:
	if _ground_plan == null:
		var standing: Array[Obstacle] = []
		for footprint in _solid():
			standing.append(Obstacle.from({"kind": "wall", "rect": footprint}))
		standing.append(Obstacle.from({"kind": "wall", "rect": Rect2(-1.0, -1.0, VILLAGE_FROM + 1.0, PATH_TOP + 1.0)}))
		standing.append(Obstacle.from({"kind": "wall", "rect": Rect2(-1.0, PATH_BOTTOM, VILLAGE_FROM + 1.0, SIZE.y - PATH_BOTTOM + 1.0)}))
		_ground_plan = FlowField.new(SIZE, standing, Cat.RADIUS)
	return _ground_plan


func _push_out(point: Vector2, box: Rect2) -> Vector2:
	var distances := [point.x - box.position.x, box.end.x - point.x, point.y - box.position.y, box.end.y - point.y]
	var nearest: int = distances.find(distances.min())
	# Just past the edge, not on it: on it still counts as inside, and nothing could slide.
	match nearest:
		0: return Vector2(box.position.x - EDGE_GAP, point.y)
		1: return Vector2(box.end.x + EDGE_GAP, point.y)
		2: return Vector2(point.x, box.position.y - EDGE_GAP)
	return Vector2(point.x, box.end.y + EDGE_GAP)


## Somewhere in the open to amble to: not in a building, and not wedged in a gap a cat would
## have to squeeze into sideways.
func _somewhere_in_the_village() -> Vector2:
	for attempt in 20:
		var spot := Vector2(random.randf_range(VILLAGE_FROM + 1.0, SIZE.x - 2.0), random.randf_range(1.0, SIZE.y - 1.0))
		if not _plan().blocked(spot):
			return spot
	return HOME_SPOT
