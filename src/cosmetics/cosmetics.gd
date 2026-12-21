class_name Cosmetics
extends Node
## Cosmetics (design/gdd/cosmetics.md). Earns looks from the Fishing Log's milestones for this
## machine's player, keeps them in a Wardrobe outside the save slots (rule 8), offers the dresser's
## Wardrobe tab (rule 11), and shows them: the held rod and smoking item and the kayak hull in first
## person, friends' looks in co-op, and the host's decor on the shack walls (rules 12-13).
## A cosmetic changes how something looks and nothing else (rule 1): no gameplay system reads this.

## Rule 5: a regional set is these six slots, one piece each.
const SET_SLOTS: Array[String] = ["rod", "hat", "smoke", "jacket", "kayak", "set_piece"]
const SLOT_NAMES := {&"hat": "Hat", &"jacket": "Jacket", &"kayak": "Kayak skin", &"rod": "Rod skin", &"smoke": "Smoke skin"}

## Emitted when the decor changes (NetSession sends the host's to guests, rule 13).
signal decor_changed

var _session: Session
var _events: EventHub
var _fish: FishDB
var _log: FishingLogUnc
var _k: Dictionary
var _pieces: Dictionary = {}     # set-piece key -> {key, slot, name, colour, accent, area}
var _w: Wardrobe
var _path: String = ""
var _flow: SceneFlow
var _pc: PlayerController
var _chill: ChillMeterSmoking
var _inv: InventoryStorage
var _menus: HomeDockMenus
var _is_guest: Callable = func() -> bool: return false
var _host_name: Callable = func() -> String: return "the host"
var _host_decor: Dictionary = {}   # on a guest: the host's decor and mount weights (rule 12)
var _decor_root: Node3D
var _decor_level: AreaRoot
var _view: Dictionary = {}       # rod, smoke meshes under the camera
## The warning logged when an unreadable wardrobe was kept aside (Edge Cases), for tests.
var last_warning: String = ""


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("mount_spots", 1, 12).knob("photo_spots", 1, 8)


## Rule 5 / AC-4: each area's set has the six slots once each, its pond keys name ponds of that
## area, and its area and legends keys name the area. Refuses (report) naming the area.
static func check_sets(sets: Dictionary, ponds_of_area: Callable, report: DataReport) -> bool:
	var ok := true
	for area: String in sets:
		var pieces: Array = sets[area]
		var slots := {}
		var why := ""
		var ponds: Array = ponds_of_area.call(StringName(area))
		for pc: Dictionary in pieces:
			var slot := String(pc.get("slot", ""))
			var key := String(pc.get("key", ""))
			if not slot in SET_SLOTS:
				why = "unknown slot %s" % slot
			elif slots.has(slot):
				why = "slot %s used twice" % slot
			slots[slot] = true
			if key.begins_with("pond:") and not ponds.has(StringName(key.substr(5))):
				why = "%s is not a pond of this area" % key.substr(5)
			elif (key.begins_with("area:") or key.begins_with("legends:")) and key.get_slice(":", 1) != area:
				why = "%s names another area" % key
		if why.is_empty() and slots.size() != SET_SLOTS.size():
			why = "missing slot(s): %s" % ", ".join(SET_SLOTS.filter(func(s: String) -> bool: return not slots.has(s)))
		if not why.is_empty():
			report.add("res://data/content/cosmetics.json", "sets.%s" % area, why)
			ok = false
	return ok


## Formula 1: every reward the loaded data can give, and how many are set pieces.
static func catalogue_size(areas: int, ponds_per_area: int, trophy_entries_per_pond: int) -> Dictionary:
	var sets := areas * SET_SLOTS.size()
	return {"total": sets + areas * ponds_per_area * trophy_entries_per_pond + areas * ponds_per_area, "set_pieces": sets}


func setup(session: Session, events: EventHub, fish: FishDB, log: FishingLogUnc, data: Dictionary,
		knobs: Dictionary, report: DataReport) -> void:
	_session = session
	_events = events
	_fish = fish
	_log = log
	_k = knobs
	var sets: Dictionary = data.get("sets", {})
	if not check_sets(sets, fish.ponds_of_area, report):
		return
	for area: String in sets:
		for pc: Dictionary in sets[area]:
			var d := pc.duplicate()
			d["area"] = area
			_pieces[String(pc["key"])] = d
	_w = Wardrobe.new(int(knobs["mount_spots"]), int(knobs["photo_spots"]))
	events.pond_completed.connect(func(p: int, pond: StringName) -> void: _earn(p, "pond:" + String(pond)))
	events.area_completed.connect(func(p: int, area: StringName) -> void: _earn(p, "area:" + String(area)))
	events.trophy_landed.connect(_on_trophy)
	events.entry_logged.connect(_on_entry_logged)
	events.load_finished.connect(func(_kind: StringName, _ok: bool) -> void: _draw_decor())


## The modules the looks are drawn with, and the dresser's Wardrobe tab.
func bind(flow: SceneFlow, pc: PlayerController, chill: ChillMeterSmoking, inv: InventoryStorage,
		menus: HomeDockMenus, hud: HudCatchBanner) -> void:
	_flow = flow
	_pc = pc
	_chill = chill
	_inv = inv
	_menus = menus
	menus.set_wardrobe(wardrobe_page)
	hud.set_look_names(name_of)


## Co-op (rule 12): guests see the host's decor and may not change it.
func set_coop(is_guest: Callable, host_name: Callable) -> void:
	_is_guest = is_guest
	_host_name = host_name


func wardrobe() -> Wardrobe:
	return _w


# --- The wardrobe file (rule 8; Edge Cases) -------------------------------------------------------

## Loads the wardrobe of [param account] from [param dir] (beside the settings file, outside every
## save slot). Missing: New. Unreadable: kept aside as .bad with one warning, then New.
func load_wardrobe(dir: String, account: String) -> void:
	_path = "%s/wardrobe_%s.json" % [dir, account]
	_w = Wardrobe.new(int(_k["mount_spots"]), int(_k["photo_spots"]))
	if not FileAccess.file_exists(_path):
		return
	var text := FileAccess.get_file_as_string(_path)
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary or not _w.from_plain(parsed):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(_path), ProjectSettings.globalize_path(_path + ".bad"))
		last_warning = "Cosmetics: wardrobe at %s was unreadable; kept as .bad, starting New" % _path
		push_warning(last_warning)
		_w = Wardrobe.new(int(_k["mount_spots"]), int(_k["photo_spots"]))
	_apply_skins()


func _write() -> void:
	if _path.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_path.get_base_dir()))
	var tmp := _path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_w.to_plain()))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(_path))


# --- Earning (rules 4, 7-10, 14) ------------------------------------------------------------------

func _earn(p: int, key: String, weight_lb: float = 0.0) -> void:
	if p != _session.local_player() or _w == null:
		return
	if not (key.begins_with("mount:") or key.begins_with("photo:") or _pieces.has(key)):
		return
	if _w.earn(key, weight_lb):
		_write()
		_events.announce_cosmetic_earned(p, StringName(key))
		_draw_decor()
		decor_changed.emit()
	elif key.begins_with("mount:"):
		_write()


func _on_trophy(p: int, entry: StringName, weight_lb: float) -> void:
	_earn(p, "mount:" + String(entry), weight_lb)


func _on_entry_logged(p: int, entry: StringName, _w_lb: float, _t: bool) -> void:
	var e := _fish.entry(entry)
	if String(e.get("rarity", "")) != "lost_legend":
		return
	_earn(p, "photo:" + String(entry))
	var area := StringName(_fish.area_of_pond(StringName(String(e["pond"]))))
	if _all_legends_logged(p, area):
		_earn(p, "legends:" + String(area))


func _all_legends_logged(p: int, area: StringName) -> bool:
	var any := false
	for pond: StringName in _fish.ponds_of_area(area):
		for id: StringName in _fish.entries_of(pond, 5):
			any = true
			if _log.row(p, id).is_empty():
				return false
	return any


## Rule 10: every key the local player's own record already meets, added seen with no banner.
## Mounts take the record's best_lb, never lowering a heavier stored weight.
func backfill(p: int) -> void:
	if _w == null:
		return
	var items: Array = []
	for key: String in _pieces:
		if key.begins_with("legends:"):
			if _all_legends_logged(p, StringName(key.substr(8))):
				items.append({"key": key})
		elif _log.has_reached(p, key):
			items.append({"key": key})
	for area: String in _fish_areas():
		for pond: StringName in _fish.ponds_of_area(StringName(area)):
			for ri in 6:
				for id: StringName in _fish.entries_of(pond, ri):
					var row := _log.row(p, id)
					if row.is_empty():
						continue
					if ri == 5:
						items.append({"key": "photo:" + String(id)})
					elif int(row.get("trophies", 0)) > 0:
						items.append({"key": "mount:" + String(id), "rarity_index": ri, "weight": float(row.get("best_lb", 0.0))})
	var before := _w.keys.size()
	var weights := _w.weights.duplicate()
	_w.backfill(items)
	if _w.keys.size() != before or _w.weights != weights:
		_write()
		_draw_decor()
		decor_changed.emit()
	_apply_skins()


func _fish_areas() -> Array:
	var out := {}
	for key: String in _pieces:
		out[String(_pieces[key]["area"])] = true
	return out.keys()


# --- Names and lists -------------------------------------------------------------------------------

## A reward's display name: a set piece's own name, "[fish] mount" or "[fish] photo".
func name_of(key: String) -> String:
	if _pieces.has(key):
		return String(_pieces[key]["name"])
	if key.begins_with("mount:"):
		return "%s mount" % _fish.display_name(StringName(key.substr(6)))
	if key.begins_with("photo:"):
		return "%s photo" % _fish.display_name(StringName(key.substr(6)))
	return "Stock"


func _slot_keys(slot: String) -> Array:
	var out: Array = [Wardrobe.STOCK]
	var ks: Array = _w.keys.keys()
	ks.sort()
	for key: String in ks:
		if _pieces.has(key) and String(_pieces[key]["slot"]) == slot:
			out.append(key)
	return out


func _decor_keys(prefix: String) -> Array:
	var out: Array = [Wardrobe.STOCK]
	var ks: Array = _w.keys.keys()
	ks.sort()
	for key: String in ks:
		if key.begins_with(prefix):
			out.append(key)
	return out


## The colour a slot shows (Stock: null). Unknown or retired keys show Stock (Edge Cases).
func colour_of(slot: StringName) -> Variant:
	var key := _w.shown(slot, _pieces) if _w != null else ""
	return Color(String(_pieces[key]["colour"])) if _pieces.has(key) else null


## The five look ids sent to friends (rule 13): slot -> key.
func look_ids() -> Dictionary:
	var out := {}
	for s in Wardrobe.SLOTS:
		out[String(s)] = _w.shown(s, _pieces) if _w != null else ""
	return out


## A friend's look (rule 13): slot -> colour, Stock (absent) for an id this game's data does not
## know, with one warning (AC-20).
func friend_colours(ids: Dictionary) -> Dictionary:
	var out := {}
	for s: Variant in ids:
		var key := String(ids[s])
		if key.is_empty():
			continue
		if _pieces.has(key):
			out[String(s)] = Color(String(_pieces[key]["colour"]))
		else:
			push_warning("Cosmetics: a friend sent an unknown look %s; showing Stock" % key)
	return out


# --- The Wardrobe tab (rule 11; UI Requirements) ---------------------------------------------------

func wardrobe_page(_p: int) -> Dictionary:
	var opts: Array = []
	var unseen: Array = []
	opts.append({"label": "— Worn —", "enabled": false, "action": func() -> void: pass})
	for s: StringName in [&"hat", &"jacket"]:
		opts.append(_slot_row(s, unseen))
	opts.append({"label": "— Skins —", "enabled": false, "action": func() -> void: pass})
	for s: StringName in [&"kayak", &"rod", &"smoke"]:
		opts.append(_slot_row(s, unseen))
	opts.append({"label": "— Decor —", "enabled": false, "action": func() -> void: pass})
	var guest := bool(_is_guest.call())
	opts.append(_spot_row("set_piece", 0, "Set piece", _w.set_piece, _decor_keys("legends:"), guest, unseen))
	for i in _w.mounts.size():
		opts.append(_spot_row("mount", i, "Mount %d" % (i + 1), String(_w.mounts[i]), _decor_keys("mount:"), guest, unseen))
	for i in _w.photos.size():
		opts.append(_spot_row("photo", i, "Photo %d" % (i + 1), String(_w.photos[i]), _decor_keys("photo:"), guest, unseen))
	var body := "◀ ▶ to change. A look changes nothing but the look."
	if guest:
		body += "\nDecor: It's %s's shack." % String(_host_name.call())
	var locked: PackedStringArray = []
	var area := StringName(_fish.area_of_pond(_flow.current_area().pond_id)) if _flow != null and _flow.current_area() != null else &"north_east"
	for key: String in _pieces:
		if _pieces[key]["area"] != String(area) or _w.has(key):
			continue
		if key.begins_with("legends:") and not _log.has_reached(_session.local_player(), "area:" + String(area)):
			locked.append("???")
		else:
			locked.append("%s — %s" % [_pieces[key]["name"], _hint(key)])
	if not locked.is_empty():
		body += "\nLocked: " + "  ·  ".join(locked)
	for key: String in unseen:
		_w.mark_seen(key)   # NEW until viewed once (rule 14)
	if not unseen.is_empty():
		_write()
	return {"title": "Wardrobe", "body": body, "options": opts}


func _hint(key: String) -> String:
	if key.begins_with("pond:"):
		return "Finish %s" % _fish.pond_name(StringName(key.substr(5)))
	if key.begins_with("area:"):
		return "Log the whole area"
	return "Photograph the area's four Lost Legends"


func _label(key: String, unseen: Array) -> String:
	if key.is_empty():
		return "Stock"
	if not _w.is_seen(key):
		unseen.append(key)
		return name_of(key) + "  NEW"
	return name_of(key) + (("  (%.2f lb)" % _w.weight(key.substr(6))) if key.begins_with("mount:") else "")


func _slot_row(slot: StringName, unseen: Array) -> Dictionary:
	var keys := _slot_keys(String(slot))
	var cur := String(_w.choices[slot])
	var i := maxi(0, keys.find(cur))
	for k: String in keys:
		if not k.is_empty() and not _w.is_seen(k) and k != cur:
			unseen.append(k)
	var step := func(d: int) -> void:
		_w.choose(slot, String(keys[(i + d + keys.size()) % keys.size()]))
		_write()
		_apply_skins()
		if _menus != null:
			_menus.refresh()
	return {"label": "%s: %s%s" % [SLOT_NAMES[slot], _label(cur, unseen), "   ◀▶" if keys.size() > 1 else ""],
		"action": step.bind(1), "left": step.bind(-1), "right": step.bind(1)}


func _spot_row(kind: String, index: int, title: String, cur: String, keys: Array, guest: bool, unseen: Array) -> Dictionary:
	var i := maxi(0, keys.find(cur))
	for k: String in keys:
		if not k.is_empty() and not _w.is_seen(k) and k != cur:
			unseen.append(k)
	var step := func(d: int) -> void:
		_w.place(kind, index, String(keys[(i + d + keys.size()) % keys.size()]))
		_write()
		_draw_decor()
		decor_changed.emit()
		if _menus != null:
			_menus.refresh()
	var row := {"label": "%s: %s" % [title, _label(cur, unseen)], "action": step.bind(1), "left": step.bind(-1), "right": step.bind(1)}
	if guest or keys.size() <= 1:
		row["enabled"] = not guest and keys.size() > 1
	return row


# --- Showing (rule 13) -------------------------------------------------------------------------------

func tick(_delta: float) -> void:
	if _pc == null:
		return
	var p := _session.local_player()
	var cam := _pc.camera(p)
	if cam == null:
		return
	if _view.is_empty() or not is_instance_valid(_view["rod"]):
		_build_view(cam)
	(_view["rod"] as Node3D).visible = _pc.in_kayak(p)
	(_view["smoke"] as Node3D).visible = _chill.hold_fraction(p) > 0.0
	if _decor_level != _flow.current_area():
		_draw_decor()


func _build_view(cam: Camera3D) -> void:
	var rod := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(0.025, 0.025, 1.3)
	rod.mesh = rm
	rod.position = Vector3(0.32, -0.28, -0.75)
	rod.rotation_degrees = Vector3(28, -8, 0)
	cam.add_child(rod)
	var smoke := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.06, 0.06, 0.22)
	smoke.mesh = sm
	smoke.position = Vector3(-0.12, -0.2, -0.45)
	smoke.rotation_degrees = Vector3(10, 20, 0)
	cam.add_child(smoke)
	_view = {"rod": rod, "smoke": smoke}
	_apply_skins()


## Recolours the held rod, the smoking item and the kayak hull from the chosen skins (a colour
## swap, never the mesh: rule 2). The Heady Bong keeps its glow under any skin (Edge Cases).
func _apply_skins() -> void:
	if _pc == null or _view.is_empty() or not is_instance_valid(_view["rod"]):
		return
	var p := _session.local_player()
	var rod_c: Variant = colour_of(&"rod")
	(_view["rod"] as MeshInstance3D).material_override = _mat(rod_c if rod_c != null else Color("#8a7a5a"))
	var smoke_c: Variant = colour_of(&"smoke")
	var sm := _mat(smoke_c if smoke_c != null else Color("#e8e0d0"))
	if _inv != null and _inv.equipped(p, &"smoking_item") == &"heady_bong":
		sm.emission_enabled = true
		sm.emission = Color("#7affd8")
		sm.emission_energy_multiplier = 1.4
	(_view["smoke"] as MeshInstance3D).material_override = sm
	var hull := _pc.hull(p)
	var hull_c: Variant = colour_of(&"kayak")
	if hull != null:
		if not hull.has_meta(&"stock_mat"):
			hull.set_meta(&"stock_mat", hull.material_override)
		hull.material_override = _mat(hull_c) if hull_c != null else hull.get_meta(&"stock_mat")


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m


## Rule 12: the host's decor (the guest receives it from NetSession).
func decor_plain() -> Dictionary:
	return {"mounts": _w.mounts.duplicate(), "photos": _w.photos.duplicate(), "set_piece": _w.set_piece, "weights": _w.weights.duplicate()}


func set_host_decor(d: Dictionary) -> void:
	_host_decor = d
	_draw_decor()


func _draw_decor() -> void:
	if _flow == null or _w == null:
		return
	var lvl := _flow.current_area()
	_decor_level = lvl
	if is_instance_valid(_decor_root):
		if _decor_root.get_parent() != null:
			_decor_root.get_parent().remove_child(_decor_root)
		_decor_root.queue_free()
	_decor_root = null
	if lvl == null or lvl.decor_spots.is_empty():
		return
	var d := _host_decor if bool(_is_guest.call()) and not _host_decor.is_empty() else decor_plain()
	_decor_root = Node3D.new()
	_decor_root.name = "Decor"
	lvl.add_child(_decor_root)
	var spots: Dictionary = lvl.decor_spots
	var weights: Dictionary = d.get("weights", {})
	var ms: Array = d.get("mounts", [])
	for i in mini(ms.size(), (spots["mount"] as Array).size()):
		var key := String(ms[i])
		if key.begins_with("mount:"):
			var e := StringName(key.substr(6))
			var lb := float(weights.get(String(e), 0.0))
			_plaque(spots["mount"][i], Vector3(0.7, 0.45, 0.05), Color("#6a4a2a"),
				"%s\n%s · %.2f lb" % [_fish.display_name(e), _fish.pond_name(StringName(String(_fish.entry(e).get("pond", "")))), lb], Color("#c8d8e0"))
	var ps: Array = d.get("photos", [])
	for i in mini(ps.size(), (spots["photo"] as Array).size()):
		var key2 := String(ps[i])
		if key2.begins_with("photo:"):
			_plaque(spots["photo"][i], Vector3(0.6, 0.45, 0.04), Color("#2a2a2a"), _fish.display_name(StringName(key2.substr(6))), Color("#ff6aa8"))
	var sp := String(d.get("set_piece", ""))
	if _pieces.has(sp):
		var t: Transform3D = spots["set_piece"][0]
		var m := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.15
		cyl.bottom_radius = 0.25
		cyl.height = 1.1
		m.mesh = cyl
		m.material_override = _mat(Color(String(_pieces[sp]["colour"])))
		_decor_root.add_child(m)
		m.global_transform = Transform3D(Basis.IDENTITY, t.origin + Vector3(0, 0.55, 0))
		var cap := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.16
		sph.height = 0.32
		cap.mesh = sph
		cap.material_override = _mat(Color(String(_pieces[sp]["accent"])))
		_decor_root.add_child(cap)
		cap.global_transform = Transform3D(Basis.IDENTITY, t.origin + Vector3(0, 1.2, 0))


func _plaque(t: Transform3D, size: Vector3, board: Color, text: String, fish_c: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = _mat(board)
	_decor_root.add_child(m)
	m.global_transform = t
	var fish := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(size.x * 0.6, size.y * 0.3, 0.05)
	fish.mesh = fb
	fish.material_override = _mat(fish_c)
	_decor_root.add_child(fish)
	fish.global_transform = t * Transform3D(Basis.IDENTITY, Vector3(0, size.y * 0.12, 0.04))
	var l := Label3D.new()
	l.text = text
	l.font_size = 28
	l.pixel_size = 0.0035
	l.outline_size = 6
	_decor_root.add_child(l)
	l.global_transform = t * Transform3D(Basis.IDENTITY, Vector3(0, -size.y * 0.3, 0.05))
