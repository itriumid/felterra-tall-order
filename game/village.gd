class_name Village
extends RefCounted
## The cats' village at the forest's edge, and everything that carries over between runs: the
## cats rescued, by name and coat; the salvage and the cloth; the buildings restored from ruin;
## what the smith has forged; and the looks bought. Kept in the player's data folder beside the
## settings and the best run.
##
## The village comes back as the story goes: nothing is restored with salvage. His own home is a
## ruin like the rest until the first cat he rescues fixes it up, as a thank-you; every other
## building comes back with an area freed. Each opens what it holds: his home is where he packs,
## the smithy forges, the Elder at the longhouse keeps the book of stories, and every hut houses two cats, who weave cloth while he's away. The first hut
## is the weaver's, and sells looks for cloth.
##
## A run starts with what any village has lying about: six weapons and five pieces of gear are all
## the cards can offer at first. Forging puts more weapons, gear and support into them, and freeing
## an area teaches him its dodge mutations. Anything had can be packed or left home, so the cards offer
## only what he wants; a forged piece of gear can be worn from a run's start. Unlocks, never stats
## on their own: runs grow wider, not easier.

const PATH := "user://village.cfg"

## What brings each building back from ruin: "rescue" for the first cat rescued, the area whose
## freeing brings home the cat whose trade it is, or for a hut, so many cats rescued, who build it
## themselves.
const RESTORED_BY := {
	"home": "rescue", "smithy": "edge", "hut_0": "deep", "longhouse": "sawpits",
	"watchtower": "clearing", "market": "slide", "healer": "offices", "shrine": "siege",
	"hut_1": 3, "hut_2": 5, "hut_3": 7, "hut_4": 9,
}
## What's told as he walks home to a building just restored, by name; "%s" in his home's line is
## the cat who fixed it.
const RESTORED_LINES := {
	"home": ["Your roof doesn't leak anymore. %s fixed it while you were out.", "A thank-you, for getting them out."],
	"smithy": ["Uncle Anvil has the company's tools from the edge, and two hammers he's sure are somewhere.", "The old smithy has its fire again."],
	"hut_0": ["Granny Whiskers has moved into the hut by the path, and set up her loom."],
	"longhouse": ["Patch was a carpenter before the sawpits. He starts on the longhouse the day he's home.", "It's big enough to hold everyone. After the sawpits, everyone wants to talk at once."],
	"watchtower": ["Saffron has built herself a tower by the gate, the way she likes it: tall, and a bit wobbly."],
	"market": ["Coffee and Cream have their stall back. They're already arguing over the prices."],
	"healer": ["Auntie Clove has her pots out, and the whole village smells of turmeric."],
	"hut_1": ["The cats you've rescued have built themselves a hut."],
	"hut_2": ["Another hut stands again, with room for two more."],
	"hut_3": ["Another hut stands again, built from the company's own planks."],
	"hut_4": ["The last hut stands again. The village is whole."],
	"shrine": ["The Great Tiger has raised his shrine by the gate, out of stone older than the village.", "Through it, the way to the groves still sick from the smoke."],
}
## The cast's names before they were given in English, and what they're called now: a village
## saved before keeps its cats, under their new names.
const RENAMED := {
	"Pak Besi": "Uncle Anvil", "Nenek Pus": "Granny Whiskers", "Si Belang": "Patch", "Jingga": "Saffron",
	"Kopi": "Coffee", "Susu": "Cream", "Bu Jamu": "Auntie Clove", "Datuk": "Skipper",
}
## What each building does, in full, for what's new as he walks home to it.
const EXPLAINS := {
	"home": "Your pack: choose what your cards can offer, and a piece of gear to wear from the start.",
	"smithy": "Forge weapons, gear and support with salvage. Once forged, they turn up on your cards.",
	"hut_0": "The weaver sells new looks for cloth. Cats housed in huts weave cloth while you're away.",
	"longhouse": "Read the story so far in the book of stories.",
	"watchtower": "Saffron watches the forest: on the map board, each area found shows its boss, and how to beat it.",
	"market": "Trade salvage for cloth, or cloth for salvage, at Coffee and Cream's prices.",
	"healer": "Auntie Clove brews a tonic for salvage: the next run starts with two more rerolls.",
	"hut_1": "Room for two more cats, weaving cloth while you're away.",
	"hut_2": "Room for two more cats, weaving cloth while you're away.",
	"hut_3": "Room for two more cats, weaving cloth while you're away.",
	"hut_4": "Room for two more cats, weaving cloth while you're away.",
	"shrine": "Endless is here now: cleanse a grove still sick from the smoke, a fresh one every run, with the forest's spirits on your side.",
}
## What each building opens, in a line, for its prompt.
const OPENS := {
	"home": "pack what you take on a run",
	"smithy": "the smith forges",
	"longhouse": "read the story so far",
	"hut_0": "the weaver sells looks for cloth",
	"watchtower": "the map shows each boss, and how to beat it",
	"market": "trade salvage and cloth",
	"healer": "a tonic for the next run",
	"shrine": "the way to the groves still sick",
}
## The market's prices, as {give, get}: salvage for cloth, and cloth for salvage. And the healer's
## tonic: what it costs, and the rerolls it starts the next run with.
const TRADES := {"cloth": {"salvage": 3, "cloth": 1}, "salvage": {"cloth": 1, "salvage": 2}}
const TONIC_COST := 6
## What Jogiboy has dug up for Tompel each time he walks home: he's the village's finder.
const JOGIBOY_FINDS := 2
const TONIC_REROLLS := 2
## How many caged cats Jogiboy can smell out in an area: its cages to free, and as many more as
## the company keeps there at once.
static func caged_in(area_id: String) -> int:
	var area := Areas.named(area_id)
	var count: int = (area.goal.at as Array).size() if area.goal.kind == "cages" else 0
	return count + int(area.plan.get("cages", {}).get("most", 0))


## The cub's ranks at the shrine, slowly: what each rank past the first costs in offerings, and
## what each element costs to wake, once; changing back to one woken is free. Offerings come one
## for every OFFERING_EVERY seconds lasted in a grove.
const RANK_COSTS: Array[int] = [8, 12, 16, 20, 26, 32, 38, 46, 54]
const ELEMENT_COSTS := {"ember": 0, "smoke": 30, "root": 30, "river": 40}
const OFFERING_EVERY := 60.0
const ELEMENT_NAMES := {"ember": "Ember", "smoke": "Smoke", "root": "Root", "river": "River"}
const ELEMENT_DOES := {
	"ember": "What it lands on burns",
	"smoke": "It lands in a cloud of smoke that slows the horde",
	"root": "Roots hold what it lands on where it stands",
	"river": "It lands in a wave that throws the horde off",
}

## Cats a restored hut houses, each weaving a cloth a run.
const CATS_PER_HUT := 2
## What's in the cards from the start, things any village has lying about: as many weapons as must
## stay packed, and five pieces of gear, so even the first run's cards are a draw, its first hand
## among them.
const STARTING: Array[String] = [
	"weapon:nunchaku", "weapon:handgun", "weapon:knife", "weapon:ketapel", "weapon:golok",
	"weapon:rattan_staff",
	"gear:caping", "gear:scarf", "gear:boots", "gear:sarong", "gear:gloves",
]
## A run starts with no weapon: its first draw is three weapons from what's packed, so the pack is
## his opening hand. Uncle Anvil tells him so, once, home with the smithy standing.
const PACK_TAUGHT := "teach:pack"
## How many of each kind must stay packed, for every place a run has for one: leaving things home
## narrows the cards, but never so far that they stop being a draw.
const KEEP_PACKED_PER_PLACE := 3
## What can be forged, by card id, and its salvage: every other weapon, the rest of the gear, and
## all the support. What a family grows into needs no forging: a forged rifle can evolve into a sniper
## rifle. Dodge mutations aren't forged; they're taught (Areas.teaches).
const FORGE := {
	"gear:vest": 8, "gear:hard_hat": 10, "gear:bell_collar": 6, "gear:goggles": 8,
	"gear:jamu_flask": 12, "gear:peci": 8, "gear:batik_shirt": 10, "gear:raincoat": 10,
	"gear:headlamp": 9, "gear:sunglasses": 12, "gear:bandana": 8, "gear:wristbands": 10,
	"gear:rubber_boots": 9, "gear:sandals": 8, "gear:tool_belt": 11, "gear:batik_headcloth": 9,
	"gear:ear_defenders": 10, "gear:life_jacket": 12, "gear:kebaya": 11, "gear:lanyard": 9,
	"gear:prayer_beads": 10, "gear:safety_glasses": 8, "gear:gem_rings": 12, "gear:rattan_bracers": 9,
	"gear:wooden_clogs": 8, "gear:fighting_sash": 11, "gear:marble_pouch": 7,
	"weapon:machete": 10, "weapon:badik": 10, "weapon:rencong": 12, "weapon:celurit": 14,
	"weapon:kujang": 14, "weapon:mandau": 16, "weapon:tombak": 16, "weapon:sumpit": 14, "weapon:bambu_runcing": 10,
	"weapon:panah": 16, "weapon:petasan": 14, "weapon:lamp_oil": 15, "weapon:nail_gun": 14,
	"weapon:flare_gun": 16, "weapon:rifle": 18, "weapon:crossbow": 18, "weapon:shotgun": 20,
	"weapon:grenade_launcher": 24,
	"support:gun_drone": 20, "support:net_drone": 18, "support:layang_layang": 16,
	"support:meriam_bambu": 18, "support:mines": 15, "support:ranjau_bambu": 12, "support:radio": 14,
	"support:bee_swarm": 17, "support:alarm_drum": 15, "support:snare": 13,
}
## Looks, by id: what each is and what it costs in cloth. His coat, and the umbul-umbul's colors.
const LOOKS := {
	"coat:tompel": {"name": "Tompel's own coat", "cloth": 0},
	"coat:orange": {"name": "Orange coat", "cloth": 0},
	"coat:gray": {"name": "Gray coat", "cloth": 6},
	"coat:black": {"name": "Black coat", "cloth": 8},
	"coat:cream": {"name": "Cream coat", "cloth": 8},
	"banners:festival": {"name": "Festival banners", "cloth": 0},
	"banners:rhodonite": {"name": "Rhodonite banners", "cloth": 10},
	"banners:lagoon": {"name": "Lagoon banners", "cloth": 10},
	"curtains:door": {"name": "Wooden doors", "cloth": 0},
	"curtains:batik": {"name": "Batik door curtains", "cloth": 8},
	"curtains:ikat": {"name": "Ikat door curtains", "cloth": 10},
	"curtains:songket": {"name": "Songket door curtains", "cloth": 14},
	"awnings:none": {"name": "No awnings", "cloth": 0},
	"awnings:red": {"name": "Red-striped awnings", "cloth": 8},
	"awnings:teal": {"name": "Teal-striped awnings", "cloth": 8},
}
## What a look is worn on, by the start of its id, and what's worn there from the start.
const WORN_FROM_THE_START := {"coat": "tompel", "banners": "festival", "curtains": "door", "awnings": "none"}
## The looks every village has.
const FREE_LOOKS: Array[String] = ["coat:tompel", "coat:orange", "banners:festival", "curtains:door", "awnings:none"]

var cats: Array[Dictionary] = []
var salvage := 0
var cloth := 0
## Whether the story's opening has been told: it's told once, on the first walk into the village.
var intro_seen := false
## The buildings brought back from ruin, by name.
var restored: Array[String] = []
## What the smith has forged, by card id, and the piece of gear worn from a run's start ("" none).
var forged: Array[String] = []
var starting_piece := ""
## What's new and waiting to be told, each where it's told: {"at": a building's name, "elder" or
## "jogiboy", "title", "text"}. A "!" marks where, until he goes and hears it.
var tidings: Array[Dictionary] = []
## Salvage Jogiboy has dug up and is keeping for him, until he goes and gets it.
var jogiboy_found := 0
## The looks bought, by id, and the ones worn: his coat, the banners' colors, what hangs in the
## houses' doorways, and the awnings over them.
var looks: Array[String] = FREE_LOOKS.duplicate()
var coat := "tompel"
var banners := "festival"
var curtains := "door"
var awnings := "none"
## The forest's areas freed, the cutscenes already told (as "intro:<area>" or "outro:<area>"),
## and where the next run goes: an area's id, or "endless".
var liberated: Array[String] = []
var told: Array[String] = []
var next_run := "edge"
## What he has but leaves home, by card id: the cards never offer it.
var left_home: Array[String] = []
## The areas whose goal he's done, though their boss still stands: done stays done, and the next
## run there is for the boss.
var goals_done: Array[String] = []
## How many runs have gone by since each freed area was freed, by its id, while it grows back:
## nothing heals while he watches, and the forest takes it back over HEALS_IN runs, each run days
## gone by. An area grown back, or freed in a village kept before regrowth was, isn't listed.
var regrowing := {}
const HEALS_IN := 4
## A tonic from the healer's hut, brewed and waiting for the next run.
var tonic_ready := false
## The company's papers he's brought home, by the area each lay in, and those of them Granny
## Whiskers has read: she reads them at the weaver's hut, once she's home to. What's told once she
## has the five words, and once the sign they make has gone up.
var papers: Array[String] = []
var papers_read: Array[String] = []
## What the old cats say (Lore.SAYINGS), by title, in the order he's heard them: one at the end of
## each run, kept in the Elder's book.
var sayings: Array[String] = []
const FIVE_WORDS := "papers:five_words"
const SIGN_UP := "written:airstrip"
## The Chairman of the Free Float beaten in a grove, kept as soon as the run ends; and, once he's
## been brought home, his story told.
const CHAIRMAN_CAUGHT := "free_float:caught"
const CHAIRMAN := "free_float:chairman"
const SIGN_LATER := "written:later"
## The spirits' gift: offerings brought home from the groves, the cub's rank at the shrine (none
## until the Great Tiger gives it), the element it fights with, and the elements it has woken.
var offerings := 0
var cub_rank := 0
var cub_element := "ember"
var elements: Array[String] = ["ember"]


## Every card id for a thing he could have, in the order the smithy shows them: weapons, gear,
## support, then dodge mutations.
static func everything() -> Array[String]:
	var ids: Array[String] = []
	for weapon_name: String in Upgrades.WEAPONS:
		ids.append("weapon:" + weapon_name)
	for gear_id: String in Upgrades.GEAR:
		ids.append("gear:" + gear_id)
	for support_name: String in Upgrades.SUPPORT:
		ids.append("support:" + support_name)
	for mutation: String in Upgrades.MUTATIONS:
		ids.append("mutation:" + mutation)
	return ids


## The dodge mutations he's been taught, by card id: what the areas freed so far teach.
func learned() -> Array[String]:
	var ids: Array[String] = []
	for area_id in liberated:
		for mutation in Areas.teaches(area_id):
			if (LEARN + mutation) in told:
				ids.append("mutation:" + mutation)
	return ids


## Each dodge mutation is learned from the cat who teaches it, at their door, when he goes and
## hears it: kept as LEARN and its id. A lesson is a tiding of its own, one a mutation, so each is
## heard, explained and unlocked by itself, never all at once on the walk home.
const LEARN := "learn:"
## Where each teacher is found: their own door, or the Elder's side for one with no door.
const TEACHES_AT := {
	"elder": "elder", "Granny Whiskers": "hut_0", "Patch": "longhouse", "Saffron": "watchtower",
	"Coffee": "market", "Auntie Clove": "healer", "Skipper": "elder",
}


## An area's lessons, set waiting where its teacher is: each mutation with the teacher's own words
## for it, and what it does.
func set_lessons(area_id: String) -> void:
	var teaches: Dictionary = Areas.named(area_id).get("teaches", {})
	var mutations: Array = teaches.get("mutations", [])
	if mutations.is_empty():
		return
	var said: Array = (teaches.get("lines", []) as Array).map(func(line: Variant) -> String: return line.text if line is Dictionary else str(line))
	var who: String = teaches.by
	var teacher := "The Elder" if who == "elder" else who
	# Their lines shared out, in order: more lines than mutations, and the first gets the extra.
	var extra := maxi(said.size() - mutations.size(), 0)
	for index in mutations.size():
		var mutation: String = mutations[index]
		if (LEARN + mutation) in told:
			continue
		var from := 0 if index == 0 else index + extra
		var to := (extra + 1) if index == 0 else from + 1
		var words := " ".join(said.slice(from, mini(to, said.size())))
		tell(TEACHES_AT.get(who, "elder"), "%s teaches: %s" % [teacher, (Upgrades.MUTATIONS[mutation].name as String).to_lower()],
			"\"%s\" %s. It's a dodge mutation: on your cards from now on." % [words, Upgrades.MUTATIONS[mutation].explain], LEARN + mutation)


## Who's home, as the village shows them: the rescued, and until the village's edge is freed and
## she goes off to find the others, Granny Whiskers, who's in the story from its first page.
func at_home() -> Array:
	var home: Array = cats.duplicate()
	if not "edge" in liberated or not ("teach:edge" in told or "deep" in liberated):
		if not home.any(func(each: Dictionary) -> bool: return each.get("name", "") == "Granny Whiskers"):
			home.append({"name": "Granny Whiskers", "coat": "gray"})
	return home


## What the story has handed him: Uncle Anvil's hammer, once the village's edge is free.
func given() -> Array[String]:
	var ids: Array[String] = []
	for area_id in liberated:
		for id: String in Areas.named(area_id).get("gives", []):
			ids.append(id)
	return ids


## Whether he has a thing at all: it starts with him, it's forged, it's been taught, or given.
func has(id: String) -> bool:
	return id in STARTING or id in forged or id in learned() or id in given()


## Whether a run's cards can offer it: he has it, and hasn't left it home.
func packed(id: String) -> bool:
	return has(id) and not id in left_home


## Packs a thing he has, or leaves it home. A piece of gear goes round three ways: packed, then worn from the start, then left home. Nothing is left
## home that would leave fewer of its kind packed than keep_packed() (gear worn from the start goes
## back to the pack instead). Returns false if it can't change.
func repack(id: String) -> bool:
	if not has(id):
		return false
	if id in left_home:
		left_home.erase(id)
	elif id.begins_with("gear:") and starting_piece != id:
		starting_piece = id
	elif not cant_leave_home(id).is_empty():
		if starting_piece != id:
			return false
		starting_piece = ""
	else:
		if starting_piece == id:
			starting_piece = ""
		left_home.append(id)
	return true


## The weapons packed, by name ("golok", not "weapon:golok"): what a run's first hand is dealt from.
func packed_weapons() -> Array[String]:
	var names: Array[String] = []
	for id in everything():
		if id.begins_with("weapon:") and packed(id):
			names.append(id.trim_prefix("weapon:"))
	return names


## Tells of something new, where it's told; the same news isn't told twice over. What it teaches,
## if anything, is taught once it's heard.
func tell(at: String, title: String, text: String, teaches := "") -> void:
	for tiding in tidings:
		if tiding.at == at and tiding.title == title:
			return
	var tiding := {"at": at, "title": title, "text": text}
	if not teaches.is_empty():
		tiding.teaches = teaches
	tidings.append(tiding)


## Where in the village there's something new for him, standing where he'd hear it: the door of
## each building with news (one standing, or the board), and the Elder where he is. Not Jogiboy,
## who's at his heel anyway.
func tiding_spots(map: VillageMap) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for building in map.buildings:
		if has_tidings(building.name) and (building.restored or building.name == "board"):
			spots.append(VillageMap.door_step(building.footprint))
	if has_tidings("elder"):
		spots.append(map.elder.body.position)
	return spots


## The nearest of them to a point, or nowhere (INF).
func nearest_tiding(map: VillageMap, to: Vector2) -> Vector2:
	var nearest := Vector2.INF
	for spot in tiding_spots(map):
		if not nearest.is_finite() or spot.distance_to(to) < nearest.distance_to(to):
			nearest = spot
	return nearest


## Who has the news at the nearest of them, as Jogiboy would say it: {name, plural, person}, a
## person by name, or a place ("the board"). Empty with nothing new anywhere.
func nearest_teller(map: VillageMap, to: Vector2) -> Dictionary:
	var nearest := nearest_tiding(map, to)
	if not nearest.is_finite():
		return {}
	if has_tidings("elder") and map.elder.body.position.distance_to(nearest) < 0.01:
		return TELLERS.elder
	for building in map.buildings:
		if VillageMap.door_step(building.footprint).distance_to(nearest) < 0.01:
			return TELLERS.get(building.name, {"name": "the hut", "person": false})
	return {}


## Who has the news there, as Jogiboy puts it.
const TELLERS := {
	"elder": {"name": "the Elder", "person": true},
	"smithy": {"name": "Uncle Anvil", "person": true},
	"hut_0": {"name": "Granny Whiskers", "person": true},
	"watchtower": {"name": "Saffron", "person": true},
	"market": {"name": "Coffee and Cream", "person": true, "plural": true},
	"healer": {"name": "Auntie Clove", "person": true},
	"shrine": {"name": "the Great Tiger", "person": true},
	"longhouse": {"name": "the longhouse", "person": false},
	"board": {"name": "the board", "person": false},
	"home": {"name": "your house", "person": false},
}


## Whether there's something new waiting to be heard there.
func has_tidings(at: String) -> bool:
	return (at == "jogiboy" and jogiboy_found > 0) or tidings.any(func(tiding: Dictionary) -> bool: return tiding.at == at)


## Hears what's waiting there, and it's no longer waiting: Jogiboy hands over what he's found.
## Returns each as {title, text}.
func hear(at: String) -> Array[Dictionary]:
	var heard: Array[Dictionary] = []
	if at == "jogiboy" and jogiboy_found > 0:
		heard.append({"title": "Jogiboy", "text": "\"Dug these up while you were out: %d salvage. Yours.\" He drops them at your paws." % jogiboy_found})
		salvage += jogiboy_found
		jogiboy_found = 0
	for tiding in tidings.duplicate():
		if tiding.at == at:
			heard.append({"title": tiding.title, "text": tiding.text})
			tidings.erase(tiding)
			if tiding.get("teaches", "") != "" and not tiding.teaches in told:
				told.append(tiding.teaches)
	return heard


## Why a thing can't be left home ("" if it can): too few of its kind packed.
func cant_leave_home(id: String) -> String:
	var kind := id.get_slice(":", 0)
	var packed_count := everything().filter(func(each: String) -> bool: return each.begins_with(kind + ":") and packed(each)).size()
	if packed_count <= keep_packed(kind):
		return "keep at least %d packed" % keep_packed(kind)
	return ""


## How many of a kind must stay packed: three for every place a run has for one, his mouth and tail for
## weapons, its seven slots for gear, one drone and one thing set down, and one mutation.
static func keep_packed(kind: String) -> int:
	return places(kind) * KEEP_PACKED_PER_PLACE


## How many of a kind a run can have on him at once.
static func places(kind: String) -> int:
	match kind:
		"weapon": return Cat.HOLDS
		"gear": return Upgrades.SLOTS.size()
		"support":
			var slots: Array = []
			for slot: String in Support.SLOTS.values():
				if not slot in slots:
					slots.append(slot)
			return slots.size()
	return Cat.MOST_MUTATIONS


## Every card id a run's cards must never offer: what he doesn't have, and what he's left home.
func locked_for_run() -> Array[String]:
	var ids: Array[String] = []
	for id in everything():
		if not packed(id):
			ids.append(id)
	return ids


## Whether an area can be chosen: the first always, then each once the one before it is free.
func found(area_id: String) -> bool:
	var index := Areas.ids().find(area_id)
	return index == 0 or (index > 0 and Areas.ids()[index - 1] in liberated)


## Whether there's peace with the forest's spirits: the siege is over, and Endless is cleansing.
func truce() -> bool:
	return "siege" in liberated


## The first area not yet freed, or Endless once they all are. The siege is never somewhere to
## go: it comes to the village.
func next_area() -> String:
	for id in Areas.ids():
		if not id in liberated and not Areas.named(id).get("in_the_village", false):
			return id
	return "endless"


## Whether the spirits are coming for the village: the last area is free, and there's no peace
## with them yet. They come as he walks home.
func siege_due() -> bool:
	return "airstrip" in liberated and not truce()


## An area freed for the first time: it's marked free, and brings the village what freeing it
## brings, its cats and its salvage. Returns false if it was free already.
## How far a place has grown back, from 0 (as the company left it) to 1 (whole): none of it while
## the company holds it.
func healed(area_id: String) -> float:
	if not area_id in liberated:
		return 0.0
	return clampf(float(regrowing.get(area_id, HEALS_IN)) / HEALS_IN, 0.0, 1.0)


## A run's days go by: every freed place grows back a little more, and one grown back is let be.
func time_passes() -> void:
	for id: String in regrowing.keys():
		regrowing[id] = int(regrowing[id]) + 1
		if regrowing[id] >= HEALS_IN:
			regrowing.erase(id)


func liberate(area_id: String) -> bool:
	if area_id in liberated:
		return false
	liberated.append(area_id)
	regrowing[area_id] = 0
	goals_done.erase(area_id)
	var area := Areas.named(area_id)
	salvage += area.bonus
	for freed: Dictionary in area.frees:
		cats.append(freed)
	if next_run == area_id:
		next_run = next_area()
	return true


## What a run brought home: its rescued cats join, its salvage goes on the pile, and the cats
## housed in the village weave while he's away.
func bring_home(arena: Arena) -> void:
	take_earnings(earnings_of(arena))


## What a run earned, as it's shared with every village in the crew: the cats rescued, the salvage
## picked up, and how long a grove was cleansed for.
static func earnings_of(arena: Arena) -> Dictionary:
	return {"rescued": arena.rescued.duplicate(true), "salvage": arena.salvage, "grove": arena.grove, "time": arena.time,
		"cleansed": arena.cleansed, "crew_came": arena.crew_came, "paper": arena.area.get("id", "") if arena.paper_found else "",
		"chairman": arena.chairman_beaten}


## A run's earnings, brought home: the rescued move in, the salvage is stored, the weavers weave,
## and a grove's offerings go to the shrine.
func take_earnings(earnings: Dictionary) -> void:
	# Each cat comes home once, under a name of their own: one already home isn't housed twice,
	# however many times the same cage was opened on the way to freeing a place.
	for rescued: Dictionary in earnings.get("rescued", []):
		if not cats.any(func(each: Dictionary) -> bool: return each.get("name", "") == rescued.get("name", "")):
			cats.append(rescued)
	salvage += earnings.get("salvage", 0)
	cloth += weavers()
	var paper: String = earnings.get("paper", "")
	if not paper.is_empty() and not paper in papers:
		papers.append(paper)
	if earnings.get("grove", false):
		offerings += offerings_from(earnings.get("time", 0.0))
	if earnings.get("cleansed", false):
		# A grove given back: offerings for it, and the Great Tiger has a word on how the forest's
		# edge is holding.
		offerings += CLEANSED_OFFERINGS
		groves_cleansed += 1
		tell("shrine", "The Great Tiger", "\"%s\"" % (FRONT_LINES[mini(groves_cleansed, FRONT_LINES.size()) - 1] as String).replace("%d", str(groves_cleansed)))
	# The Chairman beaten, by him or by a crew he was in: his story waits for the walk home.
	if earnings.get("chairman", false) and not CHAIRMAN_CAUGHT in told:
		told.append(CHAIRMAN_CAUGHT)
	if earnings.get("crew_came", false) and not CREW_SMELLED in told:
		tell("jogiboy", "Jogiboy", "He sniffs at you for a long time. \"I know that smell. That's where I used to live, with the palm trees.\" He doesn't say anything else for a while.", CREW_SMELLED)


## Home, Granny Whiskers reads whatever papers have come in since she last did, each waiting to be
## heard at her door; and with the last of the five words, she has something to say with them:
## at the airstrip's ending (SIGN_UP, once it's told that way), or on a later walk home (SIGN_LATER).
## Nothing's read until she's home to read it.
func read_papers() -> void:
	if not is_restored("hut_0"):
		return
	for id in papers:
		if not id in papers_read:
			papers_read.append(id)
			var paper: Dictionary = Areas.named(id).paper
			tell("hut_0", paper.name, paper.reads)
	if can_write() and not FIVE_WORDS in told and not tidings.any(func(tiding: Dictionary) -> bool: return tiding.get("teaches", "") == FIVE_WORDS):
		tell("hut_0", "Five words", Areas.FIVE_WORDS, FIVE_WORDS)


## The saying this run's end is told: the next he hasn't heard, in their order; once he's heard
## them all, they come round again from the first. Heard, it's kept.
func hear_saying() -> Dictionary:
	for saying in Lore.SAYINGS:
		if not saying.title in sayings:
			sayings.append(saying.title)
			return saying
	_sayings_round = (_sayings_round + 1) % Lore.SAYINGS.size()
	return Lore.SAYINGS[_sayings_round]


var _sayings_round := -1


## Whether the cats can write to the giants yet: Granny Whiskers has read all five papers that
## give her the words.
func can_write() -> bool:
	return Areas.WRITING.all(func(id: String) -> bool: return id in papers_read)


## What a cleansed grove gives besides, in offerings; how many groves have been given back; and
## what the Great Tiger says at the shrine as each one is, the last said again from then on.
const CLEANSED_OFFERINGS := 3
var groves_cleansed := 0
const FRONT_LINES: Array[String] = [
	"The grove you cleansed is quiet. Its Keepers remember themselves now. They're watching its edge.",
	"Two groves quiet. The rats have gone further south, where the peat is still dry.",
	"Three. The east holds. Green Promise's men stand at its edge now, and don't come in.",
	"%d groves quiet. The Keepers hold every edge you've given back.",
]
## Told once, the first time Green Promise's crew came: what Jogiboy smells on him.
const CREW_SMELLED := "told:crew"


## The offerings a grove gives for lasting so long in it.
static func offerings_from(seconds: float) -> int:
	return floori(seconds / OFFERING_EVERY)


## Whether the Great Tiger has given the cub.
func gifted() -> bool:
	return cub_rank > 0


## Given at the shrine: the cub, bound into a charm. Once.
func give_cub() -> bool:
	if not truce() or gifted():
		return false
	cub_rank = 1
	return true


## What the cub's next rank costs, or -1 at the top.
func next_rank_cost() -> int:
	return RANK_COSTS[cub_rank - 1] if gifted() and cub_rank - 1 < RANK_COSTS.size() else -1


## A rank for the cub, for offerings.
func rank_cub() -> bool:
	var cost := next_rank_cost()
	if cost < 0 or offerings < cost:
		return false
	offerings -= cost
	cub_rank += 1
	return true


## The cub takes an element: one woken before, free; a new one, woken for its offerings.
func take_element(element: String) -> bool:
	if not gifted() or not ELEMENT_COSTS.has(element):
		return false
	if not element in elements:
		if offerings < ELEMENT_COSTS[element]:
			return false
		offerings -= ELEMENT_COSTS[element]
		elements.append(element)
	cub_element = element
	return true


## The cats housed in restored huts, who weave: two to a hut, no more than there are cats.
func weavers() -> int:
	var huts := restored.filter(func(name: String) -> bool: return name.begins_with("hut_")).size()
	return mini(cats.size(), huts * CATS_PER_HUT)


func is_restored(building: String) -> bool:
	return building in restored


## What brings a building back, in words, for a ruin's prompt.
static func restored_when(building: String) -> String:
	var by: Variant = RESTORED_BY[building]
	if by is int:
		return "%d cats rescued will build it" % by
	if by == "rescue":
		return "the first cat you rescue will fix it up"
	return "freeing %s brings it back" % (Areas.named(by).name as String).to_lower()


## Restores whatever the story so far has brought back, and returns what's newly restored, in the
## order the buildings stand.
func catch_up() -> Array[String]:
	var fresh: Array[String] = []
	for building in VillageMap.building_names():
		if is_restored(building):
			continue
		var by: Variant = RESTORED_BY[building]
		if (by is int and cats.size() >= by) or (by is String and ((by == "rescue" and not cats.is_empty()) or by in liberated)):
			restored.append(building)
			fresh.append(building)
	return fresh


## What's told as he walks home to buildings just restored.
func restored_lines(buildings: Array[String]) -> Array[String]:
	var lines: Array[String] = []
	for building in buildings:
		for line: String in RESTORED_LINES[building]:
			lines.append(line % (cats[0].name if not cats.is_empty() else "A neighbor") if line.contains("%s") else line)
	return lines


## Forges an item into the cards, spending its salvage. The smithy has to be restored first.
func forge(id: String) -> bool:
	if not is_restored("smithy") or id in forged or not FORGE.has(id) or salvage < FORGE[id]:
		return false
	salvage -= FORGE[id]
	forged.append(id)
	return true


## Every card id a run may offer from: what's packed.
func pool() -> Array[String]:
	var ids: Array[String] = []
	for id in everything():
		if packed(id):
			ids.append(id)
	return ids


## A trade at the market, for cloth or for salvage, at its price. Returns false if the market isn't
## back yet, or there isn't enough to give.
func trade(for_what: String) -> bool:
	if not is_restored("market") or not TRADES.has(for_what):
		return false
	var price: Dictionary = TRADES[for_what]
	var give := "salvage" if for_what == "cloth" else "cloth"
	if get(give) < price[give]:
		return false
	set(give, get(give) - price[give])
	set(for_what, get(for_what) + price[for_what])
	return true


## A tonic brewed at the healer's hut, for the next run. One at a time.
func brew_tonic() -> bool:
	if not is_restored("healer") or tonic_ready or salvage < TONIC_COST:
		return false
	salvage -= TONIC_COST
	tonic_ready = true
	return true


## Wears a forged piece of gear from a run's start, or none (""): packed, if it was left home.
func wear_from_start(id: String) -> bool:
	if not id.is_empty() and (not id.begins_with("gear:") or not id in forged):
		return false
	starting_piece = id
	left_home.erase(id)
	return true


## Buys a look for cloth, once; the weaver's hut has to be restored first.
func buy_look(id: String) -> bool:
	if id in looks:
		return true
	if not is_restored("hut_0") or not LOOKS.has(id) or cloth < LOOKS[id].cloth:
		return false
	cloth -= LOOKS[id].cloth
	looks.append(id)
	return true


## Wears a look he owns: a coat, the banners' colors, the door curtains or the awnings.
func wear_look(id: String) -> bool:
	if not id in looks:
		return false
	var on := id.get_slice(":", 0)
	if not WORN_FROM_THE_START.has(on):
		return false
	set(on, id.get_slice(":", 1))
	return true


## Whether a look is the one worn now.
func wearing(id: String) -> bool:
	var on := id.get_slice(":", 0)
	return WORN_FROM_THE_START.has(on) and get(on) == id.get_slice(":", 1)


## Back to the start: nobody rescued, nothing on the pile, every building in ruins.
func clear() -> void:
	cats.clear()
	salvage = 0
	cloth = 0
	intro_seen = false
	restored.clear()
	forged.clear()
	starting_piece = ""
	tidings.clear()
	jogiboy_found = 0
	looks.assign(FREE_LOOKS)
	for on: String in WORN_FROM_THE_START:
		set(on, WORN_FROM_THE_START[on])
	liberated.clear()
	told.clear()
	next_run = "edge"
	left_home.clear()
	goals_done.clear()
	regrowing.clear()
	tonic_ready = false
	offerings = 0
	groves_cleansed = 0
	cub_rank = 0
	cub_element = "ember"
	elements.assign(["ember"])


func save(path := PATH) -> bool:
	var file := ConfigFile.new()
	file.set_value("village", "cats", cats)
	file.set_value("village", "salvage", salvage)
	file.set_value("village", "cloth", cloth)
	file.set_value("village", "intro_seen", intro_seen)
	file.set_value("village", "restored", restored)
	file.set_value("village", "forged", forged)
	file.set_value("village", "starting_piece", starting_piece)
	file.set_value("village", "tidings", tidings)
	file.set_value("village", "jogiboy_found", jogiboy_found)
	file.set_value("village", "looks", looks)
	file.set_value("village", "coat", coat)
	file.set_value("village", "banners", banners)
	file.set_value("village", "curtains", curtains)
	file.set_value("village", "awnings", awnings)
	file.set_value("village", "liberated", liberated)
	file.set_value("village", "told", told)
	file.set_value("village", "next_run", next_run)
	file.set_value("village", "left_home", left_home)
	file.set_value("village", "goals_done", goals_done)
	file.set_value("village", "regrowing", regrowing)
	file.set_value("village", "tonic_ready", tonic_ready)
	file.set_value("village", "sayings", sayings)
	file.set_value("village", "papers", papers)
	file.set_value("village", "papers_read", papers_read)
	file.set_value("village", "offerings", offerings)
	file.set_value("village", "groves_cleansed", groves_cleansed)
	file.set_value("village", "cub_rank", cub_rank)
	file.set_value("village", "cub_element", cub_element)
	file.set_value("village", "elements", elements)
	return file.save(path) == OK


func load_from(path := PATH) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	var saved_cats: Variant = file.get_value("village", "cats", [])
	if saved_cats is Array:
		cats.clear()
		for each: Variant in saved_cats:
			if each is Dictionary and each.has("name") and each.has("coat"):
				each.name = RENAMED.get(each.name, each.name)
				cats.append(each)
	salvage = _count(file, "salvage")
	cloth = _count(file, "cloth")
	intro_seen = file.get_value("village", "intro_seen", false) == true
	_names(file, "restored", restored, VillageMap.building_names())
	_names(file, "forged", forged, FORGE.keys())
	_names(file, "looks", looks, LOOKS.keys())
	# A village kept before Tompel had his own coat wore orange because it had nothing else.
	var had_his_coat := "coat:tompel" in looks
	for kept: String in FREE_LOOKS:
		if not kept in looks:
			looks.append(kept)
	var piece: Variant = file.get_value("village", "starting_piece", "")
	starting_piece = piece if piece is String and piece in forged else ""
	var saved_coat: Variant = file.get_value("village", "coat", "tompel")
	coat = saved_coat if saved_coat is String and "coat:" + saved_coat in looks else "tompel"
	if coat == "orange" and not had_his_coat:
		coat = "tompel"
	_names(file, "liberated", liberated, Areas.ids())
	_names(file, "told", told, known_told())
	_names(file, "sayings", sayings, Lore.SAYINGS.map(func(saying: Dictionary) -> String: return saying.title))
	_names(file, "papers", papers, Areas.ids())
	_names(file, "papers_read", papers_read, papers)
	var saved_next: Variant = file.get_value("village", "next_run", "edge")
	next_run = saved_next if saved_next is String and (saved_next == "endless" or (saved_next in Areas.ids() and not Areas.named(saved_next).get("in_the_village", false))) else next_area()
	tonic_ready = file.get_value("village", "tonic_ready", false) == true
	_names(file, "goals_done", goals_done, Areas.ids())
	for id in liberated:
		goals_done.erase(id)
	regrowing.clear()
	var saved_regrowing: Variant = file.get_value("village", "regrowing", {})
	if saved_regrowing is Dictionary:
		for id: Variant in saved_regrowing:
			var runs: Variant = saved_regrowing[id]
			if id is String and id in liberated and (runs is int or runs is float) and runs >= 0 and runs < HEALS_IN:
				regrowing[id] = int(runs)
	_names(file, "left_home", left_home, everything())
	left_home.erase(starting_piece)
	jogiboy_found = _count(file, "jogiboy_found")
	tidings.clear()
	var saved_tidings: Variant = file.get_value("village", "tidings", [])
	if saved_tidings is Array:
		for each: Variant in saved_tidings:
			if each is Dictionary and each.get("at") is String and each.get("title") is String and each.get("text") is String:
				var tiding: Dictionary = {"at": each.at, "title": each.title, "text": each.text}
				if each.get("teaches") is String and each.teaches in known_told():
					tiding.teaches = each.teaches
				tidings.append(tiding)
	# A village from before lessons were heard one by one: what its freed areas taught on the walk
	# home, he knows.
	for id in liberated:
		if ("teach:" + id) in told:
			for mutation in Areas.teaches(id):
				if not (LEARN + mutation) in told and not tidings.any(func(tiding: Dictionary) -> bool: return tiding.get("teaches", "") == LEARN + mutation):
					told.append(LEARN + mutation)
	# And one that housed the same cat twice keeps one of each.
	var housed := {}
	cats = cats.filter(func(each: Dictionary) -> bool:
		var fresh := not housed.has(each.get("name", ""))
		housed[each.get("name", "")] = true
		return fresh)
	offerings = _count(file, "offerings")
	groves_cleansed = _count(file, "groves_cleansed")
	cub_rank = mini(_count(file, "cub_rank"), Companion.MOST_RANK) if truce() else 0
	_names(file, "elements", elements, ELEMENT_COSTS.keys())
	if not "ember" in elements:
		elements.insert(0, "ember")
	var saved_element: Variant = file.get_value("village", "cub_element", "ember")
	cub_element = saved_element if saved_element is String and saved_element in elements else "ember"
	for on: String in ["banners", "curtains", "awnings"]:
		var saved: Variant = file.get_value("village", on, WORN_FROM_THE_START[on])
		set(on, saved if saved is String and on + ":" + saved in looks else WORN_FROM_THE_START[on])


## A count from the file, never below none.
static func _count(file: ConfigFile, key: String) -> int:
	var saved: Variant = file.get_value("village", key, 0)
	return maxi(saved, 0) if saved is int else 0


## Everything the village can keep as told, so a file only brings back what's there to tell: each
## area's scenes and lessons, each kind of grove's first line, and the story's one-off moments.
## Something told that isn't here is dropped on loading, and told again.
static func known_told() -> Array[String]:
	var known: Array[String] = []
	for id in Areas.ids():
		known.append_array(["intro:" + id, "outro:" + id, "send_off:" + id, "teach:" + id])
		for mutation in Areas.teaches(id):
			known.append(LEARN + mutation)
	for grove: Dictionary in Areas.GROVES:
		known.append("grove:" + grove.id)
	known.append_array([PACK_TAUGHT, FIVE_WORDS, SIGN_UP, SIGN_LATER, CHAIRMAN_CAUGHT, CHAIRMAN, CREW_SMELLED])
	return known


## A list of names from the file, keeping only the ones there are.
static func _names(file: ConfigFile, key: String, into: Array[String], known: Array) -> void:
	var saved: Variant = file.get_value("village", key, [])
	if not saved is Array:
		return
	into.clear()
	for name: Variant in saved:
		if name is String and name in known and not name in into:
			into.append(name)
