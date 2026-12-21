extends SceneTree
## Gear flags run-and-observe (Gear & Item Database AC-29/30/31; Chill Meter & Smoking rules 4-6,
## Formula 2): needs-concentrate items, concentrate hits, chill_drain, and the Puff-Go's paddle rule.
## Run: godot --path . -s res://tests/integration/gear_flags/gear_flags_capture.gd

const OUT := "res://production/qa/evidence/gear-flags-2026-12-20/"
const SAVES := "user://test_saves_gear_flags"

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


## Holds F until one hit lands (or [param max_frames] pass); returns whether a hit landed.
func _smoke_once(max_frames: int = 240) -> bool:
	var before := main.chill.meter(0)
	_key(KEY_F, true)
	var hit := await _wait_until(func() -> bool: return main.chill.meter(0) > before, max_frames)
	_key(KEY_F, false)
	await _frames(2)
	return hit


func _run() -> void:
	await _wait_until(func() -> bool: return main.input.context == &"gameplay", 600)
	await _frames(30)
	var inv := main.inventory
	var chill := main.chill
	var p := 0
	var reggie := main.strain_catalogue.of_pond(&"lil_puffin_pond", 1)
	var conc := StrainCatalogue.kind_id(reggie, &"concentrate")
	inv.add_weed_home(p, reggie, 3000)
	inv.move_to_cooler(p, "strain", String(reggie), 3000)

	# AC-30: the Dab Rig with flower only refuses and uses nothing.
	inv.give_item(p, &"dab_rig")
	inv.equip(p, &"dab_rig")
	var mg_before := inv.cooler_amount(p, "strain", String(reggie))
	var hit := await _smoke_once(120)
	_check(not hit, "the Dab Rig with only flower takes no hit (AC-30)")
	_check(inv.cooler_amount(p, "strain", String(reggie)) == mg_before, "a refused hit uses nothing")
	_check(chill.chosen_strain(p) == &"", "no usable kind is chosen with flower only")

	# Concentrate: its own stack cap, its own grams base.
	inv.add_weed_home(p, conc, 3000)
	var moved: Dictionary = inv.move_to_cooler(p, "strain", String(conc), 3000)
	_check(inv.stack_cap("strain", String(conc)) == 2000, "a concentrate stack holds conc_cap_mg (2,000 mg)")
	_check(int(moved["moved"]) == 3000 and inv.cooler(p).filter(func(s: Dictionary) -> bool: return s["id"] == String(conc)).size() == 2,
		"3 g of concentrate fills two Cooler slots")
	_check(chill.chosen_strain(p) == conc, "the Dab Rig chooses the concentrate kind")
	var c_before := inv.cooler_amount(p, "strain", String(conc))
	hit = await _smoke_once()
	_check(hit, "the Dab Rig hits concentrate")
	_check(c_before - inv.cooler_amount(p, "strain", String(conc)) == 80, "a Dab Rig hit takes 80 mg of concentrate (Formula 2)")
	var want := 3.0 * float(main._knobs["chill_meter_smoking"]["chill_base_pct"][0])
	_check(chill.meter(p) <= want and chill.meter(p) > want - 1.0, "a Dab Rig hit of Reggie gives 3 x its base (Formula 1; a few frames of drain allowed)")
	await _shot("01_dab_rig_concentrate")

	# Back to flower: the chosen kind follows the equipped form (AC-33).
	inv.equip(p, &"one_hitter")
	_check(chill.chosen_strain(p) == reggie, "equipping the One Hitter switches the chosen kind to flower")

	# Blunt Wrap: chill_drain -10%.
	var drain_base := main.gear_db.resolve(&"chill_drain", 1.0, inv.loadout(p))
	inv.give_item(p, &"blunt_wrap")
	inv.equip(p, &"blunt_wrap")
	_check(is_equal_approx(main.gear_db.resolve(&"chill_drain", 1.0, inv.loadout(p)), drain_base * 0.9), "the Blunt Wrap drains 10% slower")

	# AC-31: paddling. Any item but the Puff-Go holds the paddle during a hit.
	chill.set_kayak_query(func(_pl: int) -> bool: return true)
	inv.equip(p, &"one_hitter")
	var held_seen := false
	_key(KEY_F, true)
	for i in 30:
		await process_frame
		held_seen = held_seen or chill.paddle_held(p)
	_key(KEY_F, false)
	await _frames(2)
	_check(held_seen, "a One Hitter hit holds the paddle in the kayak (AC-31)")
	await _wait_until(func() -> bool: return not chill.paddle_held(p), 300)
	inv.give_item(p, &"puff_go")
	inv.equip(p, &"puff_go")
	held_seen = false
	var m0 := chill.meter(p)
	_key(KEY_F, true)
	for i in 120:
		await process_frame
		held_seen = held_seen or chill.paddle_held(p)
	_key(KEY_F, false)
	await _frames(2)
	_check(chill.meter(p) > m0, "the Puff-Go hits in the kayak")
	_check(not held_seen, "the Puff-Go takes no paddle hold (AC-31)")
	chill.set_kayak_query(main.player_controller.in_kayak)

	# AC-29: the Gas Mask with no smoking item resolves to the base.
	inv.give_item(p, &"gas_mask")
	inv.equip(p, &"gas_mask")
	_check(is_equal_approx(main.gear_db.resolve(&"chill_per_hit", 1.0, [&"gas_mask"]), 1.0), "the Gas Mask alone changes nothing (AC-29)")
	_check(is_equal_approx(main.gear_db.resolve(&"chill_per_hit", 1.0, [&"gas_mask", &"one_hitter"]), 2.0), "the Gas Mask doubles the One Hitter (AC-29)")
	main.home_menus.open(p, &"tackle_box")
	await _shot("02_tackle_with_flags")
	main.home_menus.close()

	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
