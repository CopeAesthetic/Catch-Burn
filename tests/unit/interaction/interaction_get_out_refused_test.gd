extends GdUnitTestSuite
## "Get out" is Refused while a paddle hold is up (Interaction rule 5, AC-25; Player Controller
## rule 13's named holds; Casting & Tangle rule 10's `casting` hold).


func test_get_out_with_the_casting_hold_is_refused_with_line_is_out() -> void:
	# Arrange: a line out (and a hit's smoking hold too)
	var holds: Array[StringName] = [&"smoking", &"casting"]
	# Act
	var q := PlayerController.get_out_answer(holds)
	# Assert
	assert_bool(bool(q["usable"])).is_false()
	assert_str(String(q["text"])).is_equal("Line is out")
	assert_str(String(q["verb"])).is_equal("Get out")


func test_get_out_with_the_smoking_hold_alone_is_refused_with_no_text() -> void:
	# Arrange
	var holds: Array[StringName] = [&"smoking"]
	# Act
	var q := PlayerController.get_out_answer(holds)
	# Assert (no text: the dimmed prompt shows the verb)
	assert_bool(bool(q["usable"])).is_false()
	assert_str(String(q.get("text", ""))).is_empty()


func test_get_out_with_no_hold_is_ready() -> void:
	# Arrange
	var holds: Array[StringName] = []
	# Act
	var q := PlayerController.get_out_answer(holds)
	# Assert
	assert_bool(bool(q["usable"])).is_true()


func test_one_hold_letting_go_never_frees_another() -> void:
	# Arrange: two named holds, read through their owners' callables
	var line_out := [true]
	var smoking := [true]
	var holds := {&"casting": func(_p: int) -> bool: return line_out[0],
		&"smoking": func(_p: int) -> bool: return smoking[0]}
	# Act
	line_out[0] = false
	var after_cast := PlayerController.active_holds(holds, 1)
	smoking[0] = false
	var after_both := PlayerController.active_holds(holds, 1)
	# Assert
	assert_array(after_cast).contains_exactly([&"smoking"])
	assert_array(after_both).is_empty()


func test_casting_holds_the_paddle_from_charging_until_recovering() -> void:
	# Arrange
	var held: Array[StringName] = [&"charging", &"flight", &"waiting", &"bite", &"tangled"]
	var free: Array[StringName] = [&"idle", &"recovering"]
	# Act / Assert
	for st in held:
		assert_bool(CastingTangle.holds_paddle(st)).override_failure_message("%s holds" % st).is_true()
	for st in free:
		assert_bool(CastingTangle.holds_paddle(st)).override_failure_message("%s is free" % st).is_false()


func test_refused_prompt_shows_the_text_or_the_verb() -> void:
	# Arrange / Act
	var line := HudCatchBanner.prompt_text("Get out", "Dock", true, "Line is out")
	var verb := HudCatchBanner.prompt_text("Get out", "Dock", true, "")
	var ready := HudCatchBanner.prompt_text("Get out", "Dock", false, "")
	var none := HudCatchBanner.prompt_text("", "", false, "")
	# Assert
	assert_str(line).is_equal("[E] Dock: Line is out")
	assert_str(verb).is_equal("[E] Get out Dock")
	assert_str(ready).is_equal("[E] Get out Dock")
	assert_str(none).is_empty()
