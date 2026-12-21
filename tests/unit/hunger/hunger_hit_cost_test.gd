extends GdUnitTestSuite
## Hunger, Munchies & Drunk Formula 1 (cost of a hit) and its load check.


func test_hit_cost_matches_the_gdd_table() -> void:
	# Arrange: [chill_gain, hunger cost, munchies cost] (Formula 1 table)
	var rows := [[0.5, 0.35, 0.5], [13.0, 9.1, 13.0], [26.0, 18.2, 26.0], [52.5, 36.75, 50.0], [105.0, 50.0, 50.0], [480.0, 50.0, 50.0]]
	for r: Array in rows:
		# Act / Assert
		assert_float(HungerMunchiesDrunk.hit_cost(r[0], 0.7, 50.0)).is_equal_approx(r[1], 0.0001)
		assert_float(HungerMunchiesDrunk.hit_cost(r[0], 1.0, 50.0)).is_equal_approx(r[2], 0.0001)


func test_munchies_may_not_be_the_cheaper_phase() -> void:
	# Arrange
	var ok := DataReport.new()
	var bad := DataReport.new()
	# Act
	HungerMunchiesDrunk.check({"hit_hunger_per_chill": 0.7, "hit_munchies_per_chill": 1.0}, ok)
	HungerMunchiesDrunk.check({"hit_hunger_per_chill": 0.7, "hit_munchies_per_chill": 0.5}, bad)
	# Assert
	assert_bool(ok.ok()).is_true()
	assert_str(bad.text()).contains("hit_munchies_per_chill")
