class_name ShadeSweetSpots
extends Node
## Shade Sweet Spots (Core). The sun's direction from the clock (Retro Rendering Formula 2),
## one tapered wedge per caster (Formula 1) and the inclusive shade test (Formula 2).
## Pure maths; drawing is RetroFrame's (ADR-0001 D5). Night has no shade (rule 5).

## Load-check limits on a caster (Formula 1, Output Range). Not tuning knobs: the GDD fixes them.
const MAX_CASTER_H_M := 40.0
const MAX_CASTER_CW_M := 15.0

## Load-check problems found when the current pond's casters were read (newest last).
var warnings: Array[String] = []

var _events: EventHub
var _frame: RetroFrame
var _day: DayNightSleep
var _flow: SceneFlow
var _k: Dictionary
var _area: AreaRoot
var _quads := PackedVector2Array()
## The casters that passed the load check: [{c: Vector2, h: float, cw: float}].
var _casters: Array[Dictionary] = []
## The wedges in force this frame: [{c, d, n, L, cw}] (empty at night).
var _wedges: Array[Dictionary] = []


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("sun_elev_min_deg", 5, 20).knob("sun_elev_max_deg", 30, 80) \
		.knob("max_casters", 32, 512).knob("shadow_max_m", 10, 60).knob("tip_ratio", 0, 1) \
		.knob("min_caster_m", 0.25, 1).knob("edge_epsilon_m", 0.00001, 0.001)


func setup(events: EventHub, frame: RetroFrame, day: DayNightSleep, flow: SceneFlow, knobs: Dictionary) -> void:
	_events = events
	_frame = frame
	_day = day
	_flow = flow
	_k = knobs
	events.area_ready.connect(_on_area_ready)


func _on_area_ready(_area_id: StringName) -> void:
	set_area(_flow.current_area())


## Reads [param area]'s casters through the load check. A refused caster casts nothing.
func set_area(area: AreaRoot) -> void:
	_area = area
	_casters.clear()
	warnings.clear()
	if area == null:
		return
	var budget := int(_k["max_casters"])
	if area.casters.size() > budget:
		_warn("Pond %s has %d shade casters; max_casters is %d. The rest cast nothing." % [area.pond_id, area.casters.size(), budget])
	for c: ShadeCaster in area.casters:
		if _casters.size() >= budget:
			break
		if not c.casts_shade:
			continue
		var cw := c.crown_width()
		var problem := caster_problem(String(c.name), c.height_m, cw, float(_k["min_caster_m"]))
		if problem != "":
			_warn(problem)
			continue
		_casters.append({"c": Vector2(c.global_position.x, c.global_position.z), "h": c.height_m, "cw": cw})


## The load check on one caster (Formula 1): "" when it may cast, else a message naming it.
static func caster_problem(caster: String, h: float, cw: float, min_caster_m: float) -> String:
	if h < min_caster_m or h > MAX_CASTER_H_M:
		return "Shade caster %s: height %.2f m is outside %.2f-%.0f m." % [caster, h, min_caster_m, MAX_CASTER_H_M]
	if cw < min_caster_m or cw > MAX_CASTER_CW_M:
		return "Shade caster %s: crown width %.2f m is outside %.2f-%.0f m." % [caster, cw, min_caster_m, MAX_CASTER_CW_M]
	return ""


## Unit vector toward the sun at [param hour] (Retro Rendering Formula 2; registry: sun_direction).
func sun_direction(hour: float) -> Vector3:
	var north := _area.pond_north_deg if _area != null else 0.0
	return sun_at(hour, _day.sunrise_hour(), _day.night_start_hour(), north,
		float(_k["sun_elev_min_deg"]), float(_k["sun_elev_max_deg"]))


## Retro Rendering Formula 2 as a pure function: the unit vector toward the sun.
static func sun_at(hour: float, sunrise: float, night_start: float, north_deg: float, el_min: float, el_max: float) -> Vector3:
	var p := clampf((hour - sunrise) / (night_start - sunrise), 0.0, 1.0)
	var az := deg_to_rad(90.0 + 180.0 * p + north_deg)
	var el := deg_to_rad(lerpf(el_min, el_max, sin(PI * p)))
	return Vector3(sin(az) * cos(el), sin(el), -cos(az) * cos(el))


## Formula 1: a wedge's length for a caster [param h] m tall under a sun at [param sun].
static func wedge_length(h: float, sun: Vector3, shadow_max: float) -> float:
	var el := asin(clampf(sun.y, -1.0, 1.0))
	if el <= 0.0:
		return shadow_max
	return minf(shadow_max, h / tan(el))


## Formula 1: the horizontal unit direction away from the sun on the water plane.
static func away_from(sun: Vector3) -> Vector2:
	return Vector2(-sun.x, -sun.z).normalized()


## Formula 1: the quad (base left, base right, tip right, tip left) of a wedge at [param c].
static func wedge_quad(c: Vector2, d: Vector2, length: float, cw: float, tip_ratio: float) -> PackedVector2Array:
	var n := Vector2(-d.y, d.x)
	var half := cw * 0.5
	return PackedVector2Array([c - n * half, c + n * half, c + d * length + n * tip_ratio * half, c + d * length - n * tip_ratio * half])


## Formula 2 for one wedge: inclusive, with a tolerance of [param eps] metres on every edge.
static func point_in_wedge(p: Vector2, c: Vector2, d: Vector2, length: float, cw: float, tip_ratio: float, eps: float) -> bool:
	var rel := p - c
	var a := rel.dot(d)
	if a < -eps or a > length + eps:
		return false
	var s := rel.dot(Vector2(-d.y, d.x))
	var w := cw * 0.5 * (1.0 - (1.0 - tip_ratio) * clampf(a, 0.0, length) / length)
	return absf(s) <= w + eps


## The wedges at [param hour], as quads (4 points each); empty at night (rule 5).
## Depends only on the hour and the pond data, so every peer computes the same shapes (rule 10).
func wedges_at(hour: float) -> PackedVector2Array:
	_build(hour)
	var out := PackedVector2Array()
	var tip := float(_k["tip_ratio"])
	for w: Dictionary in _wedges:
		out.append_array(wedge_quad(w["c"], w["d"], w["L"], w["cw"], tip))
	return out


func _build(hour: float) -> void:
	_wedges.clear()
	if _area == null or _day == null or hour >= _day.night_start_hour():
		return
	var sun := sun_direction(hour)
	var d := away_from(sun)
	var max_l := float(_k["shadow_max_m"])
	for c: Dictionary in _casters:
		_wedges.append({"c": c["c"], "d": d, "L": wedge_length(float(c["h"]), sun, max_l), "cw": float(c["cw"])})


func tick(_delta: float) -> void:
	if _area == null:
		return
	_frame.set_sun_direction(sun_direction(_day.time_of_day))
	_quads = wedges_at(_day.time_of_day)
	_frame.set_shade_wedges(_quads)


## True when [param point] is on the water inside any wedge this frame (Formula 2). Side-effect free;
## false at night and on land, even under a wedge.
func in_shade(point: Vector3) -> bool:
	if _day == null or _day.is_night() or not is_water(point):
		return false
	var p := Vector2(point.x, point.z)
	var tip := float(_k["tip_ratio"])
	var eps := float(_k["edge_epsilon_m"])
	for w: Dictionary in _wedges:
		if point_in_wedge(p, w["c"], w["d"], w["L"], w["cw"], tip, eps):
			return true
	return false


## True when [param point] is over the pond's open water.
func is_water(point: Vector3) -> bool:
	return _area != null and _area.water_rect.has_point(Vector2(point.x, point.z))


## The pond's water level in metres.
func water_height() -> float:
	return _area.water_height_m if _area != null else 0.0


## The current pond's id, or &"" before an area has loaded.
func pond_id() -> StringName:
	return _area.pond_id if _area != null else &""


func _warn(text: String) -> void:
	warnings.append(text)
	push_warning(text)
