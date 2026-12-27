class_name UnitTest
extends RefCounted
## Base of every unit test. Put tests in tests/unit/test_<topic>.gd, in
## functions that start with test_. tests/run_unit_tests.gd finds them.

var problems: Array[String] = []


func expect(condition: bool, message: String) -> void:
	if not condition:
		problems.append(message)


func expect_equal(actual: Variant, expected: Variant, message: String) -> void:
	var is_match: bool = actual == expected
	expect(is_match, "%s: expected %s, got %s" % [message, expected, actual])
