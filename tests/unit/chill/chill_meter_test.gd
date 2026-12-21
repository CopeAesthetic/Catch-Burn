extends GdUnitTestSuite
## Chill Meter & Smoking rule 9 (the full window and the extra hit) and Formula 3 (the meter step):
## YAK LOCKED, then the window, then the drain, each consuming what is left of the step.

const FULL_HOLD_S := 5.0
const DRAIN := 0.5


static func _state(meter: float, yak: float = 0.0, window: float = 0.0) -> Dictionary:
	return {"meter": meter, "yak": yak, "window": window}


func test_a_hit_that_fills_the_meter_opens_the_window() -> void:
	# Arrange (Formula 1 example: Top Shelf with the Beaker Bong, 52 a hit)
	var s := _state(52.0)
	# Act
	var extra := ChillMeterSmoking.apply_hit(s, 52.0, FULL_HOLD_S)
	# Assert
	assert_bool(extra).is_false()
	assert_float(float(s["meter"])).is_equal(100.0)
	assert_float(float(s["window"])).is_equal(FULL_HOLD_S)


func test_the_window_holds_the_meter_full_so_the_next_hit_is_the_extra_hit() -> void:
	# Arrange: full, then the 0.6 s hit gap passes
	var s := _state(100.0, 0.0, FULL_HOLD_S)
	ChillMeterSmoking.step_meter(s, 0.6, DRAIN)
	# Act
	var extra := ChillMeterSmoking.apply_hit(s, 13.0, FULL_HOLD_S)
	# Assert (rule 9): no drain while the window runs; the hit is the extra hit and adds nothing
	assert_float(float(s["meter"])).is_equal(100.0)
	assert_bool(extra).is_true()


func test_after_the_window_the_meter_drains_with_the_leftover_time() -> void:
	# Arrange
	var s := _state(100.0, 0.0, 0.5)
	# Act: a 2.5 s step, 0.5 s of window then 2 s of drain
	ChillMeterSmoking.step_meter(s, 2.5, DRAIN)
	# Assert (Formula 3)
	assert_float(float(s["window"])).is_equal(0.0)
	assert_float(float(s["meter"])).is_equal_approx(99.0, 0.0001)
	assert_bool(ChillMeterSmoking.apply_hit(s, 13.0, FULL_HOLD_S)).is_false()


func test_yak_locked_holds_full_then_ends_with_no_window() -> void:
	# Arrange
	var s := _state(100.0, 60.0, 0.0)
	# Act / Assert (rule 10): held at 100 for 60 s
	assert_bool(ChillMeterSmoking.step_meter(s, 59.0, DRAIN)).is_false()
	assert_float(float(s["meter"])).is_equal(100.0)
	assert_bool(ChillMeterSmoking.step_meter(s, 3.0, DRAIN)).is_true()
	assert_float(float(s["meter"])).is_equal_approx(99.0, 0.0001)
	assert_float(float(s["window"])).is_equal(0.0)
	# A hit at 99 starts a new window; it is not an extra hit
	assert_bool(ChillMeterSmoking.apply_hit(s, 13.0, FULL_HOLD_S)).is_false()
	assert_float(float(s["window"])).is_equal(FULL_HOLD_S)


func test_top_shelf_example_three_hits_then_156_s_to_sober() -> void:
	# Arrange (Formula 3 example: Top Shelf 26 with the One Hitter, three hits to 78)
	var s := _state(0.0)
	for i in 3:
		ChillMeterSmoking.apply_hit(s, 26.0, FULL_HOLD_S)
	# Act
	ChillMeterSmoking.step_meter(s, 155.9, DRAIN)
	var before := float(s["meter"])
	ChillMeterSmoking.step_meter(s, 0.2, DRAIN)
	# Assert
	assert_float(before).is_greater(0.0)
	assert_float(float(s["meter"])).is_equal(0.0)
