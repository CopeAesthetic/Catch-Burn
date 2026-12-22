extends SceneTree
## Pre-alpha run-and-observe (coding-standards: "A parse check is not a run").
## Boots the real main scene, drives the loop through Settings & Input's handle_event and the
## modules' own commands, and saves screenshots to production/qa/evidence/prealpha-2026-12-16/.
## Run: godot --path . -s res://tests/integration/prealpha/prealpha_capture.gd

const OUT := "res://production/qa/evidence/prealpha-2026-12-16/"

var main: Main
var failures: PackedStringArray = []


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	SaveLoad.default_root = "user://test_saves_prealpha"
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	main.skip_menu = true
	root.add_child(main)
	_run.call_deferred()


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


func _aim(p: int, yaw_deg: float, pitch_deg: float) -> void:
	main.player_controller._slots[p]["yaw"] = yaw_deg
	main.player_controller._slots[p]["pitch"] = pitch_deg


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


func _shot(n: String) -> void:
	await _frames(3)
	var img := root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT + n + ".png"))
	print("shot: ", n)


func _check(cond: bool, what: String) -> void:
	print(("PASS " if cond else "FAIL ") + what)
	if not cond:
		failures.append(what)


func _run() -> void:
	await _frames(40)
	var p := 0
	await _shot("01_wake_in_shack")
	# Face the door and walk out to the dock.
	var pc := main.player_controller
	pc.place(p, Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0.55, 9)))
	await _frames(5)
	_key(KEY_W, true)
	await _wait(1.5)   # to the shut door (2.5 m/s walk, Player Controller Formula 1 default)
	_check(pc.aim_origin(p).z > 6.0, "the door is shut: walking stops at it")
	_key(KEY_W, false)
	await _tap(KEY_E)
	await _wait(1.2)   # the door's fade out and in (Pond & Area Travel rule 10)
	_key(KEY_W, true)
	await _wait(3.0)
	_key(KEY_W, false)
	await _frames(10)
	_check(pc.aim_origin(p).z < 0.0, "walked out of the shack toward the dock")
	await _shot("02_dock_from_shore")
	# Look at the berth kayak and board it.
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)), Vector3(0.9, 0.55, -10.5)))
	_aim(p, -90.0, -55.0)
	await _frames(6)
	await _shot("03_dock_prompt_kayak")
	await _tap(KEY_E)
	await _wait(5.5)   # fade 0.4 + push-off 4.0 + fade 0.4 (Scene Flow defaults)
	_check(pc.in_kayak(p), "boarded the kayak (push-off transition)")
	# Paddle north, set time to mid-afternoon for long shade.
	main.day.time_of_day = 15.5
	_key(KEY_W, true)
	await _wait(2.5)
	_key(KEY_W, false)
	await _frames(20)
	await _shot("04_paddling_pond")
	# Aim west toward the shaded bank and cast.
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3(-18, 0, -40)))
	await _frames(5)
	_key(KEY_SPACE, true)
	await _wait(0.6)
	await _shot("05_cast_charge")
	_key(KEY_SPACE, false)
	await _wait(1.0)
	_check(main.casting.state(p) == &"waiting" or main.casting.state(p) == &"bite" or main.casting.state(p) == &"tangled", "cast landed (state %s)" % main.casting.state(p))
	if main.casting.state(p) == &"tangled":
		await _shot("05b_tangled")
		for i in 16:
			await _tap(KEY_SPACE)
		_key(KEY_SPACE, true)
		await _frames(10)
		_key(KEY_SPACE, false)
		await _frames(60)
	# Wait for FISH ON.
	var waited := 0
	while main.bite.state(p) != &"biting" and waited < 150:
		await _wait(0.1)
		waited += 1
	_check(main.bite.state(p) == &"biting", "FISH ON within 15 s")
	await _shot("06_fish_on")
	await _tap(KEY_SPACE)
	await _wait(0.2)
	_check(not main.needle.fight(p).is_empty(), "hook set starts the needle fight")
	await _shot("07_needle_gauge")
	# Fight: stop the needle when it is inside a zone.
	var guard := 0
	while not main.needle.fight(p).is_empty() and guard < 3000:
		var f := main.needle.fight(p)
		var pos := float(f["pos"])
		var g: Vector2 = f["green"]
		if float(f["pause"]) <= 0.0 and bool(f["armed"]) and pos > g.x + 0.01 and pos < g.y - 0.01:
			_key(KEY_SPACE, true)
			await _frames(1)
			_key(KEY_SPACE, false)
		await _frames(1)
		guard += 1
	await _frames(4)
	_check(main.inventory.stringer(p).size() == 1, "fish landed onto the stringer")
	await _shot("08_catch_banner")
	# Land the other Commons quickly through the same chain (deterministic helper: hook + win).
	for i in 8:
		await _catch_one(p)
	_check(main.strains.highest_unlocked_tier(p, &"lil_puffin_pond") >= 1, "logging all Commons unlocks Reggie")
	await _tap(KEY_TAB)
	await _frames(5)
	await _shot("09_unc_log")
	await _tap(KEY_TAB)
	# Back to the dock, call The Guy, Quick Sell, then drop into the box at the shack.
	# Player Controller Formula 8: 6 m off the dock's end, nothing is offered.
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(180.0)), Vector3(0, 0, -24.0)))
	_aim(p, 180.0, -10.0)
	await _frames(5)
	_check(not pc.at_berth(p) and main.interaction.focused(p) == null, "away from the berth: no Get out")
	# At the berth, slow, with the view turned 90 deg away from the dock: Get out still shows (Interaction rule 5).
	pc.place(p, Transform3D(Basis.IDENTITY, Vector3(2.2, 0, -10.5)))
	_aim(p, -90.0, -10.0)
	await _frames(5)
	var fo: Interactable = main.interaction.focused(p)
	_check(pc.at_berth(p) and fo != null and fo.owner_kind == &"ladder", "at the berth: Get out is the target, no aiming")
	# Interaction AC-25: a line out (a stub waiting line) dims Get out with "Line is out"; a press
	# sends no use and raises one use_refused; when the hold lets go it is Ready on the next step.
	var refusals := [0]
	main.events.use_refused.connect(func(_pl: int) -> void: refusals[0] += 1)
	main.casting._p[p]["state"] = &"waiting"
	await _frames(5)
	_check(pc.paddle_holds(p).has(&"casting"), "a line in the water holds the paddle by name")
	_check(main.hud._prompt.text == "[E] Dock: Line is out" and main.hud._prompt.modulate.a < 1.0,
		"a line out dims Get out: Line is out")
	await _shot("09b_get_out_line_is_out")
	await _tap(KEY_E)
	await _frames(5)
	_check(pc.in_kayak(p) and not main.scene_flow.busy() and refusals[0] == 1, "E on the dimmed prompt sends no use, one use_refused")
	main.casting._p[p]["state"] = &"idle"
	await _frames(3)
	_check(main.hud._prompt.text == "[E] Get out Dock" and is_equal_approx(main.hud._prompt.modulate.a, 1.0),
		"the line reeled in: Get out is Ready again")
	await _tap(KEY_E)
	# Scene Flow rule 8: a fresh hold of E during the climb-out skips it (2.5 s cutscene).
	await _wait(0.6)
	_key(KEY_E, true)
	await _wait(0.8)
	_key(KEY_E, false)
	await _wait(0.6)
	_check(not main.scene_flow.busy(), "holding E skips the climb-out cutscene")
	_check(not pc.in_kayak(p), "climbed out onto the dock")
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)), Vector3(-0.3, 0.55, -6.2)))
	_aim(p, -90.0, -20.0)
	await _frames(6)
	await _tap(KEY_E)
	await _frames(5)
	await _shot("10_dock_payphone")
	main.dock_screen.close()
	await _frames(3)
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)), Vector3(2.8, 0.55, 7.4)))
	await _frames(6)
	await _tap(KEY_E)
	await _frames(3)
	main.session.request(GameCommand.make(&"drop_catches", p))
	main.dock_screen.open(p, &"drop_box")
	await _frames(3)
	await _shot("11_drop_box")
	main.dock_screen.close()
	_check(main.deliveries.box_count() > 0, "catches dropped in the box")
	# Sleep: the overnight pays the box.
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3(-2.4, 0.55, 12.4)))
	_aim(p, 90.0, -35.0)
	await _frames(6)
	await _shot("11b_bed_prompt")
	await _tap(KEY_E)
	await _wait(3.5)
	_check(main.day.day_number == 2, "bed starts the overnight; day 2")
	_check(main.deliveries.has_pending(p), "Jimmy's payout waits in the box")
	main.session.request(GameCommand.make(&"collect", p))
	_check(main.economy.cash(p) > 0, "collected cash")
	# Smoke: give a gram of Reggie in the cooler, smoke on the water, see the vibrance.
	main.inventory.add_weed_home(p, &"bluegill_dream", 2000)
	main.inventory.pack_cooler(p)
	pc.place(p, Transform3D(Basis(Vector3.UP, 0.0), Vector3(-0.3, 0.55, -8.0)))
	main.day.time_of_day = 19.6
	_key(KEY_F, true)
	await _wait(5.0)
	_key(KEY_F, false)
	await _wait(1.5)
	_check(main.chill.meter(p) > 0.0, "smoking fills the Chill Meter")
	await _shot("12_smoked_dusk")
	print("RESULT: %d failures" % failures.size())
	for f in failures:
		print("  - ", f)
	main.audio.wait_ready()
	quit(1 if failures.size() > 0 else 0)


## One full catch through the real chain: cast, wait, hook, win the needle.
func _catch_one(p: int) -> void:
	var pc := main.player_controller
	# Casting rule 9: a press while the line is Recovering is ignored, so wait for Idle.
	var r := 0
	while main.casting.state(p) != &"idle" and r < 120:
		await _frames(1)
		r += 1
	# Make room first, so the stringer is never left empty after the last catch.
	if main.inventory.stringer(p).size() >= main.inventory.stringer_slots(p):
		main.inventory.take_all_catches(p)
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3(-15, 0, -40)))
	await _frames(3)
	_key(KEY_SPACE, true)
	await _wait(0.4)
	_key(KEY_SPACE, false)
	var w := 0
	while main.bite.state(p) != &"biting" and w < 150:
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
