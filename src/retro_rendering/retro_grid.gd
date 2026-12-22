class_name RetroGrid
extends RefCounted
## The internal grid for a window size (Retro Rendering Formula 1): 270 lines high, an even width
## 360-646, and the window rectangle the world fills. Width is computed in integers, rounding half
## up, so the same window always gives the same grid. Narrower than 4:3 gets bars top and bottom;
## wider than 21:9 (43:18) gets bars left and right; between them the whole window is used.

const H_INT := 270
const W_MIN := 360   # 4:3
const W_MAX := 646   # 21:9 (43:18)

var w_int: int = 480
var h_int: int = H_INT
var used_rect: Rect2i
var scale: float = 1.0
var scale_x: float = 1.0


static func compute(window_size: Vector2i) -> RetroGrid:
	var g := RetroGrid.new()
	var w := maxi(window_size.x, 1)
	var h := maxi(window_size.y, 1)
	if W_MIN * h > H_INT * w:
		# Narrower than 4:3: full width, rows limited to keep 4:3, centred vertically.
		g.w_int = W_MIN
		var used_h := mini(h, int(round(float(w) * H_INT / W_MIN)))
		g.used_rect = Rect2i(0, (h - used_h) / 2, w, used_h)
	elif W_MAX * h < H_INT * w:
		# Wider than 21:9: full height, columns limited to 646 x scale, centred horizontally.
		g.w_int = W_MAX
		var used_w := mini(w, int(round(float(W_MAX) * h / H_INT)))
		g.used_rect = Rect2i((w - used_w) / 2, 0, used_w, h)
	else:
		# W_int = 2 x round(270 w / 2h), half up, in integers: 2 x floor((270 w + h) / 2h).
		g.w_int = clampi(2 * ((H_INT * w + h) / (2 * h)), W_MIN, W_MAX)
		g.used_rect = Rect2i(0, 0, w, h)
	g.scale = float(g.used_rect.size.y) / float(H_INT)
	g.scale_x = float(g.used_rect.size.x) / float(g.w_int)
	return g
