class_name Overlay
extends Node2D
## The interface over the world: his health, level, dodge and aim at a glance; the cards he's
## holding; the choice a run starts with; the pause menu; and with F3, what the machine is doing.

const CARD_FRAMES: Array[Color] = [Palette.OFF_WHITE, Palette.LEAF_LIGHT, Palette.CLOTH_LIGHT, Palette.BRASS_LIGHT]
const CARD_SIZE := Vector2(150, 70)
## Held in a fight, a card is only this tall: its ribbon, its picture, its name and its first line.
## The fight goes on under the cards, so they keep to the bottom of the screen and leave the horde
## coming from below in sight; holding Tab stands them up in full.
const CARD_HELD_HEIGHT := 40.0
## What each boss is called on its health bar.
const BOSS_NAMES := {
	"feller_buncher": "Feller buncher", "log_loader": "Log loader", "logging_truck": "Logging truck",
	"bulldozer": "Bulldozer", "helicopter": "Helicopter", "rat_baron": "The Rat Baron", "handler": "The Handler",
	"tiger": "The Great Tiger", "chairman": "The Chairman",
}
## How many of a shop's rows show at once, and how many lines its chosen thing's story gets.
const SHOP_ROWS_SHOWN := 13
const STORY_LINES := 5
## The smithy's and the pack's pages show the chosen thing's picture beside the list, this wide.
const PREVIEW_WIDTH := 150.0
const BOOK_LINES := 8
## How wide a speech bubble's lines run, and what each speaker is called over their words.
const BUBBLE_WIDTH := 170.0
## How near the top of the screen a bubble may go: under a boss's bar while there is one.
var _bubble_top := 4.0
## How wide a human's scribbles run in a bubble.
const SCRIBBLE_WIDTH := 64
const SPEAKER_NAMES := {"elder": "The Elder", "jogiboy": "Jogiboy", "tompel": "Tompel", "great_tiger": "The Great Tiger", "chairman": "The Chairman"}
## Jogiboy, as everyone called him.
const JOGI := "Jogiboy"
const AIM_NAMES := {"nearest": "Nearest", "toughest": "Toughest", "crowd": "Crowd"}

var arena: Arena
var cat: Cat
var show_numbers := false
## The damage each hit of his does, rising off what it hit, from the settings; and those showing,
## as {at (pixels in the world), value, tier, age}. Hits on the same thing a moment apart add up
## into one number, and only so many show at once, so a crowd never buries the screen.
var damage_numbers := true
## A report open over the menu: "damage" (what each thing he fights with has done this run) or
## "history" (the runs before), with the runs and the one chosen.
var report := ""
var history: Array[Dictionary] = []
var history_choice := 0
## What each source of damage is called, past the weapons, which go by their own names.
const SOURCE_NAMES := {
	"slash": "Rolling slash", "ankles": "Ankle cutter", "pounce": "Pounce", "riposte": "Riposte",
	"cub": "The cub", "fire": "Burning", "poison": "Poison", "bleed": "Bleeding", "nail": "Nail gun", "caltrop": "Caltrops",
	"spikes": "Bamboo spikes", "string": "Fighting kite", "sting": "Bee swarm", "snare": "Snare",
	"alarm_drum": "Alarm drum", "mines": "Mines", "petasan": "Firecrackers", "blade": "Blade", "round": "Rounds",
}
var _hits: Array[Dictionary] = []
const HIT_NUMBER_TIME := 0.7
const HIT_NUMBER_RISE := 14.0
const MOST_HIT_NUMBERS := 40
const HIT_MERGE_PIXELS := 8.0
const HIT_MERGE_TIME := 0.25
## A hit's color by how many steps up it landed: plain white, x2 yellow, x3 orange, x4 and up red.
const TIER_COLORS: Array[Color] = [Palette.OFF_WHITE, Palette.BRASS_LIGHT, Palette.HI_VIS, Palette.SCARF_RED]
## Toggled with I: what he's carrying and his stats, set out until it's toggled away.
var show_kit := false
## Waiting for the player to choose a weapon to start with, and the forged weapon offered beside
## the nunchaku and the handgun once the longhouse is restored ("" if none).
var choosing := false
## Playing together on one screen: the allies, as main keeps them ({cat, weapon, coat, reading}),
## whether another gamepad can join now, and whether he's chosen and waits on them.
var allies: Array[Dictionary] = []
var joining := false
## Playing online, how it's going: who's here, or what went wrong. Shown wherever he is.
var online_status := ""
## Tab held: the cards' stats are explained. X held: picking banishes.
var reading := false
var banishing := false
## The pause menu's lines while it's open (empty when it isn't), and which is chosen.
var menu: Array[String] = []
var menu_choice := 0
## The settings page's rows while it's open (empty when it isn't), and which is chosen.
var setting_rows: Array[Dictionary] = []
var setting_choice := 0
## The keys and buttons page, over the settings: each action's key and button, the row and column
## chosen, what was last said about a binding, and the action waiting on a key or button, if one is.
var control_rows: Array[Dictionary] = []
var control_choice := 0
var control_column := 0
var control_note := ""
var listening := ""
## The join page's letters, for typing a code on a gamepad, and the one chosen (none on a keyboard).
var letter_grid: Array[Array] = []
var letter_choice := Vector2i(-1, -1)
## Which page the menu is ("title", "pause" or "summary"), the last run's numbers, and which of
## them beat the best.
var page := ""
var summary := {}
var beaten: Array[String] = []
var step_milliseconds := 0.0
## Where he is ("run", or "village" for the village and the walk into it), the village when
## he's there, and the line of the story's opening being written out, if one is.
var place := "run"
var village_map: VillageMap
var intro := ""
## A cutscene playing: its keys show along the bottom, so skipping it is never a secret. And who's
## saying the line on now ("" for the story told over it): their words go in a bubble over them.
var cutscene := false
var speaker := ""
var mood := "neutral"
## The line being written out, whole.
var intro_whole := ""
## What's new since he last walked in, as {title, text}, while it's set out.
var news: Array[Dictionary] = []
## In the village: what's kept there (for its counts), what Enter does at the door he's at, a
## line the village has just said, and a shop's page while one is open.
var village_record: Village
## How health shows, from the settings: "both", "bar" or "number".
var health_shown := "both"
## When his health row last flashed for a hit, in milliseconds, and the hits he'd taken by then.
var _hurt_at := -1000
var _hits_seen := -1
## How long the health row flashes for a hit, and below what share of his health the heart
## beats, in warning.
const HURT_FLASH_MS := 200
const LOW_HEALTH := 0.3
var door := ""
var message := ""
## What Jogiboy's saying, over him for a moment: his bark, or a word about the news; how long it's
## still up.
var _jogi_line := ""
var _jogi_line_for := 0.0
const BARK_SHOWS := 0.9
const JOGI_SAYS_FOR := 2.6
var shop_page := ""
var shop_title := ""
var shop_rows: Array[Dictionary] = []
var shop_choice := 0
## A shop's tabs, if it has them (the smithy does), and the one showing; and where the next run
## goes, pinned on the map.
var shop_tabs: Array[String] = []
## Why the last thing chosen in a shop couldn't be done, if it couldn't ("" if it could).
var shop_note := ""
var shop_tab := 0
var next_run := ""
## A liberation run: its area's name ("" in Endless), and its goal's progress, done of all.
var area_name := ""
var goal := Vector2.ZERO
## Where the path out leads, for the hint by the gate.
var leads_to := "the clearing"


func _process(delta: float) -> void:
	for hit in _hits:
		hit.age += delta
	_hits = _hits.filter(func(hit: Dictionary) -> bool: return hit.age < HIT_NUMBER_TIME)
	queue_redraw()


## The hits of a step, for their numbers: only what he and his crew dealt, and only with the
## numbers on.
## Past this many numbers up, only the hits worth noticing add another.
const CROWDED_NUMBERS := 12


func take_hits(events: Array[Dictionary]) -> void:
	if not damage_numbers:
		return
	for event in events:
		var damage: float = event.get("damage", 0.0)
		if damage <= 0.0 or not event.get("ours", false):
			continue
		var at := World.to_screen(event.position, event.height)
		var tier: int = event.get("tier", 0)
		# With numbers enough up already, an ordinary hit on one of the horde adds none: in a crush
		# they'd pile over him and hide him. A critical hit, or one on a giant or a machine, still shows.
		if _hits.size() >= CROWDED_NUMBERS and tier == 0 and not event.get("giant", false):
			continue
		var merged := false
		for hit in _hits:
			if hit.age < HIT_MERGE_TIME and hit.at.distance_to(at) <= HIT_MERGE_PIXELS:
				hit.value += damage
				hit.tier = maxi(hit.tier, tier)
				merged = true
				break
		if not merged:
			_hits.append({"at": at, "value": damage, "tier": tier, "age": 0.0})
			if _hits.size() > MOST_HIT_NUMBERS:
				_hits.pop_front()


## Each number rising off what it hit, outlined, in its tier's color; blinking out at the end.
func _draw_hits() -> void:
	var to_screen := get_viewport().get_canvas_transform()
	for hit in _hits:
		if hit.age > HIT_NUMBER_TIME - 0.15 and int(hit.age / 0.05) % 2 == 1:
			continue
		var value: float = hit.value
		var text := ("%.1f" % value) if value < 9.95 and absf(value - roundf(value)) > 0.05 else str(roundi(value))
		var color: Color = TIER_COLORS[mini(hit.tier, TIER_COLORS.size() - 1)]
		var over: Vector2 = to_screen * (hit.at - Vector2(0, 10.0 + HIT_NUMBER_RISE * hit.age / HIT_NUMBER_TIME))
		var at := (over - Vector2(PixelFont.width(text) / 2.0, 0)).floor()
		for step: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			PixelFont.draw(self, at + step, text, Palette.OUTLINE)
		PixelFont.draw(self, at, text, color)


## How long the fight, the ground and this interface each took to set out last frame, in
## milliseconds, for the numbers on screen.
var fight_milliseconds := 0.0
var ground_milliseconds := 0.0
var interface_milliseconds := 0.0


func _draw() -> void:
	var started := Time.get_ticks_usec()
	_draw_interface()
	interface_milliseconds = (Time.get_ticks_usec() - started) / 1000.0


func _draw_interface() -> void:
	_draw_online_status()
	# What's kept and sent, and the terms: a page of its own, over wherever the settings were.
	if page == "privacy" and not shop_rows.is_empty():
		_dither()
		_draw_shop()
		return
	if page in ["title", "together", "join", "waiting"]:
		_draw_title()
		if not report.is_empty():
			_draw_report()
		elif not setting_rows.is_empty():
			_draw_settings()
		return
	if place == "village":
		_draw_village()
		if page == "news" and not news.is_empty():
			_dither()
			_draw_news()
			return
		if not shop_rows.is_empty():
			_dither()
			if shop_page == "board":
				_draw_map()
			else:
				_draw_shop()
			return
		if not menu.is_empty():
			_dither()
			if not report.is_empty():
				_draw_report()
			elif not setting_rows.is_empty():
				_draw_settings()
			else:
				_draw_menu()
		return
	if not menu.is_empty():
		_dither()
	if cat == null:
		return
	if cutscene:
		# A story told over the run: the world held still, only the lines and their keys.
		_draw_cutscene()
		return
	_draw_status()
	_draw_score()
	_draw_allies()
	_draw_boss()
	_draw_cage_markers()
	if damage_numbers:
		_draw_hits()
	_draw_rescue_talk()
	_bubble_top = 4.0
	if show_numbers:
		_draw_numbers()
	if show_kit:
		_draw_kit()
	if not report.is_empty():
		_draw_report()
	elif not setting_rows.is_empty():
		_draw_settings()
	elif page in ["summary", "guest_summary"]:
		_draw_summary()
	elif not menu.is_empty():
		_draw_menu()
	elif choosing:
		_draw_start()
	elif not cat.offers.is_empty():
		_draw_cards()
	if not choosing and page.is_empty():
		_draw_ally_cards()
		# The run under way, another gamepad can still drop in.
		if joining:
			var keys: Array[String] = [InputActions.prompt("menu_choose", InputActions.pad_family()), "on another gamepad drops in"]
			InterfaceArt.key_line(self, Vector2(floorf((screen_size().x - InterfaceArt.key_line_width(keys)) / 2.0), 26), keys)


## Health, level and dodge as bars with their icons, and how his weapons choose.
func _draw_status() -> void:
	var box := Rect2(4, 4, 150, 57)
	InterfaceArt.panel(self, box)
	var x := box.position.x + 5
	var y := box.position.y + 5
	var sturdy := cat.health > 1000.0
	var now := Time.get_ticks_msec()
	if _hits_seen >= 0 and cat.hits_taken > _hits_seen:
		_hurt_at = now
	_hits_seen = cat.hits_taken
	var hit := now - _hurt_at < HURT_FLASH_MS
	# Low, the heart beats: pink and red, twice a second.
	var low := not sturdy and cat.alive() and cat.health < cat.max_health * LOW_HEALTH
	var heart := Palette.PINK if hit or (low and now % 500 < 250) else Palette.SCARF_RED
	InterfaceArt.icon(self, Vector2(x, y), "health", heart)
	var health := "Sturdy" if sturdy else health_text(cat.health, cat.max_health, "/")
	if health_shown != "number":
		InterfaceArt.bar(self, Rect2(x + 10, y + 1, 92, 5), 1.0 if sturdy else cat.health / cat.max_health, Palette.PINK if hit else Palette.SCARF_RED)
	if health_shown != "bar":
		PixelFont.draw(self, Vector2(x + (10 if health_shown == "number" else 106), y - 1), health, Palette.PINK if hit else Palette.OFF_WHITE)
	y += 11
	InterfaceArt.icon(self, Vector2(x, y), "level", Palette.BRASS_LIGHT)
	InterfaceArt.bar(self, Rect2(x + 10, y + 1, 92, 5), float(arena.experience) / Arena.experience_needed(arena.level), Palette.BRASS_LIGHT)
	PixelFont.draw(self, Vector2(x + 106, y - 1), "Level %d" % arena.level, Palette.OFF_WHITE)
	y += 11
	var ready := cat.dodge_charges >= 1.0
	var charges := cat.most_charges()
	InterfaceArt.icon(self, Vector2(x, y), "dodge", Palette.LEAF_LIGHT if ready else Palette.SMOKE)
	InterfaceArt.bar(self, Rect2(x + 10, y + 1, 40, 5), cat.dodge_charges / charges, Palette.LEAF_LIGHT if ready else Palette.SMOKE)
	# With more than one charge, the bar is cut into one stretch for each.
	for charge in range(1, charges):
		draw_rect(Rect2(x + 10 + roundf(40.0 * charge / charges), y + 1, 1, 5), Palette.PANEL_DARK)
	InterfaceArt.icon(self, Vector2(x + 58, y), "aim", Palette.OFF_WHITE)
	PixelFont.draw(self, Vector2(x + 68, y - 1), AIM_NAMES[cat.aim_mode], Palette.OFF_WHITE)
	var aim_key := InputActions.prompt("change_aim")
	InterfaceArt.key_cap(self, Vector2(box.end.x - 6 - InterfaceArt.cap_width(aim_key), y - 2), aim_key)
	# What he carries, a key away.
	y += 11
	var kit_key := InputActions.prompt("show_kit")
	InterfaceArt.key_cap(self, Vector2(x, y - 2), kit_key)
	PixelFont.draw(self, Vector2(x + InterfaceArt.cap_width(kit_key) + 4, y - 1), "gear and stats", Palette.SMOKE)


## A story's line as it's written out, and the keys to hurry it or skip it.
func _draw_cutscene() -> void:
	var screen := get_viewport_rect().size
	# Someone with a portrait says theirs beside it, as in the village; the story itself is
	# written over the scene.
	if not intro.is_empty() and not speaker.is_empty() and Portraits.has(speaker):
		_dialog(speaker, mood, intro)
	elif not intro.is_empty():
		_narrate(intro)
	var keys: Array[String] = [InputActions.prompt("pause"), "skip"]
	if not intro.is_empty():
		keys = [InputActions.prompt("menu_choose"), "next, hold: faster", InputActions.prompt("pause"), "skip"]
	var width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(screen.x - width - 8, screen.y - 16), keys)


## In the village: the story's opening as it's told, the names of the cats near him, and once
## he's near the path out, where it goes.
func _draw_village() -> void:
	if village_map == null:
		return
	var screen := get_viewport_rect().size
	if cutscene:
		var talking := village_map.speaker_named(speaker) if not speaker.is_empty() else null
		if not intro.is_empty() and not speaker.is_empty() and Portraits.has(speaker):
			_dialog(speaker, mood, intro)
		elif not intro.is_empty() and talking != null:
			_bubble(talking.body.position, SPEAKER_NAMES.get(speaker, speaker), intro)
		elif not intro.is_empty():
			_narrate(intro)
		var keys: Array[String] = [InputActions.prompt("pause"), "skip"]
		if not intro.is_empty():
			keys = [InputActions.prompt("menu_choose"), "next, hold: faster", InputActions.prompt("pause"), "skip"]
		var width := InterfaceArt.key_line_width(keys)
		InterfaceArt.key_line(self, Vector2(screen.x - width - 8, screen.y - 16), keys)
		return
	if village_record != null:
		_draw_village_counts()
		# Each "!" out of sight, marked at the screen's edge, the way it's done out on a run.
		var news: Array[Dictionary] = []
		for spot in village_record.tiding_spots(village_map):
			news.append({"at": spot, "icon": "", "color": Palette.BRASS_LIGHT})
		_draw_edge_targets(news, village_map.cat.body.position, 30.0)
	if _jogi_line_for > 0.0:
		_jogi_line_for = maxf(_jogi_line_for - get_process_delta_time(), 0.0)
		_bubble(village_map.jogi.body.position, "", _jogi_line)
	_shadowed(message, screen.y - 38, Palette.PINK)
	if not door.is_empty():
		var keys: Array[String] = [InputActions.prompt("menu_choose"), door]
		var width := InterfaceArt.key_line_width(keys)
		InterfaceArt.key_line(self, Vector2(floorf((screen.x - width) / 2.0), screen.y - 24), keys)
	var tompel := village_map.cat.body.position
	# Jogiboy is always by Tompel, so his name shows only when Tompel turns to him or walks up to
	# him: when he's in front of him, not trotting along behind.
	var to_jogiboy := village_map.jogi.body.position - tompel
	if to_jogiboy.length() <= 1.6 and to_jogiboy.normalized().dot(village_map.cat.facing) > 0.3 and not cutscene:
		_name_over(village_map.jogi.body.position, Sprites.JOGI_FEET.y, JOGI)
	if village_map.elder.body.position.distance_to(tompel) <= 1.6:
		_name_over(village_map.elder.body.position, Sprites.CAT_FEET.y - 3, SPEAKER_NAMES.elder)
	for index in village_map.villagers.size():
		var villager := village_map.villagers[index]
		if villager.body.position.distance_to(tompel) <= 1.6:
			_name_over(villager.body.position, Sprites.CAT_FEET.y - 3, village_map.names[index])
	var on_the_path := tompel.y > VillageMap.PATH_TOP - 1.0 and tompel.y < VillageMap.PATH_BOTTOM + 1.0
	if door.is_empty() and on_the_path and (tompel.x > VillageMap.EXIT_FROM - 3.5 or tompel.x < VillageMap.EXIT_WEST + 3.5):
		var hint := "On along the path: to " + leads_to
		var at := Vector2(floorf((screen.x - PixelFont.width(hint)) / 2.0), screen.y - 24)
		PixelFont.draw(self, at + Vector2(1, 1), hint, Palette.GRAPHITE)
		PixelFont.draw(self, at, hint, Palette.OFF_WHITE)


## Jogiboy says something, over him, for so long; a longer word isn't cut off by a bark.
func jogi_says(text: String, seconds: float) -> void:
	if _jogi_line_for > BARK_SHOWS and seconds <= BARK_SHOWS:
		return
	_jogi_line = text
	_jogi_line_for = seconds


## A line said by someone in the scene, in a speech bubble over their head: who's speaking, and what
## they say, wrapped; its tail points down at them. It's kept on screen, whoever's near the edge.
func _bubble(over: Vector2, who: String, text: String, scribbled := false) -> void:
	var screen := get_viewport_rect().size
	var head: Vector2 = get_viewport().get_canvas_transform() * World.to_screen(over, 0.62)
	# A human's words, to a cat, are scribbles: room for two lines of them.
	var lines := ["", ""] if scribbled else wrapped(text, BUBBLE_WIDTH)
	var width := 0
	for line in lines:
		width = maxi(width, PixelFont.width(line))
	if scribbled:
		width = SCRIBBLE_WIDTH
	width = maxi(width, InterfaceArt.bold_width(who))
	var size := Vector2(width + 10, (lines.size() + (1 if not who.is_empty() else 0)) * PixelFont.LINE_HEIGHT + 7)
	var box := Rect2(Vector2(floorf(head.x - size.x / 2.0), floorf(head.y - size.y - 5)), size)
	box.position.x = clampf(box.position.x, 4, screen.x - size.x - 4)
	box.position.y = maxf(box.position.y, _bubble_top)
	draw_rect(box.grow(1), Palette.OUTLINE)
	draw_rect(box, Palette.OFF_WHITE)
	# The tail, down to the speaker, in steps.
	var tail_x := clampf(floorf(head.x), box.position.x + 4, box.end.x - 5)
	for step in 4:
		draw_rect(Rect2(Vector2(tail_x - (3 - step), box.end.y + step), Vector2((3 - step) * 2 + 1, 1)), Palette.OUTLINE if step == 3 else Palette.OFF_WHITE)
		draw_rect(Rect2(Vector2(tail_x - (3 - step) - 1, box.end.y + step), Vector2(1, 1)), Palette.OUTLINE)
		draw_rect(Rect2(Vector2(tail_x + (3 - step) + 1, box.end.y + step), Vector2(1, 1)), Palette.OUTLINE)
	var y := box.position.y + 4
	if not who.is_empty():
		InterfaceArt.bold(self, Vector2(box.position.x + 5, y), who, Palette.FUR_SHADOW)
		y += PixelFont.LINE_HEIGHT
	for line in lines:
		if scribbled:
			_scribble(Vector2(box.position.x + 5, y + 3), width, y)
		else:
			PixelFont.draw(self, Vector2(box.position.x + 5, y), line, Palette.GRAPHITE)
		y += PixelFont.LINE_HEIGHT


## A line of scribble, so wide: loops and jags the same every time it's drawn at that spot, since
## what's said doesn't change, only nobody can read it.
func _scribble(at: Vector2, width: int, seed_from: float) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(int(seed_from))
	var x := 0
	while x < width:
		var word := random.randi_range(4, 11)
		var rise := 0
		for step in mini(word, width - x):
			rise = clampi(rise + random.randi_range(-1, 1), -2, 2)
			draw_rect(Rect2(at + Vector2(x + step, rise), Vector2.ONE), Palette.GRAPHITE)
		x += word + 3


## A line in a cutscene, said by someone with a portrait: their bust framed on the left, in the
## mood of the line, their name over their words beside it, along the bottom of the screen.
func _dialog(who: String, line_mood: String, text: String) -> void:
	var screen := get_viewport_rect().size
	var box := Rect2(8, screen.y - 84, screen.x - 16, 58)
	InterfaceArt.panel(self, box)
	var frame := Rect2(box.position + Vector2(5, 5), Vector2(48, 48))
	InterfaceArt.well(self, frame)
	var portrait := Portraits.texture(who, line_mood)
	draw_texture(portrait, (frame.position + (frame.size - portrait.get_size()) / 2.0).floor())
	var x := frame.end.x + 10
	InterfaceArt.bold(self, Vector2(x, box.position.y + 7), SPEAKER_NAMES.get(Portraits.key(who), who), Palette.PINK)
	var lines := wrapped(text, box.end.x - x - 10)
	for index in mini(lines.size(), 3):
		PixelFont.draw(self, Vector2(x, box.position.y + 21 + index * PixelFont.LINE_HEIGHT), lines[index], Palette.OFF_WHITE)


## What's new, set out once he's walked in: a title and a line for each, and the key to go on.
func _draw_news() -> void:
	var screen := get_viewport_rect().size
	var width := 380.0
	var rows: Array = []
	for item in news:
		rows.append([item.title, wrapped(item.text, width - 24)])
	var height := 30.0
	for row: Array in rows:
		height += PixelFont.LINE_HEIGHT * (1 + (row[1] as Array).size()) + 6
	var box := Rect2(floorf((screen.x - width) / 2.0), floorf((screen.y - height) / 2.0) - 6, width, height)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), "New", Palette.PINK)
	var y := box.position.y + 26
	for row: Array in rows:
		InterfaceArt.bold(self, Vector2(box.position.x + 12, y), row[0], Palette.LEAF_LIGHT)
		y += PixelFont.LINE_HEIGHT
		for line: String in row[1]:
			PixelFont.draw(self, Vector2(box.position.x + 12, y), line, Palette.OFF_WHITE)
			y += PixelFont.LINE_HEIGHT
		y += 6
	var keys: Array[String] = [InputActions.prompt("menu_choose"), "got it"]
	var keys_width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - keys_width) / 2.0), box.end.y + 6), keys)


## Freed cats having their say, and him answering, in bubbles over them, while the fight goes on.
func _draw_rescue_talk() -> void:
	# A boss's bar runs along the top: a bubble pushed up to the edge stays under it.
	_bubble_top = 30.0 if arena.boss != null else 4.0
	for cage in arena.cages:
		var line := cage.saying()
		if line.is_empty():
			continue
		var over: Vector2 = cage.runner.position if line.by == "freed" else cat.body.position
		_bubble(over, cage.prisoner.name if line.by == "freed" else "", line.text)
	for line: Dictionary in arena.calls:
		var follow: Body = line.follow
		_bubble(follow.position if follow != null else line.at, line.by, line.text, line.human)


## A name over someone in the village, clear of the top of them: centered over where they stand,
## its bottom a pixel above their ears (so tall above their feet).
func _name_over(feet: Vector2, tall: float, name: String) -> void:
	var under: Vector2 = get_viewport().get_canvas_transform() * World.to_screen(feet)
	var at := Vector2(floorf(under.x - PixelFont.width(name) / 2.0), floorf(under.y - tall - PixelFont.HEIGHT - 1))
	PixelFont.draw(self, at + Vector2(1, 1), name, Palette.GRAPHITE)
	PixelFont.draw(self, at, name, Palette.PINK)


## Text over the scene, centered, with a shadow under it so it reads on leaves or earth.
## The story's own voice, nobody's line: on a dark strip across the scene, ruled in brass above
## and below with a leaf at each end, so it reads as the telling and can't be missed on leaves or
## earth the way bare letters were. The strip is as wide as its whole line from the first letter.
func _narrate(text: String) -> void:
	var screen := get_viewport_rect().size
	var full := intro_whole if intro_whole.begins_with(text) else text
	var wide := minf(PixelFont.width(full) + 44.0, screen.x - 16.0)
	var strip := Rect2(floorf((screen.x - wide) / 2.0), NARRATION_TOP, wide, PixelFont.LINE_HEIGHT + 12)
	draw_rect(strip, Color(Palette.PANEL_DARK, NARRATION_INK))
	for rule_y: float in [strip.position.y, strip.end.y - 1]:
		draw_rect(Rect2(strip.position.x + 10, rule_y, strip.size.x - 20, 1), Palette.BRASS)
		for end_x: float in [strip.position.x + 6, strip.end.x - 8]:
			draw_rect(Rect2(end_x, rule_y, 2, 1), Palette.BRASS_LIGHT)
	var middle := strip.position.y + floorf(strip.size.y / 2.0)
	for side: float in [-1.0, 1.0]:
		# A leaf: three pixels and its stem, pointing in at the line.
		var tip := Vector2(strip.get_center().x + side * (wide / 2.0 - 10.0), middle)
		draw_rect(Rect2(tip + Vector2(-1, -1), Vector2(2, 2)), Palette.LEAF_LIGHT)
		draw_rect(Rect2(tip + Vector2(-side * 2.0 - (0.0 if side < 0.0 else 1.0), 0), Vector2(1, 1)), Palette.BRASS_LIGHT)
	PixelFont.draw(self, Vector2(floorf((screen.x - PixelFont.width(full)) / 2.0), strip.position.y + 6), text, Palette.OFF_WHITE)


const NARRATION_TOP := 38.0
## How much of the scene the strip under a narrated line hides.
const NARRATION_INK := 0.82


func _shadowed(text: String, y: float, color: Color) -> void:
	if text.is_empty():
		return
	var at := Vector2(floorf((get_viewport_rect().size.x - PixelFont.width(text)) / 2.0), y)
	PixelFont.draw(self, at + Vector2(1, 1), text, Palette.GRAPHITE)
	PixelFont.draw(self, at, text, color)


## What the village has: salvage, cloth, and its cats.
func _draw_village_counts() -> void:
	var counts := [["salvage", village_record.salvage, Palette.STEEL_LIGHT], ["cloth", village_record.cloth, Palette.PINK], ["cats", village_record.cats.size(), Palette.BRASS_LIGHT]]
	var box := Rect2(4, 4, 130, 18)
	InterfaceArt.panel(self, box)
	var x := box.position.x + 5
	for count: Array in counts:
		InterfaceArt.icon(self, Vector2(x, box.position.y + 5), count[0], count[2])
		PixelFont.draw(self, Vector2(x + 10, box.position.y + 4), str(count[1]), Palette.OFF_WHITE)
		x += 42


## A shop's page: what can be had, what each costs, and where it stands, as many rows as fit with
## the rest a scroll away; its tabs, if it has them; the story of what's chosen; what the village
## has to spend on top, and the keys below.
func _draw_shop() -> void:
	var screen := get_viewport_rect().size
	var row := PixelFont.LINE_HEIGHT + 3
	var previewing := shop_rows.size() > 0 and shop_rows[0].has("item")
	var width := 320.0 + (PREVIEW_WIDTH if previewing else 0.0)
	var shown := mini(shop_rows.size(), SHOP_ROWS_SHOWN)
	var tabs_height := 16 if not shop_tabs.is_empty() else 0
	var has_stories := shop_rows.any(func(entry: Dictionary) -> bool: return not (entry.get("story", "") as String).is_empty())
	# The book's chapters are longer than a thing's story.
	var story_lines := BOOK_LINES if shop_page in ["book", "privacy"] else STORY_LINES
	var story_height := story_lines * PixelFont.LINE_HEIGHT + 8 if has_stories else 0
	# A page with tabs keeps its size from tab to tab, however many each holds.
	var window := SHOP_ROWS_SHOWN if not shop_tabs.is_empty() else shown
	var height := 30 + tabs_height + window * row + 6 + story_height
	var box := Rect2(floorf((screen.x - width) / 2.0), floorf((screen.y - height) / 2.0) - 6, width, height)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), shop_title, Palette.PINK)
	if village_record != null and shop_page in ["forge", "looks", "market", "healer", "shrine"]:
		var have := "%d offerings" % village_record.offerings if shop_page == "shrine" else "%d salvage, %d cloth" % [village_record.salvage, village_record.cloth]
		PixelFont.draw(self, Vector2(box.end.x - 10 - PixelFont.width(have), box.position.y + 7), have, Palette.SMOKE)
	var y := box.position.y + 24
	if not shop_tabs.is_empty():
		var x := box.position.x + 8
		for index in shop_tabs.size():
			var label := shop_tabs[index]
			var tab := Rect2(Vector2(x, y - 2), Vector2(PixelFont.width(label) + 8, PixelFont.LINE_HEIGHT + 2))
			if index == shop_tab:
				draw_rect(tab, Palette.PINK)
			PixelFont.draw(self, tab.position + Vector2(4, 2), label, Palette.GRAPHITE if index == shop_tab else Palette.SMOKE)
			x += tab.size.x + 4
		y += tabs_height
	# The list on the left; with a picture beside it, the list ends where the picture begins.
	var list_end := box.end.x - (PREVIEW_WIDTH if previewing else 0.0)
	if previewing:
		_draw_thing(Rect2(list_end, y - 2, PREVIEW_WIDTH - 6, window * row + 2), shop_rows[shop_choice])
	# The window of rows keeps the chosen one in it.
	var first := clampi(shop_choice - shown / 2, 0, shop_rows.size() - shown)
	for index in range(first, first + shown):
		var entry: Dictionary = shop_rows[index]
		var at := Vector2(box.position.x + 6, y + 2 + (index - first) * row)
		var chosen := index == shop_choice
		if chosen:
			draw_rect(Rect2(at - Vector2(0, 2), Vector2(list_end - box.position.x - 12, row)), Palette.PINK)
		var ink := Palette.GRAPHITE if chosen else (Palette.OFF_WHITE if entry.can or entry.state in ["packed", "worn from the start"] else Palette.SMOKE)
		PixelFont.draw(self, at + Vector2(10, 0), entry.name, ink)
		PixelFont.draw(self, Vector2(list_end - 16 - PixelFont.width(entry.state), at.y), entry.state, ink)
	# More above or below, marked by an arrow in the middle of the window's edge.
	var middle := floorf((box.position.x + list_end) / 2.0)
	if first > 0:
		_arrow(Vector2(middle, y - 2), -1)
	if first + shown < shop_rows.size():
		_arrow(Vector2(middle, y + shown * row + 1), 1)
	if has_stories:
		var story_top := y + window * row + 6
		draw_rect(Rect2(box.position.x + 6, story_top - 3, box.size.x - 12, 1), Palette.PANEL_LIGHT)
		# What it does, then where it came from.
		# With a picture, what it does is under the picture: here, only its story.
		# A weapon's picture has its numbers under it, so what it does in words is here too.
		# What isn't had yet says only what it does (under its picture) and how it's come by: its
		# story and its numbers are for whoever has it.
		var withheld: bool = shop_rows[shop_choice].has("hint")
		var does: Array[String] = []
		if not withheld and (not previewing or Upgrades.WEAPON_NAMES.has(shop_rows[shop_choice].get("item", ""))):
			does = wrapped(shop_rows[shop_choice].get("does", ""), box.size.x - 24)
		var lines := wrapped(shop_rows[shop_choice].get("hint" if withheld else "story", ""), box.size.x - 24)
		for index in mini(does.size() + lines.size(), story_lines):
			var line: String = does[index] if index < does.size() else lines[index - does.size()]
			PixelFont.draw(self, Vector2(box.position.x + 12, story_top + 2 + index * PixelFont.LINE_HEIGHT), line, Palette.LEAF_LIGHT if index < does.size() else (Palette.BRASS_LIGHT if withheld else Palette.CREAM))
	if not shop_note.is_empty():
		InterfaceArt.bold(self, Vector2(box.end.x - 10 - InterfaceArt.bold_width(shop_note), box.position.y + 7), shop_note, Palette.PINK)
	var keys: Array[String] = [InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_choose"), "take", InputActions.prompt("menu_back"), "back"]
	if not shop_tabs.is_empty():
		keys = [InputActions.prompt("menu_horizontal"), "tab", InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_choose"), "forge" if shop_page == "forge" else "take, start with, or leave home", InputActions.prompt("menu_back"), "back"]
	elif shop_page in ["book", "privacy"]:
		keys = [InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_back"), "back"]
	var keys_width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - keys_width) / 2.0), box.end.y + 6), keys)


## The chosen thing, beside the list: its picture, as it's seen on the cards, its name, what kind
## of thing it is, and what it does.
func _draw_thing(box: Rect2, entry: Dictionary) -> void:
	InterfaceArt.well(self, box)
	var item: String = entry.get("item", "")
	var x := box.position.x + 6
	var y := box.position.y + 6
	if Sprites.held_art().has(item):
		y = _draw_weapon_pictures(Rect2(x, y, box.size.x - 12, 0), item)
	else:
		var picture := Rect2(Vector2(floorf(box.get_center().x - 22), y), Vector2(44, 34))
		InterfaceArt.panel(self, picture)
		if not item.is_empty():
			var texture := Sprites.preview(item)
			draw_texture(texture, (picture.position + (picture.size - texture.get_size()) / 2.0).floor())
		y = picture.end.y
	y += 6
	for line in wrapped(entry.name, box.size.x - 12):
		InterfaceArt.bold(self, Vector2(x, y), line, Palette.OFF_WHITE)
		y += PixelFont.LINE_HEIGHT
	PixelFont.draw(self, Vector2(x, y), entry.get("kind", ""), Palette.SMOKE)
	y += PixelFont.LINE_HEIGHT + 4
	# A weapon's numbers, as its card gives them, so what's forged is chosen on what it does. One
	# not had yet keeps them to itself: only what it does, in a line.
	if Upgrades.WEAPON_NAMES.has(item) and not entry.has("hint"):
		for line: String in Upgrades.weapon_lines(Weapon.named(item)):
			for part in wrapped(line, box.size.x - 12):
				PixelFont.draw(self, Vector2(x, y), part, Palette.OFF_WHITE)
				y += PixelFont.LINE_HEIGHT
		# Its numbers take the room here; what it does in words goes below, with its story.
		return
	for line in wrapped(entry.get("does", ""), box.size.x - 12):
		if y + PixelFont.LINE_HEIGHT > box.end.y:
			break
		PixelFont.draw(self, Vector2(x, y), line, Palette.LEAF_LIGHT)
		y += PixelFont.LINE_HEIGHT


## A weapon, the whole of it on its own, large; and below, on him: in his mouth, and on his tail.
## Returns how far down the pictures reach.
func _draw_weapon_pictures(area: Rect2, item: String) -> float:
	var alone := Rect2(area.position, Vector2(area.size.x, 44))
	InterfaceArt.panel(self, alone)
	var texture := Sprites.weapon_alone(item)
	# As large as fits, in whole pixels, so its pixels stay square.
	var times := clampi(mini(int((alone.size.x - 8) / texture.get_width()), int((alone.size.y - 8) / texture.get_height())), 1, 4)
	var size := texture.get_size() * times
	draw_texture_rect(texture, Rect2((alone.position + (alone.size - size) / 2.0).floor(), size), false)
	var half := floorf((area.size.x - 4) / 2.0)
	var mouth := Rect2(alone.position + Vector2(0, alone.size.y + 4), Vector2(half, 30))
	var tail := Rect2(mouth.position + Vector2(half + 4, 0), mouth.size)
	InterfaceArt.panel(self, mouth)
	InterfaceArt.panel(self, tail)
	var held := Sprites.preview(item)
	draw_texture(held, (mouth.position + (mouth.size - held.get_size()) / 2.0).floor())
	# On his tail: the tail up and back from its base, then out ahead to what it holds, as he's
	# drawn in the fight.
	var body := Sprites.tompel_side()
	var top_left := (tail.position + (tail.size - body.get_size()) / 2.0 + Vector2(-2, 2)).floor()
	draw_texture(body, top_left)
	var base := top_left + Sprites.hold("side", false, "tail")
	var curl := base + Vector2(-2, -4)
	var tip := (curl + Vector2.RIGHT * Sprites.TAIL_REACH).round()
	var points: Array[Vector2] = []
	for limb: Array in [[base, curl], [curl, tip]]:
		var steps := maxi(int((limb[0] as Vector2).distance_to(limb[1])), 1)
		for step in steps + 1:
			points.append((limb[0] as Vector2).lerp(limb[1], float(step) / steps).round())
	for point in points:
		draw_rect(Rect2(point - Vector2.ONE, Vector2(3, 3)), Palette.OUTLINE)
	for point in points:
		draw_rect(Rect2(point, Vector2.ONE), Palette.BLACK_FUR)
	var drawing := Sprites.gun_toward(item, Vector2.RIGHT)
	draw_texture(drawing.texture, tip - drawing.grip)
	for pair: Array in [[mouth, "in his mouth"], [tail, "on his tail"]]:
		var label: String = pair[1]
		var frame: Rect2 = pair[0]
		PixelFont.draw(self, Vector2(floorf(frame.get_center().x - PixelFont.width(label) / 2.0), frame.end.y + 2), label, Palette.SMOKE)
	return mouth.end.y + 2 + PixelFont.LINE_HEIGHT


## A small pink arrow, pointing up (-1) or down (1), its point at a spot.
func _arrow(point: Vector2, way: int) -> void:
	for step in 3:
		draw_rect(Rect2(point + Vector2(-step, -way * step), Vector2(step * 2 + 1, 1)), Palette.PINK)


## The board's map of the forest, and below it, where the chosen place is and how it stands.
func _draw_map() -> void:
	var screen := get_viewport_rect().size
	var box := Rect2(floorf((screen.x - 460) / 2.0), 16, 460, 312)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), shop_title, Palette.PINK)
	var map := Rect2(box.position + Vector2(8, 22), Vector2(box.size.x - 16, 230))
	ForestMap.draw(self, map, shop_rows, shop_choice, next_run)
	var chosen: Dictionary = shop_rows[shop_choice]
	var y := map.end.y + 8
	InterfaceArt.bold(self, Vector2(box.position.x + 12, y), chosen.name, Palette.OFF_WHITE)
	var going := "the next run goes here" if chosen.id == next_run else ""
	PixelFont.draw(self, Vector2(box.end.x - 12 - PixelFont.width(going), y), going, Palette.BRASS_LIGHT)
	PixelFont.draw(self, Vector2(box.position.x + 12, y + PixelFont.LINE_HEIGHT + 2), _sentence(chosen.state), Palette.LEAF_LIGHT if chosen.free else Palette.SMOKE)
	var more := 2
	for line: String in [chosen.get("boss", ""), chosen.get("smelled", "")]:
		if not line.is_empty():
			PixelFont.draw(self, Vector2(box.position.x + 12, y + more * (PixelFont.LINE_HEIGHT + 2)), line, Palette.BRASS_LIGHT if more == 2 and not (chosen.get("boss", "") as String).is_empty() else Palette.CREAM)
			more += 1
	var keys: Array[String] = [InputActions.prompt("menu_all"), "choose", InputActions.prompt("menu_choose"), "go there", InputActions.prompt("menu_back"), "back"]
	var keys_width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - keys_width) / 2.0), box.end.y + 6), keys)


## His health as whole numbers, out of his most: both rounded up, the same way, so a sliver of
## health still shows as one and full health never reads as more than the most (gear gives
## fractions of a point: 41.4 of 41.4 is 42 of 42, never 42 of 41). Only full health reads as
## full, though: 9.1 of 10 is 9 of 10, not 10 of 10 beside a bar that isn't.
static func health_text(health: float, most: float, between: String) -> String:
	var shown := ceili(health)
	if health <= 0.0:
		shown = 0
	elif health < most:
		shown = maxi(mini(shown, ceili(most) - 1), 1)
	return "%d%s%d" % [shown, between, ceili(most)]


## A line with its first letter capitalized, and nothing else touched.
static func _sentence(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


## Text broken into lines no wider than a width, at the spaces.
static func wrapped(text: String, width: float) -> Array[String]:
	var lines: Array[String] = []
	var line := ""
	for word in text.split(" ", false):
		var longer := word if line.is_empty() else line + " " + word
		if PixelFont.width(longer) > width and not line.is_empty():
			lines.append(line)
			line = word
		else:
			line = longer
	if not line.is_empty():
		lines.append(line)
	return lines


## Where in the world what the area's goal still asks of him is, in pixels, at the height a
## pointer over it goes: the cages still shut, the things still to break, the levers still up.
static func goal_marks(on: Arena) -> Array[Vector2]:
	var marks: Array[Vector2] = []
	if on.grove and not on.cleansed:
		for drain in on.drains:
			if not drain.done:
				marks.append(World.to_screen(drain.position) - Vector2(0, 14))
	if on.goal_done or on.area.is_empty():
		return marks
	for cage in on.goal_cages:
		if not cage.opened:
			marks.append(World.to_screen(cage.body.position) - Vector2(0, 26))
	if on.area.goal.kind == "structures":
		for structure in on.structures:
			if structure.alive():
				marks.append(World.to_screen(structure.body.position, structure.body.tall) - Vector2(0, 12))
	for lever in on.levers:
		if not lever.pulled:
			marks.append(World.to_screen(lever.position) - Vector2(0, 20))
	return marks


## Out of sight, the way to each: at the edge of the screen, an arrow pointing to it, a badge
## saying what it is, and how far, in meters. Cages are pink; what the area's goal asks besides,
## brass.
func _draw_cage_markers() -> void:
	var screen := get_viewport_rect()
	var to_screen := get_viewport().get_canvas_transform()
	var targets: Array[Dictionary] = []
	for cage in arena.cages:
		if not cage.opened:
			targets.append({"at": cage.body.position, "icon": "cage", "color": Palette.PINK})
	if arena.grove and not arena.cleansed:
		for drain in arena.drains:
			if not drain.done:
				targets.append({"at": drain.position, "icon": "", "color": Palette.BRASS_LIGHT})
	if not arena.goal_done and not arena.area.is_empty():
		if arena.area.goal.kind == "structures":
			for structure in arena.structures:
				if structure.alive():
					targets.append({"at": structure.body.position, "icon": "", "color": Palette.BRASS_LIGHT})
		for lever in arena.levers:
			if not lever.pulled:
				targets.append({"at": lever.position, "icon": "", "color": Palette.BRASS_LIGHT})
	# The area's paper, until he has it: white, where what the goal asks is brass.
	if not arena.paper.is_empty() and not arena.paper_found:
		targets.append({"at": arena.paper.position, "icon": "", "color": Palette.OFF_WHITE})
	_draw_edge_targets(targets, cat.body.position if cat != null else arena.size / 2.0)
	# The siege: each burning house, and with no water carried, the well.
	var burning := false
	for roof in arena.roofs:
		if roof.lit and not roof.out:
			burning = true
			_mark(to_screen * World.to_screen(roof.door, 0.25), "fire", Palette.HI_VIS)
	if burning and cat != null and not cat.water:
		_mark(to_screen * World.to_screen(arena.well.get_center(), 0.25), "water", Palette.CLOTH_LIGHT)


## For each target out of sight ({at, icon, color}): at the edge of the screen, an arrow pointing to
## it, a badge saying what it is (an icon, or a "!"), and how far from here, in meters.
func _draw_edge_targets(targets: Array[Dictionary], from: Vector2, top := 62.0) -> void:
	var screen := get_viewport_rect()
	var to_screen := get_viewport().get_canvas_transform()
	# Kept clear of what's along the top: a run's status panel, or the village's counts.
	var inside := Rect2(Vector2(14, top), screen.size - Vector2(28, top + 14))
	for target in targets:
		var at: Vector2 = to_screen * World.to_screen(target.at, 0.25)
		if screen.grow(-4).has_point(at):
			continue
		var way := (at - screen.get_center()).normalized()
		var tip := at.clamp(inside.position, inside.end).floor()
		InterfaceArt.pointer(self, tip, way, target.color)
		# The badge, a step back from the arrow toward the middle: what's there, and how far.
		var badge_center := (tip - way * 20.0).floor()
		var badge := Rect2(badge_center - Vector2(6, 6), Vector2(13, 13))
		draw_rect(badge.grow(1), Palette.OUTLINE)
		draw_rect(badge, Palette.PANEL_DARK)
		draw_rect(badge, target.color, false, 1.0)
		if not (target.icon as String).is_empty():
			InterfaceArt.icon(self, badge.position + Vector2(3, 3), target.icon, target.color)
		else:
			draw_rect(Rect2(badge.position + Vector2(5, 3), Vector2(3, 5)), target.color)
			draw_rect(Rect2(badge.position + Vector2(5, 9), Vector2(3, 1)), target.color)
		var meters := "%d m" % roundi(from.distance_to(target.at))
		# Under the badge, or over it when the arrow points down, on the side away from the edge.
		var label_y := badge.position.y - PixelFont.LINE_HEIGHT - 1 if way.y > 0.4 else badge.end.y + 2
		var label_at := Vector2(floorf(badge.get_center().x - PixelFont.width(meters) / 2.0), label_y)
		PixelFont.draw(self, label_at + Vector2(1, 1), meters, Palette.GRAPHITE)
		PixelFont.draw(self, label_at, meters, Palette.OFF_WHITE)


## A mark at the edge of the screen, the way to something out of sight.
func _mark(at: Vector2, icon: String, color: Color) -> void:
	var screen := get_viewport_rect()
	if screen.grow(-4).has_point(at):
		return
	InterfaceArt.icon(self, at.clamp(Vector2(6, 54), screen.size - Vector2(13, 13)).floor(), icon, color)


## A machine at work: its name and its health, across the top of the screen.
## The boss, across the top of the screen: an area's once it comes, or in Endless, a machine at
## work. Until an area's boss comes, its goal is there instead.
func _draw_boss() -> void:
	var screen := get_viewport_rect().size
	var box := Rect2(floorf(screen.x / 2.0 - 90.0), 4, 180, 22)
	var boss: Object = arena.boss
	if boss == null:
		for machine in arena.machines:
			if machine.standing():
				boss = machine
	var standing: bool = boss != null and (boss.standing() if boss is Machine or boss is Giant else boss.alive())
	if standing:
		var most: float = boss.most_health if "most_health" in boss else boss.stat("health")
		InterfaceArt.panel(self, box)
		InterfaceArt.bold(self, box.position + Vector2(6, 3), BOSS_NAMES.get(boss.kind, boss.kind), Palette.OFF_WHITE)
		InterfaceArt.bar(self, Rect2(box.position + Vector2(6, 14), Vector2(box.size.x - 12, 5)), boss.health / most, Palette.HI_VIS)
		return
	if area_name.is_empty() or arena.goal_done:
		return
	# A grove has a name, and nothing to do but last.
	if arena.area.is_empty():
		PixelFont.draw(self, Vector2(floorf(screen.x / 2.0 - PixelFont.width(area_name) / 2.0), box.position.y + 3), area_name, Palette.SMOKE)
		return
	var title: String = arena.area.goal.title
	var count := "%d:%02d left" % [int(goal.y - goal.x) / 60, int(goal.y - goal.x) % 60] if arena.area.goal.kind == "hold" else "%d of %d" % [goal.x, goal.y]
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(6, 3), title, Palette.OFF_WHITE)
	PixelFont.draw(self, Vector2(box.end.x - 6 - PixelFont.width(count), box.position.y + 3), count, Palette.LEAF_LIGHT)
	InterfaceArt.bar(self, Rect2(box.position + Vector2(6, 14), Vector2(box.size.x - 12, 5)), goal.x / maxf(goal.y, 1.0), Palette.LEAF_LIGHT)
	PixelFont.draw(self, Vector2(floorf(screen.x / 2.0 - PixelFont.width(area_name) / 2.0), box.end.y + 2), area_name, Palette.SMOKE)
	if arena.area.goal.kind == "fires" and cat != null:
		var hint := "Empty it at a burning house's door" if cat.water else "Fill a bucket at the well"
		PixelFont.draw(self, Vector2(floorf(screen.x / 2.0 - PixelFont.width(hint) / 2.0), box.end.y + 4 + PixelFont.LINE_HEIGHT), hint, Palette.CLOTH_LIGHT)


## What he carries and what it makes him, in two columns under the score: his weapons, gear,
## support and dodge mutations, each with its level; and every stat, as it stands now.
func _draw_kit() -> void:
	var screen := get_viewport_rect().size
	var kit: Array[Array] = [["Weapons", ""]]
	for weapon in cat.weapons:
		kit.append([Upgrades.title_of(weapon) if Upgrades.WEAPON_NAMES.has(weapon.name) else weapon.name, "Level %d" % weapon.level])
	kit.append(["Gear", ""])
	for slot: String in Upgrades.SLOTS:
		var piece: String = cat.gear.get(slot, "")
		kit.append([Upgrades.GEAR[piece].name if not piece.is_empty() else "(%s)" % slot, "Level %d" % cat.gear_levels.get(piece, 1) if not piece.is_empty() else ""])
	kit.append(["Support", ""])
	for slot: String in Upgrades.SUPPORT_SLOT_NAMES:
		var support: Support = cat.supports.get(slot)
		kit.append([Upgrades.SUPPORT[support.name].name if support != null else "(%s)" % Upgrades.SUPPORT_SLOT_NAMES[slot], "Level %d" % support.level if support != null else ""])
	kit.append(["Dodge mutations", ""])
	for mutation: String in cat.mutations:
		var cards: int = cat.mutation_cards.get(mutation, 1)
		kit.append([Upgrades.MUTATIONS[mutation].name, "%d %s" % [cards, "card" if cards == 1 else "cards"]])
	if cat.mutations.is_empty():
		kit.append(["(none yet)", ""])
	var stats: Array[Array] = [["Stats", ""],
		["Health", health_text(cat.health, cat.max_health, " of ") if cat.health < 1000.0 else "Sturdy"],
		["Armor", "%.1f" % cat.armor], ["Regeneration", "%.2f a second" % cat.regeneration],
		["Adrenaline", "%d%%" % roundi(cat.adrenaline * 100.0)], ["Damage", "+%d%%" % roundi(cat.damage_bonus * 100.0)],
		["Attack speed", "+%d%%" % roundi(cat.attack_speed_bonus * 100.0)], ["Reach", "+%d%%" % roundi(cat.reach_bonus * 100.0)],
		["Speed", "+%d%%" % roundi(cat.speed_bonus * 100.0)], ["Luck", "%.1f" % cat.luck],
		["Critical hits", "%d%%" % roundi(cat.critical * 100.0)], ["Knockback", "+%d%%" % roundi(cat.knockback_bonus * 100.0)],
		["Gathering", "+%d%%" % roundi(cat.gathering_bonus * 100.0)], ["Fending", "%d%%" % roundi(cat.guard() * 100.0)],
		["Dodge charges", "%d" % cat.most_charges()],
	]
	var column := 150.0
	var rows := maxi(kit.size(), stats.size())
	var box := Rect2(screen.x - column * 2 - 18, 26, column * 2 + 14, rows * PixelFont.LINE_HEIGHT + 10)
	InterfaceArt.panel(self, box)
	for side in 2:
		var lines: Array[Array] = kit if side == 0 else stats
		var x := box.position.x + 6 + side * (column + 2)
		for index in lines.size():
			var y := box.position.y + 5 + index * PixelFont.LINE_HEIGHT
			var line: Array = lines[index]
			if (line[1] as String).is_empty() and not (line[0] as String).begins_with("("):
				InterfaceArt.bold(self, Vector2(x, y), line[0], Palette.PINK)
				continue
			PixelFont.draw(self, Vector2(x + 4, y), line[0], Palette.SMOKE if (line[0] as String).begins_with("(") else Palette.OFF_WHITE)
			PixelFont.draw(self, Vector2(x + column - 6 - PixelFont.width(line[1]), y), line[1], Palette.LEAF_LIGHT)


func _draw_score() -> void:
	var screen := get_viewport_rect().size
	var kills := "%d" % arena.kills
	var time := "%d:%02d" % [int(arena.time) / 60, int(arena.time) % 60]
	# Together, the crew's lives come first.
	var lives := "%d lives" % arena.lives if arena.together() else ""
	var lives_width := 10 + PixelFont.width(lives) + 12 if arena.together() else 0
	var width := lives_width + 10 + PixelFont.width(kills) + 12 + 10 + PixelFont.width(time) + 10
	var box := Rect2(screen.x - width - 4, 4, width, 18)
	InterfaceArt.panel(self, box)
	var x := box.position.x + 5
	if arena.together():
		InterfaceArt.icon(self, Vector2(x, box.position.y + 5), "health", Palette.SCARF_RED)
		PixelFont.draw(self, Vector2(x + 10, box.position.y + 4), lives, Palette.OFF_WHITE)
		x += lives_width
	InterfaceArt.icon(self, Vector2(x, box.position.y + 5), "kills", Palette.OFF_WHITE)
	PixelFont.draw(self, Vector2(x + 10, box.position.y + 4), kills, Palette.OFF_WHITE)
	x += 10 + PixelFont.width(kills) + 12
	InterfaceArt.icon(self, Vector2(x, box.position.y + 5), "time", Palette.OFF_WHITE)
	PixelFont.draw(self, Vector2(x + 10, box.position.y + 4), time, Palette.OFF_WHITE)


func _draw_numbers() -> void:
	var lines: Array[String] = [
		"%d frames a second: a frame's work takes %.1f ms of %.1f" % [Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 1000.0 / maxf(Engine.max_fps if Engine.max_fps > 0 else DisplayServer.screen_get_refresh_rate(), 1.0)],
		"a step %.1f ms, the fight %.1f, the ground %.1f, this %.1f" % [step_milliseconds, fight_milliseconds, ground_milliseconds, interface_milliseconds],
		"%d in the horde, %d fallen, %d rounds in the air" % [arena.creatures.size(), arena.fallen.size(), arena.shots.size()],
		"%d things drawn in %d calls" % [Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)],
	]
	var width := 0
	for line in lines:
		width = maxi(width, PixelFont.width(line))
	var box := Rect2(4, 65, width + 10, lines.size() * PixelFont.LINE_HEIGHT + 8)
	InterfaceArt.panel(self, box)
	for index in lines.size():
		PixelFont.draw(self, box.position + Vector2(5, 4 + index * PixelFont.LINE_HEIGHT), lines[index], Palette.OFF_WHITE)


## The oldest offer held, as three cards along the bottom.
func _draw_cards() -> void:
	var offer: Array = cat.offers[0]
	var screen := get_viewport_rect().size
	var gap := 8.0
	var total := offer.size() * CARD_SIZE.x + (offer.size() - 1) * gap
	var x := floorf((screen.x - total) / 2.0)
	var height := CARD_SIZE.y if reading else CARD_HELD_HEIGHT
	var y := screen.y - height - 6
	var explained: Array[String] = []
	for index in offer.size():
		var choice: Dictionary = offer[index]
		var card := Upgrades.describe(choice)
		_draw_card(Rect2(x, y, CARD_SIZE.x, height), InputActions.prompt("pick_%d" % (index + 1)), choice.rarity, card, not reading)
		for line: String in card.explain:
			if not line in explained:
				explained.append(line)
		x += CARD_SIZE.x + gap
	var keys: Array[String] = []
	if banishing:
		keys.append_array([InputActions.prompt("banish"), "on: a card's key banishes it"])
	else:
		keys.append_array([InputActions.prompt("reroll"), reroll_text(cat), InputActions.prompt("read_cards"), "read", InputActions.prompt("banish"), "banish"])
	if cat.offers.size() > 1:
		keys.append_array(["", "%d more held" % (cat.offers.size() - 1)])
	var line_width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - line_width) / 2.0), y - 15), keys)
	if reading:
		_draw_explained(explained, y - 20)


## One card: the rarity's ribbon, frame and pips; the key that plays it; a picture of what it is;
## its name, and what it gives.
func _draw_card(box: Rect2, key: String, rarity: int, card: Dictionary, held := false) -> void:
	var color: Color = CARD_FRAMES[rarity]
	InterfaceArt.panel(self, box)
	_rarity_frame(box, rarity)
	# The ribbon: the rarity in words, on its own color.
	var ribbon := Rect2(box.position + Vector2(2, 2), Vector2(box.size.x - 4, 11))
	var badge_width := maxi(10, int(InterfaceArt.cap_width(key)) if key.begins_with("pad:") else PixelFont.width(key) + 6)
	draw_rect(ribbon, color)
	PixelFont.draw(self, ribbon.position + Vector2(badge_width + 4, 1), card.get("ribbon", Upgrades.RARITY_NAMES[rarity]), Palette.GRAPHITE)
	for pip in rarity + 1:
		draw_rect(Rect2(ribbon.end.x - 5 - pip * 4, ribbon.position.y + 4, 2, 3), Palette.GRAPHITE)
	# The key that plays it, on pink.
	var badge := Rect2(box.position + Vector2(2, 2), Vector2(badge_width, 11))
	draw_rect(badge, Palette.PINK)
	if key.begins_with("pad:"):
		InterfaceArt.key_cap(self, badge.position, key)
	else:
		PixelFont.draw(self, badge.position + Vector2(3, 1), key, Palette.GRAPHITE)
	# The picture, sunk into the card.
	var picture := Rect2(box.position + Vector2(5, 17), Vector2(26, 22))
	InterfaceArt.well(self, picture)
	var preview := Sprites.preview(card.item)
	draw_texture(preview, (picture.position + (picture.size - preview.get_size()) / 2.0).floor())
	var text_x := picture.end.x + 5
	InterfaceArt.bold(self, Vector2(text_x, box.position.y + 16 if held else box.position.y + 18), card.name, Palette.OFF_WHITE)
	var lines: Array = card.lines
	if held:
		# Only its first line: the rest are for reading, with Tab.
		lines = lines.slice(0, 1)
	for index in lines.size():
		PixelFont.draw(self, Vector2(text_x, box.position.y + (27 if held else 30) + index * PixelFont.LINE_HEIGHT), lines[index], Palette.LEAF_LIGHT)
	if card.unfamiliar:
		# Worth reading in full: a "?" in the picture's corner, clear of the lines however long.
		var mark := Vector2(picture.end.x - 5, picture.position.y)
		draw_rect(Rect2(mark - Vector2(1, 0), Vector2(6, PixelFont.LINE_HEIGHT)), Palette.PANEL_DARK)
		PixelFont.draw(self, mark, "?", Palette.PINK)


## Rarity in the frame's shape, not just its color: common plain, uncommon with its corners cut,
## rare doubled, legendary heavy with its corners filled.
func _rarity_frame(box: Rect2, rarity: int) -> void:
	var color: Color = CARD_FRAMES[rarity]
	draw_rect(box, color, false, 1.0)
	if rarity >= Upgrades.Rarity.RARE:
		draw_rect(box.grow(1), color, false, 1.0)
	if rarity == Upgrades.Rarity.UNCOMMON:
		for corner in [box.position, Vector2(box.end.x - 1, box.position.y), Vector2(box.position.x, box.end.y - 1), box.end - Vector2.ONE]:
			draw_rect(Rect2(corner, Vector2.ONE), Palette.PANEL_DARK)
	if rarity == Upgrades.Rarity.LEGENDARY:
		for corner in [box.position, Vector2(box.end.x - 3, box.position.y), Vector2(box.position.x, box.end.y - 3), box.end - Vector2(3, 3)]:
			draw_rect(Rect2(corner - Vector2.ONE, Vector2(4, 4)), color)


## What the stats on the cards mean, one line each.
func _draw_explained(lines: Array[String], bottom: float) -> void:
	var width := 0
	for line in lines:
		width = maxi(width, PixelFont.width(line))
	var screen := get_viewport_rect().size
	var height := lines.size() * PixelFont.LINE_HEIGHT + 10
	var box := Rect2(floorf((screen.x - width - 12) / 2.0), bottom - height - 4, width + 12, height)
	InterfaceArt.panel(self, box)
	for index in lines.size():
		var parts := lines[index].split(": ", true, 1)
		InterfaceArt.bold(self, box.position + Vector2(6, 5 + index * PixelFont.LINE_HEIGHT), parts[0] + ":", Palette.PINK)
		if parts.size() > 1:
			PixelFont.draw(self, box.position + Vector2(6 + InterfaceArt.bold_width(parts[0] + ":") + 4, 5 + index * PixelFont.LINE_HEIGHT), parts[1], Palette.OFF_WHITE)


## Before the run: the wait for the guests online to come in.
func _draw_start() -> void:
	var screen := get_viewport_rect().size
	if joining:
		var keys: Array[String] = [InputActions.prompt("menu_choose", InputActions.pad_family()), "on another gamepad joins as an ally"]
		InterfaceArt.key_line(self, Vector2(floorf((screen.x - InterfaceArt.key_line_width(keys)) / 2.0), screen.y - 20), keys)
	# Waiting on the guests online to come in.
	var waiting := "Waiting for your allies to come in"
	var waiting_box := Rect2(floorf((screen.x - InterfaceArt.bold_width(waiting)) / 2.0) - 8, floorf(screen.y / 2.0) - 10, InterfaceArt.bold_width(waiting) + 16, 20)
	InterfaceArt.panel(self, waiting_box)
	InterfaceArt.bold(self, waiting_box.position + Vector2(8, 5), waiting, Palette.PINK)


## The see-through panel behind the menu: a checkerboard of palette pixels, not a blend.
## Made once, as a texture the size of the screen, and drawn in one go: as single pixels it was a
## hundred thousand draws a frame, every frame the menu was up.
func _dither() -> void:
	var screen := Vector2i(get_viewport_rect().size)
	if _dithered == null or _dithered.get_size() != Vector2(screen):
		var picture := Image.create(screen.x, screen.y, false, Image.FORMAT_RGBA8)
		for y in screen.y:
			for x in range(y % 2, screen.x, 2):
				picture.set_pixel(x, y, Palette.GRAPHITE)
		_dithered = ImageTexture.create_from_image(picture)
	draw_texture(_dithered, Vector2.ZERO)


var _dithered: ImageTexture


## The pause menu, and beside it the cards he's holding, to read but not to play. In the
## village there's no run, so no cards: the menu sits in the middle on its own.
func _draw_menu() -> void:
	var screen := get_viewport_rect().size
	var title := "Paused"
	var width := InterfaceArt.bold_width(title)
	for line in menu:
		width = maxi(width, PixelFont.width(line) + 14)
	var row := PixelFont.LINE_HEIGHT + 3
	var held_width := _held_width() if cat != null else 0.0
	# The menu and the cards beside it, as one pair in the middle: never the cards off on their own
	# at the screen's edge.
	var pair := width + 20 + (held_width + HELD_GAP if cat != null else 0.0)
	var box := Rect2(floorf((screen.x - pair) / 2.0), floorf(screen.y / 2.0 - (menu.size() * row + 24) / 2.0), width + 20, menu.size() * row + 28)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), title, Palette.PINK)
	for index in menu.size():
		var at := box.position + Vector2(6, 22 + index * row)
		if index == menu_choice:
			# The chosen row on pink, its text in graphite.
			draw_rect(Rect2(at - Vector2(0, 2), Vector2(box.size.x - 12, row)), Palette.PINK)
			PixelFont.draw(self, at + Vector2(2, 0), "→", Palette.GRAPHITE)
			PixelFont.draw(self, at + Vector2(12, 0), menu[index], Palette.GRAPHITE)
		else:
			PixelFont.draw(self, at + Vector2(12, 0), menu[index], Palette.OFF_WHITE)
	if cat != null:
		_draw_held(Vector2(box.end.x + HELD_GAP, box.position.y))


## Between the pause menu and the cards beside it, in pixels.
const HELD_GAP := 6.0


func _held_lines() -> Array[String]:
	var lines: Array[String] = []
	for offer: Array in cat.offers.slice(0, 3):
		for choice: Dictionary in offer:
			var card := Upgrades.describe(choice)
			lines.append("%s (%s): %s" % [card.name, Upgrades.RARITY_NAMES[choice.rarity].to_lower(), ", ".join(card.lines).to_lower()])
		lines.append("")
	if lines.is_empty():
		lines.append("None yet")
	else:
		lines[-1] = "Played in action, with %s, %s and %s" % [InputActions.words("pick_1"), InputActions.words("pick_2"), InputActions.words("pick_3")]
	return lines


func _held_width() -> float:
	var width := InterfaceArt.bold_width("Cards held: %d" % cat.offers.size())
	for line in _held_lines():
		width = maxi(width, PixelFont.width(line))
	return width + 20


func _draw_held(at: Vector2) -> void:
	var lines := _held_lines()
	var title := "Cards held: %d" % cat.offers.size()
	var box := Rect2(at, Vector2(_held_width(), lines.size() * PixelFont.LINE_HEIGHT + 28))
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), title, Palette.PINK)
	for index in lines.size():
		PixelFont.draw(self, box.position + Vector2(10, 22 + index * PixelFont.LINE_HEIGHT), lines[index], Palette.OFF_WHITE)


## The settings page: each section's rows, the value on the right, a volume as a bar of ten. The
## chosen row is on pink, with the arrows that change it.
func _draw_settings() -> void:
	if not control_rows.is_empty():
		_draw_controls()
		return
	var screen := get_viewport_rect().size
	var row_height := PixelFont.LINE_HEIGHT + 2
	# Two columns, the way the settings fall: how it looks and sounds on the left, how it plays and
	# the rest on the right. One column grew taller than the screen. Up and down still go through
	# them in order, down the left and on down the right.
	var column_width := 236.0
	var gap := 8.0
	var spots: Array[Vector2] = []
	var headings: Array[Array] = []
	var heights := [0.0, 0.0]
	var column := 0
	var section := "none"
	for index in setting_rows.size():
		var row: Dictionary = setting_rows[index]
		if row.section == SECOND_COLUMN_FROM:
			column = 1
		if row.section != section:
			section = row.section
			heights[column] += 4
			if section != "":
				headings.append([column, heights[column], section.capitalize()])
				heights[column] += row_height
		spots.append(Vector2(column, heights[column]))
		heights[column] += row_height
	var width := column_width * 2.0 + gap
	var height := maxf(heights[0], heights[1]) + 30.0
	var box := Rect2(floorf((screen.x - width) / 2.0), floorf((screen.y - height) / 2.0) - 6, width, height)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), "Settings", Palette.PINK)
	var version := version_text()
	PixelFont.draw(self, Vector2(box.end.x - 10 - PixelFont.width(version), box.position.y + 7), version, Palette.SMOKE)
	var top := box.position.y + 24
	for heading: Array in headings:
		PixelFont.draw(self, Vector2(box.position.x + heading[0] * (column_width + gap) + 10, top + heading[1]), heading[2], Palette.PINK)
	for index in setting_rows.size():
		var row: Dictionary = setting_rows[index]
		var left: float = box.position.x + spots[index].x * (column_width + gap)
		var y: float = top + spots[index].y
		var chosen := index == setting_choice
		var ink := Palette.GRAPHITE if chosen else Palette.OFF_WHITE
		if chosen:
			draw_rect(Rect2(left + 6, y - 2, column_width - 8, row_height), Palette.PINK)
		PixelFont.draw(self, Vector2(left + 16, y), row.name, ink)
		var right := left + column_width - 8
		if row.volume >= 0:
			var bar_x: float = right - 10 * 6 - (12 if chosen else 0)
			for step in 10:
				var filled: bool = step < int(row.volume)
				draw_rect(Rect2(bar_x + step * 6, y + 1, 4, 5), (Palette.GRAPHITE if chosen else Palette.LEAF_LIGHT) if filled else (Palette.PANEL_LIGHT if not chosen else Palette.SMOKE))
			if chosen:
				PixelFont.draw(self, Vector2(bar_x - 10, y), "←", ink)
				PixelFont.draw(self, Vector2(right - 7, y), "→", ink)
		elif row.value != "":
			var value: String = ("← %s →" % row.value) if chosen and not row.get("action", false) else String(row.value)
			PixelFont.draw(self, Vector2(right - PixelFont.width(value), y), value, ink)
	var keys: Array[String] = [InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_horizontal"), "change", InputActions.prompt("menu_back"), "back"]
	var line_width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - line_width) / 2.0), box.end.y + 6), keys)


## The keys and buttons page: each action, its key, and its button as the gamepad in hand prints it.
## The one chosen is lit; waiting on a key or a button, it says so at the foot.
func _draw_controls() -> void:
	var screen := get_viewport_rect().size
	var row_height := 12.0
	var name_width := 150.0
	var column_width := 84.0
	var width := 20.0 + name_width + column_width * 2.0
	var height := 36.0 + control_rows.size() * row_height + 18.0
	var box := Rect2(floorf((screen.x - width) / 2.0), floorf((screen.y - height) / 2.0) - 6, width, height)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), "Keys and buttons", Palette.PINK)
	var family: String = control_rows[0].family
	var columns: Array[float] = [box.position.x + 10 + name_width, box.position.x + 10 + name_width + column_width]
	PixelFont.draw(self, Vector2(columns[0], box.position.y + 21), "Keyboard", Palette.PINK)
	PixelFont.draw(self, Vector2(columns[1], box.position.y + 21), {"xbox": "Xbox", "playstation": "PlayStation", "nintendo": "Nintendo"}.get(family, "Gamepad"), Palette.PINK)
	var top := box.position.y + 35
	for index in control_rows.size():
		var row: Dictionary = control_rows[index]
		var y := top + index * row_height
		var chosen := index == control_choice
		var bound := not (row.key as String).is_empty() or not (row.button as String).is_empty()
		if chosen and not bound:
			draw_rect(Rect2(box.position.x + 6, y - 2, name_width, row_height), Palette.PINK)
		PixelFont.draw(self, Vector2(box.position.x + 14, y), row.name, Palette.GRAPHITE if chosen and not bound else Palette.OFF_WHITE)
		if not bound:
			continue
		for column in 2:
			var label: String = row.key if column == 0 else row.button
			var at := Vector2(columns[column], y - 2)
			if chosen and column == control_column:
				draw_rect(Rect2(at - Vector2(3, 1), Vector2(column_width - 6, row_height)), Palette.PINK)
				if not listening.is_empty():
					PixelFont.draw(self, at + Vector2(0, 2), "...", Palette.GRAPHITE)
					continue
			if label.is_empty():
				PixelFont.draw(self, at + Vector2(0, 2), "None", Palette.GRAPHITE if chosen and column == control_column else Palette.SMOKE)
			else:
				InterfaceArt.key_cap(self, at, label)
	var note := control_note
	if not listening.is_empty():
		var waiting_on: String = control_rows[control_choice].name
		note = ("Press a key for %s. Esc leaves it as it was." if control_column == 0 else "Press a button for %s. Start leaves it as it was.") % waiting_on.to_lower()
	if not note.is_empty():
		PixelFont.draw(self, Vector2(floorf(box.position.x + (box.size.x - PixelFont.width(note)) / 2.0), box.end.y - 15), note, Palette.BRASS_LIGHT)
	var keys: Array[String] = [InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_horizontal"), "keyboard or gamepad", InputActions.prompt("menu_choose"), "change", InputActions.prompt("menu_back"), "back"]
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - InterfaceArt.key_line_width(keys)) / 2.0), box.end.y + 6), keys)


## The join page's letters, centered under a point: the one chosen lit, on a gamepad. Returns
## where they end, down the screen.
func _draw_letter_grid(top_center: Vector2) -> float:
	var cell := Vector2(15, 13)
	var widths: Array[float] = []
	for row: Array in letter_grid:
		var row_width := 0.0
		for letter: String in row:
			row_width += maxf(cell.x, PixelFont.width(letter) + 8) + 2
		widths.append(row_width - 2)
	var box := Rect2(floorf(top_center.x - widths.max() / 2.0) - 6, top_center.y, widths.max() + 12, letter_grid.size() * (cell.y + 2) + 10)
	InterfaceArt.panel(self, box)
	for y in letter_grid.size():
		var x := floorf(top_center.x - widths[y] / 2.0)
		for column in letter_grid[y].size():
			var letter: String = letter_grid[y][column]
			var size := Vector2(maxf(cell.x, PixelFont.width(letter) + 8), cell.y)
			var spot := Rect2(Vector2(x, box.position.y + 5 + y * (cell.y + 2)), size)
			var chosen := letter_choice == Vector2i(column, y)
			draw_rect(spot, Palette.PINK if chosen else Palette.PANEL_LIGHT)
			PixelFont.draw(self, spot.position + Vector2(floorf((size.x - PixelFont.width(letter)) / 2.0), 2), letter, Palette.GRAPHITE if chosen else Palette.OFF_WHITE)
			x += size.x + 2
	return box.end.y


## The settings' first section in the right-hand column.
const SECOND_COLUMN_FROM := "gameplay"


## The title: the game's name over the clearing, and its choices.
func _draw_title() -> void:
	var screen := get_viewport_rect().size
	var heading := "Felterra"
	var line := "A crew of cats against giants"
	var row := PixelFont.LINE_HEIGHT + 3
	var width := maxf(InterfaceArt.logo_width() + 16, PixelFont.width(line) + 24)
	for choice in menu:
		width = maxf(width, PixelFont.width(choice) + 40)
	var height := 22 + menu.size() * row + 10
	var box := Rect2(floorf((screen.x - width) / 2.0), floorf(screen.y * 0.52 - height / 2.0), width, height)
	if not setting_rows.is_empty():
		return
	if cover:
		_draw_cover(screen, heading, line)
		return
	# The name stands over the panel on its own, drawn large; the world's name small above it.
	var center := box.position.x + box.size.x / 2.0
	var logo_at := Vector2(floorf(center - InterfaceArt.logo_width() / 2.0), box.position.y - InterfaceArt.LOGO_HEIGHT - 10)
	var heading_at := Vector2(floorf(center - PixelFont.width(heading) / 2.0), logo_at.y - PixelFont.LINE_HEIGHT - 3)
	PixelFont.draw(self, heading_at + Vector2(1, 1), heading, Palette.GRAPHITE)
	PixelFont.draw(self, heading_at, heading, Palette.OFF_WHITE)
	InterfaceArt.logo(self, logo_at)
	InterfaceArt.panel(self, box)
	PixelFont.draw(self, Vector2(floorf(center - PixelFont.width(line) / 2.0), box.position.y + 7), line, Palette.SMOKE)
	_draw_choices(Vector2(box.position.x + 6, box.position.y + 22), box.size.x - 12)
	var keys: Array[String] = [InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_choose"), "take"]
	var keys_y := box.end.y + 6
	# Joining, on a gamepad: the letters to type the code with, under the code.
	if not letter_grid.is_empty():
		keys_y = _draw_letter_grid(Vector2(center, box.end.y + 6)) + 6
		if letter_choice.x >= 0:
			keys = [InputActions.prompt("menu_all"), "choose", InputActions.prompt("menu_choose"), "type", InputActions.prompt("menu_back"), "back"]
	var keys_width := InterfaceArt.key_line_width(keys)
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - keys_width) / 2.0), keys_y), keys)
	_draw_version()


## For a picture of the game to show elsewhere (Discord's cover image, say): the title with only
## its name and its line, over the forest path, no menu, keys or version.
var cover := false


func _draw_cover(screen: Vector2, heading: String, line: String) -> void:
	var logo_at := Vector2(floorf((screen.x - InterfaceArt.logo_width()) / 2.0), floorf(screen.y * 0.3))
	var heading_at := Vector2(floorf((screen.x - PixelFont.width(heading)) / 2.0), logo_at.y - PixelFont.LINE_HEIGHT - 3)
	PixelFont.draw(self, heading_at + Vector2(1, 1), heading, Palette.GRAPHITE)
	PixelFont.draw(self, heading_at, heading, Palette.OFF_WHITE)
	InterfaceArt.logo(self, logo_at)
	var line_at := Vector2(floorf((screen.x - PixelFont.width(line)) / 2.0), logo_at.y + InterfaceArt.LOGO_HEIGHT + 8)
	PixelFont.draw(self, line_at + Vector2(1, 1), line, Palette.GRAPHITE)
	PixelFont.draw(self, line_at, line, Palette.OFF_WHITE)


## Which version this is, small in the bottom corner: what a report of something going wrong
## should say it was played on.
func _draw_version() -> void:
	var screen := get_viewport_rect().size
	var version := version_text()
	PixelFont.draw(self, Vector2(screen.x - PixelFont.width(version) - 6, screen.y - PixelFont.LINE_HEIGHT - 3), version, Palette.SMOKE)


## The game's version, as players see it: "Version 0.0.2".
static func version_text() -> String:
	return "Version %s" % ProjectSettings.get_setting("application/config/version", "")


## How the run went, what beat the best, and where to go from here.
func _draw_summary() -> void:
	var screen := get_viewport_rect().size
	# What he brings home, first, apart from how the run went.
	var brought := [
		["rescued", "Cats rescued", str(summary.get("rescued", 0))],
		["salvage", "Salvage", str(summary.get("salvage", 0))],
	]
	if summary.has("offerings"):
		brought.append(["offerings", "Offerings", str(summary.offerings)])
	# What freeing the area taught him, the first time.
	var learned: Array = summary.get("learned", [])
	if not learned.is_empty():
		brought.append(["learned", "To learn at home", ", ".join(learned)])
	var went := [
		["time", "Survived", "%d:%02d" % [int(summary.get("time", 0.0)) / 60, int(summary.get("time", 0.0)) % 60]],
		["level", "Level reached", str(summary.get("level", 1))],
		["kills", "Kills", str(summary.get("kills", 0))],
		["giants", "Giants felled", str(summary.get("giants", 0))],
		["machines", "Machines broken", str(summary.get("machines", 0))],
	]
	var sections := [["Brought home", brought], ["How it went", went]]
	# What did the damage: the top few, by their share.
	if cat != null:
		var damage: Array = []
		for entry in damage_rows(cat, summary.get("time", 0.0)).slice(0, 4):
			damage.append(["", entry.name, "%s  %d%%" % [amount(entry.damage), roundi(entry.share * 100.0)]])
		if not damage.is_empty():
			sections.append(["Damage dealt", damage])
	var row_height := PixelFont.LINE_HEIGHT + 2
	var width := 260.0
	# What the old cats say, under the numbers: its name, and what's said, wrapped to the panel.
	var saying: Dictionary = summary.get("saying", {})
	var said: Array[String] = wrapped(saying.get("text", ""), width - 20) if not saying.is_empty() else ([] as Array[String])
	# The heading, each section's heading and rows and a gap, the choices, and the margin below.
	var height := 26 + 8 + menu.size() * (PixelFont.LINE_HEIGHT + 3) + 2
	if not said.is_empty():
		height += (said.size() + 1) * PixelFont.LINE_HEIGHT + 8
	for section: Array in sections:
		height += ((section[1] as Array).size() + 1) * row_height + 6
	var box := Rect2(floorf((screen.x - width) / 2.0), floorf((screen.y - height) / 2.0), width, height)
	InterfaceArt.panel(self, box)
	var freed: String = summary.get("freed", "")
	var heading := "The crew's down" if summary.get("crew", false) else "He's down"
	InterfaceArt.bold(self, box.position + Vector2(10, 7), ("Freed: " + freed) if not freed.is_empty() else heading, Palette.LEAF_LIGHT if not freed.is_empty() else Palette.PINK)
	var y := box.position.y + 26
	var rows: Array = []
	for section: Array in sections:
		if not rows.is_empty():
			y += 6
		InterfaceArt.bold(self, Vector2(box.position.x + 10, y), section[0], Palette.BRASS_LIGHT)
		y += row_height
		rows = section[1]
		y = _draw_summary_rows(rows, box, y, row_height)
	if not said.is_empty():
		y += 6
		draw_rect(Rect2(box.position.x + 6, y - 2, box.size.x - 12, 1), Palette.PANEL_LIGHT)
		y += 2
		InterfaceArt.bold(self, Vector2(box.position.x + 10, y), "The old cats say: %s" % (saying.title as String).to_lower(), Palette.BRASS_LIGHT)
		y += PixelFont.LINE_HEIGHT
		for line in said:
			PixelFont.draw(self, Vector2(box.position.x + 10, y), line, Palette.CREAM)
			y += PixelFont.LINE_HEIGHT
	_draw_choices(Vector2(box.position.x + 6, y + 8), box.size.x - 12)


## A section of the summary's rows, each a name and its number, a new best marked; returns where
## the next goes.
func _draw_summary_rows(rows: Array, box: Rect2, top: float, row_height: float) -> float:
	var y := top
	for row: Array in rows:
		PixelFont.draw(self, Vector2(box.position.x + 14, y), row[1], Palette.OFF_WHITE)
		var value: String = row[2]
		var right := box.end.x - 14
		if row[0] in beaten:
			# A new best, marked in words as well as color.
			var mark := "New best"
			PixelFont.draw(self, Vector2(right - PixelFont.width(value) - PixelFont.width(mark) - 8, y), mark, Palette.PINK)
		InterfaceArt.bold(self, Vector2(right - InterfaceArt.bold_width(value), y), value, Palette.LEAF_LIGHT if row[0] in beaten else Palette.OFF_WHITE)
		y += row_height
	return y


## What R does to the hand: the first draw's own redraw, free, or the run's rerolls, counted.
static func reroll_text(of: Cat) -> String:
	if of.weapons.is_empty() and of.first_redraws > 0:
		return "draw again, free"
	return "reroll (%d)" % of.rerolls


## What a source of damage is called: a weapon or support by its name, the rest by what it is.
static func source_name(key: String) -> String:
	if Upgrades.WEAPON_NAMES.has(key):
		return Upgrades.WEAPON_NAMES[key]
	if Upgrades.SUPPORT.has(key):
		return Upgrades.SUPPORT[key].name
	if Upgrades.MUTATIONS.has(key):
		return Upgrades.MUTATIONS[key].name
	return SOURCE_NAMES.get(key, key.capitalize())


## His damage this run, by what did it, the most first: {name, damage, share of all of it, damage
## a second over the run, kills}. A weapon he holds goes by the nickname it's earned.
static func damage_rows(of: Cat, seconds: float) -> Array[Dictionary]:
	var titles := {}
	for weapon in of.weapons:
		if Upgrades.WEAPON_NAMES.has(weapon.name):
			titles[weapon.name] = Upgrades.title_of(weapon)
	var total := 0.0
	for key: String in of.dealt:
		total += of.dealt[key]
	var keys: Array = of.dealt.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return of.dealt[a] > of.dealt[b])
	var rows: Array[Dictionary] = []
	for key: String in keys:
		var damage: float = of.dealt[key]
		rows.append({"name": titles.get(key, source_name(key)), "damage": damage, "share": damage / total if total > 0.0 else 0.0,
			"per_second": damage / maxf(seconds, 1.0), "kills": of.finished.get(key, 0)})
	return rows


## A number of damage as it's read: whole, with a thousands mark past a thousand.
static func amount(value: float) -> String:
	var whole := roundi(value)
	return "%d,%03d" % [whole / 1000, whole % 1000] if whole >= 1000 else str(whole)


## The report open over the menu: the damage table or the run history.
func _draw_report() -> void:
	if report == "damage":
		_draw_damage_table()
	else:
		_draw_history()


## What each thing he fights with has done this run: its damage, its share, its damage a second,
## and what it finished off. Read it to see what's carrying the run.
func _draw_damage_table() -> void:
	var screen := get_viewport_rect().size
	var rows := damage_rows(cat, arena.time) if cat != null and arena != null else []
	var shown := mini(rows.size(), 12)
	var row := PixelFont.LINE_HEIGHT + 3
	var box := Rect2(floorf((screen.x - 380) / 2.0), floorf((screen.y - (52 + maxi(shown, 1) * row)) / 2.0), 380, 52 + maxi(shown, 1) * row)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), "Damage dealt", Palette.PINK)
	var time := "over %d:%02d" % [int(arena.time) / 60, int(arena.time) % 60] if arena != null else ""
	PixelFont.draw(self, Vector2(box.end.x - 10 - PixelFont.width(time), box.position.y + 7), time, Palette.SMOKE)
	var columns := [["", 10.0], ["Damage", 200.0], ["Share", 250.0], ["A second", 310.0], ["Kills", 370.0]]
	var y := box.position.y + 24
	for column: Array in columns:
		if column[0] != "":
			PixelFont.draw(self, Vector2(box.position.x + column[1] - PixelFont.width(column[0]), y), column[0], Palette.SMOKE)
	y += row
	if rows.is_empty():
		PixelFont.draw(self, Vector2(box.position.x + 10, y), "Nothing hit yet", Palette.SMOKE)
	for index in shown:
		var entry: Dictionary = rows[index]
		var cells := [entry.name, amount(entry.damage), "%d%%" % roundi(entry.share * 100.0), "%.1f" % entry.per_second, str(entry.kills)]
		# The share as a bar under the name, so the biggest reads at a glance.
		draw_rect(Rect2(box.position.x + 10, y + PixelFont.LINE_HEIGHT, roundf(120.0 * entry.share), 1), Palette.PINK)
		PixelFont.draw(self, Vector2(box.position.x + 10, y), cells[0], Palette.OFF_WHITE)
		for column in range(1, 5):
			var x: float = box.position.x + columns[column][1]
			PixelFont.draw(self, Vector2(x - PixelFont.width(cells[column]), y), cells[column], Palette.OFF_WHITE if column != 2 else Palette.LEAF_LIGHT)
		y += row
	var keys: Array[String] = [InputActions.prompt("menu_back"), "back"]
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - InterfaceArt.key_line_width(keys)) / 2.0), box.end.y + 6), keys)


## The runs before, newest first, one a row; the chosen one set out below: what he took, and what
## each thing did.
func _draw_history() -> void:
	var screen := get_viewport_rect().size
	var row := PixelFont.LINE_HEIGHT + 3
	var shown := mini(history.size(), 10)
	var box := Rect2(floorf((screen.x - 420) / 2.0), 14, 420, 316)
	InterfaceArt.panel(self, box)
	InterfaceArt.bold(self, box.position + Vector2(10, 7), "Run history", Palette.PINK)
	var count := ("1 run" if history.size() == 1 else "%d runs" % history.size()) if not history.is_empty() else ""
	PixelFont.draw(self, Vector2(box.end.x - 10 - PixelFont.width(count), box.position.y + 7), count, Palette.SMOKE)
	var y := box.position.y + 24
	if history.is_empty():
		PixelFont.draw(self, Vector2(box.position.x + 10, y), "No runs yet. Every run you finish is kept here.", Palette.SMOKE)
	var first := clampi(history_choice - shown / 2, 0, maxi(history.size() - shown, 0))
	for index in range(first, first + shown):
		var run: Dictionary = history[index]
		var chosen := index == history_choice
		if chosen:
			draw_rect(Rect2(box.position.x + 6, y - 2, box.size.x - 12, row), Palette.PINK)
		var ink := Palette.GRAPHITE if chosen else Palette.OFF_WHITE
		var where: String = run.where + (" (crew)" if run.get("crew", false) else "") + (", freed" if run.get("freed", false) else "")
		PixelFont.draw(self, Vector2(box.position.x + 12, y), where, ink)
		var numbers := "%d:%02d   level %d   %d kills" % [int(run.time) / 60, int(run.time) % 60, run.level, run.kills]
		PixelFont.draw(self, Vector2(box.end.x - 12 - PixelFont.width(numbers), y), numbers, ink)
		y += row
	if history.is_empty():
		return
	# The chosen run, set out.
	var run: Dictionary = history[history_choice]
	y = box.position.y + 24 + 10 * row + 6
	draw_rect(Rect2(box.position.x + 6, y - 3, box.size.x - 12, 1), Palette.PANEL_LIGHT)
	# Kept as they were called: an older run's by id, a newer one's with its nicknames.
	var weapons: Array = (run.get("weapons", []) as Array).map(func(name: String) -> String: return source_name(name) if Upgrades.WEAPON_NAMES.has(name) else name)
	var gear: Array = (run.get("gear", []) as Array).map(func(id: String) -> String: return Upgrades.GEAR[id].name if Upgrades.GEAR.has(id) else id)
	var x := box.position.x + 12
	for line: String in wrapped("Took: " + ", ".join(weapons) + (("; wore " + ", ".join(gear)) if not gear.is_empty() else ""), box.size.x - 24).slice(0, 2):
		PixelFont.draw(self, Vector2(x, y), line, Palette.CREAM)
		y += PixelFont.LINE_HEIGHT
	y += 3
	var damage: Dictionary = run.get("damage", {})
	var total := 0.0
	for key: String in damage:
		total += float(damage[key])
	for key: String in damage:
		var share := float(damage[key]) / total if total > 0.0 else 0.0
		draw_rect(Rect2(x, y + PixelFont.LINE_HEIGHT, roundf(120.0 * share), 1), Palette.PINK)
		PixelFont.draw(self, Vector2(x, y), source_name(key), Palette.OFF_WHITE)
		var numbers := "%s   %d%%" % [amount(float(damage[key])), roundi(share * 100.0)]
		PixelFont.draw(self, Vector2(box.end.x - 12 - PixelFont.width(numbers), y), numbers, Palette.LEAF_LIGHT)
		y += PixelFont.LINE_HEIGHT + 2
	var keys: Array[String] = [InputActions.prompt("menu_vertical"), "choose", InputActions.prompt("menu_back"), "back"]
	InterfaceArt.key_line(self, Vector2(floorf((screen.x - InterfaceArt.key_line_width(keys)) / 2.0), box.end.y + 6), keys)


## A page's choices, the chosen one on pink with graphite text.
func _draw_choices(at: Vector2, width: float) -> void:
	var row := PixelFont.LINE_HEIGHT + 3
	for index in menu.size():
		var spot := at + Vector2(0, index * row)
		if index == menu_choice:
			draw_rect(Rect2(spot - Vector2(0, 2), Vector2(width, row)), Palette.PINK)
			PixelFont.draw(self, spot + Vector2(4, 0), "→", Palette.GRAPHITE)
			PixelFont.draw(self, spot + Vector2(14, 0), menu[index], Palette.GRAPHITE)
		else:
			PixelFont.draw(self, spot + Vector2(14, 0), menu[index], Palette.OFF_WHITE)


## Each ally's own panel, down the sides: their health, and before the run what they choose
## from, or in it, the cards their oldest offer holds, on their own gamepad's buttons.
func _draw_allies() -> void:
	var screen := get_viewport_rect().size
	# Allies online have screens of their own: only those here on this one get a panel.
	var here := allies.filter(func(ally: Dictionary) -> bool: return not ally.has("peer"))
	for index in here.size():
		var ally: Dictionary = here[index]
		var ally_cat: Cat = ally.cat
		var color: Color = Palette.PLAYERS[ally_cat.player]
		var lines: Array[Array] = []
		if not ally.get("ready", true):
			# Their coat, then in: their weapon comes with their first level-up hand.
			lines.append([InputActions.prompt("move", InputActions.pad_family()), (ally.coat as String).capitalize() + " coat"])
			lines.append([InputActions.prompt("dodge", InputActions.pad_family()), "come in"])
			lines.append([InputActions.prompt("banish", InputActions.pad_family()), "leave"])
		elif not ally_cat.alive():
			lines.append(["", "Down: %d s" % ceili(ally_cat.down_for)])
			lines.append(["", "Stand by them!"])
		elif not ally_cat.offers.is_empty():
			var offer: Array = ally_cat.offers[0]
			var buttons: Array = [1, 2, 3].map(func(pick: int) -> String: return InputActions.prompt("pick_%d" % pick, InputActions.pad_family()))
			for choice_index in offer.size():
				var card := Upgrades.describe(offer[choice_index])
				lines.append([buttons[choice_index], card.name, offer[choice_index].rarity])
			lines.append([InputActions.prompt("reroll", InputActions.pad_family()), reroll_text(ally_cat)])
			lines.append([InputActions.prompt("read_cards", InputActions.pad_family()), "the whole cards"])
			if ally_cat.offers.size() > 1:
				lines.append(["", "%d more held" % (ally_cat.offers.size() - 1)])
		var width := 128.0
		var height := 22.0 + lines.size() * 12.0
		# Down the left under his panel, and down the right under the score.
		var left := index % 2 == 0
		var above := 66.0 if left else 26.0
		for earlier in range(index % 2, index, 2):
			above += 22.0 + 12.0 * 6
		var box := Rect2(4.0 if left else screen.x - width - 4.0, above, width, height)
		InterfaceArt.panel(self, box)
		var x := box.position.x + 5
		var y := box.position.y + 5
		InterfaceArt.bold(self, Vector2(x, y - 1), "Ally %d" % ally_cat.player, color)
		var sturdy := ally_cat.health > 1000.0
		InterfaceArt.icon(self, Vector2(x + 40, y), "health", Palette.SCARF_RED)
		if health_shown == "number":
			PixelFont.draw(self, Vector2(x + 50, y - 1), "Sturdy" if sturdy else health_text(ally_cat.health, ally_cat.max_health, "/"), Palette.OFF_WHITE)
		else:
			InterfaceArt.bar(self, Rect2(x + 50, y + 1, box.size.x - 60, 5), 1.0 if sturdy else ally_cat.health / ally_cat.max_health, Palette.SCARF_RED)
		y += 14
		for line in lines:
			var text_x := x
			if not (line[0] as String).is_empty():
				text_x += InterfaceArt.key_cap(self, Vector2(x, y - 2), line[0]) + 3
			var text_color: Color = CARD_FRAMES[line[2]] if line.size() > 2 else Palette.OFF_WHITE
			PixelFont.draw(self, Vector2(text_x, y - 1), line[1], text_color)
			y += 12


## An ally holding Back reads their oldest offer whole: the same three cards as his, across the
## middle of the screen under their name, keyed to their own gamepad's buttons.
func _draw_ally_cards() -> void:
	var screen := get_viewport_rect().size
	for ally in allies:
		var ally_cat: Cat = ally.cat
		if not ally.get("reading", false) or ally_cat.offers.is_empty():
			continue
		var offer: Array = ally_cat.offers[0]
		var gap := 8.0
		var total := offer.size() * CARD_SIZE.x + (offer.size() - 1) * gap
		var frame := Rect2(floorf((screen.x - total) / 2.0) - 8, floorf(screen.y / 2.0 - CARD_SIZE.y / 2.0) - 30, total + 16, CARD_SIZE.y + 38)
		InterfaceArt.panel(self, frame)
		var title := "Ally %d's cards" % ally_cat.player
		InterfaceArt.bold(self, Vector2(floorf((screen.x - InterfaceArt.bold_width(title)) / 2.0), frame.position.y + 6), title, Palette.PLAYERS[ally_cat.player])
		var buttons: Array = [1, 2, 3].map(func(pick: int) -> String: return InputActions.prompt("pick_%d" % pick, InputActions.pad_family()))
		for index in offer.size():
			var choice: Dictionary = offer[index]
			_draw_card(Rect2(frame.position.x + 8 + index * (CARD_SIZE.x + gap), frame.position.y + 22, CARD_SIZE.x, CARD_SIZE.y), buttons[index], choice.rarity, Upgrades.describe(choice))
		# One ally's cards at a time: whoever holds Back first.
		return


## How playing online is going, in the bottom left, wherever he is.
func _draw_online_status() -> void:
	if online_status.is_empty():
		return
	var screen := get_viewport_rect().size
	var box := Rect2(4, screen.y - 22, PixelFont.width(online_status) + 12, 18)
	InterfaceArt.panel(self, box)
	PixelFont.draw(self, box.position + Vector2(6, 4), online_status, Palette.OFF_WHITE)


func screen_size() -> Vector2:
	return get_viewport_rect().size
