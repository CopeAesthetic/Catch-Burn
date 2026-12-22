class_name DeliveriesDropBox
extends Node
## Deliveries & Drop Box (Feature). The Drop Box world section: catches dropped to sell overnight,
## strain orders from The Guy, payouts and arrivals waiting to be collected. Overnight step 2 pays
## (through Economy.price_box), step 3 delivers. Also owns the MVP dock stand-in screen's logic.

var _session: Session
var _events: EventHub
var _inv: InventoryStorage
var _eco: Economy
var _cat: StrainCatalogue
var _strains: StrainsUnlockChain
var _day: DayNightSleep
var _box: Array = []        # {dropper, catch, fresh, seq}
var _orders: Array = []     # {player, strain, mg}
var _payouts: Dictionary = {}  # player String -> {lines, total}
var _arrivals: Array = []   # {player, strain, mg}
var _seq: int = 0
var _open_screen: Callable  # (player: int, mode: StringName) -> void, registered by the screen
var _open_box_screen: Callable  # (player: int) -> void, Home & Dock Menus' Drop Box screen


func setup(session: Session, events: EventHub, inv: InventoryStorage, eco: Economy, catalogue: StrainCatalogue,
		strains: StrainsUnlockChain, interaction: Interaction, day: DayNightSleep, save: SaveRegistry) -> void:
	_session = session
	_events = events
	_inv = inv
	_eco = eco
	_cat = catalogue
	_strains = strains
	_day = day
	day.register_overnight_step(2, _overnight_payout)
	day.register_overnight_step(3, _overnight_deliver)
	interaction.register_owner(&"drop_box", _box_query, _box_use)
	interaction.register_owner(&"dock_stand", _stand_query, _stand_use)
	for kind: StringName in [&"drop_catches", &"order_strain", &"cancel_order", &"collect", &"quick_sell", &"take_back", &"appraise"]:
		session.register_command(kind, _on_command)
	var def := SectionDef.new()
	def.name = &"drop_box"
	def.scope = SectionDef.Scope.WORLD
	def.to_plain = _to_plain
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 102400
	save.register_section(def)


## The stand-in screen registers how it opens (Presentation is built later).
func register_screen(opener: Callable) -> void:
	_open_screen = opener


## Home & Dock Menus registers its Drop Box screen (it replaces the stand-in's box page).
func register_box_screen(opener: Callable) -> void:
	_open_box_screen = opener


## Adds a shop line (Shop (Jane) rule 7): gear one each; food and beer grow an existing line.
## Line: {item, kind ("gear"/"food"/"beer"), amount, paid}.
func add_item_line(p: int, line: Dictionary) -> void:
	if line["kind"] != "gear":
		for o: Dictionary in _orders:
			if int(o["player"]) == p and o.get("item", "") == line["item"]:
				o["amount"] = int(o["amount"]) + int(line["amount"])
				o["paid"] = int(o["paid"]) + int(line["paid"])
				return
	var rec := line.duplicate()
	rec["player"] = p
	_orders.append(rec)


## Rule 10 / AC-12: one pending line per player, strain and form (the form is part of the kind
## id, "<strain>@c" for concentrate); ordering again adds the amount and the price paid to it.
func _add_strain_line(p: int, strain: StringName, mg: int, paid: int) -> void:
	for o: Dictionary in _orders:
		if int(o["player"]) == p and String(o.get("strain", "")) == String(strain):
			o["mg"] = int(o["mg"]) + mg
			o["paid"] = int(o.get("paid", 0)) + paid
			return
	_orders.append({"player": p, "strain": String(strain), "mg": mg, "paid": paid})


## Cancels [param p]'s line for [param item] with a full refund; returns the refund (0 if none).
func cancel_item_line(p: int, item: String) -> int:
	for o: Dictionary in _orders:
		if int(o["player"]) == p and o.get("item", "") == item:
			_orders.erase(o)
			var refund := int(o.get("paid", 0))
			if refund > 0:
				_eco.add_cash(p, refund, &"refund")
			return refund
	return 0


## Arrived, uncollected shop items for [param p].
func arrived_items(p: int) -> Array:
	return _arrivals.filter(func(a: Dictionary) -> bool: return int(a["player"]) == p and a.has("item"))


## This player's boxed catches, in drop order: {dropper, catch, fresh, seq}.
func boxed_for(p: int) -> Array:
	return _box.filter(func(b: Dictionary) -> bool: return int(b["dropper"]) == p)


func _new_game(_p: int) -> void:
	_box = []
	_orders = []
	_payouts = {}
	_arrivals = []
	_seq = 0


# --- Queries for the screen ------------------------------------------------------------

func box_count() -> int:
	return _box.size()


func orders_for(p: int) -> Array:
	return _orders.filter(func(o: Dictionary) -> bool: return int(o["player"]) == p)


func pending_for(p: int) -> Dictionary:
	var arrivals := _arrivals.filter(func(a: Dictionary) -> bool: return int(a["player"]) == p)
	return {"payout": _payouts.get(str(p), {"lines": [], "total": 0}), "arrivals": arrivals}


func has_pending(p: int) -> bool:
	var d := pending_for(p)
	return int(d["payout"]["total"]) + int(d["payout"].get("refund", 0)) > 0 or not (d["arrivals"] as Array).is_empty()


## Strains The Guy will sell [param p] at [param pond].
func buyable(p: int, pond: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for t in [1, 2, 3]:
		var s := _cat.of_pond(pond, t)
		if s != &"" and _strains.can_buy(p, s):
			out.append(s)
	return out


# --- Commands (host-side handlers) -----------------------------------------------------

func _on_command(c: GameCommand) -> void:
	var p := c.player
	match c.kind:
		&"drop_catches":
			var n := 0
			var picked: Array = []
			if c.args.has("indices"):
				var idx: Array = (c.args["indices"] as Array).duplicate()
				idx.sort()
				idx.reverse()
				for i: Variant in idx:
					var e0 := _inv.take_catch_at(p, int(i))
					if not e0.is_empty():
						picked.push_front(e0)
			else:
				picked = _inv.take_all_catches(p)
			for e: Dictionary in picked:
				_seq += 1
				_box.append({"dropper": p, "catch": e["catch"], "fresh": bool(e["fresh"]), "seq": _seq})
				n += 1
			_events.announce_message_posted(p, "Dropped %d in the box. Jimmy pays overnight." % n if n > 0 else "Nothing on the stringer.")
		&"take_back":
			var seqs: Array = c.args.get("seqs", [])
			var back := 0
			var full := false
			for b: Dictionary in _box.duplicate():
				if int(b["dropper"]) != p or not seqs.has(int(b["seq"])):
					continue
				if not _inv.put_catch(p, {"catch": b["catch"], "fresh": bool(b["fresh"])}):
					full = true
					break
				_box.erase(b)
				back += 1
			if full:
				_events.announce_message_posted(p, "Stringer full" + (" (took back %d)." % back if back > 0 else "."))
			elif back > 0:
				_events.announce_message_posted(p, "Took back %d." % back)
		&"order_strain":
			var strain := StringName(String(c.args["strain"]))
			var mg := int(c.args["mg"])
			if not _strains.can_buy(p, strain):
				_events.announce_message_posted(p, "The Guy: \"Can't get you that yet.\"")
				return
			var price := _eco.strain_price(strain, mg)
			if _eco.spend(p, price, &"order"):
				_add_strain_line(p, strain, mg, price)
				_events.announce_message_posted(p, "Ordered %.1f g %s. Arrives after you sleep." % [mg / 1000.0, _cat.display_name(strain)])
			else:
				_events.announce_message_posted(p, "Not enough cash for that.")
		&"collect":
			var payout: Dictionary = _payouts.get(str(p), {"lines": [], "total": 0})
			var refund := int(payout.get("refund", 0))
			if int(payout["total"]) > 0:
				_eco.add_cash(p, int(payout["total"]), &"payout")
			_payouts.erase(str(p))
			var got := 0
			var keep: Array = []
			for a: Dictionary in _arrivals:
				if int(a["player"]) != p:
					keep.append(a)
					continue
				if a.has("strain") and not _cat.is_strain(StringName(String(a["strain"]))):
					refund += int(a.get("paid", 0))   # AC-10: an arrival the data no longer has
					continue
				if a.has("strain"):
					_inv.add_weed_home(p, StringName(a["strain"]), int(a["mg"]))
					_events.announce_item_received(p, StringName(a["strain"]))
				else:
					var id := StringName(String(a["item"]))
					match String(a.get("kind", "gear")):
						"gear":
							_inv.give_item(p, id)
						"beer":
							_inv.add_beer(p, int(a["amount"]))
						_:
							_inv.add_food_home(p, id, int(a["amount"]))
					_events.announce_item_received(p, id)
				got += 1
			_arrivals = keep
			if refund > 0:
				_eco.add_cash(p, refund, &"refund")
			var total := int(payout["total"]) + refund
			_events.announce_message_posted(p, "Collected %s%s." % [Economy.format_cents(total), " and %d delivery(s)" % got if got > 0 else ""])
		&"cancel_order":
			var oi := int(c.args.get("index", -1))
			var mine := orders_for(p)
			if oi < 0 or oi >= mine.size():
				_events.announce_message_posted(p, "Too late, it's on its way.")
				return
			var o: Dictionary = mine[oi]
			_orders.erase(o)
			var refund := int(o.get("paid", 0))
			if refund == 0 and o.has("strain"):
				refund = _eco.strain_price(StringName(String(o["strain"])), int(o["mg"]))
			if refund > 0:
				_eco.add_cash(p, refund, &"refund")
			_events.announce_message_posted(p, "Cancelled. Refunded %s." % Economy.format_cents(refund))
		&"appraise":
			var ai := int(c.args.get("index", -1))
			var st: Array = _inv.stringer(p)
			if ai < 0 or ai >= st.size() or not Economy.can_appraise(st[ai]):
				_events.announce_message_posted(p, "Can't appraise that one.")
				return
			var fee := _eco.appraise_fee(int(st[ai]["catch"].get("rarity_index", 0)))
			if not _eco.spend(p, fee, &"appraise"):
				_events.announce_message_posted(p, "Not enough cash.")
				return
			st[ai]["catch"]["appraised"] = true
			_events.announce_stash_changed(p)
			_events.announce_message_posted(p, "Jimmy: \"That one'll fetch %s in the box.\"" % Economy.format_cents(_eco.full_price(p, st[ai]["catch"])))
		&"quick_sell":
			var sell: Array = []
			if c.args.has("indices"):
				var idx: Array = (c.args["indices"] as Array).duplicate()
				idx.sort()
				idx.reverse()
				for i: Variant in idx:
					var e1 := _inv.take_catch_at(p, int(i))
					if not e1.is_empty():
						sell.push_front(e1)
			else:
				sell = _inv.take_all_catches(p)
			var paid := _eco.quick_sell(p, sell)
			for e2: Dictionary in sell:
				if not Economy.sellable(e2["catch"]):
					_inv.put_catch(p, e2)   # Economy AC-4: a refused catch stays on the stringer
			_events.announce_message_posted(p, "Jimmy: Quick Sell paid %s." % Economy.format_cents(paid) if paid > 0 else "Nothing to sell.")


# --- Overnight steps -------------------------------------------------------------------

func _overnight_payout() -> void:
	_box.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["seq"]) < int(b["seq"]))
	var result := _eco.price_box(_box)
	var day := _day.day_number if _day != null else 0
	for p: int in result:
		var cur: Dictionary = _payouts.get(str(p), {"lines": [], "total": 0})
		for l: Dictionary in result[p]["lines"]:
			var tagged := l.duplicate()
			tagged["day"] = day   # rule 5: each line is tagged with the day it was paid
			cur["lines"].append(tagged)
		cur["total"] = int(cur["total"]) + int(result[p]["total"])
		_payouts[str(p)] = cur
	# Conservation rule 3: a catch Economy refused to price stays in the box.
	_box = _box.filter(func(b: Dictionary) -> bool: return not Economy.sellable(b["catch"]))


func _overnight_deliver() -> void:
	for o: Dictionary in _orders:
		if o.has("strain") and not _cat.is_strain(StringName(String(o["strain"]))):
			_add_refund_line(int(o["player"]), o)   # Edge Cases / AC-19: cannot arrive
		else:
			_arrivals.append(o)
	_orders.clear()


## A refund line on the player's waiting payout (rule 8): paid at Collect with reason "refund".
func _add_refund_line(p: int, o: Dictionary) -> void:
	push_warning("Deliveries: %s is no longer in the data; refunded" % o.get("strain", o.get("item", "?")))
	var cur: Dictionary = _payouts.get(str(p), {"lines": [], "total": 0})
	var paid := int(o.get("paid", 0))
	cur["lines"].append({"entry": String(o.get("strain", o.get("item", ""))), "label": "Refund", "price": paid, "fresh": true, "refund": true,
		"day": _day.day_number if _day != null else 0})
	cur["refund"] = int(cur.get("refund", 0)) + paid
	_payouts[str(p)] = cur


# --- Interactables ---------------------------------------------------------------------

func _box_query(p: int, _id: StringName) -> Dictionary:
	# Rule 8 / AC-9: "Collect" while this player has something waiting, "Open" otherwise.
	return {"usable": true, "verb": "Collect " if has_pending(p) else "Open ", "label": "The Drop Box"}


func _box_use(p: int, _id: StringName) -> void:
	if _open_box_screen.is_valid():
		_open_box_screen.call(p)
	elif _open_screen.is_valid():
		_open_screen.call(p, &"drop_box")


func _stand_query(_p: int, _id: StringName) -> Dictionary:
	return {"usable": true, "verb": "Call ", "label": "The Guy & Jimmy"}


func _stand_use(p: int, _id: StringName) -> void:
	if _open_screen.is_valid():
		_open_screen.call(p, &"dock_stand")


# --- Save section ----------------------------------------------------------------------

func _to_plain(_p: int) -> Dictionary:
	return {"box": _box.duplicate(true), "orders": _orders.duplicate(true), "payouts": _payouts.duplicate(true),
		"arrivals": _arrivals.duplicate(true), "seq": _seq}


func _from_plain(_p: int, d: Dictionary) -> Error:
	_box = (d.get("box", []) as Array).duplicate(true)
	_orders = (d.get("orders", []) as Array).duplicate(true)
	_payouts = (d.get("payouts", {}) as Dictionary).duplicate(true)
	_arrivals = (d.get("arrivals", []) as Array).duplicate(true)
	_seq = int(d.get("seq", 0))
	return OK
