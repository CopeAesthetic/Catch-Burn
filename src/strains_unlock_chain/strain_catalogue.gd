class_name StrainCatalogue
extends RefCounted
## The strain catalogue (loaded after Fish DB and checked against its ponds, ADR-0004).

const TIER_NAMES: Array[String] = ["Sober", "Reggie", "Home Grown", "Top Shelf", "Straight Fire"]

var _strains: Dictionary = {}
var _by_pond: Dictionary = {}    # pond -> Array[StringName] by tier 1..4 (index 0..3)


static func check(parsed: Dictionary, fish: Dictionary, report: DataReport) -> void:
	var file := "res://data/content/strains.json"
	var ponds := {}
	for p: Dictionary in fish.get("ponds", []):
		ponds[String(p["id"])] = true
	for s: Dictionary in parsed.get("strains", []):
		if not ponds.has(String(s.get("pond", ""))):
			report.add(file, "strains.%s.pond" % s.get("id", "?"), "unknown pond")
		if not DataReader.is_integral(s.get("tier", 0)) or int(s.get("tier", 0)) < 1 or int(s.get("tier", 0)) > 4:
			report.add(file, "strains.%s.tier" % s.get("id", "?"), "tier must be an integer 1-4")


func setup(parsed: Dictionary) -> void:
	for s: Dictionary in parsed["strains"]:
		var id := StringName(s["id"])
		var rec := {"id": id, "name": String(s["name"]), "pond": StringName(s["pond"]), "tier": int(s["tier"])}
		rec.make_read_only()
		_strains[id] = rec
		if not _by_pond.has(rec["pond"]):
			_by_pond[rec["pond"]] = [&"", &"", &"", &""]
		_by_pond[rec["pond"]][rec["tier"] - 1] = id


func strain(id: StringName) -> Dictionary:
	return _strains.get(id, {})


func display_name(id: StringName) -> String:
	return String(_strains.get(id, {}).get("name", String(id)))


func tier(id: StringName) -> int:
	return int(_strains.get(id, {}).get("tier", 0))


func pond(id: StringName) -> StringName:
	return _strains.get(id, {}).get("pond", &"")


## The strain of [param p_tier] (1-4) at [param p_pond].
func of_pond(p_pond: StringName, p_tier: int) -> StringName:
	return _by_pond.get(p_pond, [&"", &"", &"", &""])[p_tier - 1]


func is_strain(id: StringName) -> bool:
	return _strains.has(id)
