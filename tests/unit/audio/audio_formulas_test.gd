extends GdUnitTestSuite
## Audio: Settings & Input Formula 7 (volume) and Audio Formula 2's duck sum and floor; the cue table check.


func test_slider_80_is_about_minus_3_9_db() -> void:
	assert_float(Audio.slider_db(80, 2.0)).is_equal_approx(-3.876, 0.01)


func test_slider_50_is_about_minus_12_db() -> void:
	assert_float(Audio.slider_db(50, 2.0)).is_equal_approx(-12.04, 0.01)


func test_slider_0_is_muted() -> void:
	assert_float(Audio.slider_db(0, 2.0)).is_equal(-80.0)


func test_slider_100_is_0_db() -> void:
	assert_float(Audio.slider_db(100, 2.0)).is_equal_approx(0.0, 0.0001)


func test_ducks_add() -> void:
	assert_float(Audio.duck_total([-6.0, -4.0], -24.0)).is_equal_approx(-10.0, 0.0001)


func test_ducks_never_go_below_the_floor() -> void:
	assert_float(Audio.duck_total([-18.0, -6.0, -4.0], -24.0)).is_equal_approx(-24.0, 0.0001)


func test_shipped_cue_table_passes_the_check() -> void:
	var report := DataReport.new()
	Audio.check(DataReader.read("res://data/audio/cues.json", report), report)
	assert_bool(report.ok()).is_true()


func test_event_naming_a_missing_cue_is_refused() -> void:
	var report := DataReport.new()
	Audio.check({"cues": {}, "events": {"fish_bit": "fish_on"}}, report)
	assert_bool(report.ok()).is_false()


func test_synth_builds_a_looping_stream() -> void:
	var s := AudioSynth.build({"kind": "bed", "dur": 1.0}, true, 3)
	assert_int(s.loop_mode).is_equal(AudioStreamWAV.LOOP_FORWARD)
	assert_float(s.get_length()).is_equal_approx(1.0, 0.01)
