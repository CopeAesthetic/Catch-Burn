extends GdUnitTestSuite
## Inventory & Storage Formula 2 (keep rank and the full-stringer decision, rule 3) and Formula 3's
## hit check.


static func _e(rarity: int, wf: float, fresh: bool = true, trophy: bool = false, junk: bool = false) -> Dictionary:
	return {"catch": UnitFixtures.catch_dict("x", rarity, wf, trophy, junk), "fresh": fresh}


func test_a_fresh_rare_bumps_the_lightest_common() -> void:
	# Arrange (Formula 2 example 1): five fresh Commons, the lightest at 0.12
	var st := [_e(0, 0.5), _e(0, 0.12), _e(0, 0.3), _e(0, 0.9), _e(0, 0.12)]
	# Act
	var lo := InventoryStorage.bump_index(st, _e(2, 0.1))
	# Assert: the earliest of the two lightest goes
	assert_int(lo).is_equal(1)


func test_spoiled_fish_go_before_fresh_and_by_rarity() -> void:
	# Arrange (example 2): all spoiled, four Commons and a Legendary; a fresh Common lands
	var st := [_e(4, 0.5, false), _e(0, 0.4, false), _e(0, 0.2, false), _e(0, 0.6, false), _e(0, 0.9, false)]
	# Act / Assert
	assert_int(InventoryStorage.bump_index(st, _e(0, 0.05))).is_equal(2)


func test_junk_never_bumps_and_a_tie_keeps_what_you_have() -> void:
	# Arrange (example 3)
	var st := [_e(0, 0.5), _e(1, 0.5)]
	# Act / Assert
	assert_int(InventoryStorage.bump_index(st, _e(0, 0.0, true, false, true))).is_equal(-1)
	assert_int(InventoryStorage.bump_index(st, _e(0, 0.5))).is_equal(-1)
	assert_bool(InventoryStorage.rank_above(InventoryStorage.keep_rank(_e(0, 0.5, true, true)), InventoryStorage.keep_rank(_e(0, 0.9)))).is_true()


func test_hit_check_passes_the_shipped_numbers_and_refuses_a_heavy_base() -> void:
	# Arrange
	var gear := {"starting_kit": {"equipped": {"smoking_item": "one_hitter"}}, "items": [
		{"id": "one_hitter", "kind": "smoking_item", "stats": [{"key": "grams_per_hit", "factor": 0.5}]},
		{"id": "nectar", "kind": "smoking_item", "flags": ["needs_concentrate"], "stats": [{"key": "grams_per_hit", "factor": 1.0}]}]}
	var k := {"flower_cap_mg": 7000, "conc_cap_mg": 2000, "food_cap": 5, "min_hits_per_stack": 20}
	var ok := DataReport.new()
	var bad := DataReport.new()
	# Act (Formula 3: 7000 / 100 = 70 and 2000 / 80 = 25 pass; 2000 / 150 = 13.3 fails)
	InventoryStorage.check_hits(k, {"grams_base_mg_flower": 200, "grams_base_mg_concentrate": 80}, gear, ok)
	InventoryStorage.check_hits(k, {"grams_base_mg_flower": 200, "grams_base_mg_concentrate": 150}, gear, bad)
	# Assert
	assert_bool(ok.ok()).is_true()
	assert_str(bad.text()).contains("concentrate")
