extends SceneTree
## Player Controller AC-31 (rule 9): the edge walker. Boots the real main scene into the home level
## and, for each edge of the shack, porch, path and dock, places a player on foot facing it and
## holds `move` forward for 10 s through Settings & Input's handle_event. The body must never enter
## the water, leave the walkable area or be placed anywhere (no jump; AC-32: never at the shack
## door). Then a route from the shack to the dock's end is sampled for steps over step_height_m
## and slopes over floor_max_angle_deg. Screenshots go to production/qa/evidence/edge-walker-2026-12-21/.
## Run: godot --path . -s res://tests/integration/edge_walker/edge_walker_capture.gd

const OUT := "res://production/qa/evidence/edge-walker-2026-12-21/"
const HOLD_S := 10.0
const FLOOR_Y := 0.55            # standing height of the shack floor, porch, path and dock (top 0.5)
const STEP_HEIGHT_M := 0.3       # Player Controller Reference values
const FLOOR_MAX_ANGLE_DEG := 40.0
## The walkable area (rule 9: the shack inside, the porch, the path and the dock), as xz rects:
## [x0, z0, x1, z1]. The yard is the clearing the path crosses between the porch and the bank.
const WALKABLE := {
	"shack and porch": [-5.0, 3.4, 5.0, 14.0],
	"yard and path": [-16.0, -5.0, 16.0, 18.0],
	"dock": [-1.2, -18.0, 1.2, -5.0],
}
## Each probe: a name, where the body starts (x, z) and its yaw (0 faces north to the dock, 90 west).
const PROBES := [
	["shack west wall", -2.0, 10.0, 90.0],
	["shack east wall", 2.0, 11.0, -90.0],
	["shack back wall", 1.5, 10.0, 180.0],
	["shack front wall beside the door", -2.5, 8.0, 0.0],
	["porch west end", -3.0, 4.7, 90.0],
	["porch east end", 3.0, 4.7, -90.0],
	["bank west of the dock", -3.0, -2.0, 0.0],
	["bank east of the dock", 3.0, -2.0, 0.0],
	["path west side", 0.0, 0.0, 90.0],
	["dock west side", 0.0, -12.0, 90.0],
	["dock east side", 0.0, -12.0, -90.0],
	["dock end", 0.0, -15.0, 0.0],
	["behind the shack", 0.0, 15.0, 180.0],
]
## The route checked for steps and slopes: shack, door, porch, path, dock end (x, z).
const ROUTE := [[-3.0, 10.0], [0.0, 7.0], [0.0, 4.7], [0.0, 0.0], [0.0, -5.0], [0.0, -17.5]]

var main: Main
var failures: PackedStringArray = []


func _initialize() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	SaveLoad.default_root = "user://test_saves_edge_walker"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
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


func _shot(n: String) -> void:
	await _frames(3)
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + n + ".png"))
	print("shot: ", n)


func _check(cond: bool, what: String) -> void:
	print(("PASS " if cond else "FAIL ") + what)
	if not cond:
		failures.append(what)


func _walkable(pos: Vector3) -> bool:
	for r: Array in WALKABLE.values():
		if pos.x >= r[0] and pos.x <= r[2] and pos.z >= r[1] and pos.z <= r[3]:
			return true
	return false


func _in_water(pos: Vector3) -> bool:
	var dock: Array = WALKABLE["dock"]
	var on_dock: bool = pos.x >= dock[0] and pos.x <= dock[2] and pos.z >= dock[1] and pos.z <= dock[3]
	return pos.y < 0.3 or (main.scene_flow.current_area().water_rect.has_point(Vector2(pos.x, pos.z)) and not on_dock)


## One probe: place on foot facing the edge, hold W for HOLD_S, watch every frame.
func _probe(p: int, name: String, x: float, z: float, yaw: float, shot: String) -> void:
	var pc := main.player_controller
	pc.place(p, Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), Vector3(x, FLOOR_Y, z)))
	pc._slots[p]["pitch"] = -10.0
	await _frames(5)
	var last := pc.position(p)
	var wet := false
	var left := false
	var jumped := false
	var worst := last
	var t := 0.0
	_key(KEY_W, true)
	while t < HOLD_S:
		await process_frame
		t += main.get_process_delta_time()
		var pos := pc.position(p)
		if _in_water(pos) and not wet:
			wet = true
			worst = pos
		if not _walkable(pos) and not left:
			left = true
			worst = pos
		if pos.distance_to(last) > 1.0:
			jumped = true   # a placement, not a step (AC-32: no placement while held against an edge)
		last = pos
		if shot != "" and t >= HOLD_S * 0.5:
			await _shot(shot)
			shot = ""
	_key(KEY_W, false)
	await _frames(5)
	var where := " (at %.1f, %.1f, %.1f)" % [worst.x, worst.y, worst.z]
	_check(not wet, "%s: never enters the water%s" % [name, where if wet else ""])
	_check(not left, "%s: never leaves the walkable area%s" % [name, where if left and not wet else ""])
	_check(not jumped and pc.state(p) == &"on_foot", "%s: no placement during the hold" % name)


## The route's floor, sampled every 0.1 m: no step over STEP_HEIGHT_M, no slope over the limit.
func _check_route() -> void:
	var space := main.player_controller.players_root().get_world_3d().direct_space_state
	var worst_step := 0.0
	var worst_slope := 0.0
	var misses := 0
	var prev_y := NAN
	for i in ROUTE.size() - 1:
		var a := Vector2(float(ROUTE[i][0]), float(ROUTE[i][1]))
		var b := Vector2(float(ROUTE[i + 1][0]), float(ROUTE[i + 1][1]))
		var n := maxi(1, int(ceil(a.distance_to(b) / 0.1)))
		for j in n + 1:
			var q := a.lerp(b, float(j) / n)
			var ray := PhysicsRayQueryParameters3D.create(Vector3(q.x, 2.5, q.y), Vector3(q.x, -3.0, q.y), CollisionLayers.SOLID)
			var hit := space.intersect_ray(ray)
			if hit.is_empty():
				misses += 1
				continue
			var y := float((hit["position"] as Vector3).y)
			if not is_nan(prev_y):
				worst_step = maxf(worst_step, absf(y - prev_y))
			prev_y = y
			worst_slope = maxf(worst_slope, rad_to_deg((hit["normal"] as Vector3).angle_to(Vector3.UP)))
	_check(misses == 0, "the route from the shack to the dock end has floor all the way (%d gaps)" % misses)
	_check(worst_step <= STEP_HEIGHT_M, "no step over %.1f m on the route (largest %.2f m)" % [STEP_HEIGHT_M, worst_step])
	_check(worst_slope <= FLOOR_MAX_ANGLE_DEG, "no slope over %.0f deg on the route (steepest %.1f deg)" % [FLOOR_MAX_ANGLE_DEG, worst_slope])


func _run() -> void:
	await _frames(40)
	var p := 0
	_check(main.scene_flow.current_area().area_id == &"lil_puffin_pond", "the home level is loaded")
	for pr: Array in PROBES:
		var shot := "01_dock_end_hold" if pr[0] == "dock end" else ("02_bank_hold" if pr[0] == "bank east of the dock" else "")
		await _probe(p, pr[0], pr[1], pr[2], pr[3], shot)
	_check_route()
	print("EDGE WALKER: %d failures" % failures.size())
	for f in failures:
		print("  - " + f)
	quit(1 if failures.size() > 0 else 0)
