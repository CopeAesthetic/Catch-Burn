extends GdUnitTestSuite
## Day, Night & Sleep Formulas 1 and 2: the clock advance with its 0.1 s frame cap, night start
## and the load check on the phase order.

const KNOBS := {"day_length_s": 1080.0, "sunrise_hour": 6.0, "dawn_end_hour": 8.0, "dusk_start_hour": 19.0,
	"warn1_lead_s": 180.0, "warn2_lead_s": 60.0, "midnight_grace_s": 20.0, "new_game_hour": 7.0}


func test_clock_advances_one_game_minute_a_second_and_stops_at_midnight() -> void:
	# Arrange
	var rate := (24.0 - 6.0) / 1080.0
	var h := 6.0
	# Act: 540 s of running time in 0.05 s frames
	for i in 10800:
		h = DayNightSleep.advance(h, 0.05, rate)
	# Assert (Formula 1 example)
	assert_float(h).is_equal_approx(15.0, 0.0001)
	assert_float(DayNightSleep.advance(23.99, 0.1, 1.0)).is_equal(24.0)


func test_a_long_frame_counts_as_a_tenth_of_a_second() -> void:
	# Arrange / Act / Assert (Formula 1: dt capped at 0.1 s)
	assert_float(DayNightSleep.advance(10.0, 5.0, 1.0 / 60.0)).is_equal_approx(10.0 + 0.1 / 60.0, 0.000001)


func test_night_starts_at_the_first_warning() -> void:
	# Arrange
	var day: DayNightSleep = auto_free(DayNightSleep.new())
	day._k = KNOBS.duplicate()
	# Act / Assert (Formula 2 example)
	assert_float(day.night_start_hour()).is_equal_approx(21.0, 0.0001)
	day._k["day_length_s"] = 1440.0
	assert_float(day.night_start_hour()).is_equal_approx(21.75, 0.0001)


func test_phase_order_is_checked_naming_the_first_rule_broken() -> void:
	# Arrange: [key, value, named]
	var cases := [["dawn_end_hour", 19.5, "dawn_end_hour"], ["warn2_lead_s", 200.0, "warn2_lead_s"]]
	var ok := DataReport.new()
	assert_bool(DayNightSleep.check_order(KNOBS, ok)).is_true()
	for c: Array in cases:
		var k := KNOBS.duplicate()
		k[c[0]] = c[1]
		var r := DataReport.new()
		# Act
		DayNightSleep.check_order(k, r)
		# Assert
		assert_str(r.text()).contains(c[2])
	# 720 s with a 300 s warning puts night at 16.5, before dusk
	var k2 := KNOBS.duplicate()
	k2["day_length_s"] = 720.0
	k2["warn1_lead_s"] = 300.0
	var r2 := DataReport.new()
	DayNightSleep.check_order(k2, r2)
	assert_str(r2.text()).contains("dusk_start_hour")
