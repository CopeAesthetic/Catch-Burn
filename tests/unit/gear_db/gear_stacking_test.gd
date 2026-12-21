extends GdUnitTestSuite
## Gear & Item Database Formula 1 with per-key limits, the mask rule and lure bias
## (design/gdd/gear-item-database.md; Fish DB Formula 2).

var gear: GearDB


func before_test() -> void:
	gear = UnitFixtures.gear_db()


func test_percent_stack_is_capped_by_per_key_cap() -> void:
	# rod_b +25% and rod_c +25% = +50%, capped at +30%.
	var v := gear.resolve(&"cast_distance", 10.0, [&"rod_b", &"rod_c"])
	assert_float(v).is_equal_approx(13.0, 1e-6)


func test_flat_stack_is_capped_by_flat_max() -> void:
	# 0.3 + 0.3 = 0.6, capped at 0.5.
	var v := gear.resolve(&"hookset_window", 1.0, [&"rod_b", &"line_a"])
	assert_float(v).is_equal_approx(1.5, 1e-6)


func test_explicit_bounds_override_data_limits() -> void:
	var v := gear.resolve(&"cast_distance", 10.0, [&"rod_b", &"rod_c"], INF, -0.5, 1.0)
	assert_float(v).is_equal_approx(15.0, 1e-6)


func test_mask_counts_only_with_a_smoking_item() -> void:
	assert_float(gear.resolve(&"chill_per_hit", 2.0, [&"mask"])).is_equal_approx(2.0, 1e-6)
	assert_float(gear.resolve(&"chill_per_hit", 2.0, [&"mask", &"pipe"])).is_equal_approx(6.0, 1e-6)


func test_lure_of_returns_tag_and_bias() -> void:
	var lure := gear.lure_of([&"rod_a", &"lure_bass"])
	assert_str(String(lure["tag"])).is_equal("bass")
	assert_float(lure["bias"]).is_equal_approx(3.0, 1e-6)
	assert_bool(gear.lure_of([&"rod_a"]).is_empty()).is_true()


func test_lure_bias_shifts_common_pick_toward_tag() -> void:
	var db := UnitFixtures.fish_db()
	var counts := {&"c1": 0, &"c2": 0}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var req := CatchRequest.new()
	req.pond = UnitFixtures.POND
	req.tier = 1
	req.chill_state = 1
	req.logged = {&"c1": true, &"c2": true, &"u1": true}
	req.lure_tag = &"bass"
	req.lure_bias = 3.0
	for i in 2000:
		var r := db.roll(req, rng)
		if counts.has(r.entry):
			counts[r.entry] += 1
	# c2 (bass) should take about 3/4 of the commons.
	var share := float(counts[&"c2"]) / float(counts[&"c1"] + counts[&"c2"])
	assert_float(share).is_between(0.70, 0.80)


func test_items_of_kind_lists_catalogue_order() -> void:
	assert_array(gear.items_of_kind(&"rod")).is_equal([&"rod_a", &"rod_b", &"rod_c"])


func test_card_lines_show_modifiers_in_words() -> void:
	var lines := gear.card_lines(&"rod_b")
	assert_str(lines[0]).is_equal("cast distance +25%")
	assert_str(lines[1]).is_equal("hookset window +0.3")
