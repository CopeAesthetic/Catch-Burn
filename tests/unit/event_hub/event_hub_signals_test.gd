extends GdUnitTestSuite
## Story EH-003: EventHub signals and announce_* wrappers (ADR-0003 Decisions 1, 3, 5, 6 and
## Key Interfaces, with the EH-003 amendment). EXPECTED is the ADR's signal table: when the
## ADR's table changes, change this one constant.

## Signal name -> [[parameter name, type]], in ADR-0003 Key Interfaces order. A class-typed
## parameter is written as its class name.
const EXPECTED := {
	"phase_changed": [["phase", TYPE_STRING_NAME]],
	"day_started": [["day_number", TYPE_INT]],
	"warning_raised": [["player", TYPE_INT], ["which", TYPE_STRING_NAME]],
	"overnight_started": [["reason", TYPE_STRING_NAME]],
	"woke_in_bed": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"load_started": [["kind", TYPE_STRING_NAME]],
	"load_finished": [["kind", TYPE_STRING_NAME], ["ok", TYPE_BOOL]],
	"transition_finished": [["player", TYPE_INT], ["kind", TYPE_STRING_NAME], ["ok", TYPE_BOOL]],
	"transition_phase_changed": [["player", TYPE_INT], ["kind", TYPE_STRING_NAME], ["phase", TYPE_STRING_NAME]],
	"area_ready": [["area_id", TYPE_STRING_NAME]],
	"player_state_changed": [["player", TYPE_INT], ["state", TYPE_STRING_NAME]],
	"capsized": [["player", TYPE_INT]],
	"focus_changed": [["player", TYPE_INT], ["verb", TYPE_STRING], ["label", TYPE_STRING]],
	"prompt_refused": [["player", TYPE_INT], ["refused", TYPE_BOOL], ["text", TYPE_STRING]],
	"use_refused": [["player", TYPE_INT]],
	"catch_kept": [["player", TYPE_INT], ["caught", "CatchResult"]],
	"catch_let_go": [["player", TYPE_INT], ["caught", "CatchResult"], ["reason", TYPE_STRING_NAME]],
	"stash_changed": [["player", TYPE_INT]],
	"entry_logged": [["player", TYPE_INT], ["entry", TYPE_STRING_NAME], ["weight_lb", TYPE_FLOAT], ["is_trophy", TYPE_BOOL]],
	"personal_best_set": [["player", TYPE_INT], ["entry", TYPE_STRING_NAME], ["weight_lb", TYPE_FLOAT], ["is_trophy", TYPE_BOOL], ["previous_best_lb", TYPE_FLOAT]],
	"trophy_landed": [["player", TYPE_INT], ["entry", TYPE_STRING_NAME], ["weight_lb", TYPE_FLOAT]],
	"rarity_completed": [["player", TYPE_INT], ["pond", TYPE_STRING_NAME], ["rarity", TYPE_STRING_NAME]],
	"pond_completed": [["player", TYPE_INT], ["pond", TYPE_STRING_NAME]],
	"area_completed": [["player", TYPE_INT], ["area", TYPE_STRING_NAME]],
	"pond_changed": [["old_pond", TYPE_STRING_NAME], ["new_pond", TYPE_STRING_NAME]],
	"cosmetic_earned": [["player", TYPE_INT], ["key", TYPE_STRING_NAME]],
	"lost_legend_raised": [["player", TYPE_INT], ["pond", TYPE_STRING_NAME]],
	"lost_legend_lapsed": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"pond_bought": [["player", TYPE_INT], ["pond", TYPE_STRING_NAME]],
	"area_bought": [["player", TYPE_INT], ["area", TYPE_STRING_NAME]],
	"log_completed": [["player", TYPE_INT], ["total", TYPE_INT]],
	"title_raised": [["player", TYPE_INT], ["step", TYPE_INT]],
	"story_unlocked": [["player", TYPE_INT], ["story", TYPE_STRING_NAME]],
	"strain_unlocked": [["player", TYPE_INT], ["strain", TYPE_STRING_NAME]],
	"cash_changed": [["player", TYPE_INT], ["cash", TYPE_INT], ["delta", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"fish_sold": [["player", TYPE_INT], ["entry", TYPE_STRING_NAME]],
	"item_received": [["player", TYPE_INT], ["item", TYPE_STRING_NAME]],
	"smoked": [["player", TYPE_INT], ["strain", TYPE_STRING_NAME], ["chill_gain", TYPE_FLOAT], ["mg_taken", TYPE_INT]],
	"smoke_refused": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"kind_chosen": [["player", TYPE_INT], ["strain", TYPE_STRING_NAME], ["form", TYPE_STRING_NAME]],
	"yak_locked": [["player", TYPE_INT]],
	"yak_ended": [["player", TYPE_INT]],
	"sobered": [["player", TYPE_INT]],
	"bonus_raised": [["player", TYPE_INT]],
	"bonus_withheld": [["player", TYPE_INT]],
	"bonus_lapsed": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"munchies_started": [["player", TYPE_INT]],
	"munchies_maxed": [["player", TYPE_INT]],
	"munchies_cleared": [["player", TYPE_INT]],
	"ate": [["player", TYPE_INT], ["food", TYPE_STRING_NAME], ["munchies_before", TYPE_FLOAT], ["munchies_after", TYPE_FLOAT]],
	"eat_refused": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"drank": [["player", TYPE_INT], ["drunk", TYPE_FLOAT]],
	"blacked_out": [["player", TYPE_INT]],
	"cast_refused": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"charge_cancelled": [["player", TYPE_INT]],
	"line_landed": [["player", TYPE_INT], ["point", TYPE_VECTOR3]],
	"line_reeled_in": [["player", TYPE_INT]],
	"line_lost": [["player", TYPE_INT], ["reason", TYPE_STRING_NAME]],
	"line_tangled": [["player", TYPE_INT]],
	"tangle_freed": [["player", TYPE_INT]],
	"line_shade_checked": [["player", TYPE_INT], ["in_shade", TYPE_BOOL]],
	"fish_bit": [["player", TYPE_INT]],
	"fish_hooked": [["player", TYPE_INT], ["result", "CatchResult"]],
	"catch_cancelled": [["player", TYPE_INT]],
	"catch_finished": [["player", TYPE_INT], ["outcome", TYPE_STRING_NAME]],
	"needle_stopped": [["player", TYPE_INT], ["result", TYPE_STRING_NAME], ["pulls", TYPE_INT], ["pulls_needed", TYPE_INT]],
	"fish_escaped": [["player", TYPE_INT]],
	"fish_landed": [["player", TYPE_INT], ["result", "CatchResult"]],
	"message_posted": [["player", TYPE_INT], ["text", TYPE_STRING]],
	"input_context_changed": [["context", TYPE_STRING_NAME]],
	"active_device_changed": [["family", TYPE_STRING_NAME]],
	"setting_changed": [["setting", TYPE_STRING_NAME]],
}
## The signals that carry no player (ADR-0003 Decision 6; Settings & Input's are machine-local).
const NO_PLAYER: Array[String] = ["pond_changed", "phase_changed", "day_started", "overnight_started",
	"load_started", "load_finished", "area_ready", "input_context_changed",
	"active_device_changed", "setting_changed"]
const ALLOWED_TYPES := [TYPE_INT, TYPE_FLOAT, TYPE_BOOL, TYPE_STRING_NAME, TYPE_STRING, TYPE_VECTOR3]


## Records each call's arguments (at most 5, the widest signal), shared by every test.
class Recorder extends RefCounted:
	var calls: Array = []

	func record(a: Variant = null, b: Variant = null, c: Variant = null, d: Variant = null, e: Variant = null) -> void:
		calls.append([a, b, c, d, e])


var hub: EventHub


func before_test() -> void:
	hub = auto_free(EventHub.new())


## The hub's own signals as {name: [[param, type or class name]]}, Node's excluded.
func _declared() -> Dictionary:
	var out := {}
	for sig: Dictionary in hub.get_script().get_script_signal_list():
		var params: Array = []
		for arg: Dictionary in sig["args"]:
			params.append([arg["name"], arg["class_name"] if arg["type"] == TYPE_OBJECT else arg["type"]])
		out[sig["name"]] = params
	return out


func _sample(type: Variant) -> Variant:
	match type:
		TYPE_INT: return 7
		TYPE_FLOAT: return 2.5
		TYPE_BOOL: return true
		TYPE_STRING_NAME: return &"sample"
		TYPE_STRING: return "sample text"
		TYPE_VECTOR3: return Vector3(1, 2, 3)
		"CatchResult": return CatchResult.new()
	return null


func test_signals_match_the_adr_table_exactly() -> void:
	var declared := _declared()
	assert_array(declared.keys()).contains_exactly_in_any_order(EXPECTED.keys())
	for name: String in EXPECTED:
		assert_array(declared.get(name, [])).override_failure_message(name).is_equal(EXPECTED[name])


func test_hub_holds_no_state_and_no_methods_but_the_wrappers() -> void:
	var vars: Array[String] = []
	for p: Dictionary in hub.get_script().get_script_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			vars.append(p["name"])
	assert_array(vars).is_empty()
	var methods: Array[String] = []
	for m: Dictionary in hub.get_script().get_script_method_list():
		methods.append(m["name"])
	var wrappers: Array[String] = []
	for name: String in EXPECTED:
		wrappers.append("announce_" + name)
	wrappers.append("setup")   # empty, for the uniform build (EH-006)
	assert_array(methods).contains_exactly_in_any_order(wrappers)


func test_every_wrapper_reaches_a_listener_once_with_the_same_arguments() -> void:
	for name: String in EXPECTED:
		var rec := Recorder.new()
		var args: Array = []
		for param: Array in EXPECTED[name]:
			args.append(_sample(param[1]))
		var sig: Signal = hub.get(name)
		sig.connect(rec.record)
		hub.callv("announce_" + name, args)
		sig.disconnect(rec.record)
		assert_int(rec.calls.size()).override_failure_message(name).is_equal(1)
		assert_array(rec.calls[0].slice(0, args.size())).override_failure_message(name).is_equal(args)


func test_wrappers_take_the_signals_typed_parameters() -> void:
	for m: Dictionary in hub.get_script().get_script_method_list():
		if m["name"] == "setup":
			continue
		var name: String = String(m["name"]).trim_prefix("announce_")
		var params: Array = []
		for arg: Dictionary in m["args"]:
			params.append([arg["name"], arg["class_name"] if arg["type"] == TYPE_OBJECT else arg["type"]])
		assert_array(params).override_failure_message(m["name"]).is_equal(EXPECTED[name])
		assert_int(m["return"]["type"]).override_failure_message(m["name"]).is_equal(TYPE_NIL)


func test_per_player_signals_take_player_int_first() -> void:
	for name: String in EXPECTED:
		var params: Array = EXPECTED[name]
		if name in NO_PLAYER:
			for param: Array in params:
				assert_str(param[0]).override_failure_message(name).is_not_equal("player")
		else:
			assert_array(params[0]).override_failure_message(name).is_equal(["player", TYPE_INT])


func test_every_parameter_type_is_an_allowed_plain_type_or_catch_result() -> void:
	for name: String in EXPECTED:
		for param: Array in EXPECTED[name]:
			var ok: bool = param[1] in ALLOWED_TYPES or param[1] == "CatchResult"
			assert_bool(ok).override_failure_message("%s.%s" % [name, param[0]]).is_true()
