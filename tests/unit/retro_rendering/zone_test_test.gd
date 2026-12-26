extends GdUnitTestSuite
## ZoneTest.zone_at (ADR-0010 point 4): the first Interior zone whose oriented box holds the point,
## boundary inclusive, or -1 outdoors.


func _room() -> Array:
	return [[AABB(Vector3(-2, 0, -1), Vector3(4, 3, 2))]]


func test_point_inside_returns_the_zone() -> void:
	var xf: Array[Transform3D] = [Transform3D.IDENTITY]
	assert_int(ZoneTest.zone_at(Vector3(0, 1, 0), xf, _room())).is_equal(0)


func test_point_outside_returns_minus_one() -> void:
	var xf: Array[Transform3D] = [Transform3D.IDENTITY]
	assert_int(ZoneTest.zone_at(Vector3(0, 1, 1.01), xf, _room())).is_equal(-1)


func test_every_face_of_the_box_is_inside() -> void:
	var xf: Array[Transform3D] = [Transform3D.IDENTITY]
	for p: Vector3 in [Vector3(-2, 1, 0), Vector3(2, 1, 0), Vector3(0, 0, 0), Vector3(0, 3, 0), Vector3(0, 1, -1), Vector3(0, 1, 1)]:
		assert_int(ZoneTest.zone_at(p, xf, _room())).is_equal(0)


func test_rotated_zone_turns_its_box() -> void:
	# Arrange: a quarter turn makes the 4 m side run along z
	var xf: Array[Transform3D] = [Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3.ZERO)]
	# Act / Assert
	assert_int(ZoneTest.zone_at(Vector3(0, 1, 1.9), xf, _room())).is_equal(0)
	assert_int(ZoneTest.zone_at(Vector3(1.9, 1, 0), xf, _room())).is_equal(-1)


func test_second_zone_is_found_and_no_zones_is_outdoors() -> void:
	var xf: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D(Basis.IDENTITY, Vector3(10, 0, 0))]
	assert_int(ZoneTest.zone_at(Vector3(10, 1, 0), xf, _room() + _room())).is_equal(1)
	var none: Array[Transform3D] = []
	assert_int(ZoneTest.zone_at(Vector3.ZERO, none, [])).is_equal(-1)
