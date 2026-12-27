class_name LocalizedText
extends RefCounted
## A text from a content file, written in Croatian and English.

var croatian := ""
var english := ""


static func from_dictionary(data: Dictionary) -> LocalizedText:
	var text := LocalizedText.new()
	text.croatian = data.get("hr", "")
	text.english = data.get("en", "")
	return text


static func list_from_array(data: Array) -> Array[LocalizedText]:
	var texts: Array[LocalizedText] = []
	for line: Dictionary in data:
		texts.append(from_dictionary(line))
	return texts


## The text in the language the game is running in.
func current() -> String:
	return croatian if TranslationServer.get_locale().begins_with("hr") else english
