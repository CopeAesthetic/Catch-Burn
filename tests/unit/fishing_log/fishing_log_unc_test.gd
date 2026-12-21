extends GdUnitTestSuite
## Fishing Log & Unc rules 9-11 and the load rules: the title (Formula 2; AC-14/15/16), stories
## (AC-17/18), Ask Unc (Formula 3; AC-19/20), saves and catch-up (AC-22/28), unknown ids (AC-23)
## and the Lost Legend (AC-5). Fixture: one pond of 7 entries (UnitFixtures.fish_content).

const THRESHOLDS := [0, 9, 36, 72, 144, 216, 288, "all"]

var events: EventHub
var save: SaveRegistry
var log: FishingLogUnc
var fish: FishDB
var seen: Array = []


static func _content() -> Dictionary:
	return {
		"titles": ["T0", "T1", "T2", "T3", "T4", "T5", "T6", "Top Fisherman in the USA"],
		"stories": [{"id": "s_strain", "title": "Strain story", "trigger": "strain", "of": "jack_herring", "text": "a"},
			{"id": "s_entry", "title": "Entry story", "trigger": "entry", "of": "ll1", "text": "b"}],
		"tips": [{"id": "t_night", "condition": "night", "text": "night tip"},
			{"id": "t_miss", "condition": "missing_in_tier", "text": "missing tip"},
			{"id": "t_pic", "condition": "next_pond_picture", "text": "picture tip"}],
		"quotes": [{"id": "q1", "text": "q1"}, {"id": "q2", "text": "q2"}, {"id": "q3", "text": "q3"}, {"id": "q4", "text": "q4"}],
	}


func _is_strain(id: StringName) -> bool:
	return id == &"jack_herring"


func before_test() -> void:
	events = auto_free(EventHub.new())
	save = SaveRegistry.new()
	fish = UnitFixtures.fish_db()
	log = auto_free(FishingLogUnc.new())
	log.setup(events, fish, save)
	log.set_content(_content(), {"tip_chance": 0.7, "title_threshold": [0, 3, "all"]}, _is_strain, DataReport.new())
	save.close_registration()
	save.new_game()
	seen.clear()
	for sig in ["title_raised", "story_unlocked", "rarity_completed", "pond_completed", "log_completed", "trophy_landed", "entry_logged"]:
		events.connect(sig, func(_a: Variant = null, _b: Variant = null, _c: Variant = null, _d: Variant = null) -> void: seen.append(sig))


func _land(entry: String, lb: float = 1.0, trophy: bool = false) -> void:
	var r := CatchResult.new()
	r.entry = StringName(entry)
	var ri := FishDB.RARITIES.find(StringName(String(fish.entry(StringName(entry)).get("rarity", "common"))))
	r.rarity_index = maxi(ri, 0)
	r.rarity = FishDB.RARITIES[r.rarity_index]
	r.pond = UnitFixtures.POND
	r.weight_lb = lb
	r.is_trophy = trophy
	events.announce_fish_landed(0, r)


# --- Formula 2 --------------------------------------------------------------------------------

func test_title_steps_follow_thresholds_on_full_game_counts() -> void:
	# AC-14 (full-game thresholds, 320 entries)
	assert_int(FishingLogUnc.title_step_for(0, THRESHOLDS, 320)).is_equal(0)
	assert_int(FishingLogUnc.title_step_for(9, THRESHOLDS, 320)).is_equal(1)
	assert_int(FishingLogUnc.title_step_for(35, THRESHOLDS, 320)).is_equal(1)
	assert_int(FishingLogUnc.title_step_for(36, THRESHOLDS, 320)).is_equal(2)
	assert_int(FishingLogUnc.title_step_for(320, THRESHOLDS, 320)).is_equal(7)


func test_mvp_size_data_reaches_steps_zero_one_and_seven() -> void:
	# AC-14 (MVP: 10 entries); thresholds at or above the total are skipped, never renumbered
	var reached := {}
	for n in 11:
		reached[FishingLogUnc.title_step_for(n, THRESHOLDS, 10)] = true
	assert_array(reached.keys()).is_equal([0, 1, 7])
	assert_int(FishingLogUnc.title_step_for(9, THRESHOLDS, 10)).is_equal(1)
	assert_int(FishingLogUnc.title_step_for(10, THRESHOLDS, 10)).is_equal(7)


func test_bad_threshold_lists_are_refused_naming_the_problem() -> void:
	# AC-15
	assert_str(FishingLogUnc.threshold_problem([5, 9, "all"])).contains("start at 0")
	assert_str(FishingLogUnc.threshold_problem([0, 9, 9, "all"])).contains("rise strictly")
	assert_str(FishingLogUnc.threshold_problem([0, 9, 36])).contains("end with")
	assert_str(FishingLogUnc.threshold_problem([0])).contains("two steps")
	assert_str(FishingLogUnc.threshold_problem(THRESHOLDS)).is_empty()


func test_title_raised_once_per_new_step_while_logging() -> void:
	# Arrange: thresholds [0, 3, all] over 7 entries
	# Act
	for e in ["c1", "c2", "u1", "r1", "e1", "l1", "ll1"]:
		_land(e)
	# Assert
	assert_int(seen.count("title_raised")).is_equal(2)
	assert_int(log.title_step(0)).is_equal(2)
	assert_str(log.title_name(0)).is_equal("T2")
	assert_int(seen.count("log_completed")).is_equal(1)


func test_title_never_falls_when_data_grows() -> void:
	# AC-16/28: a saved last step stays shown after the data grows
	var d := {"rows": {"c1": {"count": 1, "best_lb": 1.0, "sold": 0, "trophies": 0}}, "title": 2, "stories": [], "milestones": [], "prev": ""}
	log._from_plain(0, d)
	assert_int(log.title_step(0)).is_equal(2)
	assert_int(seen.count("title_raised")).is_equal(0)


# --- Stories (rule 10) ---------------------------------------------------------------------------

func test_strain_story_unlocks_once_in_either_form() -> void:
	# Act (AC-17)
	events.announce_item_received(0, &"jack_herring@c")
	events.announce_item_received(0, &"jack_herring")
	# Assert
	assert_int(seen.count("story_unlocked")).is_equal(1)
	assert_str(String(log.stories(0)[0]["id"])).is_equal("s_strain")


func test_entry_story_unlocks_when_its_lost_legend_is_logged() -> void:
	_land("ll1")
	assert_int(seen.count("story_unlocked")).is_equal(1)


func test_bad_content_is_refused_naming_the_line() -> void:
	# AC-18
	var c := _content()
	c["stories"][0]["of"] = "no_such_strain"
	c["tips"][0]["condition"] = "full_moon"
	c["quotes"] = []
	var problems := FishingLogUnc.content_problems(c, _is_strain, fish)
	assert_int(problems.size()).is_equal(3)
	assert_str(problems[0]).contains("s_strain")
	assert_str(problems[1]).contains("t_night")
	assert_str(problems[2]).contains("quote")


# --- Ask Unc (Formula 3) -------------------------------------------------------------------------

func test_ask_unc_mix_and_never_repeats() -> void:
	# Arrange (AC-19): night and missing_in_tier true, the picture tip false; seeded source
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var req := {"pond": "pond_a", "tier": 1, "picture_bought": true, "night": true}
	var tips := 0
	var prev := ""
	# Act
	for i in 10000:
		var line := log.ask_unc(0, req, rng)
		var id := String(line["id"])
		assert_bool(id != prev).is_true()
		assert_bool(id != "t_pic").is_true()
		if id.begins_with("t_"):
			tips += 1
		prev = id
	# Assert
	assert_float(tips / 10000.0).is_between(0.68, 0.72)


func test_fixed_draws_pick_first_fitting_tip() -> void:
	# AC-19: u 0.5, v 0 gives the first fitting tip in content order
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed_for(0.5, 0.0)
	var line := log.ask_unc(0, {"pond": "pond_a", "tier": 1, "picture_bought": true, "night": true}, rng)
	assert_str(String(line["id"])).is_equal("t_night")


## A seed whose first two randf() are close to (u, v) (within 0.05).
func _seed_for(u: float, v: float) -> int:
	var r := RandomNumberGenerator.new()
	for s in 100000:
		r.seed = s
		var a := r.randf()
		var b := r.randf()
		if absf(a - u) < 0.05 and b < v + 0.05:
			return s
	return 0


func test_tip_chance_zero_gives_only_quotes() -> void:
	# AC-20
	log.set_content(_content(), {"tip_chance": 0.0, "title_threshold": [0, 3, "all"]}, _is_strain, DataReport.new())
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 1000:
		assert_str(String(log.ask_unc(0, {"pond": "pond_a", "tier": 1, "night": true}, rng)["id"])).starts_with("q")


func test_one_quote_repeats_when_nothing_else_fits() -> void:
	# AC-20: one quote, no fitting tip, the quote was the previous line
	var c := _content()
	c["quotes"] = [{"id": "only", "text": "only"}]
	c["tips"] = []
	log.set_content(c, {"tip_chance": 0.7, "title_threshold": [0, 3, "all"]}, _is_strain, DataReport.new())
	var rng := RandomNumberGenerator.new()
	assert_str(String(log.ask_unc(0, {"pond": "pond_a"}, rng)["id"])).is_equal("only")
	assert_str(String(log.ask_unc(0, {"pond": "pond_a"}, rng)["id"])).is_equal("only")


# --- Saves, catch-up, unknown ids --------------------------------------------------------------

func test_save_and_load_keep_everything_and_raise_nothing() -> void:
	# Arrange (AC-22)
	for e in ["c1", "c2", "u1", "r1", "e1"]:
		_land(e)
	events.announce_item_received(0, &"jack_herring")
	log.ask_unc(0, {"pond": "pond_a"}, RandomNumberGenerator.new())
	var plain := log._to_plain(0)
	seen.clear()
	# Act
	var through_json: Dictionary = JSON.parse_string(JSON.stringify(plain))
	log._from_plain(0, through_json)
	# Assert (numbers come back from JSON as floats, as they do from a save file)
	assert_dict(log._to_plain(0)["rows"]).is_equal(through_json["rows"])
	assert_array(log.stories(0)).has_size(1)
	assert_str(String(log._to_plain(0)["prev"])).is_equal(String(plain["prev"]))
	assert_array(seen).is_empty()


func test_old_rows_only_section_catches_up_silently() -> void:
	# AC-22 (rows, no milestone set) and AC-28 (entry story locked, rows meet a higher title)
	var rows := {}
	for e in ["c1", "c2", "u1", "r1", "e1", "l1", "ll1"]:
		rows[e] = {"count": 1, "best_lb": 1.0, "sold": 0, "trophies": 0}
	log._from_plain(0, rows)
	assert_bool(log.has_reached(0, "pond:pond_a")).is_true()
	assert_int(log.title_step(0)).is_equal(2)
	assert_array(log.stories(0)).has_size(1)
	assert_array(seen).is_empty()


func test_unknown_ids_are_kept_counted_nowhere_and_warned() -> void:
	# AC-23
	log._from_plain(0, {"rows": {"gone_fish": {"count": 3, "best_lb": 2.0, "sold": 0, "trophies": 0}}})
	_land("mystery")
	assert_int(log.logged_count(0)).is_equal(0)
	assert_bool(log.row(0, &"gone_fish").is_empty()).is_false()
	assert_int(log.warnings.size()).is_equal(2)
	assert_array(seen).is_empty()


func test_lost_legend_logs_without_rarity_or_trophy_events() -> void:
	# AC-5
	_land("ll1", 30.0, false)
	assert_bool(seen.has("entry_logged")).is_true()
	assert_bool(seen.has("rarity_completed")).is_false()
	assert_bool(seen.has("trophy_landed")).is_false()


func test_completed_rarity_is_not_repeated_after_load() -> void:
	# AC-26
	_land("c1")
	_land("c2")
	var plain := log._to_plain(0)
	log._from_plain(0, plain)
	seen.clear()
	_land("c1")
	assert_bool(seen.has("rarity_completed")).is_false()
