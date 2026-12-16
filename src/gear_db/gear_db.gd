class_name GearDB
extends RefCounted
## Gear & Item Database (Foundation, step 3). Items, foods, the starting kit and the stat
## contract (Formula 1): max(0, base + min(sum flat, flat_max)) * clamp(1 + sum percent) * product(factor).

const PCT_FLOOR := -0.5
const PCT_CAP := 1.0

var _items: Dictionary = {}
var _foods: Dictionary = {}
var _food_order: Array[StringName] = []
var starting_kit: Dictionary = {}


static func check(parsed: Dictionary, report: DataReport) -> void:
	var file := "res://data/content/gear.json"
	var seen := {}
	for it: Dictionary in parsed.get("items", []) + parsed.get("foods", []):
		var id := String(it.get("id", ""))
		if id.is_empty() or seen.has(id):
			report.add(file, "items", "empty or duplicate id '%s'" % id)
		seen[id] = true
	for slot: String in (parsed.get("starting_kit", {}).get("equipped", {}) as Dictionary):
		if not seen.has(String(parsed["starting_kit"]["equipped"][slot])):
			report.add(file, "starting_kit.equipped.%s" % slot, "unknown item")


func setup(parsed: Dictionary) -> void:
	for it: Dictionary in parsed["items"]:
		var rec := it.duplicate(true)
		rec.make_read_only()
		_items[StringName(it["id"])] = rec
	for f: Dictionary in parsed["foods"]:
		var rec2 := f.duplicate(true)
		rec2.make_read_only()
		_foods[StringName(f["id"])] = rec2
		_food_order.append(StringName(f["id"]))
	starting_kit = parsed["starting_kit"].duplicate(true)
	starting_kit.make_read_only()


func item(id: StringName) -> Dictionary:
	return _items.get(id, {})


func food(id: StringName) -> Dictionary:
	return _foods.get(id, {})


func foods() -> Array[StringName]:
	return _food_order


func display_name(id: StringName) -> String:
	if _items.has(id):
		return String(_items[id]["name"])
	return String(_foods.get(id, {}).get("name", String(id)))


## Formula 1 over the equipped item ids in [param loadout].
func resolve(stat_key: StringName, base: float, loadout: Array, flat_max: float = INF,
		pct_floor: float = PCT_FLOOR, pct_cap: float = PCT_CAP) -> float:
	var flat := 0.0
	var pct := 0.0
	var factor := 1.0
	for id: StringName in loadout:
		var it: Dictionary = _items.get(id, {})
		for s: Dictionary in it.get("stats", []):
			if StringName(String(s["key"])) != stat_key:
				continue
			flat += float(s.get("flat", 0.0))
			pct += float(s.get("percent", 0.0))
			factor *= float(s.get("factor", 1.0))
	return maxf(0.0, base + minf(flat, flat_max)) * clampf(1.0 + pct, 1.0 + pct_floor, 1.0 + pct_cap) * factor
