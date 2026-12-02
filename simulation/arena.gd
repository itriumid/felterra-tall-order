class_name Arena
extends RefCounted
## One fight: the clearing, the cats, the horde, the rounds in the air and the fallen. Runs
## headless at a fixed step, in meters and seconds.

const STEP := 1.0 / 60.0
## Endless's clearing, in meters: room for a crew of four to spread out and a horde to come in from
## every side, three and a half screens each way. The jungle beyond it is a wall.
const SIZE := Vector2(56.0, 32.0)
## The horde comes faster as a run goes on, up to this many at once.
const SPAWN_RATE := 1.5
const SPAWN_GROWTH := 0.05
const MOST_CREATURES := 600
## Giants come out of the jungle from GIANTS_FROM seconds in, one every GIANT_INTERVAL, no
## more than MOST_GIANTS standing at once; the felled lie where they fall for FELLED_LASTS. From
## CHAINSAW_FROM, every CHAINSAW_EVERY-th giant carries a chainsaw.
const GIANTS_FROM := 25.0
const GIANT_INTERVAL := 40.0
const MOST_GIANTS := 3
## The company's guard dogs come in packs from DOGS_FROM seconds in, one pack every DOG_INTERVAL,
## no more than MOST_DOGS at once.
const DOGS_FROM := 50.0
const DOG_INTERVAL := 35.0
const DOG_PACK := 3
const MOST_DOGS := 12
const FELLED_LASTS := 40.0
const CHAINSAW_FROM := 120.0
const CHAINSAW_EVERY := 2
## A machine comes out of the jungle from MACHINE_FROM seconds in, and another every
## MACHINE_INTERVAL after, one working at a time.
const MACHINE_FROM := 300.0
## Endless hardens as it goes: from PRESSURE_FROM seconds in, whatever comes out of the jungle comes
## tougher and bites harder, by PRESSURE_GROWTH a minute and PRESSURE_CURVE a minute squared, so no
## build outgrows it for good; and another giant may stand at once every GIANTS_MORE_EVERY seconds,
## up to GIANTS_MORE more. A liberation area doesn't: its boss is what ends it.
const PRESSURE_FROM := 240.0
const AREA_PRESSURE_FROM := 600.0
const PRESSURE_GROWTH := 0.12
const PRESSURE_CURVE := 0.02
const GIANTS_MORE_EVERY := 240.0
const GIANTS_MORE := 3
## And a dog more in each pack every DOGS_MORE_EVERY seconds, up to DOGS_MORE more, with room for
## as many more packs' worth at once.
const DOGS_MORE_EVERY := 180.0
const DOGS_MORE := 4
const MACHINE_INTERVAL := 300.0
## How far from the last one's wreck the next machine drives in, if it can.
const WRECKS_APART := 10.0
## Cages with cats in them turn up from CAGES_FROM seconds in, one every CAGE_INTERVAL, no more
## than MOST_CAGES waiting at once, never within CAGE_OUT_OF_SIGHT of him.
const CAGES_FROM := 40.0
const CAGE_INTERVAL := 75.0
const MOST_CAGES := 2
## How far off a trap turns up, across and up: past the edge of what a cat's player sees (16 by 9
## meters, him in the middle), with a little over.
const CAGE_OUT_OF_SIGHT := Vector2(9.0, 5.5)
## The salvage what he breaks throws out: a giant, a chainsaw worker, a machine.
const SALVAGE := {
	"worker": 2, "chainsaw": 4, "handler": 8, "feller_buncher": 12, "log_loader": 14, "logging_truck": 16,
	"bulldozer": 18, "helicopter": 24,
}
## What spawns, and when: Endless's plan is everything, from these numbers. A liberation area has
## its own (see Areas): only what that place has.
const ENDLESS := {
	"rats": {"rate": SPAWN_RATE, "growth": SPAWN_GROWTH},
	"dogs": {"from": DOGS_FROM, "interval": DOG_INTERVAL, "pack": DOG_PACK, "most": MOST_DOGS},
	"giants": {"from": GIANTS_FROM, "interval": GIANT_INTERVAL, "most": MOST_GIANTS, "chainsaw_from": CHAINSAW_FROM, "chainsaw_every": CHAINSAW_EVERY},
	"machines": {"from": MACHINE_FROM, "interval": MACHINE_INTERVAL, "kind": "feller_buncher"},
	"cages": {"from": CAGES_FROM, "interval": CAGE_INTERVAL, "most": MOST_CAGES},
}
## The log slide's levers take this long to pull, from this close; a released stack waits a moment,
## then rolls down the slope at this pace, its logs this long and this thick, and what it does.
const LEVER_TIME := 2.0
const LEVER_REACH := 0.7
const LOG_WAIT := 0.8
const LOG_SPEED := 3.0
const LOG_LENGTH := 5.0
const LOG_RADIUS := 0.3
const LOG_DAMAGE := 40.0
const LOG_HURT := 3.0
## Afflictions bite this often; burning oil lasts FIRE_TIME, a nail NAIL_TIME; firecrackers pop
## this often, this wide; a ricochet looks this far for its next target; and a decoy draws the
## horde from this far.
const TICK := 0.5
const FIRE_TIME := 4.0
const NAIL_TIME := 8.0
const POP_INTERVAL := 0.15
const POP_RADIUS := 0.45
const RICOCHET_REACH := 3.0
const DECOY_REACH := 9.0
## With an area's goal done on an earlier run, how long before its boss comes.
const BOSS_BUILD_UP := 45.0
## The smoke a smoke monkey lands in: how wide, and how long it hangs. A monkey in it can't be
## made out to aim at from further than SEEN_IN_SMOKE.
const SMOKE_RADIUS := 0.9
const SMOKE_TIME := 2.5
const SEEN_IN_SMOKE := 1.2
## The siege's fires: how long filling a bucket at the well takes, from how close; how long
## emptying it over a burning house takes, from how close to its door; and how often a roof left
## burning throws out an ember wisp.
const FILL_TIME := 1.0
const WELL_REACH := 0.6
const DOUSE_TIME := 1.2
const DOOR_REACH := 0.9
const EMBER_EVERY := 6.0
## The fallen stay where they lie, up to this many (the player can have fewer). Past that, the
## oldest crumble away over FADE_TIME seconds rather than vanishing.
const MOST_FALLEN := 600
## Playing together: the crew's Nine Lives, how long a cat lies down before one is spent, how long
## a crewmate stands by them to get them up, how close, and with how much of their health: all of
## it.
const LIVES := 9
const DOWN_TIME := 10.0
const REVIVE_TIME := 3.0
const REVIVE_REACH := 0.9
const REVIVED_HEALTH := 1.0
## Up again, a moment before anything can hurt them; and dropping in to a run under way, longer.
const UP_SAFE_TIME := 1.5
const DROP_IN_SAFE_TIME := 3.0
## A bigger crew faces more of the horde, but less than a whole crew's worth more: each cat past
## the first adds half again, so four face two and a half times as many.
const CREW_SHARE := 0.5
const FADE_TIME := 1.5
## The cell size of the grid that finds what's near what.
const CELL := 0.2
## How wide a walker the ways around obstacles are found for: the horde's, and the giants' and
## machines'. And how high a cat's eye is, for what he can see over to shoot at.
const NARROW := 0.1
const WIDE := 0.6
## The giants and the machines step or drive over anything this low: stumps, a fallen trunk.
const STEPS_OVER := 0.5
const EYE := 0.3
## When what he'd shoot at is behind something, how many others he looks over before giving up.
const SIGHTED := 12

## How big this place is, in meters, and what stands in it; with the ways around it, for the
## horde and for the big ones, once there's something to go around.
var size := SIZE
var obstacles: Array[Obstacle] = []
var _narrow: FlowField
var _wide: FlowField
## What stands near each square meter, so a body looks only at what's near it.
var _standing_near := {}
var cats: Array[Cat] = []
var creatures: Array[Creature] = []
## The giants: walking, falling, or lying where they fell.
var giants: Array[Giant] = []
## The machines, the bosses: working, or wrecked where they stopped.
var machines: Array[Machine] = []
## Cages with cats in them, waiting or opened; salvage lying about; and what the run has brought
## home so far: the cats rescued, as {name, coat}, and the salvage picked up.
var cages: Array[Cage] = []
var pickups: Array[Pickup] = []
var rescued: Array[Dictionary] = []
var salvage := 0
## Fire burning on the ground, as {position, radius, left, dps, by}; hazards left lying, nails,
## caltrops and spike beds, as {position, radius, damage, until, kind, by, ready} (until a time,
## not counting down: one lying still is the same from step to step, so a guest is sent it
## once); firecrackers still to pop, as
## {position, left, count, damage, by}; and decoys the horde goes for instead of him.
var fires: Array[Dictionary] = []
var hazards: Array[Dictionary] = []
## Nets the drone has thrown, lying over what they caught, as {position, radius, left, caught}:
## what's under one stays down until the net is torn through, or everything under it is dead.
var nets: Array[Dictionary] = []
## Smoke hanging where smoke monkeys landed, as {position, left}.
var smoke: Array[Dictionary] = []
var crackers: Array[Dictionary] = []
var decoys: Array[Cat] = []
## What spawns, and the liberation area this run is in (empty in Endless): its structures, its
## caged cats, its levers and the logs they let go; whether its goal is done, how long the clearing
## has been held, its boss once it comes, and whether it's free.
var plan := ENDLESS
var area := {}
## Whether this is a grove being cleansed, once there's peace with the forest.
var grove := false
## A grove's drains: the ditches the rats dug so the peat dries out and burns. Standing by one dams
## it, a little at a time; walk off and the earth slips back. Each as {position, dammed (0 to 1),
## done}. With every one dammed, the grove is cleansed: its maddened Keepers come to themselves and
## drift off into the trees, and the run goes on against whoever was paid to be there.
var drains: Array[Dictionary] = []
var cleansed := false
## How many fewer of a grove's Keepers come maddened, as a share: the Keepers of groves given back
## have told the others. The same for one cat or four, so a crew can't stack it up.
var keepers_heard := 0.0
const KEEPERS_HEARD_EACH := 0.1
const KEEPERS_HEARD_MOST := 0.3
## Whether Green Promise's crew came into this grove: Jogiboy will smell it on him, at home.
var crew_came := false
## The Chairman of the Free Float comes to a grove once it's cleansed, until he's beaten once: the
## village says whether he's due. Beaten, he's carried home in a cage, and tells it all.
var chairman_due := false
var chairman_beaten := false
## How long after the grove's cleansed he comes: time to see the paid ones come harder first.
const CHAIRMAN_AFTER := 40.0
var chairman_after := CHAIRMAN_AFTER
const DRAINS := 3
const DAM_REACH := 0.9
const DAM_TIME := 4.0
const DAM_SLIPS := 0.2
var structures: Array[Structure] = []
## A piece of the company's writing lying in the area, for Granny Whiskers to read at home, as
## {position}: none where the area has none, or it's been brought home already. And whether he's
## picked it up this run: it goes home with him, win or lose.
var paper := {}
var paper_found := false
const PAPER_REACH := 0.45
var goal_cages: Array[Cage] = []
var levers: Array[Dictionary] = []
var logs: Array[Dictionary] = []
## The siege: the roofs the spirits set alight, as {building, door, lit, out, lights_in, doused,
## ember_in}; the well; and how far each cat has got filling a bucket there.
var roofs: Array[Dictionary] = []
var well := Rect2()
var _filling := {}
var goal_done := false
## With the goal done on an earlier run, the time until the boss comes: long enough for him to grow
## into a fight with it, since every run starts him at the first level.
var boss_in := 0.0
var held_for := 0.0
var boss: Object = null
var liberated := false
## Once an area's free, the company's own go home: the horde and the giants head for the jungle.
var fleeing := false
var shots: Array[Shot] = []
var fallen: Array[Body] = []
var most_fallen := MOST_FALLEN
## The oldest of the fallen crumbling away, as {body, left}: seconds until it's gone.
var fading: Array[Dictionary] = []
var random := RandomNumberGenerator.new()
var time := 0.0
## What's said in the fight, in a bubble over whoever says it, holding nothing up: as {by, text,
## at, follow (a body it stays over, or null), until, human}. A human's words are only scribbles:
## cats can't understand them. Which of the area's lines (its "calls") have been said already.
var calls: Array[Dictionary] = []
var _called: Array[int] = []
## How long a line said in the fight stays up.
const CALL_TIME := 2.8
var kills := 0
var giants_felled := 0
var machines_broken := 0
var spawning := true
## The crew's experience, shared: every kill counts for all of them, and every level-up hands
## each cat an offer.
var experience := 0
var level := 1
## The experience not caught yet: fireflies, rising from whatever falls (see Fireflies). Sent to a
## guest by slot, not with the rest.
var fireflies := Fireflies.new()
## A run starts with no weapon: experience trickles in from the start, filling the bar to the first
## level in this long, so the first hand (the first draw) comes the way every hand does, by
## leveling up, before the horde's close.
var head_start := false
const HEAD_START_TIME := 2.0
var _head_start_for := 0.0
## Playing together, the crew carries LIVES between them. A cat whose health runs out is down,
## not gone: a crewmate standing by them for REVIVE_TIME gets them up, and if nobody comes in
## DOWN_TIME, a life is spent and they're up again beside the crew. With none left, the run is
## lost. Alone, there are no lives: down is the end of it.
var lives := LIVES
var lost := false
## On one screen, how far apart the crew can be, in meters: nobody walks out of the shared view.
## Zero is no leash (alone, or online, where each player has their own view).
var leash := Vector2.ZERO
## What happened this step that the view shows but the simulation doesn't need: hits, as
## {position, height, direction, killed, by}. The view takes them as it draws.
var events: Array[Dictionary] = []
var _since_spawn := 0.0
var _since_giant := GIANT_INTERVAL - GIANTS_FROM
var _giants_sent := 0
var _since_machine := MACHINE_INTERVAL - MACHINE_FROM
var _since_cage := CAGE_INTERVAL - CAGES_FROM
var _since_dogs := DOG_INTERVAL - DOGS_FROM
## The time since each of the plan's packs last came, by its place in the plan.
var _since_packs: Array[float] = []
var _grid := {}


func _init(seed_value := 39) -> void:
	random.seed = seed_value


func add_cat(where: Vector2) -> Cat:
	var cat := Cat.new()
	cat.body.position = where
	cats.append(cat)
	return cat


## How much tougher what comes now is than what came at the start: 1 in Endless or a grove until
## PRESSURE_FROM, and in a liberation area until AREA_PRESSURE_FROM. An area's boss ends it long
## before then; but a run that never does the goal, to farm the area instead, hardens too.
func pressure() -> float:
	var from := AREA_PRESSURE_FROM if not area.is_empty() else PRESSURE_FROM
	var minutes := maxf(time - from, 0.0) / 60.0
	return 1.0 + PRESSURE_GROWTH * minutes + PRESSURE_CURVE * minutes * minutes


func add_giant(where: Vector2, kind := "worker") -> Giant:
	var giant := Giant.new(kind)
	giant.might = pressure()
	giant.most_health *= giant.might
	giant.health = giant.most_health
	giant.body.position = where
	giants.append(giant)
	return giant


func add_machine(where: Vector2, heading := 0.0, kind := "feller_buncher") -> Machine:
	var machine := Machine.make(kind)
	machine.body.position = where
	machine.heading = heading
	machine.head = machine.point(Machine.REST_FORWARD, Machine.BOOM_ROOT.y)
	machine.arrived(self)
	machines.append(machine)
	return machine


func add_cage(where: Vector2) -> Cage:
	var cage := Cage.new(random)
	cage.body.position = where
	cage.prisoner.name = _a_name_not_taken(cage.prisoner.name)
	cages.append(cage)
	return cage


## The names of the cats home already: nobody caged out here has one of them.
var names_home: Array[String] = []


## A name for a caged cat that no cat at home, caged or rescued this run has: the one given if
## it's free, else the next free one after it. All taken, it's the one given.
func _a_name_not_taken(wanted: String) -> String:
	var taken := names_home.duplicate()
	for cage in cages:
		taken.append(cage.prisoner.name)
	for each in rescued:
		taken.append(each.get("name", ""))
	var from := maxi(Cage.NAMES.find(wanted), 0)
	for index in Cage.NAMES.size():
		var name := Cage.NAMES[(from + index) % Cage.NAMES.size()]
		if not name in taken:
			return name
	return wanted


## Salvage thrown out from a point: each piece flies out and up, and lands where it lands.
func drop_salvage(at: Vector2, count: int) -> void:
	for index in count:
		var piece := Pickup.new()
		piece.body.position = at
		piece.body.height = 0.3
		piece.body.push(Vector2.from_angle(random.randf() * TAU) * random.randf_range(0.8, 2.4), random.randf_range(1.5, 3.0))
		pickups.append(piece)


func add_creature(where: Vector2, kind := "rat") -> Creature:
	var creature := Creature.new(kind)
	creature.might = pressure()
	creature.health *= creature.might
	creature.body.position = where
	creatures.append(creature)
	return creature


func step() -> void:
	time += STEP
	if head_start:
		_head_start_for += STEP
		var due := experience_needed(1) * minf(_head_start_for / HEAD_START_TIME, 1.0)
		if level == 1 and experience < floori(due):
			_gain_experience(floori(due) - experience)
		if level > 1 or _head_start_for >= HEAD_START_TIME:
			head_start = false
	# Who stands where, as the step begins: everything that looks for a creature uses it.
	_build_grid()
	_find_the_ways()
	var was_at := {}
	for cat in cats:
		was_at[cat] = cat.body.position
		cat.step(STEP, self)
		_keep_inside(cat.body)
		if cat.charm != null:
			_keep_inside(cat.charm.body, true)
	_hold_together(was_at)
	_tend_the_downed()
	_send_on_errands()
	_dam_drains()
	for creature in creatures:
		creature.step(STEP, _prey_for(creature), self)
		_keep_inside(creature.body)
	for giant in giants:
		giant.step(STEP, self)
		_keep_inside(giant.body, false, true)
	giants = giants.filter(func(giant: Giant) -> bool: return giant.fallen_for < FELLED_LASTS)
	for machine in machines:
		machine.step(STEP, self)
		_keep_inside(machine.body, false, true)
	_separate()
	_shoulder_through()
	# The crowd shoves its own into what stands: out again, before anything sees it there.
	if not obstacles.is_empty():
		for creature in creatures:
			_keep_inside(creature.body)
	_wander()
	_bite()
	_fly_shots()
	for body in fallen:
		if body.resting():
			continue
		body.slide(STEP)
		body.step(STEP)
		_keep_inside(body)
	_crumble()
	_stand_structures()
	_pull_levers()
	_roll_logs()
	_afflict_all()
	_burn_fires()
	_spring_hazards()
	_hold_nets()
	_pop_crackers()
	_pick_locks()
	_pick_up()
	_find_the_paper()
	_catch_fireflies()
	_drift_smoke()
	_fight_fires()
	_pursue_goal()
	_pursue_chairman()
	_call_when_due()
	_spawn()


## What a weapon in reach of a point should go for, by aim mode: a creature or a standing giant,
## or null. Only what can be seen from that height: nothing behind something standing taller,
## unless what's fired goes over the top (a height of INF).
func target_for(where: Vector2, reach: float, mode: String, height := EYE) -> Object:
	var best: Object = null
	var best_score := -INF
	var scored: Array = []
	for target in (_targets_close(where, reach) if reach <= CLOSE_REACH else _targets()):
		var distance: float = where.distance_to(target.body.position) - target.body.radius
		if distance > reach:
			continue
		if not smoke.is_empty() and distance > SEEN_IN_SMOKE and target is Creature and target.kind == "monkey" and in_smoke(target.body.position):
			continue
		# Ties go to the nearer, by a hair.
		var score: float = -distance
		if mode == "toughest":
			score = float(target.health) - distance * 0.001
		elif mode == "crowd":
			score = _crowding(target.body.position) - distance * 0.001
		if not obstacles.is_empty() and height < INF:
			scored.append([score, target])
		if score > best_score:
			best_score = score
			best = target
	if best == null or scored.is_empty() or clear_between(where, best.body.position, height):
		return best
	# The best is out of sight: the next best that isn't, looking over only so many.
	scored.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for index in range(1, mini(scored.size(), SIGHTED)):
		if clear_between(where, scored[index][1].body.position, height):
			return scored[index][1]
	return null


## Everything there is to fight: the horde and the giants still on their feet.
func _targets() -> Array:
	var targets: Array = []
	# A calmed Keeper on its way into the trees is nobody's to fight. Only a cleansed grove has any.
	if cleansed:
		targets.append_array(creatures.filter(func(creature: Creature) -> bool: return not creature.calm))
	else:
		targets.append_array(creatures)
	_add_the_big(targets)
	return targets


## The same, for a short reach (a blade's, a pounce's): of the horde, only what the grid has in
## the cells round the point, so a blade in a horde of hundreds looks at a handful. The grid is the
## step's, so one that's fallen since is left out, and the cells are taken a little wide for what
## has moved and for how big the biggest is.
const CLOSE_REACH := 1.6
const CLOSE_MARGIN := 0.5

func _targets_close(where: Vector2, reach: float) -> Array:
	var targets: Array = []
	var low := _cell_of(where - Vector2.ONE * (reach + CLOSE_MARGIN))
	var high := _cell_of(where + Vector2.ONE * (reach + CLOSE_MARGIN))
	for x in range(low.x, high.x + 1):
		for y in range(low.y, high.y + 1):
			var here: Variant = _grid.get(Vector2i(x, y))
			if here == null:
				continue
			for creature: Creature in here:
				if creature.alive() and not (cleansed and creature.calm):
					targets.append(creature)
	_add_the_big(targets)
	return targets


## The giants and machines on their feet, a machine's joint while it's open, and what stands to be
## broken: few enough to look at every one.
func _add_the_big(targets: Array) -> void:
	for giant in giants:
		if giant.standing():
			targets.append(giant)
	for machine in machines:
		if machine.standing():
			targets.append(machine)
		if machine.joint.alive():
			targets.append(machine.joint)
	for structure in structures:
		if structure.alive():
			targets.append(structure)


## Everything there is to fight within reach of a point, counting how big each is.
func targets_near(where: Vector2, reach: float) -> Array:
	return _targets().filter(func(target: Object) -> bool: return where.distance_to(target.body.position) <= reach + target.body.radius)


## How many of the horde stand within a few cells of a point, as the step began: for the view, to
## tell when a cat is buried in it.
func crowding(where: Vector2) -> int:
	return _crowding(where)


## How many creatures stand within a few cells of a point.
func _crowding(where: Vector2) -> int:
	var cell := _cell_of(where)
	var count := 0
	for x in range(cell.x - 2, cell.x + 3):
		for y in range(cell.y - 2, cell.y + 3):
			count += (_grid.get(Vector2i(x, y), []) as Array).size()
	return count


## The creatures a blade cut through as it swept from one angle to the next around a cat: within
## its reach, inside the sweep, and at a height the blade passes.
func cut(center: Vector2, height: float, reach: float, weapon: Weapon, from_angle: float, to_angle: float) -> Array:
	var cut_through: Array = []
	var sweep := angle_difference(from_angle, to_angle)
	var cell := _cell_of(center)
	var cells := ceili((reach + 0.1) / CELL)
	for x in range(cell.x - cells, cell.x + cells + 1):
		for y in range(cell.y - cells, cell.y + cells + 1):
			for creature: Creature in _grid.get(Vector2i(x, y), []):
				var offset := creature.body.position - center
				if offset.length() > reach + creature.body.radius:
					continue
				var bottom := creature.body.height
				if bottom > height + weapon.blade_high or bottom + creature.body.tall < height + weapon.blade_low:
					continue
				var into := angle_difference(from_angle, offset.angle())
				# Inside the sweep: the same way round as it, and no further. A creature right
				# against the cat is cut whatever the angle.
				if offset.length() < 0.12 or (signf(into) == signf(sweep) and absf(into) <= absf(sweep)) or absf(into) < 0.05:
					cut_through.append(creature)
	# A giant is cut at whatever of him the blade reaches: at a cat's height, his shins.
	for giant in giants:
		if not giant.standing():
			continue
		var offset := giant.body.position - center
		if offset.length() > reach + giant.body.radius:
			continue
		var into := angle_difference(from_angle, offset.angle())
		if offset.length() < giant.body.radius + 0.12 or (signf(into) == signf(sweep) and absf(into) <= absf(sweep)):
			cut_through.append(giant)
	# A structure is cut like anything standing in the blade's way.
	for structure in structures:
		if not structure.alive():
			continue
		var offset := structure.body.position - center
		if offset.length() > reach + structure.body.radius:
			continue
		var into := angle_difference(from_angle, offset.angle())
		if offset.length() < structure.body.radius + 0.12 or (signf(into) == signf(sweep) and absf(into) <= absf(sweep)):
			cut_through.append(structure)
	# A machine is cut where the blade meets it, and its joint while it's down on the ground.
	for machine in machines:
		for part: Object in [machine, machine.joint]:
			if not part.alive() or (part == machine and not machine.standing()) or part.body.height > height + 0.8:
				continue
			var offset: Vector2 = part.body.position - center
			if offset.length() > reach + part.body.radius:
				continue
			var into := angle_difference(from_angle, offset.angle())
			if offset.length() < part.body.radius + 0.12 or (signf(into) == signf(sweep) and absf(into) <= absf(sweep)):
				cut_through.append(part)
	return cut_through


## The nearest living creature within reach of a point, or null.
func nearest_creature(where: Vector2, reach: float) -> Creature:
	var nearest: Creature = null
	var nearest_distance := reach * reach
	for creature in creatures:
		if creature.calm:
			continue
		var distance := where.distance_squared_to(creature.body.position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = creature
	return nearest


## Giants wade through the horde: rats in a giant's way are shoved aside, all the way.
func _shoulder_through() -> void:
	for giant in giants:
		if not giant.standing():
			continue
		var cell := _cell_of(giant.body.position)
		for x in range(cell.x - 2, cell.x + 3):
			for y in range(cell.y - 2, cell.y + 3):
				for creature: Creature in _grid.get(Vector2i(x, y), []):
					var apart := creature.body.position - giant.body.position
					var reach := giant.body.radius + creature.body.radius
					if apart.length() < reach:
						creature.body.position = giant.body.position + (apart.normalized() if apart.length() > 0.001 else Vector2.RIGHT) * reach


## A stomp lands: whatever is under the boot is crushed, and the shockwave throws what's near. A
## tiger's pounce lands the same way, only wider.
func stomp(giant: Giant, at: Vector2, crush := Giant.CRUSH_RADIUS, shock := Giant.SHOCK_RADIUS, crush_damage := Giant.CRUSH_DAMAGE, shock_damage := Giant.SHOCK_DAMAGE) -> void:
	for creature in creatures.duplicate():
		var apart: Vector2 = creature.body.position - at
		if apart.length() <= crush:
			strike(creature, 100.0, Vector2.ZERO, 0.0, 0.0, "boot")
		elif apart.length() <= shock:
			creature.body.push(apart.normalized() * Giant.SHOCK_KNOCK, 1.5)
	for cat in cats:
		var apart := cat.body.position - at
		if apart.length() <= crush + cat.body.radius:
			cat.hurt(crush_damage * giant.might, apart.normalized() * Giant.SHOCK_KNOCK, _named(giant))
		elif apart.length() <= shock:
			cat.hurt(shock_damage * giant.might, apart.normalized() * Giant.SHOCK_KNOCK, _named(giant))
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "stomp", "giant": true, "kind": giant.kind, "radius": shock})


## A chainsaw sweeping across the ground, from one angle to the next around the giant holding it:
## anything in its reach that it passes, at a cat's height, is cut. His own horde too. A tiger's
## paw sweeps the same way, with its own reach and weight.
func saw(giant: Giant, from_angle: float, to_angle: float, reach := Giant.SAW_REACH, height := Giant.SAW_HEIGHT, damage := Giant.SAW_DAMAGE, knock := Giant.SAW_KNOCK, by := "saw") -> void:
	var sweep := angle_difference(from_angle, to_angle)
	var passes := func(offset: Vector2, radius: float) -> bool:
		if offset.length() > reach + radius or offset.length() < giant.body.radius:
			return false
		var into := angle_difference(from_angle, offset.angle())
		return signf(into) == signf(sweep) and absf(into) <= absf(sweep) + 0.02
	for creature in creatures.duplicate():
		if creature.body.height < height and passes.call(creature.body.position - giant.body.position, creature.body.radius):
			strike(creature, 100.0, (creature.body.position - giant.body.position).normalized(), 2.0, 0.6, by)
	for cat in cats:
		var offset := cat.body.position - giant.body.position
		if cat.body.height < height and passes.call(offset, cat.body.radius):
			if cat.hurt(damage * giant.might, offset.normalized() * knock, _named(giant)):
				events.append({"position": cat.body.position, "height": 0.2, "direction": offset.normalized(), "killed": false, "by": by, "giant": false, "kind": "cat"})


## What a giant is called when he's what got a cat: the Great Tiger by name, the rest by kind.
func _named(giant: Giant) -> String:
	return "great_tiger" if giant is Guardian else giant.kind


## A feller buncher's jaws shutting on a point: what's between them is cut, cats, giants and its
## own horde alike.
func jaws(machine: Machine, at: Vector2, radius := Machine.JAW_RADIUS, by := "jaws_shut") -> void:
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": by, "giant": true, "kind": machine.kind, "radius": radius})
	for creature: Creature in creatures.duplicate():
		if creature.body.position.distance_to(at) <= radius + creature.body.radius and creature.body.height < 1.0:
			strike(creature, 100.0, Vector2.ZERO, 0.0, 0.0, "jaws")
	for giant in giants:
		if giant.standing() and giant.body.position.distance_to(at) <= radius + giant.body.radius:
			strike(giant, 30.0, (giant.body.position - at).normalized(), 0.0, 0.0, "jaws")
	for cat in cats:
		var apart := cat.body.position - at
		if apart.length() <= radius + cat.body.radius and cat.body.height < 0.6:
			cat.hurt(Machine.BITE_DAMAGE, (apart.normalized() if apart.length() > 0.001 else Vector2.DOWN) * Machine.BITE_KNOCK, machine.kind)


## Whether anything is standing on a point: a creature on the ground, or a giant's boot.
func stepped_on(at: Vector2, reach: float) -> bool:
	var cell := _cell_of(at)
	for x in range(cell.x - 2, cell.x + 3):
		for y in range(cell.y - 2, cell.y + 3):
			for creature: Creature in _grid.get(Vector2i(x, y), []):
				if not creature.body.airborne() and creature.body.position.distance_to(at) <= reach + creature.body.radius:
					return true
	for giant in giants:
		if giant.standing() and giant.body.position.distance_to(at) <= reach + giant.body.radius:
			return true
	for machine in machines:
		if machine.covers(at, reach):
			return true
	return false


## A burst on the ground: everything within its radius is struck and thrown outward, the giants
## at their feet. What set it off names it, for the view and the sound.
## Dust kicked up: the horde in it stops to cough a while, down in the dust, and loses him.
func dust(at: Vector2, radius: float, time: float) -> void:
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "dust", "giant": false, "kind": "cat", "radius": radius})
	for creature in _near(at, radius + 0.3):
		if creature.alive() and creature.body.position.distance_to(at) <= radius + creature.body.radius:
			creature.tripped_for = maxf(creature.tripped_for, time)
			creature.body.velocity *= 0.3


func blast(at: Vector2, radius: float, damage: float, knock: float, lift: float, by: String, attacker: Cat = null, afflicting: Weapon = null) -> void:
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "blast", "giant": false, "kind": by, "radius": radius})
	var caught: Array[Creature] = []
	for creature: Creature in creatures.duplicate():
		var apart := creature.body.position - at
		if apart.length() <= radius + creature.body.radius and creature.body.height < radius:
			strike(creature, damage, apart.normalized() if apart.length() > 0.001 else Vector2.RIGHT, knock, lift, by, attacker)
			if afflicting != null:
				afflict(creature, afflicting, attacker)
			if creature.alive():
				caught.append(creature)
	# A net comes down over what it fell on, and holds it for as long as the net trips it.
	if afflicting != null and afflicting.trips > 0.0 and not caught.is_empty():
		nets.append({"position": at, "radius": radius, "left": afflicting.trips, "caught": caught})
	for giant in giants:
		var apart := giant.body.position - at
		if giant.standing() and apart.length() <= radius + giant.body.radius:
			strike(giant, damage, apart.normalized() if apart.length() > 0.001 else Vector2.RIGHT, knock, 0.0, by, attacker)
	_strike_machines(at, radius, damage, by, attacker)
	for structure in structures:
		if structure.alive() and structure.body.position.distance_to(at) <= radius + structure.body.radius:
			strike(structure, damage, Vector2.ZERO, 0.0, 0.0, by, attacker)


## Strikes every machine within reach of a point, and its joint if that's in reach too.
func _strike_machines(at: Vector2, reach: float, damage: float, by: String, attacker: Cat) -> void:
	for machine in machines:
		if machine.joint.alive() and machine.joint.body.position.distance_to(at) <= reach + machine.joint.body.radius:
			strike(machine.joint, damage, Vector2.ZERO, 0.0, 0.0, by, attacker)
		elif machine.standing() and machine.covers(at, reach):
			strike(machine, damage, Vector2.ZERO, 0.0, 0.0, by, attacker)


## The creatures a rolling cat is touching, at heights he passes: what a rolling slash cuts.
func rolled_into(cat: Cat) -> Array[Creature]:
	var touching: Array[Creature] = []
	var cell := _cell_of(cat.body.position)
	for x in range(cell.x - 2, cell.x + 3):
		for y in range(cell.y - 2, cell.y + 3):
			for creature: Creature in _grid.get(Vector2i(x, y), []):
				if creature.alive() and _touching(cat.body, creature.body, 0.06):
					touching.append(creature)
	return touching


## The giants standing over a rolling cat: he's between his legs.
func legs_rolled_between(cat: Cat) -> Array[Giant]:
	var over: Array[Giant] = []
	for giant in giants:
		if giant.standing() and cat.body.height < Giant.TALL * 0.4 \
				and cat.body.position.distance_to(giant.body.position) <= giant.body.radius + cat.body.radius:
			over.append(giant)
	return over


## A riposte: a hit dodged as it landed, answered at once against everything around him.
func riposte(cat: Cat, damage: float) -> void:
	events.append({"position": cat.body.position, "height": 0.2, "direction": cat.facing, "killed": false, "by": "strike_back", "giant": false, "kind": "cat"})
	for creature: Creature in creatures.duplicate():
		var apart := creature.body.position - cat.body.position
		if apart.length() <= Cat.RIPOSTE_REACH + creature.body.radius:
			strike(creature, damage, apart.normalized(), 2.0, 1.0, "riposte", cat)
	for giant in giants:
		var apart := giant.body.position - cat.body.position
		if giant.standing() and apart.length() <= Cat.RIPOSTE_REACH + giant.body.radius:
			strike(giant, damage, apart.normalized(), 0.0, 0.0, "riposte", cat)
	_strike_machines(cat.body.position, Cat.RIPOSTE_REACH, damage, "riposte", cat)


## How many steps up a hit lands, from the critical chance: each whole 100% a sure step, and the
## rest the chance of one more. 0 is a plain hit, 1 twice as hard (x2), 2 x3, and so on.
func critical_tier(chance: float) -> int:
	if chance <= 0.0:
		return 0
	var sure := floori(chance)
	return sure + (1 if random.randf() < chance - sure else 0)


## His tally of what each thing he fights with has done: its damage, and what it finished off.
func _tally(attacker: Cat, credit: String, amount: float, killed: bool) -> void:
	if attacker == null:
		return
	attacker.dealt[credit] = attacker.dealt.get(credit, 0.0) + amount
	if killed:
		attacker.finished[credit] = attacker.finished.get(credit, 0) + 1


## A pounce comes down: what's under him takes it, and what's around is thrown.
func land_pounce(cat: Cat, damage: float) -> void:
	events.append({"position": cat.body.position, "height": 0.0, "direction": cat.facing, "killed": false, "by": "landing", "giant": false, "kind": "cat"})
	var hold := Cat.POUNCE_HOLD * cat.strength("pounce")
	for creature: Creature in creatures.duplicate():
		var apart := creature.body.position - cat.body.position
		if apart.length() <= Cat.POUNCE_RADIUS + creature.body.radius:
			strike(creature, damage, apart.normalized() if apart.length() > 0.001 else cat.facing, 1.6, 1.2, "pounce", cat)
			if creature.alive():
				creature.tripped_for = maxf(creature.tripped_for, hold)
	for giant in giants:
		var apart := giant.body.position - cat.body.position
		if giant.standing() and apart.length() <= Cat.POUNCE_RADIUS + giant.body.radius:
			strike(giant, damage, cat.facing, 0.0, 0.0, "pounce", cat)
			if giant.standing():
				giant.snared_for = maxf(giant.snared_for, hold * 0.5)
				giant.stomp_ready_in = maxf(giant.stomp_ready_in, hold * 0.5)
	_strike_machines(cat.body.position, Cat.POUNCE_RADIUS, damage, "pounce", cat)


## Whether two bodies overlap, along the ground and in height, with a little give.
func _touching(a: Body, b: Body, give: float) -> bool:
	return a.position.distance_to(b.position) <= a.radius + b.radius + give \
			and a.height <= b.height + b.tall and b.height <= a.height + a.tall


## A felled giant hits the ground along his length: everything in that strip is crushed.
func land(giant: Giant) -> void:
	var feet := giant.body.position
	var head := feet + giant.fall_direction * Giant.TALL
	for creature in creatures.duplicate():
		var closest := Geometry2D.get_closest_point_to_segment(creature.body.position, feet, head)
		if closest.distance_to(creature.body.position) <= Giant.FALLEN_WIDTH:
			strike(creature, 100.0, Vector2.ZERO, 0.0, 0.0, "fall")
	for cat in cats:
		var closest := Geometry2D.get_closest_point_to_segment(cat.body.position, feet, head)
		var apart := cat.body.position - closest
		if apart.length() <= Giant.FALLEN_WIDTH:
			cat.hurt(Giant.FALL_DAMAGE, (apart.normalized() if apart.length() > 0.001 else giant.fall_direction.orthogonal()) * Giant.SHOCK_KNOCK, "falling " + _named(giant))
	events.append({"position": (feet + head) / 2.0, "height": 0.0, "direction": giant.fall_direction, "killed": false, "by": "fall", "giant": true})


## Which way something walking through a spot pushes it: toward +1 if it's on the left of the
## spot, -1 if on the right, 0 if nothing is that close. Grass and ferns bend to it.
func brushing(where: Vector2, reach: float) -> int:
	for cat in cats:
		if cat.body.position.distance_to(where) < reach + cat.body.radius and not cat.body.airborne():
			return 1 if cat.body.position.x < where.x else -1
	var cell := _cell_of(where)
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y - 1, cell.y + 2):
			for creature: Creature in _grid.get(Vector2i(x, y), []):
				if creature.body.position.distance_to(where) < reach + creature.body.radius:
					return 1 if creature.body.position.x < where.x else -1
	return 0


func nearest_cat(where: Vector2) -> Cat:
	if fleeing:
		return null
	var nearest: Cat = null
	var nearest_distance := INF
	for cat in cats:
		if not cat.alive():
			continue
		var distance := where.distance_squared_to(cat.body.position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = cat
	return nearest


func _cell_of(where: Vector2) -> Vector2i:
	return Vector2i(floori(where.x / CELL), floori(where.y / CELL))


func _build_grid() -> void:
	_grid.clear()
	for creature in creatures:
		var cell := _cell_of(creature.body.position)
		if _grid.has(cell):
			_grid[cell].append(creature)
		else:
			_grid[cell] = [creature]


## Creatures on the ground can't stand in each other: overlapping pairs are pushed apart, half
## each. The grid keeps it to neighbors, so a big horde costs what its crowding costs: each cell
## against itself and the four after it, so every pair is looked at once. A dog is wider than a
## cell, so it looks further, on its own.
## How far each of a pair standing in each other is pushed, as a share of how far they overlap,
## and how many times a step the crowd is gone over: a packed crowd pushing in on him settles only
## if it's gone over more than once.
const PART := 0.5
const PARTINGS := 2


func _separate() -> void:
	_part_the_narrow()
	for parting in PARTINGS:
		_part_the_wide()


## Where each of the horde stands, how wide it is and whether it's left out (wide, or off the
## ground), by its place in the horde: the parting works on these, not on the creatures themselves,
## since it looks at every pair in the crush, every step, and this is what makes that cheap.
var _part_at := PackedVector2Array()
var _part_radius := PackedFloat32Array()
var _part_out := PackedByteArray()
## A cell's key is its column plus its row times this; the four cells after it are these keys on.
const CELL_ROW := 8192
const FORWARD_KEYS: Array[int] = [1, CELL_ROW - 1, CELL_ROW, CELL_ROW + 1]


func _part_the_narrow() -> void:
	var count := creatures.size()
	_part_at.resize(count)
	_part_radius.resize(count)
	_part_out.resize(count)
	var half := CELL / 2.0
	var cells := {}
	for index in count:
		var body := creatures[index].body
		var where := body.position
		_part_at[index] = where
		_part_radius[index] = body.radius
		var out := body.radius > half or body.height > body.hovers or body.vertical_speed > 0.0
		_part_out[index] = 1 if out else 0
		if out:
			continue
		var key := floori(where.x / CELL) + 64 + (floori(where.y / CELL) + 64) * CELL_ROW
		var here: Variant = cells.get(key)
		if here == null:
			cells[key] = [index]
		else:
			here.append(index)
	var at := _part_at
	var radius := _part_radius
	# Each cell's own, then the four after it: every pair, once. Gathered once for every parting,
	# since who stands in which cell doesn't change between them.
	var owns := PackedInt32Array()
	var nears: Array[Array] = []
	for key: int in cells:
		var here: Array = cells[key]
		var near: Array = here.duplicate()
		for forward in FORWARD_KEYS:
			var more: Variant = cells.get(key + forward)
			if more != null:
				near.append_array(more)
		owns.append(here.size())
		nears.append(near)
	var neighborhoods := owns.size()
	for parting in PARTINGS:
		for neighborhood in neighborhoods:
			var near: Array = nears[neighborhood]
			var own := owns[neighborhood]
			var all := near.size()
			for first in own:
				var index: int = near[first]
				var where := at[index]
				var wide := radius[index]
				for second in range(first + 1, all):
					var other: int = near[second]
					var apart := where - at[other]
					var reach := wide + radius[other]
					var distance_squared := apart.length_squared()
					if distance_squared >= reach * reach:
						continue
					var distance := sqrt(distance_squared)
					var push := (apart / distance if distance > 0.0001 else Vector2.RIGHT) * (reach - distance) * PART
					where += push
					at[other] -= push
				at[index] = where
	for index in count:
		if _part_out[index] == 0:
			creatures[index].body.position = at[index]
	_part_at = at


## The wide ones (a dog is wider than a cell) against everything within two cells, but each other
## only once.
func _part_the_wide() -> void:
	var half := CELL / 2.0
	for creature in creatures:
		if creature.body.radius <= half or creature.body.airborne():
			continue
		var cell := _cell_of(creature.body.position)
		for x in range(cell.x - 2, cell.x + 3):
			for y in range(cell.y - 2, cell.y + 3):
				for other: Creature in _grid.get(Vector2i(x, y), []):
					if other == creature or (other.body.radius > half and other.get_instance_id() < creature.get_instance_id()):
						continue
					_part(creature, other)


## Two on the ground standing in each other, pushed apart, half each.
func _part(creature: Creature, other: Creature) -> void:
	if other.body.airborne() or other.body.radius > CELL / 2.0 and creature.body.radius <= CELL / 2.0:
		# A wide one does its own parting.
		return
	var apart := creature.body.position - other.body.position
	var reach := creature.body.radius + other.body.radius
	var distance_squared := apart.length_squared()
	if distance_squared >= reach * reach:
		return
	var distance := sqrt(distance_squared)
	var push := (apart / distance if distance > 0.0001 else Vector2.RIGHT) * (reach - distance) * PART
	creature.body.position += push
	other.body.position -= push


func _bite() -> void:
	for cat in cats:
		if not cat.alive():
			continue
		var cell := _cell_of(cat.body.position)
		# Two cells round: a dog is wider than a cell.
		for x in range(cell.x - 2, cell.x + 3):
			for y in range(cell.y - 2, cell.y + 3):
				for creature: Creature in _grid.get(Vector2i(x, y), []):
					var apart := cat.body.position - creature.body.position
					# It bites what it can reach: along the ground and up off it, on its feet or in
					# the middle of a lunge.
					if creature.calm or creature.bite_ready_in > 0.0 or (creature.body.airborne() and not creature.lunging()) \
							or apart.length() > cat.body.radius + creature.body.radius + 0.02 \
							or cat.body.height > creature.body.height + creature.body.tall \
							or creature.body.height > cat.body.height + Cat.TALL:
						continue
					creature.bite_ready_in = creature.stat("bite_interval")
					if cat.hurt(creature.stat("bite") * creature.might * (1.0 - cat.guard()), apart.normalized() * 0.6, creature.kind):
						events.append({"position": cat.body.position, "height": 0.15, "direction": apart.normalized(), "killed": false, "by": "bite", "giant": false, "kind": creature.kind})
						# A tuyul's bite takes a piece of what he's picked up, and he's off with it.
						if Creature.KINDS[creature.kind].get("steals", false) and creature.carrying == 0 and salvage > 0:
							salvage -= 1
							creature.carrying = 1
							events.append({"position": cat.body.position, "height": 0.2, "direction": Vector2.ZERO, "killed": false, "by": "stolen", "giant": false, "kind": creature.kind})


## What a creature runs at: a decoy close enough, or the nearest cat; nothing, once they've fled.
func _prey_for(creature: Creature) -> Cat:
	if fleeing:
		return null
	for decoy in decoys:
		if decoy.alive() and decoy.body.position.distance_to(creature.body.position) < DECOY_REACH:
			return decoy
	return nearest_cat(creature.body.position)


func _fly_shots() -> void:
	var flying: Array[Shot] = []
	for shot in shots:
		shot.previous = shot.position
		shot.previous_height = shot.height
		if shot.falls:
			shot.vertical_speed -= Body.GRAVITY * STEP
		shot.position += shot.velocity * STEP
		shot.height += shot.vertical_speed * STEP
		shot.life -= STEP
		# What stands in its way stops it there: it only hits what's this side.
		var stopped := _stop_short(shot)
		var hit := _first_hit(shot)
		# A round that goes through can cross several in one step: each is hit in turn.
		while hit != null and not shot.spent and shot.pierce_left > 0 and shot.blast <= 0.0:
			_strike(hit, shot)
			afflict(hit, shot.weapon, shot.shooter)
			shot.struck[hit] = true
			_after_hit(shot, hit)
			hit = _first_hit(shot)
		if hit != null:
			if shot.blast > 0.0:
				blast(hit.body.position, shot.blast, shot.damage, shot.weapon.knock, shot.weapon.lift, shot.weapon.name, shot.shooter, shot.weapon)
				shot.spent = true
			else:
				_strike(hit, shot)
				afflict(hit, shot.weapon, shot.shooter)
				shot.struck[hit] = true
				_after_hit(shot, hit)
			if shot.spent:
				_landed(shot, hit.body.position)
			elif stopped:
				_landed(shot, shot.position)
				shot.spent = true
		elif stopped:
			if shot.blast > 0.0:
				blast(shot.position, shot.blast, shot.damage, shot.weapon.knock, shot.weapon.lift, shot.weapon.name, shot.shooter, shot.weapon)
			_landed(shot, shot.position)
			events.append({"position": shot.position, "height": shot.height, "direction": shot.velocity.normalized(), "killed": false, "by": "thud", "giant": false, "kind": "obstacle", "source": shot.weapon.name if shot.weapon != null else ""})
			shot.spent = true
		elif shot.height <= 0.0 or shot.life <= 0.0:
			if shot.height <= 0.0:
				if shot.blast > 0.0:
					blast(shot.position, shot.blast, shot.damage, shot.weapon.knock, shot.weapon.lift, shot.weapon.name, shot.shooter, shot.weapon)
				_landed(shot, shot.position)
			shot.spent = true
		if not shot.spent:
			flying.append(shot)
	shots = flying


## Cuts a round's path this step short where it first meets something standing taller than it
## flies there. Whether it did.
func _stop_short(shot: Shot) -> bool:
	var first := INF
	for obstacle in obstacles:
		var share := obstacle.crossing(shot.previous, shot.position)
		if share < first and lerpf(shot.previous_height, shot.height, share) < obstacle.tall:
			first = share
	if first > 1.0:
		return false
	shot.height = lerpf(shot.previous_height, shot.height, first)
	shot.position = shot.previous.lerp(shot.position, first)
	return true


## After a round hits: it goes on through if it pierces, glances off to the next target if it
## ricochets, and otherwise stops.
func _after_hit(shot: Shot, hit: Object) -> void:
	if shot.pierce_left > 0:
		shot.pierce_left -= 1
		# Through, it carries on level: it was aimed down at the first, not the ground behind it.
		if not shot.falls:
			shot.vertical_speed = 0.0
		return
	if shot.ricochet_left > 0:
		shot.ricochet_left -= 1
		var next: Creature = null
		for creature in creatures:
			if creature.alive() and not shot.struck.has(creature) and creature.body.position.distance_to(hit.body.position) < RICOCHET_REACH:
				if next == null or creature.body.position.distance_to(hit.body.position) < next.body.position.distance_to(hit.body.position):
					next = creature
		if next != null:
			# Off toward the next, a little spent.
			# From where the stone is now: within a step it's already past what it hit.
			shot.velocity = (next.body.position - shot.position).normalized() * shot.velocity.length() * 0.8
			shot.vertical_speed = 0.0
			shot.falls = false
			shot.damage *= 0.8
			shot.life = RICOCHET_REACH / shot.velocity.length() * 1.5
			return
	shot.spent = true


## Where a round comes to rest, what it carries is left: burning oil, nails, or firecrackers.
func _landed(shot: Shot, at: Vector2) -> void:
	var weapon := shot.weapon
	if weapon.fire_patch > 0.0:
		fires.append({"position": at, "radius": weapon.fire_patch, "left": FIRE_TIME, "dps": weapon.burn, "by": shot.shooter})
		events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "ignite", "giant": false, "kind": weapon.name})
	if weapon.nails:
		hazards.append({"position": at, "radius": 0.08, "damage": shot.damage, "until": time + NAIL_TIME, "kind": "nail", "by": shot.shooter, "ready": {}})
	if weapon.pops > 0:
		crackers.append({"position": at, "left": 0.0, "count": weapon.pops, "damage": shot.damage, "by": shot.shooter})


## A weapon's hit taking hold: poison, slowing and fire, and a trip, on what can take them.
func afflict(target: Object, weapon: Weapon, attacker: Cat) -> void:
	if not (target is Creature or target is Giant) or not target.alive():
		return
	var share := 1.0 + weapon.power + (attacker.damage_bonus if attacker != null else 0.0)
	if weapon.poison > 0.0:
		target.afflictions.poison = {"dps": weapon.poison * share, "left": Weapon.AFFLICTION_TIME, "by": attacker, "tick": 0.0, "source": weapon.name}
	if weapon.bleed > 0.0:
		target.afflictions.bleed = {"dps": weapon.bleed * share, "left": Weapon.AFFLICTION_TIME, "by": attacker, "tick": 0.0, "source": weapon.name}
	if weapon.burn > 0.0 and weapon.fire_patch <= 0.0:
		target.afflictions.burn = {"dps": weapon.burn * share, "left": Weapon.AFFLICTION_TIME, "by": attacker, "tick": 0.0, "source": weapon.name}
	if weapon.slow > 0.0 and target is Creature:
		target.afflictions.slow = {"share": weapon.slow, "left": Weapon.AFFLICTION_TIME}
	if weapon.trips > 0.0 and target is Creature:
		target.tripped_for = weapon.trips
		target.body.velocity *= 0.3


## Poison and fire bite on a tick, every TICK seconds, and wear off.
func _afflict_all() -> void:
	var afflicted: Array = []
	afflicted.append_array(creatures)
	for giant in giants:
		if giant.standing():
			afflicted.append(giant)
	for target: Object in afflicted:
		var afflictions: Dictionary = target.afflictions
		for kind: String in afflictions.keys():
			var affliction: Dictionary = afflictions[kind]
			affliction.left -= STEP
			if affliction.has("dps"):
				affliction.tick += STEP
				if affliction.tick >= TICK:
					affliction.tick -= TICK
					# Bleeding is worse on the move: half of it standing still.
					var bleeding := kind == "bleed"
					var moving: bool = (target.body.velocity as Vector2).length() > 0.3
					var dealt: float = affliction.dps * TICK * (0.5 if bleeding and not moving else 1.0)
					strike(target, dealt, Vector2.ZERO, 0.0, 0.0, {"poison": "poison", "bleed": "bleed"}.get(kind, "fire"), affliction.by, affliction.get("source", ""))
			if affliction.left <= 0.0:
				afflictions.erase(kind)


## Burning oil on the ground sets alight what stands in it, and burns down.
## A fire a torchbearer leaves where it runs: how big, how long it smolders, and how often it
## burns a cat standing in it, and how hard.
const RAT_FIRE_RADIUS := 0.45
const RAT_FIRE_LASTS := 5.0
const RAT_FIRE_EVERY := 0.6
const RAT_FIRE_BURNS := 1.0


## A torchbearer sets the ground alight where it is.
func set_rat_fire(at: Vector2) -> void:
	fires.append({"position": at, "radius": RAT_FIRE_RADIUS, "left": RAT_FIRE_LASTS, "dps": RAT_FIRE_BURNS, "by": null, "lit_by_rats": true, "tick": RAT_FIRE_EVERY})
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "rat_fire", "giant": false, "kind": "torchbearer"})


func _burn_fires() -> void:
	var burning: Array[Dictionary] = []
	for fire in fires:
		fire.left -= STEP
		if fire.get("lit_by_rats", false):
			# A torchbearer's fire: it's the cats it's for, not the horde that set it.
			fire.tick = fire.get("tick", 0.0) - STEP
			if fire.tick <= 0.0:
				fire.tick = RAT_FIRE_EVERY
				for cat in cats:
					if cat.alive() and not cat.body.airborne() and cat.body.position.distance_to(fire.position) <= fire.radius + cat.body.radius:
						cat.hurt(fire.dps, Vector2.ZERO, "torchbearer's fire")
			if fire.left > 0.0:
				burning.append(fire)
			continue
		var standing_in: Array = []
		for creature in creatures:
			if not creature.body.airborne():
				standing_in.append(creature)
		for giant in giants:
			if giant.standing():
				standing_in.append(giant)
		for target: Object in standing_in:
			if target.body.position.distance_to(fire.position) > fire.radius + target.body.radius:
				continue
			var burn: Dictionary = target.afflictions.get("burn", {"tick": 0.0, "left": 0.0})
			target.afflictions.burn = {"dps": fire.dps, "left": maxf(burn.left, 1.0), "by": fire.by, "tick": burn.tick, "source": "lamp_oil"}
		if fire.left > 0.0:
			burning.append(fire)
	fires = burning


## Nets lying over what they caught: each keeps what's under it down, until it's torn through or
## nothing under it is left alive.
func _hold_nets() -> void:
	var lying: Array[Dictionary] = []
	for net in nets:
		net.left -= STEP
		var held: Array[Creature] = []
		for creature: Creature in net.caught:
			if creature.alive():
				creature.tripped_for = maxf(creature.tripped_for, minf(net.left, STEP * 2.0))
				held.append(creature)
		net.caught = held
		if net.left > 0.0 and not held.is_empty():
			lying.append(net)
		else:
			events.append({"position": net.position, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "torn", "giant": false, "kind": "net_drone"})
	nets = lying


## Hazards lying on the ground: a nail or a caltrop goes into the first foot on it, and is gone (a
## caltrop slowing it); a spike bed
## pricks everything on it every TICK, slowing it, until it's trampled flat.
func _spring_hazards() -> void:
	var lying: Array[Dictionary] = []
	for hazard in hazards:
		var used := false
		for creature in _near(hazard.position, hazard.radius + 0.25):
			if not creature.alive() or creature.body.airborne() or creature.body.position.distance_to(hazard.position) > hazard.radius + creature.body.radius:
				continue
			if hazard.kind in ["nail", "caltrop"]:
				# A caltrop lames what treads on it, too.
				if hazard.kind == "caltrop":
					creature.afflictions.slow = {"share": 0.5, "left": 1.5}
				strike(creature, hazard.damage, Vector2.ZERO, 0.0, 0.0, hazard.kind, hazard.by)
				used = true
				break
			if hazard.ready.get(creature, 0.0) <= time:
				hazard.ready[creature] = time + TICK
				creature.afflictions.slow = {"share": 0.5, "left": 0.6}
				strike(creature, hazard.damage, Vector2.ZERO, 0.0, 0.0, "spikes", hazard.by)
		if not used and hazard.until > time:
			lying.append(hazard)
		elif hazard.kind == "spikes":
			events.append({"position": hazard.position, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "trampled", "giant": false, "kind": "ranjau_bambu"})
	hazards = lying


## The creatures in the grid's cells within reach of a point: what's near, without looking at all.
func _near(where: Vector2, reach: float) -> Array[Creature]:
	var near: Array[Creature] = []
	var lowest := _cell_of(where - Vector2.ONE * reach)
	var highest := _cell_of(where + Vector2.ONE * reach)
	for x in range(lowest.x, highest.x + 1):
		for y in range(lowest.y, highest.y + 1):
			for creature: Creature in _grid.get(Vector2i(x, y), []):
				near.append(creature)
	return near


## Firecrackers, popping one after another where they landed, each a small blast.
func _pop_crackers() -> void:
	var left: Array[Dictionary] = []
	for cracker in crackers:
		cracker.left -= STEP
		if cracker.left <= 0.0:
			cracker.left = POP_INTERVAL
			cracker.count -= 1
			var at: Vector2 = cracker.position + Vector2(random.randf_range(-0.3, 0.3), random.randf_range(-0.3, 0.3))
			blast(at, POP_RADIUS, cracker.damage, 1.6, 1.4, "petasan", cracker.by)
		if cracker.count > 0:
			left.append(cracker)
	crackers = left


## The first creature along the path a round moved this step, at the height it passed.
func _first_hit(shot: Shot) -> Object:
	var from := shot.previous
	var to := shot.position
	# Widened by the widest creature, so a round grazing a dog's edge isn't missed.
	var lowest := _cell_of(Vector2(minf(from.x, to.x), minf(from.y, to.y)) - Vector2.ONE * (CELL + 0.25))
	var highest := _cell_of(Vector2(maxf(from.x, to.x), maxf(from.y, to.y)) + Vector2.ONE * (CELL + 0.25))
	var first: Object = null
	var first_along := INF
	for x in range(lowest.x, highest.x + 1):
		for y in range(lowest.y, highest.y + 1):
			for creature: Creature in _grid.get(Vector2i(x, y), []):
				if not creature.alive() or shot.struck.has(creature):
					continue
				var closest := Geometry2D.get_closest_point_to_segment(creature.body.position, from, to)
				if closest.distance_to(creature.body.position) > creature.body.radius:
					continue
				var along := from.distance_to(closest)
				var share := along / maxf(from.distance_to(to), 0.0001)
				var passing := lerpf(shot.previous_height, shot.height, share)
				if passing < creature.body.height or passing > creature.body.height + creature.body.tall:
					continue
				if along < first_along:
					first_along = along
					first = creature
	for giant in giants:
		if not giant.standing() or shot.struck.has(giant):
			continue
		var closest := Geometry2D.get_closest_point_to_segment(giant.body.position, from, to)
		if closest.distance_to(giant.body.position) > giant.body.radius:
			continue
		var along := from.distance_to(closest)
		var passing := lerpf(shot.previous_height, shot.height, along / maxf(from.distance_to(to), 0.0001))
		if passing >= giant.body.height and passing <= giant.body.height + giant.body.tall and along < first_along:
			first_along = along
			first = giant
	for structure in structures:
		if not structure.alive() or shot.struck.has(structure):
			continue
		var closest := Geometry2D.get_closest_point_to_segment(structure.body.position, from, to)
		if closest.distance_to(structure.body.position) > structure.body.radius:
			continue
		var along := from.distance_to(closest)
		var passing := lerpf(shot.previous_height, shot.height, along / maxf(from.distance_to(to), 0.0001))
		if passing <= structure.body.tall + 0.1 and along < first_along:
			first_along = along
			first = structure
	# A machine stops a round where the round meets its steel, its joint where that's open.
	for machine in machines:
		for part: Object in [machine.joint, machine]:
			if not part.alive() or (part == machine and not machine.standing()):
				continue
			var closest := Geometry2D.get_closest_point_to_segment(part.body.position, from, to)
			var inside: bool = (machine.covers(closest) if not machine.flying else closest.distance_to(machine.body.position) <= machine.body.radius) if part == machine else closest.distance_to(part.body.position) <= part.body.radius
			if not inside:
				continue
			var along := from.distance_to(closest)
			var passing := lerpf(shot.previous_height, shot.height, along / maxf(from.distance_to(to), 0.0001))
			if passing >= part.body.height - 0.1 and passing <= part.body.height + part.body.tall and along < first_along:
				first_along = along
				first = part
	return first


func _strike(creature: Object, shot: Shot) -> void:
	strike(creature, shot.damage, shot.velocity.normalized(), shot.weapon.knock, shot.weapon.lift, "round", shot.shooter, shot.weapon.name, shot.weapon.crit)


## A hit on a creature, from a round or a blade: it's hurt, thrown, and falls if it's done for.
func strike(target: Object, damage: float, direction: Vector2, knock: float, lift: float, by: String, attacker: Cat = null, source := "", extra_critical := 0.0) -> void:
	if not target.alive():
		return
	# What it's credited to, on his tally: the weapon, the mutation, the support, what's burning.
	var credit := source if not source.is_empty() else by
	# His own hits: some land harder, and his gear can make them shove harder. Critical past 100%
	# keeps paying: each whole hundred is a sure step up (x2, x3...), and what's left, the chance of
	# one more.
	var tier := 0
	if attacker != null:
		tier = critical_tier(attacker.critical + extra_critical)
		damage *= 1.0 + tier
		knock *= 1.0 + attacker.knockback_bonus
	if target is Structure:
		var structure: Structure = target
		var broke := minf(damage, structure.health)
		structure.health -= damage
		_tally(attacker, credit, broke, false)
		events.append({"position": structure.body.position, "height": structure.body.tall * 0.6, "direction": direction, "killed": not structure.alive(), "by": by, "giant": true, "kind": "structure", "structure": structure.kind, "damage": broke, "tier": tier, "ours": attacker != null, "source": credit})
		if not structure.alive():
			structure.broken(self)
			drop_salvage(structure.body.position, 2)
			events.append({"position": structure.body.position, "height": 0.0, "direction": Vector2.ZERO, "killed": true, "by": "structure_down", "giant": false, "kind": structure.kind})
		return
	if target is Machine or target is Machine.Joint:
		var on_joint: bool = target is Machine.Joint
		var machine: Machine = target.machine if on_joint else target
		var through := machine.take(damage, on_joint)
		if attacker != null:
			attacker.rush(through)
		_tally(attacker, credit, through, not machine.alive())
		events.append({"position": target.body.position, "height": minf(0.6, target.body.height + 0.2), "direction": direction, "killed": not machine.alive(), "by": by, "giant": true, "kind": "joint" if on_joint else "machine", "damage": through, "tier": tier, "ours": attacker != null, "source": credit, "on": machine})
		if not machine.alive():
			kills += 1
			machines_broken += 1
			if attacker != null:
				attacker.killed_one()
			fireflies.rise(machine.body.position, machine.worth, time)
			drop_salvage(machine.body.position, SALVAGE.get(machine.kind, 0))
		return
	# The Chairman counting his money isn't watching: hits land double.
	if target is Creature and target.state == Creature.State.COUNTING:
		damage *= 2.0
	var dealt: float = minf(damage, target.health)
	if attacker != null:
		attacker.rush(dealt)
	if target is Giant:
		var giant: Giant = target
		giant.take(damage, direction)
		# A push is shared over his mass: a round that throws a rat barely moves him.
		giant.body.velocity += direction * knock / Giant.HEFT
		_tally(attacker, credit, dealt, not giant.alive())
		events.append({"position": giant.body.position, "height": minf(0.3, Giant.TALL), "direction": direction, "killed": not giant.alive(), "by": by, "giant": true, "damage": dealt, "tier": tier, "ours": attacker != null, "source": credit, "on": giant})
		if not giant.alive():
			kills += 1
			giants_felled += 1
			if attacker != null:
				attacker.killed_one()
			fireflies.rise(giant.body.position, giant.worth, time)
			drop_salvage(giant.body.position, SALVAGE.get(giant.kind, 0))
		return
	var creature: Creature = target
	creature.health -= damage
	# A push is shared over its mass: a dog takes a hit a rat would fly from.
	# One that came late in Endless is heavier set, too: it's shoved less, by the root of its might.
	var heft: float = creature.stat("heft") * sqrt(creature.might)
	creature.body.push(direction * knock / heft, lift / heft)
	# Hit hard enough, what can only hop goes over, and struggles a while to get up.
	if creature.alive() and Creature.KINDS[creature.kind].has("topples") and knock / heft >= creature.stat("topples"):
		creature.tripped_for = maxf(creature.tripped_for, creature.stat("flat_for"))
	# The view drains these as it draws; headless, nothing does, so the oldest go.
	if events.size() >= 256:
		events.pop_front()
	_tally(attacker, credit, dealt, not creature.alive())
	events.append({
		"position": creature.body.position, "height": creature.body.height + creature.body.tall * 0.5,
		"direction": direction, "killed": not creature.alive(), "by": by, "giant": false, "kind": creature.kind,
		"damage": dealt, "tier": tier, "ours": attacker != null, "source": credit,
	})
	if creature.alive():
		return
	kills += 1
	if attacker != null:
		attacker.killed_one()
	fireflies.rise(creature.body.position, creature.worth + creature.glow, time)
	creatures.erase(creature)
	# What a tuyul was running off with, he drops: the salvage, and the fireflies he swallowed
	# rise again with his own.
	if creature.carrying > 0:
		drop_salvage(creature.body.position, creature.carrying)
	# A spirit goes out: nothing's left lying.
	if creature.spirit():
		return
	# It falls where it was hit, and keeps the way the hit sent it.
	var body := creature.body
	body.restitution = 0.3
	body.push(Vector2.ZERO, 1.2)
	fallen.append(body)


func _crumble() -> void:
	while fallen.size() > most_fallen:
		fading.append({"body": fallen.pop_front(), "left": FADE_TIME})
	var lasting: Array[Dictionary] = []
	for remains in fading:
		remains.left -= STEP
		if remains.left > 0.0:
			lasting.append(remains)
	fading = lasting


## Cats by a cage pick its lock; leave it and the pick slips back. Opened, its cat runs home.
func _pick_locks() -> void:
	for cage in cages:
		var picking := cats.any(func(cat: Cat) -> bool: return cat.alive() and not cat.body.airborne() and cat.body.position.distance_to(cage.body.position) <= Cage.PICK_REACH + cage.body.radius)
		if cage.pick(STEP, picking):
			rescued.append(cage.prisoner)
			events.append({"position": cage.body.position, "height": 0.2, "direction": Vector2.ZERO, "killed": false, "by": "cage_open", "giant": false, "kind": "cage"})
		cage.throw_at(self)
		cage.run_home(STEP, edge_near(cage.runner.position))
		if cage.opened and not cage.home:
			_keep_inside(cage.runner, true)
	cages = cages.filter(func(cage: Cage) -> bool: return not cage.home)


## Salvage on the move flies and slides; a cat walking over a piece takes it.
func _pick_up() -> void:
	var lying: Array[Pickup] = []
	for piece in pickups:
		if not piece.body.resting():
			piece.body.slide(STEP)
			piece.body.step(STEP)
			_keep_inside(piece.body)
		var taken := false
		for cat in cats:
			if cat.alive() and piece.body.height < 0.3 and cat.body.position.distance_to(piece.body.position) <= Pickup.REACH * (1.0 + cat.gathering_bonus):
				salvage += piece.amount
				taken = true
				events.append({"position": piece.body.position, "height": 0.1, "direction": Vector2.ZERO, "killed": false, "by": "pickup", "giant": false, "kind": "salvage"})
				break
		if not taken:
			lying.append(piece)
	pickups = lying


## A spot clear of what stands, at a point or as near it as there is one: tried there, then round
## it, a little further out each time.
func _clear_spot(near: Vector2) -> Vector2:
	for ring in 8:
		for turn in (1 if ring == 0 else 8):
			var spot := (near + Vector2.from_angle(TAU * turn / 8.0) * 0.6 * ring).clamp(Vector2.ONE, size - Vector2.ONE)
			if not solid_at(spot, 0.3):
				return spot
	return near


## The area's paper, lying where it lies until a cat walks over it: then it's his to take home, and
## he says what it is.
func _find_the_paper() -> void:
	if paper.is_empty() or paper_found:
		return
	for cat in cats:
		if cat.alive() and cat.body.position.distance_to(paper.position) <= PAPER_REACH:
			paper_found = true
			events.append({"position": paper.position, "height": 0.1, "direction": Vector2.ZERO, "killed": false, "by": "paper", "giant": false, "kind": "paper"})
			calls.append({"by": "Tompel", "text": area.paper.found, "at": cat.body.position, "follow": cat.body, "until": time + CALL_TIME, "human": false})
			return


## Fireflies near a cat come to him; caught, they count for the crew.
func _catch_fireflies() -> void:
	for caught in fireflies.step(STEP, cats):
		_gain_experience(caught.worth)
		events.append({"position": caught.position, "height": 0.3, "direction": Vector2.ZERO, "killed": false, "by": "firefly", "giant": false, "kind": "firefly"})


## A cat joining a run under way: in beside whoever's standing, a moment out of harm's way, and
## dealt the cards the crew's level-ups have handed out so far, one a level, so nobody joins behind.
## Back from a dropped connection, the same cat comes back as it was: no cards dealt again.
func drop_in(cat: Cat, returning := false) -> void:
	var standing := cats.filter(func(each: Cat) -> bool: return each.alive())
	if not standing.is_empty():
		cat.body.position = (standing[0] as Cat).body.position + Vector2(-0.6, 0.3)
	cat.body.velocity = Vector2.ZERO
	_keep_inside(cat.body)
	cat.safe_for = DROP_IN_SAFE_TIME
	if not returning:
		for missed in level - 1:
			var offer := Upgrades.offer(cat, random)
			if not offer.is_empty():
				cat.offers.append(offer)
	if not cat in cats:
		cats.append(cat)
	if cat.charm != null:
		cat.charm.body.position = cat.body.position + cat.charm.facing_offset(cat)
	events.append({"position": cat.body.position, "height": 0.2, "direction": Vector2.ZERO, "killed": false, "by": "up", "giant": false, "kind": "cat"})


## Whether more than one cat is fighting: the crew's rules, lives and getting up, apply.
func together() -> bool:
	return cats.size() > 1


## How much more of the horde the crew draws than one cat alone.
func crew_scale() -> float:
	return 1.0 + CREW_SHARE * maxi(cats.size() - 1, 0)


## Whether the run is over: alone, when he's down; together, when the lives are spent.
func over() -> bool:
	if not together():
		return cats.is_empty() or not cats[0].alive()
	return lost


## On one screen, nobody walks out of the view: each cat is held within the leash of the others,
## but only the way it moved this step, so the one walking off stops, and the rest aren't dragged
## along.
func _hold_together(was_at: Dictionary) -> void:
	if leash == Vector2.ZERO or not together():
		return
	for cat in cats:
		var lowest := Vector2.INF
		var highest := -Vector2.INF
		for other in cats:
			if other != cat:
				lowest = lowest.min(other.body.position)
				highest = highest.max(other.body.position)
		var held := cat.body.position.clamp(highest - leash, lowest + leash)
		var moved: Vector2 = cat.body.position - was_at.get(cat, cat.body.position)
		var back := held - cat.body.position
		for axis in 2:
			if back[axis] != 0.0 and signf(moved[axis]) == -signf(back[axis]):
				cat.body.position[axis] = held[axis]
				cat.body.velocity[axis] = 0.0


## Together, a cat down is got up by a crewmate standing by, or by a life once nobody has come.
func _tend_the_downed() -> void:
	if not together():
		return
	var standing := cats.filter(func(cat: Cat) -> bool: return cat.alive())
	for cat in cats:
		if cat.alive():
			continue
		if not cat.downed:
			cat.downed = true
			cat.down_for = DOWN_TIME
			cat.revived = 0.0
			events.append({"position": cat.body.position, "height": 0.2, "direction": Vector2.ZERO, "killed": false, "by": "downed", "giant": false, "kind": "cat"})
		var helped := standing.any(func(helper: Cat) -> bool: return not helper.body.airborne() and helper.body.position.distance_to(cat.body.position) <= REVIVE_REACH + helper.body.radius + cat.body.radius)
		if helped:
			# Getting them up takes a crewmate's time, not a life, and the clock waits while it does.
			cat.revived += STEP
			if cat.revived >= REVIVE_TIME:
				_get_up(cat, REVIVED_HEALTH, cat.body.position)
			continue
		cat.revived = maxf(cat.revived - STEP, 0.0)
		cat.down_for -= STEP
		if cat.down_for > 0.0:
			continue
		if lives <= 0:
			lost = true
			continue
		lives -= 1
		# Up beside whoever's still standing, or where they lay if nobody is.
		var beside := cat.body.position
		if not standing.is_empty():
			beside = (standing[0] as Cat).body.position + Vector2(0.6, 0.0)
		_get_up(cat, 1.0, beside)
	# Everyone down with no life to come back on: nobody is left to get anyone up.
	if standing.is_empty() and lives <= 0:
		lost = true


func _get_up(cat: Cat, share: float, where: Vector2) -> void:
	cat.health = cat.max_health * share
	cat.downed = false
	cat.revived = 0.0
	cat.safe_for = UP_SAFE_TIME
	cat.body.position = where
	cat.body.velocity = Vector2.ZERO
	_keep_inside(cat.body)
	events.append({"position": cat.body.position, "height": 0.2, "direction": Vector2.ZERO, "killed": false, "by": "up", "giant": false, "kind": "cat"})


## Experience needed to go from this level to the next.
## What a level takes: a little more each level, and past LEVELS_STEEPEN more again each level, so
## a long run keeps leveling but never a level every few seconds.
const LEVELS_STEEPEN := 15
const LEVELS_STEEPNESS := 0.5

static func experience_needed(at_level: int) -> int:
	var past := maxi(at_level - LEVELS_STEEPEN, 0)
	return 4 + at_level * 3 + floori(LEVELS_STEEPNESS * past * past)


func _gain_experience(amount: int) -> void:
	experience += amount
	while experience >= experience_needed(level):
		experience -= experience_needed(level)
		level += 1
		for cat in cats:
			var offer := Upgrades.offer(cat, random)
			# Never an empty card: with mastery there's always something, but if not, no card.
			if not offer.is_empty():
				cat.offers.append(offer)


## With no cat in the clearing (behind the title, say) the horde and the giants amble about: each
## picks somewhere and goes there, then somewhere else. Fleeing, each makes for the jungle's edge
## nearest it, and is gone into it.
func _wander() -> void:
	if fleeing:
		for walker: Object in creatures + giants:
			if not walker.wander_to.is_finite():
				walker.wander_to = edge_near(walker.body.position, 1.0)
		creatures = creatures.filter(func(creature: Creature) -> bool: return creature.body.position.distance_to(creature.wander_to) > 1.6)
		giants = giants.filter(func(giant: Giant) -> bool: return not giant.standing() or giant.body.position.distance_to(giant.wander_to) > 1.8)
		return
	if not cats.is_empty():
		return
	for creature in creatures:
		if not creature.wander_to.is_finite() or creature.body.position.distance_to(creature.wander_to) < 0.4:
			creature.wander_to = pull_inside(Vector2(random.randf_range(1.0, size.x - 1.0), random.randf_range(1.0, size.y - 1.0)), 1.0)
	for giant in giants:
		if not giant.wander_to.is_finite() or giant.body.position.distance_to(giant.wander_to) < 1.0:
			giant.wander_to = pull_inside(Vector2(random.randf_range(3.0, size.x - 3.0), random.randf_range(3.0, size.y - 3.0)), 3.0)


## A clearing isn't a box. Along each side the jungle comes in by its own depth, which wanders:
## bulging in here, falling back there, and deepest at the corners, so they're rounded. Kept as
## each side's depth every SHAPE_STEP meters along it (top, bottom, left, right), from the run's
## seed, so a guest online lays out the same clearing. With none, the place is its rectangle: the
## liberation areas, laid out by hand, are.
const SHAPE_STEP := 0.5
## A grove's jungle comes in less: its drains and what stands in it need the room.
const GROVE_DEEPEST := 2.0
## How far the jungle comes in, in meters: at most, and at the corners besides.
const SHAPE_DEEPEST := 3.0
const SHAPE_CORNER := 3.5
const SHAPE_CORNER_REACH := 6.0
var _depths: Array[PackedFloat32Array] = []


## Shapes the place from a seed: Endless's clearing and a grove are. How deep the jungle comes in
## is up to `deepest` meters.
func shape(seed_value: int, deepest := SHAPE_DEEPEST) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = seed_value * 7 + 3
	_depths.clear()
	for side in 4:
		var length := size.x if side < 2 else size.y
		var count := ceili(length / SHAPE_STEP) + 1
		var depths := PackedFloat32Array()
		depths.resize(count)
		var long_wave := dice.randf_range(10.0, 16.0)
		var short_wave := dice.randf_range(4.0, 7.0)
		var phases := [dice.randf() * TAU, dice.randf() * TAU]
		for index in count:
			var along := index * SHAPE_STEP
			var wander := 0.5 + 0.3 * sin(along / long_wave * TAU + phases[0]) + 0.2 * sin(along / short_wave * TAU + phases[1])
			var from_end := minf(along, length - along)
			var corner := SHAPE_CORNER * pow(maxf(1.0 - from_end / SHAPE_CORNER_REACH, 0.0), 2.0)
			depths[index] = clampf(wander, 0.0, 1.0) * deepest + corner
		_depths.append(depths)


## Whether the place has a shape of its own, or is its rectangle.
func shaped() -> bool:
	return not _depths.is_empty()


## How far the jungle comes in on a side (0 top, 1 bottom, 2 left, 3 right) at a point along it.
func depth(side: int, along: float) -> float:
	if _depths.is_empty():
		return 0.0
	var depths := _depths[side]
	var at := clampf(along / SHAPE_STEP, 0.0, depths.size() - 1.0)
	var low := floori(at)
	var high := mini(low + 1, depths.size() - 1)
	return lerpf(depths[low], depths[high], at - low)


## Whether a point is inside the place, by a margin: inside its shape, not just its rectangle.
func inside(where: Vector2, margin := 0.0) -> bool:
	return where.x >= depth(2, where.y) + margin and where.x <= size.x - depth(3, where.y) - margin \
			and where.y >= depth(0, where.x) + margin and where.y <= size.y - depth(1, where.x) - margin


## A point brought inside the place, by a margin, if it isn't.
func pull_inside(where: Vector2, margin := 0.0) -> Vector2:
	var low_x := depth(2, where.y) + margin
	var high_x := size.x - depth(3, where.y) - margin
	var x := clampf(where.x, low_x, maxf(high_x, low_x))
	var low_y := depth(0, x) + margin
	var high_y := size.y - depth(1, x) - margin
	return Vector2(x, clampf(where.y, low_y, maxf(high_y, low_y)))


## The point on the jungle's edge nearest a point, moved along it by `past` meters (out into the
## jungle if positive, in from it if negative).
func edge_near(at: Vector2, past := 0.0) -> Vector2:
	var edges: Array[Vector2] = [
		Vector2(at.x, depth(0, at.x) - past), Vector2(at.x, size.y - depth(1, at.x) + past),
		Vector2(depth(2, at.y) - past, at.y), Vector2(size.x - depth(3, at.y) + past, at.y),
	]
	edges.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(at) < b.distance_to(at))
	return edges[0]


func _keep_inside(body: Body, sidestep := false, big := false) -> void:
	var inside := body.position.clamp(Vector2.ONE * body.radius, size - Vector2.ONE * body.radius)
	if not _depths.is_empty():
		inside = pull_inside(body.position, body.radius)
	if inside.x != body.position.x:
		body.velocity.x = 0.0
	if inside.y != body.position.y:
		body.velocity.y = 0.0
	body.position = inside
	if obstacles.is_empty():
		return
	for obstacle: Obstacle in _standing_near.get(Vector2i(body.position.floor()), []):
		if body.height >= obstacle.tall or (big and obstacle.tall <= STEPS_OVER) or not obstacle.contains(body.position, body.radius):
			continue
		var out := obstacle.push_out(body.position, body.radius)
		var normal := (out - body.position).normalized()
		# What was going into it stops going into it, and keeps going along it.
		var into := body.velocity.dot(-normal)
		if into > 0.0:
			body.velocity += normal * into
		if sidestep and into > 0.0:
			# Head-on into a face, with nowhere else to be: along it, to the nearer end.
			var along := normal.orthogonal()
			if along.dot(obstacle.center - out) > 0.0:
				along = -along
			out += along * into * STEP
		body.position = out


## Whether anything standing is at a point, within a margin, lower than a height.
func solid_at(where: Vector2, margin := 0.0, height := 0.0) -> bool:
	for obstacle in obstacles:
		if height < obstacle.tall and obstacle.contains(where, margin):
			return true
	return false


## Whether a straight line over the ground, at a height, is clear of everything standing.
func clear_between(from: Vector2, to: Vector2, height := EYE) -> bool:
	for obstacle in obstacles:
		if height < obstacle.tall and obstacle.crossing(from, to) <= 1.0:
			return false
	return true


## Which way something at a point goes to reach another: straight in the open, around whatever
## stands between. A wide walker keeps further off.
func way(from: Vector2, to: Vector2, wide := false) -> Vector2:
	var field := _wide if wide else _narrow
	if field == null or from.distance_to(to) < FlowField.CELL * 2.0:
		return (to - from).normalized()
	return field.way(from, to)


## The ways to the cats, found again whenever one has moved on to other ground.
func _find_the_ways() -> void:
	if obstacles.is_empty():
		return
	var points: Array[Vector2] = []
	for cat in cats:
		if cat.alive():
			points.append(cat.body.position)
	if points.is_empty():
		return
	# A little each step: finding a whole way in one stopped the world for most of a frame.
	_narrow.toward(points, true)
	if _wide != null and giants.any(func(giant: Giant) -> bool: return giant.standing()) or machines.any(func(machine: Machine) -> bool: return machine.standing()):
		_wide.toward(points, true)


## Lays out the place: how big, and what stands where.
func lay_out(place_size: Vector2, standing: Array[Obstacle]) -> void:
	size = place_size
	obstacles = standing
	_narrow = FlowField.new(size, obstacles, NARROW) if not obstacles.is_empty() else null
	var tall_ones: Array[Obstacle] = obstacles.filter(func(obstacle: Obstacle) -> bool: return obstacle.tall > STEPS_OVER)
	_wide = FlowField.new(size, tall_ones, WIDE) if not tall_ones.is_empty() else null
	# Near enough to touch the widest body there is, a machine's.
	_standing_near.clear()
	for obstacle in obstacles:
		var reach := obstacle.rect.grow(1.4)
		for x in range(floori(reach.position.x), floori(reach.end.x) + 1):
			for y in range(floori(reach.position.y), floori(reach.end.y) + 1):
				if not _standing_near.has(Vector2i(x, y)):
					_standing_near[Vector2i(x, y)] = []
				_standing_near[Vector2i(x, y)].append(obstacle)


## The horde comes out of the jungle all around the clearing, and now and then, a giant: what the
## plan has, when it says.
func _spawn() -> void:
	if not spawning:
		return
	var giants_plan: Dictionary = plan.get("giants", {})
	if not giants_plan.is_empty():
		_since_giant += STEP
		var more_giants := mini(int(maxf(time - PRESSURE_FROM, 0.0) / GIANTS_MORE_EVERY), GIANTS_MORE) if area.is_empty() else 0
		if _since_giant >= giants_plan.interval and giants.filter(func(giant: Giant) -> bool: return giant.standing()).size() < giants_plan.most + more_giants:
			_since_giant = 0.0
			_giants_sent += 1
			var chainsaw: bool = giants_plan.has("chainsaw_from") and time >= giants_plan.chainsaw_from and _giants_sent % int(giants_plan.chainsaw_every) == 0
			var gate := edge_point()
			add_giant(gate, giants_plan.get("kind", "chainsaw" if chainsaw else "worker"))
			if giants_plan.get("kind", "") == "planter":
				crew_came = true
				_call("crew", gate)
	var machines_plan: Dictionary = plan.get("machines", {})
	if not machines_plan.is_empty():
		_since_machine += STEP
		if _since_machine >= machines_plan.interval and not machines.any(func(machine: Machine) -> bool: return machine.standing()):
			_since_machine = 0.0
			# It drives in out of the jungle, facing the clearing, and away from the wrecks of those
			# before it, so they don't end up stacked on one another.
			var gate := edge_point()
			for attempt in 8:
				if machines.all(func(machine: Machine) -> bool: return machine.body.position.distance_to(gate) >= WRECKS_APART):
					break
				gate = edge_point()
			add_machine(gate.clamp(Vector2.ONE * 1.6, size - Vector2.ONE * 1.6), (size / 2.0 - gate).angle(), machines_plan.kind)
	var cages_plan: Dictionary = plan.get("cages", {})
	if not cages_plan.is_empty():
		_since_cage += STEP
		if _since_cage >= cages_plan.interval and cages.filter(func(cage: Cage) -> bool: return not cage.opened).size() < cages_plan.most + goal_cages.filter(func(cage: Cage) -> bool: return not cage.opened).size():
			var spot := _cage_spot()
			if spot.is_finite():
				_since_cage = 0.0
				add_cage(spot)
	var dogs_plan: Dictionary = plan.get("dogs", {})
	if not dogs_plan.is_empty():
		_since_dogs += STEP
		if _since_dogs >= dogs_plan.interval:
			_since_dogs = 0.0
			var dogs := creatures.filter(func(creature: Creature) -> bool: return creature.kind == "dog").size()
			# A pack comes out of the jungle together, and in Endless the packs grow as it hardens.
			var more_dogs := mini(int(maxf(time - PRESSURE_FROM, 0.0) / DOGS_MORE_EVERY), DOGS_MORE) if area.is_empty() else 0
			var gate := edge_point()
			for index in mini(dogs_plan.pack + more_dogs, dogs_plan.most + more_dogs * DOG_PACK - dogs):
				add_creature((gate + Vector2(random.randf_range(-0.6, 0.6), random.randf_range(-0.6, 0.6))).clamp(Vector2.ONE * 0.3, size - Vector2.ONE * 0.3), "dog")
	var packs: Array = plan.get("packs", [])
	for index in packs.size():
		var pack: Dictionary = packs[index]
		_since_packs[index] += STEP
		if _since_packs[index] >= pack.interval:
			_since_packs[index] = 0.0
			var out_already := creatures.filter(func(creature: Creature) -> bool: return creature.kind == pack.kind).size()
			# A pack comes out of the trees together.
			var gate := edge_point()
			for each in mini(pack.pack, pack.most - out_already):
				if _stays_away(pack.kind):
					continue
				add_creature((gate + Vector2(random.randf_range(-0.6, 0.6), random.randf_range(-0.6, 0.6))).clamp(Vector2.ONE * 0.3, size - Vector2.ONE * 0.3), pack.kind)
			if pack.kind == "rat_baron" and out_already < pack.most:
				_call("baron", gate)
	var rats_plan: Dictionary = plan.get("rats", {})
	if rats_plan.is_empty() or creatures.size() >= MOST_CREATURES:
		return
	_since_spawn += STEP
	var interval: float = 1.0 / ((rats_plan.rate + rats_plan.growth * time) * crew_scale())
	while _since_spawn >= interval and creatures.size() < MOST_CREATURES:
		_since_spawn -= interval
		var kind := _one_of(rats_plan.get("kinds", {"rat": 1}))
		if not _stays_away(kind):
			add_creature(edge_point(), kind)


## One kind from a mix, by its share of it.
func _one_of(kinds: Dictionary) -> String:
	var total := 0
	for kind: String in kinds:
		total += kinds[kind]
	var pick := random.randi_range(1, total)
	for kind: String in kinds:
		pick -= kinds[kind]
		if pick <= 0:
			return kind
	return kinds.keys()[0]


## Whether a point is in smoke a smoke monkey left.
func in_smoke(where: Vector2) -> bool:
	for puff in smoke:
		if where.distance_to(puff.position) <= SMOKE_RADIUS:
			return true
	return false


func add_smoke(at: Vector2) -> void:
	smoke.append({"position": at, "left": SMOKE_TIME})
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "smoke", "giant": false, "kind": "monkey", "radius": SMOKE_RADIUS})


func _drift_smoke() -> void:
	if smoke.is_empty():
		return
	for puff in smoke:
		puff.left -= STEP
	smoke = smoke.filter(func(puff: Dictionary) -> bool: return puff.left > 0.0)


## Tuyul on their errands: one carrying salvage, or fireflies enough, makes for the trees, and is
## gone into them with it; one with nothing goes for salvage lying near enough to smell, and takes
## it, or else a firefly. With neither, it goes for a cat.
## The experience in fireflies a tuyul swallows before he's off with it.
const GLOW_ENOUGH := 6


func _send_on_errands() -> void:
	var escaped: Array[Creature] = []
	for creature in creatures:
		if creature.calm:
			# Come to itself, a Keeper makes for the trees, and is gone into them.
			if not creature.errand.is_finite():
				creature.errand = _nearest_edge(creature.body.position)
			if creature.body.position.distance_to(creature.errand) < 0.5:
				escaped.append(creature)
			continue
		if not Creature.KINDS[creature.kind].get("steals", false):
			continue
		var at := creature.body.position
		# Fireflies he runs through, he swallows, whatever he's after.
		var swallowed := fireflies.take_near(at, creature.body.radius + Fireflies.CATCH)
		if swallowed > 0:
			creature.glow += swallowed
			creature.errand = Vector2.INF
			events.append({"position": at, "height": 0.2, "direction": Vector2.ZERO, "killed": false, "by": "stolen", "giant": false, "kind": creature.kind})
		if creature.carrying > 0 or creature.glow >= GLOW_ENOUGH:
			if not creature.errand.is_finite():
				creature.errand = _nearest_edge(at)
			if at.distance_to(creature.errand) < 0.4:
				escaped.append(creature)
			continue
		creature.errand = Vector2.INF
		var nearest: Pickup = null
		for piece in pickups:
			if piece.body.height < 0.3 and at.distance_to(piece.body.position) <= Creature.SNIFFS and (nearest == null or at.distance_to(piece.body.position) < at.distance_to(nearest.body.position)):
				nearest = piece
		if nearest == null:
			# No salvage: the nearest firefly will do.
			var light := fireflies.nearest(at, Creature.SNIFFS)
			if light.is_finite():
				creature.errand = light
			continue
		if at.distance_to(nearest.body.position) <= creature.body.radius + Pickup.REACH * 0.5:
			pickups.erase(nearest)
			creature.carrying = nearest.amount
			events.append({"position": at, "height": 0.1, "direction": Vector2.ZERO, "killed": false, "by": "stolen", "giant": false, "kind": creature.kind})
		else:
			creature.errand = nearest.body.position
	for creature in escaped:
		creatures.erase(creature)
		events.append({"position": creature.body.position, "height": 0.1, "direction": Vector2.ZERO, "killed": false, "by": "calmed" if creature.calm else "escaped", "giant": false, "kind": creature.kind})


## The nearest point just inside the edge, where the trees start, that nothing stands on.
func _nearest_edge(at: Vector2) -> Vector2:
	var edges: Array[Vector2] = [Vector2(at.x, depth(0, at.x) + 0.3), Vector2(at.x, size.y - depth(1, at.x) - 0.3), Vector2(depth(2, at.y) + 0.3, at.y), Vector2(size.x - depth(3, at.y) - 0.3, at.y)]
	edges.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(at) < b.distance_to(at))
	for edge in edges:
		if not solid_at(edge, 0.3):
			return edge
	return edges[0]


## The siege's fires: the roofs catch one after another; a cat at the well fills a bucket, and
## standing at a burning house's door, empties it over the fire, and the fire's out. A roof left
## burning throws embers out, ember wisps, one every so often.
func _fight_fires() -> void:
	if roofs.is_empty():
		return
	for roof in roofs:
		if roof.out:
			continue
		if not roof.lit:
			roof.lights_in -= STEP
			if roof.lights_in <= 0.0:
				roof.lit = true
				events.append({"position": roof.door, "height": 1.8, "direction": Vector2.ZERO, "killed": false, "by": "roof_alight", "giant": false, "kind": roof.building})
				_call("roof", roof.door)
			continue
		roof.ember_in -= STEP
		if roof.ember_in <= 0.0:
			roof.ember_in = EMBER_EVERY
			add_creature(roof.door, "wisp")
		var dousing := false
		for cat in cats:
			if cat.alive() and cat.water and cat.body.position.distance_to(roof.door) <= DOOR_REACH:
				dousing = true
				roof.doused += STEP / DOUSE_TIME
				if roof.doused >= 1.0:
					roof.out = true
					cat.water = false
					events.append({"position": roof.door, "height": 1.2, "direction": Vector2.ZERO, "killed": false, "by": "doused", "giant": false, "kind": roof.building})
				break
		if not dousing:
			roof.doused = maxf(roof.doused - STEP * 0.3, 0.0)
	for cat in cats:
		if not cat.alive() or cat.water:
			_filling.erase(cat)
			continue
		var at_well := Vector2(clampf(cat.body.position.x, well.position.x, well.end.x), clampf(cat.body.position.y, well.position.y, well.end.y))
		if cat.body.position.distance_to(at_well) <= WELL_REACH + cat.body.radius:
			_filling[cat] = _filling.get(cat, 0.0) + STEP / FILL_TIME
			if _filling[cat] >= 1.0:
				_filling.erase(cat)
				cat.water = true
				events.append({"position": cat.body.position, "height": 0.3, "direction": Vector2.ZERO, "killed": false, "by": "bucket", "giant": false, "kind": "cat"})
		else:
			_filling.erase(cat)


## How full each cat's bucket is getting at the well, 0 to 1, for the view.
func filling(cat: Cat) -> float:
	return _filling.get(cat, 0.0)


## Into an area of the forest: its plan for what spawns, and its goal's things where it puts them.
func begin_area(area_id: String, goal_kept := false, papers_home: Array[String] = []) -> void:
	area = Areas.named(area_id)
	plan = area.plan
	lay_out(area.get("size", SIZE), Areas.obstacles(area))
	_reset_spawning()
	paper = {}
	paper_found = false
	if area.has("paper") and not area_id in papers_home:
		paper = {"position": _clear_spot(area.paper.at)}
	if goal_kept:
		# Done on an earlier run, and it stays done: what was broken stays broken, the caged stay
		# free. Only the boss is left, once he's had time to grow.
		goal_done = true
		boss_in = BOSS_BUILD_UP
		return
	var goal: Dictionary = area.goal
	match goal.kind:
		"structures":
			for spot: Vector2 in goal.at:
				var structure := Structure.new(goal.structure)
				structure.body.position = spot
				structures.append(structure)
		"cages":
			# Each where the company left it this time: somewhere near its corner, never the same
			# spot twice running, so the way to them is learned fresh.
			# The same cats each time he tries: a cage opened on a run that failed holds the cat
			# it held, who's home already, and isn't housed twice.
			for index in goal.at.size():
				var cage := add_cage(_goal_cage_spot(goal.at[index]))
				cage.prisoner = {"name": Cage.NAMES[(absi(hash(area_id)) + index * 7) % Cage.NAMES.size()], "coat": Cage.COATS[(absi(hash(area_id)) + index) % Cage.COATS.size()]}
				goal_cages.append(cage)
		"levers":
			for spot: Vector2 in goal.at:
				levers.append({"position": spot, "picked": 0.0, "pulled": false})
		"fires":
			well = goal.well
			for index in goal.roofs.size():
				var building: String = goal.roofs[index]
				var lit_at_start: int = goal.lit_at_start
				roofs.append({
					"building": building, "door": VillageMap.door_step(VillageMap.footprint_of(building)),
					"lit": false, "out": false, "doused": 0.0, "ember_in": EMBER_EVERY,
					"lights_in": 0.0 if index < lit_at_start else goal.light_every * (index - lit_at_start + 1),
				})


## A corrupted grove, for Endless once there's peace with the forest: laid out from the run's seed,
## its spirits and the company's leftovers coming at him the way the grove plan has it.
func begin_grove(seed_value: int) -> void:
	area = {}
	grove = true
	plan = Areas.GROVE_PLAN
	var grove := Areas.grove(seed_value)
	size = grove.size
	shape(seed_value, GROVE_DEEPEST)
	# What's scattered stands inside the grove, not out in the jungle round it.
	var standing: Array[Obstacle] = []
	for obstacle in Areas.obstacles(grove):
		if obstacle.kind == "water" or inside(obstacle.center, obstacle.radius + 0.5):
			standing.append(obstacle)
	lay_out(grove.size, standing)
	_reset_spawning()
	cleansed = false
	drains.clear()
	# One at each end of the grove and one off its middle, never where he walks in.
	var middle_y := 3.5 if random.randf() < 0.5 else size.y - 3.5
	for near: Vector2 in [Vector2(size.x * 0.17, random.randf_range(4.0, size.y - 4.0)), Vector2(size.x * 0.5 + random.randf_range(-3.0, 3.0), middle_y), Vector2(size.x * 0.83, random.randf_range(4.0, size.y - 4.0))]:
		drains.append({"position": _drain_spot(near), "dammed": 0.0, "done": false})


## A spot near there for a drain: out in the open, clear of what stands, and apart from the others.
func _drain_spot(near: Vector2) -> Vector2:
	for attempt in 24:
		var spot := near + Vector2(random.randf_range(-2.5, 2.5), random.randf_range(-2.0, 2.0))
		if not Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)).has_point(spot) or not inside(spot, 2.0) or solid_at(spot, 1.0):
			continue
		if drains.any(func(drain: Dictionary) -> bool: return (drain.position as Vector2).distance_to(spot) < 6.0):
			continue
		return spot
	return pull_inside(near.clamp(Vector2(3.0, 3.0), size - Vector2(3.0, 3.0)), 2.0)


## Cats by a drain dam it; with nobody there, the earth slips back. The last one dammed cleanses
## the grove.
## The share fewer maddened Keepers come, for so many groves given back.
static func heard_for(groves_cleansed: int) -> float:
	return minf(groves_cleansed * KEEPERS_HEARD_EACH, KEEPERS_HEARD_MOST)


## Whether a kind of creature, coming into a grove, stays away instead: a Keeper that's heard.
func _stays_away(kind: String) -> bool:
	if not grove or keepers_heard <= 0.0:
		return false
	var kind_of: Dictionary = Creature.KINDS[kind]
	return kind_of.get("spirit", false) and not kind_of.get("hired", false) and random.randf() < keepers_heard


func _dam_drains() -> void:
	if not grove or cleansed:
		return
	for drain in drains:
		if drain.done:
			continue
		var damming := cats.any(func(cat: Cat) -> bool: return cat.alive() and not cat.body.airborne() and cat.body.position.distance_to(drain.position) <= DAM_REACH)
		drain.dammed = clampf(drain.dammed + (STEP / DAM_TIME if damming else -STEP * DAM_SLIPS), 0.0, 1.0)
		if drain.dammed >= 1.0:
			drain.done = true
			events.append({"position": drain.position, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "dammed", "giant": false, "kind": "drain"})
	if drains.all(func(drain: Dictionary) -> bool: return drain.done):
		_cleanse()


## The water's back in the peat: every maddened Keeper comes to itself and makes for the trees, no
## more come, and whoever was paid to be here keeps coming, harder.
func _cleanse() -> void:
	cleansed = true
	fireflies.call_all()
	events.append({"position": size / 2.0, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "cleansed", "giant": false, "kind": "grove"})
	for creature in creatures:
		if creature.keeper():
			creature.calm = true
	plan = Areas.GROVE_CLEANSED_PLAN
	_reset_spawning()
	_call("cleansed", size / 2.0)
	if chairman_due:
		boss_in = chairman_after


## The timers for what the plan spawns, set so each first comes when the plan says.
func _reset_spawning() -> void:
	_since_packs.clear()
	for pack: Dictionary in plan.get("packs", []):
		_since_packs.append(pack.interval - pack.from)
	_since_spawn = 0.0
	_since_giant = _first("giants")
	_since_dogs = _first("dogs")
	_since_machine = _first("machines")
	_since_cage = _first("cages")


func _first(key: String) -> float:
	var part: Dictionary = plan.get(key, {})
	return part.interval - part.from if not part.is_empty() else 0.0


## Where the goal stands, for the view: how much of it is done, and how much there is.
func goal_progress() -> Vector2:
	if area.is_empty():
		return Vector2.ZERO
	match area.goal.kind:
		"structures":
			return Vector2(structures.filter(func(structure: Structure) -> bool: return not structure.alive()).size(), structures.size())
		"cages":
			return Vector2(goal_cages.filter(func(cage: Cage) -> bool: return cage.opened).size(), goal_cages.size())
		"levers":
			return Vector2(levers.filter(func(lever: Dictionary) -> bool: return lever.pulled).size(), levers.size())
		"hold":
			return Vector2(minf(held_for, area.goal.seconds), area.goal.seconds)
		"fires":
			return Vector2(roofs.filter(func(roof: Dictionary) -> bool: return roof.out).size(), roofs.size())
	return Vector2.ZERO


## The area's goal, then its boss: once the goal's done, the boss comes; once the boss is beaten,
## the area is free.
func _pursue_goal() -> void:
	if area.is_empty() or liberated:
		return
	if not goal_done:
		if area.goal.kind == "hold" and cats.any(func(cat: Cat) -> bool: return cat.alive()):
			held_for += STEP
		var progress := goal_progress()
		if progress.y > 0.0 and progress.x >= progress.y:
			goal_done = true
			events.append({"position": size / 2.0, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "goal_done", "giant": false, "kind": area.id})
			_bring_in_the_boss()
		return
	if boss == null and boss_in > 0.0:
		boss_in -= STEP
		if boss_in <= 0.0:
			_bring_in_the_boss()
		return
	if boss != null and not (boss.standing() if boss is Machine or boss is Giant else boss.alive()):
		liberated = true
		fireflies.call_all()
		events.append({"position": boss.body.position, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "liberated", "giant": false, "kind": area.id})


## In a cleansed grove, the Chairman, if he's due: he comes out of the trees, and once he's down,
## he's beaten. The run goes on; the story waits for the walk home.
func _pursue_chairman() -> void:
	if not grove or not cleansed or not chairman_due or chairman_beaten:
		return
	if boss == null:
		if boss_in <= 0.0:
			return
		boss_in -= STEP
		if boss_in <= 0.0:
			var gate := edge_point()
			boss = add_creature(gate, "chairman")
			events.append({"position": gate, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "boss_arrives", "giant": true, "kind": "chairman"})
			_call("chairman", gate)
		return
	if not (boss as Creature).alive():
		chairman_beaten = true
		events.append({"position": boss.body.position, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "chairman_down", "giant": false, "kind": "chairman"})
		_call("chairman_down", boss.body.position)
		boss = null


func _bring_in_the_boss() -> void:
	var coming: Dictionary = area.boss
	var at: Vector2 = coming.at
	match coming.kind:
		"creature": boss = add_creature(at, coming.type)
		"giant": boss = add_giant(at, coming.type)
		"guardian":
			var guardian := Guardian.new()
			guardian.body.position = at
			giants.append(guardian)
			boss = guardian
		"machine": boss = add_machine(at, (size / 2.0 - at).angle(), coming.type)
	events.append({"position": at, "height": 0.0, "direction": Vector2.ZERO, "killed": false, "by": "boss_arrives", "giant": true, "kind": coming.type})
	_call("boss", at)


## Says the area's next line for a moment ("boss", "roof"), if it has one not yet said: over the
## boss, if that's who says it, or where it's said from, or where it happened.
func _call(moment: String, where: Vector2) -> void:
	var lines := _calls_here()
	for index in lines.size():
		var line: Dictionary = lines[index]
		if line.when != moment or index in _called:
			continue
		_called.append(index)
		var follow: Body = (boss.get("body") as Body) if line.get("over", "") == "boss" and boss != null else null
		calls.append({"by": line.by, "text": line.get("text", ""), "at": line.get("at", where), "follow": follow,
			"until": time + CALL_TIME, "human": line.get("human", false)})
		return


## The lines that can be said here: the area's, or a grove's.
func _calls_here() -> Array:
	if not area.is_empty():
		return area.get("calls", [])
	return Areas.GROVE_CALLS if grove else []


## Lines due at a time held ("held:<seconds>"), and lines said long enough ago taken down.
func _call_when_due() -> void:
	calls = calls.filter(func(line: Dictionary) -> bool: return line.until > time)
	var lines := _calls_here()
	for index in lines.size():
		var when: String = lines[index].when
		if when.begins_with("held:") and not index in _called and held_for >= float(when.trim_prefix("held:")):
			_call(when, size / 2.0)


## Structures stand where they are: they act, and nothing walks through them.
func _stand_structures() -> void:
	for structure in structures:
		if not structure.alive():
			continue
		structure.step(STEP, self)
		var walkers: Array = []
		walkers.append_array(cats)
		walkers.append_array(_near(structure.body.position, structure.body.radius + 0.4))
		for walker: Object in walkers:
			var apart: Vector2 = walker.body.position - structure.body.position
			var reach: float = structure.body.radius + walker.body.radius
			if apart.length() < reach and walker.body.height < structure.body.tall:
				walker.body.position = structure.body.position + (apart.normalized() if apart.length() > 0.001 else Vector2.DOWN) * reach


## Levers at the top of the slide: standing by one pulls it, a little at a time, and when it goes,
## its stack of logs comes rolling down the slope, crushing what's in the way.
func _pull_levers() -> void:
	for lever in levers:
		if lever.pulled:
			continue
		var pulling := cats.any(func(cat: Cat) -> bool: return cat.alive() and cat.body.position.distance_to(lever.position) <= LEVER_REACH)
		lever.picked = clampf(lever.picked + (STEP / LEVER_TIME if pulling else -STEP * 0.3), 0.0, 1.0)
		if lever.picked >= 1.0:
			lever.pulled = true
			logs.append({"y": lever.position.y + 0.8, "from": lever.position.x - LOG_LENGTH / 2.0, "to": lever.position.x + LOG_LENGTH / 2.0, "wait": LOG_WAIT, "struck": {}})
			events.append({"position": lever.position, "height": 0.0, "direction": Vector2.DOWN, "killed": false, "by": "lever", "giant": false, "kind": "lever"})


func _roll_logs() -> void:
	var rolling: Array[Dictionary] = []
	for log in logs:
		if log.wait > 0.0:
			# The stack shifts and groans before it lets go: the warning.
			log.wait -= STEP
			rolling.append(log)
			continue
		log.y += LOG_SPEED * STEP
		var crushing := func(where: Vector2, reach: float) -> bool: return where.x >= log.from - reach and where.x <= log.to + reach and absf(where.y - log.y) <= LOG_RADIUS + reach
		for creature: Creature in creatures.duplicate():
			if not creature.body.airborne() and crushing.call(creature.body.position, creature.body.radius):
				strike(creature, 100.0, Vector2.DOWN, 2.0, 1.0, "log")
		for target: Object in giants + machines:
			if target.standing() and not log.struck.has(target) and crushing.call(target.body.position, target.body.radius):
				log.struck[target] = true
				strike(target, LOG_DAMAGE, Vector2.DOWN, 0.0, 0.0, "log")
		for cat in cats:
			if not log.struck.has(cat) and cat.body.height < LOG_RADIUS * 2.0 and crushing.call(cat.body.position, cat.body.radius):
				if cat.hurt(LOG_HURT, Vector2.DOWN * 3.0, "rolling log"):
					log.struck[cat] = true
		if log.y < size.y + 1.0:
			rolling.append(log)
	logs = rolling


## Somewhere in the clearing for a cage: away from the edge, and far enough from every cat that
## getting to it is a choice. INF if a few tries find nowhere.
## How far from its corner a goal cage may be left, either way, in meters, and how far apart any
## two must stay.
const GOAL_CAGE_WANDER := Vector2(6.0, 5.0)
const GOAL_CAGES_APART := 8.0


## A spot for a goal's cage near where the area keeps it: open ground, inside the clearing, away
## from the others. Failing that, the area's own spot.
func _goal_cage_spot(near: Vector2) -> Vector2:
	for attempt in 16:
		var spot := near + Vector2(random.randf_range(-1.0, 1.0) * GOAL_CAGE_WANDER.x, random.randf_range(-1.0, 1.0) * GOAL_CAGE_WANDER.y)
		# Out in the clearing, not pressed against the jungle at its edge.
		if not Rect2(Vector2(3.5, 3.5), size - Vector2(7.0, 7.0)).has_point(spot):
			continue
		if solid_at(spot, 1.0) or (_narrow != null and _narrow.blocked(spot)):
			continue
		if goal_cages.any(func(cage: Cage) -> bool: return cage.body.position.distance_to(spot) < GOAL_CAGES_APART):
			continue
		return spot
	return near


## Somewhere for a trap nobody's looking at: one turning up in plain sight came out of nowhere. A
## place too small or too crowded to have such a spot gets none until it has.
func _cage_spot() -> Vector2:
	for attempt in 24:
		var spot := Vector2(random.randf_range(3.0, size.x - 3.0), random.randf_range(3.0, size.y - 3.0))
		if not inside(spot, 1.5) or solid_at(spot, 1.0) or (_narrow != null and _narrow.blocked(spot)):
			continue
		if cats.all(func(cat: Cat) -> bool: return absf(cat.body.position.x - spot.x) >= CAGE_OUT_OF_SIGHT.x or absf(cat.body.position.y - spot.y) >= CAGE_OUT_OF_SIGHT.y):
			return spot
	return Vector2.INF


## A random point just inside the jungle's edge, and not where something stands.
func edge_point() -> Vector2:
	var point := _edge_point()
	for attempt in 8:
		if not solid_at(point, 0.5):
			break
		point = _edge_point()
	return point


func _edge_point() -> Vector2:
	# Near a corner, a point on one side's edge can be past the other side's: brought in from both.
	return pull_inside(_point_on_edge(), 0.2)


func _point_on_edge() -> Vector2:
	var along := random.randf() * 2.0 * (size.x + size.y)
	if along < size.x:
		return Vector2(along, depth(0, along) + 0.2)
	along -= size.x
	if along < size.y:
		return Vector2(size.x - depth(3, along) - 0.2, along)
	along -= size.y
	if along < size.x:
		return Vector2(along, size.y - depth(1, along) - 0.2)
	along -= size.x
	return Vector2(depth(2, along) + 0.2, along)
