class_name DayNightSleep
extends Node
## Day, Night & Sleep (Foundation, step 6). The clock, phases, midnight warnings and grace,
## the bed, and the overnight's fixed step order (design/gdd/day-night-sleep.md, ADR-0003).

## Formula 1's cap on one frame's time, so a hitch cannot eat a stretch of the day.
const MAX_STEP_S := 0.1

var time_of_day: float = 7.0     # in-game hours, 6.0 .. 24.0
var day_number: int = 1
var phase: StringName = &"dawn"

var _session: Session
var _events: EventHub
var _k: Dictionary
var _steps: Dictionary = {1: [], 2: [], 3: []}   # int -> Array[Callable]
var _catch_reporters: Array[Callable] = []
var _wake_placer: Callable
var _request_transition: Callable
var _current_area: Callable
var _ensure_home: Callable
var _release: Callable
var _warned: Dictionary = {}
var _grace_left: float = -1.0
var _overnight_running: bool = false
var _wake_running: bool = false
## Multiplayer rule 10: on a guest the clock is the host's; NetSession moves it (Formula 3).
var follower: bool = false


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("day_length_s", 720, 1440).knob("sunrise_hour", 6, 6).knob("dawn_end_hour", 7, 10) \
		.knob("dusk_start_hour", 17, 20).knob("warn1_lead_s", 120, 300).knob("warn2_lead_s", 30, 120) \
		.knob("midnight_grace_s", 5, 45).knob("new_game_hour", 6, 20)


## Formula 2's load check: dawn_end_hour < dusk_start_hour < night_start_hour and
## warn2_lead_s < warn1_lead_s. Names the first rule broken; true when the config passes.
static func check_order(k: Dictionary, report: DataReport) -> bool:
	const F := "day_night_sleep.json"
	var rate := (24.0 - float(k["sunrise_hour"])) / float(k["day_length_s"])
	var night := 24.0 - float(k["warn1_lead_s"]) * rate
	if float(k["dawn_end_hour"]) >= float(k["dusk_start_hour"]):
		report.add(F, "dawn_end_hour", "must be before dusk_start_hour")
	elif float(k["dusk_start_hour"]) >= night:
		report.add(F, "dusk_start_hour", "must be before night_start_hour %.3f (24 - warn1_lead_s x clock_rate)" % night)
	elif float(k["warn2_lead_s"]) >= float(k["warn1_lead_s"]):
		report.add(F, "warn2_lead_s", "must be less than warn1_lead_s")
	else:
		return true
	return false


## Formula 1: the clock after a running step of [param dt] real seconds, capped at 0.1 s a frame.
static func advance(hour: float, dt: float, rate: float) -> float:
	return minf(24.0, hour + minf(dt, MAX_STEP_S) * rate)


func setup(session: Session, events: EventHub, save: SaveRegistry, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_k = knobs
	var def := SectionDef.new()
	def.name = &"day"
	def.scope = SectionDef.Scope.WORLD
	def.to_plain = _to_plain
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 256
	save.register_section(def)


## In-game hours per real second.
func clock_rate() -> float:
	return (24.0 - float(_k["sunrise_hour"])) / float(_k["day_length_s"])


## The hour night starts: the first warning's lead before midnight (registry: night_start_hour).
func night_start_hour() -> float:
	return 24.0 - float(_k["warn1_lead_s"]) * clock_rate()


func is_night() -> bool:
	return time_of_day >= night_start_hour()


func seconds_to_midnight() -> float:
	return (24.0 - time_of_day) / clock_rate()


func sunrise_hour() -> float:
	return float(_k["sunrise_hour"])


## Overnight slots 1-3: spoilage, payout, deliveries. Slot 4 is day_started.
func register_overnight_step(slot: int, handler: Callable) -> void:
	(_steps[slot] as Array).append(handler)


func register_catch_reporter(reporter: Callable) -> void:
	_catch_reporters.append(reporter)


func register_wake_placer(placer: Callable) -> void:
	_wake_placer = placer


## Scene Flow's callbacks (ADR-0007 D9). [param release] is the owner's call back after Hold.
## Pond & Area Travel rule 12: called first in the overnight's and a blackout's Hold, so the
## party wakes in the current area's shack even when the night falls on a pond level.
func register_wake_level(ensure_home: Callable) -> void:
	_ensure_home = ensure_home


func register_transitions(request: Callable, current_area: Callable, release: Callable) -> void:
	_request_transition = request
	_current_area = current_area
	_release = release


## Formula 3: true while any connected player has a catch under way (the drift-off waits).
func any_catch_in_progress() -> bool:
	for pl in _session.players():
		if catch_in_progress(pl):
			return true
	return false


func catch_in_progress(player: int) -> bool:
	for r in _catch_reporters:
		if r.call(player):
			return true
	return false


func tick(delta: float) -> void:
	var dt := _session.game_dt(delta)
	if follower or dt <= 0.0 or _overnight_running:
		return
	if time_of_day < 24.0:
		time_of_day = advance(time_of_day, dt, clock_rate())
		_update_phase()
		_check_warnings()
		if time_of_day >= 24.0:
			_grace_left = float(_k["midnight_grace_s"])
	else:
		# Midnight grace: a catch in progress may finish, up to midnight_grace_s.
		_grace_left -= dt
		if _grace_left <= 0.0 or not any_catch_in_progress():
			start_overnight(&"midnight")


## A guest's clock step (Multiplayer Formula 3): never backwards, phases and warnings as usual.
func follow_to(hour: float) -> void:
	if hour < time_of_day:
		return
	time_of_day = minf(24.0, hour)
	_update_phase()
	_check_warnings()


func _update_phase() -> void:
	var p: StringName
	if is_night():
		p = &"night"
	elif time_of_day >= float(_k["dusk_start_hour"]):
		p = &"dusk"
	elif time_of_day >= float(_k["dawn_end_hour"]):
		p = &"day"
	else:
		p = &"dawn"
	if p != phase:
		phase = p
		_events.announce_phase_changed(p)


func _check_warnings() -> void:
	var s := seconds_to_midnight()
	if s <= float(_k["warn1_lead_s"]) and not _warned.has(&"getting_late"):
		_warned[&"getting_late"] = true
		_events.announce_warning_raised(_session.local_player(), &"getting_late")
	if s <= float(_k["warn2_lead_s"]) and not _warned.has(&"last_call"):
		_warned[&"last_call"] = true
		_events.announce_warning_raised(_session.local_player(), &"last_call")


## Bed query for Interaction (registered by Interaction in its setup).
func bed_query(_player: int, _id: StringName) -> Dictionary:
	if _overnight_running:
		return {"usable": false, "verb": "Sleep", "label": "Bed"}
	return {"usable": true, "verb": "Sleep", "label": "Bed"}


func bed_use(_player: int, _id: StringName) -> void:
	start_overnight(&"bed")


## Starts the overnight: announced before the transition's Cover (ADR-0003 D4).
func start_overnight(reason: StringName) -> void:
	if _overnight_running:
		return
	_overnight_running = true
	_events.announce_overnight_started(reason)
	var req := TransitionRequest.new()
	req.kind = &"overnight"
	req.player = _session.local_player()
	req.on_hold = _overnight_hold
	req.on_ended = _overnight_ended
	_request_transition.call(req)


## True from the overnight's start until its wake ends (a drink is dropped meanwhile; Hunger rule 12).
func is_handover_running() -> bool:
	return _overnight_running or _wake_running


## Wakes [param player] in bed without a new day (the blackout; rule 9). The clock is unchanged.
func wake_in_bed(player: int, reason: StringName) -> void:
	if _overnight_running or _wake_running:
		return
	_wake_running = true
	var req := TransitionRequest.new()
	req.kind = reason
	req.player = player
	req.on_hold = func(pl: int) -> void:
		if _ensure_home.is_valid():
			_ensure_home.call()
		var area: AreaRoot = _current_area.call()
		_wake_placer.call(pl, area.wake_point(pl))
		_release.call(pl, true)
	req.on_ended = func(pl: int, _o: StringName) -> void:
		_wake_running = false
		_events.announce_woke_in_bed(pl, reason)
	_request_transition.call(req)


func _overnight_hold(player: int) -> void:
	_session.stop_time(&"overnight")
	if _ensure_home.is_valid():
		_ensure_home.call()
	for slot in [1, 2, 3]:
		for h: Callable in _steps[slot]:
			h.call()
	day_number += 1
	time_of_day = float(_k["sunrise_hour"])
	_warned.clear()
	_grace_left = -1.0
	_update_phase()
	_events.announce_day_started(day_number)
	_session.resume_time(&"overnight")
	var area: AreaRoot = _current_area.call()
	_wake_placer.call(player, area.wake_point(player))
	_release.call(player, true)


func _overnight_ended(player: int, _outcome: StringName) -> void:
	_overnight_running = false
	_events.announce_woke_in_bed(player, &"overnight")


func _to_plain(_p: int) -> Dictionary:
	return {"time_of_day": time_of_day, "day_number": day_number}


func _from_plain(_p: int, d: Dictionary) -> Error:
	time_of_day = clampf(float(d.get("time_of_day", 7.0)), 6.0, 24.0)
	day_number = maxi(1, int(d.get("day_number", 1)))
	return OK


func _new_game(_p: int) -> void:
	time_of_day = float(_k["new_game_hour"])
	day_number = 1
	phase = &""
	_update_phase()
