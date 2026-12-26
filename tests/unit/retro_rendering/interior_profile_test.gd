extends GdUnitTestSuite
## Retro Rendering rule 13 (ADR-0010): the shack has its own fixed light. The profile follows the
## player's aim origin; inside there is no sun and no fog, and the clock never changes the light.

const EYE := Vector3(0, 1.6, 0)


func _frame() -> RetroFrame:
	var report := DataReport.new()
	var knobs := DataReader.knobs("retro_rendering", RetroFrame.knob_schema(), report)
	assert_bool(report.ok()).is_true()
	var frame: RetroFrame = auto_free(RetroFrame.new())
	frame.setup(null, knobs)
	return frame


func _level() -> PondLevel:
	var level: PondLevel = PondLevel.new()
	add_child(level)
	auto_free(level)
	level.build({"pond": "test_pond"})
	return level


func test_bed_uses_the_interior_profile_and_the_dock_the_outdoor_one() -> void:
	# Arrange
	var frame := _frame()
	var level := _level()
	frame.set_area_lighting(level)
	# Act / Assert
	frame.set_view_origin(level.wake_point(0).origin + EYE)
	assert_str(String(frame.active_profile())).is_equal("shack")
	frame.set_view_origin(level.door_inside.global_position + EYE)
	assert_str(String(frame.active_profile())).is_equal("shack")
	frame.set_view_origin(level.door_outside.global_position + EYE)
	assert_str(String(frame.active_profile())).is_equal("outdoor")
	frame.set_view_origin(level.disembark_point.global_position + EYE)
	assert_str(String(frame.active_profile())).is_equal("outdoor")


func test_interior_has_no_sun_no_fog_and_the_same_light_at_every_hour() -> void:
	# Arrange
	var frame := _frame()
	var level := _level()
	frame.set_area_lighting(level)
	frame.set_view_origin(level.wake_point(0).origin + EYE)
	# Act
	frame._apply_light(6.0)
	var dawn := frame.active_environment().ambient_light_color
	frame._apply_light(23.0)
	var night := frame.active_environment().ambient_light_color
	# Assert
	assert_bool(dawn == night).is_true()
	assert_bool(frame.active_environment().fog_enabled).is_false()
	assert_bool(frame.sun_visible()).is_false()


func test_room_lights_are_lit_only_inside() -> void:
	# Arrange
	var frame := _frame()
	var level := _level()
	var lights := level.interior_zones[0].lights
	frame.set_area_lighting(level)
	assert_int(lights.size()).is_between(1, InteriorZone.MAX_LIGHTS)
	# Act / Assert
	frame.set_view_origin(level.wake_point(0).origin + EYE)
	assert_bool(lights.all(func(l: OmniLight3D) -> bool: return l.visible)).is_true()
	frame.set_view_origin(level.disembark_point.global_position + EYE)
	assert_bool(lights.any(func(l: OmniLight3D) -> bool: return l.visible)).is_false()
	assert_bool(frame.sun_visible()).is_true()


func test_unknown_profile_is_refused_by_the_area_check() -> void:
	# Arrange
	var frame := _frame()
	var level := _level()
	level.interior_zones[0].profile_id = &"no_such_profile"
	var report := DataReport.new()
	# Act / Assert
	assert_bool(frame.check_area(level, report)).is_false()
	assert_bool(report.ok()).is_false()
