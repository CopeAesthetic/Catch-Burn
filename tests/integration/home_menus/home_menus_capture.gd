extends SceneTree
## Home & Dock Menus and Drunk run-and-observe: Smoke & Tackle equip, Stash and Pack (fallback and
## the usual), the fridge (eat, beer), the dresser, the look-only Map, The Drop Box (per-catch drop,
## take back), and a ten-beer blackout. Saves go to user://test_saves_home.
## Run: godot --path . -s res://tests/integration/home_menus/home_menus_capture.gd

const OUT := "res://production/qa/evidence/home-menus-2026-12-20/"
const SAVES := "user://test_saves_home"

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


func _key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = down
	main.input.handle_event(e)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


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


func _fake_catch(entry: String, rarity: String, ri: int, lb: float) -> Dictionary:
	var c := CatchResult.new()
	c.entry = StringName(entry)
	c.rarity = StringName(rarity)
	c.rarity_index = ri
	c.pond = &"lil_puffin_pond"
	c.weight_lb = lb
	c.weight_fraction = 0.5
	return {"catch": c.to_dict(), "fresh": true}


func _run() -> void:
	await _wait_until(func() -> bool: return main.input.context == &"gameplay", 600)
	await _frames(30)
	var hm := main.home_menus
	var inv := main.inventory
	var p := 0

	# Smoke & Tackle.
	inv.give_item(p, &"baitcaster")
	inv.give_item(p, &"spoon")
	inv.give_item(p, &"marine_cooler")
	hm.open(p, &"tackle_box")
	_check(main.input.context == &"dock_menu", "a home screen enters the Dock Menu context")
	_check(main.session.game_dt(1.0, p) > 0.0, "the clock keeps running under a home screen")
	await _shot("01_tackle_front")
	await _tap(KEY_ENTER)   # Rod slot
	_check(hm._page == &"rod", "choosing a slot opens its list")
	await _shot("02_tackle_rod_list")
	await _tap(KEY_DOWN)
	await _tap(KEY_ENTER)
	_check(inv.equipped(p, &"rod") == &"baitcaster", "choosing an item equips it at once")
	_check(inv.stash_slots(p) == 9, "the best owned Cooler is used (Marine Cooler, 9 slots)")
	await _shot("03_tackle_equipped")
	await _tap(KEY_ESCAPE)
	_check(not hm.is_open() and main.input.context == &"gameplay", "back from the first page closes the screen")

	# Stash and Pack (fallback).
	inv.add_weed_home(p, &"bluegill_dream", 20000)
	hm.open(p, &"cooler")
	await _shot("04_stash")
	await _tap(KEY_ENTER)   # Pack
	_check(hm._msg.begins_with("Packed"), "Pack fills the Cooler from home (fallback): " + hm._msg)
	_check(inv.cooler_amount(p, "strain", "bluegill_dream") > 0, "Pack moved weed into the Cooler")
	await _shot("05_stash_packed")
	# The usual: record at push-off, eat into it, Pack refills to it.
	main.events.announce_player_state_changed(p, &"boarding")
	var before := inv.cooler_amount(p, "strain", "bluegill_dream")
	inv.take_mg(p, &"bluegill_dream", 1500)
	await _frames(2)
	_check(hm.pack(p).begins_with("Packed 1.5 g"), "Pack the usual refills exactly what was used")
	_check(inv.cooler_amount(p, "strain", "bluegill_dream") == before, "the usual's target is the push-off amount")
	_check(hm.pack(p) == "Already packed", "a second Pack says Already packed")
	hm.close()

	# Fridge: eat, beer.
	inv.add_beer(p, 10)
	main.hunger._p[p]["hunger"] = 40.0
	hm.open(p, &"fridge")
	await _shot("06_fridge")
	var h0 := main.hunger.hunger(p)
	await _tap(KEY_ENTER)   # first food line
	_check(main.hunger.hunger(p) > h0, "Eat in the fridge refills Hunger")
	_check(main.hunger.drink(p), "a beer can be drunk from the fridge")
	_check(is_equal_approx(main.hunger.drunk(p), 10.0), "one beer is +10 Drunk")
	await _shot("07_fridge_after_beer")
	hm.close()

	# Dresser and Map.
	hm.open(p, &"dresser")
	await _shot("08_dresser")
	hm.close()
	hm.open(p, &"map")
	_check(hm._menu.get_options().size() == 5, "the Map lists the area's four ponds")
	await _shot("09_map")
	hm.close()

	# The Drop Box: per-catch drop and take back.
	inv.put_catch(p, _fake_catch("pumpkinseed", "common", 0, 0.42))
	inv.put_catch(p, _fake_catch("smallmouth_bass", "rare", 2, 3.1))
	inv.put_catch(p, _fake_catch("yellow_perch", "common", 0, 0.8))
	hm.open(p, &"drop_box")
	_check(hm._page == &"drop", "with nothing waiting the box opens on Drop")
	await _tap(KEY_DOWN)
	await _tap(KEY_ENTER)   # toggle the bass
	await _shot("10_drop_select")
	hm._drop()
	await _frames(4)
	_check(main.deliveries.boxed_for(p).size() == 1 and inv.stringer(p).size() == 2, "Drop boxes only the selected catch")
	await _tap(KEY_RIGHT)
	_check(hm._page == &"in_box", "Right switches to In the box")
	await _tap(KEY_ENTER)   # select the boxed bass
	await _shot("11_in_the_box")
	hm._take_back()
	await _frames(4)
	_check(main.deliveries.boxed_for(p).is_empty() and inv.stringer(p).size() == 3, "Take back returns the catch to the stringer")
	hm.close()

	# Ten beers: the blackout.
	hm.open(p, &"fridge")
	var cash := main.economy.cash(p)
	for i in 9:
		main.hunger.drink(p)
	_check(not hm.is_open(), "the tenth beer's blackout force-closes the fridge")
	_check(inv.stringer(p).is_empty() and inv.cooler(p).is_empty(), "the blackout empties the stringer and the Cooler")
	_check(inv.dresser(p).size() > 0 and inv.owns(p, &"baitcaster") and main.economy.cash(p) == cash, "the blackout keeps home, gear and cash")
	_check(is_equal_approx(main.hunger.drunk(p), 0.0), "Drunk is 0 after the blackout")
	var day := main.day.day_number
	var woke := await _wait_until(func() -> bool: return main.input.context == &"gameplay" and not main.day.is_handover_running(), 600)
	_check(woke, "the player wakes in bed after the blackout")
	_check(main.day.day_number == day, "a blackout starts no new day")
	await _frames(20)
	await _shot("12_after_blackout")

	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
