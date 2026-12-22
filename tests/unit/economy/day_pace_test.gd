extends GdUnitTestSuite
## The shipped tuning against the length of the day (Economy, Hunger and Day GDDs, owner change
## 2026-12-22). When day_length_s moves, these fail until prices and hunger are looked at again.

const SECONDS_PER_CATCH := 36.0   # Economy "The pace the prices are set against": 1080 s / 30
const SECONDS_PER_HIT := 26.0     # Chill Meter & Smoking Formula 3, holding Stoned
const GRAMS_PER_HIT := 0.1        # the One Hitter on flower
const AVERAGE_WEIGHT := 0.38      # Economy Formula 1's mean weight fraction


func _knobs(system: String, schema: KnobSchema) -> Dictionary:
	var report := DataReport.new()
	var k := DataReader.knobs(system, schema, report)
	assert_bool(report.ok()).is_true()
	return k


func _day_s() -> float:
	return float(_knobs("day_night_sleep", DayNightSleep.knob_schema())["day_length_s"])


func test_a_sober_day_earns_about_seventy_dollars() -> void:
	# Arrange
	var eco := _knobs("economy", Economy.knob_schema())
	# Act: a day of average Commons at full price, in cents
	var day := _day_s() / SECONDS_PER_CATCH * float(eco["base_price"][0]) * (1.0 + float(eco["weight_bonus"]) * AVERAGE_WEIGHT)
	# Assert (Economy Formula 4's table)
	assert_float(day).is_between(6500.0, 7700.0)


func test_a_full_day_of_reggie_is_under_two_thirds_of_a_sober_day() -> void:
	# Arrange
	var eco := _knobs("economy", Economy.knob_schema())
	# Act
	var weed := _day_s() / SECONDS_PER_HIT * GRAMS_PER_HIT * float(eco["gram_price"][0])
	# Assert (a real choice, never a wall: 55 to 67% of $70)
	assert_float(weed / 7000.0).is_between(0.5, 0.67)


func test_an_idle_hunger_bar_lasts_two_thirds_of_a_day() -> void:
	# Arrange
	var k := _knobs("hunger_munchies_drunk", HungerMunchiesDrunk.knob_schema())
	# Act / Assert (Hunger Formula 2)
	assert_float(100.0 / float(k["hunger_drain"]) / _day_s()).is_equal_approx(0.66, 0.02)
	assert_float(100.0 / float(k["munchies_fill"]) / _day_s()).is_equal_approx(0.42, 0.02)
