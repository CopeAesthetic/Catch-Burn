extends GdUnitTestSuite
## Strains & Unlock Chain rules 6-8 (Formula 1): unlocks read the Fishing Log's persistent rarity
## milestones (AC-5, AC-6, AC-8, AC-13, AC-14), never fall back when data grows (AC-10), and raise
## nothing on a load (AC-7, AC-10). Fixture pond: c1 c2 Common, u1, r1, e1, l1, ll1 (Lost Legend);
## strains s1-s4 are its tiers 1-4.

var events: EventHub
var save: SaveRegistry
var log: FishingLogUnc
var strains: StrainsUnlockChain
var cat: StrainCatalogue
var unlocked: Array = []


func _build(fish: FishDB) -> void:
	events = auto_free(EventHub.new())
	save = SaveRegistry.new()
	cat = StrainCatalogue.new()
	cat.setup(UnitFixtures.strain_content())
	log = auto_free(FishingLogUnc.new())
	log.setup(events, fish, save)
	log.set_content({"titles": ["T0", "T1"], "stories": [], "tips": [], "quotes": [{"id": "q", "text": "q"}]},
		{"tip_chance": 0.0, "title_threshold": [0, "all"]}, cat.is_strain, DataReport.new())
	strains = auto_free(StrainsUnlockChain.new())
	strains.setup(events, fish, log, cat)
	save.close_registration()
	save.new_game()
	unlocked.clear()
	events.strain_unlocked.connect(func(_p: int, s: StringName) -> void: unlocked.append(String(s)))


func before_test() -> void:
	_build(UnitFixtures.fish_db())


func _fish_with(extra: Array, drop: Array) -> FishDB:
	var c := UnitFixtures.fish_content()
	var entries: Array = []
	for e: Dictionary in c["entries"]:
		if not drop.has(String(e["id"])):
			entries.append(e)
	entries.append_array(extra)
	c["entries"] = entries
	var db := FishDB.new()
	db.setup(c, UnitFixtures.fish_knobs())
	return db


func _land(entry: String) -> void:
	var r := CatchResult.new()
	r.entry = StringName(entry)
	var ri := FishDB.RARITIES.find(StringName(String(log._fish.entry(StringName(entry)).get("rarity", "common"))))
	r.rarity_index = maxi(ri, 0)
	r.rarity = FishDB.RARITIES[r.rarity_index]
	r.pond = UnitFixtures.POND
	r.weight_lb = 1.0
	events.announce_fish_landed(0, r)


func test_new_game_has_every_strain_locked() -> void:
	# Arrange / Act / Assert (AC-10, last clause; AC-14)
	for s in ["s1", "s2", "s3", "s4"]:
		assert_bool(strains.can_buy(0, StringName(s))).is_false()
	assert_int(strains.highest_unlocked_tier(0, UnitFixtures.POND)).is_equal(0)


func test_last_common_unlocks_reggie_once_in_the_same_step() -> void:
	# Arrange
	_land("c1")
	assert_bool(strains.can_buy(0, &"s1")).is_false()
	# Act
	_land("c2")
	# Assert (AC-5)
	assert_bool(strains.can_buy(0, &"s1")).is_true()
	assert_array(unlocked).is_equal(["s1"])
	assert_bool(strains.can_buy(0, &"s2")).is_false()


func test_uncommons_and_rares_unlock_their_own_tiers() -> void:
	# Act
	_land("u1")
	# Assert (AC-5: each tier on its own)
	assert_bool(strains.can_buy(0, &"s2")).is_true()
	assert_bool(strains.can_buy(0, &"s3")).is_false()
	_land("r1")
	assert_bool(strains.can_buy(0, &"s3")).is_true()
	assert_array(unlocked).is_equal(["s2", "s3"])


func test_straight_fire_needs_the_lost_legend_not_a_finished_pond() -> void:
	# Arrange
	for e in ["c1", "c2", "u1", "r1", "e1", "l1"]:
		_land(e)
	# Assert (AC-6)
	assert_bool(strains.can_buy(0, &"s4")).is_false()
	unlocked.clear()
	# Act
	_land("ll1")
	# Assert
	assert_bool(strains.can_buy(0, &"s4")).is_true()
	assert_array(unlocked).is_equal(["s4"])


func test_rares_without_commons_unlock_top_shelf_only() -> void:
	# Act
	_land("r1")
	# Assert (AC-13, AC-14 out of order)
	assert_bool(strains.can_buy(0, &"s3")).is_true()
	assert_bool(strains.can_buy(0, &"s1")).is_false()
	assert_int(strains.highest_unlocked_tier(0, UnitFixtures.POND)).is_equal(3)


func test_locked_strain_cannot_be_bought_in_either_form() -> void:
	# Arrange
	_land("c1")
	# Assert (AC-8)
	assert_bool(strains.can_buy(0, &"s1")).is_false()
	assert_bool(strains.can_buy(0, &"s1@c")).is_false()
	_land("c2")
	assert_bool(strains.can_buy(0, &"s1")).is_true()
	assert_bool(strains.can_buy(0, &"s1@c")).is_true()


func test_unlock_survives_a_load_where_data_adds_a_common() -> void:
	# Arrange
	_land("c1")
	_land("c2")
	var plain: Dictionary = JSON.parse_string(JSON.stringify(log._to_plain(0)))
	_build(_fish_with([{"id": "c3", "name": "C3", "pond": "pond_a", "rarity": "common", "weight_min_lb": 0.5, "weight_max_lb": 1.5, "tags": ["panfish"]}], []))
	# Act
	log._from_plain(0, plain)
	# Assert (AC-10, AC-7)
	assert_bool(strains.can_buy(0, &"s1")).is_true()
	assert_array(unlocked).is_empty()


func test_load_backfills_an_unlock_silently_when_data_drops_the_missing_common() -> void:
	# Arrange
	_land("c1")
	var plain: Dictionary = JSON.parse_string(JSON.stringify(log._to_plain(0)))
	_build(_fish_with([], ["c2"]))
	# Act
	log._from_plain(0, plain)
	# Assert (AC-10 second clause, AC-7)
	assert_bool(strains.can_buy(0, &"s1")).is_true()
	assert_array(unlocked).is_empty()
