extends GdUnitTestSuite
## Story EH-006: Main builds EventHub at step 2 and injects it (ADR-0002 Decision 1, ADR-0003
## Decisions 2 and 4). Runs the real first two steps of Main's MVP build list, then stub
## modules, through Main.run_build_list; never the whole game.


## A stub module: takes the hub in setup and, unless told not to, connects a bound-method
## listener there that records its tag into a shared log.
class StubListener extends Node:
	var events: EventHub
	var log: Array
	var tag: String

	func setup(p_events: EventHub, p_log: Array, p_tag: String, listen: bool = true) -> void:
		events = p_events
		log = p_log
		tag = p_tag
		if listen:
			events.day_started.connect(_on_day_started)

	func _on_day_started(day_number: int) -> void:
		log.append([tag, day_number])


## A stub module that announces during its own setup, as a module must never rely on.
class StubEmitter extends Node:
	func setup(p_events: EventHub) -> void:
		p_events.announce_day_started(99)


func _main() -> Main:
	var m: Main = auto_free(Main.new())
	m.build_on_ready = false
	add_child(m)
	return m


## Session and EventHub from the real list, then [param extra].
func _build(m: Main, extra: Array[Main.BuildStep]) -> void:
	var steps: Array[Main.BuildStep] = m.mvp_build_list(SessionConfig.new(), DataReport.new()).slice(0, 2)
	steps.append_array(extra)
	assert_bool(m.run_build_list(steps, DataReport.new())).is_true()


func _listener(m: Main, log: Array, tag: String, listen: bool = true) -> Main.BuildStep:
	return Main.BuildStep.new(tag, func() -> Object:
		var s := StubListener.new()
		s.setup(m.events, log, tag, listen)
		return s)


func _count_hubs(n: Node) -> int:
	var count := 1 if n is EventHub else 0
	for c: Node in n.get_children():
		count += _count_hubs(c)
	return count


func test_event_hub_is_build_step_2_right_after_session() -> void:
	var m := _main()
	_build(m, [])
	assert_array(m.build_order).is_equal(["Session", "EventHub"])
	assert_object(m.events).is_instanceof(EventHub)
	assert_object(m.module("EventHub")).is_same(m.events)


func test_event_hub_is_a_child_of_main_and_the_only_one_in_the_tree() -> void:
	var m := _main()
	var log: Array = []
	_build(m, [_listener(m, log, "A"), _listener(m, log, "B")])
	assert_object(m.events.get_parent()).is_same(m)
	assert_int(_count_hubs(get_tree().root)).is_equal(1)


func test_later_modules_get_the_same_hub_and_hear_it_in_build_order() -> void:
	var m := _main()
	var log: Array = []
	_build(m, [_listener(m, log, "A"), _listener(m, log, "B"), _listener(m, log, "C")])
	for tag: String in ["A", "B", "C"]:
		assert_object((m.module(tag) as StubListener).events).is_same(m.events)
	m.events.announce_day_started(2)
	assert_array(log).is_equal([["A", 2], ["B", 2], ["C", 2]])


func test_a_module_that_connects_nothing_leaves_the_order_unchanged() -> void:
	var m := _main()
	var log: Array = []
	_build(m, [_listener(m, log, "A"), _listener(m, log, "Quiet", false), _listener(m, log, "C")])
	m.events.announce_day_started(3)
	assert_array(log).is_equal([["A", 3], ["C", 3]])


func test_an_announce_during_the_build_reaches_only_modules_built_before_it() -> void:
	var m := _main()
	var log: Array = []
	var emitter := Main.BuildStep.new("Emitter", func() -> Object:
		var e := StubEmitter.new()
		e.setup(m.events)
		return e)
	_build(m, [_listener(m, log, "A"), emitter, _listener(m, log, "C")])
	assert_array(log).is_equal([["A", 99]])


func test_services_carries_the_hub_main_built() -> void:
	var m := _main()
	_build(m, [])
	var services := m.make_services()
	assert_object(services.events).is_same(m.events)
	assert_object(services.session).is_same(m.session)
