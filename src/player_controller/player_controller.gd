class_name PlayerController
extends Node
## Player Controller (Core). Per slot a foot body and a kayak body, both CharacterBody3D (ADR-0006 D1),
## the camera with our own interpolation (D3), aim_ray (D6), place (D7) and the push-off /
## climb-out transitions through Scene Flow; outside pushes and the soft capsize (rules 18-20, Formula 6),
## called only by NetSession on the host's instruction (ADR-0015 point 4).

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _frame: RetroFrame
var _flow: SceneFlow
var _gear: GearDB
var _k: Dictionary
var _players_root: Node3D
var _slots: Dictionary = {}     # int -> Dictionary (bodies, camera, state, yaw, pitch, vel, prev, cur)
var _kayak_loadout: Callable    # (player) -> Array, registered by Inventory
var _camera_bob := 1.0          # Settings & Input's Camera bob, 0-1 (multiplies sway_scale)
var _paddle_holds: Dictionary = {}   # hold name -> Callable(player) -> bool (rule 13)
var _fades: Dictionary = {}          # player -> BedFade while lie_down / get_up fades (rule 22)
var _fade_applying := false          # true while a fade's own placement runs (it must not cancel itself)
var _fade_cover: ColorRect           # the local player's fade, on UILayers.PLAYER_FADE


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("walk_speed", 1, 5).knob("walk_response", 4, 30).knob("walk_stop_epsilon", 0.005, 0.05) \
		.knob("paddle_max_base", 2.5, 8).knob("paddle_response", 0.4, 3).knob("line_out_response_mult", 1, 10) \
		.knob("reverse_ratio", 0.3, 1).knob("kayak_stop_epsilon", 0.005, 0.05).knob("kayak_turn_rate_deg", 30, 180) \
		.knob("head_turn_max_deg", 45, 120).knob("foot_pitch_min_deg", -85, -60).knob("foot_pitch_max_deg", 60, 85) \
		.knob("kayak_pitch_min_deg", -60, -20).knob("kayak_pitch_max_deg", 15, 45).knob("look_sens", 0.01, 2) \
		.knob("eye_height_m", 0.5, 2.5).knob("kayak_eye_height_m", 0.3, 2).knob("kayak_radius_m", 0.2, 2) \
		.knob("floor_max_angle_deg", 10, 60).knob("field_of_view_deg", 50, 110).knob("bank_slide", 0, 1) \
		.knob("gravity", 1, 40).knob("placeholder_fade_s", 0.05, 3).knob("tip_resistance_base", 2, 12) \
		.knob("bump_velocity_cap_mps", 1, 8).knob("capsize_duration_s", 1.5, 6).knob("capsize_grace_s", 2, 10) \
		.knob("sway_scale", 0, 1).knob("sway_bob_m", 0, 0.06).knob("sway_bob_rad_s", 0.5, 3) \
		.knob("sway_roll_deg_per_mps", 0, 1.5).knob("sway_roll_max_deg", 0, 6).knob("sway_roll_rad_s", 0.5, 5) \
		.knob("berth_radius_m", 1.5, 6).knob("berth_max_speed_mps", 0.5, 3).knob("berth_exit_factor", 1, 2) \
		.knob("bed_yaw_max_deg", 0, 90).knob("bed_pitch_min_deg", -45, 0).knob("bed_pitch_max_deg", 0, 80)


# --- Formulas (static, unit-tested) ---------------------------------------------------

## Formula 1 and 4's easing: [param v] moves toward [param target] by 1 - e^(-k dt), exact for any step.
static func ease_toward(v: float, target: float, k: float, dt: float) -> float:
	return v + (target - v) * (1.0 - exp(-k * dt))


## Formula 1: one step of the horizontal walk velocity. Snaps to 0 below [param eps] with no input.
static func walk_step(v: Vector2, target: Vector2, response: float, dt: float, eps: float, moving: bool) -> Vector2:
	var out := v + (target - v) * (1.0 - exp(-response * dt))
	if not moving and out.length() < eps:
		return Vector2.ZERO
	return out


## Formula 4: the wanted speed along the heading. Reverse is a share of forward; 0 while held.
static func kayak_target_speed(move_y: float, v_max: float, reverse_ratio: float, held: bool) -> float:
	if held:
		return 0.0
	return move_y * v_max if move_y >= 0.0 else move_y * reverse_ratio * v_max


## Formula 3: the heading after [param dt] of turn axis [param move_x] (positive turns right). The
## heading is a Godot yaw in degrees (counter-clockwise from above), so a right turn lowers it.
static func heading_step(heading: float, move_x: float, rate_deg: float, dt: float) -> float:
	return wrapf(heading - move_x * rate_deg * dt, -180.0, 180.0)


## Formula 2 in the kayak: the camera yaw kept within [param max_deg] of the heading. The excess is
## discarded, so a reverse responds at once. Returns heading + head_yaw (not wrapped).
static func clamp_head(heading: float, camera_yaw: float, max_deg: float) -> float:
	return heading + clampf(wrapf(camera_yaw - heading, -180.0, 180.0), -max_deg, max_deg)


## Formula 7: the kayak's view sway at [param t] seconds since boarding and [param speed] m/s.
## Returns (bob_y in metres, roll in degrees). Drawn on the camera only, never on aim_ray (rule 6).
## [param setting] is the player's Camera bob setting (0-1), which multiplies sway_scale.
static func sway(t: float, speed: float, k: Dictionary, setting: float = 1.0) -> Vector2:
	var scale := float(k["sway_scale"]) * clampf(setting, 0.0, 1.0)
	var bob := scale * float(k["sway_bob_m"]) * sin(float(k["sway_bob_rad_s"]) * t)
	var amp := minf(float(k["sway_roll_deg_per_mps"]) * speed, float(k["sway_roll_max_deg"]))
	return Vector2(bob, scale * amp * sin(float(k["sway_roll_rad_s"]) * t))


## Formula 8: the next at_berth from the last one [param was]. It turns true inside [param radius]
## and at or under [param max_speed]; once true it holds until either is exceeded by
## [param exit_factor], so the prompt does not flicker at the edge. False out of the Kayak state.
static func berth_step(was: bool, dist: float, speed: float, radius: float, max_speed: float,
		exit_factor: float, in_kayak_state: bool) -> bool:
	if not in_kayak_state:
		return false
	if was:
		return dist <= radius * exit_factor and speed <= max_speed * exit_factor
	return dist <= radius and speed <= max_speed


## Reference values / AC-31: a launch point must lie more than radius x exit_factor from a berth
## (horizontal distance), so at_berth is false the moment boarding ends (rule 15).
static func launch_clear(launch: Vector3, berth: Vector3, radius: float, exit_factor: float) -> bool:
	return Vector2(launch.x - berth.x, launch.z - berth.z).length() > radius * exit_factor


## The area check Scene Flow runs on every area load: [param area]'s launch point against each of
## its berth markers, with [param k]'s berth_radius_m and berth_exit_factor. Names each failure.
static func check_area(area: AreaRoot, k: Dictionary, report: DataReport) -> bool:
	if area.launch_point == null:
		return true   # the area's own check names a missing marker
	var radius := float(k["berth_radius_m"])
	var factor := float(k["berth_exit_factor"])
	var ok := true
	if area.dock_rect.has_area():
		if area.dock_distance(0, area.launch_point.global_position) <= radius * factor:
			report.add("area %s" % area.area_id, "launch_point",
				"must be more than berth_radius_m x berth_exit_factor (%.2f m) from the dock" % (radius * factor))
			ok = false
		return ok
	for b: Marker3D in area.berths:
		if b != null and not launch_clear(area.launch_point.global_position, b.global_position, radius, factor):
			report.add("area %s" % area.area_id, "launch_point",
				"must be more than berth_radius_m x berth_exit_factor (%.2f m) from berth %s" % [radius * factor, b.name])
			ok = false
	return ok


## Rule 13: the names of the paddle holds that are up for [param player]. [param holds] maps a
## hold's name to its owner's reader; each is read on its own, so one letting go frees no other.
static func active_holds(holds: Dictionary, player: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for name: StringName in holds:
		var held: Callable = holds[name]
		if held.is_valid() and bool(held.call(player)):
			out.append(name)
	return out


## Interaction rule 5: the answer for "Get out" given the holds that are up. Refused (dimmed, no
## tint) while any hold is up, with "Line is out" for the `casting` hold; for the smoking hold
## alone there is no text, so the dimmed prompt shows the verb.
static func get_out_answer(holds: Array[StringName]) -> Dictionary:
	if holds.is_empty():
		return {"usable": true, "verb": "Get out", "label": "Dock"}
	return {"usable": false, "refused": true, "verb": "Get out", "label": "Dock",
		"text": "Line is out" if holds.has(&"casting") else ""}


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame,
		day: DayNightSleep, flow: SceneFlow, gear: GearDB, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_frame = frame
	_flow = flow
	_gear = gear
	_k = knobs
	_players_root = Node3D.new()
	_players_root.name = "Players"
	frame.get_world_viewport().add_child(_players_root)
	for p in session.players():
		_build_slot(p)
	day.register_wake_placer(_wake_place)
	var layer := CanvasLayer.new()
	layer.layer = UILayers.PLAYER_FADE
	add_child(layer)
	_fade_cover = ColorRect.new()
	_fade_cover.color = Color(0, 0, 0, 0)
	_fade_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_cover.visible = false
	layer.add_child(_fade_cover)
	day.register_bed_body(lie_down, get_up, in_bed)
	flow.register_area_check(func(area: AreaRoot, report: DataReport) -> bool: return check_area(area, _k, report))


func _build_slot(p: int) -> void:
	var foot := CharacterBody3D.new()
	foot.name = "Foot%d" % p
	foot.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	foot.up_direction = Vector3.UP
	foot.floor_max_angle = deg_to_rad(float(_k["floor_max_angle_deg"]))
	foot.collision_layer = CollisionLayers.FOOT_BODY
	foot.collision_mask = CollisionLayers.SOLID | CollisionLayers.FOOT_WALL
	var cap := CollisionShape3D.new()
	var cs := CapsuleShape3D.new()
	cs.radius = 0.3
	cs.height = 1.7
	cap.shape = cs
	cap.position.y = 0.85
	foot.add_child(cap)
	_players_root.add_child(foot)
	var kayak := CharacterBody3D.new()
	kayak.name = "Kayak%d" % p
	kayak.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	kayak.wall_min_slide_angle = 0.0
	kayak.collision_layer = CollisionLayers.KAYAK
	kayak.collision_mask = CollisionLayers.SOLID
	var kc := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = float(_k["kayak_radius_m"])
	cyl.height = 1.0
	kc.shape = cyl
	kayak.add_child(kc)
	var hull := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.7, 0.35, 3.0)
	hull.mesh = hm
	hull.material_override = _frame.make_land_material(Color("#d8a23a"))
	hull.position.y = -0.05
	hull.name = "Hull"
	kayak.add_child(hull)
	kayak.process_mode = Node.PROCESS_MODE_DISABLED
	kayak.visible = false
	_players_root.add_child(kayak)
	var cam := Camera3D.new()
	cam.fov = float(_k["field_of_view_deg"])
	cam.far = _frame.fog_end_m()
	cam.near = 0.05
	_players_root.add_child(cam)
	cam.current = p == _session.local_player()
	_slots[p] = {"foot": foot, "kayak": kayak, "hull": hull, "cam": cam, "state": &"on_foot", "yaw": 0.0, "pitch": 0.0, "heading": 0.0,
		"vel": Vector3.ZERO, "prev": Vector3.ZERO, "cur": Vector3.ZERO, "water_y": 0.0, "sway_t": 0.0, "at_berth": false}


## Inventory registers how to read a player's kayak loadout (for paddle speed).
## Field of view setting (Settings & Input rule 8), applied to every player camera.
func set_fov(deg: float) -> void:
	for p: int in _slots:
		(_slots[p]["cam"] as Camera3D).fov = clampf(deg, 60.0, 100.0)


## Settings & Input's Camera bob (Accessibility tab, 0-1): scales the kayak's sway (Formula 7).
func set_camera_bob(fraction: float) -> void:
	_camera_bob = clampf(fraction, 0.0, 1.0)


func register_kayak_loadout(reader: Callable) -> void:
	_kayak_loadout = reader


## A named paddle hold (rule 13): Casting & Tangle's `casting` while a line is out, Chill Meter &
## Smoking's `smoking` after a hit. While any is up, thrust is ignored and look still turns the view.
func register_paddle_hold(hold_name: StringName, held: Callable) -> void:
	_paddle_holds[hold_name] = held


## The names of [param player]'s paddle holds that are up (rule 21's holds count is its size).
func paddle_holds(player: int) -> Array[StringName]:
	return active_holds(_paddle_holds, player)


## Formula 8: true while the player's kayak is slow and beside any part of the dock (Interaction
## offers "Get out"; rule 16). False out of the Kayak state and while capsized.
func at_berth(player: int) -> bool:
	return bool(_slots.get(player, {}).get("at_berth", false))


## What the dock offers while [method at_berth] is true: &"ladder" ("Get out"), or &"" when it is false.
func berth_use_kind(player: int) -> StringName:
	return &"ladder" if at_berth(player) else &""


func state(player: int) -> StringName:
	return _slots[player]["state"]


func in_kayak(player: int) -> bool:
	return _slots[player]["state"] == &"kayak"


func _active_body(s: Dictionary) -> CharacterBody3D:
	return s["kayak"] if s["state"] == &"kayak" else s["foot"]


func _eye(s: Dictionary) -> float:
	if float(s.get("capsized_t", 0.0)) > 0.0:
		return 0.05
	if s["state"] == &"in_bed":
		return 0.0   # rule 22: the lie point marks the eye position
	return float(_k["kayak_eye_height_m"]) if s["state"] == &"kayak" else float(_k["eye_height_m"])


## The aim origin (no sway, bob or roll).
func aim_origin(player: int) -> Vector3:
	var s: Dictionary = _slots[player]
	return (s["cur"] as Vector3) + Vector3.UP * _eye(s)


func aim_direction(player: int) -> Vector3:
	var s: Dictionary = _slots[player]
	return Basis.from_euler(Vector3(deg_to_rad(s["pitch"]), deg_to_rad(s["yaw"]), 0.0)) * Vector3.FORWARD


## Every exclusion RID of the player's own bodies (Interaction's cast).
func own_rids(player: int) -> Array[RID]:
	var s: Dictionary = _slots[player]
	return [(s["foot"] as CharacterBody3D).get_rid(), (s["kayak"] as CharacterBody3D).get_rid()]


## The only placement. Resets the interpolation (previous = current). A place from In Bed leaves
## it on foot, as from any state (rule 22).
func place(player: int, xform: Transform3D) -> void:
	var s: Dictionary = _slots[player]
	if not _fade_applying and _fades.has(player):
		_end_fade(player)   # another placement (the overnight's wake, a load) takes over a bed fade
	if s["state"] == &"in_bed":
		_set_state(player, &"on_foot")
	var body := _active_body(s)
	body.global_position = xform.origin
	if s["state"] == &"kayak":
		s["water_y"] = xform.origin.y
	var fwd := -xform.basis.z
	s["yaw"] = rad_to_deg(atan2(-fwd.x, -fwd.z))
	s["heading"] = s["yaw"]   # rule 11: head_yaw is 0 on boarding (camera yaw = heading)
	s["pitch"] = 0.0
	s["vel"] = Vector3.ZERO
	s["at_berth"] = false   # recomputed on the next step; launch_point is authored clear of the berth
	s["cur"] = body.global_position
	s["prev"] = s["cur"]
	_update_camera(player, 1.0)


## Rule 22: Day, Night & Sleep's co-op bed. From On foot only, and not during a bed fade
## (otherwise ignored): through the placeholder_fade_s fade, the player lies at [param lie] (their
## slot's lie point; velocity 0, holds cleared by the state) and keeps [param bedside] for get_up.
## The state turns In Bed at black. Look turns the head within ±bed_yaw_max_deg; move is ignored.
func lie_down(player: int, lie: Transform3D, bedside: Transform3D) -> void:
	var s: Dictionary = _slots[player]
	if s["state"] != &"on_foot" or _fades.has(player):
		return
	_start_fade(player, func() -> void:
		if s["state"] != &"on_foot":
			return
		s["bedside"] = bedside
		place(player, lie)
		s["lie_yaw"] = s["yaw"]
		_set_state(player, &"in_bed")
		_update_camera(player, 1.0))


## Rule 22: from In Bed, through the same fade, a place at the bedside point kept by lie_down (on
## foot beside the bed, at black). Ignored out of In Bed or during a bed fade.
func get_up(player: int) -> void:
	var s: Dictionary = _slots[player]
	if s["state"] != &"in_bed" or _fades.has(player):
		return
	_start_fade(player, func() -> void:
		if s["state"] == &"in_bed":
			place(player, s.get("bedside", Transform3D(Basis.IDENTITY, s["cur"]))))


## True while [param player]'s lie_down or get_up fade runs (move and look are held; rule 22).
func is_fading(player: int) -> bool:
	return _fades.has(player)


## The bed fade's cover alpha for [param player] (0 clear, 1 black).
func fade_alpha(player: int) -> float:
	return (_fades[player] as BedFade).alpha() if _fades.has(player) else 0.0


func _start_fade(player: int, apply: Callable) -> void:
	var f := BedFade.new()
	f.start(float(_k["placeholder_fade_s"]), func() -> void:
		_fade_applying = true
		apply.call()
		_fade_applying = false)
	_fades[player] = f


func _end_fade(player: int) -> void:
	if _fades.has(player):
		(_fades[player] as BedFade).cancel()
		_fades.erase(player)
	_draw_fade(player, 0.0)


func _draw_fade(player: int, alpha: float) -> void:
	if _fade_cover == null or player != _session.local_player():
		return
	_fade_cover.color.a = alpha
	_fade_cover.visible = alpha > 0.0


## True while [param player] is In Bed (Day, Night & Sleep reads this published state; rule 7).
func in_bed(player: int) -> bool:
	return _slots.has(player) and _slots[player]["state"] == &"in_bed"


func _wake_place(player: int, xform: Transform3D) -> void:
	_set_state(player, &"on_foot")
	place(player, xform)


## Pond & Area Travel's placement (its rules 8, 10, 13): puts [param player] in the Kayak state
## (&"kayak") or On foot (&"on_foot") as a trip arrives.
func set_travel_state(player: int, st: StringName) -> void:
	_set_state(player, st)


func _set_state(player: int, st: StringName) -> void:
	var s: Dictionary = _slots[player]
	if s["state"] == st:
		return
	s["state"] = st
	s["at_berth"] = false
	if st == &"kayak":
		s["sway_t"] = 0.0   # Formula 7: t counts from boarding
	var k: CharacterBody3D = s["kayak"]
	var f: CharacterBody3D = s["foot"]
	var kayak_on := st == &"kayak"
	k.process_mode = Node.PROCESS_MODE_INHERIT if kayak_on else Node.PROCESS_MODE_DISABLED
	k.visible = kayak_on
	f.process_mode = Node.PROCESS_MODE_DISABLED if kayak_on else Node.PROCESS_MODE_INHERIT
	_events.announce_player_state_changed(player, st)


# --- Interaction owners (registered by Interaction's setup) -------------------------

func kayak_query(player: int, _id: StringName) -> Dictionary:
	return {"usable": _slots[player]["state"] == &"on_foot", "verb": "Paddle out", "label": "Kayak"}


func kayak_use(player: int, _id: StringName) -> void:
	var req := TransitionRequest.new()
	req.kind = &"push_off"
	req.player = player
	req.on_hold = _push_off_hold
	if _flow.transition(req):
		_set_state(player, &"boarding")


func _push_off_hold(player: int) -> void:
	_set_state(player, &"kayak")
	place(player, _flow.current_area().launch_point.global_transform)
	_flow.release(player)


func ladder_query(player: int, _id: StringName) -> Dictionary:
	if _slots[player]["state"] != &"kayak":
		return {"usable": false, "verb": "Get out", "label": "Dock"}
	return get_out_answer(paddle_holds(player))


func ladder_use(player: int, _id: StringName) -> void:
	if not bool(ladder_query(player, &"").get("usable", false)):
		return   # the owner refuses a use that is no longer usable (Interaction rule 15)
	var req := TransitionRequest.new()
	req.kind = &"climb_out"
	req.player = player
	req.on_hold = _climb_out_hold
	if _flow.transition(req):
		_set_state(player, &"disembarking")


func _climb_out_hold(player: int) -> void:
	_set_state(player, &"on_foot")
	place(player, _flow.current_area().disembark_point.global_transform)
	_flow.release(player)


# --- Ticks ---------------------------------------------------------------------------

## Main._physics_process. Movement reads held/axis only.
func physics_tick(delta: float) -> void:
	for p: int in _slots:
		var s: Dictionary = _slots[p]
		var dt := _session.game_dt(delta, p)
		if dt <= 0.0 or _fades.has(p) or not (s["state"] == &"on_foot" or s["state"] == &"kayak"):
			s["prev"] = s["cur"]
			continue
		s["prev"] = s["cur"]
		if float(s.get("grace_t", 0.0)) > 0.0:
			s["grace_t"] = maxf(0.0, float(s["grace_t"]) - dt)
		if s.get("capsized_t", 0.0) > 0.0:
			_capsize_step(p, s, dt)
		elif s["state"] == &"kayak":
			_paddle(p, s, dt)
			s["sway_t"] = float(s["sway_t"]) + dt   # game time: stops while paused
		else:
			_walk(s, dt)
		s["cur"] = _active_body(s).global_position
		_update_berth(p, s)


func _walk(s: Dictionary, dt: float) -> void:
	var body: CharacterBody3D = s["foot"]
	var mv := _input.move_axis()
	var basis := Basis(Vector3.UP, deg_to_rad(s["yaw"]))
	var wish := basis * Vector3(mv.x, 0.0, -mv.y) * float(_k["walk_speed"])
	var v: Vector3 = s["vel"]
	var h2 := walk_step(Vector2(v.x, v.z), Vector2(wish.x, wish.z), float(_k["walk_response"]), dt,
		float(_k["walk_stop_epsilon"]), mv.length() > 0.0)
	var h := Vector3(h2.x, 0.0, h2.y)
	var vy := v.y - float(_k["gravity"]) * dt
	if body.is_on_floor() and vy < 0.0:
		vy = -0.5
	v = Vector3(h.x, vy, h.z)
	body.velocity = v
	body.move_and_slide()
	if body.is_on_floor():
		v.y = 0.0
	s["vel"] = v
	if body.global_position.y < -20.0:
		body.global_position = _flow.current_area().disembark_point.global_position
		s["vel"] = Vector3.ZERO


func _paddle(p: int, s: Dictionary, dt: float) -> void:
	var body: CharacterBody3D = s["kayak"]
	var mv := _input.move_axis()
	var held := not paddle_holds(p).is_empty()
	# Formula 3 (rule 13: turning stays live while the paddle is held); the view turns with the body.
	var h0 := float(s["heading"])
	var h1 := heading_step(h0, mv.x, float(_k["kayak_turn_rate_deg"]), dt)
	s["heading"] = h1
	s["yaw"] = wrapf(float(s["yaw"]) + wrapf(h1 - h0, -180.0, 180.0), -180.0, 180.0)
	# Formula 4: ease toward the wanted velocity along the heading.
	var loadout: Array = _kayak_loadout.call(p) if _kayak_loadout.is_valid() else []
	var vmax := _gear.resolve(&"paddle_speed", float(_k["paddle_max_base"]), loadout)
	var target_speed := kayak_target_speed(mv.y, vmax, float(_k["reverse_ratio"]), held)
	var along := Basis(Vector3.UP, deg_to_rad(h1)) * Vector3.FORWARD
	var k := float(_k["paddle_response"]) * (float(_k["line_out_response_mult"]) if held else 1.0)
	var v: Vector3 = s["vel"]
	var a := 1.0 - exp(-k * dt)
	v = v + (along * target_speed - v) * a
	v.y = 0.0
	if target_speed == 0.0 and v.length() < float(_k["kayak_stop_epsilon"]):
		v = Vector3.ZERO
	body.velocity = v
	body.move_and_slide()
	# Bank slide (Formula 5) in our own code: remove the into-bank part, keep a share of the rest.
	for i in body.get_slide_collision_count():
		var n := body.get_slide_collision(i).get_normal()
		n.y = 0.0
		if n.length() < 0.01:
			continue
		n = n.normalized()
		var into := v.dot(n)
		if into < 0.0:
			v -= n * into
			v *= float(_k["bank_slide"])
	var pos := body.global_position
	pos.y = s["water_y"]
	body.global_position = pos
	s["vel"] = v
	var hull: MeshInstance3D = s["hull"]
	hull.rotation.y = deg_to_rad(h1)   # rule 11: the hull is drawn on the kayak, along the heading


## Formula 8 against the whole dock (horizontal distance to its nearest edge, horizontal speed).
func _update_berth(p: int, s: Dictionary) -> void:
	var area := _flow.current_area() if _flow != null else null
	var kay: bool = s["state"] == &"kayak" and float(s.get("capsized_t", 0.0)) <= 0.0
	if area == null or not kay:
		s["at_berth"] = false
		return
	var here: Vector3 = s["cur"]
	var dist := area.dock_distance(p, here)
	var v: Vector3 = s["vel"]
	s["at_berth"] = berth_step(bool(s["at_berth"]), dist, Vector2(v.x, v.z).length(),
		float(_k["berth_radius_m"]), float(_k["berth_max_speed_mps"]), float(_k["berth_exit_factor"]), true)


## Main._process: look every rendered frame, camera blended by the physics fraction.
func tick(delta: float) -> void:
	for p: int in _slots:
		var s: Dictionary = _slots[p]
		if _fades.has(p):
			# Rule 22's fade, in real time: the view holds until black, places, then fades up.
			var f: BedFade = _fades[p]
			_draw_fade(p, f.step(delta))
			if not f.busy():
				_fades.erase(p)
			_input.take_look(delta)   # look during the fade is dropped, not saved for after it
			_update_camera(p, Engine.get_physics_interpolation_fraction())
			continue
		if _session.game_dt(delta, p) > 0.0 or _session.is_solo():
			var look := _input.take_look(delta) * float(_k["look_sens"]) / 0.12
			var kay: bool = s["state"] == &"kayak"
			var bed: bool = s["state"] == &"in_bed"
			var yaw := float(s["yaw"]) - look.x
			if kay:
				yaw = clamp_head(float(s["heading"]), yaw, float(_k["head_turn_max_deg"]))   # Formula 2
			elif bed:
				yaw = clamp_head(float(s.get("lie_yaw", yaw)), yaw, float(_k["bed_yaw_max_deg"]))   # Formula 2, In Bed
			s["yaw"] = wrapf(yaw, -180.0, 180.0)
			var lo := float(_k["bed_pitch_min_deg"] if bed else (_k["kayak_pitch_min_deg"] if kay else _k["foot_pitch_min_deg"]))
			var hi := float(_k["bed_pitch_max_deg"] if bed else (_k["kayak_pitch_max_deg"] if kay else _k["foot_pitch_max_deg"]))
			s["pitch"] = clampf(float(s["pitch"]) - look.y, lo, hi)
		_update_camera(p, Engine.get_physics_interpolation_fraction())


func _update_camera(p: int, fraction: float) -> void:
	var s: Dictionary = _slots[p]
	var cam: Camera3D = s["cam"]
	var pos := (s["prev"] as Vector3).lerp(s["cur"], fraction) + Vector3.UP * _eye(s)
	var roll := 0.0
	if s["state"] == &"kayak" and float(s.get("capsized_t", 0.0)) <= 0.0:
		# Formula 7 on the camera only: aim_origin / aim_direction never see it (rule 6).
		var v: Vector3 = s["vel"]
		var sw := sway(float(s["sway_t"]), Vector2(v.x, v.z).length(), _k, _camera_bob)
		pos.y += sw.x
		roll = sw.y
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(s["pitch"]), deg_to_rad(s["yaw"]), deg_to_rad(roll))), pos)


## Rule 18 / Formula 6: an outside push in m/s on the horizontal plane. Over the tip threshold in the
## kayak, outside the grace, it capsizes (rule 20); otherwise it nudges, capped. Returns true on a tip.
## Only NetSession calls this, on the host's instruction (ADR-0015 point 4).
func apply_push(player: int, impulse: Vector2, _source: int) -> bool:
	var s: Dictionary = _slots.get(player, {})
	if s.is_empty() or s["state"] != &"kayak":
		return false
	var loadout: Array = _kayak_loadout.call(player) if _kayak_loadout.is_valid() else []
	var threshold := _gear.resolve(&"tip_resistance", float(_k["tip_resistance_base"]), loadout)
	var in_grace := float(s.get("capsized_t", 0.0)) > 0.0 or float(s.get("grace_t", 0.0)) > 0.0
	if NetRules.tips(impulse, threshold, true, in_grace):
		s["capsized_t"] = float(_k["capsize_duration_s"])
		s["vel"] = Vector3.ZERO
		_events.announce_capsized(player)
		return true
	var nudge := impulse.limit_length(float(_k["bump_velocity_cap_mps"]))
	s["vel"] = (s["vel"] as Vector3) + Vector3(nudge.x, 0.0, nudge.y)
	return false


## The node remote bodies are drawn under (Multiplayer rule 21), in the player's world.
func players_root() -> Node3D:
	return _players_root


## The player's camera (Cosmetics draws the held rod and smoking item under it).
func camera(player: int) -> Camera3D:
	return _slots.get(player, {}).get("cam")


## The kayak's hull mesh (Cosmetics' kayak skin recolours it).
func hull(player: int) -> MeshInstance3D:
	return _slots.get(player, {}).get("hull")


## True while the player is dunked (rule 20).
func is_capsized(player: int) -> bool:
	return float(_slots.get(player, {}).get("capsized_t", 0.0)) > 0.0


## The kayak's velocity on the horizontal plane (rule 21 state; Multiplayer Formula 7).
func velocity_2d(player: int) -> Vector2:
	var v: Vector3 = _slots.get(player, {}).get("vel", Vector3.ZERO)
	return Vector2(v.x, v.z)


## The body's position (rule 21 state).
func position(player: int) -> Vector3:
	var s: Dictionary = _slots.get(player, {})
	return _active_body(s).global_position if not s.is_empty() else Vector3.ZERO


func yaw_deg(player: int) -> float:
	return float(_slots.get(player, {}).get("yaw", 0.0))


func _capsize_step(_p: int, s: Dictionary, dt: float) -> void:
	# The dunk: input ignored, the view dips to the waterline, then righted in place with v = 0.
	s["capsized_t"] = float(s["capsized_t"]) - dt
	s["vel"] = Vector3.ZERO
	if float(s["capsized_t"]) <= 0.0:
		s["capsized_t"] = 0.0
		s["grace_t"] = float(_k["capsize_grace_s"])
	s["cur"] = _active_body(s).global_position
