extends GdUnitTestSuite
## Settings & Input values (rule 8 ranges, rule 16 clamping) and rebinding conflicts (rule 12).


func _make_input() -> SettingsInput:
	var s: SettingsInput = auto_free(SettingsInput.new())
	var ev: EventHub = auto_free(EventHub.new())
	ev.setup()
	var report := DataReport.new()
	s.setup(auto_free(Session.new()), ev, DataReader.read("res://data/input/actions.json", report))
	return s


func test_volume_above_range_clamps_to_100() -> void:
	var s := _make_input()
	s.set_value(&"vol_music", 250)
	assert_int(int(s.value(&"vol_music"))).is_equal(100)


func test_brightness_below_range_clamps_to_0_8() -> void:
	var s := _make_input()
	s.set_value(&"brightness", 0.1)
	assert_float(float(s.value(&"brightness"))).is_equal_approx(0.8, 0.0001)


func test_unknown_setting_is_ignored() -> void:
	var s := _make_input()
	s.set_value(&"no_such_setting", 5)
	assert_that(s.value(&"no_such_setting")).is_null()


func test_binding_smoke_key_to_eat_conflicts_with_eat() -> void:
	var s := _make_input()
	assert_str(String(s.conflict_for(&"smoke", KEY_Q))).is_equal("eat")


func test_default_shared_keys_are_not_conflicts() -> void:
	var s := _make_input()
	assert_str(String(s.conflict_for(&"move_forward", -1))).is_equal("")


func test_clearing_every_key_leaves_action_unbound() -> void:
	var s := _make_input()
	s.clear_binding(&"smoke", 0)
	s.clear_binding(&"smoke", 1)
	assert_bool(s.unbound_actions().has(&"smoke")).is_true()
	s.restore_default(&"smoke")
	assert_bool(s.unbound_actions().has(&"smoke")).is_false()
