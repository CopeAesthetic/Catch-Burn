extends GdUnitTestSuite
## HUD & Catch Banner: Formula 1 (AC-16), rule 11's quips (AC-22), rule 12 and Formula 4's banner
## queue (AC-11, Cosmetics AC-13b) and rules 9-10's message line (AC-9).

const K := {"banner_hold_s": 4.0, "minor_banner_hold_s": 2.5, "banner_in_s": 0.3, "banner_out_s": 0.3}


func test_weight_text_follows_formula_one() -> void:
	# AC-16 (boundary values are the point)
	var cases := {0.01: "< 1 oz", 0.07: "1 oz", 0.5: "8 oz", 0.66: "11 oz", 0.97: "1.0 lb", 1.0: "1.0 lb", 2.44: "2.4 lb", 15.0: "15.0 lb"}
	for w: float in cases:
		assert_str(HudText.weight_text(w)).override_failure_message(str(w)).is_equal(cases[w])


func test_quips_never_repeat_back_to_back_and_one_quip_repeats() -> void:
	# AC-22
	var quips := {"common": [{"id": "a", "text": "A"}, {"id": "b", "text": "B"}], "rare": [{"id": "only", "text": "O"}]}
	var prev := ""
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 20:
		var q := HudText.pick_quip(quips, "common", prev, rng.randf())
		assert_str(String(q["id"])).is_not_equal(prev)
		prev = String(q["id"])
	assert_str(String(HudText.pick_quip(quips, "rare", "only", 0.5)["id"])).is_equal("only")


func test_landing_timeline_is_catch_then_milestone_then_unlock() -> void:
	# AC-11: a catch (shown first), a milestone and an unlock; starts at 0, 4.6 and 7.7 s, end 10.8 s
	var banners := [{"kind": &"catch"}, {"kind": &"milestone"}, {"kind": &"unlock"}]
	var t := 0.0
	var starts: Array = []
	for b: Dictionary in banners:
		starts.append(t)
		t += BannerQueue.total_s(b, K)
	assert_float(starts[1]).is_equal_approx(4.6, 0.001)
	assert_float(starts[2]).is_equal_approx(7.7, 0.001)
	assert_float(t).is_equal_approx(10.8, 0.001)


func test_full_queue_drops_lowest_rank_newest_first() -> void:
	# Rule 12
	var q := BannerQueue.new()
	q.max_waiting = 2
	q.push({"kind": &"milestone", "title": "m1"})
	q.push({"kind": &"unlock", "title": "u1"})
	# Act / Assert: a milestone arriving at a full queue is dropped itself
	assert_bool(q.push({"kind": &"milestone", "title": "m2"})).is_false()
	# an unlock evicts the newest milestone
	assert_bool(q.push({"kind": &"unlock", "title": "u2"})).is_true()
	assert_array(q.waiting.map(func(b: Dictionary) -> String: return b["title"])).is_equal(["u1", "u2"])
	# an unlock with no milestone waiting is dropped
	assert_bool(q.push({"kind": &"unlock", "title": "u3"})).is_false()
	# a catch evicts the newest unlock
	q.push({"kind": &"catch", "title": "c1"})
	assert_array(q.waiting.map(func(b: Dictionary) -> String: return b["title"])).is_equal(["u1", "c1"])


func test_catch_beyond_the_cap_is_kept_with_the_minor_hold() -> void:
	var q := BannerQueue.new()
	q.max_waiting = 1
	q.push({"kind": &"catch", "title": "c1"})
	q.push({"kind": &"catch", "title": "c2"})
	assert_int(q.waiting.size()).is_equal(2)
	assert_float(BannerQueue.hold_s(q.waiting[1], K)).is_equal(2.5)


func test_milestones_carrying_looks_rank_as_unlocks() -> void:
	# Cosmetics AC-13b: max 3, the catch showing; rarity, strain, pond (look), area (look), title
	var q := BannerQueue.new()
	q.max_waiting = 3
	for b: Dictionary in [{"kind": &"milestone", "title": "rarity"}, {"kind": &"unlock", "title": "strain"},
			{"kind": &"milestone", "title": "pond", "look": true}, {"kind": &"milestone", "title": "area", "look": true},
			{"kind": &"milestone", "title": "title"}]:
		q.push(b)
	assert_array(q.waiting.map(func(b: Dictionary) -> String: return b["title"])).is_equal(["strain", "pond", "area"])


func test_message_priorities_and_queue() -> void:
	# AC-9: max 2, a hint showing; a refusal replaces it and the hint is not queued
	var m := MessageLine.new()
	m.max_queue = 2
	m.post("hint", "hint", 4, 2.5)
	m.post("refuse", "refuse", 2, 2.5)
	assert_str(String(m.showing["id"])).is_equal("refuse")
	assert_array(m.queue).is_empty()
	# two results then a hint: the queue holds the results, the hint is dropped
	m.post("r1", "r1", 3, 2.5)
	m.post("r2", "r2", 3, 2.5)
	m.post("h2", "h2", 4, 2.5)
	assert_array(m.queue.map(func(q: Dictionary) -> String: return q["id"])).is_equal(["r1", "r2"])
	# the same line while showing restarts its hold; a waiting copy is not stacked
	m.tick(2.0)
	m.post("refuse", "refuse", 2, 2.5)
	assert_float(m.time_left()).is_equal(2.5)
	m.post("r1", "r1", 3, 2.5)
	assert_int(m.queue.size()).is_equal(2)
	# hold ends: the head of the queue shows
	m.tick(2.6)
	assert_str(String(m.showing["id"])).is_equal("r1")
