class_name GameSettings
extends RefCounted
## What the player chose in the options. Kept on the player's own device.

const FILE_PATH := "user://settings.cfg"
const SECTION := "options"
const LOWEST_DETAIL := 0.5
const FULL_DETAIL := 1.0

var language := GameLanguage.of_device()
var shows_minimap := true
## How sharp the city is drawn, from LOWEST_DETAIL to FULL_DETAIL. Less is faster.
var picture_detail := FULL_DETAIL


## Anything missing from the file, or impossible, keeps its default.
static func load_from(path: String = FILE_PATH) -> GameSettings:
	var settings := GameSettings.new()
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return settings
	var saved_language := str(file.get_value(SECTION, "language", settings.language))
	if saved_language in GameLanguage.ALL:
		settings.language = saved_language
	settings.shows_minimap = file.get_value(SECTION, "shows_minimap", true) == true
	var saved_detail := str(file.get_value(SECTION, "picture_detail", FULL_DETAIL)).to_float()
	settings.picture_detail = clampf(saved_detail, LOWEST_DETAIL, FULL_DETAIL)
	return settings


func save_to(path: String = FILE_PATH) -> void:
	var file := ConfigFile.new()
	file.set_value(SECTION, "language", language)
	file.set_value(SECTION, "shows_minimap", shows_minimap)
	file.set_value(SECTION, "picture_detail", picture_detail)
	var result := file.save(path)
	if result != OK:
		push_warning("The options could not be saved: " + error_string(result))
