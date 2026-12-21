class_name SettingsScreen
extends Node
## The Settings screen (settings-input.md rules 8-19): four tabs (Audio, Graphics, Controls,
## Accessibility), each change applied at once, the display countdown, the keyboard rebinding
## list with conflicts and Clear, and the settings file written on close. Also applies the
## settings that belong to rendering, the camera and the window (the rest are read by their
## owners through [method SettingsInput.value] and [signal EventHub.setting_changed]).

signal closed

const DISPLAY_MODES := ["Windowed", "Borderless fullscreen", "Fullscreen"]
const FRAME_CAPS := {30: "30", 60: "60", 0: "Unlimited"}
const SUB_SIZES := ["Small", "Medium", "Large"]
const ACTION_NAMES := {
	&"move_forward": "Move: Up", &"move_back": "Move: Down", &"move_left": "Move: Left", &"move_right": "Move: Right",
	&"interact": "Use (E)", &"fish": "Cast / hook / needle", &"smoke": "Smoke", &"eat": "Eat",
	&"strain_next": "Next strain", &"phone": "Flip phone", &"drink": "Drink",
}

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _frame: RetroFrame
var _player: PlayerController
var _layer: CanvasLayer
var _menu: MenuScreen
var _page: StringName = &"tabs"
var _context_before: StringName = &"gameplay"
var _open: bool = false
var _countdown: float = -1.0
var _confirmed_mode: int = 1
var _paused: bool = false


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, player: PlayerController) -> void:
	_session = session
	_events = events
	_input = input
	_frame = frame
	_player = player
	_events.setting_changed.connect(_apply)


func _ready() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = UILayers.PAUSE + 5
	add_child(_layer)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.55)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.add_child(bg)
	_menu = MenuScreen.new()
	_layer.add_child(_menu)
	_menu.build(_input, 1.0)
	_menu.closed.connect(_back)
	_layer.visible = false
	_confirmed_mode = int(_input.value(&"display_mode"))
	var had_file := FileAccess.file_exists(_input.settings_path)
	for k: StringName in SettingsInput.DEFAULTS:
		if k == &"display_mode" and not had_file:
			continue    # first run keeps the launch window until the player picks a mode
		_apply(k)


func is_open() -> bool:
	return _open


## Opens on the tab bar with Audio first (rule 19). Pauses only in solo (rule 17).
func open() -> void:
	_open = true
	_context_before = _input.context
	_input.set_context(&"settings")
	_layer.visible = true
	_paused = _session.is_solo() and _context_before != &"main_menu"
	if _paused:
		_session.stop_time(&"settings")
	var r := get_viewport().get_visible_rect()
	_menu.area = r
	_show_tabs()


func close() -> void:
	if _countdown >= 0.0:
		_revert_display()
	_input.save_settings()
	_open = false
	_layer.visible = false
	if _paused:
		_session.resume_time(&"settings")
		_paused = false
	_input.set_context(_context_before)
	closed.emit()


## A forced exit (rule 20): cancel capture and countdown, restore unbound defaults, write, close.
func force_close() -> void:
	if not _open:
		return
	for a in _input.unbound_actions():
		_input.restore_default(a)
	close()


func _back() -> void:
	match _page:
		&"tabs":
			close()
		&"rebind":
			var unbound := _input.unbound_actions()
			if not unbound.is_empty():
				var a: StringName = unbound[0]
				_menu.set_index(0)
				_menu.show_menu("%s has no key" % _name(a), "Every action needs a key before you leave.",
					[{"label": "Restore its default", "action": func() -> void:
						_input.restore_default(a)
						_show_rebind()},
					{"label": "Back to the list", "action": _show_rebind}])
				_page = &"rebind_blocked"
				return
			_show_tab(&"controls")
		&"rebind_slot", &"rebind_blocked", &"conflict":
			_show_rebind()
		&"display_confirm":
			_revert_display()
		_:
			_show_tabs()


func _show_tabs() -> void:
	_page = &"tabs"
	_menu.set_index(0)
	_menu.show_menu("Settings", "", [
		{"label": "Audio", "action": _show_tab.bind(&"audio")},
		{"label": "Graphics", "action": _show_tab.bind(&"graphics")},
		{"label": "Controls", "action": _show_tab.bind(&"controls")},
		{"label": "Accessibility", "action": _show_tab.bind(&"accessibility")},
		{"label": "Done", "action": close},
	])


# --- rows ---------------------------------------------------------------------------------------

func _pct_row(label: String, key: StringName) -> Dictionary:
	return {"label": "%s: %d" % [label, int(_input.value(key))],
		"left": _nudge.bind(key, -5), "right": _nudge.bind(key, 5), "action": _nudge.bind(key, 5)}


func _float_row(label: String, key: StringName, step: float, fmt: String = "%.2f") -> Dictionary:
	return {"label": ("%s: " + fmt) % [label, float(_input.value(key))],
		"left": _nudge.bind(key, -step), "right": _nudge.bind(key, step), "action": _nudge.bind(key, step)}


func _bool_row(label: String, key: StringName) -> Dictionary:
	return {"label": "%s: %s" % [label, "On" if bool(_input.value(key)) else "Off"],
		"left": _toggle.bind(key), "right": _toggle.bind(key), "action": _toggle.bind(key)}


func _choice_row(label: String, key: StringName, names: Array, step_fn: Callable) -> Dictionary:
	var v := int(_input.value(key))
	var text: String = names[v] if v >= 0 and v < names.size() else str(v)
	return {"label": "%s: %s" % [label, text], "left": step_fn.bind(-1), "right": step_fn.bind(1), "action": step_fn.bind(1)}


func _tab_rows(tab: StringName) -> Array:
	match tab:
		&"audio":
			return [_pct_row("Master", &"vol_master"), _pct_row("Ambient", &"vol_ambient"), _pct_row("Music", &"vol_music"),
				_pct_row("Sound effects", &"vol_sfx"), _pct_row("Voice (banner lines)", &"vol_voice"),
				_pct_row("Phone & UI", &"vol_ui"), _bool_row("Mute when the window loses focus", &"mute_unfocused")]
		&"graphics":
			var cap := int(_input.value(&"frame_cap"))
			return [_choice_row("Display mode", &"display_mode", DISPLAY_MODES, _step_display),
				_bool_row("VSync", &"vsync"),
				{"label": "Frame cap: %s" % FRAME_CAPS.get(cap, str(cap)), "left": _step_cap.bind(-1), "right": _step_cap.bind(1), "action": _step_cap.bind(1)},
				_float_row("Field of view", &"fov", 5.0, "%.0f°"), _float_row("Brightness", &"brightness", 0.05),
				_bool_row("Vertex wobble", &"vertex_wobble"), _bool_row("CRT filter", &"crt")]
		&"controls":
			return [_float_row("Mouse sensitivity", &"mouse_sensitivity", 0.1), _bool_row("Invert mouse Y", &"invert_y"),
				_float_row("Stick look sensitivity", &"stick_sensitivity", 0.1), _bool_row("Invert stick Y", &"invert_stick_y"),
				_float_row("Stick deadzone", &"stick_deadzone", 0.05), _bool_row("Swap sticks", &"swap_sticks"),
				_bool_row("Vibration", &"vibration"), {"label": "Rebind controls", "action": _show_rebind}]
		&"accessibility":
			return [
				{"label": "Cast charge: %s" % ("Toggle" if bool(_input.value(&"cast_toggle")) else "Hold"), "left": _toggle.bind(&"cast_toggle"), "right": _toggle.bind(&"cast_toggle"), "action": _toggle.bind(&"cast_toggle")},
				{"label": "Tangle: %s" % ("Hold" if bool(_input.value(&"tangle_hold")) else "Mash"), "left": _toggle.bind(&"tangle_hold"), "right": _toggle.bind(&"tangle_hold"), "action": _toggle.bind(&"tangle_hold")},
				_bool_row("Subtitles", &"subtitles"),
				_choice_row("Subtitle size", &"subtitle_size", SUB_SIZES, _step_int.bind(&"subtitle_size")),
				{"label": "UI scale: %d%%" % int(round(float(_input.value(&"ui_scale")) * 100.0)), "left": _nudge.bind(&"ui_scale", -0.05), "right": _nudge.bind(&"ui_scale", 0.05), "action": _nudge.bind(&"ui_scale", 0.05)},
				{"label": "Camera bob: %d%%" % int(_input.value(&"camera_bob")), "left": _nudge.bind(&"camera_bob", -10), "right": _nudge.bind(&"camera_bob", 10), "action": _nudge.bind(&"camera_bob", 10)}]
	return []


var _tab: StringName = &"audio"


func _show_tab(tab: StringName) -> void:
	var was := _page
	_page = tab
	_tab = tab
	var rows := _tab_rows(tab)
	rows.append({"label": "Back", "action": _show_tabs})
	if was != tab:
		_menu.set_index(0)
	_menu.show_menu(String(tab).capitalize(), "Left / right change a value. Esc goes back.", rows)


func _refresh() -> void:
	if _page == _tab:
		var rows := _tab_rows(_tab)
		rows.append({"label": "Back", "action": _show_tabs})
		_menu.refresh_labels(rows)


func _nudge(key: StringName, step: float) -> void:
	var v: Variant = _input.value(key)
	if v is int:
		_input.set_value(key, int(v) + int(step))
	else:
		_input.set_value(key, snappedf(float(v) + step, 0.01))
	_refresh()


func _toggle(key: StringName) -> void:
	_input.set_value(key, not bool(_input.value(key)))
	_refresh()


func _step_int(dir: int, key: StringName) -> void:
	_input.set_value(key, int(_input.value(key)) + dir)
	_refresh()


func _step_cap(dir: int) -> void:
	var order := [30, 60, 0]
	var i := order.find(int(_input.value(&"frame_cap")))
	_input.set_value(&"frame_cap", order[(i + dir + order.size()) % order.size()])
	_refresh()


func _step_display(dir: int) -> void:
	var v := (int(_input.value(&"display_mode")) + dir + 3) % 3
	_input.set_value(&"display_mode", v)
	_countdown = 10.0
	_page = &"display_confirm"
	_menu.set_index(1)
	_show_countdown()


func _show_countdown() -> void:
	_menu.show_menu("Keep these settings?", "Reverting in %d…" % ceili(_countdown), [
		{"label": "Keep", "action": func() -> void:
			_countdown = -1.0
			_confirmed_mode = int(_input.value(&"display_mode"))
			_show_tab(&"graphics")},
		{"label": "Revert", "action": _revert_display},
	])


func _revert_display() -> void:
	_countdown = -1.0
	_input.set_value(&"display_mode", _confirmed_mode)
	if _open:
		_show_tab(&"graphics")


# --- rebinding ------------------------------------------------------------------------------------

func _name(a: StringName) -> String:
	return ACTION_NAMES.get(a, String(a).capitalize())


func _show_rebind() -> void:
	var was := _page
	_page = &"rebind"
	var rows: Array = []
	for a in _input.rebindable_actions():
		rows.append({"label": "%s:  %s  /  %s" % [_name(a), _input.binding_text(a, 0), _input.binding_text(a, 1)],
			"action": _show_slot.bind(a)})
	rows.append({"label": "Reset to defaults", "action": func() -> void:
		_page = &"rebind_slot"
		_menu.set_index(1)
		_menu.show_menu("Reset every key to its default?", "", [
			{"label": "Reset", "action": func() -> void:
				_input.reset_bindings()
				_show_rebind()},
			{"label": "Cancel", "action": _show_rebind}])})
	rows.append({"label": "Back", "action": _back})
	if was != &"rebind" and was != &"rebind_slot" and was != &"conflict":
		_menu.set_index(0)
	_menu.show_menu("Rebind controls (keyboard)", "Esc / Menu keeps its key so you can always get back.", rows)


func _show_slot(a: StringName) -> void:
	_page = &"rebind_slot"
	_menu.set_index(0)
	_menu.show_menu(_name(a), "", [
		{"label": "Primary: %s" % _input.binding_text(a, 0), "action": _capture.bind(a, 0)},
		{"label": "Secondary: %s" % _input.binding_text(a, 1), "action": _capture.bind(a, 1)},
		{"label": "Clear primary", "action": func() -> void:
			_input.clear_binding(a, 0)
			_show_slot(a)},
		{"label": "Clear secondary", "action": func() -> void:
			_input.clear_binding(a, 1)
			_show_slot(a)},
		{"label": "Back", "action": _show_rebind},
	])


func _capture(a: StringName, slot: int) -> void:
	_menu.show_menu(_name(a), "Press a key, or Esc to cancel", [])
	_input.begin_capture(func(keycode: int) -> void:
		_input.set_context(&"settings")
		if keycode == KEY_NONE:
			_show_slot(a)
			return
		var other := _input.conflict_for(a, keycode)
		if other == &"":
			_input.set_binding(a, slot, keycode)
			_show_slot(a)
			return
		_page = &"conflict"
		_menu.set_index(1)
		_menu.show_menu("Also used by %s" % _name(other), "", [
			{"label": "Swap", "action": func() -> void:
				var mine := _input.binding(a, slot)
				var theirs_slot := 0 if _input.binding(other, 0) == keycode else 1
				_input.set_binding(other, theirs_slot, mine)
				_input.set_binding(a, slot, keycode)
				_show_slot(a)},
			{"label": "Cancel", "action": _show_slot.bind(a)}]))


# --- the per-frame poll and applying settings ---------------------------------------------------------

func tick(delta: float) -> void:
	if not _open:
		return
	if _countdown >= 0.0:
		_countdown -= delta
		if _countdown <= 0.0:
			_revert_display()
		elif _page == &"display_confirm":
			_menu.refresh_labels(_menu.get_options())
			_menu._body.text = "Reverting in %d…" % ceili(_countdown)
	if _input.context == &"settings":
		_menu.poll()


func _apply(key: StringName) -> void:
	var v: Variant = _input.value(key)
	match key:
		&"brightness":
			if _frame != null:
				_frame.set_brightness(float(v))
		&"vertex_wobble":
			if _frame != null:
				_frame.set_vertex_wobble(bool(v))
		&"crt":
			if _frame != null:
				_frame.set_crt(bool(v))
		&"fov":
			if _player != null:
				_player.set_fov(float(v))
		&"camera_bob":
			if _player != null:
				_player.set_camera_bob(float(v) / 100.0)
		&"vsync":
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(v) else DisplayServer.VSYNC_DISABLED)
		&"frame_cap":
			Engine.max_fps = int(v)
		&"display_mode":
			if DisplayServer.get_name() == "headless" or OS.has_feature("editor_hint"):
				return
			match int(v):
				0:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				1:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
				2:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
