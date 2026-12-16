# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
# Date: 2026-11-30
#
# Live controls: arrows look, WASD move, [ ] time -/+15 min, T time-lapse, 1-4 jump to
# Sunrise / Day / last minute of Sunset / Night, B Brightness 0.8/1.0/1.2, C CRT,
# V vibrance step, Y YAK blur, F wobble, H dither, G tint cube, P 500-cube stress.
# Scripted run: Godot --path . -- --capture --out=<abs dir>
# Perf run (AC-31 + tint cost, for the Steam Deck; see STEAM-DECK-TEST.md):
#   <binary> -- --perf [--out=<abs dir>] [--taps=8|4] [--lights=4|2] [--secs=60] [--size=1920x1080]
# ADR-0001 acceptance (2026-12-15): --size=WxH sets the scripted frame size (default 1280x800);
#   --fog-check --out=<abs dir> runs condition 4 (off-axis fog at casting range).
extends Node

const H_INT := 270
const EYE := 1.15
const NIGHT_START := 21.0
const H4 := 22.0

# North East light keys (Retro Rendering, Visual/Audio). Colours sRGB hex.
const KEYS := {
	"sunrise": {"hz": "#E3C2A8", "zn": "#A9BDC6", "amb": "#7C7A88", "sun": "#FFC08A", "e": 0.6, "wl": Vector3(0.97, 0.93, 0.92)},
	"day": {"hz": "#B3C8C8", "zn": "#A3BAC4", "amb": "#8C9690", "sun": "#FFF1DC", "e": 1.0, "wl": Vector3(1, 1, 1)},
	"sunset": {"hz": "#D4A07A", "zn": "#5E6A80", "amb": "#7E7078", "sun": "#FF9A55", "e": 0.55, "wl": Vector3(1.08, 0.92, 0.80)},
	"night": {"hz": "#2E3550", "zn": "#1B2030", "amb": "#2C3348", "sun": "#8FA0D8", "e": 0.35, "wl": Vector3(0.30, 0.34, 0.48)},
}
const PALETTE := {
	"Fog Pale": "#C9CFC6", "Lit Water": "#7FA3A0", "Shade Water": "#2F4A4C", "Spruce": "#3E5A45",
	"Weathered Wood": "#7A6248", "Reed Ochre": "#B59A5A", "Ember": "#E08A3C",
}
const PLATE := "#14171A"
const CREAM := "#E4DCB8"

var world_vp: SubViewport
var out_vp: SubViewport
var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var sky_mat: ShaderMaterial
var water_mat: ShaderMaterial
var shade_mat: ShaderMaterial
var shade_mesh := ImmediateMesh.new()
var post_mat: ShaderMaterial
var blur_mat: ShaderMaterial
var blur_vp: SubViewport
var post_vp: SubViewport
var lab_lights := false
var crt_mat: ShaderMaterial
var crt_rect: ColorRect
var hud: Label
var land_shader: Shader
var land_notint_shader: Shader
var water_shader: Shader
var land_mats: Array = []
var trees: Array = []
var tree_root := Node3D.new()
var fake_quads: Array = []
var use_fake := false
var tint_cube: MeshInstance3D
var stress_root := Node3D.new()
var stress_mat: ShaderMaterial
var white_tex: ImageTexture
var checker_tex: ImageTexture

var t := 13.5
var timelapse := 0.0
var brightness := 1.0
var crt_on := false
var wobble_on := true
var dither_on := true
var v_target := 0.0
var v_shown := 0.0
var yak := false
var sigma := 0.0
var cam_pos := Vector3(0, EYE, 0)
var yaw := 0.0
var pitch := -0.05
var out_size := Vector2i(1280, 800)
var w_int := 432
var capture_mode := false
var evidence_dir := ""
var hud_timer := 0.0
var frame_ms := 0.0
var perf_mode := false
var scripted := false
var perf_taps := 8
var perf_lights := 4
var perf_secs := 60.0
# ADR-0001 additions: shade drawn inside the water shader (Decision 5) instead of the overlay mesh
const MAX_CASTERS := 128
var water_shade := false
var perf_wedges := MAX_CASTERS
var perf_casters: Array = []
var water_mi: MeshInstance3D
var shade_mi: MeshInstance3D
var water_shade_mat: ShaderMaterial
var wedge_buf := PackedVector4Array()
var plate: ColorRect
var sky: Sky
var wedges_drawn := 0
# ADR-0001 acceptance additions (2026-12-15)
var run_size := Vector2i(1280, 800)
var fog_check := false
var fog_override := Color(0, 0, 0, 0)  # alpha > 0 replaces the key's fog colour (condition 4 probe)


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	capture_mode = args.has("--capture")
	perf_mode = args.has("--perf") and not capture_mode
	fog_check = args.has("--fog-check") and not capture_mode and not perf_mode
	scripted = capture_mode or perf_mode or fog_check
	water_shade = perf_mode or args.has("--water-shade")
	for a in args:
		if a.begins_with("--out="):
			evidence_dir = a.substr(6)
		elif a.begins_with("--taps="):
			perf_taps = a.substr(7).to_int()
		elif a.begins_with("--lights="):
			perf_lights = a.substr(9).to_int()
		elif a.begins_with("--secs="):
			perf_secs = a.substr(7).to_float()
		elif a.begins_with("--wedges="):
			perf_wedges = clampi(a.substr(9).to_int(), 0, MAX_CASTERS)
		elif a.begins_with("--size="):
			var p := a.substr(7).split("x")
			if p.size() == 2 and p[0].to_int() > 0 and p[1].to_int() > 0:
				run_size = Vector2i(p[0].to_int(), p[1].to_int())
	land_shader = load("res://shaders/land.gdshader")
	land_notint_shader = load("res://shaders/land_notint.gdshader")
	water_shader = load("res://shaders/water.gdshader")
	_make_textures()
	_build()
	set_water_shade(water_shade)
	set_out_size(run_size if scripted else get_window().size)
	if capture_mode:
		run_capture()
	elif perf_mode:
		run_perf()
	elif fog_check:
		run_fog_check()


# ---------------------------------------------------------------- build

func _make_textures() -> void:
	var w := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	w.fill(Color.WHITE)
	white_tex = ImageTexture.create_from_image(w)
	var c := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var on := ((x / 8) + (y / 8)) % 2 == 0
			c.set_pixel(x, y, Color(1, 1, 1) if on else Color(0.55, 0.55, 0.55))
	c.generate_mipmaps()
	checker_tex = ImageTexture.create_from_image(c)


func land_mat(hex: String, textured := false, notint := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = land_notint_shader if notint else land_shader
	m.set_shader_parameter("albedo", Color.html(hex))
	m.set_shader_parameter("tex", checker_tex if textured else white_tex)
	land_mats.append(m)
	return m


func water_material(hex: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = water_shader
	m.set_shader_parameter("water", Color.html(hex))
	return m


func add_mesh(parent: Node, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _build() -> void:
	# --- world viewport: renders at W_int x 270
	world_vp = SubViewport.new()
	world_vp.own_world_3d = true
	world_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_vp.msaa_3d = Viewport.MSAA_DISABLED
	world_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	world_vp.use_debanding = false
	add_child(world_vp)

	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	sky = Sky.new()
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.glow_enabled = false
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = 1.0
	env.fog_depth_begin = 32.0
	env.fog_depth_end = 180.0
	env.fog_depth_curve = 1.0
	env.fog_sky_affect = 0.0
	env.fog_sun_scatter = 0.0
	env.fog_aerial_perspective = 0.0
	env.fog_light_energy = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	world_vp.add_child(we)

	sun = DirectionalLight3D.new()
	sun.shadow_enabled = false
	sun.light_specular = 0.0
	world_vp.add_child(sun)

	cam = Camera3D.new()
	cam.fov = 72.0
	cam.near = 0.05
	cam.far = 180.0
	world_vp.add_child(cam)
	cam.current = true

	# water and shade
	water_mat = water_material(PALETTE["Lit Water"])
	shade_mat = water_material(PALETTE["Shade Water"])
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	water_mi = add_mesh(world_vp, plane, water_mat, Vector3.ZERO)
	shade_mi = add_mesh(world_vp, shade_mesh, shade_mat, Vector3.ZERO)
	water_shade_mat = ShaderMaterial.new()
	water_shade_mat.shader = load("res://shaders/water_shade.gdshader")
	water_shade_mat.set_shader_parameter("lit_water", Color.html(PALETTE["Lit Water"]))
	water_shade_mat.set_shader_parameter("shade_water", Color.html(PALETTE["Shade Water"]))
	wedge_buf.resize(2 * MAX_CASTERS)

	# shade casters standing in the water (Shade rule 9): x, z, height, crown width
	world_vp.add_child(tree_root)
	var spec := [[-9, -18, 12, 5], [7, -22, 14, 6], [-15, -33, 10, 4], [13, -12, 9, 4], [2, -42, 16, 6], [-5, -9, 8, 3.5]]
	var bark := land_mat(PALETTE["Weathered Wood"])
	var crown := land_mat(PALETTE["Spruce"])
	var ochre := land_mat(PALETTE["Reed Ochre"])
	for s in spec:
		var h: float = s[2]
		var cw: float = s[3]
		var trunk := CylinderMesh.new()
		trunk.top_radius = 0.25
		trunk.bottom_radius = 0.35
		trunk.height = h * 0.35
		trunk.radial_segments = 6
		add_mesh(tree_root, trunk, bark, Vector3(s[0], h * 0.175, s[1]))
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = cw / 2.0
		cone.height = h * 0.7
		cone.radial_segments = 7
		add_mesh(tree_root, cone, crown, Vector3(s[0], h * 0.3 + h * 0.35, s[1]))
		var isle := CylinderMesh.new()
		isle.top_radius = cw * 0.35
		isle.bottom_radius = cw * 0.45
		isle.height = 0.3
		isle.radial_segments = 8
		add_mesh(tree_root, isle, ochre, Vector3(s[0], 0.1, s[1]))
		trees.append({"c": Vector2(s[0], s[1]), "h": h, "cw": cw})
	# far treeline (fog test of the scenery)
	for i in 36:
		var a := TAU * i / 36.0
		var r := 70.0 + 20.0 * fmod(i * 0.618, 1.0)
		var hh := 10.0 + 8.0 * fmod(i * 0.377, 1.0)
		var cone2 := CylinderMesh.new()
		cone2.top_radius = 0.0
		cone2.bottom_radius = 3.0
		cone2.height = hh
		cone2.radial_segments = 6
		add_mesh(tree_root, cone2, crown, Vector3(cos(a) * r, hh / 2.0, sin(a) * r))
	# dock: textured, for wobble + affine
	var dock := BoxMesh.new()
	dock.size = Vector3(2, 0.3, 10)
	dock.subdivide_depth = 2
	add_mesh(tree_root, dock, land_mat(PALETTE["Weathered Wood"], true), Vector3(3, 0.2, -4))
	# tint test cube (rule 18)
	var box := BoxMesh.new()
	tint_cube = add_mesh(world_vp, box, land_mat(PALETTE["Weathered Wood"], true), Vector3(-2, 0.6, -5))
	tint_cube.set_instance_shader_parameter("tint_colour", Color.html(CREAM))
	tint_cube.set_instance_shader_parameter("tint_w", 0.0)
	world_vp.add_child(stress_root)

	# --- world post pass at internal resolution: blur H, then blur V + Brightness + vibrance + dither
	blur_vp = SubViewport.new()
	blur_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(blur_vp)
	blur_mat = ShaderMaterial.new()
	blur_mat.shader = load("res://shaders/blur_h.gdshader")
	blur_mat.set_shader_parameter("world_lin", world_vp.get_texture())
	var br := ColorRect.new()
	br.material = blur_mat
	br.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur_vp.add_child(br)
	post_vp = SubViewport.new()
	post_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(post_vp)
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://shaders/post.gdshader")
	post_mat.set_shader_parameter("world_tex", world_vp.get_texture())
	post_mat.set_shader_parameter("blur_lin", blur_vp.get_texture())
	var pr := ColorRect.new()
	pr.material = post_mat
	pr.set_anchors_preset(Control.PRESET_FULL_RECT)
	post_vp.add_child(pr)

	# --- output viewport: nearest upscale, UI, CRT
	out_vp = SubViewport.new()
	out_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	out_vp.transparent_bg = false
	add_child(out_vp)
	var world_rect := TextureRect.new()
	world_rect.texture = post_vp.get_texture()
	world_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	world_rect.stretch_mode = TextureRect.STRETCH_SCALE
	world_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	out_vp.add_child(world_rect)
	plate = ColorRect.new()
	plate.color = Color.html(PLATE)
	plate.position = Vector2(12, 12)
	plate.size = Vector2(430, 200)
	plate.name = "Plate"
	out_vp.add_child(plate)
	hud = Label.new()
	hud.position = Vector2(10, 6)
	hud.add_theme_color_override("font_color", Color.html(CREAM))
	hud.add_theme_font_size_override("font_size", 13)
	plate.add_child(hud)
	var bar := ColorRect.new()
	bar.color = Color.html(CREAM)
	bar.position = Vector2(10, 180)
	bar.size = Vector2(200, 12)
	bar.name = "CreamBar"
	plate.add_child(bar)
	crt_mat = ShaderMaterial.new()
	crt_mat.shader = load("res://shaders/crt.gdshader")
	crt_rect = ColorRect.new()
	crt_rect.material = crt_mat
	crt_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	out_vp.add_child(crt_rect)

	var display := TextureRect.new()
	display.texture = out_vp.get_texture()
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	display.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(display)

	for vp in [world_vp, blur_vp, post_vp, out_vp, get_tree().root]:
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)


# ---------------------------------------------------------------- per frame

static func compute_wint(w: int, h: int) -> int:
	var asp := float(w) / float(h)
	if asp < 4.0 / 3.0:
		return 360
	if asp > 43.0 / 18.0:
		return 646
	return 2 * int(floor((270.0 * w + h) / (2.0 * h)))


func set_out_size(sz: Vector2i) -> void:
	out_size = sz
	out_vp.size = sz
	w_int = compute_wint(sz.x, sz.y)
	world_vp.size = Vector2i(w_int, H_INT)
	blur_vp.size = Vector2i(w_int, H_INT)
	post_vp.size = Vector2i(w_int, H_INT)
	blur_mat.set_shader_parameter("internal_size", Vector2(w_int, H_INT))
	post_mat.set_shader_parameter("internal_size", Vector2(w_int, H_INT))
	crt_mat.set_shader_parameter("out_h", sz.y)
	for m in land_mats:
		m.set_shader_parameter("internal_size", Vector2(w_int, H_INT))


func key_blend(tt: float) -> Dictionary:
	var a: Dictionary
	var b: Dictionary
	var f := 0.0
	if tt < 8.0:
		a = KEYS.sunrise; b = KEYS.day; f = (tt - 6.0) / 2.0
	elif tt < 19.0:
		a = KEYS.day; b = KEYS.day
	elif tt < NIGHT_START:
		a = KEYS.day; b = KEYS.sunset; f = (tt - 19.0) / 2.0
	elif tt < H4:
		a = KEYS.sunset; b = KEYS.night; f = (tt - NIGHT_START) / (H4 - NIGHT_START)
	else:
		a = KEYS.night; b = KEYS.night
	f = clampf(f, 0.0, 1.0)
	var out := {}
	for k in ["hz", "zn", "amb", "sun"]:
		out[k] = Color.html(a[k]).srgb_to_linear().lerp(Color.html(b[k]).srgb_to_linear(), f)
	out["e"] = lerpf(a.e, b.e, f)
	out["wl"] = (a.wl as Vector3).lerp(b.wl, f)
	return out


func sun_az_el(tt: float) -> Vector2:
	var p := clampf((tt - 6.0) / (NIGHT_START - 6.0), 0.0, 1.0)
	return Vector2(deg_to_rad(90.0 + 180.0 * p), deg_to_rad(10.0 + 48.0 * sin(PI * p)))


func wedge(c: Vector2, h: float, cw: float, az: float, el: float) -> PackedVector2Array:
	var L := minf(38.0, h / tan(el))
	var d := -Vector2(sin(az), -cos(az))
	var n := Vector2(-d.y, d.x)
	var tip := 0.4
	return PackedVector2Array([c - n * cw / 2, c + n * cw / 2, c + d * L + n * tip * cw / 2, c + d * L - n * tip * cw / 2])


func update_world() -> void:
	var k := key_blend(t)
	if lab_lights:
		k.amb = Color.BLACK
		k.e = 0.0
	env.ambient_light_color = (k.amb as Color).linear_to_srgb()
	env.fog_light_color = fog_override if fog_override.a > 0.0 else (k.hz as Color).linear_to_srgb()
	sky_mat.set_shader_parameter("horizon", (k.hz as Color).linear_to_srgb())
	sky_mat.set_shader_parameter("zenith", (k.zn as Color).linear_to_srgb())
	sun.light_color = (k.sun as Color).linear_to_srgb()
	sun.light_energy = k.e
	water_mat.set_shader_parameter("water_light", k.wl)
	shade_mat.set_shader_parameter("water_light", k.wl)
	water_shade_mat.set_shader_parameter("water_light", k.wl)
	var ae := sun_az_el(t)
	var dir := Vector3(sin(ae.x) * cos(ae.y), sin(ae.y), -cos(ae.x) * cos(ae.y))
	var wn := clampf((t - NIGHT_START) / (H4 - NIGHT_START), 0.0, 1.0)
	dir = dir.lerp(Vector3.UP, wn).normalized()
	sun.basis = Basis.looking_at(-dir, Vector3.FORWARD if absf(dir.y) > 0.99 else Vector3.UP)
	# shade shapes (none at night)
	shade_mesh.clear_surfaces()
	var quads: Array = []
	if t < NIGHT_START:
		if use_fake:
			quads = fake_quads
		else:
			for tr in trees + perf_casters:
				quads.append(wedge(tr.c, tr.h, tr.cw, ae.x, ae.y))
	if water_shade:
		# ADR-0001 Decision 5: raw wedge list to the water shader, two points per vec4
		wedges_drawn = mini(quads.size(), MAX_CASTERS)
		for i in wedges_drawn:
			var q: PackedVector2Array = quads[i]
			wedge_buf[2 * i] = Vector4(q[0].x, q[0].y, q[1].x, q[1].y)
			wedge_buf[2 * i + 1] = Vector4(q[2].x, q[2].y, q[3].x, q[3].y)
		water_shade_mat.set_shader_parameter("wedges", wedge_buf)
		water_shade_mat.set_shader_parameter("wedge_count", wedges_drawn)
	elif quads.size() > 0:
		shade_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in quads:
			for i in [0, 1, 2, 0, 2, 3]:
				shade_mesh.surface_add_vertex(Vector3(q[i].x, 0.02, q[i].y))
		shade_mesh.surface_end()
	for m in land_mats:
		m.set_shader_parameter("wobble", wobble_on)
	post_mat.set_shader_parameter("brightness", brightness)
	post_mat.set_shader_parameter("vibrance", v_shown)
	post_mat.set_shader_parameter("blur_px", 2.0 * sigma)
	blur_mat.set_shader_parameter("blur_px", 2.0 * sigma)
	post_mat.set_shader_parameter("dither_on", dither_on)
	crt_rect.visible = crt_on
	cam.position = cam_pos
	cam.rotation = Vector3(pitch, yaw, 0)


func _process(delta: float) -> void:
	frame_ms = delta * 1000.0
	if not scripted:
		var look := 1.2 * delta
		if Input.is_key_pressed(KEY_LEFT): yaw += look
		if Input.is_key_pressed(KEY_RIGHT): yaw -= look
		if Input.is_key_pressed(KEY_UP): pitch = minf(pitch + look, 0.5)
		if Input.is_key_pressed(KEY_DOWN): pitch = maxf(pitch - look, -0.7)
		var mv := Vector3.ZERO
		if Input.is_key_pressed(KEY_W): mv.z -= 1
		if Input.is_key_pressed(KEY_S): mv.z += 1
		if Input.is_key_pressed(KEY_A): mv.x -= 1
		if Input.is_key_pressed(KEY_D): mv.x += 1
		cam_pos += Basis(Vector3.UP, yaw) * mv * 4.5 * delta
		if get_window().size != out_size and get_window().size.y > 0:
			set_out_size(get_window().size)
		if timelapse > 0.0:
			t += delta * timelapse
			if t >= 24.0:
				t = 6.0
		v_shown += clampf(v_target - v_shown, -0.3 * delta, 0.3 * delta)
		sigma = minf(1.0, sigma + delta / 1.0) if yak else maxf(0.0, sigma - delta / 2.0)
	update_world()
	hud_timer -= delta
	if hud_timer <= 0.0:
		hud_timer = 0.25
		hud.text = "%02d:%02d  Bright %.1f  CRT %s  vib %.2f  YAK %s\nwobble %s  dither %s  internal %dx%d -> %dx%d\nframe %.2f ms   world GPU %.3f ms   post+UI+CRT GPU %.3f ms\n[ ] time  T lapse  1-4 keys  B C V Y F H G P\narrows look  WASD move" % [
			int(t), int(fmod(t, 1.0) * 60), brightness, crt_on, v_shown, yak, wobble_on, dither_on,
			w_int, H_INT, out_size.x, out_size.y, frame_ms,
			RenderingServer.viewport_get_measured_render_time_gpu(world_vp.get_viewport_rid()),
			RenderingServer.viewport_get_measured_render_time_gpu(out_vp.get_viewport_rid())]


func _unhandled_input(ev: InputEvent) -> void:
	if not (ev is InputEventKey and ev.pressed and not ev.echo) or scripted:
		return
	match ev.keycode:
		KEY_T: timelapse = 0.0 if timelapse > 0.0 else 0.5
		KEY_BRACKETLEFT: t = maxf(6.0, t - 0.25)
		KEY_BRACKETRIGHT: t = minf(23.99, t + 0.25)
		KEY_1: t = 6.0
		KEY_2: t = 13.5
		KEY_3: t = 20.9833
		KEY_4: t = 22.5
		KEY_B: brightness = 0.8 if brightness > 1.1 else brightness + 0.2
		KEY_C: crt_on = not crt_on
		KEY_V:
			var steps := [0.0, 0.15, 0.3, 0.45, 0.6, 1.0]
			v_target = steps[(steps.find(v_target) + 1) % steps.size()]
		KEY_Y: yak = not yak
		KEY_F: wobble_on = not wobble_on
		KEY_H: dither_on = not dither_on
		KEY_G:
			var w: float = tint_cube.get_instance_shader_parameter("tint_w")
			tint_cube.set_instance_shader_parameter("tint_w", 0.0 if w > 0.0 else 0.25)
		KEY_P: set_stress(stress_root.get_child_count() == 0, false)


func set_water_shade(on: bool) -> void:
	water_shade = on
	water_mi.material_override = water_shade_mat if on else water_mat
	shade_mi.visible = not on


func set_stress(on: bool, notint: bool) -> void:
	for c in stress_root.get_children():
		c.free()
	if not on:
		return
	var box := BoxMesh.new()
	box.size = Vector3(0.6, 0.6, 0.6)
	var m := land_mat(PALETTE["Weathered Wood"], true, notint)
	m.set_shader_parameter("internal_size", Vector2(w_int, H_INT))
	for i in 500:
		var mi := add_mesh(stress_root, box, m, Vector3(-12 + (i % 25), 0.4 + (i / 25 % 4) * 0.8, -8 - (i / 100) * 3))
		if not notint:
			mi.set_instance_shader_parameter("tint_colour", Color.html(CREAM))
			mi.set_instance_shader_parameter("tint_w", 0.25)


# ---------------------------------------------------------------- scripted capture

func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func grab(vp: Viewport) -> Image:
	await frames(4)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img


static func lum_lin(c: Color) -> float:
	var l := c.srgb_to_linear()
	return 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b


func patch_y(img: Image, r0: int, r1: int, c0: int, c1: int) -> float:
	var W := img.get_width()
	var H := img.get_height()
	var s := 0.0
	var n := 0
	for py in range(maxi(0, int(r0 * H / 270.0) - 1), mini(H, int(ceil(r1 * H / 270.0)) + 1)):
		var ir := int(floor((py + 0.5) * 270.0 / H))
		if ir < r0 or ir >= r1:
			continue
		for px in range(maxi(0, int(c0 * W / float(w_int)) - 1), mini(W, int(ceil(c1 * W / float(w_int))) + 1)):
			var ic := int(floor((px + 0.5) * w_int / float(W)))
			if ic < c0 or ic >= c1:
				continue
			s += lum_lin(img.get_pixel(px, py))
			n += 1
	return s / maxf(1.0, n)


func proj(x: float, z: float) -> Vector2:
	return cam.unproject_position(Vector3(x, 0.02, z))


# Measures Formula 5's C between an inset patch inside a rectangular fake wedge and lit water to its right.
func measure_gap(img: Image, x0: float, x1: float, z_near: float, z_far: float) -> Dictionary:
	var nl := proj(x0, z_near); var nr := proj(x1, z_near)
	var fl := proj(x0, z_far); var fr := proj(x1, z_far)
	var top := int(ceil(fl.y)); var bottom := int(floor(nl.y))
	var left := int(ceil(maxf(nl.x, fl.x))); var right := int(floor(minf(nr.x, fr.x)))
	var avail := bottom - top
	var inset := 3 if avail >= 14 else 1
	var ph := mini(8, avail - 2 * inset)
	if ph < 1:
		return {"ok": false, "rows": avail}
	var r0 := top + inset + (avail - 2 * inset - ph) / 2
	var cx := (left + right) / 2
	var ys := patch_y(img, r0, r0 + ph, cx - 4, cx + 4)
	var lc := int(ceil(maxf(nr.x, fr.x))) + 3
	var yl := patch_y(img, r0, r0 + ph, lc, lc + 8)
	return {"ok": true, "rows": avail, "ph": ph, "inset": inset, "strict": ph == 8 and inset == 3,
		"Yl": yl, "Ys": ys, "C": (yl + 0.05) / (ys + 0.05)}


func run_capture() -> void:
	# --water-shade (ADR-0001 condition 3) writes to --out exactly as given, so the overlay-mesh evidence
	# under retro-shade-2026-11-30/ stays as it was
	var dir := evidence_dir if water_shade else evidence_dir + "/retro-shade-2026-11-30"
	DirAccess.make_dir_recursive_absolute(dir)
	var log := FileAccess.open(dir + "/results.tsv", FileAccess.WRITE)
	var notes := []
	notes.append("hdr_request_output\t%s" % str(ProjectSettings.get_setting("display/window/hdr/request_hdr_output", "absent")))
	notes.append("renderer\t%s %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version()])
	await frames(10)

	# --- AC-12: shade gap matrix with a Shade fake (near wedge 6-14 m, AC wedge 20-30 m)
	tree_root.visible = false
	tint_cube.visible = false
	use_fake = true
	fake_quads = [
		PackedVector2Array([Vector2(-7, -6), Vector2(-1, -6), Vector2(-1, -14), Vector2(-7, -14)]),
		PackedVector2Array([Vector2(-9, -20), Vector2(-3, -20), Vector2(-3, -30), Vector2(-9, -30)]),
	]
	cam_pos = Vector3(0, EYE, 0); yaw = 0.0; pitch = -0.05
	log.store_line("set\tsize\ttime\tbright\tcrt\tvib\twedge\trows\tpatch_h\tinset\tstrict\tY_lit\tY_shade\tC\tpass")
	var runs := []
	for tt in [6.0, 13.5, 20.9833]:
		for b in [0.8, 1.2]:
			for crt in [false, true]:
				for v in [0.0, 1.0]:
					runs.append([Vector2i(1280, 800), tt, b, crt, v])
	for tt in [6.0, 13.5, 20.9833]:
		for v in [0.0, 1.0]:
			runs.append([Vector2i(1920, 1080), tt, 0.8, true, v])
	var worst := 99.0
	for r in runs:
		set_out_size(r[0]); t = r[1]; brightness = r[2]; crt_on = r[3]; v_shown = r[4]; sigma = 0.0
		var img := await grab(out_vp)
		var name := "ac12_%dx%d_t%04d_b%.1f_crt%d_v%.1f.png" % [r[0].x, r[0].y, int(r[1] * 100), r[2], int(r[3]), r[4]]
		img.save_png(dir + "/" + name)
		for wd in [["near6-14m", -7.0, -1.0, -6.0, -14.0], ["ac25m(20-30m)", -9.0, -3.0, -20.0, -30.0]]:
			var m := measure_gap(img, wd[1], wd[2], wd[3], wd[4])
			if not m.ok:
				log.store_line("ac12\t%dx%d\t%.2f\t%.1f\t%d\t%.1f\t%s\t%d\t-\t-\t-\t-\t-\t-\tNOT MEASURABLE" % [r[0].x, r[0].y, r[1], r[2], int(r[3]), r[4], wd[0], m.rows])
				continue
			worst = minf(worst, m.C)
			log.store_line("ac12\t%dx%d\t%.2f\t%.1f\t%d\t%.1f\t%s\t%d\t%d\t%d\t%s\t%.4f\t%.4f\t%.3f\t%s" % [r[0].x, r[0].y, r[1], r[2], int(r[3]), r[4], wd[0], m.rows, m.ph, m.inset, m.strict, m.Yl, m.Ys, m.C, "PASS" if m.C >= 3.0 else "FAIL"])
	notes.append("ac12_worst_C\t%.3f" % worst)

	# --- AC-2: palette read-back (unlit cards, Brightness 1, vibrance 0, dither off, CRT off)
	set_out_size(Vector2i(1280, 800)); t = 13.5; brightness = 1.0; crt_on = false; v_shown = 0.0; dither_on = false
	var cards := Node3D.new()
	world_vp.add_child(cards)
	var i := 0
	var card_pos := {}
	for nm in PALETTE:
		var q := QuadMesh.new()
		q.size = Vector2(0.4, 0.4)
		var cm := water_material(PALETTE[nm])
		var p := Vector3(-1.5 + i * 0.5, EYE, -3.0)
		add_mesh(cards, q, cm, p)
		card_pos[nm] = p
		i += 1
	pitch = 0.0
	var img2 := await grab(out_vp)
	img2.save_png(dir + "/ac2_palette_cards.png")
	var worst_dev := 0
	for nm in PALETTE:
		var sp := cam.unproject_position(card_pos[nm])
		var px := Vector2i(int((sp.x + 0.5) * out_size.x / w_int), int((sp.y + 0.5) * out_size.y / 270.0))
		var got := img2.get_pixel(px.x, px.y)
		var want := Color.html(PALETTE[nm])
		var dev := maxi(absi(got.r8 - want.r8), maxi(absi(got.g8 - want.g8), absi(got.b8 - want.b8)))
		worst_dev = maxi(worst_dev, dev)
		log.store_line("ac2\t%s\twant %s\tgot %s\tdev %d\t%s" % [nm, PALETTE[nm], got.to_html(false), dev, "PASS" if dev <= 1 else "FAIL"])
	notes.append("ac2_worst_dev_8bit\t%d" % worst_dev)
	cards.queue_free()

	# --- OQ2(c): depth fog radial or view depth? White unshaded wall at z = -100
	var wall := QuadMesh.new()
	wall.size = Vector2(600, 80)
	var wall_mi := add_mesh(world_vp, wall, water_material("#FFFFFF"), Vector3(0, 30, -100))
	var img3 := await grab(out_vp)
	img3.save_png(dir + "/oq2c_fog_wall.png")
	var fog_y := lum_lin(Color.html(KEYS.day.hz))
	var yc := patch_y(img3, 110, 118, w_int / 2 - 4, w_int / 2 + 4)
	var ye := patch_y(img3, 110, 118, 2, 10)
	var fc := (1.0 - yc) / (1.0 - fog_y)
	var fe := (1.0 - ye) / (1.0 - fog_y)
	var edge_ang := atan(abs(cam.project_ray_normal(Vector2(6, 114)).x / cam.project_ray_normal(Vector2(6, 114)).z))
	notes.append("oq2c_fog_centre_f\t%.3f (view depth 100 m predicts %.3f)" % [fc, (100.0 - 32.0) / 148.0])
	notes.append("oq2c_fog_edge_f\t%.3f (radial at %.1f deg off-axis predicts %.3f; view depth predicts %.3f)" % [fe, rad_to_deg(edge_ang), clampf((100.0 / cos(edge_ang) - 32.0) / 148.0, 0, 1), (100.0 - 32.0) / 148.0])
	wall_mi.queue_free()
	dither_on = true

	# --- OQ2(a): per-vertex light under Forward+ (vertex_lighting shader vs per-pixel StandardMaterial3D)
	var lab := Node3D.new()
	lab.position = Vector3(0, 0, 300)
	world_vp.add_child(lab)
	var quad := PlaneMesh.new()
	quad.size = Vector2(8, 8)
	var vm := land_mat("#FFFFFF")
	vm.set_shader_parameter("wobble", false)
	add_mesh(lab, quad, vm, Vector3(-5, 0.05, 0))
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color.WHITE
	add_mesh(lab, quad, pm, Vector3(5, 0.05, 0))
	for x in [-5.0, 5.0]:
		var om := OmniLight3D.new()
		om.position = Vector3(x, 1.0, 0)
		om.omni_range = 6.0
		om.light_energy = 3.0
		om.light_color = Color.html(PALETTE["Ember"])
		lab.add_child(om)
	cam_pos = Vector3(0, 13, 300); pitch = -PI / 2.0 + 0.001; wobble_on = false; dither_on = false; lab_lights = true
	var img4 := await grab(out_vp)
	img4.save_png(dir + "/oq2a_vertex_vs_pixel_light.png")
	for side in [["vertex_lighting", -5.0], ["per_pixel_control", 5.0]]:
		var c := cam.unproject_position(Vector3(side[1], 0.05, 300))
		var cr := cam.unproject_position(Vector3(side[1] + 2.0, 0.05, 300))
		var yc2 := patch_y(img4, int(c.y) - 1, int(c.y) + 1, int(c.x) - 1, int(c.x) + 1)
		var yr := patch_y(img4, int(cr.y) - 1, int(cr.y) + 1, int(cr.x) - 1, int(cr.x) + 1)
		notes.append("oq2a_%s\tcentre Y %.4f, 2 m out Y %.4f, ratio %.2f" % [side[0], yc2, yr, yc2 / maxf(yr, 1e-5)])
	lab.queue_free()
	wobble_on = true; dither_on = true; lab_lights = false

	# --- OQ2(b): Viewport scaling_3d NEAREST at 270 / window height (non-whole on the Deck)
	cam_pos = Vector3(0, EYE, 0); pitch = -0.05; tree_root.visible = true; use_fake = false
	update_world()
	await frames(2)
	for sz in [Vector2i(1280, 800), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		var tv := SubViewport.new()
		tv.size = sz
		tv.world_3d = world_vp.find_world_3d()
		tv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		tv.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
		tv.scaling_3d_scale = 270.0 / sz.y
		var tc := Camera3D.new()
		tc.fov = 72.0; tc.near = 0.05; tc.far = 180.0
		tv.add_child(tc)
		add_child(tv)
		tc.global_transform = cam.global_transform
		tc.current = true
		var img5 := await grab(tv)
		img5.save_png(dir + "/oq2b_scaling3d_%dx%d.png" % [sz.x, sz.y])
		var rows := 1
		var run := 1
		var hist := {}
		for y in range(1, sz.y):
			var differs := false
			for x in range(0, sz.x, 3):
				if img5.get_pixel(x, y) != img5.get_pixel(x, y - 1):
					differs = true
					break
			if differs:
				rows += 1
				hist[run] = hist.get(run, 0) + 1
				run = 1
			else:
				run += 1
		var cols := 1
		for x in range(1, sz.x):
			for y in range(0, sz.y, 7):
				if img5.get_pixel(x, y) != img5.get_pixel(x - 1, y):
					cols += 1
					break
		notes.append("oq2b_scaling3d_%dx%d\tscale %.4f -> distinct rows %d, distinct cols %d (want 270 x %d); row run lengths %s" % [sz.x, sz.y, 270.0 / sz.y, rows, cols, compute_wint(sz.x, sz.y), str(hist)])
		tv.queue_free()
	cam.current = true

	# --- moving wedges (Shade OQ5) and the four keys, with trees
	set_out_size(Vector2i(1280, 800)); brightness = 1.0; crt_on = false; v_shown = 0.0
	for tt in [9.0, 9.25, 9.5, 9.75]:
		t = tt
		var im := await grab(out_vp)
		im.save_png(dir + "/oq5_wedges_t%04d.png" % int(tt * 100))
	for kk in [[6.0, "sunrise"], [13.5, "day"], [20.9833, "sunset"], [22.5, "night"]]:
		t = kk[0]
		for crt in [false, true]:
			crt_on = crt
			var im2 := await grab(out_vp)
			im2.save_png(dir + "/key_%s_crt%d.png" % [kk[1], int(crt)])

	# --- AC-25: Label Cream on a scanline row vs Plate, CRT on, 1280x800
	crt_on = true
	var img6 := await grab(out_vp)
	var bar_y0 := 12 + 180
	var line_y := -1
	for y in range(bar_y0, bar_y0 + 12):
		if ((y + 1) * 270) / 800 != (y * 270) / 800:
			line_y = y
			break
	var yc3 := lum_lin(img6.get_pixel(12 + 10 + 50, line_y))
	var yp := lum_lin(img6.get_pixel(12 + 300, line_y))
	notes.append("ac25_cream_vs_plate_on_line_row\t%.2f:1 (row %d)" % [(yc3 + 0.05) / (yp + 0.05), line_y])

	# --- frame timing on this Mac (GPU timers read 0 on Metal): Dusk, 1280x800, vsync off
	t = 20.5; wobble_on = true
	for sc in [["sober_crt_off", 0.0, 0.0, false], ["sober_crt_on", 0.0, 0.0, true], ["yak_crt_off", 1.0, 1.0, false], ["yak_crt_on_AC31", 1.0, 1.0, true]]:
		v_shown = sc[1]; sigma = sc[2]; crt_on = sc[3]
		await frames(60)
		var ft := []
		var last := Time.get_ticks_usec()
		for f in 900:
			await get_tree().process_frame
			var now := Time.get_ticks_usec()
			ft.append((now - last) / 1000.0)
			last = now
		ft.sort()
		var mean := 0.0
		for v in ft:
			mean += v
		mean /= ft.size()
		notes.append("perf_%s\tframe mean %.3f ms, median %.3f ms, p99 %.3f ms" % [sc[0], mean, ft[ft.size() / 2], ft[int(ft.size() * 0.99)]])

	# --- per-object tint cost: 500 cubes with vs without the instance uniforms (frame time, twice each)
	v_shown = 0.0; sigma = 0.0; crt_on = false
	for variant in [true, false, true, false]:
		set_stress(true, variant)
		await frames(60)
		var ft2 := []
		var last2 := Time.get_ticks_usec()
		for f in 600:
			await get_tree().process_frame
			var now2 := Time.get_ticks_usec()
			ft2.append((now2 - last2) / 1000.0)
			last2 = now2
		ft2.sort()
		notes.append("tint_cost_%s\tmedian frame %.3f ms (500 cubes)" % ["no_instance_uniforms" if variant else "instance_uniforms_w0.25", ft2[ft2.size() / 2]])
	set_stress(false, false)

	log.store_line("")
	for n in notes:
		log.store_line("note\t" + n)
		print(n)
	log.close()
	print("CAPTURE DONE -> ", dir)
	get_tree().quit()


# ---------------------------------------------------------------- scripted perf run (Steam Deck)
# AC-31: 1280x800, Dusk, YAK LOCKED (vibrance 1.0 + blur), CRT on, wobble on, profiled for --secs.
# Logs wall-clock frame time and per-viewport GPU time every frame. "post + upscale + CRT" is
# blur + post + out. Then the per-object tint A/B (500 cubes, land vs land_notint) on world GPU time.
# Writes perf_<stamp>_taps<N>_lights<N>.tsv (+ _frames.tsv, _frame.png) to --out, else next to the
# exported binary, else user://.

static func stats(a: Array) -> Dictionary:
	var s := a.duplicate()
	s.sort()
	var n := s.size()
	if n == 0:
		return {"n": 0, "mean": 0.0, "med": 0.0, "p95": 0.0, "p99": 0.0, "max": 0.0, "zeros": 0}
	var sum := 0.0
	var zeros := 0
	for v in s:
		sum += v
		if v <= 0.0:
			zeros += 1
	return {"n": n, "mean": sum / n, "med": s[n / 2], "p95": s[mini(n - 1, int(n * 0.95))],
		"p99": s[mini(n - 1, int(n * 0.99))], "max": s[n - 1], "zeros": zeros}


func stat_line(label: String, a: Array) -> String:
	var s := stats(a)
	return "stat\t%s\t%d\t%.3f\t%.3f\t%.3f\t%.3f\t%.3f\t%d" % [label, s.n, s.mean, s.med, s.p95, s.p99, s.max, s.zeros]


func gpu_ms(vp: Viewport) -> float:
	return RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid())


# Samples every frame for `secs` seconds. Returns {"wall": [...], "world": [...], ...}.
# With clock_from >= 0, the clock moves from clock_from to clock_to across the sample (sky uniforms change every frame).
func sample(secs: float, clock_from := -1.0, clock_to := -1.0) -> Dictionary:
	var vps := {"world": world_vp, "blur": blur_vp, "post": post_vp, "out": out_vp, "root": get_tree().root}
	var d := {"wall": [], "post_upscale_crt": []}
	for k in vps:
		d[k] = []
	var t0 := Time.get_ticks_usec()
	var last := t0
	while Time.get_ticks_usec() - t0 < int(secs * 1000000.0):
		if clock_from >= 0.0:
			t = lerpf(clock_from, clock_to, (Time.get_ticks_usec() - t0) / (secs * 1000000.0))
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		d.wall.append((now - last) / 1000.0)
		last = now
		for k in vps:
			d[k].append(gpu_ms(vps[k]))
		d.post_upscale_crt.append(d.blur[-1] + d.post[-1] + d.out[-1])
	return d


func run_perf() -> void:
	var dir := evidence_dir
	if dir == "":
		dir = OS.get_executable_path().get_base_dir() if OS.has_feature("template") else ProjectSettings.globalize_path("user://")
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp := Time.get_datetime_string_from_system().replace("-", "").replace(":", "").replace("T", "-")
	var base := dir.path_join("perf_%s_taps%d_lights%d" % [stamp, perf_taps, perf_lights])
	var log := FileAccess.open(base + ".tsv", FileAccess.WRITE)
	if log == null:
		printerr("PERF: cannot write ", base, ".tsv (", FileAccess.get_open_error(), ")")
		get_tree().quit(1)
		return
	print("PERF: running, results -> ", base, ".tsv (about ", int(perf_secs + 120.0), " s)")

	# --- AC-31 scene: home-pond stand-in at Dusk, YAK LOCKED, CRT on, wobble on
	t = 20.5  # mid-Dusk: dusk_start_hour 19 -> night_start_hour 21
	brightness = 1.0; crt_on = true; wobble_on = true; dither_on = true
	yak = true; v_target = 1.0; v_shown = 1.0; sigma = 1.0
	cam_pos = Vector3(0, EYE, 0); yaw = 0.0; pitch = -0.05
	blur_mat.set_shader_parameter("blur_taps", perf_taps)
	post_mat.set_shader_parameter("blur_taps", perf_taps)
	# Ember glows (rule 3's max_local_lights), all in view; rule 17 step 2 runs with --lights=2
	var lights := Node3D.new()
	world_vp.add_child(lights)
	var spots := [Vector3(3, 1.0, -3.5), Vector3(-2, 1.5, -6), Vector3(5, 2.0, -9), Vector3(-6, 2.0, -12)]
	for i in clampi(perf_lights, 0, spots.size()):
		var om := OmniLight3D.new()
		om.position = spots[i]
		om.omni_range = 6.0
		om.light_energy = 1.5
		om.light_specular = 0.0
		om.shadow_enabled = false
		om.light_color = Color.html(PALETTE["Ember"])
		lights.add_child(om)
	# ADR-0001 condition 3: max_casters (128) wedges, drawn in the water shader. The 6 trees plus
	# synthetic casters (wedges only, no meshes) spread across the view, placed deterministically.
	perf_casters.clear()
	for i in maxi(0, perf_wedges - trees.size()):
		var z := -6.0 - 54.0 * fmod(i * 0.618034, 1.0)
		var ang := deg_to_rad(-45.0 + 75.0 * fmod(i * 0.754878, 1.0))
		perf_casters.append({"c": Vector2(-z * tan(ang), z), "h": 3.0 + 5.0 * fmod(i * 0.381966, 1.0), "cw": 1.5 + 1.5 * fmod(i * 0.569840, 1.0)})
	# ADR-0001 Risks: sky radiance at its minimum size
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	# ADR-0001 condition 2: every world mesh on the tint-capable land shader with its instance uniforms live (tint_w 0)
	var n_tint := 0
	var n_other := 0
	var stack: Array = [world_vp]
	while stack.size() > 0:
		var nd: Node = stack.pop_back()
		stack.append_array(nd.get_children())
		if nd is MeshInstance3D and nd.visible:
			var mat := (nd as MeshInstance3D).material_override as ShaderMaterial
			if mat and mat.shader == land_shader:
				nd.set_instance_shader_parameter("tint_colour", Color.html(CREAM))
				nd.set_instance_shader_parameter("tint_w", 0.0)
				n_tint += 1
			else:
				n_other += 1
	update_world()
	var ae := sun_az_el(t)
	var on_screen := 0
	for tr in trees + perf_casters:
		var q := wedge(tr.c, tr.h, tr.cw, ae.x, ae.y)
		for p in q:
			if cam.is_position_in_frustum(Vector3(p.x, 0.02, p.y)):
				on_screen += 1
				break

	var head := []
	head.append("date\t%s" % Time.get_datetime_string_from_system())
	head.append("godot\t%s (%s build)" % [Engine.get_version_info().string, "debug" if OS.is_debug_build() else "release"])
	head.append("os\t%s / %s" % [OS.get_name(), OS.get_distribution_name()])
	head.append("cpu\t%s" % OS.get_processor_name())
	head.append("gpu\t%s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	head.append("driver\t%s, API %s, method %s" % [RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_video_adapter_api_version(), RenderingServer.get_current_rendering_method()])
	head.append("window\t%dx%d (screen %dx%d @ %.1f Hz, vsync mode %d)" % [get_window().size.x, get_window().size.y,
		DisplayServer.screen_get_size().x, DisplayServer.screen_get_size().y, DisplayServer.screen_get_refresh_rate(), DisplayServer.window_get_vsync_mode()])
	head.append("frame\tout %dx%d, internal %dx%d" % [out_size.x, out_size.y, w_int, H_INT])
	head.append("settings\ttime %.2f (Dusk), Brightness %.1f, vibrance %.1f, YAK blur on (blur_px %.1f), yak_blur_taps %d, CRT %s, wobble %s, dither %s, local lights %d" % [
		t, brightness, v_shown, 2.0 * sigma, perf_taps, crt_on, wobble_on, dither_on, lights.get_child_count()])
	head.append("shade\tin the water shader (ADR-0001 Decision 5): %d wedges sent, %d with a corner in view (6 trees + %d mesh-less casters)" % [wedges_drawn, on_screen, perf_casters.size()])
	head.append("tint\t%d visible world meshes on land.gdshader with instance uniforms set (tint_w 0); %d others (water plane)" % [n_tint, n_other])
	head.append("sky\tradiance_size %d (Sky.RADIANCE_SIZE_32 = %d)" % [sky.radiance_size, Sky.RADIANCE_SIZE_32])
	head.append("hud\tdebug HUD hidden during the AC-31 sample, so out = upscale + CRT; shown only in the hud_on segment")
	head.append("args\t%s" % " ".join(OS.get_cmdline_user_args()))
	for h in head:
		log.store_line("info\t" + h)
		print(h)

	# warm-up: shader/pipeline compiles and the first GPU timestamps. The proof frame keeps the HUD.
	await frames(10)
	var img := await grab(out_vp)
	img.save_png(base + "_frame.png")
	plate.visible = false
	await sample(10.0)

	# --- AC-31 run (HUD hidden)
	var d := await sample(perf_secs)
	log.store_line("")
	log.store_line("stat\tmetric (ms)\tframes\tmean\tmedian\tp95\tp99\tmax\tzero_samples")
	for k in ["wall", "world", "blur", "post", "out", "post_upscale_crt", "root"]:
		log.store_line(stat_line("ac31_" + k + ("_frame" if k == "wall" else "_gpu"), d[k]))
	var wall := stats(d.wall)
	var puc := stats(d.post_upscale_crt)
	var world := stats(d.world)
	var timer_ok: bool = world.n > 0 and world.zeros < world.n / 10 and world.mean > 0.0
	log.store_line("")
	log.store_line("result\tgpu_timers_return_numbers\t%s\t(world viewport: %d of %d samples are 0, mean %.3f ms)" % ["YES" if timer_ok else "NO", world.zeros, world.n, world.mean])
	log.store_line("result\tac31_frame_p99_le_16.67ms\t%s\t(p99 %.3f ms over %d frames, %.1f s)" % ["PASS" if wall.p99 <= 16.67 else "FAIL", wall.p99, wall.n, perf_secs])
	log.store_line("result\tac31_post_upscale_crt_mean_le_1.0ms\t%s\t(mean %.3f ms = blur + post + out GPU)" % ["NOT MEASURED" if not timer_ok else ("PASS" if puc.mean <= 1.0 else "FAIL"), puc.mean])
	# ADR-0001 condition 1a (interim, platform decision 2026-12-14 P3): the p99 line above, at out 1920x1080
	# on the owner's M3 Pro with vsync off and max_casters wedges on screen. These lines record those terms.
	var vs := DisplayServer.window_get_vsync_mode()
	log.store_line("result\tc1a_out_is_1920x1080\t%s\t(out %dx%d, internal %dx%d)" % ["YES" if out_size == Vector2i(1920, 1080) else "NO", out_size.x, out_size.y, w_int, H_INT])
	log.store_line("result\tc1a_vsync_off\t%s\t(vsync mode %d; 0 = disabled)" % ["YES" if vs == DisplayServer.VSYNC_DISABLED else "NO", vs])
	log.store_line("result\tc1a_max_casters_wedges_in_view\t%s\t(%d of %d wedges sent have a corner in view; condition needs %d)" % ["YES" if on_screen >= MAX_CASTERS else "NO", on_screen, wedges_drawn, MAX_CASTERS])
	log.store_line("result\tc1b_owed\tthe post_upscale_crt GPU line needs Vulkan GPU timers on a GTX 1060-class Windows PC; on Metal it reads NOT MEASURED")
	var raw := FileAccess.open(base + "_frames.tsv", FileAccess.WRITE)
	if raw:
		raw.store_line("frame\twall_ms\tworld_gpu\tblur_gpu\tpost_gpu\tout_gpu\troot_gpu")
		for i in d.wall.size():
			raw.store_line("%d\t%.4f\t%.4f\t%.4f\t%.4f\t%.4f\t%.4f" % [i, d.wall[i], d.world[i], d.blur[i], d.post[i], d.out[i], d.root[i]])
		raw.close()

	# --- reference: the same scene with the debug HUD shown (15 s)
	log.store_line("")
	plate.visible = true
	await sample(2.0)
	var dh := await sample(15.0)
	for k in ["wall", "out", "post_upscale_crt"]:
		log.store_line(stat_line("hud_on_" + k + ("_frame" if k == "wall" else "_gpu"), dh[k]))
	plate.visible = false

	# --- ADR-0001 Risks: sky radiance while the clock moves the sky uniforms every frame (19:00 -> 21:00 over 15 s)
	log.store_line("")
	var dc := await sample(15.0, 19.0, 21.0)
	t = 20.5
	for k in ["wall", "world"]:
		log.store_line(stat_line("sky_clock_" + k + ("_frame" if k == "wall" else "_gpu"), dc[k]))
	log.store_line("result\tsky_clock_world_gpu_vs_static\t%+.3f ms\t(moving clock %.3f ms vs AC-31 static %.3f ms, world GPU mean)" % [stats(dc.world).mean - world.mean, stats(dc.world).mean, world.mean])

	# --- per-object tint cost: 500 cubes, land_notint vs instance-uniform tint (w 0.25), world GPU time
	log.store_line("")
	var tint_mean := {"none": [], "notint": [], "tint": []}
	var tint_med := {"none": [], "notint": [], "tint": []}
	var tint_p99 := {"none": [], "notint": [], "tint": []}
	for variant in ["none", "notint", "tint", "notint", "tint"]:
		set_stress(variant != "none", variant == "notint")
		await frames(10)
		await sample(3.0)
		var td := await sample(10.0)
		log.store_line(stat_line("tint_%s_world_gpu" % variant, td.world))
		log.store_line(stat_line("tint_%s_frame" % variant, td.wall))
		tint_mean[variant].append(stats(td.world).mean)
		tint_med[variant].append(stats(td.wall).med)
		tint_p99[variant].append(stats(td.wall).p99)
	set_stress(false, false)
	var mean_of := func(a: Array) -> float:
		var s := 0.0
		for v in a:
			s += v
		return s / maxf(1.0, a.size())
	var nt: float = mean_of.call(tint_mean.notint)
	var ti: float = mean_of.call(tint_mean.tint)
	log.store_line("result\ttint_cost_500_cubes_world_gpu\t%+.3f ms\t(tint %.3f ms vs land_notint %.3f ms; no cubes %.3f ms)%s" % [ti - nt, ti, nt, mean_of.call(tint_mean.none), "" if timer_ok else "  GPU timers read 0: NOT MEASURED"])
	var md: float = mean_of.call(tint_med.tint) - mean_of.call(tint_med.notint)
	var pd: float = mean_of.call(tint_p99.tint) - mean_of.call(tint_p99.notint)
	log.store_line("result\ttint_cost_500_cubes_frame\tmedian %+.3f ms, p99 %+.3f ms\t(tint minus land_notint, wall-clock, mean of 2 runs each)" % [md, pd])
	log.close()

	var f := FileAccess.open(base + ".tsv", FileAccess.READ)
	for line in f.get_as_text().split("\n"):
		if line.begins_with("result") or line.begins_with("stat\tac31_wall") or line.begins_with("stat\tac31_post_upscale"):
			print(line)
	print("PERF DONE -> ", base, ".tsv")
	get_tree().quit()


# ---------------------------------------------------------------- ADR-0001 condition 4: off-axis fog at casting range
# Godot's depth fog is not view depth (oq2c), so a surface at cast_max_m near the frame edge may get f > 0.
# This puts small camera-facing cards at the camera distance of water at cast_max_m, hypot(29.9, EYE), on the
# rays through the frame's left and right edge pixels, its four corner pixels and its centre, then reads f on
# the world viewport (before the post pass, so no dither, Brightness or vibrance). Two cards per point:
#   lit   - Lit Water under the Sunset key: the literal check, but 8-bit only resolves f to f_res (logged)
#   probe - a black card with the fog colour forced to white: what reads back is f itself, resolved to
#           about 0.0003 by the steep foot of the sRGB curve
# Control cards past fog_start_m (40, 60, 100, 150 m) must read f > 0 on both cards, so a pass is not vacuous.
# Writes fog_check.tsv and the world images to --out (else user://).
const CAST_MAX_M := 29.9
const FOG_START_M := 32.0
const FOG_END_M := 180.0


static func lin_of(c: Color) -> Color:
	return c.srgb_to_linear()


func run_fog_check() -> void:
	var dir := evidence_dir if evidence_dir != "" else ProjectSettings.globalize_path("user://")
	DirAccess.make_dir_recursive_absolute(dir)
	var log := FileAccess.open(dir.path_join("fog_check.tsv"), FileAccess.WRITE)
	if log == null:
		printerr("FOG: cannot write ", dir, " (", FileAccess.get_open_error(), ")")
		get_tree().quit(1)
		return
	var d_cast := sqrt(CAST_MAX_M * CAST_MAX_M + EYE * EYE)
	var head := [
		"date\t%s" % Time.get_datetime_string_from_system(),
		"godot\t%s" % Engine.get_version_info().string,
		"gpu\t%s / %s, driver %s, method %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_driver_name(), RenderingServer.get_current_rendering_method()],
		"fog\tmode %d (depth = %d), begin %.1f m, end %.1f m, curve %.2f, density %.2f, sky_affect %.2f" % [env.fog_mode, Environment.FOG_MODE_DEPTH, env.fog_depth_begin, env.fog_depth_end, env.fog_depth_curve, env.fog_density, env.fog_sky_affect],
		"camera\tfov %.1f (keep %s), eye %.2f m, pitch %.3f rad" % [cam.fov, "height" if cam.keep_aspect == Camera3D.KEEP_HEIGHT else "width", EYE, -0.05],
		"cast\tcast_max_m %.1f -> camera distance of water at that range %.3f m (hypot with eye height)" % [CAST_MAX_M, d_cast],
		"read\tworld viewport (W_int x 270, before post), 3x3 pixels around each point, worst f kept",
	]
	for h in head:
		log.store_line("info\t" + h)
		print(h)
	log.store_line("")
	log.store_line("set\tsize\tw_int\tpoint\tpx\tpy\toff_axis_deg\tdist_m\tcard\tgot\twant\tf\tf_res\tsmoothstep_pred\tlinear_pred\tpass")

	tree_root.visible = false
	tint_cube.visible = false
	water_mi.visible = false
	shade_mi.visible = false
	t = 20.9833  # Sunset, the AC-12 worst case
	brightness = 1.0; crt_on = false; v_shown = 0.0; sigma = 0.0
	cam_pos = Vector3(0, EYE, 0); yaw = 0.0; pitch = -0.05
	var k := key_blend(t)
	var wl: Vector3 = k.wl
	var lit_lin := lin_of(Color.html(PALETTE["Lit Water"]))
	var lit_want := Color(minf(1.0, lit_lin.r * wl.x), minf(1.0, lit_lin.g * wl.y), minf(1.0, lit_lin.b * wl.z))
	var fog_lin: Color = k.hz

	var all_lit := true
	var all_probe := true
	var all_ctl := true
	var worst_f := 0.0
	var worst_res := 0.0
	for sz in [Vector2i(1280, 800), Vector2i(1920, 1080)]:
		set_out_size(sz)
		var W := w_int
		var pts := [
			["edge_left", Vector2i(0, 135), d_cast], ["edge_right", Vector2i(W - 1, 135), d_cast],
			["corner_tl", Vector2i(0, 0), d_cast], ["corner_tr", Vector2i(W - 1, 0), d_cast],
			["corner_bl", Vector2i(0, H_INT - 1), d_cast], ["corner_br", Vector2i(W - 1, H_INT - 1), d_cast],
			["centre", Vector2i(W / 2, 135), d_cast],
			["ctl_centre_40m", Vector2i(W / 2, 60), 40.0], ["ctl_centre_100m", Vector2i(W / 2, 210), 100.0],
			["ctl_right_60m", Vector2i(W - 1, 60), 60.0], ["ctl_left_150m", Vector2i(0, 210), 150.0],
		]
		for card in ["lit", "probe"]:
			fog_override = Color(1, 1, 1, 1) if card == "probe" else Color(0, 0, 0, 0)
			var mat := water_material("#000000" if card == "probe" else PALETTE["Lit Water"])
			mat.set_shader_parameter("water_light", Vector3(1, 1, 1) if card == "probe" else wl)
			update_world()
			var root := Node3D.new()
			world_vp.add_child(root)
			var placed := []
			for p in pts:
				var sp := Vector2(p[1]) + Vector2(0.5, 0.5)
				var ray := cam.project_ray_normal(sp)
				var pos := cam.project_ray_origin(sp) + ray * float(p[2])
				var q := QuadMesh.new()
				q.size = Vector2.ONE * float(p[2]) * 0.03  # about 6 internal pixels across
				var mi := add_mesh(root, q, mat, pos)
				mi.look_at(cam.global_position, Vector3.UP)
				placed.append([p, rad_to_deg(ray.angle_to(-cam.global_basis.z))])
			var img := await grab(world_vp)
			img.save_png(dir.path_join("c4_%s_%dx%d_world.png" % [card, sz.x, sz.y]))
			for e in placed:
				var p: Array = e[0]
				var px: Vector2i = p[1]
				var dist: float = p[2]
				var f := -1.0
				var got := Color()
				for oy in [-1, 0, 1]:
					for ox in [-1, 0, 1]:
						var x: int = px.x + ox
						var y: int = px.y + oy
						if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
							continue
						var c := img.get_pixel(x, y)
						var cl := lin_of(c)
						var fc := 0.0
						if card == "probe":
							fc = maxf(cl.r, maxf(cl.g, cl.b))
						else:
							# the channel where fog and Lit Water differ most
							var best := 0
							var dv := [fog_lin.r - lit_want.r, fog_lin.g - lit_want.g, fog_lin.b - lit_want.b]
							for ch in 3:
								if absf(dv[ch]) > absf(dv[best]):
									best = ch
							var gv := [cl.r, cl.g, cl.b]
							var wv := [lit_want.r, lit_want.g, lit_want.b]
							fc = (gv[best] - wv[best]) / dv[best]
						if fc > f:
							f = fc
							got = c
				# one 8-bit step at the expected value, expressed in f
				var res := 0.0
				if card == "probe":
					res = lin_of(Color(1.0 / 255.0, 0, 0)).r
				else:
					var we := lit_want.linear_to_srgb()
					var fe := fog_lin.linear_to_srgb()
					var dsr := maxf(absf(fe.r - we.r), maxf(absf(fe.g - we.g), absf(fe.b - we.b)))
					res = (1.0 / 255.0) / maxf(dsr, 1e-6)
				var u := clampf((dist - FOG_START_M) / (FOG_END_M - FOG_START_M), 0.0, 1.0)
				var ss := u * u * (3.0 - 2.0 * u)
				var is_ctl := String(p[0]).begins_with("ctl")
				var ok := false
				if is_ctl:
					ok = f > res
					all_ctl = all_ctl and ok
				elif card == "probe":
					ok = got.r8 == 0 and got.g8 == 0 and got.b8 == 0
					all_probe = all_probe and ok
					worst_f = maxf(worst_f, f)
				else:
					ok = f <= res
					all_lit = all_lit and ok
					worst_res = maxf(worst_res, res)
				var want_hex := "000000" if card == "probe" else lit_want.linear_to_srgb().to_html(false)
				log.store_line("c4\t%dx%d\t%d\t%s\t%d\t%d\t%.1f\t%.3f\t%s\t%s\t%s\t%.5f\t%.5f\t%.4f\t%.4f\t%s" % [sz.x, sz.y, W, p[0], px.x, px.y, e[1], dist, card,
					got.to_html(false), want_hex, f, res, ss, u, ("FOG SEEN" if ok else "NO FOG SEEN") if is_ctl else ("PASS" if ok else "FAIL")])
			root.queue_free()
			await frames(2)
	fog_override = Color(0, 0, 0, 0)

	log.store_line("")
	var lines := [
		"result\tc4_probe_f0_at_cast_range\t%s\t(black card under white fog reads 0/255 at every edge, corner and centre point, both sizes; worst f %.5f; resolution about %.5f)" % ["PASS" if all_probe else "FAIL", worst_f, lin_of(Color(1.0 / 255.0, 0, 0)).r],
		"result\tc4_lit_water_f0_at_cast_range\t%s\t(Lit Water under the Sunset key within one 8-bit step of unfogged; one step is f %.4f)" % ["PASS" if all_lit else "FAIL", worst_res],
		"result\tc4_controls_show_fog\t%s\t(cards at 40, 60, 100 and 150 m read f > one 8-bit step on both cards, so the method sees fog)" % ["YES" if all_ctl else "NO"],
	]
	for l in lines:
		log.store_line(l)
		print(l)
	log.close()
	print("FOG CHECK DONE -> ", dir.path_join("fog_check.tsv"))
	get_tree().quit()
