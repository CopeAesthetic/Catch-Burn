extends SceneTree
## Cosmetics run-and-observe (design/gdd/cosmetics.md): earning from the Fishing Log with the
## "New look:" line on the earning banner, the dresser's Wardrobe tab (NEW marks, "???" and hints),
## skins on the held rod, smoking item and kayak, the mount wall, and the wardrobe file outside the
## saves (persist, lost-file recovery, per-account).
## Run: godot --path . -s res://tests/integration/cosmetics/cosmetics_capture.gd

const OUT := "res://production/qa/evidence/cosmetics-2026-12-21/"
const SAVES := "user://test_saves_cosmetics"
const WARDROBE := "user://test_wardrobe_cosmetics"

var main: Main
var failures: PackedStringArray = []
var earned: Array = []


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for f in ["wardrobe_local.json", "wardrobe_local.json.bad", "wardrobe_acct2.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(WARDROBE + "/" + f))
	SaveLoad.default_root = SAVES
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	main.skip_menu = true
	main.wardrobe_dir = WARDROBE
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


func _land(id: StringName, ri: int, lb: float = 1.0, trophy: bool = false) -> void:
	var c := CatchResult.new()
	c.entry = id
	c.rarity_index = ri
	c.rarity = FishDB.RARITIES[ri]
	c.pond = StringName(String(main.fish_db.entry(id)["pond"]))
	c.weight_lb = lb
	c.is_trophy = trophy
	main.events.announce_fish_landed(0, c)


func _log_pond(pond: StringName, skip_last: bool = false) -> void:
	var all: Array = []
	for ri in 5:
		for id: StringName in main.fish_db.entries_of(pond, ri):
			all.append([id, ri])
	if skip_last:
		all.pop_back()
	for pair: Array in all:
		_land(pair[0], pair[1])
	main.inventory.take_all_catches(0)


func _banner_said(title: String, sub_has: String) -> bool:
	for b: Dictionary in main.hud.banner_log:
		if String(b["title"]).begins_with(title) and String(b["sub"]).contains(sub_has):
			return true
	return false


func _banner_queued_or_said(title: String, sub_has: String) -> bool:
	if _banner_said(title, sub_has):
		return true
	for b: Dictionary in main.hud._queue.waiting:
		if String(b["title"]).begins_with(title) and String(b["sub"]).contains(sub_has):
			return true
	return false


func _last_catch() -> Dictionary:
	for i in range(main.hud.banner_log.size() - 1, -1, -1):
		if main.hud.banner_log[i]["kind"] == &"catch":
			return main.hud.banner_log[i]
	return {"title": "", "sub": ""}


## Logs every entry of [param pond] but its last, lets the band clear, then lands the last alone.
func _finish_pond_alone(pond: StringName) -> void:
	_log_pond(pond, true)
	await _frames(2)
	main.hud._clear_queues()
	var last: Array = []
	for ri in 5:
		for id: StringName in main.fish_db.entries_of(pond, ri):
			last = [id, ri]
	_land(last[0], last[1])
	main.inventory.take_all_catches(0)
	await _frames(2)


func _wardrobe_text() -> String:
	var m: MenuScreen = main.home_menus._menu
	var labels: PackedStringArray = []
	for o: Dictionary in m.get_options():
		labels.append(String(o["label"]))
	return m.get_body() + "\n" + "\n".join(labels)


func _open_wardrobe() -> void:
	main.home_menus.open(0, &"dresser")
	main.home_menus._page = &"wardrobe"
	main.home_menus.refresh()
	await _frames(3)


func _option(prefix: String) -> Dictionary:
	for o: Dictionary in main.home_menus._menu.get_options():
		if String(o["label"]).begins_with(prefix):
			return o
	return {}


func _run() -> void:
	await _idle()
	await _frames(20)
	var p := 0
	var cos := main.cosmetics
	var w := cos.wardrobe()
	main.events.cosmetic_earned.connect(func(_pl: int, k: StringName) -> void: earned.append(String(k)))
	_check(w.keys.is_empty() and String(w.choices[&"rod"]) == "", "a New wardrobe: no keys, every slot Stock")

	# Pond 1 logged: its rod skin, on the pond's milestone banner (rule 14). The last fish lands on
	# its own, as in play, so the burst of earlier rarity and strain banners does not crowd it out.
	await _finish_pond_alone(&"lil_puffin_pond")
	_check(earned.has("pond:lil_puffin_pond"), "finishing Lil' Puffin' Pond earns pond:lil_puffin_pond")
	_check(_banner_queued_or_said("Lil' Puffin' Pond complete!", "New look: Nor'easter Rod Wrap"), "the pond's milestone banner carries New look: Nor'easter Rod Wrap")

	# A trophy: the mount on the catch banner.
	var trophy_id: StringName = main.fish_db.entries_of(&"lake_winnipe_smoke_ee", 2)[0]
	var hi := float(main.fish_db.entry(trophy_id)["weight_max_lb"])
	_land(trophy_id, 2, hi, true)
	# The pond's milestone banner is showing; the catch waits its turn (HUD rule 12).
	await _wait_until(func() -> bool: return _last_catch()["title"].begins_with(main.fish_db.display_name(trophy_id)), 3000)
	await _frames(80)
	_check(earned.has("mount:" + String(trophy_id)), "a first trophy earns its mount")
	_check(String(_last_catch()["title"]).contains("NEW!"), "a first catch's banner reads NEW! (regression: follow-on tags were cleared)")
	_check(String(_last_catch().sub).contains("New look: %s mount" % main.fish_db.display_name(trophy_id)), "the catch banner carries New look: [fish] mount")
	_check(String(w.mounts[0]) == "mount:" + String(trophy_id), "the mount fills the first empty wall spot")
	await _shot("01_new_look_on_catch_banner")
	main.inventory.take_all_catches(0)

	# The Wardrobe tab: NEW marks, the legends piece as ???.
	await _open_wardrobe()
	var txt := _wardrobe_text()
	_check(main.home_menus._menu.get_title() == "Dresser · Wardrobe", "the dresser opens a Wardrobe tab")
	_check(txt.contains("NEW"), "a new piece shows NEW")
	_check(txt.contains("???"), "the legends piece is ??? before the area is complete")
	_check(txt.contains("Finish Lake Winnipe-SMOKE-ee") or txt.contains("Finish "), "locked pieces show their hint")
	await _shot("02_wardrobe_new_and_locked")
	main.home_menus.close()
	await _open_wardrobe()
	_check(not _wardrobe_text().contains("NEW"), "NEW clears once viewed (rule 14)")
	# Choose the rod skin.
	var rod_row := _option("Rod skin")
	(rod_row["right"] as Callable).call()
	await _frames(2)
	_check(String(w.choices[&"rod"]) == "pond:lil_puffin_pond", "◀▶ on the rod row picks Nor'easter Rod Wrap at once")
	main.home_menus.close()

	# The rest of the area: hat, smoke, jacket, kayak.
	for pond: StringName in [&"lake_winnipe_smoke_ee", &"the_connecti_kush_river"]:
		_log_pond(pond)
	await _finish_pond_alone(&"lake_champ_blaze")
	_check(w.has("area:north_east") and w.has("pond:lake_champ_blaze"), "the whole area earns the jacket and the kayak skin")
	await _frames(2)
	_check(_banner_queued_or_said("North East complete!", "New look: Fall Foliage Hull"), "the area's milestone banner carries New look: Fall Foliage Hull")
	for pair: Array in [[&"kayak", "area:north_east"], [&"smoke", "pond:the_connecti_kush_river"], [&"hat", "pond:lake_winnipe_smoke_ee"], [&"jacket", "pond:lake_champ_blaze"]]:
		w.choose(pair[0], pair[1])
	cos._apply_skins()
	await _open_wardrobe()
	_check(not _wardrobe_text().contains("???") and _wardrobe_text().contains("Lighthouse Lamp — Photograph"), "after the area, the set piece shows its name and hint (AC-21d)")
	await _shot("03_wardrobe_after_area")
	main.home_menus.close()

	# The mount wall in the shack.
	var lvl := main.scene_flow.current_area()
	var wall: Transform3D = lvl.decor_spots["mount"][0]
	var me := Vector3(wall.origin.x - 2.6, 0.55, wall.origin.z + 0.6)
	main.player_controller.place(p, Transform3D(Basis.looking_at(Vector3(wall.origin.x, me.y, wall.origin.z) - me, Vector3.UP), me))
	await _frames(30)
	_check(lvl.get_node_or_null("Decor") != null and lvl.get_node("Decor").get_child_count() > 0, "the shack wall shows the mount")
	await _shot("04_mount_wall")

	# Skins in first person: the rod and hull on the water, the smoking item mid-hit.
	main.player_controller.set_travel_state(p, &"kayak")
	main.player_controller.place(p, lvl.launch_point.global_transform)
	await _frames(40)
	var hull := main.player_controller.hull(p)
	_check(hull.material_override is StandardMaterial3D and (hull.material_override as StandardMaterial3D).albedo_color.is_equal_approx(Color("#b8602a")), "the kayak hull wears Fall Foliage Hull")
	_check(cos._view["rod"].visible, "the held rod shows on the water")
	var strain := main.strain_catalogue.of_pond(&"lil_puffin_pond", 0)
	main.inventory.add_weed_home(p, strain, 3000)
	main.inventory.move_to_cooler(p, "strain", String(strain), 3000)
	_key(KEY_F, true)
	await _wait_until(func() -> bool: return main.chill.hold_fraction(p) > 0.3, 240)
	_check(cos._view["smoke"].visible, "the smoking item shows while hitting it")
	await _shot("05_skins_first_person")
	_key(KEY_F, false)
	await _frames(10)

	# The wardrobe file: outside the saves, kept, rebuilt when lost, one per account.
	var file := WARDROBE + "/wardrobe_local.json"
	_check(FileAccess.file_exists(file), "the wardrobe is written beside the settings, outside the slots")
	cos.load_wardrobe(WARDROBE, "local")
	_check(cos.wardrobe().has("pond:lil_puffin_pond") and String(cos.wardrobe().choices[&"rod"]) == "pond:lil_puffin_pond", "a reload keeps keys and the rod skin (AC-7)")
	cos.load_wardrobe(WARDROBE, "acct2")
	_check(not cos.wardrobe().has("pond:lil_puffin_pond"), "a second account's wardrobe does not hold it (AC-21c)")
	var f := FileAccess.open(file, FileAccess.WRITE)
	f.store_string("{ not json")
	f.close()
	cos.load_wardrobe(WARDROBE, "local")
	_check(FileAccess.file_exists(file + ".bad") and not cos.last_warning.is_empty(), "an unreadable wardrobe is kept as .bad with one warning (AC-19)")
	_check(String(cos.wardrobe().choices[&"rod"]) == "", "the lost wardrobe starts every slot on Stock")
	earned.clear()
	cos.backfill(p)
	_check(cos.wardrobe().has("pond:lil_puffin_pond") and cos.wardrobe().has("area:north_east") and cos.wardrobe().is_seen("pond:lil_puffin_pond"), "back-fill rebuilds the keys from the log, seen")
	_check(earned.is_empty(), "back-fill raises no cosmetic_earned (no banner)")
	_check(cos.wardrobe().weight(String(trophy_id)) >= hi - 0.001, "back-fill restores the mount's weight from best_lb")

	print("FAILURES: %d" % failures.size())
	for fl in failures:
		print("  - ", fl)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
