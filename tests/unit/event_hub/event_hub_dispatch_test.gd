extends GdUnitTestSuite
## Story EH-001: signal dispatch probes for ADR-0003 Verification Required items 1-5.
## Probes a test-only Node with typed signals, not the real EventHub (story EH-003).
##
## Results on Godot 4.7.2.stable (macOS, 2026-12-16):
## - Items 1 and 2: VERIFIED. emit calls every bound-method listener synchronously, before
##   emit returns, in connection order (both orders tested).
## - Item 3: VERIFIED. An emit inside a listener runs its own listeners to completion before
##   the outer dispatch continues (depth-first).
## - Item 4: signal parameter types are NOT checked at emit. A direct emit of a String to a
##   typed int listener logs "Cannot convert argument 1 from String to int" for that listener
##   only; an untyped listener still receives the String and dispatch continues. A float sent
##   to an int listener is silently truncated (2.7 arrives as 2), with no error. A typed
##   announce_* wrapper stops both: a String held in a Variant is a runtime error at the call
##   and nothing is emitted, and a float is converted to int before the emit. (A String
##   literal passed to the wrapper is a parse error; seen with a scratch probe, not asserted
##   here, since gdUnit4 reports the analyzer's two parse errors as test errors.) So the typed wrappers, not the signal declarations, are the
##   type boundary.
## - Item 5: VERIFIED. A listener whose argument count does not match logs "Method expected N
##   argument(s), but called with M" at emit, and the other listeners still run.
##   Callable.get_argument_count() reports the bound method's count (minus bound arguments),
##   so story EH-005's arity check can use it.

const WRONG_TYPE := "Cannot convert argument 1 from String to int"
const WRAPPER_REFUSAL := "Invalid type in function 'announce_ping' in base 'Node (ProbeHub)'. Cannot convert argument 1 from String to int."


## Records engine and script errors logged during a test (Logger, Godot 4.5+).
class ErrorRecorder extends Logger:
	var errors: Array[String] = []

	func _log_error(_function: String, _file: String, _line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		errors.append("%s %s" % [code, rationale])

	func any_contains(text: String) -> bool:
		for e: String in errors:
			if e.contains(text):
				return true
		return false


## A test-only hub: typed signals, a typed announce_* wrapper, and recording listeners.
class ProbeHub extends Node:
	signal ping(x: int)
	signal outer(x: int)
	signal inner(x: int)
	signal pair(a: int, b: int)

	var log: Array = []

	func announce_ping(x: int) -> void:
		ping.emit(x)

	func on_a(_x: int) -> void:
		log.append("A")

	func on_b(_x: int) -> void:
		log.append("B")

	func on_c(_x: int) -> void:
		log.append("C")

	func on_outer_first(x: int) -> void:
		log.append("outer1 start")
		inner.emit(x)
		log.append("outer1 end")

	func on_outer_second(_x: int) -> void:
		log.append("outer2")

	func on_inner_first(_x: int) -> void:
		log.append("inner1")

	func on_inner_second(_x: int) -> void:
		log.append("inner2")

	func on_typed(x: int) -> void:
		log.append(["typed", x, typeof(x)])

	func on_untyped(x) -> void:
		log.append(["untyped", x, typeof(x)])

	func on_one(_a: int) -> void:
		log.append("one")

	func on_two(a: int, b: int) -> void:
		log.append(["two", a, b])

	func on_three(_a: int, _b: int, _c: int) -> void:
		log.append("three")


var hub: ProbeHub
var rec: ErrorRecorder


func before_test() -> void:
	hub = auto_free(ProbeHub.new())
	rec = ErrorRecorder.new()
	OS.add_logger(rec)


func after_test() -> void:
	OS.remove_logger(rec)


# --- Items 1 and 2 ---

func test_emit_runs_listeners_synchronously_in_connection_order() -> void:
	hub.ping.connect(hub.on_a)
	hub.ping.connect(hub.on_b)
	hub.ping.connect(hub.on_c)
	hub.ping.emit(1)
	hub.log.append("returned")
	assert_array(hub.log).is_equal(["A", "B", "C", "returned"])


func test_emit_follows_connection_order_when_connected_in_reverse() -> void:
	hub.ping.connect(hub.on_c)
	hub.ping.connect(hub.on_b)
	hub.ping.connect(hub.on_a)
	hub.ping.emit(1)
	hub.log.append("returned")
	assert_array(hub.log).is_equal(["C", "B", "A", "returned"])


# --- Item 3 ---

func test_emit_inside_a_listener_dispatches_depth_first() -> void:
	hub.outer.connect(hub.on_outer_first)
	hub.outer.connect(hub.on_outer_second)
	hub.inner.connect(hub.on_inner_first)
	hub.inner.connect(hub.on_inner_second)
	hub.outer.emit(1)
	assert_array(hub.log).is_equal(["outer1 start", "inner1", "inner2", "outer1 end", "outer2"])


# --- Item 4 ---

func test_direct_emit_of_a_string_errors_only_for_the_typed_listener() -> void:
	hub.ping.connect(hub.on_typed)
	hub.ping.connect(hub.on_untyped)
	hub.ping.emit("abc")
	assert_array(hub.log).is_equal([["untyped", "abc", TYPE_STRING]])
	assert_bool(rec.any_contains(WRONG_TYPE)).is_true()


func test_direct_emit_of_a_float_is_silently_truncated_for_an_int_listener() -> void:
	hub.ping.connect(hub.on_typed)
	hub.ping.connect(hub.on_untyped)
	hub.ping.emit(2.7)
	assert_array(hub.log).is_equal([["typed", 2, TYPE_INT], ["untyped", 2.7, TYPE_FLOAT]])
	assert_array(rec.errors).is_empty()


func test_typed_wrapper_converts_a_float_before_the_emit() -> void:
	hub.ping.connect(hub.on_typed)
	hub.ping.connect(hub.on_untyped)
	hub.call(&"announce_ping", 2.7)
	assert_array(hub.log).is_equal([["typed", 2, TYPE_INT], ["untyped", 2, TYPE_INT]])


func test_typed_wrapper_refuses_a_string_and_emits_nothing() -> void:
	hub.ping.connect(hub.on_untyped)
	var bad: Variant = "abc"
	var send := func() -> void: hub.announce_ping(bad)
	await assert_error(send).is_runtime_error(WRAPPER_REFUSAL)
	assert_array(hub.log).is_empty()


# --- Item 5 ---

func test_arity_mismatch_errors_at_emit_and_other_listeners_still_run() -> void:
	hub.pair.connect(hub.on_one)
	hub.pair.connect(hub.on_two)
	hub.pair.connect(hub.on_three)
	hub.pair.emit(1, 2)
	assert_array(hub.log).is_equal([["two", 1, 2]])
	assert_bool(rec.any_contains("expected 1 argument(s), but called with 2")).is_true()
	assert_bool(rec.any_contains("expected 3 argument(s), but called with 2")).is_true()


func test_get_argument_count_reports_the_bound_methods_count() -> void:
	assert_int(Callable(hub, &"on_one").get_argument_count()).is_equal(1)
	assert_int(Callable(hub, &"on_two").get_argument_count()).is_equal(2)
	assert_int(Callable(hub, &"on_three").get_argument_count()).is_equal(3)
	assert_int(Callable(hub, &"on_untyped").get_argument_count()).is_equal(1)
	assert_int(Callable(hub, &"on_two").bind(5).get_argument_count()).is_equal(1)
