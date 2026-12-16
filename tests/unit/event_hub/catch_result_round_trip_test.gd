extends GdUnitTestSuite
## Story EH-002: CatchResult plain-value record and dict round trip (ADR-0003 Decision 3,
## Key Interfaces; rarity_index and pond added by this story's amendment).

const EXPECTED_FIELDS := {
	"is_junk": TYPE_BOOL, "entry": TYPE_STRING_NAME, "rarity": TYPE_STRING_NAME,
	"rarity_index": TYPE_INT, "pond": TYPE_STRING_NAME, "weight_lb": TYPE_FLOAT,
	"weight_fraction": TYPE_FLOAT, "is_trophy": TYPE_BOOL, "is_lost_legend": TYPE_BOOL,
	"flag_spent": TYPE_STRING_NAME,
}


## A fixture catch with awkward floats, so a lossy round trip would show.
func _sample() -> CatchResult:
	var r := CatchResult.new()
	r.entry = &"bluegill"
	r.rarity = &"rare"
	r.rarity_index = 2
	r.pond = &"lil_puffin_pond"
	r.weight_lb = 0.1 + 0.2
	r.weight_fraction = 1.0 / 3.0
	r.is_trophy = true
	r.flag_spent = &"yak_bonus"
	return r


func _assert_same(a: CatchResult, b: CatchResult) -> void:
	assert_object(b).is_not_null()
	for key: String in EXPECTED_FIELDS:
		assert_that(b.get(key)).override_failure_message(key).is_equal(a.get(key))
		assert_int(typeof(b.get(key))).override_failure_message(key).is_equal(EXPECTED_FIELDS[key])


## from_dict on [param d], expecting [param message] as its push_error; returns its result.
func _from_dict_expecting_error(d: Dictionary, message: String) -> Variant:
	var out: Array = []
	await assert_error(func() -> void: out.append(CatchResult.from_dict(d))).is_push_error(message)
	return out[0]


func test_fields_are_exactly_the_adr_list_typed_as_listed() -> void:
	var found := {}
	for p: Dictionary in CatchResult.new().get_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			found[p["name"]] = p["type"]
	assert_dict(found).is_equal(EXPECTED_FIELDS)
	assert_array(CatchResult.FIELDS).contains_exactly_in_any_order(EXPECTED_FIELDS.keys())


func test_to_dict_holds_only_plain_values_with_ids_as_string() -> void:
	var d := _sample().to_dict()
	assert_array(d.keys()).contains_exactly(CatchResult.FIELDS)
	for key: String in d:
		assert_bool(typeof(d[key]) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]).override_failure_message(key).is_true()
	assert_bool(GameCommand.is_plain(d)).is_true()


func test_round_trip_through_a_dictionary_keeps_every_field() -> void:
	var a := _sample()
	_assert_same(a, CatchResult.from_dict(a.to_dict()))


func test_round_trip_through_full_precision_json_keeps_every_field() -> void:
	var a := _sample()
	var json := JSON.new()
	assert_int(json.parse(JSON.stringify(a.to_dict(), "", true, true))).is_equal(OK)
	var parsed: Dictionary = json.data
	assert_int(typeof(parsed["rarity_index"])).is_equal(TYPE_FLOAT)
	_assert_same(a, CatchResult.from_dict(parsed))


func test_every_known_flag_is_accepted() -> void:
	for flag: StringName in [&"none", &"yak_bonus", &"lost_legend"]:
		var a := _sample()
		a.flag_spent = flag
		assert_that(CatchResult.from_dict(a.to_dict()).flag_spent).is_equal(flag)


func test_unknown_flag_is_refused() -> void:
	var d := _sample().to_dict()
	d["flag_spent"] = "double_dip"
	var r: Variant = await _from_dict_expecting_error(d, "CatchResult: from_dict flag_spent double_dip is not a known flag")
	assert_object(r).is_null()


func test_non_integral_rarity_index_is_refused() -> void:
	var d := _sample().to_dict()
	d["rarity_index"] = 2.5
	var r: Variant = await _from_dict_expecting_error(d, "CatchResult: from_dict rarity_index is not an integer")
	assert_object(r).is_null()


func test_missing_field_is_refused() -> void:
	var d := _sample().to_dict()
	d.erase("pond")
	var r: Variant = await _from_dict_expecting_error(d, "CatchResult: from_dict is missing pond")
	assert_object(r).is_null()


func test_wrongly_typed_field_is_refused() -> void:
	var d := _sample().to_dict()
	d["is_trophy"] = 1
	var r: Variant = await _from_dict_expecting_error(d, "CatchResult: from_dict is_trophy is not a bool")
	assert_object(r).is_null()


func test_unknown_extra_key_is_ignored() -> void:
	var a := _sample()
	var d := a.to_dict()
	d["bait_used"] = "worm"
	_assert_same(a, CatchResult.from_dict(d))
