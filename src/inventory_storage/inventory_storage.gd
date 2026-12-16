class_name InventoryStorage
extends Node
## Inventory & Storage (Core). Per player: the stringer, the Cooler, the equipped loadout, and the
## shack's dresser (weed) and fridge (food). Keeps landed catches (catch_kept / catch_let_go),
## spoils the stringer at overnight step 1, and saves a player section (ADR-0008, 8 KB).
## Pre-alpha: the Stash is one "pack the cooler" action; no Smoke & Tackle equip screen yet.

var _session: Session
var _events: EventHub
var _gear: GearDB
var _fish: FishDB
var _strains: StrainCatalogue
var _k: Dictionary
var _p: Dictionary = {}   # player -> record


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("flower_cap_mg", 500, 50000).knob("food_cap", 1, 20)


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
	_p[p] = {"equipped": (kit["equipped"] as Dictionary).duplicate(), "stringer": [], "cooler": cooler, "dresser": {}, "fridge": {}}


# --- Queries ---------------------------------------------------------------------------

## Equipped item ids, for GearDB.resolve.
func loadout(p: int) -> Array:
	var out: Array = []
	for slot: String in _p[p]["equipped"]:
		out.append(StringName(_p[p]["equipped"][slot]))
	return out


func stringer_slots(p: int) -> int:
	return int(_gear.item(StringName(_p[p]["equipped"]["stringer"])).get("stringer_slots", 5))


func stash_slots(p: int) -> int:
	return int(_gear.item(StringName(_p[p]["equipped"]["cooler"])).get("stash_slots", 4))


func has_smoking_item(p: int) -> bool:
	return _p[p]["equipped"].has("smoking_item")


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
	if st.size() >= stringer_slots(p):
		_events.announce_catch_let_go(p, result, &"stringer_full")
		return
	st.append({"catch": result.to_dict(), "fresh": true})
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
		var room := int(_k["flower_cap_mg"]) - int(slot["amount"])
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
	for key: String in ["equipped", "stringer", "cooler", "dresser", "fridge"]:
		if d.has(key):
			_p[p][key] = d[key].duplicate(true)
	return OK
