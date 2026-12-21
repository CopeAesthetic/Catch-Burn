class_name FishDB
extends RefCounted
## Fish Database & Spawn Tables (Foundation, step 3). The catalogue, the spawn tables and the
## catch rules (Formulas 1-4). Pure: the random source is always passed in.

const RARITIES: Array[StringName] = [&"common", &"uncommon", &"rare", &"epic", &"legendary", &"lost_legend"]

var _area_names: Dictionary = {}
var _entries: Dictionary = {}       # StringName -> Dictionary
var _by_pond: Dictionary = {}       # pond -> Array of 6 arrays of entry ids
var _ponds: Dictionary = {}         # pond -> {name, area}
var _area_index: Dictionary = {}    # area -> int
var _junk: Array[Dictionary] = []
var _k: Dictionary


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("base_weight", 0, 100).knob("state_bonus", 0.05, 1.0).knob("junk_chance", 0, 0.8) \
		.knob("new_entry_bias", 1, 5).knob("trophy_band", 0.01, 0.2).knob("weight_skew", 1, 3) \
		.knob("yak_legendary_share", 0.2, 0.8)


## Formula 5: the paid YAK LOCK bonus brings the Legendary when [param u] >= 1 - share, else the
## Epic (Epic takes the low end of the draw). Returns the rarity index (3 Epic, 4 Legendary).
static func yak_bonus_rarity(u: float, share: float) -> int:
	return 4 if u >= 1.0 - share else 3


## Checks the content file; errors go to the report (ADR-0004 D3).
static func check(parsed: Dictionary, report: DataReport) -> void:
	var file := "res://data/content/fish.json"
	var ponds := {}
	for p: Dictionary in parsed.get("ponds", []):
		ponds[String(p.get("id", ""))] = true
	var seen := {}
	for e: Dictionary in parsed.get("entries", []):
		var id := String(e.get("id", ""))
		if id.is_empty() or seen.has(id):
			report.add(file, "entries", "empty or duplicate id '%s'" % id)
		seen[id] = true
		if not ponds.has(String(e.get("pond", ""))):
			report.add(file, "entries.%s.pond" % id, "unknown pond")
		if not RARITIES.has(StringName(String(e.get("rarity", "")))):
			report.add(file, "entries.%s.rarity" % id, "unknown rarity")
		if float(e.get("weight_min_lb", 0)) <= 0.0 or float(e.get("weight_max_lb", 0)) < float(e.get("weight_min_lb", 0)):
			report.add(file, "entries.%s" % id, "bad weight range")


func setup(parsed: Dictionary, knobs: Dictionary) -> void:
	_k = knobs
	var ai := 0
	for a: Dictionary in parsed["areas"]:
		_area_index[StringName(a["id"])] = ai
		_area_names[StringName(a["id"])] = String(a.get("name", a["id"]))
		ai += 1
	for p: Dictionary in parsed["ponds"]:
		_ponds[StringName(p["id"])] = {"name": String(p["name"]), "area": StringName(p["area"])}
		_by_pond[StringName(p["id"])] = [[], [], [], [], [], []]
	for e: Dictionary in parsed["entries"]:
		var id := StringName(e["id"])
		var ri := RARITIES.find(StringName(e["rarity"]))
		var rec := {"id": id, "name": String(e["name"]), "pond": StringName(e["pond"]), "rarity": StringName(e["rarity"]),
			"rarity_index": ri, "weight_min_lb": float(e["weight_min_lb"]), "weight_max_lb": float(e["weight_max_lb"]),
			"tags": PackedStringArray(e.get("tags", [])), "note": String(e.get("note", ""))}
		rec.make_read_only()
		_entries[id] = rec
		(_by_pond[rec["pond"]][ri] as Array).append(id)
	for j: Dictionary in parsed["junk"]:
		var jr := {"id": StringName(j["id"]), "name": String(j["name"]), "value_lo_cents": int(j["value_lo_cents"]), "value_hi_cents": int(j["value_hi_cents"])}
		jr.make_read_only()
		_junk.append(jr)
		_entries[jr["id"]] = jr
	_entries.make_read_only()


func entry(id: StringName) -> Dictionary:
	return _entries.get(id, {})


func display_name(id: StringName) -> String:
	return String(_entries.get(id, {}).get("name", String(id)))


func pond_name(pond: StringName) -> String:
	return String(_ponds.get(pond, {}).get("name", String(pond)))


## An area's display name ("North East").
func area_name(area: StringName) -> String:
	return String(_area_names.get(area, String(area)))


## Area index of a pond (Economy's area_mult).
func area_index(pond: StringName) -> int:
	return int(_area_index.get(_ponds.get(pond, {}).get("area", &""), 0))


## The area id a pond belongs to ("" when unknown).
func area_of_pond(pond: StringName) -> String:
	return String(_ponds.get(pond, {}).get("area", &""))


## Area ids in data order.
func area_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for a: StringName in _area_index:
		out.append(a)
	return out


## Every entry id of [param pond] (all rarities, Common first).
func pond_entries(pond: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for r in 6:
		for id: StringName in entries_of(pond, r):
			out.append(id)
	return out


## Every pond id, in data order.
func pond_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for p: StringName in _ponds:
		out.append(p)
	return out


## Pond ids of [param area], in data order.
func ponds_of_area(area: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for p: StringName in _ponds:
		if _ponds[p]["area"] == area:
			out.append(p)
	return out


## Entry ids of [param pond] at rarity index [param r] (0 Common .. 5 Lost Legend).
func entries_of(pond: StringName, r: int) -> Array:
	return _by_pond.get(pond, [[], [], [], [], [], []])[r]


func is_junk(id: StringName) -> bool:
	return _entries.get(id, {}).has("value_lo_cents")


## The rarity indexes a strain tier can hook (Formula 1's non-zero weights; tier 0, sober, reads
## as tier 1). Used by Ask Unc's missing_in_tier (Fishing Log rule 11).
func rarities_open(tier: int) -> Array[int]:
	var out: Array[int] = []
	var weights: Array = _k["base_weight"][clampi(tier, 1, 4) - 1]
	for r in 5:
		if float(weights[r]) > 0.0:
			out.append(r)
	return out


## Formula 1: the chance of each rarity under [param tier] (1-4). Index 0-4.
func rarity_chances(req: CatchRequest) -> PackedFloat64Array:
	var out := PackedFloat64Array([0, 0, 0, 0, 0])
	var weights: Array = _k["base_weight"][req.tier - 1]
	var boosted: Array = _k["boosted"][req.tier - 1]
	var cs := clampi(req.chill_state, 1, 4)
	var mult := 1.0 + float(_k["state_bonus"]) * float(cs - 1)
	var total := 0.0
	for r in 5:
		var w := float(weights[r])
		if w <= 0.0:
			continue
		if bool(boosted[r]):
			w *= mult
		if _is_missing(req, r):
			w *= mult
		out[r] = w
		total += w
	for r in 5:
		out[r] = out[r] / total if total > 0.0 else 0.0
	return out


func _is_missing(req: CatchRequest, r: int) -> bool:
	for id in entries_of(req.pond, r):
		if not req.logged.has(id):
			return true
	return false


## Rolls one catch. Same seed and requests give the same results (Fish DB AC-28).
func roll(req: CatchRequest, rng: RandomNumberGenerator) -> CatchResult:
	if req.lost_legend:
		return _make(entries_of(req.pond, 5)[0], rng)
	var r := 0
	if req.yak_bonus:
		r = yak_bonus_rarity(rng.randf(), float(_k.get("yak_legendary_share", 0.5)))
	elif req.tier <= 0:
		if not _is_missing(req, 0) and rng.randf() < float(_k["junk_chance"]):
			var jr := _make_junk(rng)
			jr.pond = req.pond
			return jr
		r = 0
	else:
		var chances := rarity_chances(req)
		var u := rng.randf()
		var acc := 0.0
		r = 0
		for i in 5:
			acc += chances[i]
			if u < acc and chances[i] > 0.0:
				r = i
				break
	return _make(_pick_entry(req, r, rng), rng)


## Formula 2: which entry within the rarity; unlogged entries weigh new_entry_bias, and entries
## carrying the equipped lure's tag weigh lure_bias more (Gear & Item Database: lures).
func _pick_entry(req: CatchRequest, r: int, rng: RandomNumberGenerator) -> StringName:
	var ids := entries_of(req.pond, r)
	var total := 0.0
	var ws: Array[float] = []
	for id in ids:
		var w := float(_k["new_entry_bias"]) if not req.logged.has(id) else 1.0
		if req.lure_tag != &"" and (_entries[id]["tags"] as PackedStringArray).has(String(req.lure_tag)):
			w *= req.lure_bias
		ws.append(w)
		total += w
	var u := rng.randf() * total
	for i in ids.size():
		u -= ws[i]
		if u <= 0.0:
			return ids[i]
	return ids[ids.size() - 1]


## Formula 4: weight from u^skew; trophy in the top trophy_band of the range.
func _make(id: StringName, rng: RandomNumberGenerator) -> CatchResult:
	var e: Dictionary = _entries[id]
	var res := CatchResult.new()
	res.entry = id
	res.rarity = e["rarity"]
	res.rarity_index = e["rarity_index"]
	res.pond = e["pond"]
	res.is_lost_legend = res.rarity_index == 5
	res.weight_fraction = pow(rng.randf(), float(_k["weight_skew"]))
	res.weight_lb = snappedf(lerpf(e["weight_min_lb"], e["weight_max_lb"], res.weight_fraction), 0.01)
	res.is_trophy = not res.is_lost_legend and res.weight_fraction >= 1.0 - float(_k["trophy_band"])
	return res


func _make_junk(rng: RandomNumberGenerator) -> CatchResult:
	var j: Dictionary = _junk[rng.randi_range(0, _junk.size() - 1)]
	var res := CatchResult.new()
	res.is_junk = true
	res.entry = j["id"]
	res.rarity = &"junk"
	res.rarity_index = 0
	return res
