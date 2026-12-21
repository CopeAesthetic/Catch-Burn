extends SceneTree
## Flip Phone & FishMail run-and-observe: Tab opens Home; unlock texts and the peek; The Guy's order
## and cancel; Jimmy's Appraise and Quick Sell; Unc; the Weather Report; a voicemail; FishMail.
## Run: godot --path . -s res://tests/integration/flip_phone/flip_phone_capture.gd

const OUT := "res://production/qa/evidence/flip-phone-2026-12-20/"
const SAVES := "user://test_saves_phone"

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


func _land(entry: String, rarity: String, ri: int, lb: float, junk: bool = false) -> void:
	var c := CatchResult.new()
	c.entry = StringName(entry)
	c.rarity = StringName(rarity)
	c.rarity_index = ri
	c.pond = &"lil_puffin_pond"
	c.weight_lb = lb
	c.weight_fraction = 0.4
	c.is_junk = junk
	main.events.announce_fish_landed(0, c)


func _top_title() -> String:
	return main.phone._menu.get_title()


func _run() -> void:
	await _wait_until(func() -> bool: return main.input.context == &"gameplay", 600)
	await _frames(30)
	var ph := main.phone
	var p := 0

	await _tap(KEY_TAB)
	_check(ph.is_open() and main.input.context == &"phone", "Tab opens the phone in the Phone context")
	_check(_top_title() == "Home", "the phone opens on Home")
	_check(main.session.game_dt(1.0, p) > 0.0, "the world keeps running with the phone open")
	await _shot("01_home")
	await _tap(KEY_ENTER)
	_check(_top_title() == "Speed Dial", "Home's first item is Speed Dial")
	await _shot("02_speed_dial")
	await _tap(KEY_TAB)
	_check(not ph.is_open() and main.input.context == &"gameplay", "Tab closes the phone from any depth")

	# Log the three Commons: Unc and The Guy text; a peek shows while the phone is closed.
	_land("pumpkinseed", "common", 0, 0.5)
	_land("yellow_perch", "common", 0, 0.9)
	_land("brown_bullhead", "common", 0, 1.4)
	await _frames(4)
	_check(ph.unread_count(p) >= 2, "the Commons milestone texts Unc and The Guy")
	_check(ph._peek.visible, "a text peeks from the closed phone")
	await _shot("03_peek")

	# The Guy: order 3 steps, then cancel.
	main.economy.add_cash(p, 20000, &"test")
	ph.open(p, &"phone")
	ph._dial(&"guy")
	_check(_top_title() == "The Guy", "Speed Dial opens The Guy")
	_check(ph.unread_from(p, &"guy") == 0, "opening a contact marks its texts read")
	await _shot("04_the_guy")
	await _tap(KEY_ENTER)    # the focused Unlocked strain
	await _tap(KEY_RIGHT)
	await _tap(KEY_RIGHT)
	_check(ph._steps == 3, "Right steps the order amount up")
	await _shot("05_guy_order")
	await _tap(KEY_DOWN)
	await _tap(KEY_RIGHT)    # Form: Concentrate
	_check(ph._conc, "Right on Form switches the order to concentrate")
	await _shot("05b_guy_order_concentrate")
	await _tap(KEY_DOWN)
	await _tap(KEY_ENTER)    # Order -> confirm
	await _tap(KEY_ENTER)    # Confirm (default focus)
	_check(main.deliveries.orders_for(p).size() == 1, "a confirmed order places a line for tonight")
	var line: Dictionary = main.deliveries.orders_for(p)[0] if main.deliveries.orders_for(p).size() > 0 else {}
	_check(String(line.get("strain", "")).ends_with("@c"), "the line is the concentrate kind")
	_check(int(line.get("paid", 0)) == 3 * main.economy.strain_price(StrainCatalogue.strain_of(StringName(String(line.get("strain", "")))), int(line.get("mg", 0))),
		"concentrate costs three times flower (Economy Formula 4)")
	var cash_after_order := main.economy.cash(p)
	_check(cash_after_order < 20000, "the order was charged")
	await _shot("06_ordered")
	ph._back()
	ph._dial(&"guy")
	var opts := ph._menu.get_options()
	var cancel_i := -1
	for i in opts.size():
		if String(opts[i]["label"]).contains("[Cancel]"):
			cancel_i = i
	_check(cancel_i >= 0, "the pending order shows with Cancel")
	if cancel_i >= 0:
		(opts[cancel_i]["action"] as Callable).call()
		await _frames(2)
		await _tap(KEY_ENTER)
		_check(main.deliveries.orders_for(p).is_empty() and main.economy.cash(p) == 20000, "Cancel refunds in full")

	# Jimmy: Appraise one fish, then Quick Sell all.
	ph._back()
	ph._dial(&"jimmy")
	_check(_top_title() == "Jimmy", "Jimmy's page opens")
	await _shot("07_jimmy")
	ph._menu.set_index(0)
	await _tap(KEY_RIGHT)    # Appraise the first fish
	await _tap(KEY_ENTER)    # Confirm
	_check(bool(main.inventory.stringer(p)[0]["catch"].get("appraised", false)), "Appraise marks the fish appraised")
	_check(main.economy.cash(p) == 20000 - main.economy.appraise_fee(0), "Appraise charges the fee")
	await _shot("08_jimmy_appraised")
	var n := main.inventory.stringer(p).size()
	ph._menu.set_index(n)    # Select all
	await _tap(KEY_DOWN)
	await _tap(KEY_UP)
	await _tap(KEY_ENTER)
	await _tap(KEY_DOWN)
	await _tap(KEY_ENTER)    # Quick Sell -> confirm
	await _tap(KEY_ENTER)    # Confirm
	_check(main.inventory.stringer(p).is_empty(), "Quick Sell empties the selected catches")
	_check(main.economy.cash(p) > 20000 - main.economy.appraise_fee(0), "Quick Sell pays at once")

	# Unc, Menu, Weather Report, a voicemail.
	ph._back()
	ph._dial(&"unc")
	await _tap(KEY_ENTER)    # Ask Unc
	_check(ph._msg.begins_with("Unc:"), "Ask Unc answers")
	await _shot("09_unc")
	ph._back()
	ph._back()
	ph._go(&"menu")
	_check(ph._menu.get_index_selected() == 1, "Menu's default focus is Tackle-box")
	ph._go(&"weather")
	await _shot("10_weather_report")
	ph._back()
	ph._back()
	ph._dial(&"joe")
	_check(_top_title().begins_with("Joe") and ph._menu.get_options().size() == main.travel.area_ids().size() + 1, "Joe lists every area (Travel rule 13)")
	ph.close()

	# FishMail at the Computer.
	ph.open(p, &"fishmail")
	_check(_top_title().begins_with("FishMail"), "the Computer opens FishMail on the inbox")
	await _shot("11_fishmail")
	await _tap(KEY_ESCAPE)
	_check(not ph.is_open() and main.input.context == &"gameplay", "back from the inbox closes FishMail")

	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
