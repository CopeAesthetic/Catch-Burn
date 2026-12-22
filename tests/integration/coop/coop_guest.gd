extends SceneTree
## The guest half of the co-op run-and-observe (Multiplayer rules 5-9, 13, 18-19). Started by
## coop_host_capture.gd as a second game process; joins from the title over ENet on localhost.
## Writes its PASS/FAIL lines to user://coop_guest_result.txt for the host to print.

const OUT := "res://production/qa/evidence/coop-2026-12-21/"
const RESULT := "user://coop_guest_result.txt"

var main: Main
var lines: PackedStringArray = []
var said: PackedStringArray = []
var ended: Array = []
var port := 0
var code := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--port="):
			port = int(a.trim_prefix("--port="))
		elif a.begins_with("--code="):
			code = a.trim_prefix("--code=")
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DisplayServer.window_set_position(Vector2i(80, 80))
	SaveLoad.default_root = "user://test_saves_coop_guest"
	main = (load("res://src/main/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	_run.call_deferred()


func _check(cond: bool, what: String) -> void:
	var l := ("PASS " if cond else "FAIL ") + "[guest] " + what
	print(l)
	lines.append(l)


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


func _shot(n: String) -> void:
	await _frames(4)
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + n + ".png"))


func _run() -> void:
	await _frames(30)
	var net := main.net
	net.set_to_title(func(line: String) -> void: ended.append(line))
	main.events.message_posted.connect(func(_p: int, t: String) -> void: said.append(t))
	var p := main.session.local_player()

	# Rule 6 check 1: a wrong code is refused and the guest is back at the title with the line.
	main.join_friend("127.0.0.1", "AAA-AAA", port)
	await _wait_until(func() -> bool: return not ended.is_empty(), 20.0)
	_check(ended.size() == 1 and ended[0] == "No pond with that code.", "a wrong code: \"No pond with that code.\"")
	_check(net.role() == NetSession.Role.SOLO, "refused: the guest is solo again")
	main.save_load.guest = false

	# Typed lower case with a space (Formula 1), the join is accepted.
	net.join_session("127.0.0.1", code.to_lower().insert(3, " "), port)
	main.save_load.guest = true
	var joined := await _wait_until(func() -> bool: return net.my_slot() == 1 and net.roster().size() == 2, 20.0)
	_check(joined and net.is_guest(), "joined as slot 2 (rule 1's lowest free slot)")
	_check(said.has("Fishing at Player 1's: what you catch here stays in Player 1's world. Your looks come home with you."), "first-join notice (rule 9)")
	await _wait_until(func() -> bool: return not main.scene_flow.busy(), 10.0)
	_check(main.day.follower, "the clock follows the host's (rule 10)")
	var host_seen := await _wait_until(func() -> bool: return net._remote.has(0), 10.0)
	_check(host_seen and String(net._remote[0]["tag"].text).begins_with("Player 1"), "the host is drawn with a name tag (rule 21)")
	await _wait_until(func() -> bool: return false, 3.0)   # the host walks over
	var me := main.player_controller.position(p)
	var h := net.friend_position(0)
	main.player_controller.place(p, Transform3D(Basis.looking_at(Vector3(h.x, me.y, h.z) - me, Vector3.UP), me))
	await _frames(10)
	await _shot("02_guest_sees_host")

	# Rule 19: the host's gift arrives in the Cooler.
	var got := await _wait_until(func() -> bool: return main.inventory.cooler_food_count(p) > 0, 30.0)
	_check(got, "the host's snack arrived in the guest's Cooler (rule 19)")

	# Rule 18: the host passes; the guest takes it.
	var offered := await _wait_until(func() -> bool: return not net._offer.is_empty(), 30.0)
	_check(offered and said.size() > 0 and said[-1].contains("passing"), "the pass offer shows: \"[giver]'s passing [strain]: E to hit it\"")
	net.take_offer()
	var hit := await _wait_until(func() -> bool: return main.chill.meter(p) > 0.0, 10.0)
	_check(hit, "taking the pass fills the guest's Chill Meter")

	# Day, Night & Sleep rule 7 / Formula 4: the host lies down first; the night waits for the guest.
	var host_in_bed := await _wait_until(func() -> bool: return net._beds.has(0), 60.0)
	_check(host_in_bed, "the host's bed reaches the guest")
	await _frames(5)
	_check(main.hud._bed.text == "Player 1's in bed", "the guest's HUD: \"Player 1's in bed\" (HUD AC-12): %s" % main.hud._bed.text)
	await _shot("04_guest_sees_host_in_bed")
	var day0 := main.day.day_number
	await _wait_until(func() -> bool: return false, 8.0)   # the host lies down, gets up and lies down again
	_check(main.day.day_number == day0 and not main.day.is_handover_running(), "with only the host in bed the night has not started")
	_check(String(main.day.bed_query(p, &"bed")["verb"]) == "Go to bed", "the guest's bed prompt: \"Go to bed\"")
	main.day.bed_use(p, &"bed")
	_check(main.player_controller.is_fading(p) and not main.player_controller.in_bed(p), "the guest's lie_down starts with the fade, not a cut")
	var lay := await _wait_until(func() -> bool: return main.player_controller.in_bed(p) or main.day.is_handover_running(), 2.0)
	_check(lay, "the guest lies down at black")
	var slept := await _wait_until(func() -> bool: return main.day.day_number == day0 + 1, 60.0)
	_check(slept, "both in bed: the night starts for the guest too (day %d)" % main.day.day_number)
	await _wait_until(func() -> bool: return not main.scene_flow.busy() and not main.day.is_handover_running(), 30.0)
	await _frames(10)
	_check(not main.player_controller.in_bed(p) and main.hud._bed.text.is_empty(), "the guest wakes out of bed, no bed line")

	# Rule 13: a guest's Go is refused; the host's trip moves the guest.
	var next := main.travel.pond_order(&"north_east")[1]
	main.travel._owned_ponds[next] = true
	main.travel.go(p, next)
	_check(said.has("Player 1 picks the pond"), "a guest's Go: \"Player 1 picks the pond\"")
	var moved := await _wait_until(func() -> bool: return main.travel.current_pond() == next and not main.scene_flow.busy(), 40.0)
	_check(moved, "the host's trip takes the guest to the same pond (rule 13)")
	await _shot("03_guest_followed_trip")

	# Rule 7: Bounce. Rule 17: the record waits in the host's save; the rejoin restores it.
	await _wait_until(func() -> bool: return false, 8.0)   # the host runs its ram check first
	main.inventory.add_beer(p, 3)
	net.leave_session()
	await _frames(20)
	_check(net.role() == NetSession.Role.SOLO, "Bounce leaves the session")
	main.inventory.take_beer(p)
	main.inventory.take_beer(p)
	main.inventory.take_beer(p)
	await _frames(60)
	net.join_session("127.0.0.1", code, port)
	var back := await _wait_until(func() -> bool: return net.is_guest() and net.roster().size() == 2, 20.0)
	_check(back and said.has("Back at Player 1's pond."), "rejoining the same host restores the guest's record")
	_check(main.inventory.beer(p) == 3, "the restored record has the beer the guest left with")

	# Rule 8: Send home.
	var sent := await _wait_until(func() -> bool: return not ended.is_empty() and ended[-1] == "Player 1 sent you home.", 30.0)
	_check(sent, "Send home: \"Player 1 sent you home.\"")

	var f := FileAccess.open(RESULT, FileAccess.WRITE)
	f.store_string("\n".join(lines))
	f.close()
	main.save_load.wait_for_write()
	main.audio.wait_ready()
	quit(0)
