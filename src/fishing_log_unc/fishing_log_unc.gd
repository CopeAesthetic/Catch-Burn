class_name FishingLogUnc
extends Node
## Fishing Log & Unc (design/gdd/fishing-log-unc.md). Per player: a row per entry landed (count,
## best weight, sold, trophies), the milestone set (rarity / pond / area / whole log), Unc's title
## (Formula 2), the stories (rule 10) and Ask Unc's previous line (Formula 3). Emits entry_logged,
## personal_best_set, trophy_landed, rarity_completed, pond_completed, area_completed,
## log_completed, title_raised and story_unlocked. The player save section has a 10 KB budget
## (ADR-0008). The log reports; it unlocks nothing itself (rule 6).

## Rule 11's fixed list of tip conditions.
const CONDITIONS: Array[String] = ["missing_in_tier", "needs_next_strain", "next_pond_picture", "night"]

var _events: EventHub
var _fish: FishDB
var _rows: Dictionary = {}    # player -> {entry String -> {count, best_lb, sold, trophies}}
var _meta: Dictionary = {}    # player -> {milestones: {key: true}, title: int, stories: {id: true}, prev: String}
var _content: Dictionary = {"titles": [], "stories": [], "tips": [], "quotes": [{"id": "q", "text": "..."}]}
var _tip_chance: float = 0.7
var _thresholds: Array = [0, 9, 36, 72, 144, 216, 288, "all"]
## Warnings logged for unknown entry ids (AC-23), for tests.
var warnings: PackedStringArray = []


func setup(events: EventHub, fish: FishDB, save: SaveRegistry) -> void:
	_events = events
	_fish = fish
	events.fish_landed.connect(_on_fish_landed)
	events.fish_sold.connect(_on_fish_sold)
	events.item_received.connect(_on_item_received)
	var def := SectionDef.new()
	def.name = &"fishing_log"
	def.to_plain = _to_plain
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 10240
	save.register_section(def)


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("tip_chance", 0.0, 1.0)


## Formula 2's load check, run on the configured list before "all" is resolved. Returns "" when
## the list is good, else the problem.
static func threshold_problem(list: Array) -> String:
	if list.size() < 2:
		return "title_threshold needs at least two steps"
	if typeof(list[-1]) != TYPE_STRING or String(list[-1]) != "all":
		return "title_threshold must end with \"all\""
	if not (typeof(list[0]) in [TYPE_INT, TYPE_FLOAT]) or int(list[0]) != 0:
		return "title_threshold must start at 0"
	for i in range(1, list.size() - 1):
		if not (typeof(list[i]) in [TYPE_INT, TYPE_FLOAT]) or int(list[i]) <= int(list[i - 1]):
			return "title_threshold must rise strictly (step %d)" % i
	return ""


## Rule 10/11's content check (AC-18): every story names a strain in [param strains] or an entry
## in the data ([param is_strain] answers for a strain id); every tip names a condition on rule 11's list; at least one quote.
static func content_problems(content: Dictionary, is_strain: Callable, fish: FishDB) -> PackedStringArray:
	var out: PackedStringArray = []
	for s: Dictionary in content.get("stories", []):
		var of := StringName(String(s.get("of", "")))
		if String(s.get("trigger", "")) == "strain" and not bool(is_strain.call(of)):
			out.append("story %s: strain %s is not in the data" % [s.get("id", "?"), of])
		elif String(s.get("trigger", "")) == "entry" and fish.entry(of).is_empty():
			out.append("story %s: entry %s is not in the data" % [s.get("id", "?"), of])
		elif not String(s.get("trigger", "")) in ["strain", "entry"]:
			out.append("story %s: unknown trigger %s" % [s.get("id", "?"), s.get("trigger", "")])
	for t: Dictionary in content.get("tips", []):
		if not String(t.get("condition", "")) in CONDITIONS:
			out.append("tip %s: unknown condition %s" % [t.get("id", "?"), t.get("condition", "")])
	if (content.get("quotes", []) as Array).is_empty():
		out.append("quotes: Unc needs at least one quote")
	return out


## Unc's content (titles, stories, tips, quotes) and the knobs. Refuses bad data into [param report].
func set_content(content: Dictionary, knobs: Dictionary, is_strain: Callable, report: DataReport) -> bool:
	var ok := true
	for problem in content_problems(content, is_strain, _fish):
		report.add("res://data/content/unc.json", "unc", problem)
		ok = false
	var tp := threshold_problem(knobs.get("title_threshold", []))
	if not tp.is_empty():
		report.add("res://data/tuning/fishing_log_unc.json", "title_threshold", tp)
		ok = false
	if ok:
		_content = content
		_tip_chance = float(knobs["tip_chance"])
		_thresholds = knobs["title_threshold"]
	return ok


func _new_game(p: int) -> void:
	_rows[p] = {}
	_meta[p] = {"milestones": {}, "title": 0, "stories": {}, "prev": ""}


func _m(p: int) -> Dictionary:
	if not _meta.has(p):
		_meta[p] = {"milestones": {}, "title": 0, "stories": {}, "prev": ""}
	if not _rows.has(p):
		_rows[p] = {}
	return _meta[p]


## The entry ids [param p] has logged at [param pond] (a set).
func logged_set(p: int, pond: StringName) -> Dictionary:
	var out := {}
	for id: String in _rows.get(p, {}):
		if _fish.entry(StringName(id)).get("pond", &"") == pond:
			out[StringName(id)] = true
	return out


## Formula 1: every logged entry the data knows (rows for unknown ids count nowhere).
func logged_count(p: int) -> int:
	var n := 0
	for id: String in _rows.get(p, {}):
		if not _fish.entry(StringName(id)).is_empty():
			n += 1
	return n


## The data's total entries (Formula 2's "all").
func total_entries() -> int:
	var n := 0
	for pond: StringName in _fish.pond_ids():
		n += _fish.pond_entries(pond).size()
	return n


## Fishing Log rule 6's milestone keys: "rarity:<pond>:<rarity>" (every entry of that rarity at
## the pond logged), "pond:<id>" (every non-Lost-Legend entry of the pond
## logged) and "area:<id>" (every pond of the area). A key in the saved milestone set stays reached
## after a data update (AC-22).
func has_reached(p: int, key: String) -> bool:
	if not _rows.has(p):
		return false
	if _m(p)["milestones"].has(key):
		return true
	return _computed(p, key)


func _computed(p: int, key: String) -> bool:
	if key.begins_with("rarity:"):
		var parts := key.split(":")
		var ri := FishDB.RARITIES.find(StringName(parts[2])) if parts.size() == 3 else -1
		if ri < 0 or ri > 4:
			return false
		var ids: Array = _fish.entries_of(StringName(parts[1]), ri)
		var logged := logged_set(p, StringName(parts[1]))
		return not ids.is_empty() and ids.all(func(id: StringName) -> bool: return logged.has(id))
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
	return _rows.get(p, {}).get(String(entry), {})


func sold_count(p: int, entry: StringName) -> int:
	return int(row(p, entry).get("sold", 0))


# --- Landing (rules 3, 6) -------------------------------------------------------------------------

func _on_fish_landed(p: int, r: CatchResult) -> void:
	if r.is_junk:
		return
	if _fish.entry(r.entry).is_empty():
		var w := "Fishing Log: a landing names unknown entry %s; ignored" % r.entry
		warnings.append(w)
		push_warning(w)
		return
	_m(p)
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
		if r.is_trophy:
			_events.announce_trophy_landed(p, r.entry, r.weight_lb)   # before completions (Cosmetics AC-17's order)
		_check_completion(p, r)
		_check_title(p, true)
		_unlock_stories(p, "entry", r.entry, true)
		return
	if r.weight_lb > prev:
		row_d["best_lb"] = r.weight_lb
		_events.announce_personal_best_set(p, r.entry, r.weight_lb, r.is_trophy, prev)
	if r.is_trophy:
		_events.announce_trophy_landed(p, r.entry, r.weight_lb)


## Adds [param key] to the milestone set; true only the first time (the caller emits then).
func _mark(p: int, key: String) -> bool:
	var ms: Dictionary = _m(p)["milestones"]
	if ms.has(key):
		return false
	ms[key] = true
	return true


func _check_completion(p: int, r: CatchResult) -> void:
	var logged := logged_set(p, r.pond)
	var rarity_done := true
	for id in _fish.entries_of(r.pond, r.rarity_index):
		if not logged.has(id):
			rarity_done = false
	if rarity_done and r.rarity_index < 5 and _mark(p, "rarity:%s:%s" % [r.pond, r.rarity]):
		_events.announce_rarity_completed(p, r.pond, r.rarity)
	if _pond_done(p, r.pond) and _mark(p, "pond:" + String(r.pond)):
		_events.announce_pond_completed(p, r.pond)
	var area := StringName(_fish.area_of_pond(r.pond))
	if _computed(p, "area:" + String(area)) and _mark(p, "area:" + String(area)):
		_events.announce_area_completed(p, area)
	var total := total_entries()
	if logged_count(p) >= total and total > 0 and _mark(p, "log:%d" % total):
		_events.announce_log_completed(p, total)


# --- Unc's title (rule 9, Formula 2) ---------------------------------------------------------------

## Formula 2: the highest step whose threshold the logged count meets. A threshold at or above the
## data's total (other than "all") can never be met; no step is renumbered.
static func title_step_for(count: int, thresholds: Array, total: int) -> int:
	var step := 0
	for k in thresholds.size():
		var t: Variant = thresholds[k]
		var need := total if typeof(t) == TYPE_STRING else int(t)
		if typeof(t) != TYPE_STRING and need >= total:
			continue
		if count >= need:
			step = k
	return step


## The title step shown: the higher of Formula 2's step and the highest ever reached.
func title_step(p: int) -> int:
	return maxi(int(_m(p)["title"]), title_step_for(logged_count(p), _thresholds, total_entries()))


func title_name(p: int) -> String:
	var titles: Array = _content.get("titles", [])
	var s := title_step(p)
	return String(titles[s]) if s < titles.size() else "Kid"


func _check_title(p: int, announce: bool) -> void:
	var m := _m(p)
	var step := title_step_for(logged_count(p), _thresholds, total_entries())
	if step > int(m["title"]):
		m["title"] = step
		if announce:
			_events.announce_title_raised(p, step)


# --- Stories (rule 10) -----------------------------------------------------------------------------

func _on_item_received(p: int, item: StringName) -> void:
	_unlock_stories(p, "strain", StrainCatalogue.strain_of(item), true)


func _unlock_stories(p: int, trigger: String, id: StringName, announce: bool) -> void:
	var have: Dictionary = _m(p)["stories"]
	for s: Dictionary in _content.get("stories", []):
		if String(s["trigger"]) == trigger and StringName(String(s["of"])) == id and not have.has(String(s["id"])):
			have[String(s["id"])] = true
			if announce:
				_events.announce_story_unlocked(p, StringName(String(s["id"])))


## The stories [param p] has unlocked, in content order: [{id, title, text}].
func stories(p: int) -> Array:
	var out: Array = []
	for s: Dictionary in _content.get("stories", []):
		if _m(p)["stories"].has(String(s["id"])):
			out.append(s)
	return out


# --- Ask Unc (rule 11, Formula 3) ------------------------------------------------------------------

## Which of rule 11's conditions hold. [param req]: {pond, tier, picture_bought (or no next pond:
## true), night}. Lost Legends never count.
func conditions(p: int, req: Dictionary) -> Dictionary:
	var pond := StringName(String(req.get("pond", "")))
	var open := _fish.rarities_open(int(req.get("tier", 0)))
	var logged := logged_set(p, pond)
	var missing_open := false
	var missing_higher := false
	for ri in 5:
		for id: StringName in _fish.entries_of(pond, ri):
			if logged.has(id):
				continue
			if ri in open:
				missing_open = true
			else:
				missing_higher = true
	return {"missing_in_tier": missing_open, "needs_next_strain": not missing_open and missing_higher,
		"next_pond_picture": _pond_done(p, pond) and not bool(req.get("picture_bought", true)),
		"night": bool(req.get("night", false))}


## Formula 3: one line for Ask Unc. Draws u then v from [param rng] (in that order, always).
## Remembers the line's id as the previous line.
func ask_unc(p: int, req: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var u := rng.randf()
	var v := rng.randf()
	var m := _m(p)
	var prev := String(m["prev"])
	var cond := conditions(p, req)
	var tips: Array = (_content.get("tips", []) as Array).filter(func(t: Dictionary) -> bool:
		return bool(cond.get(String(t["condition"]), false)) and String(t["id"]) != prev)
	var quotes: Array = (_content.get("quotes", []) as Array).filter(func(q: Dictionary) -> bool: return String(q["id"]) != prev)
	if quotes.is_empty():
		quotes = _content.get("quotes", [])   # a repeat beats no answer
	var pick: Array = tips if (u < _tip_chance and not tips.is_empty()) else quotes
	var line: Dictionary = pick[mini(int(floor(v * pick.size())), pick.size() - 1)]
	m["prev"] = String(line["id"])
	return line


# --- Selling (rule 4) and saves ------------------------------------------------------------------

func _on_fish_sold(p: int, entry: StringName) -> void:
	if _rows.get(p, {}).has(String(entry)):
		_rows[p][String(entry)]["sold"] = int(_rows[p][String(entry)]["sold"]) + 1


func _to_plain(p: int) -> Dictionary:
	var m := _m(p)
	return {"rows": (_rows[p] as Dictionary).duplicate(true), "milestones": (m["milestones"] as Dictionary).keys(),
		"title": int(m["title"]), "stories": (m["stories"] as Dictionary).keys(), "prev": String(m["prev"])}


## Loads a section. An older section (rows only) loads too. On every load the milestone set, the
## title and the entry-triggered stories catch up silently (Edge Cases: no events on load).
func _from_plain(p: int, d: Dictionary) -> Error:
	var rows: Dictionary = d.get("rows", d) if d.has("rows") else d
	_rows[p] = rows.duplicate(true)
	_meta[p] = {"milestones": {}, "title": int(d.get("title", 0)), "stories": {}, "prev": String(d.get("prev", ""))}
	for k: Variant in d.get("milestones", []):
		_meta[p]["milestones"][String(k)] = true
	for s: Variant in d.get("stories", []):
		_meta[p]["stories"][String(s)] = true
	for id: String in _rows[p]:
		if _fish.entry(StringName(id)).is_empty():
			var w := "Fishing Log: saved row %s is not in the data; kept, counted nowhere" % id
			warnings.append(w)
			push_warning(w)
		else:
			_unlock_stories(p, "entry", StringName(id), false)
	for pond: StringName in _fish.pond_ids():
		if _pond_done(p, pond):
			_mark(p, "pond:" + String(pond))
		for ri in 5:
			var rk := "rarity:%s:%s" % [pond, FishDB.RARITIES[ri]]
			if _computed(p, rk):
				_mark(p, rk)
	for area: StringName in _fish.area_ids():
		if _computed(p, "area:" + String(area)):
			_mark(p, "area:" + String(area))
	_check_title(p, false)
	return OK
