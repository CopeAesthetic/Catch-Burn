class_name ZoneTest
extends RefCounted
## Which Interior zone holds a point (ADR-0010 point 4). Pure.


## The index of the first zone with a box holding [param point] (its faces included), or -1 outdoors.
## [param zone_xforms] places each zone; [param zone_boxes] holds each zone's Array of [AABB] in its
## own space.
static func zone_at(point: Vector3, zone_xforms: Array[Transform3D], zone_boxes: Array) -> int:
	for i in zone_xforms.size():
		var local := zone_xforms[i].affine_inverse() * point
		for box: AABB in zone_boxes[i]:
			var near := local.clamp(box.position, box.end)
			if near.is_equal_approx(local):
				return i
	return -1
