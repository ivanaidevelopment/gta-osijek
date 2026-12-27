extends UnitTest
## Reading content files into typed classes.


func test_text_follows_the_game_language() -> void:
	var text := LocalizedText.from_dictionary({"hr": "Kava", "en": "Coffee"})
	var language_before := TranslationServer.get_locale()
	TranslationServer.set_locale("hr")
	expect_equal(text.current(), "Kava", "Croatian")
	TranslationServer.set_locale("en")
	expect_equal(text.current(), "Coffee", "English")
	TranslationServer.set_locale(language_before)


func test_optional_step_fields_have_defaults() -> void:
	var step := MissionStepData.from_dictionary(
		{"type": "go_to", "target": [3, -4], "text": {"hr": "Idi", "en": "Go"}}
	)
	expect_equal(step.type, MissionStepData.Type.GO_TO, "type")
	expect_equal(step.target, Vector2(3, -4), "target")
	expect(not step.has_time_limit(), "a step without time_limit must have no limit")
	expect(step.spoken_lines.is_empty(), "a step without say must be silent")


func test_part_stands_on_its_bottom() -> void:
	var part := PlacePartData.from_dictionary(
		{"shape": "box", "size": [2, 3, 4], "at": [1, 5, 0], "color": "#ffffff"}
	)
	expect_equal(part.center_transform().origin, Vector3(1, 6.5, 0), "middle of the part")
	expect(part.is_solid, "parts must be solid by default")


func test_kvart_points_become_city_points() -> void:
	var library := ContentLibrary.new()
	library.kvarts["a"] = KvartData.from_dictionary(
		{"id": "a", "origin": [100, -50]}, "res://city/a"
	)
	expect_equal(library.to_city("a", Vector2(1, 2)), Vector3(101, 0, -48), "city point")


func test_project_content_loads() -> void:
	var library := ContentLibrary.load_from_project()
	expect(library.kvarts.has("jug2"), "Jug 2 must load")
	expect(not library.missions.is_empty(), "at least one mission must load")
