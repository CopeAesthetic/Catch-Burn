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
var _box: Array = []        # {dropper, catch, fresh, seq}
var _orders: Array = []     # {player, strain, mg}
var _payouts: Dictionary = {}  # player String -> {lines, total}
var _arrivals: Array = []   # {player, strain, mg}
var _seq: int = 0
var _open_screen: Callable  # (player: int, mode: StringName) -> void, registered by the screen


func setup(session: Session, events: EventHub, inv: InventoryStorage, eco: Economy, catalogue: StrainCatalogue,
		strains: StrainsUnlockChain, interaction: Interaction, day: DayNightSleep, save: SaveRegistry) -> void:
	_session = session
	_events = events
	_inv = inv
	_eco = eco
	_cat = catalogue
	_strains = strains
	day.register_overnight_step(2, _overnight_payout)
	day.register_overnight_step(3, _overnight_deliver)
	interaction.register_owner(&"drop_box", _box_query, _box_use)
	interaction.register_owner(&"dock_stand", _stand_query, _stand_use)
	for kind: StringName in [&"drop_catches", &"order_strain", &"cancel_order", &"collect", &"quick_sell"]:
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
	return int(d["payout"]["total"]) > 0 or not (d["arrivals"] as Array).is_empty()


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
			for e: Dictionary in _inv.take_all_catches(p):
				_seq += 1
				_box.append({"dropper": p, "catch": e["catch"], "fresh": bool(e["fresh"]), "seq": _seq})
				n += 1
			_events.announce_message_posted(p, "Dropped %d in the box. Jimmy pays overnight." % n if n > 0 else "Nothing on the stringer.")
		&"order_strain":
			var strain := StringName(String(c.args["strain"]))
			var mg := int(c.args["mg"])
			if not _strains.can_buy(p, strain):
				_events.announce_message_posted(p, "The Guy: \"Can't get you that yet.\"")
				return
			var price := _eco.strain_price(strain, mg)
			if _eco.spend(p, price, &"order"):
				_orders.append({"player": p, "strain": String(strain), "mg": mg})
				_events.announce_message_posted(p, "Ordered %.1f g %s. Arrives after you sleep." % [mg / 1000.0, _cat.display_name(strain)])
			else:
				_events.announce_message_posted(p, "Not enough cash for that.")
		&"collect":
			var payout: Dictionary = _payouts.get(str(p), {"lines": [], "total": 0})
			var total := int(payout["total"])
			if total > 0:
				_eco.add_cash(p, total, &"drop_box")
			_payouts.erase(str(p))
			var got := 0
			var keep: Array = []
			for a: Dictionary in _arrivals:
				if int(a["player"]) == p:
					_inv.add_weed_home(p, StringName(a["strain"]), int(a["mg"]))
					_events.announce_item_received(p, StringName(a["strain"]))
					got += 1
				else:
					keep.append(a)
			_arrivals = keep
			_events.announce_message_posted(p, "Collected %s%s." % [Economy.format_cents(total), " and %d delivery(s) (in the dresser)" % got if got > 0 else ""])
		&"quick_sell":
			var paid := _eco.quick_sell(p, _inv.take_all_catches(p))
			_events.announce_message_posted(p, "Jimmy: Quick Sell paid %s." % Economy.format_cents(paid) if paid > 0 else "Nothing to sell.")


# --- Overnight steps -------------------------------------------------------------------

func _overnight_payout() -> void:
	_box.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["seq"]) < int(b["seq"]))
	var result := _eco.price_box(_box)
	for p: int in result:
		var cur: Dictionary = _payouts.get(str(p), {"lines": [], "total": 0})
		cur["lines"].append_array(result[p]["lines"])
		cur["total"] = int(cur["total"]) + int(result[p]["total"])
		_payouts[str(p)] = cur
	_box.clear()


func _overnight_deliver() -> void:
	_arrivals.append_array(_orders)
	_orders.clear()


# --- Interactables ---------------------------------------------------------------------

func _box_query(p: int, _id: StringName) -> Dictionary:
	return {"usable": true, "verb": "Open ", "label": "The Drop Box" + (" (!)" if has_pending(p) else "")}


func _box_use(p: int, _id: StringName) -> void:
	if _open_screen.is_valid():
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
