extends GdUnitTestSuite
## Shade Sweet Spots Formulas 1 and 2 and rules 3, 5, 10 (AC-1 to AC-6, AC-8, AC-9, AC-15, AC-16).
## Fixture: a flat test pond, pond_north_deg 0, the default sun path (sunrise 6, night 21) and a
## single 12 m caster with a 6 m crown at the origin.

const KNOBS := {"sun_elev_min_deg": 10.0, "sun_elev_max_deg": 58.0, "max_casters": 128, "shadow_max_m": 38.0,
	"tip_ratio": 0.4, "min_caster_m": 0.5, "edge_epsilon_m": 0.0001}
const DAY_KNOBS := {"day_length_s": 1080.0, "sunrise_hour": 6.0, "warn1_lead_s": 180.0}

var shade: ShadeSweetSpots
var day: DayNightSleep
var area: AreaRoot


static func _sun(hour: float, north: float = 0.0) -> Vector3:
	return ShadeSweetSpots.sun_at(hour, 6.0, 21.0, north, 10.0, 58.0)


func _caster(pos: Vector3, h: float, cw: float, casts: bool = true) -> ShadeCaster:
	var c := ShadeCaster.new()
	c.name = "Caster%d" % area.casters.size()
	c.height_m = h
	c.radius_m = cw * 0.5
	c.casts_shade = casts
	area.add_child(c)
	c.position = pos
	area.casters.append(c)
	return c


func before_test() -> void:
	day = auto_free(DayNightSleep.new())
	day._k = DAY_KNOBS.duplicate()
	area = auto_free(AreaRoot.new())
	area.pond_id = &"test_pond"
	area.water_rect = Rect2(-100, -100, 200, 200)
	add_child(area)
	shade = auto_free(ShadeSweetSpots.new())
	shade._k = KNOBS.duplicate()
	shade._day = day


func _load(at_hour: float) -> void:
	shade.set_area(area)
	day.time_of_day = at_hour
	shade.wedges_at(at_hour)


func test_wedge_lengths_match_the_gdd_examples() -> void:
	# Arrange
	var cases := {13.5: 7.5, 9.0: 15.2, 19.0: 21.2, 6.0: 38.0}
	for hour: float in cases:
		# Act
		var l := ShadeSweetSpots.wedge_length(12.0, _sun(hour), 38.0)
		# Assert (AC-1)
		assert_float(l).is_equal_approx(cases[hour], 0.1)
	var noon := ShadeSweetSpots.wedge_length(12.0, _sun(13.5), 38.0)
	assert_float(noon * 6.0 * (1.0 + 0.4) / 2.0).is_equal_approx(31.5, 0.2)


func test_wedge_points_away_from_the_sun_with_tapered_width() -> void:
	for hour: float in [9.0, 19.0]:
		# Arrange
		var sun := _sun(hour)
		var d := ShadeSweetSpots.away_from(sun)
		# Act
		var q := ShadeSweetSpots.wedge_quad(Vector2.ZERO, d, 15.0, 6.0, 0.4)
		# Assert (AC-2): opposite the sun's horizontal direction; morning west, evening east
		assert_float(d.dot(Vector2(sun.x, sun.z).normalized())).is_equal_approx(-1.0, 0.0001)
		assert_float(q[0].distance_to(q[1]) / 2.0).is_equal_approx(3.0, 0.0001)
		assert_float(q[2].distance_to(q[3]) / 2.0).is_equal_approx(1.2, 0.0001)
		assert_bool(d.x < 0.0 if hour < 12.0 else d.x > 0.0).is_true()
		assert_bool(d.y < 0.0).is_true()   # shade falls north (−Z) with the sun in the south


func test_bad_casters_are_refused_naming_the_caster() -> void:
	# Arrange / Act / Assert (AC-3)
	for bad: Array in [[0.4, 6.0], [12.0, 0.0], [41.0, 6.0], [12.0, 16.0]]:
		var msg := ShadeSweetSpots.caster_problem("Pine7", bad[0], bad[1], 0.5)
		assert_str(msg).contains("Pine7")
	assert_str(ShadeSweetSpots.caster_problem("Pine7", 12.0, 6.0, 0.5)).is_empty()


func test_tip_ratio_out_of_range_is_refused_naming_the_knob() -> void:
	# Arrange
	var parsed := KNOBS.duplicate()
	parsed["tip_ratio"] = 1.5
	var report := DataReport.new()
	# Act
	ShadeSweetSpots.knob_schema().validate("shade.json", parsed, report)
	# Assert (AC-3)
	assert_bool(report.ok()).is_false()
	assert_str(str(report.errors)).contains("tip_ratio")


func _edge_cases(north: float) -> void:
	var sun := _sun(9.0, north)
	var d := ShadeSweetSpots.away_from(sun)
	var n := Vector2(-d.y, d.x)
	var c := Vector2(3.7, -11.2)
	var l := ShadeSweetSpots.wedge_length(12.0, sun, 38.0)
	var w10 := 3.0 * (1.0 - 0.6 * 10.0 / l)
	var expect := {1.5: true, 1.9: false, w10 - 0.001: true, w10: true, w10 + 0.001: false}
	for across: float in expect:
		var p := c + d * 10.0 + n * across
		assert_bool(ShadeSweetSpots.point_in_wedge(p, c, d, l, 6.0, 0.4, 0.0001)).is_equal(expect[across])


func test_shade_test_is_inclusive_on_the_edge() -> void:
	# Arrange / Act / Assert (AC-4), also with the pond rotated 37°
	_edge_cases(0.0)
	_edge_cases(37.0)


func test_land_under_a_wedge_is_not_shade_and_overlap_is() -> void:
	# Arrange: water only for z < -5 (north); the wedge at 09:00 runs north-west from the bank
	area.water_rect = Rect2(-100, -100, 200, 95)
	_caster(Vector3.ZERO, 12.0, 6.0)
	_caster(Vector3(-1.0, 0, 0), 12.0, 6.0)
	_load(9.0)
	var d := ShadeSweetSpots.away_from(_sun(9.0))
	var land := d * 2.0
	var water := d * 12.0
	# Act / Assert (AC-5)
	assert_bool(shade.in_shade(Vector3(land.x, 0, land.y))).is_false()
	assert_bool(shade.in_shade(Vector3(water.x, 0, water.y))).is_true()


func test_night_has_no_shapes_and_no_shade() -> void:
	# Arrange
	_caster(Vector3.ZERO, 12.0, 6.0)
	_load(20.99)
	var d := ShadeSweetSpots.away_from(_sun(20.99))
	var p := d * 5.0
	# Assert (AC-6): last frame before night has wedges
	assert_int(shade.wedges_at(20.99).size()).is_equal(4)
	assert_bool(shade.in_shade(Vector3(p.x, 0, p.y))).is_true()
	# Act: night begins
	day.time_of_day = 21.0
	# Assert: no shapes and every test false
	assert_int(shade.wedges_at(21.0).size()).is_equal(0)
	assert_bool(shade.in_shade(Vector3(p.x, 0, p.y))).is_false()
	# New day
	assert_int(shade.wedges_at(6.0).size()).is_equal(4)


func test_tip_moves_little_between_game_minutes() -> void:
	# Arrange
	var prev_tip := Vector2.INF
	var prev_d := Vector2.ZERO
	var worst_move := 0.0
	var worst_turn := 0.0
	# Act
	for m in range(6 * 60, 21 * 60):
		var sun := _sun(m / 60.0)
		var d := ShadeSweetSpots.away_from(sun)
		var tip := d * ShadeSweetSpots.wedge_length(12.0, sun, 38.0)
		if prev_tip != Vector2.INF:
			worst_move = maxf(worst_move, tip.distance_to(prev_tip))
			worst_turn = maxf(worst_turn, rad_to_deg(absf(d.angle_to(prev_d))))
		prev_tip = tip
		prev_d = d
	# Assert (AC-8)
	assert_float(worst_move).is_less_equal(1.0)
	assert_float(worst_turn).is_less_equal(0.5)


func test_two_instances_agree_and_a_stopped_clock_stops_the_wedges() -> void:
	# Arrange
	_caster(Vector3(4, 0, 2), 12.0, 6.0)
	_load(10.0)
	var other: ShadeSweetSpots = auto_free(ShadeSweetSpots.new())
	other._k = KNOBS.duplicate()
	other._day = day
	other.set_area(area)
	# Act / Assert (AC-9, AC-15): same hour, same shapes, whenever asked
	var first := shade.wedges_at(10.0)
	assert_array(Array(other.wedges_at(10.0))).is_equal(Array(first))
	assert_array(Array(shade.wedges_at(10.0))).is_equal(Array(first))


func test_flagged_off_caster_casts_nothing_and_budget_is_enforced() -> void:
	# Arrange
	_caster(Vector3.ZERO, 3.0, 4.0, false)
	_load(10.0)
	# Assert (AC-16): the unflagged dock casts nothing
	assert_int(shade.wedges_at(10.0).size()).is_equal(0)
	area.casters[0].casts_shade = true
	_load(10.0)
	assert_int(shade.wedges_at(10.0).size()).is_equal(4)
	# Over budget: warned, naming the pond and the count
	shade._k["max_casters"] = 1
	_caster(Vector3(5, 0, 0), 12.0, 6.0)
	_load(10.0)
	assert_str(str(shade.warnings)).contains("test_pond").contains("2")
	assert_int(shade.wedges_at(10.0).size()).is_equal(4)
