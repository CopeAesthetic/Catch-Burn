class_name FishingLogUnc
extends Node
## Fishing Log & Unc (Core). Per player: a row per species caught (count, best weight, sold),
## milestones (entry_logged, personal_best_set, trophy_landed, rarity_completed, pond_completed)
## and a player save section (10 KB budget, ADR-0008).

var _events: EventHub
var _fish: FishDB
var _rows: Dictionary = {}   # player -> {entry String -> {count, best_lb, sold, trophies}}


func setup(events: EventHub, fish: FishDB, save: SaveRegistry) -> void:
	_events = events
	_fish = fish
	events.fish_landed.connect(_on_fish_landed)
	events.fish_sold.connect(_on_fish_sold)
	var def := SectionDef.new()
	def.name = &"fishing_log"
	def.to_plain = _to_plain
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 10240
	save.register_section(def)


func _new_game(p: int) -> void:
	_rows[p] = {}


## The entry ids [param p] has logged at [param pond] (a set).
func logged_set(p: int, pond: StringName) -> Dictionary:
	var out := {}
	for id: String in _rows[p]:
		if _fish.entry(StringName(id)).get("pond", &"") == pond:
			out[StringName(id)] = true
	return out


## Fishing Log rule 6's milestone keys: "pond:<id>" (every non-Lost-Legend entry of the pond
## logged) and "area:<id>" (every non-Lost-Legend entry of every pond in the area logged).
func has_reached(p: int, key: String) -> bool:
	if not _rows.has(p):
		return false
	if key.begins_with("pond:"):
		return _pond_done(p, StringName(key.substr(5)))
	if key.begins_with("area:"):
		var ponds := _fish.ponds_of_area(StringName(key.substr(5)))
		if ponds.is_empty():
			return false
		for pond: StringName in ponds:
			if not _pond_done(p, pond):
				return false
		return true
	return false


func _pond_done(p: int, pond: StringName) -> bool:
	var logged := logged_set(p, pond)
	var any := false
	for ri in 5:
		for id: StringName in _fish.entries_of(pond, ri):
			any = true
			if not logged.has(id):
				return false
	return any


func row(p: int, entry: StringName) -> Dictionary:
	return _rows[p].get(String(entry), {})


func sold_count(p: int, entry: StringName) -> int:
	return int(row(p, entry).get("sold", 0))


func _on_fish_landed(p: int, r: CatchResult) -> void:
	if r.is_junk:
		return
	var rows: Dictionary = _rows[p]
	var key := String(r.entry)
	var first := not rows.has(key)
	if first:
		rows[key] = {"count": 0, "best_lb": 0.0, "sold": 0, "trophies": 0}
	var row_d: Dictionary = rows[key]
	row_d["count"] = int(row_d["count"]) + 1
	var prev := float(row_d["best_lb"])
	if r.is_trophy:
		row_d["trophies"] = int(row_d["trophies"]) + 1
	if first:
		row_d["best_lb"] = r.weight_lb
		_events.announce_entry_logged(p, r.entry, r.weight_lb, r.is_trophy)
		_check_completion(p, r)
	elif r.weight_lb > prev:
		row_d["best_lb"] = r.weight_lb
		_events.announce_personal_best_set(p, r.entry, r.weight_lb, r.is_trophy, prev)
	if r.is_trophy:
		_events.announce_trophy_landed(p, r.entry, r.weight_lb)


func _check_completion(p: int, r: CatchResult) -> void:
	var logged := logged_set(p, r.pond)
	for id in _fish.entries_of(r.pond, r.rarity_index):
		if not logged.has(id):
			return
	_events.announce_rarity_completed(p, r.pond, r.rarity)
	for ri in 5:
		for id in _fish.entries_of(r.pond, ri):
			if not logged.has(id):
				return
	_events.announce_pond_completed(p, r.pond)
	var area := StringName(_fish.area_of_pond(r.pond))
	if has_reached(p, "area:" + String(area)):
		_events.announce_area_completed(p, area)


func _on_fish_sold(p: int, entry: StringName) -> void:
	if _rows[p].has(String(entry)):
		_rows[p][String(entry)]["sold"] = int(_rows[p][String(entry)]["sold"]) + 1


func _to_plain(p: int) -> Dictionary:
	return (_rows[p] as Dictionary).duplicate(true)


func _from_plain(p: int, d: Dictionary) -> Error:
	_rows[p] = d.duplicate(true)
	return OK
