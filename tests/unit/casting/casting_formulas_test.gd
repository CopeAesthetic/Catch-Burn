extends GdUnitTestSuite
## Casting & Tangle Formulas 2, 4 and 5 (AC-14, AC-27, AC-28, AC-29) and rule 9's Recovering state
## (AC-20).

const KNOBS := {"cast_min_m": 5.0, "cast_base_max_m": 23.0, "cast_charge_s": 1.3, "cast_flight_s": 0.7,
	"tangle_presses_base": 15, "tangle_escape_base": 1.0, "line_recover_s": 0.4}


static func _gear(cap: float, items: Array) -> Dictionary:
	var c := UnitFixtures.gear_content()
	c["stacking"]["per_key"]["cast_distance"] = {"pct_cap": cap}
	c["items"] = items
	return c


func test_cast_distance_is_linear_in_the_charge() -> void:
	# Arrange / Act / Assert (AC-27): [R, c, d]
	for t: Array in [[23.0, 0.0, 5.0], [23.0, 0.5, 14.0], [23.0, 1.0, 23.0], [28.75, 0.0, 5.0], [28.75, 0.5, 16.875], [28.75, 1.0, 28.75]]:
		assert_float(CastingTangle.cast_distance(5.0, t[0], t[1])).is_equal_approx(t[2], 0.0001)


func test_rod_above_the_cap_is_held_to_it() -> void:
	# Arrange
	var db := GearDB.new()
	db.setup(_gear(0.3, [{"id": "big", "name": "Big", "kind": "rod", "rarity": "epic", "stats": [{"key": "cast_distance", "percent": 0.5}]}]))
	# Act
	var r := db.resolve(&"cast_distance", 23.0, [&"big"], INF, -0.5, 0.3)
	# Assert (AC-27)
	assert_float(r).is_equal_approx(29.9, 0.0001)


func test_presses_needed_follow_formula_5() -> void:
	# Arrange / Act / Assert (AC-14): [w, presses]
	for t: Array in [[1.0, 15], [1.1, 14], [1.25, 12], [1.4, 11], [1.5, 10], [2.0, 8], [0.5, 30]]:
		assert_int(CastingTangle.presses_needed(15.0, t[0])).is_equal(t[1])


func test_defaults_load_and_the_fog_constraint_is_checked() -> void:
	# Arrange
	var ok := DataReport.new()
	var bad := DataReport.new()
	var k := KNOBS.duplicate()
	# Act (AC-28)
	CastingTangle.check(k, _gear(0.3, []), 32.0, 2.0, ok)
	k["cast_base_max_m"] = 23.1
	CastingTangle.check(k, _gear(0.3, []), 32.0, 2.0, bad)
	# Assert
	assert_bool(ok.ok()).is_true()
	assert_str(bad.text()).contains("Retro Rendering Formula 4")


func test_a_rod_card_above_the_band_is_refused_naming_it() -> void:
	# Arrange
	var rod := func(pct: float) -> Array: return [{"id": "rod_x", "name": "X", "kind": "rod", "rarity": "rare", "stats": [{"key": "cast_distance", "percent": pct}]}]
	var r0 := DataReport.new()
	var r1 := DataReport.new()
	# Act (AC-28)
	CastingTangle.check(KNOBS, _gear(0.0, rod.call(0.10)), 32.0, 2.0, r0)
	CastingTangle.check(KNOBS, _gear(0.3, rod.call(0.35)), 32.0, 2.0, r1)
	# Assert
	assert_str(r0.text()).contains("rod_x")
	assert_str(r1.text()).contains("rod_x")


func test_reach_and_tangle_floors_are_checked() -> void:
	# Arrange
	var k := KNOBS.duplicate()
	k["cast_base_max_m"] = 6.0   # AC-29: 6 x 0.5 = 3 < 5 + 1
	var g := _gear(0.3, [])
	g["stacking"]["per_key"]["tangle_escape"] = {"pct_floor": -0.7}
	var r := DataReport.new()
	# Act (AC-29)
	CastingTangle.check(k, g, 32.0, 2.0, r)
	# Assert
	assert_str(r.text()).contains("cast_base_max_m").contains("tangle_presses_base")


func test_catch_end_recovers_then_idles() -> void:
	# Arrange
	var cast: CastingTangle = auto_free(CastingTangle.new())
	cast._k = KNOBS.duplicate()
	cast._p[0] = {"state": &"bite", "t": 0.0, "bob": auto_free(MeshInstance3D.new())}
	# Act (AC-20)
	cast.catch_ended(0)
	# Assert
	assert_str(String(cast.state(0))).is_equal("recovering")
	assert_float(float(cast._p[0]["t"])).is_equal_approx(0.4, 0.0001)
	cast._p[0]["state"] = &"idle"
	cast.catch_ended(0)
	assert_str(String(cast.state(0))).is_equal("idle")
