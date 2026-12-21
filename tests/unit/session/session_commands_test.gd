extends GdUnitTestSuite
## Story SC-004: GameCommand and the request seam (ADR-0002 Decision 4).
## Handlers record into a shared Array: lambdas capture locals by value (current-best-practices.md).

var s: Session
var seen: Array[GameCommand] = []


func _session(defer: bool) -> Session:
	var cfg := SessionConfig.new()
	cfg.defer_commands = defer
	var out: Session = auto_free(Session.new())
	out.setup(cfg)
	return out


func _record(c: GameCommand) -> void:
	seen.append(c)


func before_test() -> void:
	seen.clear()
	s = _session(false)
	s.register_command(&"sell", _record)


# --- AC 1: solo runs the handler now, once, and request returns nothing ---

func test_request_runs_the_handler_once_synchronously() -> void:
	s.request(GameCommand.make(&"sell", 0))
	assert_int(seen.size()).is_equal(1)
	s.request(GameCommand.make(&"sell", 0))
	assert_int(seen.size()).is_equal(2)


func test_only_the_matching_kind_runs() -> void:
	var other: Array[GameCommand] = []
	s.register_command(&"drop", func(c: GameCommand) -> void: other.append(c))
	s.request(GameCommand.make(&"drop", 0))
	assert_int(other.size()).is_equal(1)
	assert_int(seen.size()).is_equal(0)


func test_request_declares_no_return_value() -> void:
	for m: Dictionary in s.get_method_list():
		if m["name"] == "request":
			assert_int((m["return"] as Dictionary)["type"]).is_equal(TYPE_NIL)
			return
	fail("Session has no request method")


# --- AC 2: deferred commands run once, at the drain, never through call_deferred ---

func test_deferred_request_waits_for_the_drain() -> void:
	var d := _session(true)
	d.register_command(&"sell", _record)
	d.request(GameCommand.make(&"sell", 0))
	assert_int(seen.size()).is_equal(0)
	await get_tree().process_frame  # a call_deferred would have run by now
	assert_int(seen.size()).is_equal(0)
	d.drain_commands()
	assert_int(seen.size()).is_equal(1)
	d.drain_commands()
	assert_int(seen.size()).is_equal(1)


func test_command_requested_while_draining_waits_for_the_next_drain() -> void:
	var d := _session(true)
	d.register_command(&"sell", _record)
	d.register_command(&"chain", func(_c: GameCommand) -> void: d.request(GameCommand.make(&"sell", 0)))
	d.request(GameCommand.make(&"chain", 0))
	d.drain_commands()
	assert_int(seen.size()).is_equal(0)
	d.drain_commands()
	assert_int(seen.size()).is_equal(1)


# --- AC 3: plain values only; the handler gets the sender's slot and args ---

func test_handler_receives_the_senders_player_and_args() -> void:
	var args := {"entry": &"c1", "count": 2, "weights": [1.5, 2.25], "meta": {"trophy": true}}
	s.request(GameCommand.make(&"sell", 3, args))
	assert_int(seen[0].player).is_equal(3)
	assert_dict(seen[0].args).is_equal(args)


func test_game_command_holds_only_kind_player_and_args() -> void:
	var c := GameCommand.new()
	var fields := {}
	for p: Dictionary in c.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			fields[p["name"]] = p["type"]
	assert_dict(fields).is_equal({"kind": TYPE_STRING_NAME, "player": TYPE_INT, "args": TYPE_DICTIONARY})


func test_is_plain_accepts_plain_values_and_refuses_objects() -> void:
	assert_bool(GameCommand.is_plain({"a": 1, &"b": [2.0, "x", &"y", null, true, {"c": []}]})).is_true()
	assert_bool(GameCommand.is_plain({"node": auto_free(Node.new())})).is_false()
	assert_bool(GameCommand.is_plain([RefCounted.new()])).is_false()
	assert_bool(GameCommand.is_plain({Vector3.ZERO: 1})).is_false()


func test_non_plain_args_are_refused() -> void:
	var cmd := GameCommand.make(&"sell", 0, {"who": RefCounted.new()})
	await assert_error(func() -> void: s.request(cmd)) \
		.is_push_error("Session: command sell carries a non-plain value")
	assert_int(seen.size()).is_equal(0)


# --- Error paths this story decides (Implementation Notes) ---

func test_unknown_kind_is_an_error_and_is_dropped() -> void:
	await assert_error(func() -> void: s.request(GameCommand.make(&"nope", 0))) \
		.is_push_error("Session: no handler for command nope")
	assert_int(seen.size()).is_equal(0)


func test_register_command_twice_is_refused() -> void:
	await assert_error(func() -> void: s.register_command(&"sell", _record)) \
		.is_push_error("Session: command sell registered twice")


func test_register_command_after_the_build_is_refused() -> void:
	s.close_registration()
	await assert_error(func() -> void: s.register_command(&"late", _record)) \
		.is_push_error("Session: register_command(late) after the build")
