class_name CastingTangle
extends Node
## Casting & Tangle (Feature). Hold `fish` to charge, release to cast straight ahead; distance is the
## charge (registry: cast_distance). A landing on shore tangles the line: mash `fish` to free it.
## While the line waits, `fish` reels it in. Bite Timing takes the line over with bite_started.

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _pc: PlayerController
var _shade: ShadeSweetSpots
var _gear: GearDB
var _inv: InventoryStorage
var _hunger: HungerMunchiesDrunk
var _frame: RetroFrame
var _k: Dictionary
var _p: Dictionary = {}


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("cast_min_m", 1, 20).knob("cast_base_max_m", 5, 60).knob("cast_charge_s", 0.2, 5) \
		.knob("flight_s", 0.1, 3).knob("tangle_presses_base", 1, 50).knob("tangle_escape_base", 0.1, 5).knob("reel_in_s", 0, 3)


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, day: DayNightSleep,
		pc: PlayerController, shade: ShadeSweetSpots, gear: GearDB, inv: InventoryStorage, hunger: HungerMunchiesDrunk, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_frame = frame
	_pc = pc
	_shade = shade
	_gear = gear
	_inv = inv
	_hunger = hunger
	_k = knobs
	for p in session.players():
		var bob := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.12
		sm.height = 0.24
		sm.radial_segments = 6
		sm.rings = 3
		bob.mesh = sm
		bob.material_override = frame.make_land_material(Color("#e8402a"))
		bob.visible = false
		frame.get_world_viewport().add_child(bob)
		_p[p] = {"state": &"idle", "t": 0.0, "charge": 0.0, "from": Vector3.ZERO, "point": Vector3.ZERO, "presses": 0, "needed": 0, "bob": bob}
	events.player_state_changed.connect(_on_player_state)
	events.overnight_started.connect(_on_overnight)
	events.capsized.connect(func(p: int) -> void:
		# Player Controller rule 20: a capsize loses the catch in progress, nothing else.
		if _p.has(p) and _p[p]["state"] != &"idle":
			_cancel_line(p))
	day.register_catch_reporter(func(p: int) -> bool: return _p.has(p) and (_p[p]["state"] == &"flight" or _p[p]["state"] == &"tangled"))


func state(p: int) -> StringName:
	return _p[p]["state"]


## 0..1 charge for the HUD's cast-power bar.
func charge(p: int) -> float:
	return clampf(float(_p[p]["t"]) / float(_k["cast_charge_s"]), 0.0, 1.0) if _p[p]["state"] == &"charging" else 0.0


func tangle_progress(p: int) -> Vector2i:
	return Vector2i(int(_p[p]["presses"]), int(_p[p]["needed"]))


## Bite Timing: a fish is on; the line is no longer Casting's to reel in.
func bite_started(p: int) -> void:
	_p[p]["state"] = &"bite"


## Bite Timing: the catch is over; the line comes in.
func catch_ended(p: int) -> void:
	_set_idle(p)


func _set_idle(p: int) -> void:
	_p[p]["state"] = &"idle"
	_p[p]["t"] = 0.0
	(_p[p]["bob"] as MeshInstance3D).visible = false


func tick(delta: float) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		var dt := _session.game_dt(delta, p)
		var local := p == _session.local_player()
		match s["state"]:
			&"idle":
				if local and _input.pressed(&"fish"):
					var why := _refusal(p)
					if why == &"":
						s["state"] = &"charging"
						s["t"] = 0.0
					else:
						_events.announce_cast_refused(p, why)
						if why == &"not_in_kayak":
							_events.announce_message_posted(p, "Get in the kayak to fish.")
						elif why == &"munchies":
							_events.announce_message_posted(p, "Munchies maxed. Eat first.")
			&"charging":
				s["t"] = float(s["t"]) + dt
				if _input.context != &"gameplay":
					_set_idle(p)
					_events.announce_charge_cancelled(p)
				elif local and (_input.released(&"fish") or not _input.held(&"fish")):
					_release_cast(p, s)
			&"flight":
				s["t"] = float(s["t"]) + dt
				var f := clampf(float(s["t"]) / float(_k["flight_s"]), 0.0, 1.0)
				var pos := (s["from"] as Vector3).lerp(s["point"], f)
				pos.y += sin(f * PI) * 3.0
				(s["bob"] as MeshInstance3D).global_position = pos
				if f >= 1.0:
					_land(p, s)
			&"waiting":
				var b: MeshInstance3D = s["bob"]
				b.global_position = (s["point"] as Vector3) + Vector3.UP * (0.03 * sin(Time.get_ticks_msec() * 0.004))
				if local and _input.pressed(&"fish"):
					_set_idle(p)
					_events.announce_line_reeled_in(p)
			&"tangled":
				if local and _input.pressed(&"fish"):
					s["presses"] = int(s["presses"]) + 1
					if int(s["presses"]) >= int(s["needed"]):
						_events.announce_tangle_freed(p)
						_events.announce_message_posted(p, "Line freed.")
						_set_idle(p)
						_events.announce_line_reeled_in(p)
			&"bite":
				var b2: MeshInstance3D = s["bob"]
				b2.global_position = (s["point"] as Vector3) + Vector3.UP * (-0.08 + 0.06 * sin(Time.get_ticks_msec() * 0.03))


func _refusal(p: int) -> StringName:
	if not _pc.in_kayak(p):
		return &"not_in_kayak"
	if not _hunger.can_fish(p):
		return &"munchies"
	return &""


func _release_cast(p: int, s: Dictionary) -> void:
	var c := minf(1.0, float(s["t"]) / float(_k["cast_charge_s"]))
	var r := _gear.resolve(&"cast_distance", float(_k["cast_base_max_m"]), _inv.loadout(p), INF, -0.5, 0.3)
	var d := float(_k["cast_min_m"]) + (r - float(_k["cast_min_m"])) * c
	var origin := _pc.aim_origin(p)
	var dir := _pc.aim_direction(p)
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length() < 0.01:
		flat = Vector3.FORWARD
	flat = flat.normalized()
	var point := origin + flat * d
	point.y = _shade.water_height()
	s["from"] = origin
	s["point"] = point
	s["state"] = &"flight"
	s["t"] = 0.0
	(s["bob"] as MeshInstance3D).visible = true


func _land(p: int, s: Dictionary) -> void:
	var point: Vector3 = s["point"]
	if _shade.is_water(point):
		s["state"] = &"waiting"
		_events.announce_line_landed(p, point)
	else:
		s["state"] = &"tangled"
		s["presses"] = 0
		var w := _gear.resolve(&"tangle_escape", float(_k["tangle_escape_base"]), _inv.loadout(p))
		s["needed"] = int(ceil(float(_k["tangle_presses_base"]) / maxf(w, 0.01) - 0.000001))
		_events.announce_line_tangled(p)
		_events.announce_message_posted(p, "Tangled in the brush! Mash the fish button.")


func _on_player_state(p: int, st: StringName) -> void:
	if st != &"kayak" and _p.has(p) and _p[p]["state"] != &"idle":
		_cancel_line(p)


func _on_overnight(_reason: StringName) -> void:
	for p: int in _p:
		if _p[p]["state"] != &"idle":
			_cancel_line(p)


func _cancel_line(p: int) -> void:
	if _p[p]["state"] == &"charging":
		_set_idle(p)
		_events.announce_charge_cancelled(p)
	else:
		_set_idle(p)
		_events.announce_line_lost(p, &"left_kayak")
