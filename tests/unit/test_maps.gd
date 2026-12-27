extends UnitTest
## Finding places on the maps.


func test_photo_puts_city_points_in_the_right_place() -> void:
	var photo := CityPhoto.new()
	photo.size = Vector2i(400, 200)
	photo.middle = Vector2(100, 50)
	photo.meters_high = 100.0
	expect_equal(photo.to_picture(Vector2(100, 50)), Vector2(200, 100), "the middle")
	expect_equal(photo.to_picture(Vector2(110, 40)), Vector2(220, 80), "10 m east and north")
	photo.free()


func test_nearest_kvart_is_found() -> void:
	var library := ContentLibrary.new()
	expect(library.nearest_kvart(Vector3.ZERO) == null, "no kvarts, no name")
	library.kvarts["a"] = KvartData.from_dictionary({"id": "a", "origin": [0, 0]}, "")
	library.kvarts["b"] = KvartData.from_dictionary(
		{"id": "b", "name": "Be", "origin": [100, 0]}, ""
	)
	expect_equal(library.nearest_kvart(Vector3(40, 0, 0)).id, "a", "near a")
	expect_equal(library.nearest_kvart(Vector3(60, 0, 0)).display_name, "Be", "near b")
