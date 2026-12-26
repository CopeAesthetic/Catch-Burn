extends GdUnitTestSuite
## HUD & Catch Banner, UI Requirements: a meter's label never spills off the screen. It starts at its
## bar's left edge, and a line wider than the bar grows to the left instead, ending at the bar's right edge.

const BAR_LEFT := 950.0
const BAR_WIDTH := 310.0


func test_label_narrower_than_its_bar_starts_at_the_bar() -> void:
	# Arrange / Act / Assert
	assert_float(HudText.meter_label_x(120.0, BAR_LEFT, BAR_WIDTH)).is_equal(BAR_LEFT)


func test_label_as_wide_as_its_bar_starts_at_the_bar() -> void:
	# Arrange / Act / Assert
	assert_float(HudText.meter_label_x(BAR_WIDTH, BAR_LEFT, BAR_WIDTH)).is_equal(BAR_LEFT)


func test_label_wider_than_its_bar_ends_at_the_bars_right_edge() -> void:
	# Arrange: a long strain name
	var width := 380.0
	# Act
	var x := HudText.meter_label_x(width, BAR_LEFT, BAR_WIDTH)
	# Assert
	assert_float(x + width).is_equal(BAR_LEFT + BAR_WIDTH)
