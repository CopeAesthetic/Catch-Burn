class_name RetroFrame
extends Node
## Owns the frame (ADR-0001): world SubViewport (W_int x 270) -> post SubViewport (blur,
## brightness, vibrance, dither) -> nearest upscale into the used rectangle of the window.
## UI lives in root-viewport CanvasLayers above it. Holds no gameplay state.

signal grid_changed(grid: RetroGrid)

const LAND_SHADER := preload("res://src/retro_rendering/shaders/retro_land.gdshader")
const WATER_SHADER := preload("res://src/retro_rendering/shaders/retro_water.gdshader")
const POST_SHADER := preload("res://src/retro_rendering/shaders/retro_post.gdshader")
const CRT_SHADER := preload("res://src/retro_rendering/shaders/retro_crt.gdshader")

var _k: Dictionary
var _day: DayNightSleep
var _grid: RetroGrid
var _crt_layer: CanvasLayer
var _crt_rect: ColorRect
var _world_vp: SubViewport
var _post_vp: SubViewport
var _post_rect: TextureRect
var _post_mat: ShaderMaterial
var _upscale: TextureRect
var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _water_mats: Array[ShaderMaterial] = []
var _land_mats: Array[ShaderMaterial] = []
var _vibrance: float = 1.0
var _vibrance_target: float = 1.0
var _blur_on: bool = false
var _blur: float = 0.0
var _time_s: float = 0.0
var _keys: Array = []
var _world_env: WorldEnvironment
var _interiors: Dictionary = {}               # profile id -> Environment
var _zones: Array[InteriorZone] = []          # the loaded area's
var _zone: int = -1                           # the zone holding the view, -1 outdoors


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("fog_start_m", 5, 200).knob("fog_margin_m", 0, 10).knob("fog_end_m", 20, 1000).knob("snap_step_px", 1, 3) \
		.knob("dither_amp", 0.5, 1.5).knob("vibrance_ramp", 0.05, 2).knob("crt_mean_dark", 0.04, 0.08)


func setup(day: DayNightSleep, knobs: Dictionary) -> void:
	_day = day
	_k = knobs
	_keys = knobs.get("light_keys", [])
	_world_vp = SubViewport.new()
	_world_vp.name = "WorldViewport"
	_world_vp.own_world_3d = true
	_world_vp.msaa_3d = Viewport.MSAA_DISABLED
	_world_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_world_vp.use_taa = false
	_world_vp.use_debanding = false
	_world_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_world_vp)
	_post_vp = SubViewport.new()
	_post_vp.name = "PostViewport"
	_post_vp.disable_3d = true
	_post_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_post_vp)
	_post_rect = TextureRect.new()
	_post_rect.texture = _world_vp.get_texture()
	_post_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_post_mat = ShaderMaterial.new()
	_post_mat.shader = POST_SHADER
	_post_mat.set_shader_parameter(&"dither_amp", float(_k["dither_amp"]))
	_post_rect.material = _post_mat
	_post_vp.add_child(_post_rect)
	var layer := CanvasLayer.new()
	layer.layer = UILayers.UPSCALE
	layer.name = "Upscale"
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bg)
	_upscale = TextureRect.new()
	_upscale.texture = _post_vp.get_texture()
	_upscale.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_upscale.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_upscale.stretch_mode = TextureRect.STRETCH_SCALE
	_upscale.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_upscale)
	_build_environment()


## Main adds RetroFrame after setup (ADR-0002 Decision 1), so the window hook waits for the tree.
func _ready() -> void:
	get_viewport().size_changed.connect(_on_window_resized)
	_on_window_resized()


func _build_environment() -> void:
	_env = _base_environment()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky_mat = ProceduralSkyMaterial.new()
	sky.sky_material = _sky_mat
	_env.sky = sky
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_density = 1.0
	_env.fog_depth_curve = 1.0
	_env.fog_depth_begin = float(_k["fog_start_m"])
	_env.fog_depth_end = float(_k["fog_end_m"])
	_env.fog_sky_affect = 0.0
	var profiles: Dictionary = _k.get("interior_profiles", {})
	for id: String in profiles:
		var env := _base_environment()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color.html(String(profiles[id]["background_colour"]))
		env.ambient_light_color = Color.html(String(profiles[id]["ambient_colour"]))
		env.fog_enabled = false
		_interiors[StringName(id)] = env
	_world_env = WorldEnvironment.new()
	_world_env.environment = _env
	_world_vp.add_child(_world_env)
	_sun = DirectionalLight3D.new()
	_sun.shadow_enabled = false
	_sun.light_specular = 0.0
	_world_vp.add_child(_sun)


## The settings every light profile shares (ADR-0001 point 3).
func _base_environment() -> Environment:
	var env := Environment.new()
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.glow_enabled = false
	env.ssao_enabled = false
	env.ssr_enabled = false
	env.ssil_enabled = false
	env.sdfgi_enabled = false
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	return env


# --- Light profiles (rule 13, ADR-0010) -----------------------------------------------------

## The area check's part here: every Interior zone names a profile in the tuning data.
func check_area(area: AreaRoot, report: DataReport) -> bool:
	var ok := true
	for zone in area.interior_zones:
		if not _interiors.has(zone.profile_id):
			report.add("area %s" % area.area_id, "interior_zones", "unknown profile '%s'" % zone.profile_id)
			ok = false
	return ok


## Scene Flow, on every load: takes [param area]'s Interior zones. Outdoors until the next
## [method set_view_origin].
func set_area_lighting(area: AreaRoot) -> void:
	_zones = area.interior_zones
	_switch_to(-1)


## Main, every rendered frame after Player Controller's tick: the local player's aim origin. The
## profile switches on the frame it crosses a zone's boundary, with no fade.
func set_view_origin(origin: Vector3) -> void:
	var xforms: Array[Transform3D] = []
	var boxes: Array = []
	for zone in _zones:
		xforms.append(zone.global_transform)
		boxes.append(zone.boxes)
	var at := ZoneTest.zone_at(origin, xforms, boxes)
	if at != _zone:
		_switch_to(at)


func _switch_to(zone: int) -> void:
	_zone = zone
	_world_env.environment = active_environment()
	_sun.visible = zone < 0
	for i in _zones.size():
		for light in _zones[i].lights:
			light.visible = i == zone


## &"outdoor", or the id of the interior profile in use.
func active_profile() -> StringName:
	return &"outdoor" if _zone < 0 else _zones[_zone].profile_id


func active_environment() -> Environment:
	return _env if _zone < 0 else _interiors[_zones[_zone].profile_id]


func sun_visible() -> bool:
	return _sun.visible


func get_world_viewport() -> SubViewport:
	return _world_vp


func get_grid() -> RetroGrid:
	return _grid


func fog_end_m() -> float:
	return float(_k["fog_end_m"])


## A new land material (one ShaderMaterial on retro_land per colour).
func make_land_material(colour: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LAND_SHADER
	m.set_shader_parameter(&"albedo", colour)
	m.set_shader_parameter(&"internal_size", Vector2(_grid.w_int, _grid.h_int))
	m.set_shader_parameter(&"snap_step_px", float(_k["snap_step_px"]))
	_land_mats.append(m)
	return m


func make_water_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = WATER_SHADER
	_water_mats.append(m)
	return m


func set_brightness(b: float) -> void:
	_post_mat.set_shader_parameter(&"brightness", clampf(b, 0.8, 1.2))


## The CRT filter (rule 12): a full-window scanline pass on the CRT layer, over the UI.
func set_crt(on: bool) -> void:
	if _crt_layer == null:
		if not on:
			return
		_crt_layer = CanvasLayer.new()
		_crt_layer.layer = UILayers.CRT
		add_child(_crt_layer)
		var r := ColorRect.new()
		r.set_anchors_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = CRT_SHADER
		m.set_shader_parameter(&"crt_mean_dark", float(_k.get("crt_mean_dark", 0.08)))
		r.material = m
		_crt_layer.add_child(r)
		_crt_rect = r
	_crt_layer.visible = on
	if on and _grid != null:
		(_crt_rect.material as ShaderMaterial).set_shader_parameter(&"internal_h", float(_grid.h_int))


func set_vertex_wobble(on: bool) -> void:
	for m in _land_mats:
		m.set_shader_parameter(&"wobble", on)


## Chill Meter's vibrance (local player); eased toward the target.
func set_vibrance_target(v: float) -> void:
	_vibrance_target = clampf(v, 0.0, 2.0)


func set_yak_blur(on: bool) -> void:
	_blur_on = on


## Shade wedges: 4 points per wedge in water-plane metres. Empty = no shade.
func set_shade_wedges(quads: PackedVector2Array) -> void:
	for m in _water_mats:
		m.set_shader_parameter(&"wedges", quads)
		m.set_shader_parameter(&"wedge_count", quads.size() / 4)


func set_sun_direction(dir: Vector3) -> void:
	if dir.length() > 0.001:
		_sun.look_at_from_position(Vector3.ZERO, -dir.normalized(), Vector3.UP)


## Maps a world point to window pixels through the used rectangle (for UI anchored to 3D).
func world_to_window(world_pos: Vector3) -> Vector2:
	var cam := _world_vp.get_camera_3d()
	if cam == null:
		return Vector2(-1, -1)
	var p := cam.unproject_position(world_pos)
	return Vector2(_grid.used_rect.position) + Vector2(p.x * _grid.scale_x, p.y * _grid.scale)


func is_behind_camera(world_pos: Vector3) -> bool:
	var cam := _world_vp.get_camera_3d()
	return cam == null or cam.is_position_behind(world_pos)


func _on_window_resized() -> void:
	_grid = RetroGrid.compute(Vector2i(get_viewport().get_visible_rect().size))
	_world_vp.size = Vector2i(_grid.w_int, _grid.h_int)
	_post_vp.size = Vector2i(_grid.w_int, _grid.h_int)
	_post_rect.size = Vector2(_grid.w_int, _grid.h_int)
	_upscale.position = Vector2(_grid.used_rect.position)
	_upscale.size = Vector2(_grid.used_rect.size)
	for m in _land_mats:
		m.set_shader_parameter(&"internal_size", Vector2(_grid.w_int, _grid.h_int))
	grid_changed.emit(_grid)


## Real-time tick: eases vibrance and blur, and keys sky, fog, sun and water to the clock.
func tick(delta: float) -> void:
	_time_s += delta
	_vibrance = move_toward(_vibrance, _vibrance_target, delta * float(_k["vibrance_ramp"]))   # Formula 6: vibrance_ramp per second
	_blur = move_toward(_blur, 2.0 if _blur_on else 0.0, delta * 2.0)
	_post_mat.set_shader_parameter(&"vibrance", _vibrance)
	_post_mat.set_shader_parameter(&"blur_px", _blur)
	_apply_light(_day.time_of_day)


func _apply_light(hour: float) -> void:
	if _keys.size() < 2:
		return
	var a: Dictionary = _keys[0]
	var b: Dictionary = _keys[_keys.size() - 1]
	for i in range(_keys.size() - 1):
		if hour >= float(_keys[i]["hour"]) and hour <= float(_keys[i + 1]["hour"]):
			a = _keys[i]
			b = _keys[i + 1]
			break
	var span := maxf(0.001, float(b["hour"]) - float(a["hour"]))
	var t := clampf((hour - float(a["hour"])) / span, 0.0, 1.0)
	var top := _c(a, b, "sky_top", t)
	var hor := _c(a, b, "horizon", t)
	_sky_mat.sky_top_color = top
	_sky_mat.sky_horizon_color = hor
	_sky_mat.ground_horizon_color = hor
	_sky_mat.ground_bottom_color = hor.darkened(0.5)
	_env.fog_light_color = _c(a, b, "fog", t)
	_env.ambient_light_color = _c(a, b, "ambient", t)
	_env.ambient_light_energy = lerpf(float(a["ambient_energy"]), float(b["ambient_energy"]), t)
	_sun.light_color = _c(a, b, "sun", t)
	_sun.light_energy = lerpf(float(a["sun_energy"]), float(b["sun_energy"]), t)
	var lit := _c(a, b, "lit_water", t)
	var shade := _c(a, b, "shade_water", t)
	var wl := lerpf(float(a["water_light"]), float(b["water_light"]), t)
	for m in _water_mats:
		m.set_shader_parameter(&"lit_water", lit)
		m.set_shader_parameter(&"shade_water", shade)
		m.set_shader_parameter(&"water_light", wl)
		m.set_shader_parameter(&"time_s", _time_s)


func _c(a: Dictionary, b: Dictionary, key: String, t: float) -> Color:
	return Color.html(String(a[key])).lerp(Color.html(String(b[key])), t)
