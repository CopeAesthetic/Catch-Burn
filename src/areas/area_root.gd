class_name AreaRoot
extends Node3D
## The root of every area scene (ADR-0007 D2). Area facts are read only through these exports.
## Pre-alpha addition: water_rect (the pond's open water in x/z), owed an ADR-0007 amendment.

@export var area_id: StringName
@export var pond_id: StringName
@export var water_height_m: float = 0.0
@export var pond_north_deg: float = 0.0
@export var water_rect: Rect2
@export var launch_point: Marker3D
@export var disembark_point: Marker3D
@export var berths: Array[Marker3D] = []
## The dock's deck in x/z. A kayak near any part of it may get out (Player Controller Formula 8);
## empty: only the berth marker counts.
@export var dock_rect: Rect2
@export var join_point: Marker3D
@export var bed_point: Marker3D
@export var lie_points: Array[Marker3D] = []
@export var bedside_points: Array[Marker3D] = []
## The shack door's two sides (Pond & Area Travel rule 10): where a player using it is placed.
@export var door_inside: Marker3D
@export var door_outside: Marker3D
@export var casters: Array[ShadeCaster] = []
## The volumes with their own light profile: the shack's inside (Retro Rendering rule 13, ADR-0010).
@export var interior_zones: Array[InteriorZone] = []

var _interactables: Array[Interactable] = []
## Cosmetics' shack display spots: kind ("mount", "photo", "set_piece") -> Array of Transform3D,
## +Z facing into the room. Empty on a level with no shack.
var decor_spots: Dictionary = {}
var _services: Services


## Registers interactables. Runs before add_child: reads only references.
func bind(services: Services) -> void:
	_services = services
	_interactables.clear()
	_collect(self)
	for i in _interactables:
		services.interaction.add_interactable(i)


func unbind() -> void:
	for i in _interactables:
		_services.interaction.remove_interactable(i)


func _collect(n: Node) -> void:
	for c in n.get_children():
		if c is Interactable:
			_interactables.append(c)
		_collect(c)


## The area check: every marker the game needs is present.
func check(report: DataReport) -> bool:
	var file := "area %s" % area_id
	var ok := true
	for pair: Array in [["launch_point", launch_point], ["disembark_point", disembark_point], ["join_point", join_point], ["bed_point", bed_point],
			["door_inside", door_inside], ["door_outside", door_outside]]:
		if pair[1] == null:
			report.add(file, pair[0], "missing marker")
			ok = false
	if berths.is_empty() or bedside_points.is_empty():
		report.add(file, "berths/bedside_points", "empty")
		ok = false
	if water_rect.size.x <= 0.0 or water_rect.size.y <= 0.0:
		report.add(file, "water_rect", "empty")
		ok = false
	for zone in interior_zones:
		if zone.boxes.is_empty() or zone.lights.size() > InteriorZone.MAX_LIGHTS:
			report.add(file, "interior_zones", "a zone needs a box and at most %d lights" % InteriorZone.MAX_LIGHTS)
			ok = false
	return ok


## Where [param player] wakes: their bedside point.
func wake_point(player: int) -> Transform3D:
	return bedside_points[player % bedside_points.size()].global_transform


## Where [param player] lies while waiting in bed in co-op (Player Controller rule 22): their
## slot's lie point, or the bed point when the area authors fewer lie points than players.
func lie_point(player: int) -> Transform3D:
	if lie_points.is_empty():
		return bed_point.global_transform
	return lie_points[player % lie_points.size()].global_transform


func berth(player: int) -> Transform3D:
	return berths[player % berths.size()].global_transform


## Horizontal metres from [param pos] to the nearest edge of the dock (0 over the deck), or to
## [param player]'s berth marker on a level with no [member dock_rect]. INF with neither.
func dock_distance(player: int, pos: Vector3) -> float:
	if dock_rect.has_area():
		return rect_distance(dock_rect, Vector2(pos.x, pos.z))
	if berths.is_empty():
		return INF
	var mark := berths[player % berths.size()].global_position
	return Vector2(pos.x - mark.x, pos.z - mark.z).length()


## Distance from [param point] to the nearest edge of [param rect]; 0 inside it.
static func rect_distance(rect: Rect2, point: Vector2) -> float:
	return point.distance_to(point.clamp(rect.position, rect.end))
