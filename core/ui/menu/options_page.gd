class_name OptionsPage
extends MenuList
## The options. It shows the values it is given and tells what was chosen.

signal language_chosen(language: String)
signal minimap_chosen(is_shown: bool)
signal picture_detail_chosen(detail: float)
signal full_screen_chosen(is_on: bool)

const LANGUAGES: Array[String] = ["hr", "en"]
## Languages are written in their own language, so everyone finds theirs.
const LANGUAGE_NAMES: Array[String] = ["Hrvatski", "English"]
const DETAILS: Array[float] = [0.5, 0.75, 1.0]
const DETAIL_NAMES: Array[String] = ["Low", "Medium", "High"]
const OFF_AND_ON: Array[String] = ["Off", "On"]

@onready var _language: OptionRow = $Language
@onready var _minimap: OptionRow = $Minimap
@onready var _picture_detail: OptionRow = $PictureDetail
@onready var _full_screen: OptionRow = $FullScreen


func _ready() -> void:
	super()
	_language.value_chosen.connect(_on_language_chosen)
	_minimap.value_chosen.connect(_on_minimap_chosen)
	_picture_detail.value_chosen.connect(_on_picture_detail_chosen)
	_full_screen.value_chosen.connect(_on_full_screen_chosen)


func show_options(language: String, shows_minimap: bool, picture_detail: float) -> void:
	_language.show_values(LANGUAGE_NAMES, LANGUAGES.find(language))
	_minimap.show_values(OFF_AND_ON, int(shows_minimap))
	_picture_detail.show_values(DETAIL_NAMES, _nearest_detail(picture_detail))


func show_full_screen(is_available: bool, is_on: bool) -> void:
	_full_screen.visible = is_available
	_full_screen.show_values(OFF_AND_ON, int(is_on))


func _nearest_detail(picture_detail: float) -> int:
	var nearest := 0
	for index in DETAILS.size():
		if absf(DETAILS[index] - picture_detail) < absf(DETAILS[nearest] - picture_detail):
			nearest = index
	return nearest


func _on_language_chosen(index: int) -> void:
	language_chosen.emit(LANGUAGES[index])


func _on_minimap_chosen(index: int) -> void:
	minimap_chosen.emit(index == 1)


func _on_picture_detail_chosen(index: int) -> void:
	picture_detail_chosen.emit(DETAILS[index])


func _on_full_screen_chosen(index: int) -> void:
	full_screen_chosen.emit(index == 1)
