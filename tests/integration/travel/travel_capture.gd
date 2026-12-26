extends SceneTree
## Pond & Area Travel run-and-observe: the Map (states, buying a picture, Go), the shack door, the
## dock at another pond (Cooler, Tackle Box, Get out from any side), Joe (ticket, Fly to the next area's shack), the overnight on a pond level, and the
## save round trip of owned ponds and areas.
## Run: godot --path . -s res://tests/integration/travel/travel_capture.gd

const OUT := "res://production/qa/evidence/shared-shack-2026-12-22/"
const SAVES := "user://test_saves_travel"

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


func _tap(code: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.pressed = down
		main.input.handle_event(e)
		await _frames(2)


func _idle() -> bool:
	return await _wait_until(func() -> bool: return not main.scene_flow.busy() and main.input.context == &"gameplay", 900)


## Logs every non-Lost-Legend entry of [param pond] for player 0.
func _log_pond(pond: StringName) -> void:
	for ri in 5:
		for id: StringName in main.fish_db.entries_of(pond, ri):
			var c := CatchResult.new()
			c.entry = id
			c.rarity_index = ri
			c.rarity = [&"common", &"uncommon", &"rare", &"epic", &"legendary"][ri]
			c.pond = pond
			c.weight_lb = 1.0
			main.events.announce_fish_landed(0, c)
	main.inventory.take_all_catches(0)


func _run() -> void:
	await _idle()
	await _frames(20)
	var tr := main.travel
	var p := 0
	var ne := &"north_east"
	var order := tr.pond_order(ne)
	main.economy.add_cash(p, 500000, &"test")

	_check(tr.current_area() == ne and tr.current_pond() == &"lil_puffin_pond", "a new game is at Lil' Puffin' Pond in the North East")
	_check(tr.map_state(p, order[0]) == &"here" and tr.map_state(p, order[1]) == &"locked", "the Map shows Here and Locked")
	main.session.request(GameCommand.make(&"buy_picture", p, {"pond": String(order[1])}))
	_check(not tr.owns_pond(order[1]), "a picture is refused before all 9 are logged")

	_log_pond(order[0])
	_check(main.fishing_log.has_reached(p, "pond:lil_puffin_pond"), "logging all 9 reaches pond:lil_puffin_pond")
	_check(tr.map_state(p, order[1]) == &"for_sale" and tr.map_state(p, order[2]) == &"locked", "only the next picture is for sale")
	main.home_menus.open(p, &"map")
	await _shot("01_map_for_sale")
	var cash0 := main.economy.cash(p)
	main.session.request(GameCommand.make(&"buy_picture", p, {"pond": String(order[1])}))
	_check(tr.owns_pond(order[1]), "buying the picture pins the pond")
	_check(cash0 - main.economy.cash(p) == 25000, "a North East picture costs $250 (Economy Formula 6)")
	_check(tr.current_pond() == &"lil_puffin_pond", "buying never starts a trip")
	main.home_menus.close()
	main.home_menus.open(p, &"map")
	await _shot("02_map_pinned")
	main.home_menus.close()

	# Go: a fade in the shack; pond 2 is now outside the door (rule 8).
	var stood := main.player_controller.position(p)
	_check(tr.go(p, order[1]), "Go on a pinned pond is accepted")
	await _idle()
	_check(tr.current_pond() == order[1] and main.scene_flow.current_area().pond_id == order[1], "Go loads the pond level and sets the current pond")
	_check(main.shade.pond_id() == order[1], "bites now read the new pond")
	_check(main.player_controller.state(p) == &"on_foot" and main.player_controller.position(p).distance_to(stood) < 0.1, "the player stays where they stood in the shack")
	await _frames(20)
	# The door (rule 10): E fades from the room to the porch, and back.
	var pc := main.player_controller
	var lvl := main.scene_flow.current_area()
	pc.place(p, Transform3D(Basis.IDENTITY, Vector3(0, 0.55, 7.8)))
	await _frames(6)
	var fo: Interactable = main.interaction.focused(p)
	_check(fo != null and fo.owner_kind == &"shack_door", "facing the door focuses it")
	_check(main.hud._prompt.text.strip_edges() == "[E] Go outside", "the prompt inside: %s" % main.hud._prompt.text)
	await _shot("03_door_inside")
	await _tap(KEY_E)
	var dark := await _wait_until(func() -> bool: return main.scene_flow._cover.color.a >= 1.0, 200)
	_check(dark, "the door fades to black")
	await _idle()
	_check(pc.position(p).distance_to(lvl.door_outside.global_position) < 0.3, "E on the door leads outside")
	_check(main.frame.active_profile() == &"outdoor" and main.frame.sun_visible(), "outside uses the outdoor light (Retro Rendering rule 13)")
	await _shot("04_outside_at_pond2")
	pc.place(p, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.55, 2.0)))
	await _frames(6)
	await _shot("04b_shack_from_outside")
	pc.place(p, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.55, 4.2)))
	await _frames(6)
	_check(main.hud._prompt.text.strip_edges() == "[E] Go inside", "the prompt outside: %s" % main.hud._prompt.text)
	await _tap(KEY_E)
	await _idle()
	_check(pc.position(p).distance_to(lvl.door_inside.global_position) < 0.3, "E on the door leads back inside")
	_check(main.frame.active_profile() == &"shack" and not main.frame.sun_visible(), "the shack at pond 2 uses its own light (Retro Rendering rule 13)")

	# The Cooler and Tackle Box stand on pond 2's dock, looked at with the E prompt.
	for box: Array in [[&"cooler", -8.0], [&"tackle_box", -9.0]]:
		var from := Vector3(0.6, 0.55, float(box[1]))
		pc.place(p, Transform3D(Basis(Vector3.UP, PI / 2.0), from))
		pc._slots[p]["pitch"] = -45.0
		await _frames(6)
		fo = main.interaction.focused(p)
		_check(fo != null and fo.owner_kind == box[0], "%s is usable on pond 2's dock" % box[0])
	await _shot("05_pond2_dock_boxes")

	# The whole dock offers Get out from the kayak: both sides, the shore end and the far end.
	pc.set_travel_state(p, &"kayak")
	pc.place(p, lvl.launch_point.global_transform)
	await _frames(5)
	_check(not pc.at_berth(p), "nothing is offered at the launch point")
	for at: Vector3 in [Vector3(-2.6, 0, -7.0), Vector3(-2.6, 0, -16.0), Vector3(2.6, 0, -6.5), Vector3(2.6, 0, -17.0), Vector3(0, 0, -19.6)]:
		pc.place(p, Transform3D(Basis.IDENTITY, at))
		await _frames(5)
		fo = main.interaction.focused(p)
		_check(pc.at_berth(p) and fo != null and fo.owner_kind == &"ladder", "Get out is offered at %s" % at)
	pc.place(p, Transform3D(Basis(Vector3.UP, -PI / 3.0), Vector3(-3.4, 0, -13.0)))
	await _frames(6)
	await _shot("06_get_out_west_side")
	await _tap(KEY_E)
	await _idle()
	_check(pc.state(p) == &"on_foot" and tr.current_pond() == order[1], "Get out lands on pond 2's own dock")
	pc.place(p, lvl.wake_point(p))

	# The overnight wakes the party in the shack, the pond unchanged (rule 12).
	main.day.start_overnight(&"bed")
	await _wait_until(func() -> bool: return main.day.day_number == 2 and not main.scene_flow.busy(), 900)
	_check(tr.current_pond() == order[1] and main.scene_flow.current_area().pond_id == order[1], "the overnight at pond 2 wakes in the shack with pond 2 still outside")

	# Joe: the ticket and Fly.
	for pond: StringName in order:
		_log_pond(pond)
	_check(main.fishing_log.has_reached(p, "area:north_east"), "all 36 reach area:north_east")
	_check(tr.ticket_on_sale(p, &"mid_atlantic") and not tr.ticket_on_sale(p, &"south_east"), "only the Mid Atlantic ticket is for sale")
	main.phone.open(p, &"phone")
	main.phone._dial(&"joe")
	await _shot("07_joe_ticket")
	cash0 = main.economy.cash(p)
	main.session.request(GameCommand.make(&"buy_ticket", p, {"area": "mid_atlantic"}))
	_check(tr.owns_area(&"mid_atlantic") and tr.owns_pond(tr.home_pond(&"mid_atlantic")), "the ticket owns the area and its home pond")
	_check(cash0 - main.economy.cash(p) == 125000, "the Mid Atlantic ticket costs $1,250")
	main.phone.close()
	await _idle()
	_check(tr.fly(p, &"mid_atlantic"), "Fly is accepted on foot")
	await _idle()
	_check(tr.current_area() == &"mid_atlantic" and main.scene_flow.current_area().pond_id == tr.home_pond(&"mid_atlantic"), "Fly lands in the Mid Atlantic shack")
	await _frames(20)
	await _shot("08_mid_atlantic_shack")
	main.home_menus.open(p, &"map")
	await _shot("09_mid_atlantic_map")
	main.home_menus.close()
	_check(main.shop.in_stock(p, &"philly_cheesesteak") and not main.shop.in_stock(p, &"boiled_peanuts"), "regional snacks follow owned areas (Shop rule 4)")

	# Save round trip.
	var snap := main.save.snapshot()
	var world: Dictionary = snap.get("world", {}).get("travel", {}).get("data", {})
	_check((world.get("areas", []) as Array).has("mid_atlantic") and String(world.get("area", "")) == "mid_atlantic", "the travel section saves owned areas and the current area")

	print("FAILURES: %d" % failures.size())
	for f in failures:
		print("  - ", f)
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
