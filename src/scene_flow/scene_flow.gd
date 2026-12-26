class_name SceneFlow
extends Node
## Scene Flow (Foundation, step 8). MVP fade-only transition contract (ADR-0007 D6-D7):
## Cover (fade out) -> Hold (owner works, places the player, calls release) -> Reveal (fade in).
## Cover timers run on real delta. Background loading waits for ADR-0013 (Proposed).

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _frame: RetroFrame
var _k: Dictionary
var _areas: Dictionary = {}       # StringName -> scene path
var _slot: Node3D
var _area: AreaRoot
var _area_checks: Array[Callable] = []   # (area, report) -> bool, run after the area's own check
var _cover: ColorRect
var _req: TransitionRequest
var _state: StringName = &"boot"
var _t: float = 0.0
var _released: bool = false
var _hold_start_ms: int = 0
var _context_before: StringName = &"gameplay"
var _skip_fresh: bool = false
var _skip_t: float = 0.0


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("cover_fade_s", 0.1, 1.0).knob("pushoff_s", 2.0, 6.0).knob("climbout_s", 2.0, 6.0) \
		.knob("hold_cap_s", 20, 120).knob("overnight_hold_s", 0.0, 5.0).knob("skip_hold_s", 0.3, 1.0)


## Rule 8: whether a transition kind is a skippable cutscene (the kayak ritual).
static func skippable(kind: StringName) -> bool:
	return kind == &"push_off" or kind == &"climb_out"


## Rule 8: one step of the skip hold. [param fresh] is a press seen during this transition (a hold
## carried in from before it never counts). Returns the new held time; skipped once it reaches
## [param skip_hold_s].
static func skip_step(held_s: float, fresh: bool, holding: bool, dt: float) -> float:
	return held_s + dt if fresh and holding else 0.0


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame,
		day: DayNightSleep, areas: Dictionary, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_frame = frame
	_k = knobs
	for a: Dictionary in areas["areas"]:
		_areas[StringName(a["id"])] = String(a["scene"])
	_slot = Node3D.new()
	_slot.name = "AreaSlot"
	frame.get_world_viewport().add_child(_slot)
	var layer := CanvasLayer.new()
	layer.layer = UILayers.COVER
	layer.name = "Cover"
	add_child(layer)
	_cover = ColorRect.new()
	_cover.color = Color.BLACK
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_cover)
	day.register_transitions(transition, current_area, release)


## Registers a check run on every area load after the area's own (Player Controller's launch-point
## clearance, AC-31). [param check] is (area: AreaRoot, report: DataReport) -> bool.
func register_area_check(check: Callable) -> void:
	_area_checks.append(check)


func _area_ok(area: AreaRoot, report: DataReport) -> bool:
	var ok := area.check(report)
	ok = _frame.check_area(area, report) and ok
	for c: Callable in _area_checks:
		ok = bool(c.call(area, report)) and ok
	return ok


## Boot only: instantiates, binds, adds and checks the initial area. Returns false on a failed check.
func load_initial_area(area_id: StringName, services: Services, report: DataReport) -> bool:
	if not _areas.has(area_id):
		report.add("res://data/areas.json", String(area_id), "unknown area id")
		return false
	var packed := load(_areas[area_id]) as PackedScene
	if packed == null:
		report.add(_areas[area_id], "", "scene failed to load")
		return false
	_area = packed.instantiate() as AreaRoot
	_area.bind(services)
	_slot.add_child(_area)
	if not _area_ok(_area, report):
		return false
	_frame.set_area_lighting(_area)
	_events.announce_area_ready(area_id)
	return true


## Swaps the loaded level for [param level] (Pond & Area Travel; ADR-0007 D2 area swap). Call in
## a transition's Hold, or before play starts. The old level is unbound and freed; the new one is
## bound, added and checked, then area_ready fires. Returns false (old level kept) on a failed check.
func swap_level(level: AreaRoot, services: Services, report: DataReport) -> bool:
	level.bind(services)
	_slot.add_child(level)
	if not _area_ok(level, report):
		level.unbind()
		_slot.remove_child(level)
		level.queue_free()
		return false
	var old := _area
	_area = level
	_frame.set_area_lighting(level)
	if old != null:
		old.unbind()
		_slot.remove_child(old)
		old.queue_free()
	_events.announce_area_ready(level.area_id)
	return true


## Fades the boot cover up.
func reveal_boot() -> void:
	_state = &"reveal"
	_t = 0.0
	_req = null


func current_area() -> AreaRoot:
	return _area


func state(_player: int) -> StringName:
	return _state


func busy() -> bool:
	return _state != &"idle"


## Starts a transition; false when one is already running (one per player).
func transition(req: TransitionRequest) -> bool:
	if _state != &"idle":
		return false
	_req = req
	_state = &"cover"
	_t = 0.0
	_released = false
	_skip_fresh = false
	_skip_t = 0.0
	# A transition is a forced exit for menu screens (Settings & Input rule 20), so they come back as Gameplay.
	_context_before = _input.context if not _input.context in [&"cutscene_loading", &"dock_menu", &"phone"] else &"gameplay"
	_input.set_context(&"cutscene_loading")
	_session.stop_time(&"transition")
	_events.announce_load_started(req.kind)
	return true


## The owner's only call back: its Hold work is done.
func release(_player: int, _ok: bool = true) -> void:
	_released = true


## Real-time tick (Main._process).
func tick(delta: float) -> void:
	var fade := float(_k["cover_fade_s"])
	match _state:
		&"boot":
			_cover.color.a = 1.0
		&"idle":
			_cover.color.a = 0.0
		&"cover":
			_t += delta
			_cover.color.a = clampf(_t / fade, 0.0, 1.0)
			if _t >= fade:
				_state = &"hold"
				_t = 0.0
				_hold_start_ms = Time.get_ticks_msec()
				if _req.on_hold.is_valid():
					_req.on_hold.call(_req.player)
		&"hold":
			_cover.color.a = 1.0
			_t += delta
			if skippable(_req.kind):
				if _input.pressed(&"interact"):
					_skip_fresh = true
				_skip_t = skip_step(_skip_t, _skip_fresh, _input.held(&"interact"), delta)
				if not _input.held(&"interact"):
					_skip_fresh = false
				if _skip_t >= float(_k["skip_hold_s"]):
					_t = maxf(_t, _min_hold(_req.kind))   # jump to the cutscene's last frame
			if _released and _t >= _min_hold(_req.kind):
				_state = &"reveal"
				_t = 0.0
			elif Time.get_ticks_msec() - _hold_start_ms > int(float(_k["hold_cap_s"]) * 1000.0):
				push_error("SceneFlow: hold watchdog fired for %s" % _req.kind)
				_state = &"reveal"
				_t = 0.0
		&"reveal":
			_t += delta
			_cover.color.a = 1.0 - clampf(_t / fade, 0.0, 1.0)
			if _t >= fade:
				_state = &"idle"
				_cover.color.a = 0.0
				if _req != null:
					_finish()


func _min_hold(kind: StringName) -> float:
	match kind:
		&"push_off":
			return float(_k["pushoff_s"])
		&"climb_out":
			return float(_k["climbout_s"])
		&"overnight", &"blackout", &"flight":
			return float(_k["overnight_hold_s"])
	return 0.0


func _finish() -> void:
	var req := _req
	_req = null
	_session.resume_time(&"transition")
	_input.set_context(_context_before)
	_events.announce_load_finished(req.kind, true)
	if req.on_ended.is_valid():
		req.on_ended.call(req.player, &"ok")
	_events.announce_transition_finished(req.player, req.kind, true)
