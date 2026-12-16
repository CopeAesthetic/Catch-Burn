extends UnitCase
## Economy Formulas 1, 2 and 4 (design/gdd/economy.md) with fixed knobs.

var eco: Economy


func before_each() -> void:
	var events: EventHub = own(EventHub.new())
	var fish := UnitFixtures.fish_db()
	var cat := StrainCatalogue.new()
	cat.setup(UnitFixtures.strain_content())
	var save := SaveRegistry.new()
	var log: FishingLogUnc = own(FishingLogUnc.new())
	log.setup(events, fish, save)
	eco = own(Economy.new())
	eco.setup(events, fish, cat, log, save, UnitFixtures.economy_knobs())
	save.close_registration()
	save.new_game()


func test_common_full_price_adds_weight_bonus() -> void:
	# 200 * 1.0 * (1 + 0.5 * 0.5) = 250
	assert_eq(eco.full_price(0, UnitFixtures.catch_dict("c1", 0, 0.5), 0), 250, "common at half weight")


func test_trophy_doubles_full_price() -> void:
	# 200 * (1 + 0.5) * 2 = 600
	assert_eq(eco.full_price(0, UnitFixtures.catch_dict("c1", 0, 1.0, true), 0), 600, "trophy common")


func test_legendary_repeat_sales_decay_to_floor() -> void:
	var c := UnitFixtures.catch_dict("l1", 4, 0.0)
	c["rarity"] = "legendary"
	assert_eq(eco.full_price(0, c, 0), 8000, "first sale")
	assert_eq(eco.full_price(0, c, 1), 4800, "second sale (x0.6)")
	assert_eq(eco.full_price(0, c, 5), 3200, "floored at x0.4")


func test_lost_legend_has_no_price() -> void:
	assert_eq(eco.full_price(0, UnitFixtures.catch_dict("ll1", 5, 0.5), 0), 0, "lost legend")


func test_quick_price_is_half_base_without_weight() -> void:
	assert_eq(eco.quick_price(0, UnitFixtures.catch_dict("u1", 1, 1.0)), 250, "uncommon quick sell")


func test_junk_pays_floor_of_band_midpoint() -> void:
	assert_eq(eco.full_price(0, UnitFixtures.catch_dict("tire", 0, 0.0, false, true), 0), 75, "tire (50..101)")


func test_strain_price_scales_with_mg() -> void:
	assert_eq(eco.strain_price(&"s1", 1000), 1000, "1 g tier 1")
	assert_eq(eco.strain_price(&"s3", 500), 1750, "0.5 g tier 3")


func test_spend_refuses_more_than_cash() -> void:
	eco.add_cash(0, 500, &"test")
	assert_false(eco.spend(0, 501, &"test"), "overspend refused")
	assert_eq(eco.cash(0), 500, "cash unchanged")
	assert_true(eco.spend(0, 500, &"test"), "exact spend")
	assert_eq(eco.cash(0), 0, "cash spent")


func test_format_cents_pads_two_digits() -> void:
	assert_eq(Economy.format_cents(532), "$5.32", "532")
	assert_eq(Economy.format_cents(5), "$0.05", "5")
	assert_eq(Economy.format_cents(120000), "$1200.00", "120000")
