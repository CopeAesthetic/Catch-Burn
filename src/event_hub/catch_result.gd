class_name CatchResult
extends RefCounted
## What a cast caught, made by Fish DB's roll (ADR-0003 Decision 3). Plain values and content
## ids only, never records. Read-only once rolled: a convention, not enforced, and a listener
## never modifies one. It crosses the network and the save only as [method to_dict] /
## [method from_dict], never as an Object. ADR-0004 may add fields, never remove one.
##
## [method from_dict] policy (EH-002): a missing field, a value of the wrong type, a
## non-integral number for an int field, or a [member flag_spent] outside [constant FLAGS]
## is an error ([code]push_error[/code], returns [code]null[/code]). An unknown extra key is
## ignored, so a newer peer's added field does not break an older one.

## Every field, in to_dict order.
const FIELDS: Array[String] = ["is_junk", "entry", "rarity", "rarity_index", "pond", "weight_lb",
	"weight_fraction", "is_trophy", "is_lost_legend", "flag_spent"]
## The values flag_spent may hold.
const FLAGS: Array[StringName] = [&"none", &"yak_bonus", &"lost_legend"]

var is_junk: bool = false
## Stable id of the fish or junk item.
var entry: StringName = &""
## Rarity id (&"common" .. &"legendary", &"lost_legend", &"junk").
var rarity: StringName = &""
## 0 Common .. 4 Legendary, 5 Lost Legend; junk 0 (added to ADR-0003 by EH-002: Economy's
## prices, Fishing Log's completion check, Inventory's keep rank).
var rarity_index: int = 0
## Pond id the catch came from; &"" for junk (added to ADR-0003 by EH-002).
var pond: StringName = &""
var weight_lb: float = 0.0
## 0..1 up the entry's weight range.
var weight_fraction: float = 0.0
var is_trophy: bool = false
var is_lost_legend: bool = false
## &"none", &"yak_bonus" or &"lost_legend" (see [constant FLAGS]).
var flag_spent: StringName = &"none"


## The catch as plain values: bools, an int, floats and Strings (ids written as String).
func to_dict() -> Dictionary:
	return {
		"is_junk": is_junk, "entry": String(entry), "rarity": String(rarity), "rarity_index": rarity_index,
		"pond": String(pond), "weight_lb": weight_lb, "weight_fraction": weight_fraction,
		"is_trophy": is_trophy, "is_lost_legend": is_lost_legend, "flag_spent": String(flag_spent),
	}


## Rebuilds a catch from [method to_dict]'s output, also after a JSON round trip (numbers come
## back as float, ids as String). Returns [code]null[/code] on any error (see the class doc).
static func from_dict(d: Dictionary) -> CatchResult:
	for key: String in FIELDS:
		if not d.has(key):
			push_error("CatchResult: from_dict is missing %s" % key)
			return null
	var r := CatchResult.new()
	for key: String in ["is_junk", "is_trophy", "is_lost_legend"]:
		if typeof(d[key]) != TYPE_BOOL:
			push_error("CatchResult: from_dict %s is not a bool" % key)
			return null
		r.set(key, d[key])
	for key: String in ["entry", "rarity", "pond", "flag_spent"]:
		if typeof(d[key]) != TYPE_STRING and typeof(d[key]) != TYPE_STRING_NAME:
			push_error("CatchResult: from_dict %s is not a String id" % key)
			return null
		r.set(key, StringName(d[key]))
	for key: String in ["weight_lb", "weight_fraction"]:
		if typeof(d[key]) != TYPE_FLOAT and typeof(d[key]) != TYPE_INT:
			push_error("CatchResult: from_dict %s is not a number" % key)
			return null
		r.set(key, float(d[key]))
	var ri: Variant = d["rarity_index"]
	if typeof(ri) == TYPE_FLOAT and float(ri) == floorf(float(ri)):
		ri = int(ri)
	if typeof(ri) != TYPE_INT:
		push_error("CatchResult: from_dict rarity_index is not an integer")
		return null
	r.rarity_index = ri
	if not FLAGS.has(r.flag_spent):
		push_error("CatchResult: from_dict flag_spent %s is not a known flag" % r.flag_spent)
		return null
	return r
