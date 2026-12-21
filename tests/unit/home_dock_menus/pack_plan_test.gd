extends GdUnitTestSuite
## Home & Dock Menus Formula 1 (Pack) and its report (design/gdd/home-dock-menus.md).


func test_usual_totals_kinds_in_first_slot_order() -> void:
	var cooler := [{"kind": "strain", "id": "reggie", "amount": 7000}, {"kind": "strain", "id": "hg", "amount": 3000},
		{"kind": "food", "id": "puffs", "amount": 4}, {"kind": "strain", "id": "reggie", "amount": 500}]
	var u := PackPlan.usual_from(cooler)
	assert_int(u.size()).is_equal(3)
	assert_str(u[0]["id"]).is_equal("reggie")
	assert_int(u[0]["target"]).is_equal(7500)
	assert_str(u[2]["id"]).is_equal("puffs")


func test_usual_of_empty_cooler_is_empty() -> void:
	assert_array(PackPlan.usual_from([])).is_empty()


func test_fallback_alternates_strain_and_food() -> void:
	var f := PackPlan.fallback(["hg", "reggie"], ["seeds", "puffs", "worms"], 7000, 5)
	var ids: Array = f.map(func(k: Dictionary) -> String: return k["id"])
	assert_array(ids).is_equal(["hg", "seeds", "reggie", "puffs", "worms"])
	assert_int(f[0]["target"]).is_equal(7000)
	assert_int(f[1]["target"]).is_equal(5)


func test_want_never_negative() -> void:
	assert_int(PackPlan.want(7000, 1250)).is_equal(5750)
	assert_int(PackPlan.want(3, 5)).is_equal(0)


func test_report_worked_example_the_usual() -> void:
	var rows := [{"kind": "strain", "name": "Reggie", "want": 5750, "home": 20000, "moved": 5750},
		{"kind": "strain", "name": "Home Grown", "want": 3000, "home": 0, "moved": 0},
		{"kind": "food", "name": "Cheese Puffs", "want": 3, "home": 6, "moved": 3}]
	assert_str(PackPlan.report(rows)).is_equal("Packed 5.75 g Reggie, 3 Cheese Puffs. No Home Grown at home.")


func test_report_already_packed() -> void:
	var rows := [{"kind": "food", "name": "Puffs", "want": 0, "home": 3, "moved": 0}]
	assert_str(PackPlan.report(rows)).is_equal("Already packed")


func test_report_nothing_at_home() -> void:
	assert_str(PackPlan.report([])).is_equal("Nothing at home to pack")
	var rows := [{"kind": "food", "name": "Puffs", "want": 3, "home": 0, "moved": 0}]
	assert_str(PackPlan.report(rows)).is_equal("Nothing at home to pack")


func test_report_no_room() -> void:
	var rows := [{"kind": "food", "name": "Puffs", "want": 3, "home": 4, "moved": 0}]
	assert_str(PackPlan.report(rows)).is_equal("No room in the Cooler")


func test_report_room_and_home_short_lines() -> void:
	var rows := [{"kind": "strain", "name": "Reggie", "want": 7000, "home": 7000, "moved": 4000},
		{"kind": "food", "name": "Puffs", "want": 5, "home": 2, "moved": 2}]
	assert_str(PackPlan.report(rows)).is_equal("Packed 4 g Reggie, 2 Puffs. No room for Reggie. Not enough Puffs at home.")
