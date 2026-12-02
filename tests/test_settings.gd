extends TestCase
## Settings: they keep their defaults, step within their limits, and come back from the file
## they're saved in, even an older or hand-edited one.

const TEST_PATH := "user://test_settings.cfg"


func test_settings_come_back_as_they_were_saved() -> void:
	var settings := Settings.new()
	settings.set_value("audio", "music", 3)
	settings.set_value("gameplay", "aim", "crowd")
	settings.set_value("gameplay", "blood", false)
	check(settings.save(TEST_PATH), "couldn't save")
	var loaded := Settings.new()
	loaded.load_from(TEST_PATH)
	check(loaded.get_value("audio", "music") == 3, "music came back as %s" % loaded.get_value("audio", "music"))
	check(loaded.get_value("gameplay", "aim") == "crowd", "aim came back as %s" % loaded.get_value("gameplay", "aim"))
	check(loaded.get_value("gameplay", "blood") == false, "blood came back on")
	DirAccess.remove_absolute(TEST_PATH)


func test_a_missing_or_wrong_setting_keeps_its_default() -> void:
	var file := ConfigFile.new()
	file.set_value("audio", "music", "loud")
	file.save(TEST_PATH)
	var loaded := Settings.new()
	loaded.load_from(TEST_PATH)
	check(loaded.get_value("audio", "music") == Settings.DEFAULTS.audio.music, "a word for a volume was taken")
	check(loaded.get_value("graphics", "vsync") == Settings.DEFAULTS.graphics.vsync, "a missing setting lost its default")
	DirAccess.remove_absolute(TEST_PATH)


func test_steps_stay_within_their_limits() -> void:
	var settings := Settings.new()
	for step in 20:
		settings.step("audio", "effects", 1)
	check(settings.get_value("audio", "effects") == 10, "a volume went past 10")
	for step in 20:
		settings.step("audio", "effects", -1)
	check(settings.get_value("audio", "effects") == 0, "a volume went below 0")
	for step in 10:
		settings.step("graphics", "window_scale", 1)
	check(settings.get_value("graphics", "window_scale") == Settings.WINDOW_SCALES[-1], "the window grew past its largest")
	var aim: String = settings.get_value("gameplay", "aim")
	for step in Settings.AIM_MODES.size():
		settings.step("gameplay", "aim", 1)
	check(settings.get_value("gameplay", "aim") == aim, "aim didn't come round")
	settings.step("gameplay", "blood", 1)
	check(settings.get_value("gameplay", "blood") == false, "blood didn't switch off")
	for step in 10:
		settings.step("graphics", "fallen", -1)
	check(settings.get_value("graphics", "fallen") == 0, "fewer than none of the fallen were left lying")
	for step in 10:
		settings.step("graphics", "fallen", 1)
	check(settings.get_value("graphics", "fallen") == Arena.MOST_FALLEN, "more of the fallen were left lying than there can be")

	for step in Settings.HEALTH_SHOWN.size():
		check(settings.get_value("graphics", "health") == Settings.HEALTH_SHOWN[step], "health shown went %s, out of turn" % settings.get_value("graphics", "health"))
		settings.step("graphics", "health", 1)
	check(settings.get_value("graphics", "health") == "both", "health shown didn't come round")


func test_a_way_of_showing_health_off_the_list_goes_back_to_its_default() -> void:
	var file := ConfigFile.new()
	file.set_value("graphics", "health", "hearts")
	file.save(TEST_PATH)
	var settings := Settings.new()
	settings.load_from(TEST_PATH)
	check(settings.get_value("graphics", "health") == "both", "health shown loaded as %s" % settings.get_value("graphics", "health"))
	DirAccess.remove_absolute(TEST_PATH)


func test_a_count_of_the_fallen_off_the_list_goes_back_to_its_default() -> void:
	var file := ConfigFile.new()
	file.set_value("graphics", "fallen", 451)
	file.save(TEST_PATH)
	var settings := Settings.new()
	settings.load_from(TEST_PATH)
	DirAccess.remove_absolute(TEST_PATH)
	check(settings.get_value("graphics", "fallen") == Settings.DEFAULTS.graphics.fallen, "451 of the fallen were kept lying")


func test_a_volume_of_nothing_is_silence() -> void:
	check(Settings.volume_db(0) <= -79.0, "volume 0 is %.1f decibels" % Settings.volume_db(0))
	check(is_equal_approx(Settings.volume_db(10), 0.0), "volume 10 is %.1f decibels" % Settings.volume_db(10))
	check(Settings.volume_db(5) < 0.0 and Settings.volume_db(5) > -10.0, "volume 5 is %.1f decibels" % Settings.volume_db(5))


func test_the_audio_buses_exist() -> void:
	Settings.ensure_buses()
	for bus in Settings.BUSES:
		check(AudioServer.get_bus_index(bus) != -1, "no %s bus" % bus)


func test_the_game_shows_the_version_it_is() -> void:
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	check(not version.is_empty(), "the project has no version")
	check(Overlay.version_text() == "Version " + version, "the game shows %s, not version %s" % [Overlay.version_text(), version])


## Every topic on the privacy page fits under its list, whole.
func test_the_privacy_page_says_each_thing_in_full() -> void:
	for topic: Array in preload("res://game/main.gd").PRIVACY:
		var lines := Overlay.wrapped(topic[1], 320 - 24)
		check(lines.size() <= Overlay.BOOK_LINES, "\"%s\" takes %d lines of %d" % [topic[0], lines.size(), Overlay.BOOK_LINES])


func test_story_speed_steps_from_slow_to_fast_and_stops_there() -> void:
	var settings := Settings.new()
	check(settings.story_pace() == 1.0, "the story starts at %.1f of its pace" % settings.story_pace())
	for step in 4:
		settings.step("gameplay", "story_speed", 1)
	check(settings.get_value("gameplay", "story_speed") == "fast", "past fast, the story went %s" % settings.get_value("gameplay", "story_speed"))
	for step in 4:
		settings.step("gameplay", "story_speed", -1)
	check(settings.get_value("gameplay", "story_speed") == "slow", "past slow, the story went %s" % settings.get_value("gameplay", "story_speed"))
	check(settings.story_pace() < 1.0, "slow is %.1f of the pace" % settings.story_pace())


func test_a_story_speed_off_the_list_goes_back_to_its_default() -> void:
	var file := ConfigFile.new()
	file.set_value("gameplay", "story_speed", "ludicrous")
	file.save(TEST_PATH)
	var settings := Settings.new()
	settings.load_from(TEST_PATH)
	DirAccess.remove_absolute(TEST_PATH)
	check(settings.get_value("gameplay", "story_speed") == Settings.DEFAULTS.gameplay.story_speed, "the story kept the speed 'ludicrous'")


func test_another_window_pauses_the_run_and_leaves_the_sound_on_unless_asked() -> void:
	var settings := Settings.new()
	check(settings.get_value("gameplay", "pause_away") == true, "a run plays on in another window")
	check(settings.get_value("audio", "mute_away") == false, "the sound stops in another window")


func test_a_handheld_starts_with_fewer_of_the_fallen_lying() -> void:
	var had := OS.get_environment("SteamDeck")
	OS.set_environment("SteamDeck", "1")
	var settings := Settings.new()
	settings.load_from("user://no_such_settings.cfg")
	if had.is_empty():
		OS.unset_environment("SteamDeck")
	else:
		OS.set_environment("SteamDeck", had)
	check(settings.get_value("graphics", "fallen") == Settings.HANDHELD_FALLEN, "a handheld started with %d of the fallen" % settings.get_value("graphics", "fallen"))
	check(Settings.HANDHELD_FALLEN in Settings.FALLEN, "the handheld's count isn't one the settings page offers")
	check(settings.get_value("graphics", "full_screen") == true, "a handheld started in a window")
