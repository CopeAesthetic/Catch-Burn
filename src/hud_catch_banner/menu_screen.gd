class_name MenuScreen
extends PanelContainer
## A simple chunky list menu: title, body text, options. Keyboard/gamepad move a highlight through
## Settings & Input's menu actions; the mouse hovers and clicks. Options: {label, action: Callable, enabled}.

signal closed

## Set by Audio: plays a UI cue by id ("ui_move", "ui_accept", "ui_back"). Empty in tests.
static var sound_hook: Callable

var _title: Label
var _body: Label
var _list: VBoxContainer
var _buttons: Array[Button] = []
var _options: Array = []
var _index: int = 0
var _input: SettingsInput
## The rectangle the menu centres itself in (the frame's used rect). Set by the owner on resize.
var area: Rect2 = Rect2(0, 0, 1280, 720)
## Most option rows shown at once; longer lists scroll with the highlight.
var max_rows: int = 11
## Where the panel sits in `area`: &"center" or &"bottom_right" (the phone, clear of the screen centre).
var anchor: StringName = &"center"
var _sb: StyleBoxFlat
var _text_col: Color = Color.WHITE
var _focus_col: Color = Color("#fff1b8")
## Rows drawn without a button plate (the phone's LCD).
var flat_rows: bool = false
var _first: int = 0
var _more: Label


func build(input: SettingsInput, scale_f: float, body_width: float = 560.0) -> void:
	_input = input
	var sb := StyleBoxFlat.new()
	_sb = sb
	sb.bg_color = Color(0.06, 0.07, 0.1, 0.94)
	sb.border_color = Color("#14110c")
	sb.set_border_width_all(4)
	sb.set_content_margin_all(18 * scale_f)
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(10 * scale_f))
	add_child(v)
	_title = _label(int(30 * scale_f), Color("#f2e3c2"))
	v.add_child(_title)
	_body = _label(int(18 * scale_f), Color(0.9, 0.9, 0.85))
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size.x = body_width * scale_f
	v.add_child(_body)
	_list = VBoxContainer.new()
	v.add_child(_list)
	_more = _label(int(14 * scale_f), Color(0.75, 0.75, 0.7))
	_more.visible = false
	v.add_child(_more)
	visible = false


func _label(sz: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	return l


func show_menu(title: String, body: String, options: Array) -> void:
	_title.text = title
	_body.text = body
	_body.visible = not body.is_empty()
	_options = options
	for b in _buttons:
		_list.remove_child(b)
		b.queue_free()
	_buttons.clear()
	for i in options.size():
		var o: Dictionary = options[i]
		var b := Button.new()
		b.flat = flat_rows
		b.text = String(o["label"])
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", _title.get_theme_font_size("font_size") * 2 / 3)
		b.disabled = not bool(o.get("enabled", true))
		b.mouse_entered.connect(_hover.bind(i))
		if o.has("alt"):
			b.gui_input.connect(_on_button_gui.bind(i))
		b.pressed.connect(_activate.bind(i))
		_list.add_child(b)
		_buttons.append(b)
	_index = clampi(_index, 0, maxi(0, options.size() - 1))
	_highlight()
	visible = true
	_recenter()
	_recenter.call_deferred()


## Shrinks to content and centres in `area`, never above its top edge.
func _recenter() -> void:
	size = Vector2.ZERO
	reset_size()
	var f := clampf(get_viewport_rect().size.y / 720.0, 0.75, 3.0) if is_inside_tree() else 1.0
	scale = Vector2(f, f)
	var s := size * f
	if anchor == &"bottom_right":
		var m := 16.0 * f
		position = Vector2(area.end.x - s.x - m, maxf(area.position.y, area.end.y - s.y - m))
		return
	position = area.position + Vector2((area.size.x - s.x) * 0.5, maxf(0.0, (area.size.y - s.y) * 0.5))


## Recolours the plate: background, outline, title, text and the focused row.
func set_style(bg: Color, border: Color, title: Color, text: Color, focus: Color, corner: int = 0) -> void:
	_sb.bg_color = bg
	_sb.border_color = border
	_sb.set_corner_radius_all(corner)
	_title.add_theme_color_override("font_color", title)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0))
	_body.add_theme_color_override("font_color", text)
	_body.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0))
	_more.add_theme_color_override("font_color", text)
	_more.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0))
	_text_col = text
	_focus_col = focus


func _on_button_gui(event: InputEvent, i: int) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
		(_options[i]["alt"] as Callable).call()


func _hover(i: int) -> void:
	_index = i
	_highlight()


func _highlight() -> void:
	var n := _buttons.size()
	var old_first := _first
	var was_more := _more.visible
	if n <= max_rows:
		_first = 0
	else:
		_first = clampi(_first, 0, n - max_rows)
		if _index < _first:
			_first = _index
		elif _index >= _first + max_rows:
			_first = _index - max_rows + 1
	for i in n:
		_buttons[i].visible = i >= _first and i < _first + max_rows
	_more.visible = n > max_rows
	if _more.visible:
		_more.text = "%s %d-%d of %d %s" % ["▲" if _first > 0 else " ", _first + 1, mini(n, _first + max_rows), n, "▼" if _first + max_rows < n else " "]
	if visible and (old_first != _first or was_more != _more.visible):
		_recenter()
	for i in _buttons.size():
		_buttons[i].modulate = _focus_col if i == _index else _text_col
		var alt := ""
		if i == _index and _options[i].has("alt_label"):
			alt = "      [%s >]" % String(_options[i]["alt_label"])
		_buttons[i].text = ("> " if i == _index else "  ") + String(_options[i]["label"]) + alt


func _activate(i: int) -> void:
	if i < 0 or i >= _options.size() or not bool(_options[i].get("enabled", true)):
		return
	(_options[i]["action"] as Callable).call()


## Called each frame by the owner while visible.
func poll() -> void:
	if not visible or _options.is_empty():
		return
	if _input.pressed(&"menu_down"):
		_index = (_index + 1) % _options.size()
		_highlight()
		_sound("ui_move")
	elif _input.pressed(&"menu_up"):
		_index = (_index - 1 + _options.size()) % _options.size()
		_highlight()
		_sound("ui_move")
	elif _input.pressed(&"menu_accept"):
		_sound("ui_accept")
		_activate(_index)
	elif _input.pressed(&"menu_right") and _options[_index].has("alt"):
		(_options[_index]["alt"] as Callable).call()
	elif _input.pressed(&"menu_left") and _options[_index].has("left"):
		(_options[_index]["left"] as Callable).call()
	elif _input.pressed(&"menu_right") and _options[_index].has("right"):
		(_options[_index]["right"] as Callable).call()
	elif _input.pressed(&"menu_back"):
		_sound("ui_back")
		closed.emit()


func _sound(id: String) -> void:
	if sound_hook.is_valid():
		sound_hook.call(id)


func reset_index() -> void:
	_index = 0


## Puts the highlight on option [param i] (clamped when the menu is next shown).
func set_index(i: int) -> void:
	_index = maxi(0, i)
	if not _buttons.is_empty():
		_index = clampi(_index, 0, _buttons.size() - 1)
		_highlight()


## The highlighted option's index.
func get_index_selected() -> int:
	return _index


## Rewrites option labels in place (sliders) without rebuilding the buttons.
func refresh_labels(options: Array) -> void:
	_options = options
	_highlight()


## Current title text (for re-showing after a resize).
func get_title() -> String:
	return _title.text


## Current body text.
func get_body() -> String:
	return _body.text


## Current options array.
func get_options() -> Array:
	return _options
