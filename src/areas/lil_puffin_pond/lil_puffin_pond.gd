extends AreaRoot
## Lil' Puffin' Pond — greybox (pre-alpha). The home pond: the shack (bed, fridge, Drop Box,
## dresser), the dock (Cooler, The Guy & Jimmy stand-in, kayak berth, ladder) and a ring of trees
## whose shade falls on the water. Geometry is built in code; materials come from RetroFrame in bind.

const GROUND := Color("#4f6b3a")
const SAND := Color("#b8a676")
const WOOD := Color("#7a5a3a")
const DARK_WOOD := Color("#4a3624")
const ROOF := Color("#3f6b4a")
const TRUNK := Color("#5a4632")
const PINE := Color("#2f5a3a")
const BIRCH := Color("#e8e2d0")

var _paint: Array = []        # [GeometryInstance3D, Color]
var _water: MeshInstance3D
var _berth_kayak: Node3D


func _init() -> void:
	area_id = &"lil_puffin_pond"
	pond_id = &"lil_puffin_pond"
	water_height_m = 0.0
	pond_north_deg = 0.0
	water_rect = Rect2(-35.0, -75.0, 70.0, 70.0)
	_build_water()
	_build_land()
	_build_shack()
	_build_dock()
	_build_trees()


func bind(services: Services) -> void:
	for pair: Array in _paint:
		(pair[0] as GeometryInstance3D).material_override = services.frame.make_land_material(pair[1])
	_water.material_override = services.frame.make_water_material()
	services.events.player_state_changed.connect(_on_player_state_changed)
	super.bind(services)


func _on_player_state_changed(_player: int, state: StringName) -> void:
	_berth_kayak.visible = state != &"kayak" and state != &"boarding"


# --- builders --------------------------------------------------------------------------

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, colour: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	_paint.append([mi, colour])
	return mi


func _box(size: Vector3, center: Vector3, colour: Color, layer: int = CollisionLayers.SOLID, parent: Node3D = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = center
	body.collision_layer = layer
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	var bm := BoxMesh.new()
	bm.size = size
	_mesh(body, bm, Vector3.ZERO, colour)
	(parent if parent != null else self).add_child(body)
	return body


func _interactable(id: StringName, kind: StringName, size: Vector3, center: Vector3, colour: Color, solid: bool = true) -> Interactable:
	var it := Interactable.new()
	it.id = id
	it.owner_kind = kind
	it.position = center
	it.collision_layer = CollisionLayers.INTERACTABLE | (CollisionLayers.SOLID if solid else 0)
	it.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	it.add_child(cs)
	var bm := BoxMesh.new()
	bm.size = size
	_mesh(it, bm, Vector3.ZERO, colour)
	add_child(it)
	return it


func _marker(n: String, pos: Vector3, face_deg: float) -> Marker3D:
	var m := Marker3D.new()
	m.name = n
	m.position = pos
	m.rotation.y = deg_to_rad(face_deg)
	add_child(m)
	return m


func _build_water() -> void:
	_water = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(360, 360)
	pm.subdivide_width = 8
	pm.subdivide_depth = 8
	_water.mesh = pm
	_water.position = Vector3(0, 0, -40)
	_water.add_to_group(&"retro_no_tint")
	add_child(_water)


func _build_land() -> void:
	var top := 0.5
	var depth := 4.0
	var y := top - depth * 0.5
	_box(Vector3(360, depth, 180), Vector3(0, y, -5 + 90), GROUND)          # south (home side)
	_box(Vector3(360, depth, 140), Vector3(0, y, -75 - 70), GROUND)         # north
	_box(Vector3(145, depth, 70), Vector3(-35 - 72.5, y, -40), GROUND)      # west
	_box(Vector3(145, depth, 70), Vector3(35 + 72.5, y, -40), GROUND)       # east
	# A sandy front beach either side of the dock.
	var sand := BoxMesh.new()
	sand.size = Vector3(16, 0.04, 4)
	_mesh(self, sand, Vector3(-11, top + 0.02, -3), SAND)
	_mesh(self, sand, Vector3(11, top + 0.02, -3), SAND)
	# Rocks on the banks.
	for r: Vector3 in [Vector3(-30, 0.9, -2), Vector3(26, 0.8, -78), Vector3(-37, 0.8, -60), Vector3(37, 0.9, -30)]:
		_box(Vector3(2.2, 1.6, 1.8), r, Color("#6e6e66"))


func _build_shack() -> void:
	var cx := 0.0
	var cz := 10.0
	var h := 3.0
	var floor_y := 0.5
	var wall_y := floor_y + h * 0.5
	var t := 0.25
	# Back (south), sides.
	_box(Vector3(10, h, t), Vector3(cx, wall_y, cz + 4), DARK_WOOD)
	_box(Vector3(t, h, 8), Vector3(cx - 5, wall_y, cz), DARK_WOOD)
	_box(Vector3(t, h, 8), Vector3(cx + 5, wall_y, cz), DARK_WOOD)
	# Front (north) with a door gap at x -0.8..0.8.
	_box(Vector3(4.2, h, t), Vector3(cx - 2.9, wall_y, cz - 4), DARK_WOOD)
	_box(Vector3(4.2, h, t), Vector3(cx + 2.9, wall_y, cz - 4), DARK_WOOD)
	_box(Vector3(1.6, 0.8, t), Vector3(cx, floor_y + h - 0.4, cz - 4), DARK_WOOD)
	# Floor boards and the green tin roof.
	var fl := BoxMesh.new()
	fl.size = Vector3(9.8, 0.04, 7.8)
	_mesh(self, fl, Vector3(cx, floor_y + 0.02, cz), WOOD)
	_box(Vector3(11, 0.3, 9.2), Vector3(cx, floor_y + h + 0.15, cz), ROOF)
	# Porch.
	var porch := BoxMesh.new()
	porch.size = Vector3(10, 0.04, 2.5)
	_mesh(self, porch, Vector3(cx, floor_y + 0.03, cz - 5.3), WOOD)
	# Interactables inside.
	_interactable(&"bed", &"bed", Vector3(1.2, 0.55, 2.1), Vector3(cx - 3.8, floor_y + 0.275, cz + 2.7), Color("#8a3a3a"))
	_interactable(&"fridge", &"fridge", Vector3(0.8, 1.8, 0.7), Vector3(cx + 4.4, floor_y + 0.9, cz + 3.4), Color("#c8ccc4"))
	_interactable(&"drop_box", &"drop_box", Vector3(0.9, 0.9, 0.6), Vector3(cx + 4.3, floor_y + 0.45, cz - 2.6), Color("#2f4f7a"))
	_box(Vector3(1.4, 1.1, 0.6), Vector3(cx - 4.3, floor_y + 0.55, cz - 2.4), WOOD)   # dresser
	_box(Vector3(0.9, 0.9, 0.9), Vector3(cx + 0.0, floor_y + 0.45, cz + 3.3), Color("#2a2a2a"))   # woodstove
	bed_point = _marker("BedPoint", Vector3(cx - 3.8, floor_y + 0.6, cz + 2.7), 0.0)
	var bedside := _marker("Bedside0", Vector3(cx - 2.4, floor_y + 0.05, cz + 2.4), -90.0)
	bedside_points = [bedside]
	lie_points = [bed_point]
	join_point = _marker("JoinPoint", Vector3(cx, floor_y + 0.05, cz - 7), 0.0)


func _build_dock() -> void:
	var top := 0.5
	# Deck from the shore (z -5) out to z -17, supported to the pond floor.
	_box(Vector3(2.4, 2.5, 13.0), Vector3(0, top - 1.25, -11.5), WOOD)
	_interactable(&"cooler", &"cooler", Vector3(0.7, 0.45, 0.45), Vector3(-0.75, top + 0.225, -8.0), Color("#3a7ac8"))
	_interactable(&"dock_stand", &"dock_stand", Vector3(0.5, 1.5, 0.3), Vector3(0.9, top + 0.75, -6.2), Color("#c8a23a"))
	# Ladder faces, reachable from the kayak (not solid).
	_interactable(&"ladder_end", &"ladder", Vector3(2.4, 1.0, 0.3), Vector3(0, 0.1, -18.15), Color("#5a4028"), false)
	_interactable(&"ladder_east", &"ladder", Vector3(0.3, 1.0, 4.0), Vector3(1.35, 0.1, -14.0), Color("#5a4028"), false)
	# The rental kayak at its berth.
	var berth_kayak := _interactable(&"kayak", &"kayak", Vector3(0.7, 0.35, 3.0), Vector3(2.2, 0.1, -10.5), Color("#d8a23a"), false)
	_berth_kayak = berth_kayak
	berths = [_marker("Berth0", Vector3(2.2, 0.0, -10.5), 0.0)]
	launch_point = _marker("LaunchPoint", Vector3(3.2, 0.0, -14.5), 0.0)
	disembark_point = _marker("DisembarkPoint", Vector3(0, top + 0.05, -15.5), 180.0)


func _build_trees() -> void:
	var casters_out: Array[ShadeCaster] = []
	var spots: Array[Vector3] = []
	for z in range(-70, -8, 9):
		spots.append(Vector3(-39.0 + (z % 3), 0.5, float(z)))
		spots.append(Vector3(39.0 - (z % 2), 0.5, float(z) + 4.0))
	for x in range(-30, 34, 10):
		spots.append(Vector3(float(x), 0.5, -79.0 - (x % 3)))
	spots.append_array([Vector3(-14, 0.5, 2), Vector3(13, 0.5, 1.5), Vector3(-24, 0.5, 4), Vector3(22, 0.5, 5)])
	var i := 0
	for s in spots:
		i += 1
		var birch := i % 4 == 0
		var height := 9.0 + float((i * 37) % 7)
		var tree := ShadeCaster.new()
		tree.height_m = height
		tree.radius_m = 2.2 if not birch else 1.6
		tree.position = s
		add_child(tree)
		casters_out.append(tree)
		var trunk_body := StaticBody3D.new()
		trunk_body.collision_layer = CollisionLayers.SOLID | CollisionLayers.CAST_BLOCKING
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.35
		cyl.height = height
		cs.shape = cyl
		cs.position.y = height * 0.5
		trunk_body.add_child(cs)
		tree.add_child(trunk_body)
		var tm := CylinderMesh.new()
		tm.top_radius = 0.2
		tm.bottom_radius = 0.35
		tm.height = height * 0.45
		tm.radial_segments = 6
		_mesh(tree, tm, Vector3(0, height * 0.225, 0), BIRCH if birch else TRUNK)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0 if not birch else tree.radius_m * 0.6
		cone.bottom_radius = tree.radius_m
		cone.height = height * 0.75
		cone.radial_segments = 7
		_mesh(tree, cone, Vector3(0, height * 0.6, 0), PINE if not birch else Color("#6a9a4a"))
	casters = casters_out
