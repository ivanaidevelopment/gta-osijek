class_name ScreenMode
extends RefCounted
## Fills the whole screen with the game, where the device allows it.
## Browsers on iPhones, for example, do not.


static func can_be_full() -> bool:
	if OS.has_feature("web"):
		return JavaScriptBridge.eval("document.fullscreenEnabled === true") == true
	return DisplayServer.get_name() != "headless"


static func is_full() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN


static func make_full(is_wanted: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if is_wanted else DisplayServer.WINDOW_MODE_WINDOWED
	)
