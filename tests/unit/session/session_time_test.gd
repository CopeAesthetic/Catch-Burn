extends UnitCase
## Session game time and named random streams (ADR-0002).

var s: Session


func before_each() -> void:
	var cfg := SessionConfig.new()
	cfg.stream_seeds = {&"catch": 1, &"wait": 2, &"audio": 3}
	s = own(Session.new())
	s.setup(cfg)


func test_game_dt_passes_through_when_running() -> void:
	assert_near(s.game_dt(0.25), 0.25, 1e-9, "dt")


func test_world_stop_zeroes_dt_until_every_reason_resumes() -> void:
	s.stop_time(&"settings")
	s.stop_time(&"overnight")
	assert_near(s.game_dt(0.25), 0.0, 1e-9, "two stops")
	s.resume_time(&"settings")
	assert_near(s.game_dt(0.25), 0.0, 1e-9, "one stop left")
	s.resume_time(&"overnight")
	assert_near(s.game_dt(0.25), 0.25, 1e-9, "resumed")


func test_player_stop_only_affects_that_player() -> void:
	s.stop_time(&"phone", 0)
	assert_near(s.game_dt(0.1, 0), 0.0, 1e-9, "player 0")
	assert_near(s.game_dt(0.1), 0.1, 1e-9, "world")


func test_seeded_streams_repeat() -> void:
	var other: Session = own(Session.new())
	var cfg := SessionConfig.new()
	cfg.stream_seeds = {&"catch": 1, &"wait": 2, &"audio": 3}
	other.setup(cfg)
	for i in 10:
		assert_eq(s.rng(&"catch").randi(), other.rng(&"catch").randi(), "draw %d" % i)


func test_fnv1a_known_vector() -> void:
	# FNV-1a 64 of "a" is 0xaf63dc4c8601ec8c.
	assert_eq(Session.fnv1a("a"), -5808556873153909620, "fnv1a('a')")
