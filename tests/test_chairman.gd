extends TestCase
## The Chairman of the Free Float: he comes to a cleansed grove until he's beaten once, lays fire
## as he runs, calls torchbearers in, and stops to count his money, when hits land double.


func _grove(due := true) -> Arena:
	var arena := Arena.new()
	arena.begin_grove(7)
	arena.spawning = false
	arena.chairman_due = due
	var cat := arena.add_cat(arena.size / 2.0)
	cat.weapons.clear()
	cat.health = 1.0e6
	return arena


func _steps(arena: Arena, count: int) -> void:
	for index in count:
		arena.step()


func _chairman(arena: Arena) -> Creature:
	for creature in arena.creatures:
		if creature.kind == "chairman":
			return creature
	return null


func test_he_comes_once_the_grove_is_cleansed() -> void:
	var arena := _grove()
	_steps(arena, 60 * 2)
	check(_chairman(arena) == null, "the Chairman came before the grove was cleansed")
	arena._cleanse()
	arena.spawning = false
	_steps(arena, int(60 * (Arena.CHAIRMAN_AFTER + 1.0)))
	check(_chairman(arena) != null and arena.boss == _chairman(arena), "the grove was cleansed, and no Chairman came")


func test_he_does_not_come_once_beaten() -> void:
	var arena := _grove(false)
	arena._cleanse()
	arena.spawning = false
	_steps(arena, int(60 * (Arena.CHAIRMAN_AFTER + 1.0)))
	check(_chairman(arena) == null, "the Chairman came again, beaten already")


func test_beating_him_is_kept_and_the_run_goes_on() -> void:
	var arena := _grove()
	arena._cleanse()
	arena.spawning = false
	arena.boss_in = 1.0 / 60.0
	arena.step()
	var chairman := _chairman(arena)
	arena.strike(chairman, 1.0e6, Vector2.RIGHT, 0.0, 0.0, "round")
	arena.step()
	check(arena.chairman_beaten, "the Chairman went down, and it wasn't kept")
	check(arena.boss == null and not arena.over(), "the run ended with the Chairman")


func test_he_lays_fire_and_calls_torchbearers() -> void:
	var arena := _grove()
	var chairman := arena.add_creature(arena.size / 2.0 + Vector2(6.0, 0.0), "chairman")
	chairman.count_in = 100.0
	chairman.call_in = 0.0
	chairman.torch_in = 0.0
	_steps(arena, 60)
	check(arena.fires.any(func(fire: Dictionary) -> bool: return fire.get("lit_by_rats", false)), "he ran, and nothing burned behind him")
	check(arena.creatures.any(func(creature: Creature) -> bool: return creature.kind == "torchbearer"), "he called, and no torchbearers came")


func test_counting_his_money_he_stands_still_and_hits_land_double() -> void:
	var arena := _grove()
	var running := arena.add_creature(arena.size / 2.0 + Vector2(6.0, 0.0), "chairman")
	var counting := arena.add_creature(arena.size / 2.0 + Vector2(-6.0, 0.0), "chairman")
	running.count_in = 100.0
	running.call_in = 100.0
	counting.count_in = 0.0
	counting.call_in = 100.0
	arena.step()
	check(counting.state == Creature.State.COUNTING, "his time came, and he didn't stop to count")
	var fires := arena.fires.size()
	_steps(arena, 30)
	check(counting.body.velocity.length() < 0.1, "counting, he kept running")
	check(arena.fires.size() - fires <= 1, "counting, he kept laying fire")
	var whole: float = running.health
	arena.strike(running, 10.0, Vector2.RIGHT, 0.0, 0.0, "round")
	arena.strike(counting, 10.0, Vector2.RIGHT, 0.0, 0.0, "round")
	check(is_equal_approx(whole - running.health, 10.0), "a hit on him running didn't land plain")
	check(is_equal_approx(whole - counting.health, 20.0), "a hit on him counting didn't land double")
	_steps(arena, int(60 * Creature.KINDS.chairman.counts_for))
	check(counting.state == Creature.State.RUNNING, "he never stopped counting")


func test_beating_him_is_kept_across_saves_until_his_story_is_told() -> void:
	var path := "user://test_chairman_village.cfg"
	var village := Village.new()
	village.told.append(Village.CHAIRMAN_CAUGHT)
	check(village.save(path), "couldn't save")
	var loaded := Village.new()
	loaded.load_from(path)
	check(Village.CHAIRMAN_CAUGHT in loaded.told, "the Chairman beaten was lost on loading")
	check(not Village.CHAIRMAN in loaded.told, "his story was taken as told before it was")
	DirAccess.remove_absolute(path)


func test_a_crew_that_beat_him_takes_it_home_too() -> void:
	var arena := _grove()
	arena.chairman_beaten = true
	var guest := Village.new()
	guest.take_earnings(Village.earnings_of(arena))
	check(Village.CHAIRMAN_CAUGHT in guest.told, "a guest's village didn't keep the Chairman beaten")
	check(not Village.CHAIRMAN in guest.told, "his story was taken as told before the walk home")
