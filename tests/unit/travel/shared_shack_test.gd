extends GdUnitTestSuite
## Pond & Area Travel rules 2 and 10 (every pond has the shared shack, its door and the dock's boxes)
## and Player Controller Formula 8 against the whole dock.

const DEF := {"level_id": "test_pond", "pond": "test_pond", "palette": {}, "water_w": 60.0, "water_d": 60.0, "seed": 3}
const DOCK := Rect2(-1.2, -18.0, 2.4, 13.0)


func _level() -> PondLevel:
	var level: PondLevel = auto_free(PondLevel.new())
	level.build(DEF)
	add_child(level)
	return level


func test_every_pond_level_has_the_shack_door_and_dock_boxes() -> void:
	# Arrange
	var level := _level()
	var kinds: Array[StringName] = []
	# Act
	for c: Node in level.get_children():
		if c is Interactable:
			kinds.append((c as Interactable).owner_kind)
	# Assert
	for kind: StringName in [&"bed", &"fridge", &"drop_box", &"dresser", &"map", &"computer", &"shack_door", &"cooler", &"tackle_box", &"kayak"]:
		assert_array(kinds).contains([kind])
	var report := DataReport.new()
	assert_bool(level.check(report)).is_true()


func test_door_markers_tell_inside_from_outside() -> void:
	# Arrange
	var level := _level()
	var inside := level.door_inside.global_position
	var outside := level.door_outside.global_position
	# Act / Assert: the bedside is inside, the dock's end is outside
	assert_bool(PondAreaTravel.is_inside(level.wake_point(0).origin, inside, outside)).is_true()
	assert_bool(PondAreaTravel.is_inside(level.disembark_point.global_position, inside, outside)).is_false()


func test_dock_distance_is_measured_from_the_nearest_edge() -> void:
	# Arrange: [point, metres to the deck]
	var cases := [[Vector2(3.2, -6.0), 2.0], [Vector2(-3.2, -16.0), 2.0], [Vector2(0.0, -20.0), 2.0], [Vector2(0.0, -10.0), 0.0], [Vector2(4.2, -22.0), 5.0]]
	for c: Array in cases:
		# Act / Assert
		assert_float(AreaRoot.rect_distance(DOCK, c[0])).is_equal_approx(c[1], 0.0001)


func test_launch_point_is_clear_of_the_dock_with_the_shipped_knobs() -> void:
	# Arrange
	var level := _level()
	var knobs := DataReader.knobs("player_controller", PlayerController.knob_schema(), DataReport.new())
	# Act / Assert: boarding never starts with "Get out" already showing (rule 15)
	assert_bool(PlayerController.check_area(level, knobs, DataReport.new())).is_true()
	level.launch_point.position.x = 3.2
	var report := DataReport.new()
	assert_bool(PlayerController.check_area(level, knobs, report)).is_false()
	assert_str(report.errors[0]).contains("launch_point")


func test_shipped_day_is_twelve_minutes_with_night_still_at_21() -> void:
	# Arrange
	var report := DataReport.new()
	var knobs := DataReader.knobs("day_night_sleep", DayNightSleep.knob_schema(), report)
	var day: DayNightSleep = auto_free(DayNightSleep.new())
	day._k = knobs
	# Act / Assert
	assert_bool(report.ok() and DayNightSleep.check_order(knobs, report)).is_true()
	assert_float(float(knobs["day_length_s"])).is_equal(720.0)
	assert_float(day.night_start_hour()).is_equal_approx(21.0, 0.0001)
