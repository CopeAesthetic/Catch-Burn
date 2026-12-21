class_name PackPlan
extends RefCounted
## Home & Dock Menus Formula 1 (Pack): the pack list (the usual, or the fallback) and the one-line
## Pack report. Pure: Inventory performs the moves; this class only plans and words them.


## The usual from a Cooler's stacks ({kind, id, amount} in slot order): each kind's total, in the
## order of the slot where the kind first appears. Empty when the Cooler is empty.
static func usual_from(cooler: Array) -> Array:
	var order: Array = []
	var totals := {}
	for s: Dictionary in cooler:
		var key := "%s:%s" % [s["kind"], s["id"]]
		if int(s["amount"]) <= 0:
			continue
		if not totals.has(key):
			order.append({"kind": String(s["kind"]), "id": String(s["id"])})
			totals[key] = 0
		totals[key] = int(totals[key]) + int(s["amount"])
	var out: Array = []
	for k: Dictionary in order:
		out.append({"kind": k["kind"], "id": k["id"], "target": int(totals["%s:%s" % [k["kind"], k["id"]]])})
	return out


## The fallback list: strains (already sorted highest tier first, then catalogue order) and foods
## (already sorted most held first, then catalogue order), alternating, each one full stack.
static func fallback(strains: Array, foods: Array, strain_cap: int, food_cap: int) -> Array:
	var out: Array = []
	var i := 0
	while i < strains.size() or i < foods.size():
		if i < strains.size():
			out.append({"kind": "strain", "id": String(strains[i]), "target": strain_cap})
		if i < foods.size():
			out.append({"kind": "food", "id": String(foods[i]), "target": food_cap})
		i += 1
	return out


## The amount Pack asks to move for one kind: max(0, target - cooler).
static func want(target: int, in_cooler: int) -> int:
	return maxi(0, target - in_cooler)


## The Pack report. Rows: {kind, name, want, home, moved}; list_empty when pack_list was empty.
static func report(rows: Array) -> String:
	if rows.is_empty():
		return "Nothing at home to pack"
	var all_zero := true
	var all_home_zero := true
	for r: Dictionary in rows:
		if int(r["want"]) > 0:
			all_zero = false
		if int(r["home"]) > 0:
			all_home_zero = false
	if all_zero:
		return "Already packed"
	if all_home_zero:
		return "Nothing at home to pack"
	var moved_any := false
	var room_short: Array = []
	var no_home: Array = []
	var thin_home: Array = []
	var packed: Array = []
	var every_want_room_short := true
	for r: Dictionary in rows:
		var w := int(r["want"])
		var h := int(r["home"])
		var m := int(r["moved"])
		if m > 0:
			moved_any = true
			packed.append(amount_text(String(r["kind"]), m) + " " + String(r["name"]))
		if w <= 0:
			continue
		if m < w:
			if m < mini(w, h):
				room_short.append(String(r["name"]))
			else:
				every_want_room_short = false
				if h <= 0:
					no_home.append(String(r["name"]))
				else:
					thin_home.append(String(r["name"]))
		else:
			every_want_room_short = false
	if not moved_any and every_want_room_short:
		return "No room in the Cooler"
	var parts: PackedStringArray = []
	if not packed.is_empty():
		parts.append("Packed %s." % ", ".join(packed))
	if not room_short.is_empty():
		parts.append("No room for %s." % ", ".join(room_short))
	for n: String in no_home:
		parts.append("No %s at home." % n)
	for n2: String in thin_home:
		parts.append("Not enough %s at home." % n2)
	return " ".join(parts)


## "5.75 g" for strains (two decimals, no trailing zeros), "3" for food.
static func amount_text(kind: String, amount: int) -> String:
	if kind != "strain":
		return str(amount)
	return grams_text(amount) + " g"


static func grams_text(mg: int) -> String:
	var t := "%.2f" % (mg / 1000.0)
	t = t.rstrip("0").rstrip(".")
	return t
