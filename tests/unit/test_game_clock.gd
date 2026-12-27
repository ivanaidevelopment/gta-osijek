extends UnitTest
## The time of day in the city.


func test_a_second_is_a_minute_and_midnight_starts_a_new_day() -> void:
	var clock := GameClock.new()
	var minutes: Array[int] = []
	clock.minute_passed.connect(minutes.append)
	clock._process(0.5)
	expect(minutes.is_empty(), "half a minute must not be announced")
	clock._process(0.6)
	expect_equal(minutes, [GameClock.START_MINUTE + 1] as Array[int], "announced minutes")
	clock._process(GameClock.MINUTES_PER_DAY)
	expect_equal(clock.minute_of_day(), GameClock.START_MINUTE + 1, "a day later")
	clock.free()
