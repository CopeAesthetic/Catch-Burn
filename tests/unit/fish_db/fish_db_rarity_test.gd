extends UnitCase
## Fish DB Formula 1 (rarity chances), the sober rule and roll determinism (design/gdd/fish-database.md).

var db: FishDB


func before_each() -> void:
	db = UnitFixtures.fish_db()


func _req(tier: int, chill_state: int, logged: Array = []) -> CatchRequest:
	var r := CatchRequest.new()
	r.pond = UnitFixtures.POND
	r.tier = tier
	r.chill_state = chill_state
	for id in logged:
		r.logged[StringName(id)] = true
	return r


func test_tier1_chill_all_logged_matches_base_weights() -> void:
	var ch := db.rarity_chances(_req(1, 1, ["c1", "c2", "u1"]))
	assert_near(ch[0], 0.6, 1e-9, "common")
	assert_near(ch[1], 0.4, 1e-9, "uncommon")
	assert_near(ch[2] + ch[3] + ch[4], 0.0, 1e-9, "rare and up")


func test_tier1_stoned_boosts_uncommon_by_state_bonus() -> void:
	# chill_state 3 -> mult 1 + 0.3 * 2 = 1.6; uncommon 40 * 1.6 = 64; total 124.
	var ch := db.rarity_chances(_req(1, 3, ["c1", "c2", "u1"]))
	assert_near(ch[1], 64.0 / 124.0, 1e-9, "uncommon")


func test_unlogged_boosted_rarity_gets_mult_twice() -> void:
	# u1 missing and boosted: 40 * 1.6 * 1.6 = 102.4; commons logged: 60.
	var ch := db.rarity_chances(_req(1, 3, ["c1", "c2"]))
	assert_near(ch[1], 102.4 / 162.4, 1e-9, "uncommon")


func test_every_tier_and_state_sums_to_one() -> void:
	for tier in range(1, 5):
		for cs in range(1, 5):
			var ch := db.rarity_chances(_req(tier, cs))
			var s := 0.0
			for v in ch:
				s += v
			assert_near(s, 1.0, 1e-9, "tier %d state %d" % [tier, cs])


func test_sober_rolls_only_commons_or_junk() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var req := _req(0, 0, ["c1", "c2"])
	for i in 500:
		var r := db.roll(req, rng)
		assert_true(r.is_junk or r.rarity_index == 0, "roll %d is %s" % [i, r.rarity])


func test_sober_never_junk_while_a_common_is_unlogged() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 999
	var req := _req(0, 0, ["c1"])
	for i in 300:
		assert_false(db.roll(req, rng).is_junk, "roll %d" % i)


func test_same_seed_same_rolls() -> void:
	var a := RandomNumberGenerator.new()
	var b := RandomNumberGenerator.new()
	a.seed = 42
	b.seed = 42
	var req := _req(3, 2)
	for i in 50:
		var ra := db.roll(req, a)
		var rb := db.roll(req, b)
		assert_eq(ra.to_dict(), rb.to_dict(), "roll %d" % i)


func test_weight_stays_inside_entry_range() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var req := _req(4, 4)
	for i in 300:
		var r := db.roll(req, rng)
		var e := db.entry(r.entry)
		assert_true(r.weight_lb >= float(e["weight_min_lb"]) - 0.005 and r.weight_lb <= float(e["weight_max_lb"]) + 0.005,
			"%s %.2f lb" % [r.entry, r.weight_lb])
