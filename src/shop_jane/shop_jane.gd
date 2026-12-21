class_name ShopJane
extends Node
## Shop (Jane) (Alpha; design/gdd/shop-jane.md). Yo Puff Delivery on the Flip Phone: gear, smoking
## items, food and beer. Stock follows the log (Formula 1); gear is one of each with ladder swaps
## (rule 8); food and beer come in amounts up to max_line_qty (rule 9, Formula 2); every line arrives
## at the next overnight in The Drop Box (rule 11). The shop keeps no state of its own.

const TABS: Array[Dictionary] = [
	{"id": &"fishing", "name": "Fishing Items", "kinds": [&"rod", &"line", &"lure", &"cooler", &"stringer", &"kayak"]},
	{"id": &"smoking", "name": "Smoking Items", "kinds": [&"smoking_item", &"mask"]},
	{"id": &"food", "name": "Food Items", "kinds": []},
]
const RARITY_WORDS := ["Common", "Uncommon", "Rare", "Epic", "Legendary"]

var _s: Session
var _ev: EventHub
var _gear: GearDB
var _eco: Economy
var _inv: InventoryStorage
var _dd: DeliveriesDropBox
var _log: FishingLogUnc
var _fish: FishDB
var _phone: FlipPhone
var _k: Dictionary
var _area_owned: Callable          # (area: StringName) -> bool; Pond & Area Travel from B3
var _tab: Dictionary = {}          # player -> tab index
var _qty: Dictionary = {}          # item id -> amount chosen on the stepper
var _open_before: Dictionary = {}  # player -> rarities open (for stock_opened)


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("max_line_qty", 1, 999)


func setup(session: Session, events: EventHub, gear: GearDB, eco: Economy, inv: InventoryStorage,
		deliveries: DeliveriesDropBox, log: FishingLogUnc, fish: FishDB, phone: FlipPhone, knobs: Dictionary) -> void:
	_s = session; _ev = events; _gear = gear; _eco = eco; _inv = inv; _dd = deliveries; _log = log; _fish = fish
	_phone = phone; _k = knobs
	_area_owned = func(area: StringName) -> bool: return area == &"north_east"
	session.register_command(&"shop_buy", _on_buy)
	session.register_command(&"shop_cancel", _on_cancel)
	phone.register_contact_page(&"jane", page)
	events.entry_logged.connect(_on_entry_logged)
	events.area_completed.connect(func(p: int, _a: StringName) -> void: _announce_new(p))


## Pond & Area Travel supplies which areas are owned (rule 4's regional snacks).
func set_area_owned(owned: Callable) -> void:
	_area_owned = owned


# --- Stock (rules 2-6, Formula 1) --------------------------------------------------------

## Formula 1's rarity_open: Common always; others once any entry of that rarity is logged.
func rarity_open(p: int, r: int) -> bool:
	if r <= 0:
		return true
	for pond: StringName in _fish.pond_ids():
		var logged := _log.logged_set(p, pond)
		for id: StringName in _fish.entries_of(pond, r):
			if logged.has(id):
				return true
	return false


## Any area with every non-Lost-Legend entry logged (The Unc Stick's extra condition).
func any_area_complete(p: int) -> bool:
	for area: StringName in _fish.area_ids():
		var done := true
		for pond: StringName in _fish.ponds_of_area(area):
			var logged := _log.logged_set(p, pond)
			for r in 5:
				for id: StringName in _fish.entries_of(pond, r):
					if not logged.has(id):
						done = false
						break
				if not done:
					break
			if not done:
				break
		if done:
			return true
	return false


func _rarity_index(id: StringName) -> int:
	var rec := _gear.item(id) if not _gear.is_food(id) else _gear.food(id)
	return maxi(0, RARITY_WORDS.find(String(rec.get("rarity", "common")).capitalize()))


## Formula 1.
func in_stock(p: int, id: StringName) -> bool:
	if id == &"beer":
		return true
	if not rarity_open(p, _rarity_index(id)):
		return false
	if id == &"the_unc_stick":
		return any_area_complete(p)
	if _gear.is_food(id) and _gear.food(id).has("region"):
		return bool(_area_owned.call(StringName(String(_gear.food(id)["region"]))))
	return true


func _lock_text(p: int, id: StringName) -> String:
	var r := _rarity_index(id)
	if not rarity_open(p, r):
		return "Stocks when you log your first %s fish" % RARITY_WORDS[r]
	if id == &"the_unc_stick":
		return "Stocks when you finish an area"
	var region := String(_gear.food(id).get("region", ""))
	return "Stocks when %s opens" % region.replace("_", " ").capitalize()


func _line_for(p: int, id: StringName) -> Dictionary:
	for o: Dictionary in _dd.orders_for(p):
		if String(o.get("item", "")) == String(id):
			return o
	return {}


func _in_box(p: int, id: StringName) -> bool:
	for a: Dictionary in _dd.arrived_items(p):
		if String(a["item"]) == String(id):
			return true
	return false


## The best ladder step of [param kind] owned, in the box or on order (-1 if none).
func _ladder_best(p: int, kind: StringName, include_orders: bool) -> int:
	var best := -1
	for id: Variant in _inv.owned(p):
		var it := _gear.item(StringName(String(id)))
		if StringName(String(it.get("kind", ""))) == kind:
			best = maxi(best, int(it.get("step", 0)))
	for a: Dictionary in _dd.arrived_items(p):
		var it2 := _gear.item(StringName(String(a["item"])))
		if StringName(String(it2.get("kind", ""))) == kind:
			best = maxi(best, int(it2.get("step", 0)))
	if include_orders:
		for o: Dictionary in _dd.orders_for(p):
			var it3 := _gear.item(StringName(String(o.get("item", ""))))
			if StringName(String(it3.get("kind", ""))) == kind:
				best = maxi(best, int(it3.get("step", 0)))
	return best


## The card state (States, by precedence): owned, in_box, on_order, outgrown, locked, in_stock.
## Food and beer are never Owned; a line on order still allows buying more.
func card_state(p: int, id: StringName) -> StringName:
	var consumable := _gear.is_food(id) or id == &"beer"
	if not consumable:
		if _inv.owns(p, id):
			return &"owned"
		if _in_box(p, id):
			return &"in_box"
		if not _line_for(p, id).is_empty():
			return &"on_order"
		var kind := StringName(String(_gear.item(id).get("kind", "")))
		if GearDB.LADDERS.has(kind) and int(_gear.item(id).get("step", 0)) <= _ladder_best(p, kind, true):
			return &"outgrown"
	if not in_stock(p, id):
		return &"locked"
	return &"in_stock"


## Economy Formula 5 for any shop item.
func unit_price(id: StringName) -> int:
	if id == &"beer":
		return _eco.beer_price()
	if _gear.is_food(id):
		return _eco.food_price(id)
	return _eco.item_price(id)


# --- Buying (rules 7-10) ------------------------------------------------------------------

## The refusal reason for buying [param amount] of [param id], or "" when allowed.
func refusal(p: int, id: StringName, amount: int) -> String:
	var consumable := _gear.is_food(id) or id == &"beer"
	match card_state(p, id):
		&"owned":
			return "Already yours"
		&"in_box":
			return "In the box"
		&"on_order":
			return "On order"
		&"outgrown":
			return "You've got better"
		&"locked":
			return _lock_text(p, id)
	if consumable:
		if amount < 1:
			return "Pick an amount"
		var have := int(_line_for(p, id).get("amount", 0))
		if have + amount > int(_k["max_line_qty"]):
			return "That's too many on one order"
	var price := unit_price(id) * amount
	var swap := _swap_line(p, id)
	if _eco.cash(p) + int(swap.get("paid", 0)) < price:
		return "Not enough cash"
	return ""


## A lower step of the same ladder on order (rule 8's swap), or {}.
func _swap_line(p: int, id: StringName) -> Dictionary:
	var it := _gear.item(id)
	var kind := StringName(String(it.get("kind", "")))
	if not GearDB.LADDERS.has(kind):
		return {}
	for o: Dictionary in _dd.orders_for(p):
		var other := _gear.item(StringName(String(o.get("item", ""))))
		if StringName(String(other.get("kind", ""))) == kind and int(other.get("step", 0)) < int(it.get("step", 0)):
			return o
	return {}


## Rule 7, host side: check, swap-cancel, spend, hand Deliveries the line.
func _on_buy(c: GameCommand) -> void:
	var p := c.player
	var id := StringName(String(c.args["item"]))
	var amount := int(c.args.get("amount", 1))
	var why := refusal(p, id, amount)
	if not why.is_empty():
		_ev.announce_message_posted(p, why + ".")
		return
	var swap := _swap_line(p, id)
	if not swap.is_empty():
		_dd.cancel_item_line(p, String(swap["item"]))
	var price := unit_price(id) * amount
	if not _eco.spend(p, price, &"jane"):
		_ev.announce_message_posted(p, "Not enough cash.")
		return
	var kind := "beer" if id == &"beer" else ("food" if _gear.is_food(id) else "gear")
	_dd.add_item_line(p, {"item": String(id), "kind": kind, "amount": amount, "paid": price})
	_ev.announce_message_posted(p, "Jane: \"%s%s, on its way tonight.\"" % ["%d " % amount if kind != "gear" else "", _gear.display_name(id)])


func _on_cancel(c: GameCommand) -> void:
	var p := c.player
	var refund := _dd.cancel_item_line(p, String(c.args["item"]))
	_ev.announce_message_posted(p, "Cancelled. Refunded %s." % Economy.format_cents(refund) if refund > 0 else "Too late, it's on its way.")


# --- Telling the player (rule 14) ----------------------------------------------------------

func _open_set(p: int) -> Array:
	var out: Array = []
	for r in 5:
		if rarity_open(p, r):
			out.append(r)
	return out


func _on_entry_logged(p: int, _entry: StringName, _w: float, _t: bool) -> void:
	_announce_new(p)


func _announce_new(p: int) -> void:
	var now := _open_set(p)
	var before: Array = _open_before.get(p, [0])
	_open_before[p] = now
	if now.size() > before.size():
		_phone.send_text(p, &"jane", "New stuff just dropped 💨 -Jane", &"jane")


# --- The phone page (Flip Phone rule 12) ----------------------------------------------------

func _items_of_tab(t: int) -> Array[StringName]:
	var out: Array[StringName] = []
	if TABS[t]["id"] == &"food":
		out.append_array(_gear.foods())
		out.append(&"beer")
		return out
	for kind: StringName in TABS[t]["kinds"]:
		out.append_array(_gear.items_of_kind(kind))
	return out


## Jane's page for [param p]: {title, body, options}.
func page(p: int) -> Dictionary:
	var t := int(_tab.get(p, 0))
	var tab_line: PackedStringArray = []
	for i in TABS.size():
		tab_line.append(("[ %s ]" if i == t else "%s") % TABS[i]["name"])
	var switch := func(d: int) -> void:
		_tab[p] = (t + d + TABS.size()) % TABS.size()
		_phone.refresh()
	var opts: Array = [{"label": "◀ %s ▶   (Enter / Left / Right: tab)" % TABS[t]["name"], "action": switch.bind(1),
		"left": switch.bind(-1), "right": switch.bind(1)}]
	for id: StringName in _items_of_tab(t):
		opts.append(_card(p, id))
	var pending: Array = []
	for o: Dictionary in _dd.orders_for(p):
		if o.has("item"):
			pending.append(o)
	for o2: Dictionary in pending:
		var iid := StringName(String(o2["item"]))
		var txt := "%s%s" % ["%d " % int(o2["amount"]) if String(o2["kind"]) != "gear" else "", _gear.display_name(iid)]
		opts.append({"label": "On order: %s  [Cancel]" % txt, "action": func() -> void:
			_phone.confirm("Cancel %s for a full %s refund?" % [txt, Economy.format_cents(int(o2["paid"]))],
				func() -> void: _s.request(GameCommand.make(&"shop_cancel", p, {"item": String(iid)})))})
	return {"title": "Jane (Yo Puff Delivery)", "body": "Cash %s\n◀ %s ▶" % [Economy.format_cents(_eco.cash(p)), "  ".join(tab_line)], "options": opts}


func _card(p: int, id: StringName) -> Dictionary:
	var consumable := _gear.is_food(id) or id == &"beer"
	var state := card_state(p, id)
	var name := _gear.display_name(id)
	var rar := "" if id == &"beer" else " [%s]" % RARITY_WORDS[_rarity_index(id)]
	var label := "%s%s" % [name, rar]
	var enabled := state == &"in_stock"
	match state:
		&"owned":
			label += " — Owned"
		&"in_box":
			label += " — In the box, collect it"
		&"on_order":
			label += " — On order, arrives tomorrow"
		&"outgrown":
			label += " — You've got better"
		&"locked":
			label += " — " + _lock_text(p, id)
		_:
			if consumable:
				var q := int(_qty.get(id, 1))
				var line := _line_for(p, id)
				label += " — %s ea  ◀ x%d ▶ = %s%s" % [Economy.format_cents(unit_price(id)), q, Economy.format_cents(unit_price(id) * q),
					"  (%d on order)" % int(line["amount"]) if not line.is_empty() else ""]
			else:
				label += " — %s" % Economy.format_cents(unit_price(id))
				var lines := _gear.card_lines(id)
				if not lines.is_empty():
					label += "  (" + ", ".join(lines) + ")"
	if _gear.is_food(id):
		var f := _gear.food(id)
		label += "  H+%d M-%d" % [int(f.get("hunger", 0)), int(f.get("munchies", 0))]
	var o := {"label": label, "enabled": enabled, "action": _ask_buy.bind(p, id)}
	if consumable and enabled:
		var step := func(d: int) -> void:
			_qty[id] = clampi(int(_qty.get(id, 1)) + d, 1, int(_k["max_line_qty"]))
			_phone.refresh()
		o["left"] = step.bind(-1)
		o["right"] = step.bind(1)
	return o


func _ask_buy(p: int, id: StringName) -> void:
	var consumable := _gear.is_food(id) or id == &"beer"
	var amount := int(_qty.get(id, 1)) if consumable else 1
	var why := refusal(p, id, amount)
	if not why.is_empty():
		_phone.say(why)
		return
	var price := unit_price(id) * amount
	var swap := _swap_line(p, id)
	var extra := ""
	if not swap.is_empty():
		extra = " Cancels your %s order: you pay %s." % [_gear.display_name(StringName(String(swap["item"]))), Economy.format_cents(price - int(swap["paid"]))]
	_phone.confirm("Buy %s%s for %s? Arrives tomorrow in the box.%s" % ["%d " % amount if consumable else "", _gear.display_name(id), Economy.format_cents(price), extra],
		func() -> void:
			_qty.erase(id)
			_s.request(GameCommand.make(&"shop_buy", p, {"item": String(id), "amount": amount})))
