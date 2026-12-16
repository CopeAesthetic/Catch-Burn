class_name DataReport
extends RefCounted
## Collected data errors: file, path and rule (ADR-0004 D3).

var errors: PackedStringArray = []


func add(file: String, path: String, rule: String) -> void:
	errors.append("%s %s: %s" % [file, path, rule])


func ok() -> bool:
	return errors.is_empty()


func text() -> String:
	return "\n".join(errors)
