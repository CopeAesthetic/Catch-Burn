class_name PondLevel
extends AreaRoot
## A pond level built in code from Pond & Area Travel's data (rule 1): the shared shack behind its
## door, the dock with its Cooler and Tackle Box, and the pond outside. Every pond has the same shack
## and dock at the same place (rule 2), so changing pond never moves a player standing in the shack.
## Geometry is built in [method build]; materials come from RetroFrame in bind.
## Lil' Puffin' Pond is the North East home level with its original palette and size.

const WOOD := Color("#7a5a3a")
const DARK_WOOD := Color("#4a3624")
const DOOR := Color("#a8603a")
const ROOF := Color("#3f6b4a")
const BIRCH := Color("#e8e2d0")

var _pal: Dictionary = {}
var _w: float = 70.0          # water width (x), metres
var _d: float = 70.0          # water depth (z), metres, from the shore line at z = -5
var _seed: int = 1
var _paint: Array = []        # [GeometryInstance3D, Color]
var _water: MeshInstance3D
var _berth_kayak: Node3D


## Builds the level. [param def]: {level_id, pond, palette {ground, tree, trunk, sand, rock,
## style}, water_w, water_d, seed}.
func build(def: Dictionary) -> void:
	area_id = StringName(String(def.get("level_id", def["pond"])))
	pond_id = StringName(String(def["pond"]))
	_pal = def.get("palette", {})
	_w = float(def.get("water_w", 70.0))
	_d = float(def.get("water_d", 70.0))
	_seed = int(def.get("seed", 1))
	water_height_m = 0.0
	pond_north_deg = 0.0
	water_rect = Rect2(-_w * 0.5, -5.0 - _d, _w, _d)
	_build_water()
	_build_land()
	_build_shack()
	_build_dock()
	_build_edge_walls()
	_build_trees()


func _c(key: String, fallback: String) -> Color:
	return Color(String(_pal.get(key, fallback)))


func bind(services: Services) -> void:
	for pair: Array in _paint:
		(pair[0] as GeometryInstance3D).material_override = services.frame.make_land_material(pair[1])
	_water.material_override = services.frame.make_water_material()
	services.events.player_state_changed.connect(_on_player_state_changed)
	super.bind(services)


func unbind() -> void:
	if _services != null and _services.events.player_state_changed.is_connected(_on_player_state_changed):
		_services.events.player_state_changed.disconnect(_on_player_state_changed)
	super.unbind()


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
	var ground := _c("ground", "#4f6b3a")
	var far := -5.0 - _d
	_box(Vector3(360, depth, 180), Vector3(0, y, -5 + 90), ground)                 # south (home side)
	_box(Vector3(360, depth, 140), Vector3(0, y, far - 70), ground)                # north
	_box(Vector3(145, depth, _d), Vector3(-_w * 0.5 - 72.5, y, -5 - _d * 0.5), ground)   # west
	_box(Vector3(145, depth, _d), Vector3(_w * 0.5 + 72.5, y, -5 - _d * 0.5), ground)    # east
	# A sandy front beach either side of the dock.
	var sand := BoxMesh.new()
	sand.size = Vector3(16, 0.04, 4)
	_mesh(self, sand, Vector3(-11, top + 0.02, -3), _c("sand", "#b8a676"))
	_mesh(self, sand, Vector3(11, top + 0.02, -3), _c("sand", "#b8a676"))
	# Rocks on the banks.
	var hw := _w * 0.5
	for r: Vector3 in [Vector3(-hw + 5, 0.9, -2), Vector3(hw - 9, 0.8, -8 - _d), Vector3(-hw - 2, 0.8, -5 - _d * 0.79), Vector3(hw + 2, 0.9, -5 - _d * 0.36)]:
		_box(Vector3(2.2, 1.6, 1.8), r, _c("rock", "#6e6e66"))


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
	# The door (rule 10): always shut, so inside and outside never show each other. E fades through it.
	_interactable(&"shack_door", &"shack_door", Vector3(1.6, 2.2, 0.12), Vector3(cx, floor_y + 1.1, cz - 4), DOOR)
	for side: float in [-1.0, 1.0]:
		var knob := BoxMesh.new()
		knob.size = Vector3(0.09, 0.09, 0.09)
		_mesh(self, knob, Vector3(cx + 0.6, floor_y + 1.05, cz - 4 + side * 0.1), Color("#d8c070"))
	door_inside = _marker("DoorInside", Vector3(cx, floor_y + 0.05, cz - 2.6), 180.0)
	door_outside = _marker("DoorOutside", Vector3(cx, floor_y + 0.05, cz - 5.4), 0.0)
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
	_interactable(&"dresser", &"dresser", Vector3(1.4, 1.1, 0.6), Vector3(cx - 4.3, floor_y + 0.55, cz - 2.4), WOOD)
	# The Map: a board on the back wall beside the stove.
	_interactable(&"map", &"map", Vector3(1.6, 1.1, 0.08), Vector3(cx + 2.2, floor_y + 1.6, cz + 3.83), Color("#d8c89a"))
	_box(Vector3(0.9, 0.9, 0.9), Vector3(cx + 0.0, floor_y + 0.45, cz + 3.3), Color("#2a2a2a"))   # woodstove
	# The Computer (FishMail) on a desk by the west wall.
	_box(Vector3(1.2, 0.75, 0.6), Vector3(cx - 4.3, floor_y + 0.375, cz + 0.2), WOOD)
	_interactable(&"computer", &"computer", Vector3(0.55, 0.45, 0.4), Vector3(cx - 4.35, floor_y + 0.75 + 0.225, cz + 0.2), Color("#d0d4cc"))
	bed_point = _marker("BedPoint", Vector3(cx - 3.8, floor_y + 0.6, cz + 2.7), 0.0)
	var bedside := _marker("Bedside0", Vector3(cx - 2.4, floor_y + 0.05, cz + 2.4), -90.0)
	bedside_points = [bedside]
	lie_points = [bed_point]
	join_point = _marker("JoinPoint", Vector3(cx, floor_y + 0.05, cz - 7), 0.0)
	_build_shack_zone(Vector3(cx, floor_y, cz), h)
	# Cosmetics' display spots: six plaques on the east wall, four photos on the back wall by the
	# bed, one set piece by the door (Cosmetics, Shack display spots; spot counts are its data).
	var east := Basis.looking_at(Vector3(1, 0, 0), Vector3.UP)    # +Z faces west, into the room
	var back := Basis.looking_at(Vector3(0, 0, 1), Vector3.UP)    # +Z faces north, into the room
	var mounts: Array = []
	for row in 2:
		for col in 3:
			mounts.append(Transform3D(east, Vector3(cx + 4.84, floor_y + 1.45 + row * 0.8, cz - 1.3 + col * 1.25)))
	var photos: Array = []
	for i in 4:
		photos.append(Transform3D(back, Vector3(cx - 3.9 + i * 0.85, floor_y + 2.05, cz + 3.84)))
	decor_spots = {"mount": mounts, "photo": photos,
		"set_piece": [Transform3D(Basis.looking_at(Vector3(0, 0, 1), Vector3.UP), Vector3(cx - 2.4, floor_y, cz - 3.3))]}


## The shack's inside as an Interior zone (Retro Rendering rule 13): from the door's mid-plane to the
## back wall, with the woodstove's glow and the lamp over the table. [param base] is the floor's centre.
func _build_shack_zone(base: Vector3, height: float) -> void:
	var zone := InteriorZone.new()
	zone.name = "ShackInterior"
	zone.profile_id = &"shack"
	zone.position = base
	zone.boxes = [AABB(Vector3(-5, -0.2, -4), Vector3(10, height + 0.2, 8))]
	add_child(zone)
	zone.lights = [
		_glow(zone, Vector3(0, 1.0, 2.4), Color("#ff8a3c"), 1.6, 7.0),      # woodstove
		_glow(zone, Vector3(0, 2.6, -0.6), Color("#ffd9a0"), 1.7, 9.0),     # ceiling lamp
	]
	interior_zones = [zone]


## A local light (Retro Rendering rule 3): no shadow, no specular, dark until the frame lights it.
func _glow(zone: InteriorZone, pos: Vector3, colour: Color, energy: float, reach: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = colour
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = false
	l.light_specular = 0.0
	l.visible = false
	zone.add_child(l)
	return l


## Player Controller rule 9: every edge that drops to the water, or leads off the walkable area, has
## an invisible wall that only the foot body meets (layer foot_wall), so a player on foot never enters
## the water or leaves the area, and the kayak and Interaction's cast pass through. The yard (the
## clearing the path crosses) runs x -16..16, z -5 (the bank) .. 18; the dock x -1.2..1.2 out to z -18.
func _build_edge_walls() -> void:
	var top := 0.5
	var h := 2.5
	var y := top + h * 0.5
	var t := 0.2
	# The dock's sides and end (the sides reach onto the bank to close the corners).
	_wall(Vector3(t, h, 13.2), Vector3(-1.2 - t * 0.5, y, -11.4))
	_wall(Vector3(t, h, 13.2), Vector3(1.2 + t * 0.5, y, -11.4))
	_wall(Vector3(2.4 + t * 2.0, h, t), Vector3(0, y, -18.0 - t * 0.5))
	# The bank either side of the dock.
	_wall(Vector3(14.8, h, t), Vector3(-8.6, y, -5.0 + t * 0.5))
	_wall(Vector3(14.8, h, t), Vector3(8.6, y, -5.0 + t * 0.5))
	# The yard's west, east and south sides.
	_wall(Vector3(t, h, 23.0), Vector3(-16.0 - t * 0.5, y, 6.5))
	_wall(Vector3(t, h, 23.0), Vector3(16.0 + t * 0.5, y, 6.5))
	_wall(Vector3(32.0 + t * 2.0, h, t), Vector3(0, y, 18.0 + t * 0.5))


## An invisible wall: collision only, on the foot_wall layer.
func _wall(size: Vector3, center: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "EdgeWall"
	body.position = center
	body.collision_layer = CollisionLayers.FOOT_WALL
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	add_child(body)


func _build_dock() -> void:
	var top := 0.5
	# Deck from the shore (z -5) out to z -17, supported to the pond floor.
	_box(Vector3(2.4, 2.5, 13.0), Vector3(0, top - 1.25, -11.5), WOOD)
	_interactable(&"cooler", &"cooler", Vector3(0.7, 0.45, 0.45), Vector3(-0.75, top + 0.225, -8.0), Color("#3a7ac8"))
	_interactable(&"tackle_box", &"tackle_box", Vector3(0.6, 0.35, 0.35), Vector3(-0.75, top + 0.175, -9.0), Color("#8a2f2f"))
	# Ladder faces, drawn only (no collision): getting out is offered by at_berth, not by aiming
	# (Interaction rule 5; Player Controller Formula 8), along the whole deck.
	dock_rect = Rect2(-1.2, -18.0, 2.4, 13.0)
	_box(Vector3(2.4, 1.0, 0.3), Vector3(0, 0.1, -18.15), Color("#5a4028"), 0)
	_box(Vector3(0.3, 1.0, 4.0), Vector3(1.35, 0.1, -14.0), Color("#5a4028"), 0)
	# The rental kayak at its berth.
	var berth_kayak := _interactable(&"kayak", &"kayak", Vector3(0.7, 0.35, 3.0), Vector3(2.2, 0.1, -10.5), Color("#d8a23a"), false)
	_berth_kayak = berth_kayak
	berths = [_marker("Berth0", Vector3(2.2, 0.0, -10.5), 0.0)]
	launch_point = _marker("LaunchPoint", Vector3(4.8, 0.0, -14.5), 0.0)
	disembark_point = _marker("DisembarkPoint", Vector3(0, top + 0.05, -15.5), 180.0)


func _build_trees() -> void:
	var casters_out: Array[ShadeCaster] = []
	var spots: Array[Vector3] = []
	var hw := _w * 0.5
	for z in range(int(-_d), -8, 9):
		spots.append(Vector3(-hw - 4.0 + (z % 3), 0.5, float(z)))
		spots.append(Vector3(hw + 4.0 - (z % 2), 0.5, float(z) + 4.0))
	for x in range(int(-hw + 5.0), int(hw - 1.0), 10):
		spots.append(Vector3(float(x), 0.5, -9.0 - _d - (x % 3)))
	spots.append_array([Vector3(-14, 0.5, 2), Vector3(13, 0.5, 1.5), Vector3(-24, 0.5, 4), Vector3(22, 0.5, 5)])
	var style := String(_pal.get("style", "pine"))
	var tree_col := _c("tree", "#2f5a3a")
	var trunk_col := _c("trunk", "#5a4632")
	var i := _seed % 4
	for s in spots:
		i += 1
		var birch := style == "pine" and i % 4 == 0
		var height := 9.0 + float((i * 37) % 7)
		match style:
			"scrub":
				height *= 0.45
			"palm", "cypress":
				height *= 1.15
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
		if style == "palm":
			tm.height = height * 0.85
			_mesh(tree, tm, Vector3(0, height * 0.425, 0), trunk_col)
			var fronds := CylinderMesh.new()
			fronds.top_radius = tree.radius_m * 1.3
			fronds.bottom_radius = tree.radius_m * 0.4
			fronds.height = 1.2
			fronds.radial_segments = 6
			_mesh(tree, fronds, Vector3(0, height * 0.9, 0), tree_col)
			continue
		_mesh(tree, tm, Vector3(0, height * 0.225, 0), BIRCH if birch else trunk_col)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0 if not birch else tree.radius_m * 0.6
		cone.bottom_radius = tree.radius_m
		cone.height = height * 0.75
		cone.radial_segments = 7
		match style:
			"broadleaf", "scrub":
				cone.top_radius = tree.radius_m * 0.55
				cone.bottom_radius = tree.radius_m * 1.05
				cone.height = height * 0.55
			"cypress":
				cone.top_radius = tree.radius_m * 0.2
				cone.bottom_radius = tree.radius_m * 0.55
		_mesh(tree, cone, Vector3(0, height * 0.6, 0), tree_col if not birch else Color("#6a9a4a"))
	casters = casters_out
