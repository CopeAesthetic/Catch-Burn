class_name PlayerController
extends Node
## Player Controller (Core). Per slot a foot body and a kayak body, both CharacterBody3D (ADR-0006 D1),
## the camera with our own interpolation (D3), aim_ray (D6), place (D7) and the push-off /
## climb-out transitions through Scene Flow. Pre-alpha: solo slot 0; no capsize or pushes.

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


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("walk_speed_mps", 0.5, 10).knob("walk_accel", 1, 100).knob("paddle_max_base", 0.5, 15) \
		.knob("paddle_accel", 0.1, 20).knob("paddle_drag", 0.0, 5).knob("turn_rate_deg", 10, 360).knob("look_sens", 0.01, 2) \
		.knob("eye_height_m", 0.5, 2.5).knob("kayak_eye_height_m", 0.3, 2).knob("kayak_radius_m", 0.2, 2) \
		.knob("floor_max_angle_deg", 10, 60).knob("field_of_view_deg", 50, 110).knob("bank_slide", 0, 1) \
		.knob("gravity", 1, 40).knob("placeholder_fade_s", 0.05, 3)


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


func _build_slot(p: int) -> void:
	var foot := CharacterBody3D.new()
	foot.name = "Foot%d" % p
	foot.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	foot.up_direction = Vector3.UP
	foot.floor_max_angle = deg_to_rad(float(_k["floor_max_angle_deg"]))
	foot.collision_layer = CollisionLayers.FOOT_BODY
	foot.collision_mask = CollisionLayers.SOLID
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
	_slots[p] = {"foot": foot, "kayak": kayak, "hull": hull, "cam": cam, "state": &"on_foot", "yaw": 0.0, "pitch": 0.0,
		"vel": Vector3.ZERO, "prev": Vector3.ZERO, "cur": Vector3.ZERO, "water_y": 0.0}


## Inventory registers how to read a player's kayak loadout (for paddle speed).
func register_kayak_loadout(reader: Callable) -> void:
	_kayak_loadout = reader


func state(player: int) -> StringName:
	return _slots[player]["state"]


func in_kayak(player: int) -> bool:
	return _slots[player]["state"] == &"kayak"


func _active_body(s: Dictionary) -> CharacterBody3D:
	return s["kayak"] if s["state"] == &"kayak" else s["foot"]


func _eye(s: Dictionary) -> float:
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


## The only placement. Resets the interpolation (previous = current).
func place(player: int, xform: Transform3D) -> void:
	var s: Dictionary = _slots[player]
	var body := _active_body(s)
	body.global_position = xform.origin
	if s["state"] == &"kayak":
		s["water_y"] = xform.origin.y
	var fwd := -xform.basis.z
	s["yaw"] = rad_to_deg(atan2(-fwd.x, -fwd.z))
	s["pitch"] = 0.0
	s["vel"] = Vector3.ZERO
	s["cur"] = body.global_position
	s["prev"] = s["cur"]
	_update_camera(player, 1.0)


func _wake_place(player: int, xform: Transform3D) -> void:
	_set_state(player, &"on_foot")
	place(player, xform)


func _set_state(player: int, st: StringName) -> void:
	var s: Dictionary = _slots[player]
	if s["state"] == st:
		return
	s["state"] = st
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
	return {"usable": _slots[player]["state"] == &"kayak", "verb": "Climb out", "label": "Dock"}


func ladder_use(player: int, _id: StringName) -> void:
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
		if dt <= 0.0 or not (s["state"] == &"on_foot" or s["state"] == &"kayak"):
			s["prev"] = s["cur"]
			continue
		s["prev"] = s["cur"]
		if s["state"] == &"kayak":
			_paddle(p, s, dt)
		else:
			_walk(s, dt)
		s["cur"] = _active_body(s).global_position


func _walk(s: Dictionary, dt: float) -> void:
	var body: CharacterBody3D = s["foot"]
	var mv := _input.move_axis()
	var basis := Basis(Vector3.UP, deg_to_rad(s["yaw"]))
	var wish := basis * Vector3(mv.x, 0.0, -mv.y) * float(_k["walk_speed_mps"])
	var v: Vector3 = s["vel"]
	var h := Vector3(v.x, 0.0, v.z).move_toward(wish, float(_k["walk_accel"]) * dt)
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
	var loadout: Array = _kayak_loadout.call(p) if _kayak_loadout.is_valid() else []
	var vmax := _gear.resolve(&"paddle_speed", float(_k["paddle_max_base"]), loadout)
	var basis := Basis(Vector3.UP, deg_to_rad(s["yaw"]))
	var wish := basis * Vector3(mv.x * 0.6, 0.0, -mv.y)
	var v: Vector3 = s["vel"]
	v += wish * float(_k["paddle_accel"]) * dt
	v *= maxf(0.0, 1.0 - float(_k["paddle_drag"]) * dt * (0.3 if mv.length() > 0.1 else 1.0))
	v.y = 0.0
	v = v.limit_length(vmax)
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
	if v.length() > 0.3:
		var target := atan2(-v.x, -v.z)
		hull.rotation.y = lerp_angle(hull.rotation.y, target, clampf(dt * 3.0, 0.0, 1.0))


## Main._process: look every rendered frame, camera blended by the physics fraction.
func tick(delta: float) -> void:
	for p: int in _slots:
		var s: Dictionary = _slots[p]
		if _session.game_dt(delta, p) > 0.0 or _session.is_solo():
			var look := _input.take_look(delta) * float(_k["look_sens"]) / 0.12
			s["yaw"] = wrapf(float(s["yaw"]) - look.x, -180.0, 180.0)
			s["pitch"] = clampf(float(s["pitch"]) - look.y, -85.0, 85.0)
		_update_camera(p, Engine.get_physics_interpolation_fraction())


func _update_camera(p: int, fraction: float) -> void:
	var s: Dictionary = _slots[p]
	var cam: Camera3D = s["cam"]
	var pos := (s["prev"] as Vector3).lerp(s["cur"], fraction) + Vector3.UP * _eye(s)
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(deg_to_rad(s["pitch"]), deg_to_rad(s["yaw"]), 0.0)), pos)
