class_name BiteTiming
extends Node
## Bite Timing (Feature). After a landing: a wait (shorter in shade, longer at night, with jitter),
## then FISH ON and a hook-set window. A hook-set rolls the catch (Fish DB) through a GameCommand
## and announces fish_hooked for Reel-in Needle (registry: bite_mean_wait, bite_wait_draw).

var _legend_due: Callable
var _session: Session
var _events: EventHub
var _input: SettingsInput
var _day: DayNightSleep
var _shade: ShadeSweetSpots
var _fish: FishDB
var _gear: GearDB
var _inv: InventoryStorage
var _log: FishingLogUnc
var _strains: StrainsUnlockChain
var _chill: ChillMeterSmoking
var _cast: CastingTangle
var _k: Dictionary
var _p: Dictionary = {}


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("bite_open_base", 0.5, 30).knob("bite_shade_base", 0.2, 30).knob("bite_jitter_s", 0, 5) \
		.knob("jitter_cap_frac", 0, 1).knob("bite_wait_min_s", 0.1, 5).knob("night_bite_mult", 1, 3).knob("hookset_window_base", 0.3, 5)


func setup(session: Session, events: EventHub, input: SettingsInput, day: DayNightSleep, shade: ShadeSweetSpots,
		fish: FishDB, gear: GearDB, inv: InventoryStorage, log: FishingLogUnc, strains: StrainsUnlockChain,
		chill: ChillMeterSmoking, cast: CastingTangle, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_day = day
	_shade = shade
	_fish = fish
	_gear = gear
	_inv = inv
	_log = log
	_strains = strains
	_chill = chill
	_cast = cast
	_k = knobs
	for p in session.players():
		_p[p] = {"state": &"idle", "t": 0.0, "shaded": false}
	events.line_landed.connect(_on_line_landed)
	events.line_reeled_in.connect(_on_line_reeled_in)
	events.line_lost.connect(_on_line_lost)
	day.register_catch_reporter(catch_in_progress)
	session.register_command(&"roll_catch", _on_roll_catch)


## Lost Legends' lost_legend_due(player) (rule 5), read into every catch request.
func set_legend_due(query: Callable) -> void:
	_legend_due = query


func catch_in_progress(p: int) -> bool:
	return _p.has(p) and (_p[p]["state"] == &"biting" or _p[p]["state"] == &"hooked")


func state(p: int) -> StringName:
	return _p[p]["state"]


func window_left(p: int) -> float:
	return float(_p[p]["t"]) if _p[p]["state"] == &"biting" else 0.0


func last_shaded(p: int) -> bool:
	return bool(_p[p]["shaded"])


## Formula: mean wait, then the jittered draw.
func draw_wait(shaded: bool, night: bool, loadout: Array, u: float) -> float:
	var open := float(_k["bite_open_base"])
	var gap := _gear.resolve(&"sweet_spot_bonus", open - float(_k["bite_shade_base"]), loadout, INF, -0.5, 0.5)
	var base := maxf(0.0, open - gap) if shaded else open
	var mean := _gear.resolve(&"bite_wait", base, loadout, INF, -0.3, 1.0) * (float(_k["night_bite_mult"]) if night else 1.0)
	var j := minf(float(_k["bite_jitter_s"]), float(_k["jitter_cap_frac"]) * mean)
	return maxf(float(_k["bite_wait_min_s"]), mean + j * (2.0 * u - 1.0))


func _on_line_landed(p: int, point: Vector3) -> void:
	var shaded := _shade.in_shade(point)
	_p[p]["shaded"] = shaded
	_events.announce_line_shade_checked(p, shaded)
	_p[p]["state"] = &"waiting"
	_p[p]["t"] = draw_wait(shaded, _day.is_night(), _inv.loadout(p), _session.rng(&"wait").randf())


func _on_line_reeled_in(p: int) -> void:
	_on_line_gone(p)


func _on_line_lost(p: int, _reason: StringName) -> void:
	_on_line_gone(p)


func _on_line_gone(p: int) -> void:
	match _p[p]["state"]:
		&"waiting":
			_p[p]["state"] = &"idle"   # a wait ends silently
		&"biting", &"hooked":
			_p[p]["state"] = &"idle"
			_events.announce_catch_cancelled(p)
			_events.announce_catch_finished(p, &"line_lost")


func tick(delta: float) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		var dt := _session.game_dt(delta, p)
		match s["state"]:
			&"waiting":
				s["t"] = float(s["t"]) - dt
				if float(s["t"]) <= 0.0:
					s["state"] = &"biting"
					s["t"] = _gear.resolve(&"hookset_window", float(_k["hookset_window_base"]), _inv.loadout(p), 1.0)
					_cast.bite_started(p)
					_events.announce_fish_bit(p)
			&"biting":
				if p == _session.local_player() and _input.pressed(&"fish"):
					s["state"] = &"hooked"
					_session.request(GameCommand.make(&"roll_catch", p))
				else:
					s["t"] = float(s["t"]) - dt
					if float(s["t"]) <= 0.0:
						s["state"] = &"idle"
						_events.announce_catch_finished(p, &"hook_missed")
						_events.announce_message_posted(p, "Too slow! It spat the hook.")
						_cast.catch_ended(p)


## Host-side: builds the catch request and rolls it with the catch stream.
func _on_roll_catch(c: GameCommand) -> void:
	var p := c.player
	var req := CatchRequest.new()
	req.pond = _shade.pond_id()
	var strain := _chill.strain_in_effect(p)
	req.tier = _strains.effective_tier(strain, req.pond)
	req.chill_state = mini(_chill.chill_state(p), 4)
	req.logged = _log.logged_set(p, req.pond)
	var lure := _gear.lure_of(_inv.loadout(p))
	if not lure.is_empty():
		req.lure_tag = lure["tag"]
		req.lure_bias = lure["bias"]
	req.lost_legend = _legend_due.is_valid() and bool(_legend_due.call(p))
	if not req.lost_legend and _chill.bonus_ready(p) and req.tier == 3:
		req.yak_bonus = true
		_chill.yak_bonus_spent(p)
	var result := _fish.roll(req, _session.rng(&"catch"))
	if req.yak_bonus:
		result.flag_spent = &"yak_bonus"
	elif req.lost_legend:
		result.flag_spent = &"lost_legend"
	_events.announce_fish_hooked(p, result)


## Reel-in Needle's call back: the fight is over.
func catch_resolved(p: int, outcome: StringName) -> void:
	_p[p]["state"] = &"idle"
	_events.announce_catch_finished(p, outcome)
	_cast.catch_ended(p)
