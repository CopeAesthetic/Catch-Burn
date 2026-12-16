class_name NeedleGauge
extends Control
## Draws the Reel-in Needle gauge: track, green and blue zones, the needle and the pull pips.

var fight: Dictionary = {}


func _draw() -> void:
	if fight.is_empty():
		return
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.05, 0.05, 0.08, 0.85))
	draw_rect(r, Color(0.9, 0.85, 0.7), false, 3.0)
	var inner := r.grow(-6)
	draw_rect(inner, Color("#7a2a2a"))
	var g: Vector2 = fight["green"]
	var b: Vector2 = fight["blue"]
	draw_rect(Rect2(inner.position.x + inner.size.x * g.x, inner.position.y, inner.size.x * (g.y - g.x), inner.size.y), Color("#3fbf4a"))
	draw_rect(Rect2(inner.position.x + inner.size.x * b.x, inner.position.y, inner.size.x * (b.y - b.x), inner.size.y), Color("#3a8aff"))
	var x := inner.position.x + inner.size.x * float(fight["pos"])
	var paused := float(fight["pause"]) > 0.0
	draw_line(Vector2(x, r.position.y - 8), Vector2(x, r.end.y + 8), Color.WHITE if not paused else Color("#ffe27a"), 4.0)
	var needed := int(fight["needed"])
	var pulls := int(fight["pulls"])
	var pip_w := minf(22.0, (size.x - 10.0) / maxf(1.0, needed))
	for i in needed:
		var pr := Rect2(Vector2(i * pip_w + 2, size.y + 12), Vector2(pip_w - 4, 10))
		draw_rect(pr, Color("#ffe27a") if i < pulls else Color(1, 1, 1, 0.25))
