class_name PlayLink
extends RefCounted
## Reads the web address the game was opened with. Review links use it:
## ?mission=<id> starts next to that mission, ?kvart=<id> starts in that kvart.


static func mission_id() -> String:
	return _parameter("mission")


static func kvart_id() -> String:
	return _parameter("kvart")


static func _parameter(parameter_name: String) -> String:
	if not OS.has_feature("web"):
		return ""
	var script := "new URLSearchParams(location.search).get('%s') || ''" % parameter_name
	return str(JavaScriptBridge.eval(script))
