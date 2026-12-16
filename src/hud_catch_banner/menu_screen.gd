class_name MenuScreen
extends PanelContainer
## A simple chunky list menu: title, body text, options. Keyboard/gamepad move a highlight through
## Settings & Input's menu actions; the mouse hovers and clicks. Options: {label, action: Callable, enabled}.

signal closed

var _title: Label
var _body: Label
var _list: VBoxContainer
var _buttons: Array[Button] = []
var _options: Array = []
var _index: int = 0
var _input: SettingsInput
## The rectangle the menu centres itself in (the frame's used rect). Set by the owner on resize.
var area: Rect2 = Rect2(0, 0, 1280, 720)


func build(input: SettingsInput, scale_f: float) -> void:
	_input = input
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.1, 0.94)
	sb.border_color = Color("#e8c25a")
	sb.set_border_width_all(4)
	sb.set_content_margin_all(18 * scale_f)
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(10 * scale_f))
	add_child(v)
	_title = _label(int(30 * scale_f), Color("#ffe27a"))
	v.add_child(_title)
	_body = _label(int(18 * scale_f), Color(0.9, 0.9, 0.85))
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size.x = 560 * scale_f
	v.add_child(_body)
	_list = VBoxContainer.new()
	v.add_child(_list)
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
		b.text = String(o["label"])
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", _title.get_theme_font_size("font_size") * 2 / 3)
		b.disabled = not bool(o.get("enabled", true))
		b.mouse_entered.connect(_hover.bind(i))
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
	position = area.position + Vector2((area.size.x - size.x) * 0.5, maxf(0.0, (area.size.y - size.y) * 0.5))


func _hover(i: int) -> void:
	_index = i
	_highlight()


func _highlight() -> void:
	for i in _buttons.size():
		_buttons[i].modulate = Color("#ffe27a") if i == _index else Color.WHITE
		_buttons[i].text = ("> " if i == _index else "  ") + String(_options[i]["label"])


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
	elif _input.pressed(&"menu_up"):
		_index = (_index - 1 + _options.size()) % _options.size()
		_highlight()
	elif _input.pressed(&"menu_accept"):
		_activate(_index)
	elif _input.pressed(&"menu_back"):
		closed.emit()


func reset_index() -> void:
	_index = 0


## Current title text (for re-showing after a resize).
func get_title() -> String:
	return _title.text


## Current body text.
func get_body() -> String:
	return _body.text


## Current options array.
func get_options() -> Array:
	return _options
