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


## A meter label's left edge: its bar's, or further left when the text is wider than the bar, so the
## line ends at the bar's right edge and never leaves the screen (a long strain name).
static func meter_label_x(text_w: float, bar_x: float, bar_w: float) -> float:
	return minf(bar_x, bar_x + bar_w - text_w)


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


## Rule 13's co-op bed line from Day, Night & Sleep's party ({name, me, in_bed}, this player first):
## in bed, "Waiting for [names]" (who is still up); up, "[name]'s in bed" (or "[names] in bed").
## The first two names, then "+n", so it is one line. Empty in solo and when there is nothing to say.
static func bed_line(party: Array) -> String:
	if party.size() < 2:
		return ""
	var me_in_bed := false
	var up: PackedStringArray = []
	var in_bed: PackedStringArray = []
	for e: Dictionary in party:
		if bool(e.get("me", false)):
			me_in_bed = bool(e.get("in_bed", false))
		elif bool(e.get("in_bed", false)):
			in_bed.append(String(e.get("name", "")))
		else:
			up.append(String(e.get("name", "")))
	if me_in_bed:
		return "" if up.is_empty() else "Waiting for " + _names(up)
	if in_bed.is_empty():
		return ""
	return ("%s's in bed" % in_bed[0]) if in_bed.size() == 1 else (_names(in_bed) + " in bed")


static func _names(names: PackedStringArray) -> String:
	var shown := ", ".join(names.slice(0, 2))
	return shown + (" +%d" % (names.size() - 2) if names.size() > 2 else "")
