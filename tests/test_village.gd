extends TestCase
## The village as a place: the cats he's rescued live in it, huts go up as more join, the houses
## are solid, a cutscene can walk him to a spot, and walking out on the path to the clearing is the
## way into a run.


func _rescued(count: int) -> Array:
	var cats: Array = []
	for index in count:
		cats.append({"name": Cage.NAMES[index % Cage.NAMES.size()], "coat": Cage.COATS[index % Cage.COATS.size()]})
	return cats


func test_the_cats_she_rescued_live_there() -> void:
	var map := VillageMap.new(_rescued(3))
	check(map.villagers.size() == 3, "%d villagers for 3 rescued" % map.villagers.size())
	check(map.villagers[1].coat == Cage.COATS[1] and map.names[1] == Cage.NAMES[1], "a villager came out in the wrong coat or name")
	for villager in map.villagers:
		check(villager.body.position.x > VillageMap.VILLAGE_FROM, "a villager lives out in the forest")


func test_everything_starts_in_ruins() -> void:
	var map := VillageMap.new()
	var ruins := map.buildings.filter(func(each: Dictionary) -> bool: return each.kind != "board")
	# All but the shrine, which isn't there at all until there's peace with the forest.
	check(ruins.size() == VillageMap.building_names().size() - 1, "%d buildings stand" % ruins.size())
	check(ruins.all(func(each: Dictionary) -> bool: return not each.restored), "something stood restored before anything was")


func test_restored_buildings_stand_restored() -> void:
	var map := VillageMap.new([], ["smithy", "hut_2"])
	var restored := map.buildings.filter(func(each: Dictionary) -> bool: return each.restored and each.kind != "board").map(func(each: Dictionary) -> String: return each.name)
	check(restored == ["smithy", "hut_2"], "restored: %s" % str(restored))


func test_what_is_restored_is_kept() -> void:
	var village := Village.new()
	village.restored.assign(["longhouse", "not_a_building"])
	var path := "user://test_village_restored.cfg"
	village.save(path)
	var loaded := Village.new()
	loaded.load_from(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	check(loaded.restored == ["longhouse"], "the village came back with %s restored" % str(loaded.restored))


func test_the_houses_are_solid() -> void:
	var map := VillageMap.new()
	map.cat.body.position = Vector2(VillageMap.LONGHOUSE.get_center().x, VillageMap.LONGHOUSE.end.y + 0.6)
	map.cat.steering = Vector2.UP
	for step in 120:
		map.step(Arena.STEP)
	check(not VillageMap.LONGHOUSE.has_point(map.cat.body.position), "he walked into the longhouse")


func test_in_the_forest_she_keeps_to_the_path() -> void:
	var map := VillageMap.new()
	map.cat.steering = Vector2.UP
	for step in 120:
		map.step(Arena.STEP)
	# Stopped right at the path's edge: meters on the map are only as exact as a float.
	check(map.cat.body.position.y >= VillageMap.PATH_TOP - 0.001, "he wandered off the path into the trees")


func test_a_cutscene_walks_her_there() -> void:
	var map := VillageMap.new()
	map.walk_to(VillageMap.HOME_SPOT)
	for step in 60 * 20:
		map.step(Arena.STEP)
	check(not map.walking() and map.cat.body.position.distance_to(VillageMap.HOME_SPOT) < 0.1, "he stopped at %s" % map.cat.body.position)


func test_with_nothing_to_tell_she_walks_in_at_her_full_pace() -> void:
	var map := VillageMap.new()
	map.stroll_speed = VillageMap.WALK_IN_SPEED
	map.walk_to(VillageMap.HOME_SPOT)
	var steps := 0
	while map.walking() and steps < 60 * 30:
		map.step(Arena.STEP)
		steps += 1
	var seconds := steps * Arena.STEP
	var at_full_pace := VillageMap.TITLE_SPOT.distance_to(VillageMap.HOME_SPOT) / Cat.SPEED
	check(seconds <= at_full_pace + 0.2, "the walk in took %.1f seconds, not %.1f" % [seconds, at_full_pace])


func test_the_path_out_starts_a_run() -> void:
	var map := VillageMap.new()
	map.cat.body.position = VillageMap.RETURN_SPOT
	check(not map.leaving(), "he was leaving from the middle of the village")
	map.cat.steering = Vector2.RIGHT
	for step in 120:
		map.step(Arena.STEP)
	check(map.leaving(), "he walked out along the path and never left")


func test_off_the_path_the_village_edge_is_a_wall() -> void:
	var map := VillageMap.new()
	map.cat.body.position = Vector2(VillageMap.SIZE.x - 1.0, 1.2)
	map.cat.steering = Vector2.RIGHT
	for step in 120:
		map.step(Arena.STEP)
	check(not map.leaving(), "he left the village through the trees")


func test_the_opening_is_remembered_once_told() -> void:
	var village := Village.new()
	village.intro_seen = true
	var path := "user://test_village_intro.cfg"
	village.save(path)
	var loaded := Village.new()
	loaded.load_from(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	check(loaded.intro_seen, "the opening would be told again")
	loaded.clear()
	check(not loaded.intro_seen, "a reset didn't bring the opening back")


func test_jogiboy_keeps_pace_with_tompel_without_stopping_and_starting() -> void:
	var map := VillageMap.new()
	map.cat.body.position = Vector2(14.0, 5.0)
	map.jogi.body.position = Vector2(13.0, 5.0)
	var stops := 0
	var was_moving := false
	for step in 60 * 5:
		map.cat.steering = Vector2.RIGHT
		map.step(Arena.STEP)
		var moving := map.jogi.body.velocity.length() > 0.1
		if step > 60 and was_moving and not moving:
			stops += 1
		was_moving = moving
	check(stops == 0, "Jogiboy stopped %d times while Tompel walked" % stops)
	check(map.cat.body.position.distance_to(map.jogi.body.position) < 1.5, "Jogiboy fell behind")
	for step in 90:
		map.cat.steering = Vector2.ZERO
		map.step(Arena.STEP)
	check(map.jogi.body.velocity.length() < 0.1, "Jogiboy kept going once Tompel stopped")


func test_left_standing_jogiboy_plays_then_comes_back() -> void:
	var map := VillageMap.new()
	map.cat.body.position = Vector2(20.0, 5.0)
	map.jogi.body.position = Vector2(19.2, 5.3)
	var played: Array[String] = []
	for step in 60 * 40:
		map.step(Arena.STEP)
		if not map.jogi_playing.is_empty() and not map.jogi_playing in played:
			played.append(map.jogi_playing)
	check(played.size() >= 2, "in forty seconds standing, Jogiboy only played at %s" % str(played))
	map.cat.steering = Vector2.RIGHT
	map.step(Arena.STEP)
	check(map.jogi_playing.is_empty(), "Jogiboy kept playing when Tompel set off")


func test_every_door_can_be_reached_from_the_road() -> void:
	var map := VillageMap.new()
	for building in map.buildings:
		var footprint: Rect2 = building.footprint
		var step := VillageMap.door_step(footprint)
		map.cat.body.position = step
		check(map.at_door() == building.name, "standing at the %s's door, he was at %s" % [building.name, map.at_door()])
		for solid in map._solid():
			check(not solid.grow(map.cat.body.radius).has_point(step), "the %s's door step is inside something" % building.name)
		# Below the road, the door faces it: the step is on the road's side.
		if footprint.position.y > VillageMap.PATH_BOTTOM and building.kind != "board":
			check(step.y < footprint.position.y, "the %s turns its back on the road" % building.name)


func test_villagers_never_get_stuck_going_about_their_day() -> void:
	var cats: Array = []
	for index in 9:
		cats.append({"name": Cage.NAMES[index], "coat": "gray"})
	var everything := ["home", "longhouse", "smithy", "watchtower", "market", "healer"]
	for index in VillageMap.HUTS.size():
		everything.append("hut_%d" % index)
	for seed_value in 3:
		var map := VillageMap.new(cats, everything, seed_value)
		map.cat.body.position = VillageMap.HOME_SPOT
		var marks: Array[Vector2] = []
		var going_to: Array[Vector2] = []
		var still := []
		for villager in map.villagers:
			marks.append(villager.body.position)
			going_to.append(Vector2.INF)
			still.append(0)
		# Looked at every two seconds: going the same place, far from it, and hardly moved, twice
		# running, is stuck.
		for step in 60 * 180:
			map.step(1.0 / 60.0)
			if step % 120 != 119:
				continue
			for index in map.villagers.size():
				var at := map.villagers[index].body.position
				var far := at.distance_to(map._amble_to[index]) > 0.6
				if far and at.distance_to(marks[index]) < 0.3 and map._amble_to[index] == going_to[index]:
					still[index] += 1
					check(still[index] < 2, "a villager got stuck at %s going to %s" % [at, map._amble_to[index]])
				else:
					still[index] = 0
				marks[index] = at
				going_to[index] = map._amble_to[index]


func test_he_can_set_out_down_the_forest_path_too() -> void:
	var map := VillageMap.new()
	map.cat.body.position = Vector2(VillageMap.EXIT_WEST - 0.2, 9.0)
	check(map.leaving() and map.leaving_west(), "walking off down the forest path didn't set him out")
	map.cat.body.position = Vector2(VillageMap.EXIT_WEST - 0.2, VillageMap.PATH_TOP - 0.5)
	check(not map.leaving(), "he set out through the trees beside the path")
	map.cat.body.position = Vector2(VillageMap.EXIT_WEST - 0.2, 9.0)
	map.see_off([], true)
	var time := 0.0
	while map.walking() and time < 10.0:
		map.step(Arena.STEP)
		time += Arena.STEP
	check(not map.walking() and map.cat.body.position.x < 0.0, "seen off west, he didn't walk on out of sight: at %s" % map.cat.body.position)


func test_held_for_the_opening_jogiboy_waits_then_trots_up() -> void:
	var map := VillageMap.new()
	map.cat.body.position = VillageMap.MEETING_SPOT
	var held_at := VillageMap.MEETING_SPOT + Vector2(-3.0, 0.0)
	map.jogi.body.position = held_at
	map.jogi_held = true
	for step in 60 * 2:
		map.step(Arena.STEP)
	check(map.jogi.body.position.distance_to(held_at) < 0.1, "Jogiboy came over before the story said he did")
	map.jogi_held = false
	for step in 60 * 4:
		map.step(Arena.STEP)
	check(map.cat.body.position.distance_to(map.jogi.body.position) < 1.5, "Jogiboy never came over once let go")


func test_jogiboy_leads_the_way_to_whats_new_and_waits() -> void:
	var map := VillageMap.new()
	map.cat.body.position = VillageMap.MEETING_SPOT
	map.jogi.body.position = VillageMap.MEETING_SPOT + Vector2(-0.8, 0.0)
	map.leads_to = VillageMap.door_step(VillageMap.SMITHY)
	for step in 60 * 3:
		map.step(Arena.STEP)
	check(map.jogi_leading, "Jogiboy didn't lead the way")
	var ahead := VillageMap.along_the_way(map.cat.body.position, map.leads_to, VillageMap.LEAD_AHEAD)
	check(map.jogi.body.position.distance_to(ahead) < 0.5, "Jogiboy wasn't waiting ahead on the way")
	check(map.jogi.body.position.distance_to(map.leads_to) < map.cat.body.position.distance_to(map.leads_to), "Jogiboy led the wrong way")


func test_walked_away_from_jogiboy_gives_up_and_comes_to_heel() -> void:
	var map := VillageMap.new()
	map.cat.body.position = VillageMap.MEETING_SPOT
	map.jogi.body.position = VillageMap.MEETING_SPOT
	map.leads_to = VillageMap.door_step(VillageMap.SMITHY)
	for step in 60 * 2:
		map.step(Arena.STEP)
	for step in 60 * 3:
		map.cat.steering = Vector2.LEFT
		map.step(Arena.STEP)
	check(not map.jogi_leading, "Jogiboy kept leading after Tompel went the other way")


func test_the_way_runs_along_the_road_and_never_past_where_its_going() -> void:
	var from := Vector2(14.0, 5.6)
	var to := Vector2(30.0, 12.6)
	var road := (VillageMap.PATH_TOP + VillageMap.PATH_BOTTOM) / 2.0
	check(absf(VillageMap.along_the_way(from, to, 8.0).y - road) < 0.01, "the way didn't keep to the road")
	check(VillageMap.along_the_way(from, to, 1000.0) == to, "the way ran past where it was going")


func test_waiting_ahead_jogiboy_barks_to_call_him_on() -> void:
	var map := VillageMap.new()
	map.cat.body.position = VillageMap.MEETING_SPOT
	map.jogi.body.position = VillageMap.MEETING_SPOT
	map.leads_to = VillageMap.door_step(VillageMap.SMITHY)
	for step in 60 * 6:
		map.step(Arena.STEP)
	check(map.jogi_barks >= 2, "Jogiboy waited ahead without barking for him")


func test_jogiboy_has_a_word_as_tompel_comes_up_and_calls_after_him_if_he_walks_off() -> void:
	var map := VillageMap.new()
	var spot := VillageMap.door_step(VillageMap.SMITHY)
	# Up from the road below the smithy; then standing at its door; then off back along the road.
	map.cat.body.position = Vector2(spot.x, 11.4)
	map.jogi.body.position = map.cat.body.position
	map.leads_to = spot
	var said: Array[String] = []
	var heard := 0
	var away := Vector2(14.0, 9.0)
	for step in 60 * 14:
		var toward := (spot if step < 60 * 9 else away) - map.cat.body.position
		map.cat.steering = toward.normalized() if (step < 60 * 4 or step >= 60 * 9) and toward.length() > 0.3 else Vector2.ZERO
		map.step(Arena.STEP)
		if map.jogi_moments != heard:
			heard = map.jogi_moments
			said.append(map.jogi_moment)
	check("nearing" in said, "Jogiboy said nothing as Tompel came up to the smithy: %s" % str(said))
	check("lingering" in said, "Jogiboy didn't nudge him, standing at the door: %s" % str(said))
	check("leaving" in said, "Jogiboy didn't call after him walking off: %s" % str(said))


func test_jogiboys_words_agree_with_whos_meant_and_start_with_capitals() -> void:
	for moment: String in ["nearing", "lingering", "leaving"]:
		for count in 12:
			var one := JogiboySays.line(moment, Village.TELLERS.elder, count)
			var two := JogiboySays.line(moment, Village.TELLERS.market, count)
			check(not one.contains("{") and not two.contains("{"), "a word was left unfilled: %s / %s" % [one, two])
			check(not one.contains(". the") and not one.contains("! the") and not one.begins_with("the"), "a sentence started small: %s" % one)
			check(not two.contains("Cream has") and not two.contains("Cream wants") and not two.contains("Cream is"), "Coffee and Cream were one cat: %s" % two)
	var lines := {}
	for count in 12:
		lines[JogiboySays.line("nearing", Village.TELLERS.smithy, count)] = true
	check(lines.size() >= 4, "Jogiboy said the same few things over and over")


func test_jogiboy_goes_round_a_house_to_follow() -> void:
	var map := VillageMap.new()
	# Tompel in front of the longhouse, walking off along it; Jogiboy behind it, the house between.
	map.cat.body.position = Vector2(VillageMap.LONGHOUSE.get_center().x, VillageMap.LONGHOUSE.end.y + 0.8)
	map.jogi.body.position = Vector2(VillageMap.LONGHOUSE.get_center().x, VillageMap.LONGHOUSE.position.y - 0.6)
	for step in 60 * 12:
		map.cat.steering = Vector2.RIGHT if step < 60 * 2 else Vector2.ZERO
		map.step(Arena.STEP)
	check(map.cat.body.position.distance_to(map.jogi.body.position) < 1.6, "Jogiboy never got round the longhouse: he's %.1f m off, at %s" % [map.cat.body.position.distance_to(map.jogi.body.position), map.jogi.body.position])


func test_everything_told_comes_back_from_the_file() -> void:
	var path := "user://test_village_told.cfg"
	var village := Village.new()
	village.told = Village.known_told()
	check(village.save(path), "couldn't save")
	var loaded := Village.new()
	loaded.load_from(path)
	for told in Village.known_told():
		check(told in loaded.told, "'%s' was told, and forgotten on loading" % told)
	check(("grove:" + (Areas.GROVES[0].id as String)) in loaded.told, "a grove's first line was forgotten on loading")
	check(Village.CREW_SMELLED in loaded.told, "Jogiboy smelling the plantation was forgotten on loading")
	DirAccess.remove_absolute(path)


func test_the_hard_hats_from_the_sawpits_go_on_whoever_has_no_hat() -> void:
	var rescued := _rescued(2) + [{"name": "Coffee", "coat": "black"}]
	var before := VillageMap.new(rescued)
	check(before.villagers.all(func(villager: Cat) -> bool: return villager.gear.get("head", "") != "hard_hat"), "hard hats were worn before the sawpits brought them home")
	var after := VillageMap.new(rescued, [], 39, true)
	check(after.villagers[0].gear.get("head", "") == "hard_hat" and after.villagers[1].gear.get("head", "") == "hard_hat", "the rescued didn't put the hard hats on")
	check(after.villagers[2].gear.get("head", "") == "peci", "Coffee's peci was swapped for a hard hat")
