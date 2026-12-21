extends GdUnitTestSuite
## Cosmetics (design/gdd/cosmetics.md): the Wardrobe's pure rules (AC-2, AC-6, AC-9c, AC-18,
## AC-21, AC-21b) and the module's earning, back-fill and load checks (AC-3, AC-4, AC-5, AC-9,
## AC-14, AC-16, AC-17, AC-20) against a one-area, four-pond fixture.

const AREA := &"north_east"
const PONDS: Array[String] = ["p1", "p2", "p3", "p4"]

var events: EventHub
var log: FishingLogUnc
var fish: FishDB
var cos: Cosmetics
var earned: Array = []


## Four ponds, each with one Common, one trophy-able Rare and one Lost Legend.
static func _content() -> Dictionary:
	var ponds: Array = []
	var entries: Array = []
	for p in PONDS:
		ponds.append({"id": p, "name": p.to_upper(), "area": "north_east"})
		entries.append({"id": "c_" + p, "name": "C" + p, "pond": p, "rarity": "common", "weight_min_lb": 1.0, "weight_max_lb": 2.0, "tags": ["panfish"]})
		entries.append({"id": "r_" + p, "name": "R" + p, "pond": p, "rarity": "rare", "weight_min_lb": 1.0, "weight_max_lb": 2.0, "tags": ["panfish"]})
		entries.append({"id": "ll_" + p, "name": "LL" + p, "pond": p, "rarity": "lost_legend", "weight_min_lb": 20.0, "weight_max_lb": 40.0, "tags": ["panfish"]})
	return {"format": 1, "areas": [{"id": "north_east", "name": "North East"}], "ponds": ponds, "entries": entries, "junk": []}


static func _sets() -> Dictionary:
	return {"sets": {"north_east": [
		{"key": "pond:p1", "slot": "rod", "name": "Rod One", "colour": "#3a5a8a", "accent": "#ffffff"},
		{"key": "pond:p2", "slot": "hat", "name": "Hat Two", "colour": "#2a2a3a", "accent": "#ffffff"},
		{"key": "pond:p3", "slot": "smoke", "name": "Smoke Three", "colour": "#8a3a2a", "accent": "#ffffff"},
		{"key": "pond:p4", "slot": "jacket", "name": "Jacket Four", "colour": "#7a2a2a", "accent": "#ffffff"},
		{"key": "area:north_east", "slot": "kayak", "name": "Area Hull", "colour": "#b8602a", "accent": "#ffffff"},
		{"key": "legends:north_east", "slot": "set_piece", "name": "Lamp", "colour": "#e8e0c8", "accent": "#ffffff"}]}}


func before_test() -> void:
	events = auto_free(EventHub.new())
	var save := SaveRegistry.new()
	fish = FishDB.new()
	fish.setup(_content(), UnitFixtures.fish_knobs())
	log = auto_free(FishingLogUnc.new())
	log.setup(events, fish, save)
	save.close_registration()
	save.new_game()
	cos = auto_free(Cosmetics.new())
	cos.setup(auto_free(Session.new()), events, fish, log, _sets(), {"mount_spots": 6, "photo_spots": 4}, DataReport.new())
	earned.clear()
	events.cosmetic_earned.connect(func(p: int, k: StringName) -> void: earned.append(String(k)))


func _land(entry: String, ri: int, lb: float = 1.5, trophy: bool = false, p: int = 0) -> void:
	var r := CatchResult.new()
	r.entry = StringName(entry)
	r.rarity_index = ri
	r.rarity = FishDB.RARITIES[ri]
	r.pond = StringName(entry.get_slice("_", 1))
	r.weight_lb = lb
	r.is_trophy = trophy
	r.is_lost_legend = ri == 5
	events.announce_fish_landed(p, r)


func _finish_pond(p: String) -> void:
	_land("c_" + p, 0)
	_land("r_" + p, 2)


# --- Wardrobe (pure) -------------------------------------------------------------------------------

func test_new_wardrobe_every_slot_and_spot_is_stock() -> void:
	# Arrange / Act
	var w := Wardrobe.new(6, 4)
	# Assert (AC-2)
	for s in Wardrobe.SLOTS:
		assert_str(String(w.choices[s])).is_equal(Wardrobe.STOCK)
	assert_str(w.set_piece).is_equal(Wardrobe.STOCK)
	assert_array(w.mounts).is_equal(["", "", "", "", "", ""])
	assert_array(w.photos).is_equal(["", "", "", ""])


func test_choosing_stock_clears_a_chosen_slot() -> void:
	# Arrange
	var w := Wardrobe.new()
	w.earn("pond:p1")
	w.choose(&"rod", "pond:p1")
	# Act
	var ok := w.choose(&"rod", Wardrobe.STOCK)
	# Assert (AC-2)
	assert_bool(ok).is_true()
	assert_str(String(w.choices[&"rod"])).is_equal("")


func test_choose_refuses_an_unearned_key() -> void:
	var w := Wardrobe.new()
	assert_bool(w.choose(&"rod", "pond:p1")).is_false()


func test_earn_repeat_returns_false_and_sets_no_new_mark() -> void:
	# Arrange
	var w := Wardrobe.new()
	w.earn("pond:p1")
	w.mark_seen("pond:p1")
	# Act (AC-18)
	var again := w.earn("pond:p1")
	# Assert
	assert_bool(again).is_false()
	assert_bool(w.is_seen("pond:p1")).is_true()


func test_mount_weight_rises_and_never_falls() -> void:
	# Arrange (AC-9c)
	var w := Wardrobe.new()
	w.earn("mount:e", 1.2)
	# Act / Assert
	w.earn("mount:e", 1.3)
	assert_float(w.weight("e")).is_equal_approx(1.3, 0.0001)
	w.earn("mount:e", 1.25)
	assert_float(w.weight("e")).is_equal_approx(1.3, 0.0001)


func test_earned_mount_fills_first_empty_spot_and_none_when_full() -> void:
	# Arrange (AC-21): spots 0-3 full, 4 and 5 empty
	var w := Wardrobe.new(6, 4)
	for i in 4:
		w.earn("mount:m%d" % i, 1.0)
	# Act
	w.earn("mount:new", 1.0)
	# Assert
	assert_str(String(w.mounts[4])).is_equal("mount:new")
	assert_str(String(w.mounts[5])).is_equal("")
	w.earn("mount:x", 1.0)
	var full := w.mounts.duplicate()
	w.earn("mount:y", 1.0)
	assert_array(w.mounts).is_equal(full)
	assert_bool(w.has("mount:y")).is_true()


func test_backfill_places_rarest_first_then_by_id_and_is_repeatable() -> void:
	# Arrange (AC-21): 8 mounts into 6 empty spots
	var items: Array = []
	for i in 8:
		items.append({"key": "mount:f%d" % i, "rarity_index": i % 3, "weight": 1.0})
	# Act
	var a := Wardrobe.new(6, 4)
	a.backfill(items)
	var shuffled := items.duplicate()
	shuffled.reverse()
	var b := Wardrobe.new(6, 4)
	b.backfill(shuffled)
	# Assert: rarity 2 (f2, f5), rarity 1 (f1, f4, f7), then rarity 0's first by id (f0)
	assert_array(a.mounts).is_equal(["mount:f2", "mount:f5", "mount:f1", "mount:f4", "mount:f7", "mount:f0"])
	assert_array(b.mounts).is_equal(a.mounts)
	assert_int(a.keys.size()).is_equal(8)
	assert_bool(a.is_seen("mount:f3")).is_true()


func test_placing_a_shown_mount_moves_it() -> void:
	# Arrange (AC-21b)
	var w := Wardrobe.new(6, 4)
	w.earn("mount:m", 1.0)
	assert_str(String(w.mounts[0])).is_equal("mount:m")
	# Act
	w.place("mount", 2, "mount:m")
	# Assert
	assert_str(String(w.mounts[2])).is_equal("mount:m")
	assert_str(String(w.mounts[0])).is_equal("")


func test_retired_choice_shows_stock_and_key_is_kept() -> void:
	# Arrange (AC-21, retire)
	var w := Wardrobe.new()
	w.earn("pond:gone")
	w.choose(&"hat", "pond:gone")
	# Act
	var shown := w.shown(&"hat", {"pond:p1": true})
	# Assert
	assert_str(shown).is_equal("")
	assert_bool(w.has("pond:gone")).is_true()


func test_plain_round_trip_keeps_everything() -> void:
	# Arrange (AC-6: survives a save and load; the file is outside the save)
	var w := Wardrobe.new()
	w.earn("pond:p1")
	w.earn("mount:e", 1.38)
	w.choose(&"rod", "pond:p1")
	# Act
	var back := Wardrobe.new()
	var ok := back.from_plain(JSON.parse_string(JSON.stringify(w.to_plain())))
	# Assert
	assert_bool(ok).is_true()
	assert_bool(back.has("pond:p1")).is_true()
	assert_str(String(back.choices[&"rod"])).is_equal("pond:p1")
	assert_float(back.weight("e")).is_equal_approx(1.38, 0.0001)
	assert_str(String(back.mounts[0])).is_equal("mount:e")


func test_from_plain_refuses_garbage() -> void:
	assert_bool(Wardrobe.new().from_plain({"nope": 1})).is_false()


# --- Cosmetics: earning (rule 4) ---------------------------------------------------------------------

func test_milestones_each_earn_their_key_once() -> void:
	# Act (AC-3)
	_finish_pond("p1")
	_land("r_p2", 2, 1.9, true)
	_land("r_p2", 2, 1.95, true)
	_land("ll_p3", 5)
	# Assert
	assert_array(earned).is_equal(["pond:p1", "mount:r_p2", "photo:ll_p3"])
	assert_float(cos.wardrobe().weight("r_p2")).is_equal_approx(1.95, 0.0001)


func test_legends_key_waits_for_every_lost_legend_of_the_area() -> void:
	# Act (AC-3, fixture with 4)
	for p in ["p1", "p2", "p3"]:
		_land("ll_" + p, 5)
	# Assert
	assert_bool(cos.wardrobe().has("legends:north_east")).is_false()
	_land("ll_p4", 5)
	assert_bool(cos.wardrobe().has("legends:north_east")).is_true()
	assert_str(cos.wardrobe().set_piece).is_equal("legends:north_east")


func test_one_landing_earns_mount_pond_and_area_in_log_order() -> void:
	# Arrange (AC-17): ponds 1-3 done, pond 4's Common logged
	for p in ["p1", "p2", "p3"]:
		_finish_pond(p)
	_land("c_p4", 0)
	earned.clear()
	# Act: the last fish of pond 4 is a trophy
	_land("r_p4", 2, 1.99, true)
	# Assert
	assert_array(earned).is_equal(["mount:r_p4", "pond:p4", "area:north_east"])


func test_title_raised_earns_nothing() -> void:
	# Act (AC-5)
	events.announce_title_raised(0, 3)
	# Assert
	assert_array(earned).is_empty()
	assert_int(cos.wardrobe().keys.size()).is_equal(0)


func test_another_players_milestone_earns_nothing_here() -> void:
	# Act (AC-9c, rule 9: only this machine's player)
	events.announce_trophy_landed(2, &"r_p1", 1.5)
	events.announce_pond_completed(2, &"p1")
	# Assert
	assert_array(earned).is_empty()


# --- Back-fill (rule 10) -----------------------------------------------------------------------------

func test_backfill_restores_met_keys_seen_without_events() -> void:
	# Arrange (AC-9): a record that met pond p1, a trophy row, a non-trophy row and every Lost Legend
	_finish_pond("p1")
	_land("r_p2", 2, 1.38, true)
	_land("c_p3", 0)
	for p in PONDS:
		_land("ll_" + p, 5)
	var fresh: Cosmetics = auto_free(Cosmetics.new())
	var ev2: EventHub = auto_free(EventHub.new())
	fresh.setup(auto_free(Session.new()), ev2, fish, log, _sets(), {"mount_spots": 6, "photo_spots": 4}, DataReport.new())
	var raised: Array = []
	ev2.cosmetic_earned.connect(func(_p: int, k: StringName) -> void: raised.append(k))
	# Act
	fresh.backfill(0)
	fresh.backfill(0)
	# Assert
	var w := fresh.wardrobe()
	for key in ["pond:p1", "legends:north_east", "mount:r_p2", "photo:ll_p1"]:
		assert_bool(w.has(key)).override_failure_message(key).is_true()
		assert_bool(w.is_seen(key)).is_true()
	assert_float(w.weight("r_p2")).is_equal_approx(1.38, 0.0001)
	assert_bool(w.has("mount:c_p3")).is_false()
	assert_bool(w.has("pond:p2")).is_false()
	assert_array(raised).is_empty()


# --- Data checks (rule 5, knobs, Formula 1) ---------------------------------------------------------

func test_set_with_slot_twice_missing_or_foreign_pond_is_refused_naming_area() -> void:
	var ponds := func(_a: StringName) -> Array: return [&"p1", &"p2", &"p3", &"p4"]
	var cases: Array = []
	var twice: Array = (_sets()["sets"]["north_east"] as Array).duplicate(true)
	twice[1]["slot"] = "rod"
	cases.append(twice)
	var missing: Array = (_sets()["sets"]["north_east"] as Array).duplicate(true)
	missing.pop_back()
	cases.append(missing)
	var foreign: Array = (_sets()["sets"]["north_east"] as Array).duplicate(true)
	foreign[0]["key"] = "pond:elsewhere"
	cases.append(foreign)
	for c: Array in cases:
		var report := DataReport.new()
		# Act (AC-4)
		var ok := Cosmetics.check_sets({"north_east": c}, ponds, report)
		# Assert
		assert_bool(ok).is_false()
		assert_str(str(report.errors)).contains("north_east")
	assert_bool(Cosmetics.check_sets(_sets()["sets"], ponds, DataReport.new())).is_true()


func test_spot_knobs_out_of_range_are_refused() -> void:
	# AC-16: boundary values are the point here.
	var schema := Cosmetics.knob_schema()
	for bad: Dictionary in [{"mount_spots": 0, "photo_spots": 4}, {"mount_spots": 13, "photo_spots": 4},
			{"mount_spots": 6, "photo_spots": 0}, {"mount_spots": 6, "photo_spots": 9}]:
		var r := DataReport.new()
		schema.validate("cosmetics", bad, r)
		assert_bool(r.ok()).override_failure_message(str(bad)).is_false()
	for good: Dictionary in [{"mount_spots": 1, "photo_spots": 1}, {"mount_spots": 12, "photo_spots": 8}]:
		var r2 := DataReport.new()
		schema.validate("cosmetics", good, r2)
		assert_bool(r2.ok()).is_true()


func test_reward_count_matches_formula_one() -> void:
	# AC-14: 8 areas x 4 ponds x 9 trophy entries + 32 photos + 48 set pieces = 368; one area 46
	assert_dict(Cosmetics.catalogue_size(8, 4, 9)).is_equal({"total": 368, "set_pieces": 48})
	assert_dict(Cosmetics.catalogue_size(1, 4, 9)).is_equal({"total": 46, "set_pieces": 6})


func test_unknown_friend_look_shows_stock() -> void:
	# AC-20
	var cols := cos.friend_colours({"hat": "pond:not_real", "rod": "pond:p1"})
	assert_bool(cols.has("hat")).is_false()
	assert_bool(cols.has("rod")).is_true()
