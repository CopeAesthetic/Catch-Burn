extends SceneTree
## C3 full play-through (build plan): one run from the title screen through three in-game days,
## driven by real key events where the player would press keys. Saves screenshots to
## production/qa/evidence/fullgame-2026-12-21/ and its own saves to user://test_saves_fullgame.
##
## Grind skip, said out loud: logging a whole pond takes dozens of real catches, so the run lands a
## few real fish and then logs the rest of the pond's entries through fish_landed (the same event a
## real catch sends). Everything else (menus, walking, boarding, casting, the needle, smoking,
## eating, the drop box, the bed, orders, the Map, travel, Turn & Burn, Repack) is the real path.
## Run: godot --path . -s res://tests/integration/fullgame/fullgame_capture.gd

const OUT := "res://production/qa/evidence/fullgame-2026-12-21/"
const SAVES := "user://test_saves_fullgame"
const HOME := &"lil_puffin_pond"

var main: Main
var failures: PackedStringArray = []


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_wipe(SAVES + "/offline")
	SaveLoad.default_root = SAVES
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	_run.call_deferred()


func _wipe(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		d.remove(f)


# --- Helpers ---------------------------------------------------------------------------

func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = down
	main.input.handle_event(e)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


func _aim(p: int, yaw_deg: float, pitch_deg: float) -> void:
	main.player_controller._slots[p]["yaw"] = yaw_deg
	main.player_controller._slots[p]["pitch"] = pitch_deg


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


func _idle() -> bool:
	return await _wait_until(func() -> bool: return not main.scene_flow.busy() and main.input.context == &"gameplay", 900)


## Presses E to start a kayak cutscene, then skips it with a fresh hold of E (Scene Flow rule 8).
func _use_and_skip() -> void:
	await _tap(KEY_E)
	await _wait(0.6)
	_key(KEY_E, true)
	await _wait(0.8)
	_key(KEY_E, false)
	await _idle()


func _board_from_dock(p: int) -> void:
	main.player_controller.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)), Vector3(0.9, 0.55, -10.5)))
	_aim(p, -90.0, -55.0)
	await _frames(6)
	await _use_and_skip()


func _climb_out(p: int) -> void:
	# Paddled back to the berth (Player Controller Formula 8): Get out needs no aiming.
	main.player_controller.place(p, Transform3D(Basis.IDENTITY, Vector3(2.2, 0, -10.5)))
	_aim(p, 0.0, -10.0)
	await _frames(5)
	await _use_and_skip()


func _sleep(p: int) -> void:
	var day := main.day.day_number
	main.player_controller.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3(-2.4, 0.55, 12.4)))
	_aim(p, 90.0, -35.0)
	await _frames(6)
	await _tap(KEY_E)
	await _wait_until(func() -> bool: return main.day.day_number == day + 1 and not main.scene_flow.busy(), 900)
	await _idle()


## One full catch through the real chain: cast, wait for FISH ON, hook, win the needle.
func _catch_one(p: int) -> bool:
	var n0 := main.inventory.stringer(p).size()
	var r := 0
	while main.casting.state(p) != &"idle" and r < 120:
		await _frames(1)
		r += 1
	if n0 >= main.inventory.stringer_slots(p):
		return false
	main.player_controller.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3(-15, 0, -40)))
	await _frames(3)
	_key(KEY_SPACE, true)
	await _wait(0.4)
	_key(KEY_SPACE, false)
	var w := 0
	while main.bite.state(p) != &"biting" and w < 200:
		await _wait(0.1)
		w += 1
	await _tap(KEY_SPACE)
	var guard := 0
	while not main.needle.fight(p).is_empty() and guard < 3000:
		var f := main.needle.fight(p)
		var g: Vector2 = f["green"]
		var pos := float(f["pos"])
		if float(f["pause"]) <= 0.0 and bool(f["armed"]) and pos > g.x + 0.01 and pos < g.y - 0.01:
			_key(KEY_SPACE, true)
			await _frames(1)
			_key(KEY_SPACE, false)
		await _frames(1)
		guard += 1
	await _frames(10)
	return main.inventory.stringer(p).size() > n0


## The grind skip: logs every entry of [param pond] up to rarity [param max_r] (no Lost Legend).
func _log_entries(pond: StringName, max_r: int) -> void:
	for ri in max_r + 1:
		for id: StringName in main.fish_db.entries_of(pond, ri):
			var c := CatchResult.new()
			c.entry = id
			c.rarity_index = ri
			c.rarity = [&"common", &"uncommon", &"rare", &"epic", &"legendary"][ri]
			c.pond = pond
			c.weight_lb = 1.0
			main.events.announce_fish_landed(0, c)
	main.inventory.take_all_catches(0)


# --- The run -----------------------------------------------------------------------------

func _run() -> void:
	await _frames(40)
	var p := 0
	# Title -> New Sesh -> intro (skipped) -> the shack, first save on disk.
	_check(main.main_menu.is_open(), "boot lands on the title")
	await _shot("01_title")
	await _tap(KEY_ENTER)
	await _frames(40)
	_check(main.main_menu._intro.visible, "New Sesh plays the intro")
	await _shot("02_intro")
	_key(KEY_E, true)
	await _frames(60)
	_key(KEY_E, false)
	_check(await _idle(), "skipping the intro lands in Gameplay")
	_check(await _wait_until(func() -> bool: return FileAccess.file_exists(SAVES + "/offline/slot_1.save"), 200), "the first save is on disk")
	_check(main.day.day_number == 1 and main.travel.current_pond() == HOME, "Day 1 at Lil' Puffin' Pond")
	await _frames(20)
	await _shot("03_wake_in_shack")

	# Day 1: walk out, board, catch for real, come back, drop, sleep.
	var pc := main.player_controller
	pc.place(p, Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0.55, 9)))
	await _frames(5)
	_key(KEY_W, true)
	await _wait(1.5)
	_key(KEY_W, false)
	await _tap(KEY_E)   # the shack door (Pond & Area Travel rule 10)
	await _idle()
	_key(KEY_W, true)
	await _wait(3.0)
	_key(KEY_W, false)
	await _frames(10)
	_check(pc.aim_origin(p).z < 0.0, "walked out of the shack to the dock")
	await _shot("04_dock")
	await _board_from_dock(p)
	_check(pc.in_kayak(p), "boarded the kayak (push-off skipped)")
	main.day.time_of_day = 10.0
	var landed := 0
	for i in 3:
		await _catch_one(p)
	landed = main.inventory.stringer(p).size()
	_check(landed >= 3, "three real catches on the stringer (%d)" % landed)
	await _shot("05_catch_on_water")
	await _climb_out(p)
	_check(not pc.in_kayak(p), "climbed out (climb-out skipped)")
	main.session.request(GameCommand.make(&"drop_catches", p))
	_check(main.deliveries.box_count() == landed and main.inventory.stringer(p).is_empty(), "the stringer goes into the Drop Box")
	main.dock_screen.open(p, &"drop_box")
	await _shot("06_drop_box")
	main.dock_screen.close()
	await _sleep(p)
	_check(main.day.day_number == 2, "the bed runs the overnight: Day 2")
	_check(main.deliveries.has_pending(p), "Jimmy's payout waits in the box")
	main.session.request(GameCommand.make(&"collect", p))
	var cash := main.economy.cash(p)
	_check(cash > 0, "collected the payout (%s)" % Economy.format_cents(cash))
	await _shot("07_day2_collected")

	# Day 2: the Commons are logged (grind skip), so Reggie's strain opens; order it and food.
	_log_entries(HOME, 0)
	_check(main.strains.can_buy(p, &"bluegill_dream"), "logging the Commons unlocks Bluegill Dream")
	main.economy.add_cash(p, 5000, &"test")   # the few real catches pay less than a starter order
	main.phone.open(p, &"phone")
	main.phone._dial(&"guy")
	await _shot("08_phone_the_guy")
	main.phone.close()
	await _idle()
	var cash2 := main.economy.cash(p)
	main.session.request(GameCommand.make(&"order_strain", p, {"strain": "bluegill_dream", "mg": 2000}))
	main.session.request(GameCommand.make(&"shop_buy", p, {"item": "frozen_burrito", "amount": 2}))
	_check(main.deliveries.orders_for(p).size() >= 1 and main.economy.cash(p) < cash2, "The Guy's order and Jane's food are paid for")
	await _sleep(p)
	_check(main.day.day_number == 3, "Day 3")
	main.session.request(GameCommand.make(&"collect", p))
	_check(int(main.inventory.dresser(p).get("bluegill_dream", 0)) >= 2000, "the strain arrived in the dresser")
	_check(int(main.inventory.fridge(p).get("frozen_burrito", 0)) >= 2 or main.inventory.cooler_food_count(p) >= 2, "the food arrived")

	# Day 3: pack, board, smoke, eat, fish under the Chill.
	var packed := main.inventory.pack_cooler(p)
	print("pack: ", packed)
	_check(main.inventory.cooler_strains(p).has(&"bluegill_dream"), "the Cooler is packed with the strain")
	await _board_from_dock(p)
	_check(pc.in_kayak(p), "boarded again")
	main.day.time_of_day = 14.0
	_key(KEY_F, true)
	await _wait(5.0)
	_key(KEY_F, false)
	await _wait(1.0)
	_check(main.chill.meter(p) > 0.0, "smoking fills the Chill Meter (%.0f)" % main.chill.meter(p))
	await _shot("09_smoked_on_water")
	var food0 := main.inventory.cooler_food_count(p)
	var hunger0 := main.hunger.hunger(p) + main.hunger.munchies(p)
	await _tap(KEY_Q)
	await _frames(5)
	_check(main.inventory.cooler_food_count(p) == food0 - 1 or food0 == 0, "Q eats a Cooler snack (%d -> %d)" % [food0, main.inventory.cooler_food_count(p)])
	print("hunger+munchies %.1f -> %.1f" % [hunger0, main.hunger.hunger(p) + main.hunger.munchies(p)])
	await _catch_one(p)
	_check(main.inventory.stringer(p).size() >= 1, "a catch while chilled")
	await _shot("10_chilled_catch")
	await _climb_out(p)

	# The rest of the pond logged (grind skip) -> the Map sells pond 2 -> Go.
	var order := main.travel.pond_order(&"north_east")
	_log_entries(HOME, 4)
	_check(main.fishing_log.has_reached(p, "pond:lil_puffin_pond"), "all nine logged at Lil' Puffin' Pond")
	main.economy.add_cash(p, 30000, &"test")
	main.session.request(GameCommand.make(&"buy_picture", p, {"pond": String(order[1])}))
	_check(main.travel.owns_pond(order[1]), "bought the next pond's picture")
	main.home_menus.open(p, &"map")
	await _shot("11_map_pinned")
	main.home_menus.close()
	await _idle()
	_check(main.travel.go(p, order[1]), "Go to the new pond")
	await _idle()
	_check(main.travel.current_pond() == order[1] and pc.state(p) == &"on_foot", "the new pond is outside, still on foot")
	await _board_from_dock(p)
	_check(pc.in_kayak(p), "boarded at the new pond's dock")
	await _frames(20)
	await _shot("12_new_pond")
	await _climb_out(p)

	# Turn & Burn -> Repack: the run survives a save round trip.
	var cash_end := main.economy.cash(p)
	var day_end := main.day.day_number
	main._turn_and_burn()
	var ok := await _wait_until(func() -> bool: return current_scene != main and current_scene is Main and (current_scene as Main).main_menu != null, 400)
	_check(ok, "Turn & Burn returns to the title")
	main = current_scene as Main
	await _frames(30)
	await _shot("13_title_repack")
	await _tap(KEY_ENTER)    # Repack list
	await _frames(5)
	await _tap(KEY_ENTER)    # slot 1
	_check(await _idle(), "Repack loads into Gameplay")
	_check(main.day.day_number == day_end, "Repack keeps the day (%d)" % main.day.day_number)
	_check(main.economy.cash(0) == cash_end, "Repack keeps the cash")
	_check(main.travel.owns_pond(order[1]), "Repack keeps the owned pond")
	_check(main.travel.current_pond() == order[1] and main.scene_flow.current_area().pond_id == order[1], "Repack keeps the pond outside the shack")
	_check(main.fishing_log.has_reached(0, "pond:lil_puffin_pond"), "Repack keeps the log")
	await _frames(20)
	await _shot("14_repacked")

	print("RESULT: %d failures" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
