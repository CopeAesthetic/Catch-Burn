extends GdUnitTestSuite
## Story SC-001: Session players, stream seeds and FNV-1a derivation (ADR-0002 Decisions 3, 5;
## verification items 4 and 5). The FNV-1a values are published vectors or were computed
## independently of this code (Python, 64-bit wrap); the exact numbers are the point of the test.

const SEEDS := {&"catch": 11, &"wait": 22, &"audio": 33}
const MASTER := -1234567890123456789


func _session(seeds: Dictionary[StringName, int]) -> Session:
	var cfg := SessionConfig.new()
	cfg.stream_seeds = seeds
	var out: Session = auto_free(Session.new())
	out.setup(cfg)
	return out


func _fixed_seeds() -> Dictionary[StringName, int]:
	var d: Dictionary[StringName, int] = {}
	for k: StringName in SEEDS:
		d[k] = SEEDS[k]
	return d


func _draws(rng: RandomNumberGenerator, n: int) -> Array[int]:
	var out: Array[int] = []
	for i in n:
		out.append(rng.randi())
	return out


# --- AC 1: fixed seeds repeat; streams are independent ---

func test_fixed_seeds_give_the_same_draws_every_run() -> void:
	var a := _session(_fixed_seeds())
	var b := _session(_fixed_seeds())
	assert_array(_draws(a.rng(&"catch"), 10)).is_equal(_draws(b.rng(&"catch"), 10))
	assert_array(_draws(a.rng(&"wait"), 10)).is_equal(_draws(b.rng(&"wait"), 10))


func test_drawing_wait_never_changes_the_catch_sequence() -> void:
	var plain := _session(_fixed_seeds())
	var interleaved := _session(_fixed_seeds())
	var expected := _draws(plain.rng(&"catch"), 8)
	var got: Array[int] = []
	for i in 8:
		_draws(interleaved.rng(&"wait"), 3)
		got.append(interleaved.rng(&"catch").randi())
	assert_array(got).is_equal(expected)


# --- AC 2: FNV-1a in our code, published vectors, 64-bit wrap ---

func test_fnv1a_empty_string_is_the_offset_basis() -> void:
	assert_int(Session.fnv1a("")).is_equal(-3750763034362895579)  # 0xcbf29ce484222325


func test_fnv1a_matches_published_vectors() -> void:
	assert_int(Session.fnv1a("a")).is_equal(-5808556873153909620)  # 0xaf63dc4c8601ec8c
	assert_int(Session.fnv1a("foobar")).is_equal(-8821353812377114648)  # 0x85944171f73967e8; needs the 64-bit wrap


func test_stream_seed_is_fnv1a_of_the_name_xor_master() -> void:
	assert_int(Session.derive_seed(&"catch", MASTER)).is_equal(3417964044944570759)
	assert_int(Session.derive_seed(&"needle", MASTER)).is_equal(-1240782562449778295)
	assert_int(Session.derive_seed(&"catch", 0)).is_equal(-4489276035658152084)  # 0xc1b2e33b13ec076c


# --- AC 3: clock-seeded default, MVP streams, build-time registration, typed seeds ---

func test_empty_seeds_still_create_the_three_mvp_streams() -> void:
	var none: Dictionary[StringName, int] = {}
	var s := _session(none)
	for stream: StringName in [&"catch", &"wait", &"audio"]:
		assert_object(s.rng(stream)).is_not_null()


func test_register_stream_adds_a_stream_at_build_time() -> void:
	var s := _session(_fixed_seeds())
	s.register_stream(&"needle", false)
	assert_object(s.rng(&"needle")).is_not_null()


func test_register_stream_after_close_is_refused() -> void:
	var s := _session(_fixed_seeds())
	s.close_registration()
	await assert_error(func() -> void: s.register_stream(&"late", false)) \
		.is_push_error("Session: register_stream(late) after the build")
	await assert_error(func() -> void: s.rng(&"late")) \
		.is_push_error("Session: unknown rng stream late")


func test_registering_a_stream_twice_is_refused() -> void:
	var s := _session(_fixed_seeds())
	await assert_error(func() -> void: s.register_stream(&"catch", true)) \
		.is_push_error("Session: stream catch registered twice")


func test_stream_seeds_is_a_typed_string_name_to_int_dictionary() -> void:
	var cfg := SessionConfig.new()
	assert_bool(cfg.stream_seeds.is_typed()).is_true()
	assert_int(cfg.stream_seeds.get_typed_key_builtin()).is_equal(TYPE_STRING_NAME)
	assert_int(cfg.stream_seeds.get_typed_value_builtin()).is_equal(TYPE_INT)


# --- AC 4: solo identity ---

func test_solo_session_identity() -> void:
	var s := _session(_fixed_seeds())
	assert_array(s.players()).is_equal([0])
	assert_int(s.local_player()).is_equal(0)
	assert_bool(s.is_host()).is_true()
	assert_bool(s.is_solo()).is_true()
	assert_int(Session.HOST).is_equal(0)
	assert_int(Session.WORLD).is_equal(-1)
