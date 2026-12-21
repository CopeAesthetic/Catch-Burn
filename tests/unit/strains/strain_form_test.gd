extends GdUnitTestSuite
## The concentrate form (Strains & Unlock Chain rule 2; Inventory & Storage Formula 3;
## Economy Formula 4; Chill Meter & Smoking rule 4). A kind is one strain in one form; concentrate
## kinds carry the "@c" suffix.

var cat: StrainCatalogue


func before_test() -> void:
	cat = StrainCatalogue.new()
	cat.setup(UnitFixtures.strain_content())


func test_kind_id_concentrate_round_trips_to_strain() -> void:
	# Arrange
	var k := StrainCatalogue.kind_id(&"s3", &"concentrate")
	# Act / Assert
	assert_str(String(k)).is_equal("s3@c")
	assert_str(String(StrainCatalogue.strain_of(k))).is_equal("s3")
	assert_bool(StrainCatalogue.is_concentrate(k)).is_true()
	assert_bool(StrainCatalogue.is_concentrate(&"s3")).is_false()
	assert_str(String(StrainCatalogue.kind_id(&"s3", &"flower"))).is_equal("s3")


func test_concentrate_kind_reads_its_strain_record() -> void:
	# Arrange
	var k := StrainCatalogue.kind_id(&"s3", &"concentrate")
	# Act / Assert
	assert_int(cat.tier(k)).is_equal(3)
	assert_str(String(cat.pond(k))).is_equal("pond_a")
	assert_bool(cat.is_strain(k)).is_true()
	assert_str(cat.display_name(k)).is_equal("S Three (concentrate)")


func test_concentrate_price_is_conc_mult_times_flower() -> void:
	# Arrange
	var events: EventHub = auto_free(EventHub.new())
	var save := SaveRegistry.new()
	var log: FishingLogUnc = auto_free(FishingLogUnc.new())
	log.setup(events, UnitFixtures.fish_db(), save)
	var eco: Economy = auto_free(Economy.new())
	eco.setup(events, UnitFixtures.fish_db(), cat, log, save, UnitFixtures.economy_knobs())
	# Act
	var flower := eco.strain_price(&"s3", 1000)
	var conc := eco.strain_price(&"s3@c", 1000)
	# Assert: Economy Formula 4, 1 g of Top Shelf: $35.00 flower, x3 concentrate
	assert_int(flower).is_equal(3500)
	assert_int(conc).is_equal(10500)


func test_usable_kinds_follow_the_equipped_form() -> void:
	# Arrange: Chill Meter AC-5's Cooler, in slot order
	var kinds: Array[StringName] = [&"s1", &"s2", &"s1", &"s2@c"]
	# Act
	var flower := ChillMeterSmoking.usable_kinds(kinds, false)
	var conc := ChillMeterSmoking.usable_kinds(kinds, true)
	# Assert: each kind once, the concentrate skipped for flower items and vice versa
	assert_array(flower).is_equal([&"s1", &"s2"])
	assert_array(conc).is_equal([&"s2@c"])
