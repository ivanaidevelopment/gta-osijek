class_name GameLanguage
extends RefCounted
## The two languages of the game, and which one fits the player's device.

const CROATIAN := "hr"
const ENGLISH := "en"
const ALL: Array[String] = [CROATIAN, ENGLISH]
## People with these languages read Croatian more easily than English.
const READS_CROATIAN: Array[String] = ["hr", "bs", "sr"]


static func of_device() -> String:
	return CROATIAN if OS.get_locale_language() in READS_CROATIAN else ENGLISH
