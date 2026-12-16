extends GdUnitTestSuite
## Session game time and named random streams (ADR-0002).

var s: Session


func _make_session() -> Session:
	var cfg := SessionConfig.new()
	cfg.stream_seeds = {&"catch": 1, &"wait": 2, &"audio": 3}
	var out: Session = auto_free(Session.new())
	out.setup(cfg)
	return out


func before_test() -> void:
	s = _make_session()


func test_game_dt_passes_through_when_running() -> void:
	assert_float(s.game_dt(0.25)).is_equal_approx(0.25, 1e-9)


func test_world_stop_zeroes_dt_until_every_reason_resumes() -> void:
	s.stop_time(&"settings")
	s.stop_time(&"overnight")
	assert_float(s.game_dt(0.25)).is_equal_approx(0.0, 1e-9)
	s.resume_time(&"settings")
	assert_float(s.game_dt(0.25)).is_equal_approx(0.0, 1e-9)
	s.resume_time(&"overnight")
	assert_float(s.game_dt(0.25)).is_equal_approx(0.25, 1e-9)


func test_player_stop_only_affects_that_player() -> void:
	s.stop_time(&"phone", 0)
	assert_float(s.game_dt(0.1, 0)).is_equal_approx(0.0, 1e-9)
	assert_float(s.game_dt(0.1)).is_equal_approx(0.1, 1e-9)


func test_seeded_streams_repeat() -> void:
	var other := _make_session()
	for i in 10:
		assert_int(s.rng(&"catch").randi()).is_equal(other.rng(&"catch").randi())


func test_fnv1a_known_vector() -> void:
	# FNV-1a 64 of "a" is 0xaf63dc4c8601ec8c.
	assert_int(Session.fnv1a("a")).is_equal(-5808556873153909620)
