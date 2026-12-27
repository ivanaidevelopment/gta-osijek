class_name ProjectPages
extends RefCounted
## The web pages next to the game, made from the files in web/.

const MAKE_WITH_AI := "ai.html"
const REQUESTS := "requests.html"


## The pages are only there when the game runs on its website.
static func are_available() -> bool:
	return OS.has_feature("web")


## Opens a page in a new tab, so the game stays as it is. If the browser
## blocks new tabs, the page opens in place of the game.
static func open(page: String) -> void:
	if are_available():
		JavaScriptBridge.eval("window.open('%s', '_blank') || location.assign('%s')" % [page, page])
