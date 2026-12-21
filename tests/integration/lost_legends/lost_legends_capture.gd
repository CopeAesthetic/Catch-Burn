extends SceneTree
## Lost Legends run-and-observe (lost-legends.md): the riddles on Unc's area text, the key-strain
## hit raising the flag, the next bite being the Legend, landing it (photo, Straight Fire), and the
## flag lapsing on a pond change.
## Run: godot --path . -s res://tests/integration/lost_legends/lost_legends_capture.gd

const OUT := "res://production/qa/evidence/lost-legends-2026-12-20/"
const SAVES := "user://test_saves_legends"

var main: Main
var failures: PackedStringArray = []
var raised: Array = []
var lapsed: Array = []
var hooked: CatchResult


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


func _smoke_once() -> bool:
	var before := main.chill.meter(0)
	_key(KEY_F, true)
	var hit := await _wait_until(func() -> bool: return main.chill.meter(0) > before, 240)
	_key(KEY_F, false)
	await _frames(2)
	return hit


func _log_pond(pond: StringName) -> void:
	for ri in 5:
		for id: StringName in main.fish_db.entries_of(pond, ri):
			var c := CatchResult.new()
			c.entry = id
			c.rarity_index = ri
			c.rarity = FishDB.RARITIES[ri]
			c.pond = pond
			c.weight_lb = 1.0
			main.events.announce_fish_landed(0, c)
	main.inventory.take_all_catches(0)


func _run() -> void:
	await _idle()
	await _frames(20)
	var lg := main.legends
	var p := 0
	var home := &"lil_puffin_pond"
	main.events.lost_legend_raised.connect(func(pl: int, pond: StringName) -> void: raised.append([pl, pond]))
	main.events.lost_legend_lapsed.connect(func(pl: int, why: StringName) -> void: lapsed.append([pl, why]))
	main.events.fish_hooked.connect(func(_pl: int, r: CatchResult) -> void: hooked = r)

	var key := lg.key_strain(home)
	_check(key == main.strain_catalogue.of_pond(&"lake_winnipe_smoke_ee", 3), "Silver Trout's key is Lake Winnipe-SMOKE-ee's Top Shelf (Formula 1)")
	_check(lg.key_strain(&"lake_champ_blaze") == main.strain_catalogue.of_pond(home, 3), "Champ's key wraps to Trout Runtz")

	# Before the area is logged a key hit does nothing.
	main.inventory.add_weed_home(p, key, 3000)
	main.inventory.move_to_cooler(p, "strain", String(key), 3000)
	await _smoke_once()
	_check(raised.is_empty() and not lg.due(p), "a key hit before the area is logged raises nothing")

	# Log the North East: Unc's area text carries the riddles.
	for pond: StringName in main.travel.pond_order(&"north_east"):
		_log_pond(pond)
	var texts: Array = main.phone._inbox.get(p, []).filter(func(t: Dictionary) -> bool: return t["sender"] == &"unc" and String(t["text"]).contains("awake"))
	_check(texts.size() == 1 and String(texts[0]["text"]).contains("Silver Trout"), "Unc's area text carries the four riddles (rule 11)")
	_check(lg.legend_route(p, home) == key, "Ask Unc can name the key strain while the Legend is unlogged")

	# A key hit at the pond raises the flag; the next bite is the Legend.
	await _smoke_once()
	_check(raised.size() == 1 and lg.due(p), "a key-strain hit at the pond raises the flag (rule 4)")
	_check(main.hud._line.showing.get("text", "") == "Something old just woke up down there..." or main.hud._line.queue.any(func(q: Dictionary) -> bool: return q["text"] == "Something old just woke up down there..."), "the HUD shows the raise line (AC-16)")
	await _smoke_once()
	_check(raised.size() == 1, "more key hits keep it up and raise nothing new")
	main.session.request(GameCommand.make(&"roll_catch", p))
	_check(hooked != null and hooked.is_lost_legend and hooked.entry == &"silver_trout", "the next bite is Silver Trout (rule 5)")
	main.events.announce_catch_cancelled(p)   # end the needle the roll started (the fight is not under test)
	main.bite.catch_resolved(p, &"lost")
	_check(lg.due(p), "losing the fight leaves the flag up (rule 6)")

	# Landing: photo, Straight Fire.
	var stringer_before := main.inventory.stringer(p).size()
	main.events.announce_fish_landed(p, hooked)
	await _frames(10)
	_check(not lg.due(p), "landing spends the flag")
	_check(main.inventory.stringer(p).size() == stringer_before, "the Legend is photographed and released, never kept")
	_check(main.strains.highest_unlocked_tier(p, home) == 4 and main.strains.can_buy(p, main.strain_catalogue.of_pond(home, 4)), "Silver Trout unlocks Silver Smoke (Straight Fire)")
	_check(lg.legend_route(p, home) == &"", "Ask Unc stops naming the route once it is photographed")
	# Its catch banner may wait behind the area's milestone banners (HUD rule 12).
	var legend_banner := func() -> bool:
		return main.hud._showing.get("kind", &"") == &"catch" and String(main.hud._showing.get("sub", "")).contains("LOST LEGEND")
	await _wait_until(legend_banner, 3000)
	await _frames(90)   # past the banner's one-second rainbow flash
	_check(main.hud._banner_sub.text.contains("LOST LEGEND") and main.hud._banner_sub.text.contains("Photographed and released"), "the banner reads LOST LEGEND, photographed and released")
	await _shot("01_silver_trout_photo")

	# Lapse on a pond change.
	await _smoke_once()
	_check(lg.due(p), "the Legend can be raised again after its photo (rule 10)")
	main.economy.add_cash(p, 100000, &"test")
	main.session.request(GameCommand.make(&"buy_picture", p, {"pond": "lake_winnipe_smoke_ee"}))
	main.travel.go(p, &"lake_winnipe_smoke_ee")
	await _idle()
	_check(not lg.due(p) and lapsed.size() > 0 and lapsed[-1][1] == &"pond_changed", "a pond change lapses the flag (rule 7)")
	main.phone.open(p, &"phone")
	main.phone._dial(&"unc")
	await _shot("02_unc_after_photo")
	main.phone.close()

	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
