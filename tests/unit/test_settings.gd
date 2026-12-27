extends UnitTest
## The options that are kept on the player's device.

const PATH := "user://test_settings.cfg"


func test_settings_survive_a_restart() -> void:
	var settings := GameSettings.new()
	settings.language = "en" if settings.language == "hr" else "hr"
	settings.shows_minimap = false
	settings.picture_detail = 0.75
	settings.save_to(PATH)
	var loaded := GameSettings.load_from(PATH)
	expect_equal(loaded.language, settings.language, "language")
	expect_equal(loaded.shows_minimap, false, "minimap")
	expect_equal(loaded.picture_detail, 0.75, "picture detail")
	DirAccess.remove_absolute(PATH)


func test_impossible_settings_are_ignored() -> void:
	var file := ConfigFile.new()
	file.set_value(GameSettings.SECTION, "language", "klingon")
	file.set_value(GameSettings.SECTION, "picture_detail", -5)
	file.save(PATH)
	var loaded := GameSettings.load_from(PATH)
	expect(loaded.language in GameLanguage.ALL, "an unknown language must not be used")
	expect_equal(loaded.picture_detail, GameSettings.LOWEST_DETAIL, "picture detail")
	DirAccess.remove_absolute(PATH)


func test_missing_settings_use_defaults() -> void:
	var loaded := GameSettings.load_from("user://no_such_file.cfg")
	expect(loaded.shows_minimap, "the minimap must be on by default")
	expect_equal(loaded.picture_detail, GameSettings.FULL_DETAIL, "picture detail")
