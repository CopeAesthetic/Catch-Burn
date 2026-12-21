extends GdUnitTestSuite
## Pond & Area Travel Formula 1 (reach_max_m) and Formula 2 (what is for sale).

const ORDER: Array[StringName] = [&"p1", &"p2", &"p3", &"p4"]


func test_reach_max_defaults_to_198_m() -> void:
	# (50 - 6) x 4.5
	assert_float(PondAreaTravel.reach_max_m(50.0, 6.0, 4.5)).is_equal_approx(198.0, 0.001)


func test_reach_max_is_zero_when_budget_below_walk() -> void:
	assert_float(PondAreaTravel.reach_max_m(5.0, 6.0, 4.5)).is_equal(0.0)


func test_only_the_next_picture_is_for_sale() -> void:
	# Arrange: the party owns pond 1; the buyer logged all 9 at pond 1
	var owned := {&"p1": true}
	var reached := func(key: String) -> bool: return key == "pond:p1"
	# Act / Assert
	assert_bool(PondAreaTravel.picture_for_sale(ORDER, owned, true, &"p2", reached)).is_true()
	assert_bool(PondAreaTravel.picture_for_sale(ORDER, owned, true, &"p3", reached)).is_false()
	assert_bool(PondAreaTravel.picture_for_sale(ORDER, owned, false, &"p2", reached)).is_false()


func test_picture_needs_the_buyers_log() -> void:
	# The Formula 2 example: the host has logged 6, so the host cannot buy
	var owned := {&"p1": true}
	var host := func(_key: String) -> bool: return false
	assert_bool(PondAreaTravel.picture_for_sale(ORDER, owned, true, &"p2", host)).is_false()


func test_owned_picture_is_not_for_sale() -> void:
	var owned := {&"p1": true, &"p2": true}
	var all := func(_key: String) -> bool: return true
	assert_bool(PondAreaTravel.picture_for_sale(ORDER, owned, true, &"p2", all)).is_false()
	assert_bool(PondAreaTravel.picture_for_sale(ORDER, owned, true, &"p3", all)).is_true()


func test_ticket_for_sale_after_area_complete_and_none_past_the_last() -> void:
	# Arrange
	var areas: Array[StringName] = [&"a0", &"a1", &"a2"]
	var reached := func(key: String) -> bool: return key == "area:a0" or key == "area:a2"
	# Act / Assert
	assert_bool(PondAreaTravel.ticket_for_sale(areas, {&"a0": true}, &"a1", reached)).is_true()
	assert_bool(PondAreaTravel.ticket_for_sale(areas, {&"a0": true}, &"a2", reached)).is_false()
	assert_bool(PondAreaTravel.ticket_for_sale(areas, {&"a0": true, &"a1": true}, &"a1", reached)).is_false()
	assert_bool(PondAreaTravel.ticket_for_sale(areas, {&"a0": true, &"a1": true, &"a2": true}, &"a3", reached)).is_false()
