extends SceneTree
## Co-op run-and-observe (design/gdd/multiplayer.md): this game hosts over ENet on localhost and
## starts a second game process (coop_guest.gd) that joins it. Checks the host's half here and
## prints the guest's from user://coop_guest_result.txt.
## Run: godot --path . -s res://tests/integration/coop/coop_host_capture.gd

const OUT := "res://production/qa/evidence/coop-2026-12-21/"
const SAVES := "user://test_saves_coop_host"
const PORT := 47561
const GUEST_RESULT := "user://coop_guest_result.txt"

var main: Main
var failures: PackedStringArray = []
var said: PackedStringArray = []
var guest_pid := -1


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GUEST_RESULT))
	SaveLoad.default_root = SAVES
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	main.skip_menu = true
	root.add_child(main)
	current_scene = main
	_run.call_deferred()


func _check(cond: bool, what: String) -> void:
	print(("PASS " if cond else "FAIL ") + what)
	if not cond:
		failures.append(what)


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait_until(cond: Callable, seconds: float) -> bool:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		if cond.call():
			return true
		await process_frame
	return cond.call()


## Player Controller AC-40 (Integration): runs [param use] (a bed use), then watches the bed fade
## frame by frame. ok: it lasted about placeholder_fade_s, reached black, and the camera transform
## changed only on a black frame. Returns {ok, s, black, moved_while_seen}.
func _watch_bed_fade(p: int, use: Callable, shot_name: String = "") -> Dictionary:
	var pc := main.player_controller
	var cam := pc.camera(p)
	var last := cam.global_transform
	var start := Time.get_ticks_msec()
	use.call()
	var black := false
	var moved_while_seen := 0
	while pc.is_fading(p) and Time.get_ticks_msec() - start < 3000:
		await process_frame
		var a := pc.fade_alpha(p)
		if a >= 1.0:
			black = true
		elif not shot_name.is_empty() and a > 0.4 and not black:
			root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + shot_name + ".png"))
			print("shot: ", shot_name, " (cover alpha %.2f)" % a)
			shot_name = ""
		elif not cam.global_transform.is_equal_approx(last):
			moved_while_seen += 1
		last = cam.global_transform
	var secs := (Time.get_ticks_msec() - start) / 1000.0
	var want := float(main._knobs["player_controller"]["placeholder_fade_s"])
	return {"ok": black and moved_while_seen == 0 and not pc.is_fading(p) and absf(secs - want) < 0.25,
		"s": secs, "black": black, "moved_while_seen": moved_while_seen}


func _shot(n: String) -> void:
	await _frames(4)
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + n + ".png"))
	print("shot: ", n)


func _run() -> void:
	await _wait_until(func() -> bool: return not main.scene_flow.busy(), 10.0)
	await _frames(20)
	var net := main.net
	var p := main.session.local_player()
	main.events.message_posted.connect(func(_pl: int, t: String) -> void: said.append(t))

	# Rule 3: Go Fishin'? (Jordan's page) opens the pond with a code.
	main.phone.open(p, &"phone")
	main.phone._dial(&"jordan")
	var page := net.jordan_page(p)
	_check(String(page["options"][0]["label"]) == "Go Fishin'?", "Jordan offers Go Fishin'? in a dev build")
	main.phone.close()
	_check(net.host_session(PORT) == OK and net.role() == NetSession.Role.HOST, "the pond opens; the game is the Host")
	_check(net.code().length() == 6 and NetRules.read_code(net.code())["kind"] == "code", "a six-symbol code (Formula 1): %s" % NetRules.show_code(net.code()))
	main.phone.open(p, &"phone")
	main.phone._dial(&"jordan")
	await _shot("00_jordan_hosting")
	main.phone.close()

	# The guest: a second game process.
	var args := ["--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/integration/coop/coop_guest.gd", "--",
		"--port=%d" % PORT, "--code=%s" % net.code()]
	guest_pid = OS.create_process(OS.get_executable_path(), args)
	_check(guest_pid > 0, "the guest process started")

	var joined := await _wait_until(func() -> bool: return net.roster().size() == 2, 60.0)
	_check(joined and net.name_of(1) == "Player 2", "the guest joined as Player 2")
	_check(said.has("Player 2 joined."), "the host sees \"Player 2 joined.\"")
	var drawn := await _wait_until(func() -> bool: return net._remote.has(1), 15.0)
	_check(drawn, "the guest's body is drawn on the host (rule 21)")

	# Stand facing the guest for the screenshot and for Give / Pass range.
	await _frames(30)
	var g := net.friend_position(1)
	var me := g + Vector3(1.0, 0, -3.5)   # on the pond side of the join point, facing back at the guest
	main.player_controller.place(p, Transform3D(Basis.looking_at(Vector3(g.x, me.y, g.z) - me, Vector3.UP), me))
	await _frames(20)
	await _shot("01_host_sees_guest")

	# Rule 19: weed of a strain the guest has not earned is refused; a snack goes through.
	var strain := main.strain_catalogue.of_pond(&"lil_puffin_pond", 1)
	main.inventory.add_weed_home(p, strain, 3000)
	main.inventory.move_to_cooler(p, "strain", String(strain), 3000)
	var food := main.gear_db.foods()[0]
	main.inventory.add_food_home(p, food, 2)
	main.inventory.move_to_cooler(p, "food", String(food), 2)
	_check(net.give_targets(p).size() == 1, "the guest is a Give target within give_range_m")
	net.give(p, 1, "strain", String(strain))
	var refused := await _wait_until(func() -> bool: return said.has("Player 2 hasn't earned that one"), 10.0)
	_check(refused and main.inventory.cooler_amount(p, "strain", String(strain)) == 3000, "unearned weed is refused and nothing moves")
	net.give(p, 1, "food", String(food))
	var gave := await _wait_until(func() -> bool: return main.inventory.cooler_amount(p, "food", String(food)) == 1, 10.0)
	_check(gave, "a snack moves from the host's Cooler to the guest's")

	# Rule 18: pass a joint (Rolling Papers are shareable).
	main.inventory.give_item(p, &"rolling_papers")
	main.inventory.equip(p, &"rolling_papers")
	var before := main.inventory.cooler_amount(p, "strain", String(strain))
	_check(net.pass_to(1), "the host offers a pass")
	var paid := await _wait_until(func() -> bool: return main.inventory.cooler_amount(p, "strain", String(strain)) < before, 20.0)
	_check(paid and main.chill.meter(p) == 0.0, "the giver pays the grams and their own meter does not move")

	# Day, Night & Sleep rule 7 / Formula 4: the host in bed alone does not start the night; both in bed does.
	var starts: Array = []   # [reason, the guest's bed known to the host at that moment]
	main.events.overnight_started.connect(func(r: StringName) -> void: starts.append([r, net._beds.has(1)]))
	var day0 := main.day.day_number
	main.player_controller.place(p, main.scene_flow.current_area().wake_point(p))   # beside the bed
	await _frames(10)
	_check(String(main.day.bed_query(p, &"bed")["verb"]) == "Go to bed", "co-op bed prompt: \"Go to bed\" (UI Requirements)")
	var fade := await _watch_bed_fade(p, func() -> void: main.day.bed_use(p, &"bed"), "04a_host_lie_down_fade")
	_check(fade["ok"], "lie_down plays the %.2f s fade; the camera moves only on a black frame (Player Controller AC-40): %s" % [fade["s"], str(fade)])
	_check(main.player_controller.in_bed(p), "the host lies down and waits (Player Controller In Bed)")
	_check(main.day.players_in_bed() == 1 and main.day.players_connected() == 2, "Formula 4: 1 of 2 in bed")
	await _wait_until(func() -> bool: return false, 3.0)
	_check(starts.is_empty() and main.day.day_number == day0, "the host in bed alone does not start the night")
	_check(String(main.day.bed_query(p, &"bed")["verb"]) == "Get up", "in bed the prompt is \"Get up\"")
	_check(main.hud._bed.text == "Waiting for Player 2", "the host's HUD: \"Waiting for Player 2\" (HUD AC-12): %s" % main.hud._bed.text)
	await _shot("04_host_in_bed_waiting")
	# Get up and lie down again through the same fade (rule 22), before the guest goes to bed.
	var up := await _watch_bed_fade(p, func() -> void: main.day.bed_use(p, &"bed"))
	_check(up["ok"] and not main.player_controller.in_bed(p) and main.player_controller.state(p) == &"on_foot",
		"get_up plays the same fade and stands the host beside the bed: %s" % str(up))
	await _frames(5)
	var down := await _watch_bed_fade(p, func() -> void: main.day.bed_use(p, &"bed"))
	_check(down["ok"] and main.player_controller.in_bed(p), "back in bed through the fade")
	var slept := await _wait_until(func() -> bool: return main.day.day_number == day0 + 1, 60.0)
	_check(slept and starts.size() == 1 and starts[0][0] == &"bed" and bool(starts[0][1]),
		"both in bed: the overnight starts (reason bed) when the guest's bed reaches the host: %s" % str(starts))
	await _wait_until(func() -> bool: return not main.scene_flow.busy() and not main.day.is_handover_running(), 30.0)
	await _frames(10)
	_check(not main.player_controller.in_bed(p) and net._beds.is_empty() and main.hud._bed.text.is_empty(),
		"day %d: everyone wakes out of bed and the bed line is gone" % main.day.day_number)

	# Rule 13: the host's Go takes the party.
	var next := main.travel.pond_order(&"north_east")[1]
	main.travel._owned_ponds[next] = true
	await _frames(60)
	_check(main.travel.go(p, next), "the host's Go starts")
	await _wait_until(func() -> bool: return main.travel.current_pond() == next and not main.scene_flow.busy(), 30.0)
	await _frames(30)
	var g2 := net.friend_position(1)
	_check(g2.x != INF and g2.distance_to(main.player_controller.position(p)) > 0.5, "the guest arrived beside the host, not on top (slot spacing)")
	await _shot("02_host_after_trip")

	# Out on the water for the bump.
	main.player_controller.set_travel_state(p, &"kayak")
	main.player_controller.place(p, main.scene_flow.current_area().launch_point.global_transform)
	await _frames(5)
	# Formula 7 on the host: a head-on Rental ram tips both kayaks (closing 9 > 5).
	var here := main.player_controller.position(p)
	main.player_controller._slots[p]["vel"] = Vector3(4.5, 0, 0)
	net.debug_inject_state(1, {"p": [here.x + 0.5, here.y, here.z], "v": [-4.5, 0.0], "st": "kayak", "pond": String(next)})
	net._slots[0]["state"] = {"p": [here.x, here.y, here.z], "v": [4.5, 0.0], "st": "kayak", "pond": String(next)}
	net._bumps(Time.get_ticks_msec() / 1000.0)
	_check(main.player_controller.is_capsized(p), "a head-on ram at 4.5 + 4.5 m/s capsizes the host's Rental (Formula 7)")
	await _frames(20)
	await _shot("03_host_capsized")
	await _wait_until(func() -> bool: return not main.player_controller.is_capsized(p), 6.0)

	# Rule 7: the guest Bounces; its record waits; it rejoins; rule 8: Send home.
	var left := await _wait_until(func() -> bool: return said.has("Player 2 paddled home."), 60.0)
	_check(left and net.roster().size() == 1, "Bounce: \"Player 2 paddled home.\" and the roster shrinks")
	_check(net._guest_records.size() == 1, "the guest's record is kept for the host's save (rule 17)")
	var rejoined := await _wait_until(func() -> bool: return net.roster().size() == 2, 30.0)
	_check(rejoined, "the guest rejoined")
	await _frames(60)
	_check(net.send_home(1) and net.roster().size() == 1, "Send home removes the guest")

	# The guest's own checks.
	await _wait_until(func() -> bool: return not OS.is_process_running(guest_pid), 40.0)
	var f := FileAccess.open(GUEST_RESULT, FileAccess.READ)
	_check(f != null, "the guest wrote its results")
	if f != null:
		for l in f.get_as_text().split("\n"):
			print(l)
			if l.begins_with("FAIL"):
				failures.append(l)
	if OS.is_process_running(guest_pid):
		OS.kill(guest_pid)

	print("FAILURES: %d" % failures.size())
	for x in failures:
		print("  - ", x)
	net.close_pond()
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)
