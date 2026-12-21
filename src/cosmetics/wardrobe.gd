class_name Wardrobe
extends RefCounted
## One player's wardrobe (design/gdd/cosmetics.md rules 3, 7, 8, 10, 12; Edge Cases). Pure state:
## earned keys with seen marks, the five slot choices, the shack's decor spots and each mount's
## trophy weight. Lives outside the save slots (rule 8); Cosmetics reads and writes its file.

## Rule 2: the worn and skin slots.
const SLOTS: Array[StringName] = [&"hat", &"jacket", &"kayak", &"rod", &"smoke"]
## Stock (rule 3): the empty choice of every slot and spot.
const STOCK := ""

var keys: Dictionary = {}        # key -> {seen: bool}
var choices: Dictionary = {}     # slot -> key ("" = Stock)
var mounts: Array = []           # mount spot -> key ("" = Stock)
var photos: Array = []           # photo spot -> key
var set_piece: String = STOCK
var weights: Dictionary = {}     # entry id -> heaviest trophy lb (rule 8)


## A New wardrobe (States table): every slot and spot on Stock.
func _init(mount_spots: int = 6, photo_spots: int = 4) -> void:
	for s in SLOTS:
		choices[s] = STOCK
	mounts.resize(mount_spots)
	mounts.fill(STOCK)
	photos.resize(photo_spots)
	photos.fill(STOCK)


func has(key: String) -> bool:
	return keys.has(key)


func is_seen(key: String) -> bool:
	return bool(keys.get(key, {}).get("seen", true))


func mark_seen(key: String) -> void:
	if keys.has(key):
		keys[key]["seen"] = true


## Rule 7: earned once, kept forever. Returns true only the first time (the caller raises
## cosmetic_earned then). A mount stores its trophy weight (rule 8). [param seen] is true for a
## back-fill (rule 10: added seen, no banner). A new mount, photo or set piece fills the first
## empty spot of its kind (Edge Cases, "the wall fills itself").
func earn(key: String, weight_lb: float = 0.0, seen: bool = false) -> bool:
	if key.begins_with("mount:"):
		raise_weight(key.substr(6), weight_lb)
	if keys.has(key):
		return false
	keys[key] = {"seen": seen}
	_auto_place(key)
	return true


## Rule 8: a mount's stored weight rises with a heavier trophy and never falls.
func raise_weight(entry: String, weight_lb: float) -> void:
	if weight_lb > float(weights.get(entry, 0.0)):
		weights[entry] = weight_lb


func weight(entry: String) -> float:
	return float(weights.get(entry, 0.0))


func _auto_place(key: String) -> void:
	if key.begins_with("mount:"):
		var i := mounts.find(STOCK)
		if i >= 0:
			mounts[i] = key
	elif key.begins_with("photo:"):
		var j := photos.find(STOCK)
		if j >= 0:
			photos[j] = key
	elif key.begins_with("legends:") and set_piece == STOCK:
		set_piece = key


## Rule 11: picks [param key] (an earned one, or Stock) for a worn or skin slot.
func choose(slot: StringName, key: String) -> bool:
	if not slot in SLOTS or (key != STOCK and not keys.has(key)):
		return false
	choices[slot] = key
	return true


## Rule 12 / AC-21b: puts [param key] in spot [param index] of [param kind] ("mount", "photo",
## "set_piece"). A mount or photo already shown elsewhere moves, leaving its old spot on Stock.
func place(kind: String, index: int, key: String) -> bool:
	if key != STOCK and not keys.has(key):
		return false
	if kind == "set_piece":
		set_piece = key
		return true
	var spots: Array = mounts if kind == "mount" else photos
	if index < 0 or index >= spots.size():
		return false
	if key != STOCK:
		var old := spots.find(key)
		if old >= 0:
			spots[old] = STOCK
	spots[index] = key
	return true


## Rule 10's ordering for a back-fill that adds several mounts: rarest first, then by id.
## [param items] is [{key, rarity_index, weight}]. Each is earned seen; empty spots fill in order.
func backfill(items: Array) -> void:
	var sorted := items.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("rarity_index", 0)) != int(b.get("rarity_index", 0)):
			return int(a.get("rarity_index", 0)) > int(b.get("rarity_index", 0))
		return String(a["key"]) < String(b["key"]))
	for it: Dictionary in sorted:
		earn(String(it["key"]), float(it.get("weight", 0.0)), true)


## Edge Cases (retire): the slot's choice as the game shows it: Stock when the chosen key is not
## in the loaded data ([param known] key -> true).
func shown(slot: StringName, known: Dictionary) -> String:
	var k := String(choices.get(slot, STOCK))
	return k if known.has(k) else STOCK


func to_plain() -> Dictionary:
	return {"format": 1, "keys": keys.duplicate(true), "choices": choices.duplicate(), "mounts": mounts.duplicate(),
		"photos": photos.duplicate(), "set_piece": set_piece, "weights": weights.duplicate()}


## Reads a stored wardrobe; false when [param d] is not one (the caller keeps the file aside).
func from_plain(d: Dictionary) -> bool:
	if int(d.get("format", 0)) != 1 or not d.get("keys") is Dictionary:
		return false
	keys = (d["keys"] as Dictionary).duplicate(true)
	for s in SLOTS:
		choices[s] = String((d.get("choices", {}) as Dictionary).get(String(s), STOCK))
	var m: Array = d.get("mounts", [])
	for i in mounts.size():
		mounts[i] = String(m[i]) if i < m.size() else STOCK
	var ph: Array = d.get("photos", [])
	for i in photos.size():
		photos[i] = String(ph[i]) if i < ph.size() else STOCK
	set_piece = String(d.get("set_piece", STOCK))
	weights = {}
	for e: Variant in (d.get("weights", {}) as Dictionary):
		weights[String(e)] = float(d["weights"][e])
	return true
