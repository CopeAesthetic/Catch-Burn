extends SceneTree
## Pond & Area Travel run-and-observe: the Map (states, buying a picture, Go), a put-in level and
## Head home, Joe (ticket, Fly to the next area's shack), the overnight on a pond level, and the
## save round trip of owned ponds and areas.
## Run: godot --path . -s res://tests/integration/travel/travel_capture.gd

const OUT := "res://production/qa/evidence/travel-2026-12-20/"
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

	# Go: a push-off to the put-in of pond 2.
	_check(tr.go(p, order[1]), "Go on a pinned pond is accepted")
	await _idle()
	_check(tr.current_pond() == order[1] and main.scene_flow.current_area().pond_id == order[1], "Go loads the pond level and sets the current pond")
	_check(main.shade.pond_id() == order[1], "bites now read the new pond")
	_check(main.player_controller.in_kayak(p), "the player arrives in the kayak at the put-in")
	await _frames(20)
	await _shot("03_put_in_pond2")

	# Head home: offered by at_berth at the put-in (rule 10; Player Controller Formula 8).
	_check(not main.player_controller.at_berth(p), "at_berth is false at the launch point")
	main.player_controller.place(p, Transform3D(Basis.IDENTITY, main.scene_flow.current_area().berth(p).origin))
	await _frames(5)
	var fo: Interactable = main.interaction.focused(p)
	_check(fo != null and fo.owner_kind == &"head_home", "at the put-in berth the target is Head home")
	var q: Dictionary = tr._head_home_query(p, &"head_home_end")
	_check(bool(q["usable"]) and String(q["verb"]) == "Head home", "Head home is offered at the put-in")
	tr._head_home_use(p, &"head_home_end")
	await _idle()
	_check(tr.current_pond() == &"lil_puffin_pond" and main.player_controller.state(p) == &"on_foot", "Head home lands on foot at the home dock")
	await _frames(10)
	await _shot("04_home_after_head_home")

	# The overnight on a pond level wakes the party in the shack (rule 12).
	tr.go(p, order[1])
	await _idle()
	main.day.start_overnight(&"bed")
	await _wait_until(func() -> bool: return main.day.day_number == 2 and not main.scene_flow.busy(), 900)
	_check(tr.current_pond() == &"lil_puffin_pond" and main.scene_flow.current_area().pond_id == &"lil_puffin_pond", "the overnight on a pond level wakes at home")

	# Joe: the ticket and Fly.
	for pond: StringName in order:
		_log_pond(pond)
	_check(main.fishing_log.has_reached(p, "area:north_east"), "all 36 reach area:north_east")
	_check(tr.ticket_on_sale(p, &"mid_atlantic") and not tr.ticket_on_sale(p, &"south_east"), "only the Mid Atlantic ticket is for sale")
	main.phone.open(p, &"phone")
	main.phone._dial(&"joe")
	await _shot("05_joe_ticket")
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
	await _shot("06_mid_atlantic_shack")
	main.home_menus.open(p, &"map")
	await _shot("07_mid_atlantic_map")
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
