extends GdUnitTestSuite
## Story SC-003: game time and named time stops (ADR-0002 Decision 6 and Key Interfaces;
## has_stop added by ADR-0012). Replaces session_time_test.gd's three game-time tests.

const DT := 0.25
const REASONS: Array[StringName] = [&"settings", &"transition", &"overnight"]
const SLOTS: Array[int] = [0, 1, 2, 3]
## Ways to stop game time that ADR-0002 forbids; matched in src/ code, comments excluded.
const BANNED := ["time_scale", ".paused"]

var s: Session


func before_test() -> void:
	var cfg := SessionConfig.new()
	cfg.stream_seeds = {&"catch": 1, &"wait": 2, &"audio": 3}
	s = auto_free(Session.new())
	s.setup(cfg)


func _src_scripts(dir: String = "res://src") -> PackedStringArray:
	var out := PackedStringArray()
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub: String in DirAccess.get_directories_at(dir):
		out.append_array(_src_scripts(dir.path_join(sub)))
	return out


func test_game_dt_passes_delta_through_with_no_stop() -> void:
	assert_float(s.game_dt(DT)).is_equal(DT)
	for p: int in SLOTS:
		assert_float(s.game_dt(DT, p)).is_equal(DT)


func test_each_reason_stops_the_world_and_every_player_until_lifted() -> void:
	for reason: StringName in REASONS:
		s.stop_time(reason)
		assert_float(s.game_dt(DT)).override_failure_message(reason).is_equal(0.0)
		for p: int in SLOTS:
			assert_float(s.game_dt(DT, p)).override_failure_message(reason).is_equal(0.0)
		s.resume_time(reason)
		assert_float(s.game_dt(DT)).override_failure_message(reason).is_equal(DT)
		for p: int in SLOTS:
			assert_float(s.game_dt(DT, p)).override_failure_message(reason).is_equal(DT)


func test_a_player_stop_applies_only_to_that_player_for_each_slot() -> void:
	for stopped: int in SLOTS:
		s.stop_time(&"transition", stopped)
		for p: int in SLOTS:
			var expected := 0.0 if p == stopped else DT
			assert_float(s.game_dt(DT, p)).override_failure_message("slot %d" % stopped).is_equal(expected)
		assert_float(s.game_dt(DT)).override_failure_message("world clock").is_equal(DT)
		s.resume_time(&"transition", stopped)


func test_resume_lifts_only_that_reason_for_the_world() -> void:
	s.stop_time(&"settings")
	s.stop_time(&"overnight")
	s.resume_time(&"settings")
	assert_float(s.game_dt(DT, 0)).is_equal(0.0)
	s.resume_time(&"overnight")
	assert_float(s.game_dt(DT, 0)).is_equal(DT)


func test_resume_lifts_only_that_reason_for_a_player() -> void:
	s.stop_time(&"settings", 1)
	s.stop_time(&"transition", 1)
	s.resume_time(&"transition", 1)
	assert_float(s.game_dt(DT, 1)).is_equal(0.0)
	s.resume_time(&"settings", 1)
	assert_float(s.game_dt(DT, 1)).is_equal(DT)


func test_resume_in_another_scope_does_not_lift_the_stop() -> void:
	s.stop_time(&"overnight")
	s.resume_time(&"overnight", 0)
	assert_float(s.game_dt(DT, 0)).is_equal(0.0)
	s.stop_time(&"transition", 2)
	s.resume_time(&"transition")
	assert_float(s.game_dt(DT, 2)).is_equal(0.0)


func test_the_same_reason_placed_twice_is_one_stop() -> void:
	s.stop_time(&"settings")
	s.stop_time(&"settings")
	s.resume_time(&"settings")
	assert_float(s.game_dt(DT)).is_equal(DT)


func test_resuming_a_stop_that_is_not_in_place_does_nothing() -> void:
	s.resume_time(&"overnight")
	s.resume_time(&"overnight", 3)
	assert_float(s.game_dt(DT, 3)).is_equal(DT)


func test_has_stop_is_true_while_the_reason_is_in_place_in_any_scope() -> void:
	assert_bool(s.has_stop(&"settings")).is_false()
	s.stop_time(&"settings")
	assert_bool(s.has_stop(&"settings")).is_true()
	assert_bool(s.has_stop(&"overnight")).is_false()
	s.resume_time(&"settings")
	assert_bool(s.has_stop(&"settings")).is_false()
	s.stop_time(&"settings", 1)
	assert_bool(s.has_stop(&"settings")).is_true()
	assert_bool(s.has_stop(&"transition")).is_false()
	s.resume_time(&"settings", 1)
	assert_bool(s.has_stop(&"settings")).is_false()


func test_no_script_stops_game_time_with_the_engine_pause_or_time_scale() -> void:
	var hits := PackedStringArray()
	for path: String in _src_scripts():
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			var code := lines[i].get_slice("#", 0)
			for b: String in BANNED:
				if code.contains(b):
					hits.append("%s:%d %s" % [path, i + 1, b])
	assert_array(hits).is_empty()
