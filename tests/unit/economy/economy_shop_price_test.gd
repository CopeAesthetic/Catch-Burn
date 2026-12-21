extends GdUnitTestSuite
## Economy Formulas 5 and 6 (design/gdd/economy.md AC-13, AC-14).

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
	var content := UnitFixtures.gear_content()
	content["items"].append({"id": "rod_u", "name": "Rod U", "kind": "rod", "rarity": "uncommon", "stats": []})
	content["items"].append({"id": "stick", "name": "Stick", "kind": "rod", "rarity": "legendary", "stats": [], "price_override": 500000})
	content["foods"].append({"id": "burrito", "name": "Burrito", "rarity": "uncommon", "munchies": 45, "hunger": 70})
	content["foods"].append({"id": "ramen", "name": "Ramen", "rarity": "uncommon", "munchies": 45, "hunger": 45})
	var gear := GearDB.new()
	gear.setup(content)
	eco.set_gear(gear)


func test_item_prices_follow_rarity_and_kind() -> void:
	assert_int(eco.item_price(&"rod_u")).is_equal(6000)
	assert_int(eco.item_price(&"line_a")).is_equal(7500)


func test_price_override_wins() -> void:
	assert_int(eco.item_price(&"stick")).is_equal(500000)


func test_food_and_beer_prices() -> void:
	assert_int(eco.food_price(&"burrito")).is_equal(575)
	assert_int(eco.food_price(&"ramen")).is_equal(450)
	assert_int(eco.beer_price()).is_equal(200)


func test_picture_and_ticket_prices_scale_by_area() -> void:
	assert_int(eco.picture_price(0)).is_equal(25000)
	assert_int(eco.ticket_price(1)).is_equal(125000)
	assert_int(eco.picture_price(7)).is_equal(68750)
