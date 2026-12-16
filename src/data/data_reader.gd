class_name DataReader
extends RefCounted
## The only reader of res://data/ (ADR-0004). Parses with JSON.new().parse() to keep the error line,
## and refuses a file whose "format" it does not know.

const KNOWN_FORMAT := 1


static func read(path: String, report: DataReport) -> Dictionary:
	if not FileAccess.file_exists(path):
		report.add(path, "", "file missing")
		return {}
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		report.add(path, "line %d" % json.get_error_line(), json.get_error_message())
		return {}
	if not (json.data is Dictionary):
		report.add(path, "", "top level is not an object")
		return {}
	var d: Dictionary = json.data
	if int(d.get("format", -1)) != KNOWN_FORMAT:
		report.add(path, "format", "unknown format %s" % d.get("format", "none"))
		return {}
	return d


## Reads data/tuning/<system>.json and validates it against [param schema].
static func knobs(system: String, schema: KnobSchema, report: DataReport) -> Dictionary:
	var path := "res://data/tuning/%s.json" % system
	var d := read(path, report)
	if d.is_empty():
		return {}
	return schema.validate(path, d, report)


## True when [param v] is a number with no fractional part (JSON numbers arrive as float).
static func is_integral(v: Variant) -> bool:
	return (v is int) or (v is float and is_equal_approx(float(v), roundf(float(v))))
