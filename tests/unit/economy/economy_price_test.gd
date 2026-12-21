extends GdUnitTestSuite
## Economy Formulas 1, 2 and 4 (design/gdd/economy.md) with fixed knobs.

var eco: Economy


func before_test() -> void:
	var events: EventHub = auto_free(EventHub.new())
	var fish := UnitFixtures.fish_db()
	var cat := StrainCatalogue.new()
	cat.setup(UnitFixtures.strain_content())
	var save := SaveRegistry.new()
	var log: FishingLogUnc = auto_free(FishingLogUnc.new())
	log.setup(events, fish, save)
	eco = auto_free(Economy.new())
	eco.setup(events, fish, cat, log, save, UnitFixtures.economy_knobs())
	save.close_registration()
	save.new_game()


func test_common_full_price_adds_weight_bonus() -> void:
	# 200 * 1.0 * (1 + 0.5 * 0.5) = 250
	assert_int(eco.full_price(0, UnitFixtures.catch_dict("c1", 0, 0.5), 0)).is_equal(250)


func test_trophy_doubles_full_price() -> void:
	# 200 * (1 + 0.5) * 2 = 600
	assert_int(eco.full_price(0, UnitFixtures.catch_dict("c1", 0, 1.0, true), 0)).is_equal(600)


func test_legendary_repeat_sales_decay_to_floor() -> void:
	var c := UnitFixtures.catch_dict("l1", 4, 0.0)
	c["rarity"] = "legendary"
	assert_int(eco.full_price(0, c, 0)).is_equal(8000)
	assert_int(eco.full_price(0, c, 1)).is_equal(4800)
	assert_int(eco.full_price(0, c, 5)).is_equal(3200)


func test_lost_legend_has_no_price() -> void:
	assert_int(eco.full_price(0, UnitFixtures.catch_dict("ll1", 5, 0.5), 0)).is_equal(0)


func test_quick_price_is_half_base_without_weight() -> void:
	assert_int(eco.quick_price(0, UnitFixtures.catch_dict("u1", 1, 1.0))).is_equal(250)


func test_junk_pays_floor_of_band_midpoint() -> void:
	# tire band 50..101 -> floor(75.5) = 75
	assert_int(eco.full_price(0, UnitFixtures.catch_dict("tire", 0, 0.0, false, true), 0)).is_equal(75)


func test_strain_price_scales_with_mg() -> void:
	assert_int(eco.strain_price(&"s1", 1000)).is_equal(1000)
	assert_int(eco.strain_price(&"s3", 500)).is_equal(1750)


func test_spend_refuses_more_than_cash() -> void:
	eco.add_cash(0, 500, &"test")
	assert_bool(eco.spend(0, 501, &"test")).is_false()
	assert_int(eco.cash(0)).is_equal(500)
	assert_bool(eco.spend(0, 500, &"test")).is_true()
	assert_int(eco.cash(0)).is_equal(0)


func test_format_cents_pads_two_digits() -> void:
	assert_str(Economy.format_cents(532)).is_equal("$5.32")
	assert_str(Economy.format_cents(5)).is_equal("$0.05")
	assert_str(Economy.format_cents(120000)).is_equal("$1,200.00")
	assert_str(Economy.format_cents(123456789)).is_equal("$1,234,567.89")
	assert_str(Economy.format_cents(-150)).is_equal("-$1.50")


func test_box_pricing_refuses_bad_rarity_and_keeps_the_rest() -> void:
	# Arrange (Economy AC-4, Deliveries AC-6): a valid Common and a catch of rarity 7
	var box := [
		{"dropper": 0, "fresh": true, "seq": 1, "catch": UnitFixtures.catch_dict("c1", 0, 0.5)},
		{"dropper": 0, "fresh": true, "seq": 2, "catch": UnitFixtures.catch_dict("c1", 7, 0.5)},
	]
	# Act
	var out := eco.price_box(box)
	# Assert: only the valid one is paid
	assert_int((out[0]["lines"] as Array).size()).is_equal(1)
	assert_int(int(out[0]["total"])).is_equal(250)
	assert_bool(Economy.sellable(box[1]["catch"])).is_false()
	assert_bool(Economy.sellable(UnitFixtures.catch_dict("tire", 0, 0.0, false, true))).is_true()
