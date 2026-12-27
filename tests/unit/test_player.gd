extends UnitTest
## How the player moves, looks and is followed.


func test_movement_fits_the_speed() -> void:
	expect_equal(PlayerLook.movement_for(Vector3.ZERO, true), &"idle", "standing")
	for movement: StringName in [&"walk", &"run", &"sprint"]:
		var velocity := Vector3.FORWARD * PlayerLook.MOVEMENTS[movement]
		expect_equal(PlayerLook.movement_for(velocity, true), movement, "at its own speed")


func test_movement_in_the_air() -> void:
	expect_equal(PlayerLook.movement_for(Vector3.UP, false), &"jump", "going up")
	expect_equal(PlayerLook.movement_for(Vector3.DOWN, false), &"fall", "coming down")


func test_feet_match_the_speeds_of_the_player() -> void:
	expect_equal(PlayerLook.MOVEMENTS[&"walk"], Player.WALK_SPEED, "walk")
	expect_equal(PlayerLook.MOVEMENTS[&"run"], Player.SPEED, "run")
	expect_equal(PlayerLook.MOVEMENTS[&"sprint"], Player.SPRINT_SPEED, "sprint")


func test_camera_swings_behind_the_player() -> void:
	expect(FollowCamera.swing(0.0, Vector3.LEFT) > 0.0, "going left must turn it left")
	expect(FollowCamera.swing(0.0, Vector3.RIGHT) < 0.0, "going right must turn it right")
	expect(is_zero_approx(FollowCamera.swing(0.0, Vector3.BACK)), "coming closer must not turn it")


func test_the_players_model_has_every_movement() -> void:
	var character := ContentLibrary.load_from_project().player_character()
	var model: PackedScene = load(character.scene_path)
	var body := model.instantiate()
	var animations: AnimationPlayer = body.get_node("AnimationPlayer")
	for movement in PlayerLook.MOVEMENTS:
		expect(animations.has_animation(movement), "the model has no movement %s" % movement)
	body.free()
