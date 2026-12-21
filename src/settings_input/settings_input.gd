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
	&"phone": [&"menu_up", &"menu_down", &"menu_left", &"menu_right", &"menu_accept", &"menu_back", &"phone", &"move_forward", &"move_back", &"move_left", &"move_right"],
	&"dock_menu": [&"menu_up", &"menu_down", &"menu_left", &"menu_right", &"menu_accept", &"menu_back"],
	&"settings": [&"menu_up", &"menu_down", &"menu_left", &"menu_right", &"menu_accept", &"menu_back", &"pause"],
	&"main_menu": [&"menu_up", &"menu_down", &"menu_left", &"menu_right", &"menu_accept", &"menu_back"],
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
## Every player setting with its default (settings-input.md rule 8). Ranges in [constant RANGES].
const DEFAULTS: Dictionary = {
	&"vol_master": 100, &"vol_ambient": 80, &"vol_music": 60, &"vol_sfx": 80, &"vol_voice": 90, &"vol_ui": 70,
	&"mute_unfocused": true,
	&"display_mode": 1, &"vsync": true, &"frame_cap": 60, &"fov": 75.0, &"brightness": 1.0,
	&"vertex_wobble": true, &"crt": false,
	&"mouse_sensitivity": 1.0, &"invert_y": false, &"stick_sensitivity": 1.0, &"invert_stick_y": false,
	&"stick_deadzone": 0.15, &"swap_sticks": false, &"vibration": true,
	&"cast_toggle": false, &"tangle_hold": false, &"subtitles": true, &"subtitle_size": 1, &"ui_scale": 1.0,
	&"camera_bob": 100,
}
const RANGES: Dictionary = {
	&"vol_master": [0, 100], &"vol_ambient": [0, 100], &"vol_music": [0, 100], &"vol_sfx": [0, 100],
	&"vol_voice": [0, 100], &"vol_ui": [0, 100], &"display_mode": [0, 2], &"frame_cap": [0, 60],
	&"fov": [60.0, 100.0], &"brightness": [0.8, 1.2], &"mouse_sensitivity": [0.1, 3.0],
	&"stick_sensitivity": [0.1, 3.0], &"stick_deadzone": [0.05, 0.4], &"subtitle_size": [0, 2], &"ui_scale": [0.8, 1.5],
	&"camera_bob": [0, 100],
}
const SETTINGS_VERSION := 1
## Actions that cannot be rebound (rule 10).
const FIXED_ACTIONS: Array[StringName] = [&"pause", &"menu_back", &"menu_up", &"menu_down", &"menu_left", &"menu_right", &"menu_accept"]

var _values: Dictionary = DEFAULTS.duplicate()
var _default_bindings: Dictionary = {}
## Overridable for tests.
var settings_path: String = "user://settings.json"
var _capture: Dictionary = {}           # {action, slot, on_done}
var _reset_notice: Array[String] = []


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
	_default_bindings = _bindings.duplicate(true)
	set_context(&"gameplay")


# --- settings values and the settings file (rules 8, 15, 16) -------------------------------------

## Sets one setting (clamped), announces it. Callers write the file when Settings closes.
func set_value(setting: StringName, v: Variant) -> void:
	if not DEFAULTS.has(setting):
		return
	_values[setting] = _clamp_value(setting, v)
	if _events != null:
		_events.announce_setting_changed(setting)


func _clamp_value(setting: StringName, v: Variant) -> Variant:
	var d: Variant = DEFAULTS[setting]
	if d is bool:
		return bool(v)
	if RANGES.has(setting):
		var r: Array = RANGES[setting]
		if d is int:
			return clampi(int(v), int(r[0]), int(r[1]))
		return clampf(float(v), float(r[0]), float(r[1]))
	return v


## Loads the settings file: missing gives defaults; values clamped; bad bindings reset (rule 16).
func load_settings() -> void:
	if not FileAccess.file_exists(settings_path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(settings_path)) != OK or not (json.data is Dictionary):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(settings_path), ProjectSettings.globalize_path(settings_path + ".bad"))
		return
	var d: Dictionary = json.data
	var vals: Dictionary = d.get("values", {})
	for k: String in vals:
		if DEFAULTS.has(StringName(k)):
			_values[StringName(k)] = _clamp_value(StringName(k), vals[k])
	var binds: Dictionary = d.get("bindings", {})
	for k: String in binds:
		var a := StringName(k)
		if not _bindings.has(a) or FIXED_ACTIONS.has(a):
			continue
		var keys: Array[int] = []
		for kc: Variant in binds[k]:
			if int(kc) != KEY_NONE:
				keys.append(int(kc))
		_bindings[a]["keys"] = keys
	_check_bindings()
	for k: StringName in _values:
		if _events != null:
			_events.announce_setting_changed(k)


## Rule 16's check: an unbound action gets its default; two actions sharing a context and a key
## are both reset. Names go to the "Some controls were reset" notice.
func _check_bindings() -> void:
	for a: StringName in _bindings:
		if (_bindings[a]["keys"] as Array).is_empty() and not (_default_bindings[a]["keys"] as Array).is_empty():
			_bindings[a]["keys"] = (_default_bindings[a]["keys"] as Array).duplicate()
			_reset_notice.append(String(a))
	for a: StringName in _bindings:
		var other := conflict_for(a, -1)
		if other != &"":
			_bindings[a]["keys"] = (_default_bindings[a]["keys"] as Array).duplicate()
			_bindings[other]["keys"] = (_default_bindings[other]["keys"] as Array).duplicate()
			_reset_notice.append(String(a))


## The "Some controls were reset" text, once; empty when nothing was reset.
func take_reset_notice() -> String:
	if _reset_notice.is_empty():
		return ""
	var t := "Some controls were reset: " + ", ".join(PackedStringArray(_reset_notice))
	_reset_notice.clear()
	return t


## Writes the settings file, tmp then rename (ADR-0005 point 9).
func save_settings() -> bool:
	var binds := {}
	for a: StringName in _bindings:
		if not FIXED_ACTIONS.has(a):
			binds[String(a)] = _bindings[a]["keys"]
	var vals := {}
	for k: StringName in _values:
		vals[String(k)] = _values[k]
	var text := JSON.stringify({"version": SETTINGS_VERSION, "values": vals, "bindings": binds}, "  ", true)
	var tmp := settings_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	var g := ProjectSettings.globalize_path(settings_path)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(g)
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), g) == OK


# --- rebinding (rules 10-14), keyboard family ------------------------------------------------------

## Actions shown on the rebinding list, in table order.
func rebindable_actions() -> Array[StringName]:
	var out: Array[StringName] = []
	for a: StringName in _bindings:
		if not FIXED_ACTIONS.has(a):
			out.append(a)
	return out


## The key in [param slot] (0 primary, 1 secondary) of [param action], or KEY_NONE.
func binding(action: StringName, slot: int) -> int:
	var keys: Array = _bindings[action]["keys"]
	return int(keys[slot]) if slot < keys.size() else KEY_NONE


func binding_text(action: StringName, slot: int) -> String:
	var k := binding(action, slot)
	if slot == 0 and k == KEY_NONE and not (_bindings[action]["mouse"] as Array).is_empty():
		return "Mouse %d" % int(_bindings[action]["mouse"][0])
	return "—" if k == KEY_NONE else OS.get_keycode_string(k)


## Sets one slot. Returns the action that held [param keycode] in a shared context first, or &"".
func set_binding(action: StringName, slot: int, keycode: int) -> void:
	var keys: Array = (_bindings[action]["keys"] as Array).duplicate()
	while keys.size() <= slot:
		keys.append(KEY_NONE)
	keys[slot] = keycode
	var clean: Array[int] = []
	for k: Variant in keys:
		clean.append(int(k))
	_bindings[action]["keys"] = clean
	_raw_held.clear()
	_sources.clear()


func clear_binding(action: StringName, slot: int) -> void:
	set_binding(action, slot, KEY_NONE)


## Another action live in a context [param action] is live in that holds [param keycode]
## (keycode -1: any of [param action]'s own keys). &"" when none.
func conflict_for(action: StringName, keycode: int) -> StringName:
	var mine: Array = [keycode] if keycode >= 0 else (_bindings[action]["keys"] as Array)
	for other: StringName in _bindings:
		if other == action:
			continue
		if not _share_context(action, other):
			continue
		for k: Variant in mine:
			if int(k) != KEY_NONE and (_bindings[other]["keys"] as Array).has(int(k)) \
					and not ((_default_bindings[action]["keys"] as Array).has(int(k)) and (_default_bindings[other]["keys"] as Array).has(int(k))):
				return other
	return &""


func _share_context(a: StringName, b: StringName) -> bool:
	for ctx: StringName in LIVE:
		if (LIVE[ctx] as Array).has(a) and (LIVE[ctx] as Array).has(b):
			return true
	return false


## Actions with no binding at all (rule 13 blocks leaving the list while any).
func unbound_actions() -> Array[StringName]:
	var out: Array[StringName] = []
	for a: StringName in rebindable_actions():
		var any := false
		for k: Variant in _bindings[a]["keys"]:
			if int(k) != KEY_NONE:
				any = true
		if not any and (_bindings[a]["mouse"] as Array).is_empty():
			out.append(a)
	return out


func reset_bindings() -> void:
	_bindings = _default_bindings.duplicate(true)
	_raw_held.clear()
	_sources.clear()


func restore_default(action: StringName) -> void:
	_bindings[action] = (_default_bindings[action] as Dictionary).duplicate(true)


## Starts capture: the next key press goes to [param on_done](keycode), Escape cancels (KEY_NONE).
func begin_capture(on_done: Callable) -> void:
	_capture = {"on_done": on_done, "armed": false}
	set_context(&"rebind_capture")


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
		if not _capture.is_empty():
			if not ek.pressed:
				_capture["armed"] = true
				return
			if not _capture["armed"] and (ek.physical_keycode == KEY_ENTER or ek.physical_keycode == KEY_E or ek.physical_keycode == KEY_SPACE):
				return
			var refused := [KEY_META, KEY_PRINT]
			if refused.has(ek.physical_keycode):
				return
			var done: Callable = _capture["on_done"]
			_capture = {}
			done.call(KEY_NONE if ek.physical_keycode == KEY_ESCAPE else int(ek.physical_keycode))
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
	if stick.length() > float(_values[&"stick_deadzone"]) and _live(&"move_forward"):
		v = stick
	return v.limit_length(1.0)


## Look delta in degrees since the last call (mouse) plus the stick over [param delta].
func take_look(delta: float) -> Vector2:
	var out := _look * 0.12
	_look = Vector2.ZERO
	var dz := float(_values[&"stick_deadzone"])
	var stick := Vector2(_axes.get(int(_look_cfg.get("joy_axis_x", 2)), 0.0), _axes.get(int(_look_cfg.get("joy_axis_y", 3)), 0.0))
	if stick.length() > dz:
		out += stick * float(_look_cfg.get("stick_deg_per_s", 140.0)) * float(_values[&"stick_sensitivity"]) * delta
	if not (context == &"gameplay"):
		return Vector2.ZERO
	if bool(_values[&"invert_y"]):
		out.y = -out.y
	if stick.length() > dz and bool(_values[&"invert_stick_y"]):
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
