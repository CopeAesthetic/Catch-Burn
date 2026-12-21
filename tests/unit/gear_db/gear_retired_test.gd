extends GdUnitTestSuite
## Gear & Item Database Edge Cases (retired items) and AC-32: a save holding a retired id loads,
## keeps the item, and nothing about it changes a stat.


static func _content_with_retired() -> Dictionary:
	var c := UnitFixtures.gear_content()
	c["retired"] = ["old_rod"]
	return c


func test_retired_id_changes_no_stat_and_reads_retired() -> void:
	# Arrange
	var db := GearDB.new()
	db.setup(_content_with_retired())
	# Act
	var with_retired := db.resolve(&"cast_distance", 23.0, [&"old_rod"])
	# Assert
	assert_float(with_retired).is_equal(23.0)
	assert_bool(db.is_retired(&"old_rod")).is_true()
	assert_str(db.display_name(&"old_rod")).is_equal("Retired item")
	assert_bool(db.lure_of([&"old_rod"]).is_empty()).is_true()


func test_retired_id_reused_by_a_live_item_is_refused() -> void:
	# Arrange
	var c := UnitFixtures.gear_content()
	c["retired"] = ["rod_b"]
	var report := DataReport.new()
	# Act
	GearDB.check(c, report)
	# Assert
	assert_bool(report.ok()).is_false()
	assert_str(report.text()).contains("rod_b")


func test_save_holding_a_retired_item_loads_and_keeps_it() -> void:
	# Arrange (AC-32)
	var gear := GearDB.new()
	gear.setup(_content_with_retired())
	var inv: InventoryStorage = auto_free(InventoryStorage.new())
	inv._gear = gear   # the load path only reads the catalogue (no world needed)
	# Act
	var err := inv._from_plain(0, {"equipped": {"rod": "old_rod"}, "owned": ["old_rod", "rod_a"]})
	# Assert
	assert_int(err).is_equal(OK)
	assert_bool(inv._to_plain(0)["owned"].has("old_rod")).is_true()
	assert_float(gear.resolve(&"cast_distance", 23.0, [inv.equipped(0, &"rod")])).is_equal(23.0)
