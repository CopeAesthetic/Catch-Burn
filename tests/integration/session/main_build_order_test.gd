extends GdUnitTestSuite
## Story SC-005: Main composition root, zero autoloads, ordered build (ADR-0002 Decision 1,
## Implementation Guidelines, Validation Criteria). Integration: reads the project files and
## scans src/, and runs Main's build runner with stub modules (never the real game).

const BANNED := [
	["get_node(\"/root", "reaches a module through /root"],
	["get_first_node_in_group", "finds a module through a group"],
]
## Global dice calls: a bare randf()/randi()/... that is not a method call on an RNG.
const GLOBAL_DICE := "(^|[^.\\w])(randf|randi|randf_range|randi_range|randfn|randomize)\\s*\\("


## A Node module that records, in setup(), whether it was already in the tree.
class StubNode extends Node:
	var log: Array
	var tag: String

	func setup(p_log: Array, p_tag: String) -> void:
		log = p_log
		tag = p_tag
		log.append([tag, is_inside_tree()])


## A pure RefCounted module.
class StubPure extends RefCounted:
	func setup(p_log: Array) -> void:
		p_log.append(["Pure", false])


func _main() -> Main:
	var m: Main = auto_free(Main.new())
	m.build_on_ready = false
	add_child(m)
	return m


func _stub_steps(log: Array, names: Array[String]) -> Array[Main.BuildStep]:
	var steps: Array[Main.BuildStep] = []
	for n: String in names:
		if n == "Pure":
			steps.append(Main.BuildStep.new(n, func() -> Object:
				var p := StubPure.new()
				p.setup(log)
				return p))
		else:
			steps.append(Main.BuildStep.new(n, func() -> Object:
				var s := StubNode.new()
				s.setup(log, n)
				return s))
	return steps


func _src_scripts(dir: String = "res://src") -> PackedStringArray:
	var out := PackedStringArray()
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for sub: String in DirAccess.get_directories_at(dir):
		out.append_array(_src_scripts(dir.path_join(sub)))
	return out


# --- AC 1: main scene, no autoloads, an empty main.tscn ---

func test_project_main_scene_is_main_tscn_and_has_no_autoload() -> void:
	var cfg := ConfigFile.new()
	assert_int(cfg.load("res://project.godot")).is_equal(OK)
	assert_str(str(cfg.get_value("application", "run/main_scene", ""))).is_equal("res://src/main/main.tscn")
	assert_bool(cfg.has_section("autoload")).is_false()


func test_main_tscn_holds_no_module_nodes() -> void:
	var scene: PackedScene = load("res://src/main/main.tscn")
	var state := scene.get_state()
	assert_int(state.get_node_count()).is_equal(1)
	assert_str(String(state.get_node_name(0))).is_equal("Main")


# --- AC 2: one ordered list; setup before add_child; RefCounted held, never in the tree ---

func test_build_runs_steps_in_list_order_with_setup_before_add_child() -> void:
	var m := _main()
	var log: Array = []
	var names: Array[String] = ["Session", "Alpha", "Pure", "Beta"]
	assert_bool(m.run_build_list(_stub_steps(log, names), DataReport.new())).is_true()
	assert_array(m.build_order).is_equal(names)
	assert_array(log).is_equal([["Session", false], ["Alpha", false], ["Pure", false], ["Beta", false]])
	for n: String in ["Session", "Alpha", "Beta"]:
		var node := m.module(n) as Node
		assert_object(node.get_parent()).is_same(m)
		assert_str(String(node.name)).is_equal(n)


func test_pure_module_is_held_but_never_added_to_the_tree() -> void:
	var m := _main()
	var log: Array = []
	var names: Array[String] = ["Session", "Pure"]
	m.run_build_list(_stub_steps(log, names), DataReport.new())
	assert_object(m.module("Pure")).is_instanceof(StubPure)
	assert_int(m.get_child_count()).is_equal(1)


func test_build_stops_at_the_first_step_that_reports_an_error() -> void:
	var m := _main()
	var report := DataReport.new()
	var steps: Array[Main.BuildStep] = [
		Main.BuildStep.new("Session", func() -> Object: return null),
		Main.BuildStep.new("DataPass", func() -> Object:
			report.add("fish.json", "/", "broken")
			return null),
		Main.BuildStep.new("Later", func() -> Object: return null),
	]
	assert_bool(m.run_build_list(steps, report)).is_false()
	assert_array(m.build_order).is_equal(["Session", "DataPass"])


func test_mvp_build_list_starts_with_session_then_event_hub() -> void:
	var m := _main()
	var names: Array[String] = []
	for step: Main.BuildStep in m.mvp_build_list(SessionConfig.new(), DataReport.new()):
		names.append(step.name)
	assert_str(names[0]).is_equal("Session")
	assert_str(names[1]).is_equal("EventHub")
	assert_str(names[2]).is_equal("DataPass")
	assert_int(names.find("HungerMunchiesDrunk")).is_less(names.find("ChillMeterSmoking"))


# --- AC 3: scans over src/ ---

func test_no_script_reaches_a_module_by_root_path_group_or_global_dice() -> void:
	var dice := RegEx.create_from_string(GLOBAL_DICE)
	var hits := PackedStringArray()
	for path: String in _src_scripts():
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			var code := lines[i].get_slice("#", 0)
			for b: Array in BANNED:
				if code.contains(b[0]):
					hits.append("%s:%d %s" % [path, i + 1, b[1]])
			if dice.search(code) != null:
				hits.append("%s:%d calls global dice" % [path, i + 1])
	assert_array(hits).is_empty()


func test_no_module_is_constructed_outside_main() -> void:
	var m := _main()
	var classes := PackedStringArray()
	for step: Main.BuildStep in m.mvp_build_list(SessionConfig.new(), DataReport.new()):
		if step.name != "DataPass":
			classes.append(step.name)
	var hits := PackedStringArray()
	for path: String in _src_scripts():
		if path == "res://src/main/main.gd":
			continue
		var text := FileAccess.get_file_as_string(path)
		for c: String in classes:
			if text.contains(c + ".new("):
				hits.append("%s constructs %s" % [path, c])
	assert_array(hits).is_empty()
