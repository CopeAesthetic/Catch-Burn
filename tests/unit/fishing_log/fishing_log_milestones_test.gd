extends GdUnitTestSuite
## Fishing Log rule 6-7: has_reached("pond:<id>") and ("area:<id>"), and area_completed.

var events: EventHub
var log: FishingLogUnc
var areas_done: Array = []


func before_test() -> void:
	events = auto_free(EventHub.new())
	var save := SaveRegistry.new()
	log = auto_free(FishingLogUnc.new())
	log.setup(events, UnitFixtures.fish_db(), save)
	save.close_registration()
	save.new_game()
	areas_done.clear()
	events.area_completed.connect(func(p: int, a: StringName) -> void: areas_done.append([p, a]))


func _land(entry: String, ri: int) -> void:
	var r := CatchResult.new()
	r.entry = StringName(entry)
	r.rarity_index = ri
	r.rarity = [&"common", &"uncommon", &"rare", &"epic", &"legendary", &"lost_legend"][ri]
	r.pond = UnitFixtures.POND
	r.weight_lb = 1.0
	events.announce_fish_landed(0, r)


func test_pond_not_reached_until_every_non_legend_entry_logged() -> void:
	# Arrange / Act: all but the Legendary
	for pair: Array in [["c1", 0], ["c2", 0], ["u1", 1], ["r1", 2], ["e1", 3]]:
		_land(pair[0], pair[1])
	# Assert
	assert_bool(log.has_reached(0, "pond:pond_a")).is_false()
	assert_bool(log.has_reached(0, "area:north_east")).is_false()
	assert_array(areas_done).is_empty()


func test_last_entry_reaches_pond_and_area_and_emits_once() -> void:
	# Arrange
	for pair: Array in [["c1", 0], ["c2", 0], ["u1", 1], ["r1", 2], ["e1", 3]]:
		_land(pair[0], pair[1])
	# Act
	_land("l1", 4)
	_land("l1", 4)
	# Assert: the Lost Legend is not needed; area_completed fires on the first log only
	assert_bool(log.has_reached(0, "pond:pond_a")).is_true()
	assert_bool(log.has_reached(0, "area:north_east")).is_true()
	assert_array(areas_done).is_equal([[0, &"north_east"]])


func test_unknown_key_is_not_reached() -> void:
	assert_bool(log.has_reached(0, "area:nowhere")).is_false()
	assert_bool(log.has_reached(0, "title:x")).is_false()
