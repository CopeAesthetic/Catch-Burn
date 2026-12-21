extends GdUnitTestSuite
## Fish DB Formula 1 (rarity chances), the sober rule and roll determinism (design/gdd/fish-database-spawn-tables.md).

var db: FishDB


func before_test() -> void:
	db = UnitFixtures.fish_db()


func _req(tier: int, chill_state: int, logged: Array = []) -> CatchRequest:
	var r := CatchRequest.new()
	r.pond = UnitFixtures.POND
	r.tier = tier
	r.chill_state = chill_state
	for id: String in logged:
		r.logged[StringName(id)] = true
	return r


func _seeded(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_tier1_chill_all_logged_matches_base_weights() -> void:
	var ch := db.rarity_chances(_req(1, 1, ["c1", "c2", "u1"]))
	assert_float(ch[0]).is_equal_approx(0.6, 1e-9)
	assert_float(ch[1]).is_equal_approx(0.4, 1e-9)
	assert_float(ch[2] + ch[3] + ch[4]).is_equal_approx(0.0, 1e-9)


func test_tier1_stoned_boosts_uncommon_by_state_bonus() -> void:
	# chill_state 3 -> mult 1 + 0.3 * 2 = 1.6; uncommon 40 * 1.6 = 64; total 124.
	var ch := db.rarity_chances(_req(1, 3, ["c1", "c2", "u1"]))
	assert_float(ch[1]).is_equal_approx(64.0 / 124.0, 1e-9)


func test_unlogged_boosted_rarity_gets_mult_twice() -> void:
	# u1 missing and boosted: 40 * 1.6 * 1.6 = 102.4; commons logged: 60.
	var ch := db.rarity_chances(_req(1, 3, ["c1", "c2"]))
	assert_float(ch[1]).is_equal_approx(102.4 / 162.4, 1e-9)


func test_every_tier_and_state_sums_to_one() -> void:
	for tier in range(1, 5):
		for cs in range(1, 5):
			var total := 0.0
			for v in db.rarity_chances(_req(tier, cs)):
				total += v
			assert_float(total).override_failure_message("tier %d state %d sums to %f" % [tier, cs, total]).is_equal_approx(1.0, 1e-9)


func test_sober_rolls_only_commons_or_junk() -> void:
	var rng := _seeded(12345)
	var req := _req(0, 0, ["c1", "c2"])
	var bad: Array[String] = []
	for i in 500:
		var r := db.roll(req, rng)
		if not (r.is_junk or r.rarity_index == 0):
			bad.append("%d:%s" % [i, r.rarity])
	assert_array(bad).is_empty()


func test_sober_never_junk_while_a_common_is_unlogged() -> void:
	var rng := _seeded(999)
	var req := _req(0, 0, ["c1"])
	var junk := 0
	for i in 300:
		if db.roll(req, rng).is_junk:
			junk += 1
	assert_int(junk).is_equal(0)


func test_same_seed_same_rolls() -> void:
	var a := _seeded(42)
	var b := _seeded(42)
	var req := _req(3, 2)
	for i in 50:
		assert_dict(db.roll(req, a).to_dict()).is_equal(db.roll(req, b).to_dict())


func test_weight_stays_inside_entry_range() -> void:
	var rng := _seeded(7)
	var req := _req(4, 4)
	var bad: Array[String] = []
	for i in 300:
		var r := db.roll(req, rng)
		var e := db.entry(r.entry)
		if r.weight_lb < float(e["weight_min_lb"]) - 0.005 or r.weight_lb > float(e["weight_max_lb"]) + 0.005:
			bad.append("%s %.2f lb" % [r.entry, r.weight_lb])
	assert_array(bad).is_empty()


func test_yak_bonus_split_follows_the_share() -> void:
	# Arrange / Act / Assert (Formula 5 examples)
	assert_int(FishDB.yak_bonus_rarity(0.31, 0.5)).is_equal(3)
	assert_int(FishDB.yak_bonus_rarity(0.62, 0.5)).is_equal(4)
	assert_int(FishDB.yak_bonus_rarity(0.31, 0.8)).is_equal(4)
	assert_int(FishDB.yak_bonus_rarity(0.5, 0.5)).is_equal(4)
