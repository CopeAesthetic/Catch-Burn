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
## What a kayak at its berth is offered (Player Controller Formula 8): the owner kind Interaction
## routes "Get out" to. &"ladder" at a home dock; a put-in uses &"head_home" (Pond & Area Travel rule 10).
@export var berth_use: StringName = &"ladder"
@export var join_point: Marker3D
@export var bed_point: Marker3D
@export var lie_points: Array[Marker3D] = []
@export var bedside_points: Array[Marker3D] = []
@export var casters: Array[ShadeCaster] = []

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
	for pair: Array in [["launch_point", launch_point], ["disembark_point", disembark_point], ["join_point", join_point], ["bed_point", bed_point]]:
		if pair[1] == null:
			report.add(file, pair[0], "missing marker")
			ok = false
	if berths.is_empty() or bedside_points.is_empty():
		report.add(file, "berths/bedside_points", "empty")
		ok = false
	if water_rect.size.x <= 0.0 or water_rect.size.y <= 0.0:
		report.add(file, "water_rect", "empty")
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
