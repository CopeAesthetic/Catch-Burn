class_name SettingsInput
extends Node
## Settings & Input (Foundation, step 4). The only code that reads devices (ADR-0005 D1).
## Keeps per-action state (held, pressed/released edges for this frame), the look delta,
## the active device family and the one input context.
## Pre-alpha scope: the action table, contexts, edges, mouse/stick look and pause.
## No settings file, rebinding or settings screen yet (stories 012-024).

const CONTEXTS: Array[StringName] = [&"main_menu", &"gameplay", &"phone", &"dock_menu", &"settings", &"rebind_capture", &"cutscene_loading"]

## Actions live in each context; everything else reads as released there.
const LIVE: Dictionary = {
	&"gameplay": [&"move_forward", &"move_back", &"move_left", &"move_right", &"interact", &"fish", &"smoke", &"eat", &"strain_next", &"phone", &"pause"],
	&"phone": [&"menu_up", &"menu_down", &"menu_accept", &"menu_back", &"phone", &"move_forward", &"move_back", &"move_left", &"move_right"],
	&"dock_menu": [&"menu_up", &"menu_down", &"menu_accept", &"menu_back"],
	&"settings": [&"menu_up", &"menu_down", &"menu_accept", &"menu_back", &"pause"],
	&"main_menu": [&"menu_up", &"menu_down", &"menu_accept", &"menu_back"],
	&"cutscene_loading": [&"interact"],
	&"rebind_capture": [],
}

var context: StringName = &"gameplay"
var active_device: StringName = &"keyboard_mouse"

var _events: EventHub
var _session: Session
var _bindings: Dictionary = {}          # StringName -> {keys: Array[int], mouse: Array[int], joy: Array[int], axis: Array}
var _raw_held: Dictionary = {}          # StringName -> int (count of bound sources held)
var _sources: Dictionary = {}           # source key String -> bool
var _pressed: Dictionary = {}
var _released: Dictionary = {}
var _axes: Dictionary = {}              # int axis -> float
var _look: Vector2 = Vector2.ZERO
var _look_cfg: Dictionary = {}
var _values: Dictionary = {&"mouse_sensitivity": 1.0, &"invert_y": false, &"brightness": 1.0, &"vertex_wobble": true, &"crt": false}


## Checks the action table at build step 3 (ADR-0005 D2).
static func check_actions(parsed: Dictionary, report: DataReport) -> void:
	var path := "res://data/input/actions.json"
	if not (parsed.get("actions") is Array):
		report.add(path, "actions", "missing list")
		return
	var seen := {}
	for a: Dictionary in parsed["actions"]:
		var id := String(a.get("id", ""))
		if id.is_empty() or seen.has(id):
			report.add(path, "actions", "empty or duplicate id '%s'" % id)
		seen[id] = true
		for k: String in a.get("keys", []):
			if OS.find_keycode_from_string(k) == KEY_NONE:
				report.add(path, "actions.%s" % id, "unknown key '%s'" % k)


func setup(session: Session, events: EventHub, actions: Dictionary) -> void:
	_session = session
	_events = events
	for a: Dictionary in actions["actions"]:
		var keys: Array[int] = []
		for k: String in a.get("keys", []):
			keys.append(OS.find_keycode_from_string(k))
		var mouse: Array[int] = []
		for b: Variant in a.get("mouse_buttons", []):
			mouse.append(int(b))
		var joy: Array[int] = []
		for b: Variant in a.get("joy_buttons", []):
			joy.append(int(b))
		var axis: Array = a.get("joy_axis", [])
		_bindings[StringName(a["id"])] = {"keys": keys, "mouse": mouse, "joy": joy, "axis": axis}
	_look_cfg = actions.get("look", {})
	set_context(&"gameplay")


## Setting value by name. Pre-alpha: defaults only (no settings file yet).
func value(setting: StringName) -> Variant:
	return _values.get(setting)


func _input(event: InputEvent) -> void:
	handle_event(event)


## Feeds one raw event. Tests call this directly (ADR-0005 Implementation Guidelines).
func handle_event(event: InputEvent) -> void:
	if event is InputEventAction:
		return
	if event is InputEventKey:
		var ek := event as InputEventKey
		if ek.echo:
			return
		_set_family(&"keyboard_mouse")
		_source("k%d" % ek.physical_keycode, ek.pressed, func(b: Dictionary) -> bool: return (b["keys"] as Array).has(ek.physical_keycode))
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		_set_family(&"keyboard_mouse")
		_source("m%d" % mb.button_index, mb.pressed, func(b: Dictionary) -> bool: return (b["mouse"] as Array).has(mb.button_index))
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_look += mm.relative * float(_values[&"mouse_sensitivity"])
	elif event is InputEventJoypadButton:
		var jb := event as InputEventJoypadButton
		_set_family(&"gamepad")
		_source("j%d" % jb.button_index, jb.pressed, func(b: Dictionary) -> bool: return (b["joy"] as Array).has(jb.button_index))
	elif event is InputEventJoypadMotion:
		var jm := event as InputEventJoypadMotion
		_axes[jm.axis] = jm.axis_value
		if absf(jm.axis_value) > 0.5:
			_set_family(&"gamepad")
		for action: StringName in _bindings:
			var ax: Array = _bindings[action]["axis"]
			if ax.size() == 2 and int(ax[0]) == jm.axis:
				var on := jm.axis_value * float(ax[1]) > 0.5
				_source_one(action, "a%d_%d" % [jm.axis, int(ax[1])], on)


func _source(key: String, down: bool, matches: Callable) -> void:
	for action: StringName in _bindings:
		if matches.call(_bindings[action]):
			_source_one(action, key, down)


func _source_one(action: StringName, key: String, down: bool) -> void:
	var sk := "%s|%s" % [action, key]
	var was: bool = _sources.get(sk, false)
	if was == down:
		return
	_sources[sk] = down
	var count: int = _raw_held.get(action, 0) + (1 if down else -1)
	count = maxi(count, 0)
	var held_before: bool = _raw_held.get(action, 0) > 0
	_raw_held[action] = count
	if count > 0 and not held_before:
		_pressed[action] = true
	elif count == 0 and held_before:
		_released[action] = true


func _set_family(family: StringName) -> void:
	if family != active_device:
		active_device = family
		_events.announce_active_device_changed(family)


func _live(action: StringName) -> bool:
	return (LIVE.get(context, []) as Array).has(action)


## True while [param action] is held and live in the current context.
func held(action: StringName) -> bool:
	return _live(action) and _raw_held.get(action, 0) > 0


## True on the frame [param action] went down. Read in _process time only.
func pressed(action: StringName) -> bool:
	return _live(action) and _pressed.get(action, false)


func released(action: StringName) -> bool:
	return _live(action) and _released.get(action, false)


## The move vector (x right, y forward), length at most 1. Physics code reads this.
func move_axis() -> Vector2:
	var v := Vector2(
		(1.0 if held(&"move_right") else 0.0) - (1.0 if held(&"move_left") else 0.0),
		(1.0 if held(&"move_forward") else 0.0) - (1.0 if held(&"move_back") else 0.0))
	var stick := Vector2(_axes.get(0, 0.0), -float(_axes.get(1, 0.0)))
	if stick.length() > float(_look_cfg.get("deadzone", 0.2)) and _live(&"move_forward"):
		v = stick
	return v.limit_length(1.0)


## Look delta in degrees since the last call (mouse) plus the stick over [param delta].
func take_look(delta: float) -> Vector2:
	var out := _look * 0.12
	_look = Vector2.ZERO
	var dz := float(_look_cfg.get("deadzone", 0.2))
	var stick := Vector2(_axes.get(int(_look_cfg.get("joy_axis_x", 2)), 0.0), _axes.get(int(_look_cfg.get("joy_axis_y", 3)), 0.0))
	if stick.length() > dz:
		out += stick * float(_look_cfg.get("stick_deg_per_s", 140.0)) * delta
	if not (context == &"gameplay"):
		return Vector2.ZERO
	if bool(_values[&"invert_y"]):
		out.y = -out.y
	return out


## Changes the one input context; cancels holds and announces the change.
func set_context(next: StringName) -> void:
	assert(CONTEXTS.has(next))
	context = next
	_pressed.clear()
	_released.clear()
	_look = Vector2.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next == &"gameplay" else Input.MOUSE_MODE_VISIBLE
	_events.announce_input_context_changed(next)


## Main calls this at the end of _process: edges last exactly one frame.
func end_frame() -> void:
	_pressed.clear()
	_released.clear()
