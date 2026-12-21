extends GdUnitTestSuite
## Player Controller Formulas 1-4 (walk velocity, look angles in the kayak, kayak heading, kayak
## velocity) against the GDD's worked examples.


func test_walk_eases_toward_full_speed() -> void:
	# Arrange: walk_speed 2.5, walk_response 10, from rest, full forward
	var target := Vector2(0, 2.5)
	# Act
	var v1 := PlayerController.walk_step(Vector2.ZERO, target, 10.0, 0.1, 0.01, true)
	var v3 := PlayerController.walk_step(Vector2.ZERO, target, 10.0, 0.3, 0.01, true)
	# Assert (Formula 1 example: 1.58 m/s after 0.1 s, 2.38 after 0.3 s)
	assert_float(v1.length()).is_equal_approx(1.58, 0.01)
	assert_float(v3.length()).is_equal_approx(2.38, 0.01)


func test_walk_release_decays_then_snaps_to_zero() -> void:
	# Arrange
	var v := Vector2(0, 2.5)
	# Act
	var after := PlayerController.walk_step(v, Vector2.ZERO, 10.0, 0.1, 0.01, false)
	var tiny := PlayerController.walk_step(Vector2(0, 0.012), Vector2.ZERO, 10.0, 0.02, 0.01, false)
	# Assert (0.92 m/s after 0.1 s; below the epsilon with no input it is exactly 0)
	assert_float(after.length()).is_equal_approx(0.92, 0.01)
	assert_bool(tiny == Vector2.ZERO).is_true()


func test_kayak_speeds_follow_the_rental_example() -> void:
	# Arrange: v_max 4.5, paddle_response 1.1, line_out_response_mult 4
	var fwd := PlayerController.kayak_target_speed(1.0, 4.5, 0.6, false)
	# Act
	var after1 := PlayerController.ease_toward(0.0, fwd, 1.1, 1.0)
	var after3 := PlayerController.ease_toward(0.0, fwd, 1.1, 3.0)
	var coast := PlayerController.ease_toward(4.5, 0.0, 1.1, 1.0)
	var held := PlayerController.ease_toward(4.5, PlayerController.kayak_target_speed(1.0, 4.5, 0.6, true), 1.1 * 4.0, 0.5)
	# Assert (Formula 4 example: 3.00, 4.33, 1.50, 0.50 m/s; reverse -2.7)
	assert_float(after1).is_equal_approx(3.00, 0.01)
	assert_float(after3).is_equal_approx(4.33, 0.01)
	assert_float(coast).is_equal_approx(1.50, 0.01)
	assert_float(held).is_equal_approx(0.50, 0.01)
	assert_float(PlayerController.kayak_target_speed(-1.0, 4.5, 0.6, false)).is_equal_approx(-2.7, 0.001)


func test_kayak_turns_at_the_turn_rate_and_d_turns_right() -> void:
	# Arrange: kayak_turn_rate_deg 90
	# Act
	var half := 0.0
	for i in 20:
		half = PlayerController.heading_step(half, -1.0, 90.0, 0.1)   # A alone
	var diag := PlayerController.heading_step(0.0, -0.707, 90.0, 1.0)  # W and A
	var right := PlayerController.heading_step(0.0, 1.0, 90.0, 0.1)    # D
	# Assert (A alone: a half turn in 2.0 s; W+A 63.6 deg/s; D lowers Godot's yaw, a right turn)
	assert_float(absf(half)).is_equal_approx(180.0, 0.01)
	assert_float(diag).is_equal_approx(63.6, 0.1)
	assert_float(right).is_less(0.0)


func test_head_turn_is_clamped_and_responds_at_once() -> void:
	# Arrange: heading 0, head_turn_max_deg 90, head at 70
	# Act: 35 deg more is cut at 90; 7 back gives 83
	var clamped := PlayerController.clamp_head(0.0, 70.0 + 35.0, 90.0)
	var back := PlayerController.clamp_head(0.0, clamped - 7.0, 90.0)
	var wrapped := PlayerController.clamp_head(170.0, -170.0, 90.0)   # 20 deg across the wrap
	# Assert
	assert_float(clamped).is_equal_approx(90.0, 0.001)
	assert_float(back).is_equal_approx(83.0, 0.001)
	assert_float(wrapped).is_equal_approx(190.0, 0.001)
