class_name ReelInNeedle
extends Node
## Reel-in Needle (Feature). A needle sweeps a gauge; stop it on green (+1 pull), blue (+3) or
## anywhere else (-1). Enough pulls lands the fish; below 0 it escapes. Rarer = faster needle,
## smaller zones, more pulls (Formulas 1-2). Emits fish_landed before calling catch_resolved.


## Formula 4 edge tolerance (gauge units): far below one step of the slowest needle.
const EDGE_EPS := 0.000001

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
		.knob("pulls_miss", 1, 3).knob("needle_ramp", 0, 0.3).knob("ramp_max_mult", 1, 3).knob("stop_pause_s", 0.1, 1) \
		.knob("edge_margin", 0, 0.1).knob("zone_gap", 0, 0.1)


## AC-17: the cross-knob data checks of Formulas 1-3, each error naming the knob. [param gear] is
## Gear's content, for the widest geared zones (per-key pct_cap on green_zone and blue_zone).
static func check(k: Dictionary, gear: Dictionary, report: DataReport) -> void:
	const F := "reel_in_needle.json"
	for key: String in ["speed_base", "green_base", "blue_base", "pulls_base"]:
		var arr: Array = k.get(key, [])
		if arr.size() != 6:
			report.add(F, key, "needs 6 values (Common .. Lost Legend), has %d" % arr.size())
			return
		for i in range(1, 6):
			var harder := float(arr[i]) >= float(arr[i - 1]) if key in ["speed_base", "pulls_base"] else float(arr[i]) <= float(arr[i - 1])
			if not harder:
				report.add(F, "%s[%d]" % [key, i], "moves the easy way as rarity rises")
	for i in 6:
		if float(k["blue_base"][i]) >= float(k["green_base"][i]):
			report.add(F, "blue_base[%d]" % i, "must be below green_base[%d]" % i)
		if int(k["pulls_base"][i]) <= int(k["pulls_start"]):
			report.add(F, "pulls_base[%d]" % i, "must be above pulls_start")
	if int(k["junk_pulls"]) <= int(k["pulls_start"]):
		report.add(F, "junk_pulls", "must be above pulls_start")
	if int(k["pulls_blue"]) <= int(k["pulls_green"]):
		report.add(F, "pulls_blue", "must be above pulls_green")
	if int(k["pulls_miss"]) > int(k["pulls_start"]):
		report.add(F, "pulls_miss", "must not exceed pulls_start")
	var per_key: Dictionary = gear.get("stacking", {}).get("per_key", {})
	var gcap := float(gear.get("stacking", {}).get("pct_cap", GearDB.PCT_CAP))
	var gw := float(k["green_base"][0]) * (1.0 + float(per_key.get("green_zone", {}).get("pct_cap", gcap)))
	var bw := float(k["blue_base"][0]) * (1.0 + float(per_key.get("blue_zone", {}).get("pct_cap", gcap)))
	var room := 1.0 - 2.0 * float(k["edge_margin"]) - gw - 2.0 * bw - 2.0 * float(k["zone_gap"])
	if room <= 0.0:
		report.add(F, "edge_margin", "the widest geared zones leave no room for blue (Formula 3: %.3f)" % room)


## Formula 3: [green, blue] as Vector2(left, right) from the two needle draws [param u1], [param u2].
## Blue is uniform over all the space it may use, left or right of green.
static func place(green_w: float, blue_w: float, m: float, gap: float, u1: float, u2: float) -> Array[Vector2]:
	var g0 := m + u1 * (1.0 - 2.0 * m - green_w)
	var l_left := maxf(0.0, g0 - gap - blue_w - m)
	var l_right := maxf(0.0, (1.0 - m - blue_w) - (g0 + green_w + gap))
	var t := u2 * (l_left + l_right)
	var b0 := m + t if t < l_left else g0 + green_w + gap + (t - l_left)
	return [Vector2(g0, g0 + green_w), Vector2(b0, b0 + blue_w)]


## One step of the needle from [param pos] in direction [param dir]: returns
## [new_pos, new_dir, s_lo, s_hi] where [s_lo, s_hi] covers every point passed, bounce included.
static func advance(pos: float, dir: float, speed: float, dt: float) -> Array[float]:
	var n := pos + dir * speed * dt
	if n >= 1.0:
		return [2.0 - n, -1.0, minf(pos, 2.0 - n), 1.0]
	if n <= 0.0:
		return [-n, 1.0, 0.0, maxf(pos, -n)]
	return [n, dir, minf(pos, n), maxf(pos, n)]


## Formula 4: the result of a stop over the swept interval [a, b] with spare misses [param spare].
## Edges are inclusive; EDGE_EPS absorbs Vector2's 32-bit rounding of the zone edges.
static func score(a: float, b: float, green: Vector2, blue: Vector2, spare: int) -> StringName:
	if b >= blue.x - EDGE_EPS and a <= blue.y + EDGE_EPS:
		return &"blue"
	if b >= green.x - EDGE_EPS and a <= green.y + EDGE_EPS:
		return &"green"
	return &"spared" if spare > 0 else &"miss"


## Formula 4: where the needle is drawn after scoring [param zone]: the zone's point inside [a, b]
## nearest to [param now].
static func drawn_at(zone: Vector2, a: float, b: float, now: float) -> float:
	return clampf(now, maxf(a, zone.x), minf(b, zone.y))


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
	var c := 0 if result.is_junk else clampi(result.rarity_index, 0, 5)
	var speed0 := _gear.resolve(&"needle_speed", float(_k["speed_base"][c]) * (float(_k["junk_speed_mult"]) if result.is_junk else 1.0), loadout, INF, -0.25, 1.0)
	speed0 *= float(_k["yak_speed_mult"]) if yak else 1.0
	var green := _gear.resolve(&"green_zone", float(_k["green_base"][c]), loadout, INF, -0.5, 0.25)
	var blue := _gear.resolve(&"blue_zone", float(_k["blue_base"][c]), loadout, INF, -0.5, 0.25)
	var needed := (int(_k["junk_pulls"]) if result.is_junk else int(_k["pulls_base"][c])) + (int(_k["trophy_pulls"]) if result.is_trophy and not result.is_junk and not result.is_lost_legend else 0)
	return {"result": result, "speed0": speed0, "speed": speed0, "green_w": green, "blue_w": blue, "pulls": int(_k["pulls_start"]),
		"needed": needed, "pos": 0.0, "dir": 1.0, "stops": 0, "pause": 0.0, "armed": false, "green": Vector2.ZERO,
		"blue": Vector2.ZERO, "last": &"", "spare": int(floor(_gear.resolve(&"line_forgiveness", 0.0, loadout, 2.0)))}


func _on_fish_hooked(p: int, result: CatchResult) -> void:
	if _f.has(p):
		return   # rule 16: a second fish_hooked during a fight is ignored
	var f := setup_fight(result, _inv.loadout(p), _chill.is_yak_locked(p))
	_place_zones(f)
	_f[p] = f


func _on_catch_cancelled(p: int) -> void:
	_f.erase(p)


func _place_zones(f: Dictionary) -> void:
	var u1 := _rng.randf()
	var u2 := _rng.randf()
	var z := place(float(f["green_w"]), float(f["blue_w"]), float(_k["edge_margin"]), float(_k["zone_gap"]), u1, u2)
	f["green"] = z[0]
	f["blue"] = z[1]


func tick(delta: float) -> void:
	for p: int in _f.keys():
		var f: Dictionary = _f[p]
		var dt := _session.game_dt(delta, p)
		if float(f["pause"]) > 0.0:
			f["pause"] = float(f["pause"]) - dt
			if float(f["pause"]) > 0.0:
				continue
			_place_zones(f)   # AC-22: a press in the step the pause ends scores
		var step := advance(float(f["pos"]), float(f["dir"]), float(f["speed"]), dt)
		f["pos"] = step[0]
		f["dir"] = step[1]
		# Rule 9 (Bite Timing): the hook-set press is never also the first stop.
		var armed := bool(f["armed"])
		f["armed"] = true
		if armed and p == _session.local_player() and _input.pressed(&"fish"):
			_stop(p, f, step[2], step[3])


## Formula 4 (swept): the needle's path this frame counts, so a fast needle cannot skip a zone.
func _stop(p: int, f: Dictionary, a: float, b: float) -> void:
	var blue: Vector2 = f["blue"]
	var green: Vector2 = f["green"]
	var res := score(a, b, green, blue, int(f["spare"]))
	match res:
		&"blue":
			f["pulls"] = int(f["pulls"]) + int(_k["pulls_blue"])
			f["pos"] = drawn_at(blue, a, b, float(f["pos"]))
		&"green":
			f["pulls"] = int(f["pulls"]) + int(_k["pulls_green"])
			f["pos"] = drawn_at(green, a, b, float(f["pos"]))
		&"spared":
			f["spare"] = int(f["spare"]) - 1
		_:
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
