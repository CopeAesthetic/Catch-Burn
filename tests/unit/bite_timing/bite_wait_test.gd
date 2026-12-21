extends GdUnitTestSuite
## Bite Timing Formulas 1-3 (AC-14, AC-15, AC-16), the cross-knob check (AC-17) and rule 11
## (AC-10: the YAK LOCK bonus is spent only when its fish is landed).

const KNOBS := {"bite_open_base": 5.0, "bite_shade_base": 2.0, "bite_jitter_s": 1.0, "jitter_cap_frac": 0.5,
	"bite_wait_min_s": 0.6, "night_bite_mult": 1.5, "hookset_window_base": 1.5}

var bite: BiteTiming


static func _gear(extra: Array) -> GearDB:
	var c := UnitFixtures.gear_content()
	c["items"].append_array(extra)
	var db := GearDB.new()
	db.setup(c)
	return db


static func _item(id: String, key: String, pct: float) -> Dictionary:
	return {"id": id, "name": id, "kind": "lure", "rarity": "common", "stats": [{"key": key, "percent": pct}]}


func before_test() -> void:
	bite = auto_free(BiteTiming.new())
	bite._k = KNOBS.duplicate()
	bite._gear = _gear([_item("ssb20", "sweet_spot_bonus", 0.2), _item("ssb90", "sweet_spot_bonus", 0.9),
		_item("bw15", "bite_wait", -0.15), _item("bw50", "bite_wait", -0.5), _item("bw100", "bite_wait", 1.0)])


func test_mean_wait_matches_the_gdd_examples() -> void:
	# Arrange: [shaded, night, loadout, expected]
	var cases := [[false, false, [], 5.0], [true, false, [], 2.0], [false, true, [], 7.5],
		[true, false, [&"ssb20"], 1.4], [true, false, [&"ssb20", &"bw15"], 1.19], [true, false, [&"ssb90"], 0.5],
		[false, false, [&"bw50"], 3.5], [false, true, [&"bw100"], 15.0]]
	for c: Array in cases:
		# Act
		var m := bite.mean_wait(c[0], c[1], c[2])
		# Assert (AC-14)
		assert_float(m).is_equal_approx(c[3], 0.0001)


func test_actual_wait_jitter_and_floor() -> void:
	# Arrange / Act / Assert (AC-15): [mean, u, expected]
	var cases := [[5.0, 0.0, 4.0], [5.0, 0.5, 5.0], [5.0, 0.999999, 6.0], [1.4, 0.0, 0.7], [0.35, 0.3, 0.6],
		[1.2, 0.0, 0.6], [1.19, 0.0, 0.6], [0.4, 0.999999, 0.6]]
	for c: Array in cases:
		assert_float(BiteTiming.wait_from(c[0], 1.0, 0.5, 0.6, c[1])).is_equal_approx(c[2], 0.0001)
	for u: float in [0.0, 0.3, 0.9]:
		assert_float(BiteTiming.wait_from(5.0, 0.0, 0.5, 0.6, u)).is_equal(5.0)


func test_hookset_window_never_below_its_base() -> void:
	# Arrange
	var g := _gear([{"id": "neg", "name": "neg", "kind": "lure", "rarity": "common", "stats": [{"key": "hookset_window", "flat": -0.3}]}])
	# Act / Assert (AC-16)
	assert_float(BiteTiming.hookset_window(1.5, g.resolve(&"hookset_window", 1.5, []))).is_equal_approx(1.5, 0.0001)
	assert_float(BiteTiming.hookset_window(1.5, g.resolve(&"hookset_window", 1.5, [&"line_a"]))).is_equal_approx(1.8, 0.0001)
	assert_float(BiteTiming.hookset_window(1.5, g.resolve(&"hookset_window", 1.5, [&"line_a", &"rod_b"]))).is_equal_approx(2.0, 0.0001)
	assert_float(BiteTiming.hookset_window(1.5, g.resolve(&"hookset_window", 1.5, [&"neg"]))).is_equal_approx(1.5, 0.0001)


func test_shade_base_must_sit_between_its_floor_and_one_second_below_open() -> void:
	# Arrange / Act / Assert (AC-17): [open, shade, ok]
	for c: Array in [[10.0, 2.0, false], [5.0, 1.6, false], [6.0, 2.0, false], [5.0, 4.5, false], [5.0, 2.0, true]]:
		var report := DataReport.new()
		BiteTiming.check_knobs({"bite_open_base": c[0], "bite_shade_base": c[1]}, 0.5, report)
		assert_bool(report.ok()).is_equal(c[2])
		if not c[2]:
			assert_str(report.text()).contains("bite_shade_base")


func _hooked_with_bonus() -> ChillMeterSmoking:
	var events: EventHub = auto_free(EventHub.new())
	var chill: ChillMeterSmoking = auto_free(ChillMeterSmoking.new())
	chill._p[0] = {"bonus": true}
	var cast: CastingTangle = auto_free(CastingTangle.new())
	cast._k = {"line_recover_s": 0.4}
	cast._p[0] = {"state": &"bite", "t": 0.0, "bob": auto_free(MeshInstance3D.new())}
	bite._events = events
	bite._chill = chill
	bite._cast = cast
	bite._p[0] = {"state": &"hooked", "t": 0.0, "shaded": false, "flag": &"none"}
	var r := CatchResult.new()
	r.flag_spent = &"yak_bonus"
	bite._on_fish_hooked(0, r)
	return chill


func test_yak_bonus_kept_when_the_fish_is_lost() -> void:
	# Arrange
	var chill := _hooked_with_bonus()
	# Act
	bite.catch_resolved(0, &"lost")
	# Assert (AC-10)
	assert_bool(chill.bonus_ready(0)).is_true()


func test_yak_bonus_spent_once_when_the_fish_is_landed() -> void:
	# Arrange
	var chill := _hooked_with_bonus()
	# Act
	bite.catch_resolved(0, &"landed")
	# Assert (AC-10)
	assert_bool(chill.bonus_ready(0)).is_false()
	assert_str(String(bite._p[0]["flag"])).is_equal("none")
