class_name InventoryStorage
extends Node
## Inventory & Storage (Core). Per player: the stringer, the Cooler, the equipped loadout, and the
## shack's dresser (weed) and fridge (food). Keeps landed catches (catch_kept / catch_let_go),
## spoils the stringer at overnight step 1, and saves a player section (ADR-0008, 8 KB).
## Owned gear and the Tackle Box slots; ladders (Cooler, stringer, kayak) use the best step owned.
## The fridge also holds beer (Gear & Item Database: beer is fridge only).

var _session: Session
var _events: EventHub
var _gear: GearDB
var _fish: FishDB
var _strains: StrainCatalogue
var _k: Dictionary
var _p: Dictionary = {}   # player -> record


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("flower_cap_mg", 1000, 28000).knob("conc_cap_mg", 250, 14000).knob("food_cap", 1, 20) \
		.knob("min_hits_per_stack", 5, 100)


## Formula 2: a catch's keep rank (fresh 2 / spoiled 1 / junk 0, rarity, trophy, weight fraction),
## compared left to right. [param entry] is a stringer entry {catch, fresh}.
static func keep_rank(entry: Dictionary) -> Array:
	var c: Dictionary = entry.get("catch", {})
	if bool(c.get("is_junk", false)):
		return [0, 0, 0, 0.0]
	return [2 if bool(entry.get("fresh", true)) else 1, int(c.get("rarity_index", 0)),
		1 if bool(c.get("is_trophy", false)) else 0, float(c.get("weight_fraction", 0.0))]


## True when rank [param a] is strictly above rank [param b] (the first unequal term decides).
static func rank_above(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] != b[i]:
			return a[i] > b[i]
	return false


## Formula 2's full-stringer decision: the index of the catch [param new_entry] bumps, or -1 when
## the new catch is let go. The lowest rank goes, the earliest landed among equals; a tie keeps
## what the player has.
static func bump_index(stringer_entries: Array, new_entry: Dictionary) -> int:
	var lo := -1
	for i in stringer_entries.size():
		if lo < 0 or rank_above(keep_rank(stringer_entries[lo]), keep_rank(stringer_entries[i])):
			lo = i
	if lo >= 0 and rank_above(keep_rank(new_entry), keep_rank(stringer_entries[lo])):
		return lo
	return -1


## Formula 3's hit check: a full stack must give at least min_hits_per_stack hits with the
## reference loadout, flower with the starting kit's smoking item and concentrate with the
## lightest needs_concentrate item. Errors name the form.
static func check_hits(k: Dictionary, chill: Dictionary, gear: Dictionary, report: DataReport) -> void:
	const F := "inventory_storage.json"
	var items: Dictionary = {}
	for it: Dictionary in gear.get("items", []):
		items[String(it["id"])] = it
	var factor := func(it: Dictionary) -> float:
		var f := 1.0
		for st: Dictionary in it.get("stats", []):
			if String(st.get("key", "")) == "grams_per_hit":
				f *= float(st.get("factor", 1.0))
		return f
	var flower_item: Dictionary = items.get(String(gear.get("starting_kit", {}).get("equipped", {}).get("smoking_item", "")), {})
	var conc_f := INF
	for it: Dictionary in items.values():
		if (it.get("flags", []) as Array).has("needs_concentrate"):
			conc_f = minf(conc_f, factor.call(it))
	var need := float(k.get("min_hits_per_stack", 20))
	var forms := [["flower", float(k["flower_cap_mg"]), float(chill.get("grams_base_mg_flower", 200)), factor.call(flower_item) if not flower_item.is_empty() else 1.0],
		["concentrate", float(k["conc_cap_mg"]), float(chill.get("grams_base_mg_concentrate", 80)), conc_f if conc_f < INF else 1.0]]
	for f: Array in forms:
		var mg := maxf(1.0, roundf(float(f[2]) * float(f[3])))
		if float(f[1]) / mg < need:
			report.add(F, "%s_cap" % f[0], "a full %s stack gives %.1f hits with the reference loadout, under min_hits_per_stack %d (Formula 3)" % [f[0], float(f[1]) / mg, int(need)])


func setup(session: Session, events: EventHub, gear: GearDB, fish: FishDB, strains: StrainCatalogue,
		pc: PlayerController, interaction: Interaction, day: DayNightSleep, save: SaveRegistry, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_gear = gear
	_fish = fish
	_strains = strains
	_k = knobs
	events.fish_landed.connect(_on_fish_landed)
	day.register_overnight_step(1, _overnight_spoil)
	pc.register_kayak_loadout(loadout)
	interaction.register_owner(&"cooler", _cooler_query, _cooler_use)
	interaction.register_owner(&"fridge", _fridge_query, _fridge_use)
	var def := SectionDef.new()
	def.name = &"inventory"
	def.to_plain = _to_plain
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 8192
	save.register_section(def)


func _new_game(p: int) -> void:
	var kit := _gear.starting_kit
	var cooler: Array = []
	for f: Dictionary in kit.get("cooler_food", []):
		cooler.append({"kind": "food", "id": String(f["food"]), "amount": int(f["count"])})
	var owned: Array = []
	for id: Variant in kit.get("owned", []):
		owned.append(String(id))
	_p[p] = {"equipped": (kit["equipped"] as Dictionary).duplicate(), "owned": owned, "stringer": [], "cooler": cooler,
		"dresser": {}, "fridge": {}, "beer": int(kit.get("fridge_beer", 0))}


# --- Queries ---------------------------------------------------------------------------

## The loadout for GearDB.resolve: the equipped Tackle Box items plus the best owned step of each
## ladder (Gear & Item Database: "the best one owned is used automatically").
func loadout(p: int) -> Array:
	var out: Array = []
	for slot: String in _p[p]["equipped"]:
		out.append(StringName(_p[p]["equipped"][slot]))
	for kind: StringName in GearDB.LADDERS:
		var best := best_of(p, kind)
		if best != &"":
			out.append(best)
	return out


## The highest ladder step of [param kind] the player owns, or &"".
func best_of(p: int, kind: StringName) -> StringName:
	var best := &""
	var step := -1
	for id: Variant in _p[p]["owned"]:
		var it := _gear.item(StringName(String(id)))
		if StringName(String(it.get("kind", ""))) == kind and int(it.get("step", 0)) > step:
			step = int(it.get("step", 0))
			best = StringName(String(id))
	return best


func stringer_slots(p: int) -> int:
	return int(_gear.item(best_of(p, &"stringer")).get("stringer_slots", 5))


func stash_slots(p: int) -> int:
	return int(_gear.item(best_of(p, &"cooler")).get("stash_slots", 4))


func has_smoking_item(p: int) -> bool:
	return _p[p]["equipped"].has("smoking_item")


func has_player(p: int) -> bool:
	return _p.has(p)


## Owned item ids, in purchase order.
func owned(p: int) -> Array:
	return _p[p]["owned"]


func owns(p: int, id: StringName) -> bool:
	return (_p[p]["owned"] as Array).has(String(id))


## The item in a Tackle Box slot, or &"".
func equipped(p: int, slot: StringName) -> StringName:
	return StringName(String(_p[p]["equipped"].get(String(slot), "")))


## Adds an item to the owned list (the shop's delivery). Gear never wears out or is lost.
func give_item(p: int, id: StringName) -> void:
	if owns(p, id):
		return
	(_p[p]["owned"] as Array).append(String(id))
	var kind := StringName(String(_gear.item(id).get("kind", "")))
	if GearDB.SLOTS.has(kind) and equipped(p, kind) == &"":
		_p[p]["equipped"][String(kind)] = String(id)
	_events.announce_stash_changed(p)


## Equips an owned item in its slot (Inventory & Storage rule 8). False when not owned.
func equip(p: int, id: StringName) -> bool:
	if not owns(p, id):
		return false
	var kind := String(_gear.item(id).get("kind", ""))
	if not GearDB.SLOTS.has(StringName(kind)):
		return false
	_p[p]["equipped"][kind] = String(id)
	_events.announce_stash_changed(p)
	return true


## Empties a slot; the rod slot is never empty.
func unequip(p: int, slot: StringName) -> bool:
	if slot == &"rod":
		return false
	_p[p]["equipped"].erase(String(slot))
	_events.announce_stash_changed(p)
	return true


func beer(p: int) -> int:
	return int(_p[p].get("beer", 0))


func add_beer(p: int, n: int) -> void:
	_p[p]["beer"] = beer(p) + n
	_events.announce_stash_changed(p)


## Takes one beer from the fridge; false when none.
func take_beer(p: int) -> bool:
	if beer(p) <= 0:
		return false
	_p[p]["beer"] = beer(p) - 1
	_events.announce_stash_changed(p)
	return true


## Adds food to the fridge (deliveries).
func add_food_home(p: int, food: StringName, n: int) -> void:
	var f: Dictionary = _p[p]["fridge"]
	f[String(food)] = int(f.get(String(food), 0)) + n
	_events.announce_stash_changed(p)


## Moves up to [param amount] of a kind from home into the Cooler (Stash; Formula 4): tops up this
## kind's stacks first, then opens new slots. Returns {moved, reason} ("" when something moved).
func move_to_cooler(p: int, kind: String, id: String, amount: int) -> Dictionary:
	var home: Dictionary = _p[p]["dresser"] if kind == "strain" else _p[p]["fridge"]
	var have := int(home.get(id, 0))
	if have <= 0:
		return {"moved": 0, "reason": "Nothing at home"}
	var cap := stack_cap(kind, id)
	var left := mini(amount, have)
	var moved := 0
	var cooler: Array = _p[p]["cooler"]
	for s: Dictionary in cooler:
		if left <= 0:
			break
		if s["kind"] == kind and s["id"] == id:
			var t := mini(left, cap - int(s["amount"]))
			if t > 0:
				s["amount"] = int(s["amount"]) + t
				left -= t
				moved += t
	while left > 0 and cooler.size() < stash_slots(p):
		var t2 := mini(left, cap)
		cooler.append({"kind": kind, "id": id, "amount": t2})
		left -= t2
		moved += t2
	if moved <= 0:
		return {"moved": 0, "reason": "No room in the Cooler"}
	home[id] = have - moved
	if int(home[id]) <= 0:
		home.erase(id)
	_events.announce_stash_changed(p)
	return {"moved": moved, "reason": ""}


## One full stack (Formula 3): flower_cap_mg for flower, conc_cap_mg for a concentrate kind
## ([param id] ending "@c"), food_cap for food.
func stack_cap(kind: String, id: String = "") -> int:
	if kind != "strain":
		return int(_k["food_cap"])
	return int(_k["conc_cap_mg"]) if StrainCatalogue.is_concentrate(StringName(id)) else int(_k["flower_cap_mg"])


## What the Cooler holds of a kind over all its stacks.
func cooler_amount(p: int, kind: String, id: String) -> int:
	var n := 0
	for s: Dictionary in _p[p]["cooler"]:
		if s["kind"] == kind and s["id"] == id:
			n += int(s["amount"])
	return n


## What home holds of a kind (the dresser for strains, the fridge for food).
func home_amount(p: int, kind: String, id: String) -> int:
	var home: Dictionary = _p[p]["dresser"] if kind == "strain" else _p[p]["fridge"]
	return int(home.get(id, 0))


## Takes one [param food] from [param source] ("fridge" or "cooler"); beer is fridge only.
## Returns the amount taken (0 or 1).
func take_food_from(p: int, food: StringName, source: String) -> int:
	if String(food) == "beer":
		return 1 if source == "fridge" and take_beer(p) else 0
	if source == "fridge":
		var f: Dictionary = _p[p]["fridge"]
		if int(f.get(String(food), 0)) <= 0:
			return 0
		f[String(food)] = int(f[String(food)]) - 1
		if int(f[String(food)]) <= 0:
			f.erase(String(food))
		_events.announce_stash_changed(p)
		return 1
	for s: Dictionary in _p[p]["cooler"]:
		if s["kind"] == "food" and s["id"] == String(food) and int(s["amount"]) > 0:
			s["amount"] = int(s["amount"]) - 1
			_compact(p)
			_events.announce_stash_changed(p)
			return 1
	return 0


## The blackout's loss (rule 12): the stringer and the Cooler are emptied, nothing else.
func blackout_clear(p: int) -> void:
	_p[p]["stringer"] = []
	_p[p]["cooler"] = []
	_events.announce_stash_changed(p)


## Moves up to [param amount] of a Cooler stack back home.
func move_home(p: int, kind: String, id: String, amount: int) -> Dictionary:
	# Formula 4, home side: moved = min(asked, held_at_source) over every stack of the kind (rule 6:
	# no remainder stranded). The last stack is drawn first, so full stacks stay whole.
	var cooler: Array = _p[p]["cooler"]
	var left := amount
	var moved := 0
	for i in range(cooler.size() - 1, -1, -1):
		var s: Dictionary = cooler[i]
		if left <= 0:
			break
		if s["kind"] == kind and s["id"] == id:
			var t := mini(left, int(s["amount"]))
			s["amount"] = int(s["amount"]) - t
			left -= t
			moved += t
	if moved <= 0:
		return {"moved": 0, "reason": "Not in the Cooler"}
	var home: Dictionary = _p[p]["dresser"] if kind == "strain" else _p[p]["fridge"]
	home[id] = int(home.get(id, 0)) + moved
	_compact(p)
	_events.announce_stash_changed(p)
	return {"moved": moved, "reason": ""}


## Removes one catch from the stringer by index and returns it (a per-catch drop).
func take_catch_at(p: int, index: int) -> Dictionary:
	var st: Array = _p[p]["stringer"]
	if index < 0 or index >= st.size():
		return {}
	var e: Dictionary = st[index]
	st.remove_at(index)
	_events.announce_stash_changed(p)
	return e


## Puts a catch back on the stringer (a take-back). False when the stringer is full.
func put_catch(p: int, entry: Dictionary) -> bool:
	var st: Array = _p[p]["stringer"]
	if st.size() >= stringer_slots(p):
		return false
	st.append(entry)
	_events.announce_stash_changed(p)
	return true


## Stringer entries: {catch: Dictionary, fresh: bool}.
func stringer(p: int) -> Array:
	return _p[p]["stringer"]


func cooler(p: int) -> Array:
	return _p[p]["cooler"]


## Strains in the Cooler with mg left, in slot order.
func cooler_strains(p: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for s: Dictionary in _p[p]["cooler"]:
		if s["kind"] == "strain" and int(s["amount"]) > 0:
			out.append(StringName(s["id"]))
	return out


func cooler_food_count(p: int) -> int:
	var n := 0
	for s: Dictionary in _p[p]["cooler"]:
		if s["kind"] == "food":
			n += int(s["amount"])
	return n


func dresser(p: int) -> Dictionary:
	return _p[p]["dresser"]


func fridge(p: int) -> Dictionary:
	return _p[p]["fridge"]


# --- Commands --------------------------------------------------------------------------

func _on_fish_landed(p: int, result: CatchResult) -> void:
	if result.is_lost_legend:
		return   # photographed and released
	var st: Array = _p[p]["stringer"]
	var entry := {"catch": result.to_dict(), "fresh": true}
	if st.size() >= stringer_slots(p):
		var lo := bump_index(st, entry)
		if lo < 0:
			_events.announce_catch_let_go(p, result, &"stringer_full")
			return
		var gone: Dictionary = st[lo]
		st[lo] = entry   # the new catch takes the bumped catch's slot (rule 3)
		_events.announce_catch_let_go(p, CatchResult.from_dict(gone["catch"]), &"bumped")
		_events.announce_catch_kept(p, result)
		_events.announce_stash_changed(p)
		return
	st.append(entry)
	_events.announce_catch_kept(p, result)


## Takes up to [param mg] of [param strain] from the Cooler; returns the mg taken.
func take_mg(p: int, strain: StringName, mg: int) -> int:
	for s: Dictionary in _p[p]["cooler"]:
		if s["kind"] == "strain" and StringName(s["id"]) == strain and int(s["amount"]) > 0:
			var t := mini(mg, int(s["amount"]))
			s["amount"] = int(s["amount"]) - t
			_compact(p)
			_events.announce_stash_changed(p)
			return t
	return 0


## Multiplayer rule 19: a friend's gift straight into the Cooler. All or nothing: returns false
## (nothing moves) when the Cooler has no room for all of it.
func gift_to_cooler(p: int, kind: String, id: String, amount: int) -> bool:
	var cap := stack_cap(kind, id)
	var cooler: Array = _p[p]["cooler"]
	var room := 0
	for s: Dictionary in cooler:
		if s["kind"] == kind and s["id"] == id:
			room += cap - int(s["amount"])
	room += (stash_slots(p) - cooler.size()) * cap
	if amount <= 0 or room < amount:
		return false
	var left := amount
	for s: Dictionary in cooler:
		if left > 0 and s["kind"] == kind and s["id"] == id:
			var t := mini(left, cap - int(s["amount"]))
			s["amount"] = int(s["amount"]) + t
			left -= t
	while left > 0:
		var t2 := mini(left, cap)
		cooler.append({"kind": kind, "id": id, "amount": t2})
		left -= t2
	_events.announce_stash_changed(p)
	return true


## Multiplayer rule 19: takes up to [param amount] of a Cooler kind for a Give; returns what was taken.
func take_from_cooler(p: int, kind: String, id: String, amount: int) -> int:
	var taken := 0
	for s: Dictionary in _p[p]["cooler"]:
		if taken < amount and s["kind"] == kind and s["id"] == id:
			var t := mini(amount - taken, int(s["amount"]))
			s["amount"] = int(s["amount"]) - t
			taken += t
	if taken > 0:
		_compact(p)
		_events.announce_stash_changed(p)
	return taken


## Takes the first food in the Cooler's slot order; returns its id or &"".
func take_food(p: int) -> StringName:
	for s: Dictionary in _p[p]["cooler"]:
		if s["kind"] == "food" and int(s["amount"]) > 0:
			s["amount"] = int(s["amount"]) - 1
			var id := StringName(s["id"])
			_compact(p)
			_events.announce_stash_changed(p)
			return id
	return &""


func _compact(p: int) -> void:
	var keep: Array = []
	for s: Dictionary in _p[p]["cooler"]:
		if int(s["amount"]) > 0:
			keep.append(s)
	_p[p]["cooler"] = keep


## Removes and returns every stringer entry (for the Drop Box and Quick Sell).
func take_all_catches(p: int) -> Array:
	var out: Array = _p[p]["stringer"]
	_p[p]["stringer"] = []
	_events.announce_stash_changed(p)
	return out


func add_weed_home(p: int, strain: StringName, mg: int) -> void:
	var d: Dictionary = _p[p]["dresser"]
	d[String(strain)] = int(d.get(String(strain), 0)) + mg
	_events.announce_stash_changed(p)


## Hunger's morning top-up: the fridge holds at least [param n] of [param food].
func top_up_home(p: int, food: StringName, n: int) -> void:
	var f: Dictionary = _p[p]["fridge"]
	f[String(food)] = maxi(int(f.get(String(food), 0)), n)


## Moves weed from the dresser and food from the fridge into the Cooler, within its caps and slots.
func pack_cooler(p: int) -> String:
	var moved := 0
	var cooler: Array = _p[p]["cooler"]
	var d: Dictionary = _p[p]["dresser"]
	for key: String in d.keys():
		var slot := _slot_for(cooler, "strain", key, p)
		if slot.is_empty():
			continue
		var room := stack_cap("strain", key) - int(slot["amount"])
		var t := mini(room, int(d[key]))
		slot["amount"] = int(slot["amount"]) + t
		d[key] = int(d[key]) - t
		moved += t
		if int(d[key]) <= 0:
			d.erase(key)
	var f: Dictionary = _p[p]["fridge"]
	var foods := 0
	for key: String in f.keys():
		var slot2 := _slot_for(cooler, "food", key, p)
		if slot2.is_empty():
			continue
		var room2 := int(_k["food_cap"]) - int(slot2["amount"])
		var t2 := mini(room2, int(f[key]))
		slot2["amount"] = int(slot2["amount"]) + t2
		f[key] = int(f[key]) - t2
		foods += t2
		if int(f[key]) <= 0:
			f.erase(key)
	_compact(p)
	_events.announce_stash_changed(p)
	if moved == 0 and foods == 0:
		return "Nothing to pack (or the Cooler is full)."
	return "Packed %.1f g of weed and %d snacks." % [moved / 1000.0, foods]


func _slot_for(cooler: Array, kind: String, id: String, p: int) -> Dictionary:
	for s: Dictionary in cooler:
		if s["kind"] == kind and s["id"] == id:
			return s
	if cooler.size() >= stash_slots(p):
		return {}
	var n := {"kind": kind, "id": id, "amount": 0}
	cooler.append(n)
	return n


## Takes one food from the fridge (eating at the shack).
func take_fridge_food(p: int) -> StringName:
	var f: Dictionary = _p[p]["fridge"]
	for id: StringName in _gear.foods():
		if int(f.get(String(id), 0)) > 0:
			f[String(id)] = int(f[String(id)]) - 1
			if int(f[String(id)]) <= 0:
				f.erase(String(id))
			return id
	return &""


# --- Overnight and interactables -------------------------------------------------------

## Overnight step 1: fish still on the stringer spoil (Quick Sell price only).
func _overnight_spoil() -> void:
	for p: int in _p:
		for e: Dictionary in _p[p]["stringer"]:
			e["fresh"] = false


func _cooler_query(_p_id: int, _id: StringName) -> Dictionary:
	return {"usable": true, "verb": "Pack ", "label": "Cooler"}


func _cooler_use(p: int, _id: StringName) -> void:
	_events.announce_message_posted(p, pack_cooler(p))


var _fridge_eat: Callable


## Hunger registers how eating from the fridge works (Hunger is built later).
func register_fridge_eat(eat: Callable) -> void:
	_fridge_eat = eat


func _fridge_query(_p_id: int, _id: StringName) -> Dictionary:
	return {"usable": true, "verb": "Eat from ", "label": "Fridge"}


func _fridge_use(p: int, _id: StringName) -> void:
	if _fridge_eat.is_valid():
		_fridge_eat.call(p)


# --- Save section ----------------------------------------------------------------------

func _to_plain(p: int) -> Dictionary:
	return (_p[p] as Dictionary).duplicate(true)


func _from_plain(p: int, d: Dictionary) -> Error:
	_new_game(p)
	for key: String in ["equipped", "owned", "stringer", "cooler", "dresser", "fridge"]:
		if d.has(key):
			_p[p][key] = d[key].duplicate(true)
	_p[p]["beer"] = int(d.get("beer", 0))
	# Older saves kept the ladders in "equipped" and had no "owned" list.
	for ladder: String in ["cooler", "stringer", "kayak"]:
		if _p[p]["equipped"].has(ladder):
			var id := String(_p[p]["equipped"][ladder])
			_p[p]["equipped"].erase(ladder)
			if not (_p[p]["owned"] as Array).has(id):
				(_p[p]["owned"] as Array).append(id)
	for slot: String in _p[p]["equipped"]:
		var iid := String(_p[p]["equipped"][slot])
		if not (_p[p]["owned"] as Array).has(iid):
			(_p[p]["owned"] as Array).append(iid)
	return OK
