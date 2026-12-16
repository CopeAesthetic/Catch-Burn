class_name ShadeSweetSpots
extends Node
## Shade Sweet Spots (Core). The sun's direction from the clock, shade wedges from the pond's
## casters, in_shade and is_water. Pure maths; drawing is RetroFrame's (ADR-0001 D5).
## Night has no sweet spots (owner decision 2026-11-17).

var _events: EventHub
var _frame: RetroFrame
var _day: DayNightSleep
var _flow: SceneFlow
var _k: Dictionary
var _area: AreaRoot
var _quads := PackedVector2Array()


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("sun_elev_min_deg", 1, 45).knob("sun_elev_max_deg", 20, 89).knob("max_casters", 1, 128).knob("max_shadow_len_m", 2, 100)


func setup(events: EventHub, frame: RetroFrame, day: DayNightSleep, flow: SceneFlow, knobs: Dictionary) -> void:
	_events = events
	_frame = frame
	_day = day
	_flow = flow
	_k = knobs
	events.area_ready.connect(_on_area_ready)


func _on_area_ready(_area_id: StringName) -> void:
	_area = _flow.current_area()


## Unit vector toward the sun at [param hour] (registry: sun_direction).
func sun_direction(hour: float) -> Vector3:
	var north := _area.pond_north_deg if _area != null else 0.0
	var p := clampf((hour - _day.sunrise_hour()) / (_day.night_start_hour() - _day.sunrise_hour()), 0.0, 1.0)
	var az := deg_to_rad(90.0 + 180.0 * p + north)
	var elev := deg_to_rad(lerpf(float(_k["sun_elev_min_deg"]), float(_k["sun_elev_max_deg"]), sin(PI * p)))
	return Vector3(cos(elev) * sin(az), sin(elev), -cos(elev) * cos(az)).normalized()


func tick(_delta: float) -> void:
	if _area == null:
		return
	var sun := sun_direction(_day.time_of_day)
	_frame.set_sun_direction(sun)
	_quads = wedges_for(sun) if not _day.is_night() else PackedVector2Array()
	_frame.set_shade_wedges(_quads)


## One quad per caster, pointing away from the sun on the water plane.
func wedges_for(sun: Vector3) -> PackedVector2Array:
	var out := PackedVector2Array()
	var away := Vector2(-sun.x, -sun.z)
	if away.length() < 0.001:
		return out
	away = away.normalized()
	var side := Vector2(-away.y, away.x)
	var elev := asin(clampf(sun.y, -1.0, 1.0))
	var n := 0
	for c: ShadeCaster in _area.casters:
		if n >= int(_k["max_casters"]):
			break
		var base := Vector2(c.global_position.x, c.global_position.z)
		var length := minf(c.height_m / maxf(tan(elev), 0.05), float(_k["max_shadow_len_m"]))
		var tip := base + away * length
		out.append(base - side * c.radius_m * 0.6)
		out.append(base + side * c.radius_m * 0.6)
		out.append(tip + side * c.radius_m)
		out.append(tip - side * c.radius_m)
		n += 1
	return out


## True when [param point] is in a shade wedge this frame. Side-effect free.
func in_shade(point: Vector3) -> bool:
	var p := Vector2(point.x, point.z)
	for i in range(0, _quads.size(), 4):
		if Geometry2D.is_point_in_polygon(p, PackedVector2Array([_quads[i], _quads[i + 1], _quads[i + 2], _quads[i + 3]])):
			return true
	return false


## True when [param point] is over the pond's open water.
func is_water(point: Vector3) -> bool:
	return _area != null and _area.water_rect.has_point(Vector2(point.x, point.z))


func water_height() -> float:
	return _area.water_height_m if _area != null else 0.0


func pond_id() -> StringName:
	return _area.pond_id if _area != null else &""
