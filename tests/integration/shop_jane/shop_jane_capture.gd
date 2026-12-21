extends SceneTree
## Shop (Jane) run-and-observe: stock by logged rarity, one-of-each gear, the ladder swap, food and
## beer amounts with the line cap, cancel, and next-morning delivery through The Drop Box.
## Run: godot --path . -s res://tests/integration/shop_jane/shop_jane_capture.gd

const OUT := "res://production/qa/evidence/shop-jane-2026-12-20/"
const SAVES := "user://test_saves_shop"

var main: Main
var failures: PackedStringArray = []


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	SaveLoad.default_root = SAVES
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	main.skip_menu = true
	root.add_child(main)
	current_scene = main
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _shot(n: String) -> void:
	await _frames(4)
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + n + ".png"))
	print("shot: ", n)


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


func _buy(item: String, amount: int = 1) -> void:
	main.session.request(GameCommand.make(&"shop_buy", 0, {"item": item, "amount": amount}))


func _land(entry: String, rarity: String, ri: int) -> void:
	var c := CatchResult.new()
	c.entry = StringName(entry)
	c.rarity = StringName(rarity)
	c.rarity_index = ri
	c.pond = &"lil_puffin_pond"
	c.weight_lb = 1.0
	c.weight_fraction = 0.4
	main.events.announce_fish_landed(0, c)


func _run() -> void:
	await _wait_until(func() -> bool: return main.input.context == &"gameplay", 600)
	await _frames(30)
	var shop := main.shop
	var eco := main.economy
	var p := 0
	eco.add_cash(p, 100000, &"test")

	_check(shop.card_state(p, &"spincast_combo") == &"in_stock", "a Common rod is in stock from the start")
	_check(shop.card_state(p, &"grandpas_cane_pole") == &"owned", "the starting rod shows Owned")
	_check(shop.card_state(p, &"baitcaster") == &"locked", "a Rare rod is Locked with an empty log")
	_check(shop.card_state(p, &"beer") == &"in_stock", "beer is always in stock")
	_check(shop.card_state(p, &"lunchbox_cooler") == &"owned", "the owned Lunchbox shows Owned")
	main.phone.open(p, &"phone")
	main.phone._dial(&"jane")
	await _shot("01_jane_fishing_items")

	_buy("spincast_combo")
	_check(eco.cash(p) == 100000 - 2000, "a Common rod costs $20.00 (Formula 5)")
	_check(shop.card_state(p, &"spincast_combo") == &"on_order", "a bought item shows On order")
	_buy("spincast_combo")
	_check(eco.cash(p) == 98000, "gear is one of each: a second buy is refused and charges nothing")

	# Log an Uncommon and a Rare: stock opens and Jane texts.
	var unread := main.phone.unread_from(p, &"jane")
	_land("black_crappie", "uncommon", 1)
	_land("smallmouth_bass", "rare", 2)
	await _frames(2)
	_check(shop.card_state(p, &"baitcaster") == &"in_stock", "logging a Rare opens Rare stock")
	_check(main.phone.unread_from(p, &"jane") > unread, "Jane texts when new stock opens")

	# The ladder swap.
	_buy("hard_side_cooler")
	_check(eco.cash(p) == 98000 - 7200, "an Uncommon cooler costs $72.00 (kind_mult 1.2)")
	_buy("marine_cooler")
	_check(eco.cash(p) == 98000 - 18000, "the swap cancels the lower step and charges only the difference")
	var lines := main.deliveries.orders_for(p).map(func(o: Dictionary) -> String: return String(o.get("item", "")))
	_check(not lines.has("hard_side_cooler") and lines.has("marine_cooler"), "only the higher ladder step stays on order")
	_check(shop.card_state(p, &"hard_side_cooler") == &"outgrown", "a lower step reads You've got better")

	# Food and beer amounts.
	_buy("beer", 6)
	_check(eco.cash(p) == 80000 - 1200, "six beers cost $12.00")
	_buy("beer", 94)
	_check(eco.cash(p) == 78800, "a line past max_line_qty (99) is refused")
	_buy("frozen_burrito", 2)
	_check(eco.cash(p) == 78800 - 1150, "food is priced by its hunger and munchies (Frozen Burrito $5.75)")
	shop._tab[p] = 2
	main.phone.refresh()
	await _shot("02_jane_food_items")

	# Cancel the burritos.
	main.session.request(GameCommand.make(&"shop_cancel", p, {"item": "frozen_burrito"}))
	_check(eco.cash(p) == 78800, "cancel refunds the whole line")
	main.phone.close()

	# Overnight delivery and Collect all.
	main.day.start_overnight(&"bed")
	var ok := await _wait_until(func() -> bool: return main.day.day_number == 2 and main.input.context == &"gameplay", 900)
	_check(ok, "the overnight runs to day 2")
	_check(main.deliveries.has_pending(p), "the order waits in The Drop Box")
	_check(shop.card_state(p, &"spincast_combo") == &"in_box", "arrived gear reads In the box")
	main.session.request(GameCommand.make(&"collect", p, {}))
	_check(main.inventory.owns(p, &"spincast_combo") and main.inventory.owns(p, &"marine_cooler"), "Collect all delivers the gear")
	_check(main.inventory.beer(p) == 6, "Collect all puts the beer in the fridge")
	_check(main.inventory.stash_slots(p) == 9, "the Marine Cooler is used at once (best owned)")
	_check(shop.card_state(p, &"spincast_combo") == &"owned", "collected gear reads Owned")
	main.home_menus.open(p, &"tackle_box")
	await _shot("03_tackle_after_delivery")
	main.home_menus.close()

	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
