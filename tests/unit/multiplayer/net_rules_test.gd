extends GdUnitTestSuite
## Multiplayer Formulas 1-4 and 6-9, and rule 6's join checks (design/gdd/multiplayer.md).

const POND := {"code": "K7P4QX", "open": true, "version": "0.1", "host_id": "dev:1", "ids": [], "host_name": "Sam"}


func _hello(over: Dictionary = {}) -> Dictionary:
	var h := {"code": "K7P4QX", "via_invite": false, "version": "0.1", "steam_id": "dev:2"}
	h.merge(over, true)
	return h


func _pond(over: Dictionary = {}) -> Dictionary:
	var p := POND.duplicate(true)
	p.merge(over, true)
	return p


func test_draw_code_six_symbols_from_alphabet() -> void:
	# Arrange
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# Act
	var code := NetRules.draw_code(rng)
	# Assert
	assert_int(code.length()).is_equal(6)
	for c in code:
		assert_bool(NetRules.CODE_ALPHABET.contains(c)).is_true()
	assert_str(NetRules.show_code("K7P4QX")).is_equal("K7P-4QX")


func test_read_code_ignores_case_dash_and_spaces() -> void:
	assert_dict(NetRules.read_code("k7p 4qx")).is_equal({"kind": "code", "code": "K7P4QX"})
	assert_dict(NetRules.read_code("K7P-4QX")).is_equal({"kind": "code", "code": "K7P4QX"})


func test_read_code_digits_alone_refused_fallback_read() -> void:
	assert_str(String(NetRules.read_code("109775241234567890")["kind"])).is_equal("bad")
	var fb := NetRules.read_code("109775241234567890 K7P-4QX")
	assert_str(String(fb["kind"])).is_equal("fallback")
	assert_str(String(fb["lobby"])).is_equal("109775241234567890")
	assert_str(String(fb["code"])).is_equal("K7P4QX")
	assert_str(String(NetRules.read_code("K7P-4Q0")["kind"])).is_equal("bad")   # 0 is not in the alphabet


func test_join_refusal_checks_run_in_order() -> void:
	assert_str(NetRules.join_refusal(_hello(), _pond())).is_empty()
	assert_str(NetRules.join_refusal(_hello({"code": "AAAAAA"}), _pond({"open": false}))).is_equal("No pond with that code.")
	assert_str(NetRules.join_refusal(_hello({"code": "AAAAAA", "via_invite": true}), _pond({"open": false}))).is_equal("Sam closed the pond.")
	assert_str(NetRules.join_refusal(_hello({"version": "0.2"}), _pond())).is_equal("You and Sam are on different versions. Update and try again.")
	assert_str(NetRules.join_refusal(_hello({"steam_id": "dev:1"}), _pond())).is_equal("You're already in this game.")
	assert_str(NetRules.join_refusal(_hello(), _pond({"ids": ["dev:2"]}))).is_equal("You're already in this game.")
	assert_str(NetRules.join_refusal(_hello({"steam_id": "dev:9"}), _pond({"ids": ["a", "b", "c"]}))).is_equal("Sam's pond is full (4/4).")


func test_free_slot_lowest_reused() -> void:
	assert_int(NetRules.free_slot([0])).is_equal(1)
	assert_int(NetRules.free_slot([0, 1, 3])).is_equal(2)
	assert_int(NetRules.free_slot([0, 1, 2, 3])).is_equal(-1)


func test_hookset_accept_gdd_examples() -> void:
	# 120 ms round trip, press at 1.40 s, arrives 1.52 s: accepted. 900 ms: arrives 2.30 s, capped limit 2.25: dropped.
	assert_bool(NetRules.hookset_accept(1.40, 1.52, 1.5, 0.12, 0.5, 0.25, true)).is_true()
	assert_bool(NetRules.hookset_accept(1.40, 2.30, 1.5, 0.9, 0.5, 0.25, true)).is_false()
	assert_bool(NetRules.hookset_accept(1.40, 1.52, 1.5, 0.12, 0.5, 0.25, false)).is_false()
	assert_bool(NetRules.hookset_accept(1.51, 1.6, 1.5, 0.12, 0.5, 0.25, true)).is_false()


func test_clock_follow_gdd_rates() -> void:
	var rate := 1.0 / 60.0
	# 0.5 s ahead: runs at 0.9x. 2 s behind: 1.4x. Over snap: jumps.
	var ahead := NetRules.clock_follow(12.0 + 0.5 * rate, 12.0, true, rate, 0.0, 0.0, 1.0, 5.0, 10.0)
	assert_float((ahead - (12.0 + 0.5 * rate)) / rate).is_equal_approx(0.9, 0.001)
	var behind := NetRules.clock_follow(12.0 - 2.0 * rate, 12.0, true, rate, 0.0, 0.0, 1.0, 5.0, 10.0)
	assert_float((behind - (12.0 - 2.0 * rate)) / rate).is_equal_approx(1.4, 0.001)
	assert_float(NetRules.clock_follow(11.0, 12.0, true, rate, 0.0, 0.0, 0.016, 5.0, 10.0)).is_equal_approx(12.0, 0.0001)
	assert_float(NetRules.clock_follow(12.0 + 20.0 * rate, 12.0, true, rate, 0.0, 0.0, 1.0, 5.0, 10.0)).is_equal_approx(12.0 + 20.0 * rate, 0.0001)


func test_pass_target_gdd_example() -> void:
	# Sam 2.4 m away 20 deg off; Alex 1.8 m away 50 deg off: only Sam is in the 60 deg cone.
	var aim := Vector2(1, 0)
	var sam := Vector2.from_angle(deg_to_rad(20)) * 2.4
	var alex := Vector2.from_angle(deg_to_rad(50)) * 1.8
	assert_int(NetRules.pass_target(Vector2.ZERO, aim, {1: alex, 2: sam}, 3.0, 60.0)).is_equal(2)
	assert_int(NetRules.pass_target(Vector2.ZERO, aim, {1: Vector2(4, 0)}, 3.0, 60.0)).is_equal(-1)
	assert_int(NetRules.pass_target(Vector2.ZERO, aim, {3: Vector2(2, 0), 1: Vector2(2, 0)}, 3.0, 60.0)).is_equal(1)


func test_bump_push_gdd_examples() -> void:
	var n := Vector2(1, 0)
	var ram := NetRules.bump_push(Vector2(4.5, 0), Vector2.ZERO, n, 1.0, 0.3, false)
	assert_float((ram["b"] as Vector2).length()).is_equal_approx(4.5, 0.001)
	assert_bool(NetRules.tips(ram["b"], 5.0, true, false)).is_false()
	var head_on := NetRules.bump_push(Vector2(4.5, 0), Vector2(-4.5, 0), n, 1.0, 0.3, false)
	assert_bool(NetRules.tips(head_on["a"], 5.0, true, false)).is_true()
	assert_bool(NetRules.tips(head_on["a"], 5.0, true, true)).is_false()
	assert_dict(NetRules.bump_push(Vector2(0, 3), Vector2(0, 3), n, 1.0, 0.3, false)).is_empty()
	assert_dict(NetRules.bump_push(Vector2(4.5, 0), Vector2.ZERO, n, 1.0, 0.3, true)).is_empty()


func test_voice_gain_and_join_position() -> void:
	assert_float(NetRules.voice_gain(22.5, 5.0, 40.0)).is_equal_approx(0.5, 0.0001)
	assert_float(NetRules.voice_gain(60.0, 5.0, 40.0)).is_equal(0.0)
	assert_float(NetRules.voice_gain(2.0, 5.0, 40.0, 1.0, true)).is_equal(0.0)
	var jp := Transform3D(Basis.IDENTITY, Vector3(10, 0, 5))
	assert_vector(NetRules.join_position(jp, 2, 1.2).origin).is_equal_approx(Vector3(8.8, 0, 5), Vector3.ONE * 0.001)
	assert_vector(NetRules.join_position(jp, 4, 1.2).origin).is_equal_approx(Vector3(11.2, 0, 5), Vector3.ONE * 0.001)
