extends SceneTree
## Runs every unit test, and checks that every script in the project compiles.
## Run: godot --headless --script tests/run_unit_tests.gd

const TEST_FOLDER := "res://tests/unit"
const SCRIPT_FOLDERS: Array[String] = ["res://core", "res://tests", "res://tools"]

var _problems: Array[String] = []
var _test_count := 0


func _initialize() -> void:
	for folder in SCRIPT_FOLDERS:
		_check_scripts(folder)
	for file in DirAccess.get_files_at(TEST_FOLDER):
		if file.begins_with("test_") and file.get_extension() == "gd":
			_run_tests(TEST_FOLDER.path_join(file))
	for problem in _problems:
		printerr("UNIT TEST PROBLEM ", problem)
	if _problems.is_empty():
		print("UNIT_TESTS_OK ", _test_count)
	quit(0 if _problems.is_empty() else 1)


func _check_scripts(folder: String) -> void:
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() != "gd":
			continue
		var script: GDScript = load(folder.path_join(file))
		if script == null or not script.can_instantiate():
			_problems.append(folder.path_join(file) + " does not compile")
	for subfolder in DirAccess.get_directories_at(folder):
		_check_scripts(folder.path_join(subfolder))


func _run_tests(path: String) -> void:
	var script: GDScript = load(path)
	if script == null or not script.can_instantiate():
		return
	for method in script.get_script_method_list():
		var method_name: String = method["name"]
		if not method_name.begins_with("test_"):
			continue
		var test: UnitTest = script.new()
		test.call(method_name)
		_test_count += 1
		for problem in test.problems:
			_problems.append("%s, %s: %s" % [path.get_file(), method_name, problem])
