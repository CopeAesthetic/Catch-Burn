class_name UnitCase
extends RefCounted
## Base for unit tests run by tests/run_unit_tests.gd (a stand-in until gdUnit4 is installed).
## Each `test_*` method runs on a fresh instance; `before_each` / `after_each` bracket it.
## Failures are collected, not thrown, so one test reports every failed assertion.

var failures: PackedStringArray = []
var _owned: Array[Object] = []


## Called before each test on a fresh instance.
func before_each() -> void:
	pass


## Called after each test; frees every Node handed to own().
func after_each() -> void:
	for o in _owned:
		if is_instance_valid(o) and o is Node:
			(o as Node).free()
	_owned.clear()


## Registers a Node built outside the tree so after_each frees it. Returns it.
func own(o: Object) -> Object:
	_owned.append(o)
	return o


func assert_true(cond: bool, what: String) -> void:
	if not cond:
		failures.append("expected true: %s" % what)


func assert_false(cond: bool, what: String) -> void:
	if cond:
		failures.append("expected false: %s" % what)


func assert_eq(actual: Variant, expected: Variant, what: String) -> void:
	if typeof(actual) != typeof(expected) or actual != expected:
		failures.append("%s: expected %s (%s), got %s (%s)" % [what, expected, type_string(typeof(expected)), actual, type_string(typeof(actual))])


func assert_near(actual: float, expected: float, eps: float, what: String) -> void:
	if absf(actual - expected) > eps:
		failures.append("%s: expected %.6f ± %g, got %.6f" % [what, expected, eps, actual])
