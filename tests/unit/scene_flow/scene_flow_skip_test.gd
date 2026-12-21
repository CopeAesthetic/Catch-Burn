extends GdUnitTestSuite
## Scene Flow rule 8: a hold of interact skips the kayak cutscenes; a hold carried in does not.


func test_fresh_hold_accumulates_to_the_skip() -> void:
	# Arrange
	var t := 0.0
	# Act: 0.7 s of a fresh hold at 0.1 s steps
	for i in 7:
		t = SceneFlow.skip_step(t, true, true, 0.1)
	# Assert
	assert_float(t).is_greater_equal(0.6)


func test_carried_in_hold_never_skips() -> void:
	# Arrange
	var t := 0.0
	# Act: held throughout, but never pressed during the transition
	for i in 20:
		t = SceneFlow.skip_step(t, false, true, 0.1)
	# Assert
	assert_float(t).is_equal(0.0)


func test_releasing_resets_the_hold() -> void:
	# Arrange
	var t := SceneFlow.skip_step(0.0, true, true, 0.5)
	# Act
	t = SceneFlow.skip_step(t, true, false, 0.1)
	# Assert
	assert_float(t).is_equal(0.0)


func test_only_the_kayak_ritual_is_skippable() -> void:
	# Arrange / Act / Assert
	assert_bool(SceneFlow.skippable(&"push_off")).is_true()
	assert_bool(SceneFlow.skippable(&"climb_out")).is_true()
	assert_bool(SceneFlow.skippable(&"overnight")).is_false()
