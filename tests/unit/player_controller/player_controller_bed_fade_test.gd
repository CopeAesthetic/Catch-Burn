extends GdUnitTestSuite
## Player Controller rule 22 and AC-40: lie_down and get_up play the placeholder_fade_s fade (0.5 s,
## to black and back), and the placement happens once, at black, so the camera never moves while
## the screen is not black.

const TOTAL := 0.5


func test_the_fade_goes_to_black_at_half_and_back_by_the_end() -> void:
	# Arrange
	var f := BedFade.new()
	f.start(TOTAL, func() -> void: pass)
	# Act / Assert: 0.5 s to black and back, a triangle
	assert_float(f.step(0.125)).is_equal_approx(0.5, 0.0001)
	assert_float(f.step(0.125)).is_equal_approx(1.0, 0.0001)
	assert_float(f.step(0.125)).is_equal_approx(0.5, 0.0001)
	assert_float(f.step(0.125)).is_equal_approx(0.0, 0.0001)
	assert_bool(f.busy()).is_false()


func test_the_placement_runs_once_at_black_and_not_before() -> void:
	# Arrange
	var f := BedFade.new()
	var calls: Array[float] = []
	f.start(TOTAL, func() -> void: calls.append(f.alpha()))
	# Act: frames of 0.1 s; black is crossed in the third
	f.step(0.1)
	f.step(0.1)
	assert_array(calls).is_empty()
	f.step(0.1)
	f.step(0.1)
	f.step(0.1)
	f.step(0.1)
	# Assert: once, with the screen black
	assert_array(calls).contains_exactly([1.0])


func test_one_long_frame_places_on_black_and_the_next_ends_it() -> void:
	# Arrange: a hitch longer than the whole fade
	var f := BedFade.new()
	var calls := [0]
	f.start(TOTAL, func() -> void: calls[0] += 1)
	# Act / Assert: the hitch frame places and is drawn black (the placement is never seen)
	assert_float(f.step(2.0)).is_equal(1.0)
	assert_int(calls[0]).is_equal(1)
	assert_bool(f.busy()).is_true()
	# Act / Assert: the next long frame finishes the fade-up
	assert_float(f.step(2.0)).is_equal(0.0)
	assert_int(calls[0]).is_equal(1)
	assert_bool(f.busy()).is_false()


func test_busy_from_start_until_the_end_and_cancel_stops_it_unapplied() -> void:
	# Arrange
	var f := BedFade.new()
	var calls := [0]
	assert_bool(f.busy()).is_false()
	f.start(TOTAL, func() -> void: calls[0] += 1)
	assert_bool(f.busy()).is_true()
	f.step(0.1)
	# Act: another placement (the overnight's wake) takes over
	f.cancel()
	# Assert
	assert_bool(f.busy()).is_false()
	assert_float(f.alpha()).is_equal(0.0)
	assert_float(f.step(0.5)).is_equal(0.0)
	assert_int(calls[0]).is_equal(0)
