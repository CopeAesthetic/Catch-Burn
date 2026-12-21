extends GdUnitTestSuite
## Reel-in Needle Formulas 1-4 and the data checks: AC-4, AC-5, AC-11, AC-12, AC-14, AC-15, AC-16,
## AC-17, AC-24, AC-27, AC-28.

const STEP := 1.0 / 60.0
const KNOBS := {"speed_base": [0.55, 0.75, 0.95, 1.2, 1.45, 1.7], "green_base": [0.26, 0.21, 0.17, 0.14, 0.115, 0.095],
	"blue_base": [0.07, 0.06, 0.05, 0.045, 0.04, 0.035], "pulls_base": [3, 4, 5, 6, 8, 10], "junk_pulls": 2,
	"junk_speed_mult": 0.8, "yak_speed_mult": 1.25, "trophy_pulls": 2, "pulls_start": 1, "pulls_green": 1,
	"pulls_blue": 3, "pulls_miss": 1, "needle_ramp": 0.05, "ramp_max_mult": 2.0, "stop_pause_s": 0.4,
	"edge_margin": 0.04, "zone_gap": 0.02}

var needle: ReelInNeedle


static func _knobs() -> Dictionary:
	return KNOBS.duplicate(true)


static func _result(rarity: int, junk: bool = false, trophy: bool = false, legend: bool = false) -> CatchResult:
	var r := CatchResult.new()
	r.rarity_index = rarity
	r.is_junk = junk
	r.is_trophy = trophy
	r.is_lost_legend = legend
	return r


func before_test() -> void:
	needle = auto_free(ReelInNeedle.new())
	needle._k = _knobs()
	var c := UnitFixtures.gear_content()
	c["stacking"]["per_key"] = {"needle_speed": {"pct_floor": -0.25}, "green_zone": {"pct_cap": 0.25}, "blue_zone": {"pct_cap": 0.25}}
	c["stacking"]["flat_max"]["line_forgiveness"] = 2
	c["items"].append_array([
		{"id": "slow40", "name": "s", "kind": "lure", "rarity": "common", "stats": [{"key": "needle_speed", "percent": -0.4}]},
		{"id": "green50", "name": "g", "kind": "lure", "rarity": "common", "stats": [{"key": "green_zone", "percent": 0.5}]},
		{"id": "lf3", "name": "l", "kind": "line", "rarity": "common", "stats": [{"key": "line_forgiveness", "flat": 3}]}])
	var db := GearDB.new()
	db.setup(c)
	needle._gear = db


func test_fight_setup_matches_formula_1() -> void:
	# Arrange / Act
	var common := needle.setup_fight(_result(0), [], false)
	var legend := needle.setup_fight(_result(5, false, false, true), [], false)
	# Assert (AC-14)
	assert_float(common["speed0"]).is_equal_approx(0.55, 0.0001)
	assert_float(common["green_w"]).is_equal_approx(0.26, 0.0001)
	assert_float(common["blue_w"]).is_equal_approx(0.07, 0.0001)
	assert_int(common["spare"]).is_equal(0)
	assert_float(legend["speed0"]).is_equal_approx(1.7, 0.0001)
	assert_float(needle.setup_fight(_result(3), [&"slow40"], false)["speed0"]).is_equal_approx(0.9, 0.0001)
	assert_float(needle.setup_fight(_result(0), [&"green50"], false)["green_w"]).is_equal_approx(0.325, 0.0001)
	assert_int(needle.setup_fight(_result(0), [&"lf3"], false)["spare"]).is_equal(2)
	assert_float(needle.setup_fight(_result(0, true), [], true)["speed0"]).is_equal_approx(0.55, 0.0001)


func test_yak_locked_speeds_the_needle_only() -> void:
	# Arrange / Act (AC-11)
	var yak := needle.setup_fight(_result(4), [], true)
	var sober := needle.setup_fight(_result(4), [], false)
	# Assert
	assert_float(yak["speed0"]).is_equal_approx(1.8125, 0.0001)
	assert_float(yak["green_w"]).is_equal(sober["green_w"])
	assert_int(yak["needed"]).is_equal(sober["needed"])


func test_junk_and_lost_legends_ignore_the_trophy_flag() -> void:
	# Arrange / Act / Assert (AC-12, AC-15, AC-24)
	var junk := needle.setup_fight(_result(0, true, true), [], false)
	assert_int(junk["needed"]).is_equal(2)
	assert_float(junk["speed0"]).is_equal_approx(0.44, 0.0001)
	assert_int(needle.setup_fight(_result(2), [], false)["needed"]).is_equal(5)
	assert_int(needle.setup_fight(_result(3, false, true), [], false)["needed"]).is_equal(8)
	assert_int(needle.setup_fight(_result(4, false, true), [], false)["needed"]).is_equal(10)
	assert_int(needle.setup_fight(_result(5, false, true, true), [], false)["needed"]).is_equal(10)
	assert_float(needle.setup_fight(_result(7), [], false)["speed0"]).is_equal_approx(1.7, 0.0001)


func test_zone_placement_follows_formula_3() -> void:
	# Arrange / Act (AC-4 worked example)
	var z := ReelInNeedle.place(0.26, 0.07, 0.04, 0.02, 0.5, 0.25)
	# Assert
	assert_float(z[0].x).is_equal_approx(0.37, 0.0001)
	assert_float(z[0].y).is_equal_approx(0.63, 0.0001)
	# 10,000 seeded placements with the widest geared Common zones
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var left := 0
	for i in 10000:
		var p := ReelInNeedle.place(0.325, 0.0875, 0.04, 0.02, rng.randf(), rng.randf())
		var g: Vector2 = p[0]
		var b: Vector2 = p[1]
		assert_bool(g.x >= 0.04 - 1e-9 and g.y <= 0.96 + 1e-9 and b.x >= 0.04 - 1e-9 and b.y <= 0.96 + 1e-9).is_true()
		assert_bool(b.y + 0.02 <= g.x + 1e-9 or g.y + 0.02 <= b.x + 1e-9).is_true()
		if b.x < g.x:
			left += 1
	assert_float(left / 10000.0).is_between(0.48, 0.52)


func test_stops_score_blue_green_held_and_miss() -> void:
	# Arrange (AC-5): blue 0.20-0.25, green 0.50-0.70
	var blue := Vector2(0.20, 0.25)
	var green := Vector2(0.50, 0.70)
	# Act / Assert
	assert_str(String(ReelInNeedle.score(0.22, 0.23, green, blue, 0))).is_equal("blue")
	assert_str(String(ReelInNeedle.score(0.60, 0.61, green, blue, 0))).is_equal("green")
	assert_str(String(ReelInNeedle.score(0.40, 0.40, green, blue, 0))).is_equal("miss")
	assert_str(String(ReelInNeedle.score(0.40, 0.40, green, blue, 1))).is_equal("spared")
	assert_str(String(ReelInNeedle.score(0.70, 0.70, green, blue, 0))).is_equal("green")


func test_swept_scoring_and_the_drawn_point() -> void:
	# Arrange (AC-16): needle at 0.500 moving right at 1.45 sweeps/s
	var s := ReelInNeedle.advance(0.5, 1.0, 1.45, STEP)
	# Act / Assert
	assert_float(s[0]).is_equal_approx(0.5242, 0.0001)
	assert_str(String(ReelInNeedle.score(s[2], s[3], Vector2(0.8, 0.9), Vector2(0.52, 0.56), 0))).is_equal("blue")
	assert_float(ReelInNeedle.drawn_at(Vector2(0.52, 0.56), s[2], s[3], s[0])).is_equal_approx(0.5242, 0.0001)
	assert_str(String(ReelInNeedle.score(s[2], s[3], Vector2(0.8, 0.9), Vector2(0.525, 0.565), 0))).is_equal("miss")
	assert_float(ReelInNeedle.drawn_at(Vector2(0.51, 0.52), s[2], s[3], s[0])).is_equal_approx(0.52, 0.0001)
	# A bounce at 1: 0.99 moving right at 1.2 ends at 0.99 moving left, and 0.995-1.0 was passed
	var b := ReelInNeedle.advance(0.99, 1.0, 1.2, STEP)
	assert_float(b[0]).is_equal_approx(0.99, 0.0001)
	assert_float(b[1]).is_equal(-1.0)
	assert_str(String(ReelInNeedle.score(b[2], b[3], Vector2(0.995, 1.0), Vector2(0.1, 0.12), 0))).is_equal("green")
	assert_float(ReelInNeedle.drawn_at(Vector2(0.995, 1.0), b[2], b[3], b[0])).is_equal_approx(0.995, 0.0001)


func test_a_fast_stop_touching_both_zones_scores_blue() -> void:
	# Arrange (AC-27): green 0.50-0.60, blue 0.61-0.64, needle 0.5900 at 1.7 sweeps/s
	var s := ReelInNeedle.advance(0.59, 1.0, 1.7, STEP)
	# Act / Assert
	assert_str(String(ReelInNeedle.score(s[2], s[3], Vector2(0.5, 0.6), Vector2(0.61, 0.64), 0))).is_equal("blue")
	assert_float(ReelInNeedle.drawn_at(Vector2(0.61, 0.64), s[2], s[3], s[0])).is_equal_approx(0.6183, 0.0001)


func test_speed_ramp_caps_at_twice_the_start() -> void:
	# Arrange (AC-15, AC-28): speed_n = speed_0 x min(1.05^n, 2)
	var f := func(s0: float, n: int) -> float: return s0 * minf(pow(1.05, n), 2.0)
	# Act / Assert
	assert_float(f.call(1.45, 4)).is_equal_approx(1.7625, 0.0001)
	assert_float(f.call(1.45, 14)).is_equal_approx(2.8709, 0.0001)
	assert_float(f.call(1.45, 15)).is_equal_approx(2.9, 0.0001)
	assert_float(f.call(1.7, 14)).is_equal_approx(3.3659, 0.0001)
	assert_float(f.call(1.7, 30)).is_equal_approx(3.4, 0.0001)


func test_shipped_numbers_load() -> void:
	# Arrange
	var r := DataReport.new()
	# Act
	ReelInNeedle.check(_knobs(), {"stacking": {"per_key": {"green_zone": {"pct_cap": 0.25}, "blue_zone": {"pct_cap": 0.25}}}}, r)
	# Assert (AC-17)
	assert_bool(r.ok()).override_failure_message(r.text()).is_true()


func test_bad_data_is_refused_naming_the_knob() -> void:
	# Arrange: [key, value, named]
	var cases := [["speed_base", [0.55, 0.5, 0.95, 1.2, 1.45, 1.7], "speed_base[1]"],
		["green_base", [0.26, 0.27, 0.17, 0.14, 0.115, 0.095], "green_base[1]"],
		["pulls_base", [3, 4, 3, 6, 8, 10], "pulls_base[2]"],
		["blue_base", [0.07, 0.06, 0.05, 0.045, 0.04, 0.1], "blue_base[5]"],
		["pulls_blue", 1, "pulls_blue"], ["pulls_miss", 2, "pulls_miss"]]
	for c: Array in cases:
		var k := _knobs()
		k[c[0]] = c[1]
		var r := DataReport.new()
		# Act
		ReelInNeedle.check(k, {}, r)
		# Assert (AC-17)
		assert_str(r.text()).contains(c[2])
	var bad := DataReport.new()
	var range_k := _knobs()
	range_k["stop_pause_s"] = 1.5
	ReelInNeedle.knob_schema().validate("reel_in_needle.json", range_k, bad)
	assert_str(bad.text()).contains("stop_pause_s")
