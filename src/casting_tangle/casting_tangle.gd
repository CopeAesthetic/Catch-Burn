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
	return KnobSchema.new().knob("cast_min_m", 4.5, 8).knob("cast_base_max_m", 12, 30).knob("cast_charge_s", 0.3, 4) \
		.knob("cast_flight_s", 0.2, 2).knob("tangle_presses_base", 6, 40).knob("tangle_escape_base", 1, 1).knob("line_recover_s", 0, 2)


## Formula 2: the cast distance for charge [param c] (0..1) and geared reach [param r].
static func cast_distance(min_m: float, r: float, c: float) -> float:
	return min_m + (r - min_m) * clampf(c, 0.0, 1.0)


## Formula 5: presses to free a tangle for escape stat [param w], fixed when the tangle starts.
static func presses_needed(base: float, w: float) -> int:
	return int(ceil(base / maxf(w, 0.01) - 0.000001))


## The load checks of Formulas 2, 4 and 5 against Gear's data and Retro Rendering's fog.
## Each error names the knob or item and the rule.
static func check(knobs: Dictionary, gear: Dictionary, fog_start_m: float, fog_margin_m: float, report: DataReport) -> void:
	const F := "casting.json"
	var stacking: Dictionary = gear.get("stacking", {})
	var per_key: Dictionary = stacking.get("per_key", {})
	var gfloor := float(stacking.get("pct_floor", GearDB.PCT_FLOOR))
	var gcap := float(stacking.get("pct_cap", GearDB.PCT_CAP))
	var cd: Dictionary = per_key.get("cast_distance", {})
	var cap := float(cd.get("pct_cap", gcap))
	var cd_floor := float(cd.get("pct_floor", gfloor))
	var base := float(knobs.get("cast_base_max_m", 23.0))
	var min_m := float(knobs.get("cast_min_m", 5.0))
	if cap < 0.0 or cap > 0.5:
		report.add(F, "cast_distance_cap", "Gear's cast_distance pct_cap %.2f is outside 0-0.5" % cap)
	var cast_max := base * (1.0 + cap)
	if cast_max + fog_margin_m > fog_start_m + 0.000001:
		report.add(F, "cast_base_max_m", "cast_max_m %.2f + fog_margin_m %.1f passes fog_start_m %.1f (Retro Rendering Formula 4): move fog_start_m up or the base down" % [cast_max, fog_margin_m, fog_start_m])
	if base * (1.0 + cd_floor) < min_m + 1.0:
		report.add(F, "cast_base_max_m", "the shortest geared reach %.2f is under cast_min_m + 1 (Formula 2)" % (base * (1.0 + cd_floor)))
	for it: Dictionary in gear.get("items", []):
		for st: Dictionary in it.get("stats", []):
			if String(st.get("key", "")) == "cast_distance" and float(st.get("percent", 0.0)) > cap + 0.000001:
				report.add(F, "items/%s" % it.get("id", "?"), "cast_distance %+.2f is above cast_distance_cap %.2f (Formula 4)" % [float(st["percent"]), cap])
	var te: Dictionary = per_key.get("tangle_escape", {})
	var te_floor := float(te.get("pct_floor", gfloor))
	if float(knobs.get("tangle_presses_base", 15)) / maxf(1.0 + te_floor, 0.01) > 40.0:
		report.add(F, "tangle_presses_base", "the worst tangle would need over 40 presses with the tangle_escape floor %.2f (Formula 5)" % te_floor)


## Rule 10: the line holds the paddle from Charging until it is Recovering or Idle.
static func holds_paddle(state: StringName) -> bool:
	return state != &"idle" and state != &"recovering"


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
	pc.register_paddle_hold(&"casting", func(p: int) -> bool: return _p.has(p) and holds_paddle(_p[p]["state"]))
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
	if _p[p]["state"] == &"idle":
		return
	_recover(p)


## Rule 9: the line is Recovering for line_recover_s, then Idle.
func _recover(p: int) -> void:
	_set_idle(p)
	_p[p]["state"] = &"recovering"
	_p[p]["t"] = float(_k["line_recover_s"])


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
						# AC-3: the reach is resolved when the charge starts; a loadout change mid-charge waits for the next.
						s["r"] = _gear.resolve(&"cast_distance", float(_k["cast_base_max_m"]), _inv.loadout(p), INF, -0.5, 0.3)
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
				var f := clampf(float(s["t"]) / float(_k["cast_flight_s"]), 0.0, 1.0)
				var pos := (s["from"] as Vector3).lerp(s["point"], f)
				pos.y += sin(f * PI) * 3.0
				(s["bob"] as MeshInstance3D).global_position = pos
				if f >= 1.0:
					_land(p, s)
			&"waiting":
				var b: MeshInstance3D = s["bob"]
				b.global_position = (s["point"] as Vector3) + Vector3.UP * (0.03 * sin(Time.get_ticks_msec() * 0.004))
				if local and _input.pressed(&"fish"):
					_recover(p)
					_events.announce_line_reeled_in(p)
			&"recovering":
				# Rule 9: the line is gathered up; `fish` is ignored, not buffered.
				s["t"] = float(s["t"]) - dt
				if float(s["t"]) <= 0.0:
					_set_idle(p)
			&"tangled":
				if local and _input.pressed(&"fish"):
					s["presses"] = int(s["presses"]) + 1
					if int(s["presses"]) >= int(s["needed"]):
						_events.announce_tangle_freed(p)
						_events.announce_message_posted(p, "Line freed.")
						_recover(p)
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
	var d := cast_distance(float(_k["cast_min_m"]), float(s.get("r", _k["cast_base_max_m"])), c)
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
		s["needed"] = presses_needed(float(_k["tangle_presses_base"]), w)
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
	if _p[p]["state"] == &"recovering":
		_set_idle(p)
	elif _p[p]["state"] == &"charging":
		_set_idle(p)
		_events.announce_charge_cancelled(p)
	else:
		_set_idle(p)
		_events.announce_line_lost(p, &"left_kayak")
