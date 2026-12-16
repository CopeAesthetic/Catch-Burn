extends SceneTree
## Stand-in unit-test runner until gdUnit4 is installed (installing it is an owner decision).
## Finds tests/unit/**/*_test.gd, runs every test_* method on a fresh instance, prints PASS/FAIL,
## and quits 1 on any failure.
##   Godot --headless --path . -s res://tests/run_unit_tests.gd

var _passed := 0
var _failed := 0


func _initialize() -> void:
	var files := _find("res://tests/unit")
	files.sort()
	for f in files:
		_run_file(f)
	print("\nUNIT: %d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _find(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_find(dir.path_join(sub)))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with("_test.gd"):
			out.append(dir.path_join(f))
	return out


func _run_file(path: String) -> void:
	var script: GDScript = load(path)
	if script == null:
		print("FAIL %s: does not load" % path)
		_failed += 1
		return
	var names: PackedStringArray = []
	for m: Dictionary in script.get_script_method_list():
		if String(m["name"]).begins_with("test_"):
			names.append(m["name"])
	for n in names:
		var t: UnitCase = script.new()
		t.before_each()
		t.call(n)
		t.after_each()
		var label := "%s::%s" % [path.get_file().get_basename(), n]
		if t.failures.is_empty():
			print("PASS ", label)
			_passed += 1
		else:
			print("FAIL ", label)
			for msg in t.failures:
				print("     ", msg)
			_failed += 1
