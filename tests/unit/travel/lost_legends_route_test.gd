extends GdUnitTestSuite
## Lost Legends Formula 1 (key pond) and Formula 2 (raising the flag).

const NE: Array[StringName] = [&"lil_puffin_pond", &"lake_winnipe_smoke_ee", &"the_connecti_kush_river", &"lake_champ_blaze"]


func test_key_pond_is_the_next_pond() -> void:
	assert_str(String(LostLegends.key_pond(NE, &"lil_puffin_pond"))).is_equal("lake_winnipe_smoke_ee")


func test_last_pond_wraps_to_the_first() -> void:
	# Lake Champ-BLAZE: (3 + 1) mod 4 = 0, Lil' Puffin' Pond, so Champ's key is Trout Runtz
	assert_str(String(LostLegends.key_pond(NE, &"lake_champ_blaze"))).is_equal("lil_puffin_pond")


func test_one_pond_area_is_its_own_key() -> void:
	var one: Array[StringName] = [&"lil_puffin_pond"]
	assert_str(String(LostLegends.key_pond(one, &"lil_puffin_pond"))).is_equal("lil_puffin_pond")


func test_raise_needs_every_condition() -> void:
	# here, open, key strain in effect, flag down
	assert_bool(LostLegends.should_raise(true, true, true, false)).is_true()
	assert_bool(LostLegends.should_raise(false, true, true, false)).is_false()
	assert_bool(LostLegends.should_raise(true, false, true, false)).is_false()
	assert_bool(LostLegends.should_raise(true, true, false, false)).is_false()
	assert_bool(LostLegends.should_raise(true, true, true, true)).is_false()
