extends GdUnitTestSuite
## Inventory & Storage Formula 4 (room for a move) and rule 6 (no remainder stranded): moves into
## the Cooler fill existing stacks first, then free slots, up to the room; moves home take what the
## Cooler holds of the kind over all its stacks.

const REGGIE := "reggie"
const G := 1000


## A Lunchbox-sized inventory (4 slots, 7 g flower stacks, 5-count food) for player 0, with no world:
## the move paths only read the catalogue, the knobs and the hub.
func _inv(cooler: Array, dresser: Dictionary) -> InventoryStorage:
	var inv: InventoryStorage = auto_free(InventoryStorage.new())
	var gear := GearDB.new()
	var c := UnitFixtures.gear_content()
	c["starting_kit"]["owned"] = ["rod_a", "cooler_1"]
	gear.setup(c)
	inv._gear = gear
	inv._events = auto_free(EventHub.new())
	inv._k = {"flower_cap_mg": 7 * G, "conc_cap_mg": 2 * G, "food_cap": 5}
	inv._p[0] = {"equipped": {"rod": "rod_a"}, "owned": ["rod_a", "cooler_1"], "stringer": [], "cooler": cooler,
		"dresser": dresser, "fridge": {}, "beer": 0}
	return inv


func test_room_example_moves_sixteen_grams_into_three_stacks() -> void:
	# Arrange (Formula 4 example): 5 g Reggie, 3 Gummy Worms, two empty slots; 30 g at home
	var inv := _inv([{"kind": "strain", "id": REGGIE, "amount": 5 * G}, {"kind": "food", "id": "gummy_worms", "amount": 3}],
		{REGGIE: 30 * G})
	# Act: ask for 20 g
	var r := inv.move_to_cooler(0, "strain", REGGIE, 20 * G)
	# Assert: room = (7 - 5) + 2 x 7 = 16 g; the Cooler is 7, 7, 7 g and the food slot
	assert_int(int(r["moved"])).is_equal(16 * G)
	assert_int(inv.cooler_amount(0, "strain", REGGIE)).is_equal(21 * G)
	assert_int(inv.home_amount(0, "strain", REGGIE)).is_equal(14 * G)
	assert_int(inv.cooler(0).size()).is_equal(4)


func test_room_over_a_lowered_cap_counts_zero_not_negative() -> void:
	# Arrange (Formula 4 example 2): one 8 g stack over the 7 g cap, food, two empty slots
	var inv := _inv([{"kind": "strain", "id": REGGIE, "amount": 8 * G}, {"kind": "food", "id": "gummy_worms", "amount": 3}],
		{REGGIE: 30 * G})
	# Act
	var r := inv.move_to_cooler(0, "strain", REGGIE, 30 * G)
	# Assert: room is 0 + 2 x 7 = 14 g, not 13 g
	assert_int(int(r["moved"])).is_equal(14 * G)


func test_all_home_takes_every_stack_of_the_kind() -> void:
	# Arrange (rule 6, Formula 4 home side): three Reggie stacks 7 + 7 + 3 g in the Cooler
	var inv := _inv([{"kind": "strain", "id": REGGIE, "amount": 7 * G}, {"kind": "strain", "id": REGGIE, "amount": 7 * G},
		{"kind": "strain", "id": REGGIE, "amount": 3 * G}], {})
	# Act: "All" asks for what the source holds
	var r := inv.move_home(0, "strain", REGGIE, 17 * G)
	# Assert: moved = min(asked, held_at_source); no stack is stranded in the Cooler
	assert_int(int(r["moved"])).is_equal(17 * G)
	assert_int(inv.cooler_amount(0, "strain", REGGIE)).is_equal(0)
	assert_int(inv.home_amount(0, "strain", REGGIE)).is_equal(17 * G)
	assert_int(inv.cooler(0).size()).is_equal(0)


func test_partial_move_home_takes_from_the_last_stack_first() -> void:
	# Arrange: two stacks 7 + 2 g
	var inv := _inv([{"kind": "strain", "id": REGGIE, "amount": 7 * G}, {"kind": "strain", "id": REGGIE, "amount": 2 * G}], {})
	# Act: ask for 4 g
	var r := inv.move_home(0, "strain", REGGIE, 4 * G)
	# Assert: 4 g moved; the Cooler keeps one full stack and 5 g in all
	assert_int(int(r["moved"])).is_equal(4 * G)
	assert_int(inv.cooler_amount(0, "strain", REGGIE)).is_equal(5 * G)
	assert_int(inv.home_amount(0, "strain", REGGIE)).is_equal(4 * G)
