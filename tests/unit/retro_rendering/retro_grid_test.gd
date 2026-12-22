extends GdUnitTestSuite
## Retro Rendering Formula 1 (internal resolution): H_int 270, W_int even and computed in integers
## (2 x floor((270 w + h) / 2h), rounding half up), clamped to 360 at 4:3 (bars top and bottom) and
## 646 at 21:9 (bars left and right); the world fills the used rectangle with no crop.


func test_gdd_examples() -> void:
	# Arrange / Act
	var deck := RetroGrid.compute(Vector2i(1280, 800))
	var fhd := RetroGrid.compute(Vector2i(1920, 1080))
	var ultra := RetroGrid.compute(Vector2i(3440, 1440))
	var laptop := RetroGrid.compute(Vector2i(1366, 768))
	# Assert (Formula 1 example)
	assert_int(deck.w_int).is_equal(432)
	assert_float(deck.scale).is_equal_approx(2.963, 0.001)
	assert_int(fhd.w_int).is_equal(480)
	assert_float(fhd.scale).is_equal(4.0)
	assert_int(ultra.w_int).is_equal(646)
	assert_float(ultra.scale_x).is_equal_approx(5.325, 0.001)
	assert_bool(ultra.used_rect == Rect2i(0, 0, 3440, 1440)).is_true()
	assert_int(laptop.w_int).is_equal(480)
	assert_float(laptop.scale_x).is_equal_approx(2.846, 0.001)


func test_width_rounds_half_up_to_the_nearest_even() -> void:
	# Arrange: 270 x 1926 / 1080 = 481.5, so W_int = 2 x round(240.75) = 482
	# Act
	var g := RetroGrid.compute(Vector2i(1926, 1080))
	# Assert
	assert_int(g.w_int).is_equal(482)
	assert_int(g.w_int % 2).is_equal(0)
	assert_bool(g.used_rect == Rect2i(0, 0, 1926, 1080)).is_true()


func test_narrower_than_4_3_gets_bars_top_and_bottom() -> void:
	# Arrange: a square 1000 x 1000 window
	# Act
	var g := RetroGrid.compute(Vector2i(1000, 1000))
	# Assert: 360 x 270 at 4:3 fills the full width, 750 rows tall, centred; pixels stay square
	assert_int(g.w_int).is_equal(360)
	assert_bool(g.used_rect == Rect2i(0, 125, 1000, 750)).is_true()
	assert_float(g.scale).is_equal_approx(750.0 / 270.0, 0.0001)
	assert_float(g.scale_x).is_equal_approx(g.scale, 0.0001)


func test_wider_than_21_9_gets_bars_left_and_right() -> void:
	# Arrange: 32:9 at 1440 rows
	# Act
	var g := RetroGrid.compute(Vector2i(5120, 1440))
	# Assert: 646 columns at scale 5.333 = 3445 pixels, centred
	assert_int(g.w_int).is_equal(646)
	assert_int(g.used_rect.size.y).is_equal(1440)
	assert_int(g.used_rect.size.x).is_equal(3445)
	assert_int(g.used_rect.position.x).is_equal((5120 - 3445) / 2)


func test_same_window_always_gives_the_same_grid() -> void:
	# Arrange / Act
	var a := RetroGrid.compute(Vector2i(2560, 1080))
	var b := RetroGrid.compute(Vector2i(2560, 1080))
	# Assert
	assert_int(a.w_int).is_equal(b.w_int)
	assert_int(a.w_int).is_equal(640)
