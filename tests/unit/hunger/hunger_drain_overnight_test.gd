extends GdUnitTestSuite
## Hunger, Munchies & Drunk Formula 2 (drain and fill) and Formula 4 (the overnight), with the GDD's
## starting values and worked examples.

const K := {"hunger_drain": 0.14, "munchies_fill": 0.22, "overnight_hunger_cost": 20.0,
	"overnight_hunger_floor": 12.0, "overnight_munchies_cost": 12.0}


func test_full_hunger_bar_lasts_714_seconds() -> void:
	# Arrange
	var h := 100.0
	# Act
	var at_713 := HungerMunchiesDrunk.bar_step(&"hunger", h, K, 713.0)
	var at_715 := HungerMunchiesDrunk.bar_step(&"hunger", h, K, 715.0)
	# Assert (100 / 0.14 = 714.3 s; never below 0)
	assert_float(at_713).is_greater(0.0)
	assert_float(at_715).is_equal(0.0)


func test_munchies_fill_to_80_point_5_by_midnight_and_cap_at_100() -> void:
	# Arrange (Formula 2 example: the Munchies run for the 366 s left of the day)
	var m := 0.0
	# Act
	var midnight := HungerMunchiesDrunk.bar_step(&"munchies", m, K, 366.0)
	var long := HungerMunchiesDrunk.bar_step(&"munchies", 90.0, K, 100.0)
	# Assert
	assert_float(midnight).is_equal_approx(80.52, 0.01)
	assert_float(long).is_equal(100.0)


func test_zero_dt_changes_nothing() -> void:
	# Arrange / Act / Assert (rule 3: no drain while paused, in a cutscene or loading)
	assert_float(HungerMunchiesDrunk.bar_step(&"hunger", 55.0, K, 0.0)).is_equal(55.0)
	assert_float(HungerMunchiesDrunk.bar_step(&"munchies", 55.0, K, 0.0)).is_equal(55.0)


func test_overnight_hunger_examples() -> void:
	# Arrange / Act / Assert (Formula 4 example: 55 -> 35, 25 -> 12 the floor, 8 stays 8)
	assert_float(HungerMunchiesDrunk.overnight(&"hunger", 55.0, K)).is_equal(35.0)
	assert_float(HungerMunchiesDrunk.overnight(&"hunger", 25.0, K)).is_equal(12.0)
	assert_float(HungerMunchiesDrunk.overnight(&"hunger", 8.0, K)).is_equal(8.0)


func test_overnight_munchies_examples() -> void:
	# Arrange / Act / Assert (85 -> 97, 95 -> 100; the night after 80.52 makes 92.52)
	assert_float(HungerMunchiesDrunk.overnight(&"munchies", 85.0, K)).is_equal(97.0)
	assert_float(HungerMunchiesDrunk.overnight(&"munchies", 95.0, K)).is_equal(100.0)
	assert_float(HungerMunchiesDrunk.overnight(&"munchies", 80.52, K)).is_equal_approx(92.52, 0.001)


func test_five_nights_bring_a_full_bar_to_the_floor() -> void:
	# Arrange (Formula 4: repeated sleep takes 5 nights to reach the floor)
	var h := 100.0
	# Act
	for i in 5:
		h = HungerMunchiesDrunk.overnight(&"hunger", h, K)
	# Assert
	assert_float(h).is_equal(12.0)
	assert_float(HungerMunchiesDrunk.overnight(&"hunger", 100.0 - 20.0 * 3, K)).is_greater(12.0)
