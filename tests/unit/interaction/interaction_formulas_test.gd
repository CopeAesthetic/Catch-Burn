extends GdUnitTestSuite
## Interaction Formula 1 (target cast with the held-target margin, rule 4) and Formula 2 (use
## lockout), with the GDD's worked examples.


func test_tackle_box_example_fresh_held_and_dropped() -> void:
	# Arrange: reach 2.0, radius 0.12, exit factor 1.1; t_hit = distance - 0.12
	# Act / Assert (Formula 1 example)
	assert_bool(Interaction.accepts(1.78, 0.12, 2.0, 1.1, false)).is_true()    # 1.9 m, fresh
	assert_bool(Interaction.accepts(1.98, 0.12, 2.0, 1.1, false)).is_false()   # 2.1 m, fresh: too far
	assert_bool(Interaction.accepts(1.98, 0.12, 2.0, 1.1, true)).is_true()     # 2.1 m, held: kept
	assert_bool(Interaction.accepts(2.18, 0.12, 2.0, 1.1, true)).is_false()    # 2.3 m, held: dropped


func test_use_lockout_drops_a_quick_second_press() -> void:
	# Arrange / Act / Assert (Formula 2 example: used at 10.00 s, lockout 0.25 s)
	assert_bool(Interaction.use_allowed(10.0, -1.0, 0.25)).is_true()
	assert_bool(Interaction.use_allowed(10.1, 10.0, 0.25)).is_false()
	assert_bool(Interaction.use_allowed(10.3, 10.0, 0.25)).is_true()


func test_radius_over_a_quarter_of_reach_is_refused() -> void:
	# Arrange
	var bad := DataReport.new()
	var ok := DataReport.new()
	# Act
	Interaction.check({"reach_m": 1.0, "target_radius_m": 0.3}, bad)
	Interaction.check({"reach_m": 2.0, "target_radius_m": 0.12}, ok)
	# Assert
	assert_str(bad.text()).contains("target_radius_m")
	assert_bool(ok.ok()).is_true()
