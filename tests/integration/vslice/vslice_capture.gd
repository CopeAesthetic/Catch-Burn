extends SceneTree
## Vertical Slice run-and-observe: the main menu, New Sesh, the intro, the first save on disk,
## Settings, Turn & Burn back to the menu, and Repack. Saves go to user://test_saves_vslice.
## Run: godot --path . -s res://tests/integration/vslice/vslice_capture.gd

const OUT := "res://production/qa/evidence/vslice-2026-12-20/"
const SAVES := "user://test_saves_vslice"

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
	await _frames(3)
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


func _run() -> void:
	await _frames(40)
	_check(main.main_menu.is_open(), "boot lands on the main menu")
	_check(main.input.context == &"main_menu", "input context is Main Menu")
	var labels: Array = main.main_menu._menu.get_options().map(func(o: Dictionary) -> String: return String(o["label"]))
	_check(not labels.has("Repack") and labels[0] == "New Sesh", "first launch: no Repack, New Sesh first")
	main.audio.wait_ready()
	_check(main.audio.sounds_ready(), "placeholder sounds synthesized")
	_check(AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFXCover") >= 0, "audio buses built")
	_check(main.audio.play("ui_accept"), "a UI cue plays")
	await _shot("01_title")
	# Help and Credits.
	main.main_menu._show_help()
	await _shot("02_help")
	main.main_menu._show_credits()
	var body: String = main.main_menu._menu.get_body()
	_check(body.contains("Jack Herer") and body.contains("Jenny Kush") and body.contains("Les Anderson"), "credits name all three tributes")
	await _tap(KEY_ESCAPE)
	_check(main.main_menu._screen == &"title", "back from Credits returns to the title")
	# New Sesh with every slot empty starts in slot 1 at once.
	await _tap(KEY_ENTER)
	await _frames(40)
	_check(main.main_menu._intro.visible, "New Sesh plays the intro")
	await _shot("03_intro_card")
	# Hold E to skip.
	_key(KEY_E, true)
	await _frames(60)
	_key(KEY_E, false)
	var ok := await _wait_until(func() -> bool: return main.input.context == &"gameplay", 200)
	_check(ok, "skipping the intro lands in Gameplay")
	_check(main.audio._want_music == "north_east", "North East's soundtrack slot plays in the home area")
	ok = await _wait_until(func() -> bool: return FileAccess.file_exists(SAVES + "/offline/slot_1.save"), 200)
	_check(ok, "Start's first save written to slot 1")
	var info: Dictionary = main.save_load.slot_info(1)
	_check(info["state"] == SaveLoad.SlotState.OK and int(info["summary"]["day_number"]) == 1, "slot 1 reads back OK, Day 1")
	await _frames(30)
	await _shot("04_first_frame_in_shack")
	# Pause → Settings.
	await _tap(KEY_ESCAPE)
	await _shot("05_pause")
	await _tap(KEY_DOWN)
	await _tap(KEY_ENTER)    # pause → Settings
	await _frames(5)
	_check(main.settings_screen.is_open(), "pause menu opens Settings")
	await _shot("06_settings_tabs")
	await _tap(KEY_ENTER)    # Audio tab
	await _tap(KEY_LEFT)     # Master -5
	_check(int(main.input.value(&"vol_master")) == 95, "Left lowers Master to 95")
	await _shot("07_settings_audio")
	await _tap(KEY_RIGHT)
	# Accessibility: Camera bob (owner decision 2026-12-21; Player Controller rule 12's sway_scale hook).
	main.settings_screen._show_tab(&"accessibility")
	await _frames(3)
	for i in 5:
		await _tap(KEY_DOWN)   # Cast charge, Tangle, Subtitles, Subtitle size, UI scale, Camera bob
	await _tap(KEY_LEFT)
	_check(int(main.input.value(&"camera_bob")) == 90 and is_equal_approx(main.player_controller._camera_bob, 0.9),
		"Left lowers Camera bob to 90% and the kayak's sway follows")
	await _shot("07b_settings_camera_bob")
	await _tap(KEY_RIGHT)
	_check(int(main.input.value(&"camera_bob")) == 100, "Right raises Camera bob back to 100%")
	main.settings_screen.close()
	await _frames(5)
	_check(main.input.context == &"gameplay", "closing Settings returns to Gameplay")
	# Play time ticks; cash a little, then Turn & Burn.
	await _frames(60)
	_check(main.save_load.play_time_s > 0.5, "play time counts in play")
	main.economy.add_cash(0, 123, &"test")
	main._turn_and_burn()
	ok = await _wait_until(func() -> bool: return current_scene != main and current_scene is Main and (current_scene as Main).main_menu != null, 400)
	_check(ok, "Turn & Burn returns to the main menu")
	main = current_scene as Main
	await _frames(30)
	main.audio.wait_ready()
	labels = main.main_menu._menu.get_options().map(func(o: Dictionary) -> String: return String(o["label"]))
	_check(labels.has("Repack") and labels[0] == "Repack", "Repack shows first once a slot is used")
	await _shot("08_title_with_repack")
	await _tap(KEY_ENTER)    # Repack list
	await _frames(5)
	await _shot("09_repack_list")
	await _tap(KEY_ENTER)    # pick slot 1
	ok = await _wait_until(func() -> bool: return main.input.context == &"gameplay", 300)
	_check(ok, "Repack loads into Gameplay")
	_check(main.economy.cash(0) >= 123, "Repack restored the saved cash")
	await _frames(20)
	await _shot("10_repacked")
	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
