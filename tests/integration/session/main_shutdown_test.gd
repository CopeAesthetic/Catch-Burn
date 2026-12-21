extends GdUnitTestSuite
## Story SC-007: Main.shutdown and reverse-order teardown (ADR-0002 Decision 1 and its
## verification item 2). Runs Main.run_build_list with recording stubs; quit_game is replaced
## so the test runner is never quit.
##
## Observed on Godot 4.7.2 (2026-12-16): every teardown() runs before any module's _exit_tree,
## and a parent's _exit_tree runs after its children's, as ADR-0002 assumes. Freeing in
## reverse build order makes the modules' _exit_tree run last built first.


## A Node module that records teardown and _exit_tree, with an optional child that records
## its own _exit_tree.
class StubNode extends Node:
	var log: Array
	var tag: String

	func setup(p_log: Array, p_tag: String, with_child: bool = false) -> void:
		log = p_log
		tag = p_tag
		if with_child:
			var c := StubChild.new()
			c.log = log
			c.tag = tag + "/child"
			add_child(c)

	func teardown() -> void:
		log.append("teardown " + tag)

	func _exit_tree() -> void:
		log.append("exit " + tag)


## A Node module with no teardown.
class StubQuiet extends Node:
	var log: Array
	var tag: String

	func _exit_tree() -> void:
		log.append("exit " + tag)


class StubChild extends Node:
	var log: Array
	var tag: String

	func _exit_tree() -> void:
		log.append("exit " + tag)


## A pure RefCounted module with a teardown.
class StubPure extends RefCounted:
	var log: Array

	func teardown() -> void:
		log.append("teardown Pure")


var _saved_auto_accept: bool


func before_test() -> void:
	_saved_auto_accept = get_tree().auto_accept_quit


func after_test() -> void:
	get_tree().auto_accept_quit = _saved_auto_accept


func _main(log: Array) -> Main:
	var m: Main = auto_free(Main.new())
	m.build_on_ready = false
	m.quit_game = func() -> void: log.append("quit")
	add_child(m)
	return m


func _steps(log: Array) -> Array[Main.BuildStep]:
	return [
		Main.BuildStep.new("A", func() -> Object:
			var a := StubNode.new()
			a.setup(log, "A")
			return a),
		Main.BuildStep.new("Pure", func() -> Object:
			var p := StubPure.new()
			p.log = log
			return p),
		Main.BuildStep.new("B", func() -> Object:
			var b := StubQuiet.new()
			b.log = log
			b.tag = "B"
			return b),
		Main.BuildStep.new("C", func() -> Object:
			var c := StubNode.new()
			c.setup(log, "C")
			return c),
	]


func test_main_takes_over_the_quit_request() -> void:
	var log: Array = []
	get_tree().auto_accept_quit = true
	_main(log)
	assert_bool(get_tree().auto_accept_quit).is_false()


func test_shutdown_tears_down_in_reverse_build_order_then_frees_then_quits() -> void:
	var log: Array = []
	var m := _main(log)
	m.run_build_list(_steps(log), DataReport.new())
	m.shutdown()
	assert_array(log).is_equal([
		"teardown C", "teardown Pure", "teardown A",
		"exit C", "exit B", "exit A",
		"quit",
	])


func test_shutdown_frees_every_node_module_before_quitting() -> void:
	var log: Array = []
	var m := _main(log)
	m.run_build_list(_steps(log), DataReport.new())
	var nodes: Array = [m.module("A"), m.module("B"), m.module("C")]
	var alive_at_quit: Array = []
	m.quit_game = func() -> void:
		for n in nodes:   # untyped: a typed variable refuses a freed instance
			alive_at_quit.append(is_instance_valid(n))
	m.shutdown()
	assert_array(alive_at_quit).is_equal([false, false, false])
	assert_int(m.get_child_count()).is_equal(0)


func test_shutdown_runs_once() -> void:
	var log: Array = []
	var m := _main(log)
	m.run_build_list(_steps(log), DataReport.new())
	m.shutdown()
	m.shutdown()
	assert_int(log.count("teardown C")).is_equal(1)
	assert_int(log.count("quit")).is_equal(1)


func test_close_request_shuts_down_at_the_start_of_the_next_frame() -> void:
	var log: Array = []
	var m := _main(log)
	m.run_build_list(_steps(log), DataReport.new())
	m.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	assert_array(log).is_empty()
	await get_tree().process_frame
	assert_array(log).contains(["teardown C", "teardown A", "quit"])
	assert_str(str(log.back())).is_equal("quit")


func test_close_request_from_inside_a_module_tick_frees_nothing_mid_call() -> void:
	var log: Array = []
	var m := _main(log)
	m.run_build_list(_steps(log), DataReport.new())
	var a: StubNode = m.module("A")
	# As the pause menu's Quit does, but over Main's subtree only, not the test runner's.
	m.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	assert_bool(is_instance_valid(a)).is_true()
	await get_tree().process_frame
	assert_bool(is_instance_valid(a)).is_false()
	assert_str(str(log.back())).is_equal("quit")


func test_teardown_runs_before_any_exit_tree_and_children_exit_before_parents() -> void:
	var log: Array = []
	var m := _main(log)
	var steps: Array[Main.BuildStep] = [
		Main.BuildStep.new("Parent", func() -> Object:
			var p := StubNode.new()
			p.setup(log, "Parent", true)
			return p),
	]
	m.run_build_list(steps, DataReport.new())
	m.shutdown()
	assert_array(log).is_equal(["teardown Parent", "exit Parent/child", "exit Parent", "quit"])


func test_no_module_handles_the_close_request_itself() -> void:
	var hits := PackedStringArray()
	# Handling means comparing against it or matching it; sending it (the pause menu's Quit
	# propagates it to Main) is allowed.
	var handles := RegEx.create_from_string("==\\s*NOTIFICATION_WM_CLOSE_REQUEST|NOTIFICATION_WM_CLOSE_REQUEST\\s*:")
	for path: String in _src_scripts():
		if path == "res://src/main/main.gd":
			continue
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			if handles.search(lines[i].get_slice("#", 0)) != null:
				hits.append("%s:%d" % [path, i + 1])
	assert_array(hits).is_empty()


func _src_scripts(dir: String = "res://src") -> PackedStringArray:
	var out := PackedStringArray()
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub: String in DirAccess.get_directories_at(dir):
		out.append_array(_src_scripts(dir.path_join(sub)))
	return out
