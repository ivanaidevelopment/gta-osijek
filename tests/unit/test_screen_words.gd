extends UnitTest
## Everything on the screen must also be written in Croatian.

const UI_FOLDER := "res://core/ui"
const CROATIAN := "res://core/ui/hr.po"
## Signs that are the same in every language.
const SIGNS: Array[String] = ["+", "–", "II"]


func test_words_in_scenes_have_croatian() -> void:
	var words := RegEx.create_from_string('(?m)^(?:text|words|tooltip_text) = "(.+)"$')
	_check_files(UI_FOLDER, "tscn", words)


func test_words_in_scripts_have_croatian() -> void:
	_check_files(UI_FOLDER, "gd", RegEx.create_from_string('\\btr\\("([^"]+)"\\)'))


func test_values_of_options_have_croatian() -> void:
	for word in OptionsPage.DETAIL_NAMES + OptionsPage.OFF_AND_ON:
		_check_word(word, "options_page.gd")


func test_actions_have_croatian() -> void:
	for action in InputMap.get_actions():
		if not action.begins_with(ControlsPage.BUILT_IN_PREFIX):
			_check_word(ControlsPage.name_of(action), "the controls page")


func _check_files(folder: String, extension: String, words: RegEx) -> void:
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() == extension:
			var source := FileAccess.get_file_as_string(folder.path_join(file))
			for found in words.search_all(source):
				_check_word(found.get_string(1), file)
	for subfolder in DirAccess.get_directories_at(folder):
		_check_files(folder.path_join(subfolder), extension, words)


func _check_word(word: String, where: String) -> void:
	var croatian: Translation = load(CROATIAN)
	if word not in SIGNS and croatian.get_message(word).is_empty():
		problems.append('"%s" in %s has no Croatian in hr.po' % [word, where])
