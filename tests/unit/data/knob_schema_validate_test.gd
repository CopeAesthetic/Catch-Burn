extends UnitCase
## KnobSchema range checks (ADR-0004 D5).


func test_in_range_values_report_nothing() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("a", 0, 10).knob("b", 0, 1).validate("f", {"a": 5, "b": [0.0, 0.5, 1.0]}, rep)
	assert_true(rep.ok(), "no errors: %s" % rep.text())


func test_missing_knob_is_reported() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("a", 0, 10).validate("f", {}, rep)
	assert_eq(rep.errors.size(), 1, "one error")


func test_out_of_range_array_element_names_its_index() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("b", 0, 1).validate("f", {"b": [0.5, 1.5]}, rep)
	assert_eq(rep.errors.size(), 1, "one error")
	assert_true(rep.text().contains("b[1]"), "names b[1]: %s" % rep.text())


func test_non_number_is_reported() -> void:
	var rep := DataReport.new()
	KnobSchema.new().knob("a", 0, 10).validate("f", {"a": "five"}, rep)
	assert_false(rep.ok(), "string rejected")
