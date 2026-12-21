extends GdUnitTestSuite
## Flip Phone & FishMail Formulas 1, 2 and 4 (design/gdd/flip-phone-fishmail.md).


func test_clock_text_examples() -> void:
	assert_str(FlipPhone.clock_text(16.67)).is_equal("4:40 PM")
	assert_str(FlipPhone.clock_text(6.0)).is_equal("6:00 AM")
	assert_str(FlipPhone.clock_text(12.5)).is_equal("12:30 PM")
	assert_str(FlipPhone.clock_text(23.999)).is_equal("11:59 PM")
	assert_str(FlipPhone.clock_text(24.0)).is_equal("12:00 AM")


func test_clock_text_float_drift_never_shows_previous_minute() -> void:
	assert_str(FlipPhone.clock_text(7.0 - 1e-7)).is_equal("7:00 AM")


func test_day_text_caps_at_9999() -> void:
	assert_str(FlipPhone.day_text(9)).is_equal("Day 9")
	assert_str(FlipPhone.day_text(10000)).is_equal("Day 9,999+")


func test_full_inbox_drops_oldest_read_text() -> void:
	var inbox: Array = [{"id": 1, "read": false}, {"id": 2, "read": true}, {"id": 3, "read": true}]
	FlipPhone.push_capped(inbox, {"id": 4, "read": false}, 3)
	assert_array(inbox.map(func(t: Dictionary) -> int: return t["id"])).is_equal([1, 3, 4])


func test_full_unread_inbox_drops_oldest() -> void:
	var inbox: Array = [{"id": 1, "read": false}, {"id": 2, "read": false}]
	FlipPhone.push_capped(inbox, {"id": 3, "read": false}, 2)
	assert_array(inbox.map(func(t: Dictionary) -> int: return t["id"])).is_equal([2, 3])


func test_junk_nudge_fires_on_third_and_once_a_day() -> void:
	var s := FlipPhone.junk_step(0, 0, 4, 3)
	s = FlipPhone.junk_step(s["count"], s["nudged_day"], 4, 3)
	assert_bool(s["nudge"]).is_false()
	s = FlipPhone.junk_step(s["count"], s["nudged_day"], 4, 3)
	assert_bool(s["nudge"]).is_true()
	assert_int(s["nudged_day"]).is_equal(4)
	var again := FlipPhone.junk_step(s["count"], s["nudged_day"], 4, 3)
	assert_bool(again["nudge"]).is_false()
