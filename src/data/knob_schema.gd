class_name KnobSchema
extends RefCounted
## A system's tuning knobs: names with safe ranges in code, values in data/tuning/<system>.json (ADR-0004 D5).

var _ranges: Dictionary = {}  # String -> [min, max] ; arrays are checked element-wise


func knob(key: String, lo: float, hi: float) -> KnobSchema:
	_ranges[key] = [lo, hi]
	return self


## Checks [param parsed] against the schema; errors go to [param report]. Returns the knob dictionary.
func validate(file: String, parsed: Dictionary, report: DataReport) -> Dictionary:
	for key: String in _ranges:
		if not parsed.has(key):
			report.add(file, key, "missing knob")
			continue
		var lo: float = _ranges[key][0]
		var hi: float = _ranges[key][1]
		_check_value(file, key, parsed[key], lo, hi, report)
	return parsed


func _check_value(file: String, path: String, v: Variant, lo: float, hi: float, report: DataReport) -> void:
	if v is Array:
		for i in (v as Array).size():
			_check_value(file, "%s[%d]" % [path, i], v[i], lo, hi, report)
	elif v is Dictionary:
		for k: Variant in (v as Dictionary):
			_check_value(file, "%s.%s" % [path, k], v[k], lo, hi, report)
	elif v is float or v is int:
		if float(v) < lo or float(v) > hi:
			report.add(file, path, "value %s outside %s..%s" % [v, lo, hi])
	elif v is bool:
		pass
	else:
		report.add(file, path, "not a number")
