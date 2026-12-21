class_name RetroGrid
extends RefCounted
## The internal grid for a window size (Retro Rendering Formula 1): 270 lines high,
## an even width 360-646, and the window rectangle the world fills.

var w_int: int = 480
var h_int: int = 270
var used_rect: Rect2i
var scale: float = 1.0
var scale_x: float = 1.0


static func compute(window_size: Vector2i) -> RetroGrid:
	var g := RetroGrid.new()
	var ws := Vector2i(maxi(window_size.x, 1), maxi(window_size.y, 1))
	g.scale = float(ws.y) / float(g.h_int)
	var w := int(floor(float(ws.x) / g.scale))
	w -= w % 2
	g.w_int = clampi(w, 360, 646)
	var used_w := mini(ws.x, int(round(g.w_int * g.scale)))
	g.used_rect = Rect2i((ws.x - used_w) / 2, 0, used_w, ws.y)
	g.scale_x = float(used_w) / float(g.w_int)
	return g
