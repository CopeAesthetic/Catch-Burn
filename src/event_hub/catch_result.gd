class_name CatchResult
extends RefCounted
## What a cast caught (Fish DB). Plain values, read-only once rolled (ADR-0003).

var is_junk: bool = false
var entry: StringName = &""
var rarity: StringName = &""
var rarity_index: int = 0
var pond: StringName = &""
var weight_lb: float = 0.0
var weight_fraction: float = 0.0
var is_trophy: bool = false
var is_lost_legend: bool = false
var flag_spent: StringName = &"none"


func to_dict() -> Dictionary:
	return {
		"is_junk": is_junk, "entry": String(entry), "rarity": String(rarity), "rarity_index": rarity_index,
		"pond": String(pond), "weight_lb": weight_lb, "weight_fraction": weight_fraction,
		"is_trophy": is_trophy, "is_lost_legend": is_lost_legend, "flag_spent": String(flag_spent),
	}


static func from_dict(d: Dictionary) -> CatchResult:
	var r := CatchResult.new()
	r.is_junk = bool(d.get("is_junk", false))
	r.entry = StringName(String(d.get("entry", "")))
	r.rarity = StringName(String(d.get("rarity", "")))
	r.rarity_index = int(d.get("rarity_index", 0))
	r.pond = StringName(String(d.get("pond", "")))
	r.weight_lb = float(d.get("weight_lb", 0.0))
	r.weight_fraction = float(d.get("weight_fraction", 0.0))
	r.is_trophy = bool(d.get("is_trophy", false))
	r.is_lost_legend = bool(d.get("is_lost_legend", false))
	r.flag_spent = StringName(String(d.get("flag_spent", "none")))
	return r
