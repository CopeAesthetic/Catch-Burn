class_name BedFade
extends RefCounted
## Player Controller's own placeholder fade (rule 22; the GDD's `placeholder_fade_s`, 0.5 s to
## black and back) for lie_down and get_up. One fade per player. The placement it carries runs
## exactly once, on the frame the screen reaches black, so the view never moves while it can be seen.

var _total: float = 0.0
var _t: float = 0.0
var _apply: Callable
var _applied: bool = false
var _busy: bool = false


## Starts a fade of [param total] seconds that calls [param apply] at black (half way).
func start(total: float, apply: Callable) -> void:
	_total = maxf(total, 0.0001)
	_t = 0.0
	_apply = apply
	_applied = false
	_busy = true


## Advances the fade by [param dt] real seconds and returns the cover's alpha (0 clear, 1 black).
## Crossing half way runs the placement, once, on a fully black frame; reaching the end finishes it.
func step(dt: float) -> float:
	if not _busy:
		return 0.0
	_t += maxf(dt, 0.0)
	if not _applied and _t >= _total * 0.5:
		# The crossing frame is drawn fully black whatever its length: the overshoot is dropped,
		# so the placement is never seen.
		_t = _total * 0.5
		_applied = true
		if _apply.is_valid():
			_apply.call()
		return alpha()
	if _t >= _total:
		_busy = false
	return alpha()


## The cover's alpha now: up to 1 at half way, back to 0 at the end (a triangle).
func alpha() -> float:
	if not _busy:
		return 0.0
	var half := _total * 0.5
	if not _applied:
		return clampf(_t / half, 0.0, 1.0)
	return clampf(1.0 - (_t - half) / half, 0.0, 1.0)   # 1.0 on the placement frame (_t == half)


## True from start until the fade is back to clear.
func busy() -> bool:
	return _busy


## Stops the fade without placing (another placement, such as the overnight's wake, took over).
func cancel() -> void:
	_busy = false
	_apply = Callable()
