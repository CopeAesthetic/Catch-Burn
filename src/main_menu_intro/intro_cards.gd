class_name IntroCards
extends Control
## The intro's still cards (main-menu-intro.md rules 10-12): one picture and one caption each,
## held for Formula 1's card time, a dip to black between cards, skippable by holding interact.
## Pictures are drawn in code (placeholder art, keyed by the card's "picture").

const SKIP_HOLD_S := 0.6

var _cards: Array = []
var _k: Dictionary
var _input: SettingsInput
var _on_done: Callable
var _i: int = 0
var _t: float = 0.0
var _hold: float = 0.0
var _caption: Label
var _skip: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption = Label.new()
	_caption.add_theme_font_size_override("font_size", 30)
	_caption.add_theme_color_override("font_color", Color(1, 0.96, 0.88))
	_caption.add_theme_constant_override("outline_size", 8)
	_caption.add_theme_color_override("font_outline_color", Color.BLACK)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_caption)
	_skip = Label.new()
	_skip.add_theme_font_size_override("font_size", 18)
	_skip.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	add_child(_skip)


## Plays [param cards]; calls [param on_done] after the last card (or a skip).
func play(cards: Array, knobs: Dictionary, input: SettingsInput, on_done: Callable) -> void:
	_cards = cards
	_k = knobs
	_input = input
	_on_done = on_done
	_i = 0
	_t = 0.0
	_hold = 0.0
	visible = true
	if _cards.is_empty():
		_finish()
		return
	_show_card()


func _show_card() -> void:
	_caption.text = String(_cards[_i]["caption"])
	queue_redraw()


func _card_s() -> float:
	return MainMenu.card_seconds(int(_cards[_i]["words"]), _k)


func tick(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _input != null and _input.held(&"interact"):
		_hold += delta
		if _hold >= SKIP_HOLD_S:
			_finish()
			return
	else:
		_hold = 0.0
	var cut := float(_k.get("card_cut_s", 0.25))
	if _t >= _card_s() + (cut if _i < _cards.size() - 1 else 0.0):
		_i += 1
		_t = 0.0
		if _i >= _cards.size():
			_finish()
			return
		_show_card()
	var r := get_viewport_rect().size
	_caption.position = Vector2(r.x * 0.1, r.y * 0.74)
	_caption.size = Vector2(r.x * 0.8, r.y * 0.2)
	_skip.position = Vector2(r.x - 260, r.y - 40)
	_skip.text = "Hold E to skip %s" % ("●".repeat(int(_hold / SKIP_HOLD_S * 5.0)) + "○".repeat(5 - int(_hold / SKIP_HOLD_S * 5.0)))
	# The dip to black at the end of a card.
	var in_cut := _t > _card_s()
	modulate.a = 0.0 if in_cut else clampf(_t / 0.3, 0.0, 1.0)
	queue_redraw()


func _finish() -> void:
	visible = false
	var c := _on_done
	_on_done = Callable()
	if c.is_valid():
		c.call()


func _draw() -> void:
	var r := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, r), Color.BLACK)
	if _cards.is_empty() or _i >= _cards.size():
		return
	var pic := Rect2(r.x * 0.2, r.y * 0.08, r.x * 0.6, r.y * 0.6)
	var key := String(_cards[_i]["picture"])
	var sky := Color("#2a3550")
	var water := Color("#1d3a4a")
	match key:
		"shack", "pond", "log", "box":
			sky = Color("#c8784a")
		"shade":
			sky = Color("#7aa6c8")
		"smoke":
			sky = Color("#8a5aa8")
	draw_rect(pic, sky)
	draw_rect(Rect2(pic.position + Vector2(0, pic.size.y * 0.55), Vector2(pic.size.x, pic.size.y * 0.45)), water)
	# Spruce silhouettes along the far shore.
	for j in 12:
		var x := pic.position.x + pic.size.x * (j + 0.5) / 12.0
		var base := pic.position.y + pic.size.y * 0.55
		var h := pic.size.y * (0.18 + 0.08 * float((j * 7) % 3))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 18, base), Vector2(x + 18, base), Vector2(x, base - h)]), Color("#16241c"))
	var c := pic.get_center()
	match key:
		"shack":
			draw_rect(Rect2(c + Vector2(-80, -10), Vector2(160, 90)), Color("#4a3424"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-95, -10), c + Vector2(95, -10), c + Vector2(0, -70)]), Color("#2a1c14"))
			draw_rect(Rect2(c + Vector2(-20, 30), Vector2(40, 50)), Color("#e8c25a"))
		"pond":
			draw_rect(Rect2(c + Vector2(-20, 40), Vector2(40, 8)), Color("#d8a23a"))
			draw_line(c + Vector2(-60, 44), c + Vector2(60, 44), Color("#a8c8d8"), 2)
		"log":
			draw_rect(Rect2(c + Vector2(-90, -60), Vector2(180, 130)), Color("#e8dcc0"))
			for l in 6:
				draw_line(c + Vector2(-75, -40 + l * 20), c + Vector2(75, -40 + l * 20), Color("#8a7a5a"), 2)
		"cast":
			draw_line(c + Vector2(-120, 80), c + Vector2(40, -60), Color("#2a2a2a"), 4)
			draw_line(c + Vector2(40, -60), c + Vector2(120, 60), Color(1, 1, 1, 0.6), 1)
			draw_rect(Rect2(c + Vector2(-150, 100), Vector2(300, 22)), Color("#ff4a3a"))
			draw_rect(Rect2(c + Vector2(40, 100), Vector2(50, 22)), Color("#4ad84a"))
		"shade":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-160, 10), c + Vector2(40, 10), c + Vector2(-20, 110), c + Vector2(-200, 110)]), Color(0, 0, 0, 0.35))
			draw_circle(c + Vector2(150, -90), 30, Color("#ffe27a"))
		"smoke":
			for s in 5:
				draw_circle(c + Vector2(-40 + s * 20, -s * 25), 20 + s * 6, Color(0.9, 0.9, 1.0, 0.25))
		"box":
			draw_rect(Rect2(c + Vector2(-50, -20), Vector2(100, 80)), Color("#2f4f7a"))
			draw_rect(Rect2(c + Vector2(-30, -10), Vector2(60, 8)), Color("#111111"))
			draw_circle(c + Vector2(130, -80), 26, Color("#f0f0e0"))
