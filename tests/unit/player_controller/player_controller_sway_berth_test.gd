extends GdUnitTestSuite
## Player Controller Formulas 7 (kayak sway) and 8 (at the berth) against the GDD's worked
## examples and AC-21.

const SWAY := {"sway_scale": 1.0, "sway_bob_m": 0.03, "sway_bob_rad_s": 1.7,
	"sway_roll_deg_per_mps": 0.69, "sway_roll_max_deg": 3.5, "sway_roll_rad_s": 3.1}
const RADIUS := 3.0
const MAX_SPEED := 1.5
const EXIT := 1.25


func _berth(was: bool, dist: float, speed: float) -> bool:
	return PlayerController.berth_step(was, dist, speed, RADIUS, MAX_SPEED, EXIT, true)


func test_sway_roll_follows_speed_and_is_capped() -> void:
	# Arrange: the roll's crest, where sin(sway_roll_rad_s x t) = 1
	var t_roll := (PI / 2.0) / 3.1
	# Act
	var rental := PlayerController.sway(t_roll, 4.5, SWAY)
	var pedal := PlayerController.sway(t_roll, 6.0, SWAY)
	var rest := PlayerController.sway(t_roll, 0.0, SWAY)
	# Assert (Formula 7 example: 3.1 degrees at 4.5 m/s, held to 3.5 at 6.0, 0 at rest)
	assert_float(rental.y).is_equal_approx(3.105, 0.001)
	assert_float(pedal.y).is_equal_approx(3.5, 0.001)
	assert_float(rest.y).is_equal_approx(0.0, 0.000001)


func test_sway_bob_crest_is_three_cm_and_scale_zero_stills_it() -> void:
	# Arrange: the bob's crest, where sin(sway_bob_rad_s x t) = 1
	var t_bob := (PI / 2.0) / 1.7
	var off := SWAY.duplicate()
	off["sway_scale"] = 0.0
	# Act
	var on := PlayerController.sway(t_bob, 0.0, SWAY)
	var still := PlayerController.sway(t_bob, 4.5, off)
	# Assert (only the 3 cm bob at rest; both 0 at sway_scale 0)
	assert_float(on.x).is_equal_approx(0.03, 0.000001)
	assert_bool(still == Vector2.ZERO).is_true()


func test_berth_enters_inside_and_holds_to_the_looser_edge() -> void:
	# Arrange: AC-21, a Rental coasting toward its berth
	# Act
	var at_3 := _berth(false, 3.0, 1.5)
	var drift := _berth(at_3, 3.5, 1.0)
	var out := _berth(drift, 3.8, 1.0)
	var fast := _berth(false, 2.0, 2.0)
	# Assert (true at 3.0 m and 1.5 m/s; stays true at 3.5 m; false at 3.8 m; 2 m/s reads false)
	assert_bool(at_3).is_true()
	assert_bool(drift).is_true()
	assert_bool(out).is_false()
	assert_bool(fast).is_false()


func test_berth_leaves_on_speed_or_state() -> void:
	# Arrange: true at the berth
	var was := _berth(false, 1.0, 0.5)
	# Act
	var still_slow := _berth(was, 1.0, 1.85)
	var too_fast := _berth(was, 1.0, 1.9)
	var left_kayak := PlayerController.berth_step(was, 1.0, 0.0, RADIUS, MAX_SPEED, EXIT, false)
	# Assert (it stays true below 1.875 m/s, goes above it, and is false out of the Kayak state)
	assert_bool(still_slow).is_true()
	assert_bool(too_fast).is_false()
	assert_bool(left_kayak).is_false()


func test_berth_coast_released_at_four_metres_reads_true_near_1_3() -> void:
	# Arrange: Formula 8 example, released 4 m out at 4.5 m/s with paddle_response 1.1
	var dist := 4.0
	var v := 4.5
	var at := false
	var dt := 1.0 / 120.0
	var entered_at := -1.0
	# Act: coast toward the berth until it reads true or stops
	for i in 2000:
		var v1 := PlayerController.ease_toward(v, 0.0, 1.1, dt)
		dist -= (v + v1) * 0.5 * dt
		v = v1
		at = _berth(at, dist, v)
		if at:
			entered_at = dist
			break
	# Assert (still too fast at 3.0 m out; true once slowed to 1.5 m/s about 1.3 m out)
	assert_float(entered_at).is_equal_approx(1.27, 0.03)


func test_launch_point_must_be_clear_of_the_berth_leave_edge() -> void:
	# Arrange: the home dock's markers, and the 3.75 m leave edge (3.0 x 1.25)
	var berth := Vector3(2.2, 0.0, -10.5)
	# Act
	var dock := PlayerController.launch_clear(Vector3(3.2, 0.0, -14.5), berth, RADIUS, EXIT)
	var close := PlayerController.launch_clear(Vector3(2.2, 0.0, -14.0), berth, RADIUS, EXIT)
	var edge := PlayerController.launch_clear(Vector3(2.2, 5.0, -14.25), berth, RADIUS, EXIT)
	# Assert (4.12 m is clear; 3.5 m is not; exactly 3.75 m is not, as "more than"; height ignored)
	assert_bool(dock).is_true()
	assert_bool(close).is_false()
	assert_bool(edge).is_false()


func test_area_check_names_a_launch_point_inside_the_berth_edge() -> void:
	# Arrange: an area whose launch point sits 2 m from its only berth
	var area: AreaRoot = auto_free(AreaRoot.new())
	area.area_id = &"test_area"
	var launch := Marker3D.new()
	launch.position = Vector3(0, 0, -2)
	area.add_child(launch)
	area.launch_point = launch
	var berth := Marker3D.new()
	area.add_child(berth)
	area.berths = [berth]
	add_child(area)
	var k := {"berth_radius_m": RADIUS, "berth_exit_factor": EXIT}
	var report := DataReport.new()
	# Act
	var ok := PlayerController.check_area(area, k, report)
	launch.position = Vector3(0, 0, -4)
	var ok_moved := PlayerController.check_area(area, k, DataReport.new())
	# Assert
	assert_bool(ok).is_false()
	assert_int(report.errors.size()).is_equal(1)
	assert_str(report.errors[0]).contains("launch_point")
	assert_bool(ok_moved).is_true()


func test_camera_bob_setting_scales_the_sway() -> void:
	# Arrange: the roll's crest at 4.5 m/s (3.105 degrees at full)
	var t_roll := (PI / 2.0) / 3.1
	# Act
	var half := PlayerController.sway(t_roll, 4.5, SWAY, 0.5)
	var off := PlayerController.sway(t_roll, 4.5, SWAY, 0.0)
	# Assert (the setting multiplies sway_scale: half the roll at 50%, none at 0%)
	assert_float(half.y).is_equal_approx(1.5525, 0.001)
	assert_bool(off == Vector2.ZERO).is_true()
