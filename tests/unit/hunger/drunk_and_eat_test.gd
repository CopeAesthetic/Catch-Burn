extends GdUnitTestSuite
## Hunger, Munchies & Drunk Formula 3 (eating) and Formula 5 (Drunk and the blackout).


func test_nine_beers_leave_ninety() -> void:
	var d := 0.0
	for i in 9:
		var r := HungerMunchiesDrunk.drunk_after(d, 10.0)
		assert_bool(r["blackout"]).is_false()
		d = r["drunk"]
	assert_float(d).is_equal_approx(90.0, 1e-9)


func test_tenth_beer_blacks_out_and_resets() -> void:
	var r := HungerMunchiesDrunk.drunk_after(90.0, 10.0)
	assert_bool(r["blackout"]).is_true()
	assert_float(r["drunk"]).is_equal_approx(0.0, 1e-9)


func test_overshoot_is_not_carried() -> void:
	var r := HungerMunchiesDrunk.drunk_after(99.0, 33.0)
	assert_bool(r["blackout"]).is_true()
	assert_float(r["drunk"]).is_equal_approx(0.0, 1e-9)


func test_eat_in_hunger_phase_refills_capped() -> void:
	var r := HungerMunchiesDrunk.eat_effect(&"hunger", 80.0, 0.0, {"hunger": 45, "munchies": 45})
	assert_float(r["hunger"]).is_equal_approx(100.0, 1e-9)


func test_eat_clearing_munchies_sets_hunger_to_food_amount() -> void:
	var r := HungerMunchiesDrunk.eat_effect(&"munchies", 0.0, 30.0, {"hunger": 70, "munchies": 45})
	assert_str(String(r["phase"])).is_equal("hunger")
	assert_float(r["hunger"]).is_equal_approx(70.0, 1e-9)
	assert_float(r["munchies"]).is_equal_approx(0.0, 1e-9)


func test_eat_partial_munchies_stays_in_munchies() -> void:
	var r := HungerMunchiesDrunk.eat_effect(&"munchies", 0.0, 80.0, {"hunger": 10, "munchies": 25})
	assert_str(String(r["phase"])).is_equal("munchies")
	assert_float(r["munchies"]).is_equal_approx(55.0, 1e-9)
