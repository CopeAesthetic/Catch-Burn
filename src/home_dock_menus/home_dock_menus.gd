class_name HomeDockMenus
extends Node
## Home & Dock Menus (Presentation; design/gdd/home-dock-menus.md). The six screens opened with E at
## the shack and dock: Smoke & Tackle, Stash (with Pack), The Drop Box, the fridge, the dresser and
## the Map. It owns no item, price or rule: every press is sent to its owner at once and the screen
## redraws from the owner's state (rules 4-5). Clock and meters keep running (Dock Menu context).

## Screens (rule 1) and their objects' owner kinds.
const OBJECTS := {&"tackle_box": "Smoke & Tackle", &"cooler": "Stash", &"fridge": "Fridge", &"dresser": "Dresser", &"map": "The Map"}
const SLOT_NAMES := {&"rod": "Rod", &"line": "Line", &"lure": "Lure", &"smoking_item": "Smoking item", &"mask": "Mask"}
const LADDER_NAMES := {&"cooler": "Cooler", &"stringer": "Stringer", &"kayak": "Kayak"}
const TABS: Array[StringName] = [&"collect", &"drop", &"in_box"]

var _wardrobe_provider: Callable
var _give_targets: Callable
var _give: Callable
var _s: Session
var _ev: EventHub
var _in: SettingsInput
var _inv: InventoryStorage
var _gear: GearDB
var _fish: FishDB
var _cat: StrainCatalogue
var _eco: Economy
var _dd: DeliveriesDropBox
var _hunger: HungerMunchiesDrunk
var _shade: ShadeSweetSpots
var _k: Dictionary
var _menu: MenuScreen
var _map_provider: Callable   # (player) -> {title, body, options}; Pond & Area Travel from Alpha

var _player: int = 0
var _screen: StringName = &""
var _page: StringName = &""
var _msg: String = ""
var _sel: Dictionary = {}          # selected stringer indices (Drop) or box seqs (In the box)
var _usual: Dictionary = {}        # player -> Array[{kind, id, target}] (rule 13; not saved)
var _usual_taken: Dictionary = {}  # player -> true once today's first push-off was recorded


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("gram_step_mg", 100, 7000)


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, inv: InventoryStorage,
		gear: GearDB, fish: FishDB, catalogue: StrainCatalogue, eco: Economy, deliveries: DeliveriesDropBox,
		hunger: HungerMunchiesDrunk, shade: ShadeSweetSpots, interaction: Interaction, knobs: Dictionary) -> void:
	_s = session; _ev = events; _in = input; _inv = inv; _gear = gear; _fish = fish; _cat = catalogue
	_eco = eco; _dd = deliveries; _hunger = hunger; _shade = shade; _k = knobs
	var layer := CanvasLayer.new()
	layer.layer = UILayers.SCREENS
	add_child(layer)
	_menu = MenuScreen.new()
	layer.add_child(_menu)
	_menu.build(input, 1.0)
	_menu.closed.connect(_back)
	frame.grid_changed.connect(func(g: RetroGrid) -> void: _menu.area = Rect2(g.used_rect))
	_menu.area = Rect2(frame.get_grid().used_rect)
	for kind: StringName in OBJECTS:
		interaction.register_owner(kind, _query.bind(kind), _use.bind(kind))
	deliveries.register_box_screen(func(p: int) -> void: open(p, &"drop_box"))
	events.stash_changed.connect(func(_p: int) -> void: _redraw_soon())
	events.drank.connect(func(_p: int, _d: float) -> void: _redraw_soon())
	events.ate.connect(func(_p: int, _f: StringName, _b: float, _a: float) -> void: _redraw_soon())
	events.cash_changed.connect(func(_p: int, _c: int, _d: int, _r: StringName) -> void: _redraw_soon())
	events.overnight_started.connect(func(_r: StringName) -> void: force_close())
	events.load_started.connect(func(_k: StringName) -> void: force_close())
	events.blacked_out.connect(func(_p: int) -> void: force_close())
	events.player_state_changed.connect(_on_player_state)
	events.day_started.connect(func(_d: int) -> void: _usual_taken.clear())


## Pond & Area Travel replaces the look-only Map (rule 22) by registering its page builder.
func register_map_provider(provider: Callable) -> void:
	_map_provider = provider


func is_open() -> bool:
	return _screen != &""


# --- Opening and closing (rules 1-3) ---------------------------------------------------

func _query(_p: int, _id: StringName, kind: StringName) -> Dictionary:
	return {"usable": true, "verb": "Open ", "label": String(OBJECTS[kind]) if kind != &"cooler" else "Cooler"}


func _use(p: int, _id: StringName, kind: StringName) -> void:
	open(p, kind)


## Opens [param screen] for [param p] in the Dock Menu context.
func open(p: int, screen: StringName) -> void:
	_player = p
	_screen = screen
	_msg = ""
	_sel.clear()
	_page = &""
	if screen == &"drop_box":
		_page = &"collect" if _dd.has_pending(p) else &"drop"
	_in.set_context(&"dock_menu")
	_menu.reset_index()
	_redraw()


func close() -> void:
	_menu.visible = false
	_screen = &""
	_page = &""
	if _in.context == &"dock_menu":
		_in.set_context(&"gameplay")


## A forced exit (rule 3): everything done is kept, an unconfirmed selection is dropped.
func force_close() -> void:
	if _screen == &"":
		return
	_menu.visible = false
	_screen = &""
	_page = &""
	_sel.clear()
	if _in.context == &"dock_menu":
		_in.set_context(&"gameplay")


func _back() -> void:
	if _screen == &"tackle_box" and _page != &"":
		_page = &""
		_menu.reset_index()
		_redraw()
		return
	close()


func tick(_delta: float) -> void:
	if _menu.visible:
		_menu.poll()


func _redraw_soon() -> void:
	if _screen != &"":
		_redraw.call_deferred()


func _header() -> String:
	var p := _player
	var h := "Cash %s" % Economy.format_cents(_eco.cash(p))
	if _screen in [&"tackle_box", &"cooler", &"drop_box"]:
		h += "   ·   Stringer %d/%d" % [_inv.stringer(p).size(), _inv.stringer_slots(p)]
	return h


func _show(title: String, body: String, opts: Array) -> void:
	var text := _header()
	if not body.is_empty():
		text += "\n" + body
	if not _msg.is_empty():
		text += "\n» " + _msg
	_menu.show_menu(title, text, opts)


func _say(text: String) -> void:
	_msg = text
	_redraw()


func _redraw() -> void:
	if _screen == &"":
		return
	match _screen:
		&"tackle_box":
			_draw_tackle()
		&"cooler":
			_draw_stash()
		&"drop_box":
			_draw_drop_box()
		&"fridge":
			_draw_fridge()
		&"dresser":
			_draw_dresser()
		&"map":
			_draw_map()


# --- Smoke & Tackle (rules 8-10) -------------------------------------------------------

func _item_line(id: StringName) -> String:
	if id == &"":
		return "None"
	var it := _gear.item(id)
	var lines := _gear.card_lines(id)
	return "%s [%s]%s" % [it.get("name", id), String(it.get("rarity", "")).capitalize(), ("  " + ", ".join(lines)) if not lines.is_empty() else ""]


func _draw_tackle() -> void:
	var p := _player
	if _page == &"":
		var opts: Array = []
		for slot: StringName in GearDB.SLOTS:
			opts.append({"label": "%s: %s" % [SLOT_NAMES[slot], _item_line(_inv.equipped(p, slot))], "action": _open_slot.bind(slot)})
		opts.append({"label": "Close", "action": close})
		var ladders: PackedStringArray = []
		for kind: StringName in GearDB.LADDERS:
			var best := _inv.best_of(p, kind)
			ladders.append("%s: %s" % [LADDER_NAMES[kind], _gear.display_name(best) if best != &"" else "None"])
		_show("Smoke & Tackle", "  ·  ".join(ladders) + "   (always your best)", opts)
		return
	var slot2 := _page
	var opts2: Array = []
	var cur := _inv.equipped(p, slot2)
	for id: Variant in _inv.owned(p):
		var iid := StringName(String(id))
		if StringName(String(_gear.item(iid).get("kind", ""))) != slot2:
			continue
		opts2.append({"label": ("* " if iid == cur else "  ") + _item_line(iid), "action": _equip.bind(iid)})
	if slot2 != &"rod":
		opts2.append({"label": ("* " if cur == &"" else "  ") + "None", "action": _unequip.bind(slot2)})
	opts2.append({"label": "Back", "action": _back})
	_show("Smoke & Tackle · %s" % SLOT_NAMES[slot2], "", opts2)


func _open_slot(slot: StringName) -> void:
	_page = slot
	_menu.reset_index()
	_redraw()


func _equip(id: StringName) -> void:
	_inv.equip(_player, id)
	_page = &""
	_msg = "Equipped %s." % _gear.display_name(id)
	_redraw()


func _unequip(slot: StringName) -> void:
	_inv.unequip(_player, slot)
	_page = &""
	_msg = ""
	_redraw()


# --- Stash and Pack (rules 11-13, Formula 1) -------------------------------------------

func _kind_name(kind: String, id: String) -> String:
	return _cat.display_name(StringName(id)) if kind == "strain" else _gear.display_name(StringName(id))


func _amount(kind: String, amount: int) -> String:
	return PackPlan.amount_text(kind, amount) if kind == "strain" else "x%d" % amount


## The pack list for [param p]: the usual if recorded, else the fallback (Formula 1).
func pack_list(p: int) -> Array:
	var u: Array = _usual.get(p, [])
	if not u.is_empty():
		return u
	var strains: Array = _inv.dresser(p).keys()
	strains.sort_custom(func(a: String, b: String) -> bool:
		var ta := _cat.tier(StringName(a))
		var tb := _cat.tier(StringName(b))
		return ta > tb if ta != tb else a < b)
	var fridge := _inv.fridge(p)
	var foods: Array = []
	for f: StringName in _gear.foods():
		if int(fridge.get(String(f), 0)) > 0:
			foods.append(String(f))
	foods.sort_custom(func(a: String, b: String) -> bool:
		var na := int(fridge[a])
		var nb := int(fridge[b])
		return na > nb if na != nb else _gear.foods().find(StringName(a)) < _gear.foods().find(StringName(b)))
	return PackPlan.fallback(strains, foods, _inv.stack_cap("strain"), _inv.stack_cap("food"))


## Pack (rule 12): one Inventory move per kind; returns the report line.
func pack(p: int) -> String:
	var rows: Array = []
	for k: Dictionary in pack_list(p):
		var kind := String(k["kind"])
		var id := String(k["id"])
		var w := PackPlan.want(int(k["target"]), _inv.cooler_amount(p, kind, id))
		var home := _inv.home_amount(p, kind, id)
		var moved := 0
		if w > 0 and home > 0:
			moved = int(_inv.move_to_cooler(p, kind, id, w)["moved"])
		rows.append({"kind": kind, "name": _kind_name(kind, id), "want": w, "home": home, "moved": moved})
	return PackPlan.report(rows)


func _usual_text(p: int) -> String:
	var u: Array = _usual.get(p, [])
	if u.is_empty():
		return "Pack (fill from home)"
	var parts: PackedStringArray = []
	for k: Dictionary in u:
		parts.append("%s %s" % [PackPlan.amount_text(String(k["kind"]), int(k["target"])), _kind_name(String(k["kind"]), String(k["id"]))])
	return "Pack the usual: " + ", ".join(parts)


func _draw_stash() -> void:
	var p := _player
	var step := int(_k["gram_step_mg"])
	var opts: Array = [{"label": _usual_text(p), "action": func() -> void: _say(pack(p))}]
	var cooler := _inv.cooler(p)
	var body := "Cooler %d/%d   ·   Enter: step (%s g / 1)   Right: all" % [cooler.size(), _inv.stash_slots(p), PackPlan.grams_text(step)]
	var dresser := _inv.dresser(p)
	for id: String in dresser:
		opts.append({"label": "Home  → %s %s" % [_kind_name("strain", id), _amount("strain", int(dresser[id]))],
			"action": _move_in.bind("strain", id, step), "alt": _move_in.bind("strain", id, 1 << 30), "alt_label": "All"})
	var fridge := _inv.fridge(p)
	for f: StringName in _gear.foods():
		if int(fridge.get(String(f), 0)) > 0:
			opts.append({"label": "Home  → %s %s" % [_kind_name("food", String(f)), _amount("food", int(fridge[String(f)]))],
				"action": _move_in.bind("food", String(f), 1), "alt": _move_in.bind("food", String(f), 1 << 30), "alt_label": "All"})
	for s: Dictionary in cooler:
		var kind := String(s["kind"])
		var st := step if kind == "strain" else 1
		opts.append({"label": "Cooler ← %s %s" % [_kind_name(kind, String(s["id"])), _amount(kind, int(s["amount"]))],
			"action": _move_out.bind(kind, String(s["id"]), st), "alt": _move_out.bind(kind, String(s["id"]), 1 << 30), "alt_label": "All"})
	if _give_targets.is_valid():
		# Multiplayer rule 19: Give a Cooler stack's contents to a friend in range.
		for f: Dictionary in _give_targets.call(p):
			for s: Dictionary in cooler:
				var gk := String(s["kind"])
				var gid := String(s["id"])
				opts.append({"label": "Give → %s: %s" % [f["name"], _kind_name(gk, gid)],
					"action": func() -> void: _give.call(p, int(f["slot"]), gk, gid)})
	opts.append({"label": "Close", "action": close})
	_show("Stash", body, opts)


## Multiplayer rule 19: friends within give_range_m ((p) -> [{slot, name}]) and the Give itself
## ((p, slot, kind, id)), registered by NetSession.
func set_give(targets: Callable, give: Callable) -> void:
	_give_targets = targets
	_give = give


func _move_in(kind: String, id: String, amount: int) -> void:
	var r := _inv.move_to_cooler(_player, kind, id, amount)
	_say(String(r["reason"]) if int(r["moved"]) == 0 else "Moved %s %s to the Cooler." % [_amount(kind, int(r["moved"])), _kind_name(kind, id)])


func _move_out(kind: String, id: String, amount: int) -> void:
	var r := _inv.move_home(_player, kind, id, amount)
	_say(String(r["reason"]) if int(r["moved"]) == 0 else "Moved %s %s home." % [_amount(kind, int(r["moved"])), _kind_name(kind, id)])


func _on_player_state(p: int, state: StringName) -> void:
	if state != &"boarding" or _usual_taken.has(p) or not _inv.has_player(p):
		return
	var u := PackPlan.usual_from(_inv.cooler(p))
	if u.is_empty():
		return
	_usual[p] = u
	_usual_taken[p] = true


# --- The Drop Box (rules 14-17) --------------------------------------------------------

func _tab_line() -> String:
	var names := {&"collect": "Collect", &"drop": "Drop", &"in_box": "In the box"}
	var parts: PackedStringArray = []
	for t: StringName in TABS:
		if t == &"collect" and not _dd.has_pending(_player):
			continue
		parts.append(("[ %s ]" if t == _page else "%s") % names[t])
	return "◀  " + "   ".join(parts) + "  ▶"


func _switch_tab(dir: int) -> void:
	var tabs: Array[StringName] = []
	for t: StringName in TABS:
		if t != &"collect" or _dd.has_pending(_player):
			tabs.append(t)
	var i := tabs.find(_page)
	_page = tabs[(i + dir + tabs.size()) % tabs.size()]
	_sel.clear()
	_msg = ""
	_menu.reset_index()
	_redraw()


func _tabbed(opts: Array) -> Array:
	for o: Dictionary in opts:
		o["left"] = _switch_tab.bind(-1)
		o["right"] = _switch_tab.bind(1)
	return opts


func _catch_line(c: Dictionary, fresh: bool) -> String:
	var name := _fish.display_name(StringName(String(c["entry"])))
	var rar := "Junk" if bool(c.get("is_junk", false)) else String(c.get("rarity", "")).capitalize().replace("_", " ")
	var bits := "%s · %s" % [name, rar]
	if not bool(c.get("is_junk", false)):
		bits += " · %.2f lb" % float(c.get("weight_lb", 0.0))
	if bool(c.get("is_trophy", false)):
		bits += " · TROPHY"
	if not fresh:
		bits += " · spoiled"
	bits += " · Quick %s" % Economy.format_cents(_eco.quick_price(_player, c))
	if fresh and bool(c.get("appraised", false)):
		bits += " · Drop Box: %s" % Economy.format_cents(_eco.full_price(_player, c))
	return bits


func _draw_drop_box() -> void:
	var p := _player
	if _page == &"collect" and not _dd.has_pending(p):
		_page = &"drop"
	var body := _tab_line()
	var opts: Array = []
	match _page:
		&"collect":
			var pend := _dd.pending_for(p)
			var payout: Dictionary = pend["payout"]
			for l: Dictionary in payout["lines"]:
				body += "\n  %s  %s%s" % [String(l["label"]) if l.has("label") else _fish.display_name(StringName(String(l["entry"]))), Economy.format_cents(int(l["price"])), "" if bool(l.get("fresh", true)) else " (spoiled)"]
			for a: Dictionary in pend["arrivals"]:
				var what := _cat.display_name(StringName(String(a.get("strain", "")))) if a.has("strain") else _gear.display_name(StringName(String(a.get("item", ""))))
				body += "\n  Arrived: %s%s" % [what, " %s g" % PackPlan.grams_text(int(a["mg"])) if a.has("mg") else ""]
			opts.append({"label": "Collect all (%s)" % Economy.format_cents(int(payout["total"]) + int(payout.get("refund", 0))), "action": _collect})
		&"drop":
			var st := _inv.stringer(p)
			for i in st.size():
				var e: Dictionary = st[i]
				opts.append({"label": ("[x] " if _sel.has(i) else "[ ] ") + _catch_line(e["catch"], bool(e["fresh"])), "action": _toggle.bind(i)})
			if st.is_empty():
				body += "\nThe stringer is empty."
			else:
				opts.append({"label": "Select all", "action": _select_all.bind(st.size())})
				opts.append({"label": "Drop (%d)" % _sel.size(), "action": _drop, "enabled": not _sel.is_empty()})
			body += "\nQuick Sell is on the phone. Jimmy pays the box overnight."
		&"in_box":
			var boxed := _dd.boxed_for(p)
			for b: Dictionary in boxed:
				opts.append({"label": ("[x] " if _sel.has(int(b["seq"])) else "[ ] ") + _catch_line(b["catch"], bool(b["fresh"])), "action": _toggle.bind(int(b["seq"]))})
			if boxed.is_empty():
				body += "\nNothing of yours in the box."
			else:
				opts.append({"label": "Take back (%d)" % _sel.size(), "action": _take_back, "enabled": not _sel.is_empty()})
			var orders := _dd.orders_for(p)
			if not orders.is_empty():
				var o_txt: PackedStringArray = []
				for o: Dictionary in orders:
					o_txt.append(_order_text(o))
				body += "\nArriving tonight: " + ", ".join(o_txt)
	opts.append({"label": "Close", "action": close})
	_show("The Drop Box", body, _tabbed(opts))


func _order_text(o: Dictionary) -> String:
	if o.has("strain"):
		return "%s g %s" % [PackPlan.grams_text(int(o["mg"])), _cat.display_name(StringName(String(o["strain"])))]
	return _gear.display_name(StringName(String(o.get("item", ""))))


func _toggle(key: int) -> void:
	if _sel.has(key):
		_sel.erase(key)
	else:
		_sel[key] = true
	_redraw()


func _select_all(n: int) -> void:
	if _sel.size() == n:
		_sel.clear()
	else:
		for i in n:
			_sel[i] = true
	_redraw()


func _drop() -> void:
	var idx := _sel.keys()
	_sel.clear()
	_s.request(GameCommand.make(&"drop_catches", _player, {"indices": idx}))
	_redraw()


func _take_back() -> void:
	var seqs := _sel.keys()
	_sel.clear()
	_s.request(GameCommand.make(&"take_back", _player, {"seqs": seqs}))
	_redraw()


func _collect() -> void:
	_s.request(GameCommand.make(&"collect", _player, {}))
	_page = &"drop"
	_menu.reset_index()
	_redraw()


# --- Fridge (rules 18-19) --------------------------------------------------------------

func _bar_text(p: int) -> String:
	var ph := _hunger.phase(p)
	var bar := "Hunger %d" % int(round(_hunger.hunger(p))) if ph == &"hunger" else "Munchies %d" % int(round(_hunger.munchies(p)))
	var beers := int(ceil(_hunger.drunk(p) / float(_gear.beer.get("drunk", 10))))
	return "%s   ·   Drunk %d/%d" % [bar, beers, int(ceil(HungerMunchiesDrunk.BLACKOUT_AT / float(_gear.beer.get("drunk", 10))))]


func _food_opt(food: StringName, count: int, source: String) -> Dictionary:
	var f := _gear.food(food)
	var pv := _hunger.preview_eat(_player, food)
	var after := "Hunger %d" % int(round(float(pv["hunger"]))) if pv["phase"] == &"hunger" else "Munchies %d" % int(round(float(pv["munchies"])))
	return {"label": "Eat %s x%d%s  (Hunger +%d, Munchies -%d)  → %s" % [f.get("name", food), count, " (Cooler)" if source == "cooler" else "",
		int(f.get("hunger", 0)), int(f.get("munchies", 0)), after], "action": _eat.bind(food, source)}


func _draw_fridge() -> void:
	var p := _player
	var opts: Array = []
	var fridge := _inv.fridge(p)
	for f: StringName in _gear.foods():
		if int(fridge.get(String(f), 0)) > 0:
			opts.append(_food_opt(f, int(fridge[String(f)]), "fridge"))
	var counted := {}
	for s: Dictionary in _inv.cooler(p):
		if s["kind"] == "food":
			counted[s["id"]] = int(counted.get(s["id"], 0)) + int(s["amount"])
	for id: String in counted:
		opts.append(_food_opt(StringName(id), int(counted[id]), "cooler"))
	var beer := _inv.beer(p)
	if beer > 0:
		var quip := "   \"One more and it's lights out, bud.\"" if _hunger.next_beer_blacks_out(p) else ""
		opts.append({"label": "Drink a beer x%d%s" % [beer, quip], "action": _drink})
	var body := _bar_text(p)
	if opts.is_empty():
		body += "\nThe fridge is empty. It restocks in the morning."
	opts.append({"label": "Close", "action": close})
	_show("Fridge", body, opts)


func _eat(food: StringName, source: String) -> void:
	if _hunger.eat_food(_player, food, source):
		_msg = "Ate %s." % _gear.display_name(food)
	else:
		_msg = "Stuffed." if _hunger.phase(_player) == &"hunger" and _hunger.hunger(_player) >= 100.0 else "None left."
	_redraw()


func _drink() -> void:
	if _hunger.drink(_player) and _screen != &"":
		_msg = "Psst. Glug."
		_redraw()


# --- Dresser (rule 20) and the Map (rules 21-22) ---------------------------------------

## Cosmetics rule 11: the dresser screen's Wardrobe tab, (p) -> {title, body, options}.
func set_wardrobe(provider: Callable) -> void:
	_wardrobe_provider = provider


## Redraws the open screen (a provider's state changed).
func refresh() -> void:
	_redraw()


func _draw_dresser() -> void:
	var p := _player
	if _page == &"wardrobe" and _wardrobe_provider.is_valid():
		var page: Dictionary = _wardrobe_provider.call(p)
		var wopts: Array = page.get("options", [])
		wopts.append({"label": "◂ Weed", "action": func() -> void:
			_page = &""
			_menu.reset_index()
			_redraw()})
		wopts.append({"label": "Close", "action": close})
		_show("Dresser · Wardrobe", String(page.get("body", "")), wopts)
		return
	var dresser := _inv.dresser(p)
	var ids: Array = dresser.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		var ta := _cat.tier(StringName(a))
		var tb := _cat.tier(StringName(b))
		return ta > tb if ta != tb else a < b)
	var lines: PackedStringArray = []
	for id: String in ids:
		lines.append("  %s  ·  %s  ·  flower  ·  %s g" % [_cat.display_name(StringName(id)), StrainCatalogue.TIER_NAMES[_cat.tier(StringName(id))], PackPlan.grams_text(int(dresser[id]))])
	var body := "\n".join(lines) if not lines.is_empty() else "  No weed at home."
	body += "\nPack it at the Cooler on the dock."
	var dopts: Array = []
	if _wardrobe_provider.is_valid():
		dopts.append({"label": "Wardrobe ▸", "action": func() -> void:
			_page = &"wardrobe"
			_menu.reset_index()
			_redraw()})
	dopts.append({"label": "Close", "action": close})
	_show("Dresser", body, dopts)


func _draw_map() -> void:
	if _map_provider.is_valid():
		var page: Dictionary = _map_provider.call(_player)
		var opts: Array = page.get("options", [])
		opts.append({"label": "Close", "action": close})
		_show(String(page.get("title", "The Map")), String(page.get("body", "")), opts)
		return
	var here := _shade.pond_id()
	var area := StringName(_fish.area_of_pond(here))
	var opts2: Array = []
	for pond: StringName in _fish.ponds_of_area(area):
		opts2.append({"label": "%s — %s" % [_fish.pond_name(pond), "You're here" if pond == here else "Locked"], "action": func() -> void: pass, "enabled": pond == here})
	opts2.append({"label": "Close", "action": close})
	_show("The Map", "", opts2)
