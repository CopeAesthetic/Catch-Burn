extends SceneTree
## Deliveries & Drop Box run-and-observe (deliveries-drop-box.md Acceptance Criteria). Boots the real
## game (solo, skip_menu) and drives the box through Session commands and a real overnight:
## AC-1 (drops and seq), AC-2/3 (take-back, full stringer), AC-4 (the box keeps fish fresh), AC-5/11
## (payout lines tagged with the day, added across nights), AC-6 (a bad catch stays), AC-7 (arrivals),
## AC-9 (prompt Collect/Open, collect totals), AC-10 (reason payout, stale arrival refunded),
## AC-12 (one line per strain and form), AC-13 (cancel refund), AC-18 (save round trip, next seq),
## AC-21 (conservation across the scripted day). No screenshots: logic checks only.
## Saves go to user://test_saves_deliveries.
## Run: godot --path . -s res://tests/integration/deliveries/deliveries_capture.gd

const SAVES := "user://test_saves_deliveries"
const P := 0

var main: Main
var failures: PackedStringArray = []
var cash_log: Array = []   # [reason, delta]


func _initialize() -> void:
	SaveLoad.default_root = SAVES
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	main.skip_menu = true
	root.add_child(main)
	current_scene = main
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(cond: bool, what: String) -> void:
	print(("PASS " if cond else "FAIL ") + what)
	if not cond:
		failures.append(what)


func _wait_until(cond: Callable, max_frames: int) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await process_frame
	return cond.call()


func _catch(entry: String, rarity: String, ri: int, wf: float, fresh: bool = true) -> Dictionary:
	var c := CatchResult.new()
	c.entry = StringName(entry)
	c.rarity = StringName(rarity)
	c.rarity_index = ri
	c.pond = &"lil_puffin_pond"
	c.weight_lb = 1.0
	c.weight_fraction = wf
	return {"catch": c.to_dict(), "fresh": fresh}


func _cmd(kind: StringName, args: Dictionary = {}) -> void:
	main.session.request(GameCommand.make(kind, P, args))


func _clear_stringer() -> void:
	while not main.inventory.take_catch_at(P, 0).is_empty():
		pass


## AC-21's ledger: wallet + waiting cash + paid of pending lines and of arrived items.
func _ledger() -> int:
	var d := main.deliveries
	var pend := d.pending_for(P)
	var total := main.economy.cash(P) + int(pend["payout"]["total"]) + int(pend["payout"].get("refund", 0))
	for o: Dictionary in d.orders_for(P):
		total += int(o.get("paid", 0))
	for a: Dictionary in pend["arrivals"]:
		total += int(a.get("paid", 0))
	return total


func _overnight() -> void:
	var day0 := main.day.day_number
	main.day.start_overnight(&"bed")
	await _wait_until(func() -> bool: return main.day.day_number > day0 and main.input.context == &"gameplay", 2400)
	await _frames(10)


func _run() -> void:
	await _wait_until(func() -> bool: return main.input.context == &"gameplay", 600)
	await _frames(20)
	var d := main.deliveries
	var inv := main.inventory
	var eco := main.economy
	main.events.cash_changed.connect(func(p: int, _now: int, delta: int, reason: StringName) -> void:
		if p == P:
			cash_log.append([reason, delta]))
	_clear_stringer()

	# AC-1: one confirm drops the selection, seq 1 and 2 in order; the rest stays on the stringer.
	inv.put_catch(P, _catch("bluegill", "common", 0, 0.0))
	inv.put_catch(P, _catch("boot", "", 0, 0.0))
	inv.put_catch(P, _catch("pumpkinseed", "common", 0, 0.5))
	var seq0 := int(d._seq)
	_cmd(&"drop_catches", {"indices": [0, 1]})
	var boxed := d.boxed_for(P)
	_check(boxed.size() == 2 and inv.stringer(P).size() == 1, "AC-1 two dropped in one confirm, one left on the stringer")
	_check(boxed.size() == 2 and int(boxed[0]["seq"]) == seq0 + 1 and int(boxed[1]["seq"]) == seq0 + 2, "AC-1 seq rises by one per drop, in order")

	# AC-2/3: take back; a full stringer refuses and leaves the box unchanged.
	_cmd(&"take_back", {"seqs": [int(boxed[1]["seq"])]})
	_check(d.boxed_for(P).size() == 1 and inv.stringer(P).size() == 2, "AC-2 take-back returns the catch to the stringer")
	_cmd(&"drop_catches", {"indices": [1]})
	var re_seq := int(d.boxed_for(P)[1]["seq"])
	_check(re_seq == seq0 + 3, "AC-2 a re-dropped catch gets a new drop number")
	while inv.put_catch(P, _catch("bluegill", "common", 0, 0.1)):
		pass
	var box_before := d.boxed_for(P).size()
	_cmd(&"take_back", {"seqs": [re_seq]})
	_check(d.boxed_for(P).size() == box_before, "AC-2 a full stringer refuses the take-back, the box unchanged")
	_clear_stringer()
	# Empty the box for the overnight checks below (take everything back, then let it go).
	_cmd(&"take_back", {"seqs": d.boxed_for(P).map(func(b: Dictionary) -> int: return int(b["seq"]))})
	_check(d.box_count() == 0, "AC-3 a selection take-back returns every catch that fits")
	_clear_stringer()

	# Log the home pond's three Commons so The Guy has Reggie to sell (Strains rule 5).
	for e: String in ["pumpkinseed", "yellow_perch", "brown_bullhead"]:
		var lc := CatchResult.new()
		lc.entry = StringName(e)
		lc.rarity = &"common"
		lc.pond = &"lil_puffin_pond"
		lc.weight_lb = 1.0
		lc.weight_fraction = 0.4
		main.events.announce_fish_landed(P, lc)
	await _frames(4)
	_clear_stringer()

	# AC-12: ordering the same strain and form twice makes one line.
	var strains := d.buyable(P, main.shade.pond_id())
	_check(not strains.is_empty(), "The Guy has a strain to sell at the home pond")
	if strains.is_empty():
		_finish()
		return
	var s: StringName = strains[0]
	eco.add_cash(P, 1000000, &"test")
	var step := eco.order_step_mg()
	_cmd(&"order_strain", {"strain": String(s), "mg": step})
	_cmd(&"order_strain", {"strain": String(s), "mg": step})
	var lines := d.orders_for(P)
	_check(lines.size() == 1 and int(lines[0]["mg"]) == step * 2, "AC-12 a second order adds to the same line (%d line(s))" % lines.size())
	_check(lines.size() == 1 and int(lines[0]["paid"]) == eco.strain_price(s, step) * 2, "AC-12 the line's paid is the sum of both prices")

	# AC-13: cancel refunds every cent with reason refund; a second line to keep for delivery.
	var ledger0 := _ledger()
	var cash0 := eco.cash(P)
	var paid := int(lines[0]["paid"])
	_cmd(&"cancel_order", {"index": 0})
	_check(d.orders_for(P).is_empty() and eco.cash(P) == cash0 + paid, "AC-13 cancel refunds the whole line")
	_check(not cash_log.is_empty() and cash_log[-1][0] == &"refund", "AC-13 the refund's reason is refund")
	_check(_ledger() == ledger0, "AC-21 order + cancel leaves the ledger unchanged")
	_cmd(&"order_strain", {"strain": String(s), "mg": step})
	var conc := StrainCatalogue.kind_id(s, &"concentrate")
	_check(_ledger() == ledger0, "AC-21 an order leaves the ledger unchanged")

	# AC-6: a catch of rarity 7 stays in the box; AC-4: a stringer fish spoils, the boxed one does not.
	var bad := _catch("bluegill", "common", 7, 0.0)
	inv.put_catch(P, bad)
	_cmd(&"drop_catches", {"indices": [0]})
	inv.put_catch(P, _catch("pumpkinseed", "common", 0, 0.0))   # the valid one, boxed
	_cmd(&"drop_catches", {"indices": [0]})
	inv.put_catch(P, _catch("bluegill", "common", 0, 0.0))   # left out overnight
	_check(d.box_count() == 2, "two catches in the box before the overnight (one valid, one bad)")
	var q0: Dictionary = d._box_query(P, &"drop_box")
	_check(String(q0["verb"]).strip_edges() == "Open", "AC-9 nothing waiting: the prompt reads Open")
	var ledger1 := _ledger()
	await _overnight()
	var day1 := main.day.day_number
	var pend := d.pending_for(P)
	var plines: Array = pend["payout"]["lines"]
	_check(plines.size() == 1, "AC-5 the valid catch was paid (%d line(s))" % plines.size())
	_check(plines.size() == 1 and int(plines[0].get("day", -1)) == day1 - 1, "AC-5 each payout line carries the day it was paid")
	_check(plines.size() == 1 and bool(plines[0]["fresh"]), "AC-4 the boxed fish was fresh at step 2")
	var st := inv.stringer(P)
	_check(st.size() == 1 and not bool(st[0]["fresh"]), "AC-4 the stringer fish spoiled overnight")
	_check(d.box_count() == 1 and int(d.boxed_for(P)[0]["catch"]["rarity_index"]) == 7, "AC-6 the bad catch stays in the box with its seq")
	_check((pend["arrivals"] as Array).size() == 1 and int(pend["arrivals"][0]["mg"]) == step, "AC-7 the order arrived with its mg unchanged")
	_check(d.orders_for(P).is_empty(), "AC-7 no pending lines remain after step 3")
	var payout1 := int(pend["payout"]["total"])
	_check(_ledger() == ledger1 + payout1, "AC-21 step 2 raises the ledger by exactly the payout")
	var q1: Dictionary = d._box_query(P, &"drop_box")
	_check(String(q1["verb"]).strip_edges() == "Collect", "AC-9 something waiting: the prompt reads Collect")

	# AC-11: a second uncollected night adds its lines to the first, each with its day.
	_clear_stringer()
	_cmd(&"take_back", {"seqs": [int(d.boxed_for(P)[0]["seq"])]})   # take the bad catch home
	_clear_stringer()
	inv.put_catch(P, _catch("pumpkinseed", "common", 0, 0.5))
	_cmd(&"drop_catches", {"indices": [0]})
	await _overnight()
	plines = d.pending_for(P)["payout"]["lines"]
	_check(plines.size() == 2 and int(plines[0]["day"]) < int(plines[1]["day"]), "AC-11 the second night's line is added, tagged with its own day")

	# AC-10: a stale arrival is refunded at Collect; payout reason is payout.
	d._arrivals.append({"player": P, "strain": "no_such_strain", "mg": step, "paid": 777})
	var waiting := int(d.pending_for(P)["payout"]["total"])
	var home0 := inv.home_amount(P, "strain", String(s))
	var cash1 := eco.cash(P)
	cash_log.clear()
	_cmd(&"collect")
	_check(eco.cash(P) == cash1 + waiting + 777, "AC-10 collect pays the waiting total plus the stale arrival's refund")
	var reasons := cash_log.map(func(e: Array) -> StringName: return e[0])
	_check(reasons.has(&"payout") and reasons.has(&"refund"), "AC-10 reasons payout and refund (%s)" % str(reasons))
	_check(inv.home_amount(P, "strain", String(s)) == home0 + step, "AC-9 the arrived strain went home")
	_check(not d.has_pending(P), "AC-9 the waiting records are empty after collect")

	# AC-18: save round trip; the next drop continues the seq.
	inv.put_catch(P, _catch("bluegill", "common", 0, 0.2))
	_cmd(&"drop_catches", {"indices": [0]})
	_cmd(&"order_strain", {"strain": String(s), "mg": step})
	var plain: Dictionary = d._to_plain(P)
	var seq_saved := int(d._seq)
	d._new_game(P)
	_check(d.box_count() == 0, "new game empties the box")
	d._from_plain(P, plain)
	_check(d._to_plain(P) == plain, "AC-18 the section round-trips unchanged")
	inv.put_catch(P, _catch("bluegill", "common", 0, 0.3))
	_cmd(&"drop_catches", {"indices": [0]})
	_check(int(d.boxed_for(P)[-1]["seq"]) == seq_saved + 1, "AC-18 the next drop after a load gets the next seq")
	_check(conc != s, "the concentrate kind id differs from the flower id")

	_finish()


func _finish() -> void:
	print("RESULT: %d failures" % failures.size())
	for f in failures:
		print("  FAIL: ", f)
	quit(1 if failures.size() > 0 else 0)
