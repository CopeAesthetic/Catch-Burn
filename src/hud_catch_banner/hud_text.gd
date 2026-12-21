class_name HudText
extends RefCounted
## HUD & Catch Banner text rules: Formula 1 (weight display) and rule 11's quip pick.


## Formula 1: "< 1 oz" under an ounce, whole ounces under a pound, else pounds to one decimal.
## Halves round up. A fish that rounds to 16 oz reads "1.0 lb", never "16 oz".
static func weight_text(w: float) -> String:
	if w * 16.0 < 1.0:
		return "< 1 oz"
	var oz := int(floor(w * 16.0 + 0.5))
	if oz < 16:
		return "%d oz" % oz
	return "%.1f lb" % (floor(w * 10.0 + 0.5) / 10.0)


## Rule 11: a quip for [param set_name] ("common" .. "legendary", "junk", "lost_legend"), never the
## same id twice in a row ([param previous]). One quip in a set repeats. [param roll] is in [0, 1).
static func pick_quip(quips: Dictionary, set_name: String, previous: String, roll: float) -> Dictionary:
	var lines: Array = quips.get(set_name, [])
	if lines.is_empty():
		return {}
	var pool: Array = lines.filter(func(q: Dictionary) -> bool: return String(q["id"]) != previous)
	if pool.is_empty():
		pool = lines
	return pool[mini(int(floor(roll * pool.size())), pool.size() - 1)]
