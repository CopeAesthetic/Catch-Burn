extends GdUnitTestSuite
## KnobSchema range checks (ADR-0004 D5).


func test_in_range_values_report_nothing() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("a", 0, 10).knob("b", 0, 1).validate("f", {"a": 5, "b": [0.0, 0.5, 1.0]}, rep)
	assert_bool(rep.ok()).override_failure_message(rep.text()).is_true()


func test_missing_knob_is_reported() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("a", 0, 10).validate("f", {}, rep)
	assert_int(rep.errors.size()).is_equal(1)


func test_out_of_range_array_element_names_its_index() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("b", 0, 1).validate("f", {"b": [0.5, 1.5]}, rep)
	assert_int(rep.errors.size()).is_equal(1)
	assert_str(rep.text()).contains("b[1]")


func test_non_number_is_reported() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("a", 0, 10).validate("f", {"a": "five"}, rep)
	assert_bool(rep.ok()).is_false()
