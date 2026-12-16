class_name ReelInNeedle
extends Node
## Reel-in Needle (Feature). A needle sweeps a gauge; stop it on green (+1 pull), blue (+3) or
## anywhere else (-1). Enough pulls lands the fish; below 0 it escapes. Rarer = faster needle,
## smaller zones, more pulls (Formulas 1-2). Emits fish_landed before calling catch_resolved.

const START_GRACE_S := 0.3

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _gear: GearDB
var _inv: InventoryStorage
var _chill: ChillMeterSmoking
var _bite: BiteTiming
var _k: Dictionary
var _rng: RandomNumberGenerator
var _f: Dictionary = {}   # player -> fight


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("speed_base", 0.2, 3).knob("green_base", 0.03, 0.5).knob("blue_base", 0.01, 0.2) \
		.knob("pulls_base", 2, 15).knob("junk_pulls", 2, 5).knob("junk_speed_mult", 0.5, 1).knob("yak_speed_mult", 1, 2) \
		.knob("trophy_pulls", 0, 5).knob("pulls_start", 1, 3).knob("pulls_green", 1, 3).knob("pulls_blue", 1, 5) \
		.knob("pulls_miss", 1, 3).knob("needle_ramp", 0, 0.5).knob("ramp_max_mult", 1, 4).knob("stop_pause_s", 0, 2) \
		.knob("edge_margin", 0, 0.2).knob("zone_gap", 0, 0.2)


func setup(session: Session, events: EventHub, input: SettingsInput, gear: GearDB, inv: InventoryStorage,
		chill: ChillMeterSmoking, bite: BiteTiming, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_gear = gear
	_inv = inv
	_chill = chill
	_bite = bite
	_k = knobs
	session.register_stream(&"needle", false)
	_rng = session.rng(&"needle")
	events.fish_hooked.connect(_on_fish_hooked)
	events.catch_cancelled.connect(_on_catch_cancelled)


## The fight for the HUD: empty when none.
func fight(p: int) -> Dictionary:
	return _f.get(p, {})


## Formula 1 and 2: a new fight's numbers.
func setup_fight(result: CatchResult, loadout: Array, yak: bool) -> Dictionary:
	var c := 0 if result.is_junk else result.rarity_index
	var speed0 := _gear.resolve(&"needle_speed", float(_k["speed_base"][c]) * (float(_k["junk_speed_mult"]) if result.is_junk else 1.0), loadout, INF, -0.25, 1.0)
	speed0 *= float(_k["yak_speed_mult"]) if yak else 1.0
	var green := _gear.resolve(&"green_zone", float(_k["green_base"][c]), loadout, INF, -0.5, 0.25)
	var blue := _gear.resolve(&"blue_zone", float(_k["blue_base"][c]), loadout, INF, -0.5, 0.25)
	var needed := (int(_k["junk_pulls"]) if result.is_junk else int(_k["pulls_base"][c])) + (int(_k["trophy_pulls"]) if result.is_trophy and not result.is_junk and not result.is_lost_legend else 0)
	return {"result": result, "speed0": speed0, "speed": speed0, "green_w": green, "blue_w": blue, "pulls": int(_k["pulls_start"]),
		"needed": needed, "pos": 0.0, "dir": 1.0, "stops": 0, "pause": 0.0, "grace": START_GRACE_S, "green": Vector2.ZERO,
		"blue": Vector2.ZERO, "last": &"", "spare": int(floor(_gear.resolve(&"line_forgiveness", 0.0, loadout, 2.0)))}


func _on_fish_hooked(p: int, result: CatchResult) -> void:
	var f := setup_fight(result, _inv.loadout(p), _chill.is_yak_locked(p))
	_place_zones(f)
	_f[p] = f


func _on_catch_cancelled(p: int) -> void:
	_f.erase(p)


func _place_zones(f: Dictionary) -> void:
	var edge := float(_k["edge_margin"])
	var gap := float(_k["zone_gap"])
	var gw := float(f["green_w"])
	var bw := float(f["blue_w"])
	var g0 := _rng.randf_range(edge, 1.0 - edge - gw)
	f["green"] = Vector2(g0, g0 + gw)
	var left_room := g0 - gap - edge - bw
	var right_room := (1.0 - edge) - (g0 + gw + gap) - bw
	var b0: float
	if right_room > 0.0 and (left_room <= 0.0 or _rng.randf() < 0.5):
		b0 = _rng.randf_range(g0 + gw + gap, g0 + gw + gap + right_room)
	elif left_room > 0.0:
		b0 = _rng.randf_range(edge, edge + left_room)
	else:
		b0 = clampf(g0 + gw * 0.5 - bw * 0.5, 0.0, 1.0 - bw)
	f["blue"] = Vector2(b0, b0 + bw)


func tick(delta: float) -> void:
	for p: int in _f.keys():
		var f: Dictionary = _f[p]
		var dt := _session.game_dt(delta, p)
		f["grace"] = maxf(0.0, float(f["grace"]) - dt)
		if float(f["pause"]) > 0.0:
			f["pause"] = float(f["pause"]) - dt
			if float(f["pause"]) <= 0.0:
				_place_zones(f)
			continue
		var prev := float(f["pos"])
		var pos := prev + float(f["dir"]) * float(f["speed"]) * dt
		if pos >= 1.0:
			pos = 2.0 - pos
			f["dir"] = -1.0
		elif pos <= 0.0:
			pos = -pos
			f["dir"] = 1.0
		f["pos"] = pos
		if p == _session.local_player() and _input.pressed(&"fish") and float(f["grace"]) <= 0.0:
			_stop(p, f, minf(prev, pos), maxf(prev, pos))


## Formula 4 (swept): the needle's path this frame counts, so a fast needle cannot skip a zone.
func _stop(p: int, f: Dictionary, a: float, b: float) -> void:
	var blue: Vector2 = f["blue"]
	var green: Vector2 = f["green"]
	var res: StringName
	if b >= blue.x and a <= blue.y:
		res = &"blue"
		f["pulls"] = int(f["pulls"]) + int(_k["pulls_blue"])
	elif b >= green.x and a <= green.y:
		res = &"green"
		f["pulls"] = int(f["pulls"]) + int(_k["pulls_green"])
	elif int(f["spare"]) > 0:
		res = &"spared"
		f["spare"] = int(f["spare"]) - 1
	else:
		res = &"miss"
		f["pulls"] = int(f["pulls"]) - int(_k["pulls_miss"])
	f["last"] = res
	_events.announce_needle_stopped(p, res, int(f["pulls"]), int(f["needed"]))
	var result: CatchResult = f["result"]
	if int(f["pulls"]) >= int(f["needed"]):
		_f.erase(p)
		_events.announce_fish_landed(p, result)
		_bite.catch_resolved(p, &"landed")
	elif int(f["pulls"]) < 0:
		_f.erase(p)
		_events.announce_fish_escaped(p)
		_bite.catch_resolved(p, &"lost")
	else:
		f["stops"] = int(f["stops"]) + 1
		f["speed"] = float(f["speed0"]) * minf(pow(1.0 + float(_k["needle_ramp"]), int(f["stops"])), float(_k["ramp_max_mult"]))
		f["pause"] = float(_k["stop_pause_s"])
