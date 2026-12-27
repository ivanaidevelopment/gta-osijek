class_name GameLanguage
extends RefCounted
## Picks Croatian or English from the language of the player's device.

const CROATIAN := "hr"
const ENGLISH := "en"
## People with these languages read Croatian more easily than English.
const READS_CROATIAN: Array[String] = ["hr", "bs", "sr"]


static func apply_device_language() -> void:
	var speaks_croatian := OS.get_locale_language() in READS_CROATIAN
	TranslationServer.set_locale(CROATIAN if speaks_croatian else ENGLISH)
