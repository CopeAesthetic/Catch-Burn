class_name DockScreen
extends Node
## The MVP dock stand-in screen (owned by Deliveries & Drop Box): The Guy (order strains),
## Jimmy's Quick Sell, and The Drop Box (drop the stringer, collect cash and deliveries).
## Layout per ADR-0011 (Proposed); uses the dock_menu input context.

var _s: Session
var _ev: EventHub
var _in: SettingsInput
var _dd: DeliveriesDropBox
var _eco: Economy
var _inv: InventoryStorage
var _cat: StrainCatalogue
var _shade: ShadeSweetSpots
var _fish: FishDB
var _menu: MenuScreen
var _mode: StringName = &""
var _player: int = 0


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, deliveries: DeliveriesDropBox,
		eco: Economy, inv: InventoryStorage, catalogue: StrainCatalogue, shade: ShadeSweetSpots, fish: FishDB) -> void:
	_s = session; _ev = events; _in = input; _dd = deliveries; _eco = eco; _inv = inv; _cat = catalogue; _shade = shade; _fish = fish
	var layer := CanvasLayer.new()
	layer.layer = UILayers.SCREENS
	add_child(layer)
	_menu = MenuScreen.new()
	layer.add_child(_menu)
	_menu.build(input, 1.0)
	_menu.closed.connect(close)
	frame.grid_changed.connect(_on_grid)
	_on_grid(frame.get_grid())
	deliveries.register_screen(open)
	events.cash_changed.connect(_refresh_on_cash)


func _on_grid(grid: RetroGrid) -> void:
	_menu.area = Rect2(grid.used_rect)


func open(p: int, mode: StringName) -> void:
	_player = p
	_mode = mode
	_in.set_context(&"dock_menu")
	_menu.reset_index()
	_refresh()


func close() -> void:
	_menu.visible = false
	_mode = &""
	_in.set_context(&"gameplay")


func _refresh_on_cash(_p: int, _c: int, _d: int, _r: StringName) -> void:
	if _menu.visible:
		_refresh()


func _refresh() -> void:
	var p := _player
	var opts: Array = []
	var body := "Cash: %s    Stringer: %d fish" % [Economy.format_cents(_eco.cash(p)), _inv.stringer(p).size()]
	if _mode == &"dock_stand":
		var buy := _dd.buyable(p, _shade.pond_id())
		var step := _eco.order_step_mg()
		for s: StringName in buy:
			var price := _eco.strain_price(s, step)
			opts.append({"label": "The Guy: %.0f g %s (%s) — %s" % [step / 1000.0, _cat.display_name(s), StrainCatalogue.TIER_NAMES[_cat.tier(s)], Economy.format_cents(price)],
				"action": _cmd.bind(&"order_strain", {"strain": String(s), "mg": step}), "enabled": _eco.can_afford(p, price)})
		if buy.is_empty():
			body += "\nThe Guy: \"Log all three Commons first, then we talk.\""
		var quick := 0
		for e: Dictionary in _inv.stringer(p):
			quick += _eco.quick_price(p, e["catch"])
		opts.append({"label": "Jimmy: Quick Sell stringer — %s (box pays more overnight)" % Economy.format_cents(quick),
			"action": _cmd.bind(&"quick_sell", {}), "enabled": not _inv.stringer(p).is_empty()})
		var orders := _dd.orders_for(p)
		if not orders.is_empty():
			body += "\nOn order: " + ", ".join(orders.map(func(o: Dictionary) -> String: return "%.1f g %s" % [int(o["mg"]) / 1000.0, _cat.display_name(StringName(o["strain"]))]))
		opts.append({"label": "Hang up", "action": close})
		_menu.show_menu("Dock Payphone", body, opts)
	else:
		var pend := _dd.pending_for(p)
		var payout: Dictionary = pend["payout"]
		var lines: PackedStringArray = []
		for l: Dictionary in payout["lines"]:
			lines.append("  %s %s%s" % [String(l["label"]) if l.has("label") else _fish.display_name(StringName(l["entry"])), Economy.format_cents(int(l["price"])), "" if bool(l["fresh"]) else " (spoiled)"])
		if not lines.is_empty():
			body += "\nJimmy paid:\n" + "\n".join(lines)
		for a: Dictionary in pend["arrivals"]:
			body += "\nDelivery: %.1f g %s" % [int(a["mg"]) / 1000.0, _cat.display_name(StringName(a["strain"]))]
		body += "\nIn the box to sell overnight: %d" % _dd.box_count()
		opts.append({"label": "Drop the stringer in the box (%d)" % _inv.stringer(p).size(), "action": _cmd.bind(&"drop_catches", {}), "enabled": not _inv.stringer(p).is_empty()})
		opts.append({"label": "Collect %s%s" % [Economy.format_cents(int(payout["total"])), " + deliveries" if not (pend["arrivals"] as Array).is_empty() else ""],
			"action": _cmd.bind(&"collect", {}), "enabled": _dd.has_pending(p)})
		opts.append({"label": "Close", "action": close})
		_menu.show_menu("The Drop Box", body, opts)


func _cmd(kind: StringName, args: Dictionary) -> void:
	_s.request(GameCommand.make(kind, _player, args))
	_refresh()


func tick(_delta: float) -> void:
	if _menu.visible:
		_menu.poll()
