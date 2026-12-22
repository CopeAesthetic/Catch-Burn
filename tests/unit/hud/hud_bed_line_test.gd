extends GdUnitTestSuite
## HUD & Catch Banner rule 13's co-op bed lines (AC-12; Day, Night & Sleep AC-23): a player in bed
## sees who the night waits on, a player up sees who is in bed; two names, then "+n".


func _party(me_in_bed: bool, others: Array) -> Array:
	var out: Array = [{"name": "Sam", "me": true, "in_bed": me_in_bed}]
	for o: Array in others:
		out.append({"name": o[0], "me": false, "in_bed": o[1]})
	return out


func test_in_bed_waits_on_the_players_still_up() -> void:
	# Arrange: Sam in bed, Alex and Jo up (AC-12)
	var party := _party(true, [["Alex", false], ["Jo", false]])
	# Act / Assert
	assert_str(HudText.bed_line(party)).is_equal("Waiting for Alex, Jo")


func test_up_sees_who_is_in_bed() -> void:
	# Arrange: Alex's view: Sam in bed, Jo up (AC-12: "Sam's in bed")
	var party: Array = [{"name": "Alex", "me": true, "in_bed": false}, {"name": "Sam", "me": false, "in_bed": true},
		{"name": "Jo", "me": false, "in_bed": false}]
	# Act / Assert
	assert_str(HudText.bed_line(party)).is_equal("Sam's in bed")


func test_two_in_bed_are_both_named() -> void:
	# Arrange / Act / Assert
	assert_str(HudText.bed_line(_party(false, [["Alex", true], ["Jo", true]]))).is_equal("Alex, Jo in bed")


func test_more_than_two_names_shows_the_first_two_and_plus_n() -> void:
	# Arrange: Edge Cases, "the first two names and +n", one line
	var waiting := _party(true, [["Alex", false], ["Jo", false], ["Kit", false]])
	# Act / Assert
	assert_str(HudText.bed_line(waiting)).is_equal("Waiting for Alex, Jo +1")


func test_nobody_in_bed_and_solo_show_nothing() -> void:
	# Arrange / Act / Assert
	assert_str(HudText.bed_line(_party(false, [["Alex", false]]))).is_empty()
	assert_str(HudText.bed_line(_party(false, []))).is_empty()
	assert_str(HudText.bed_line(_party(true, []))).is_empty()
	assert_str(HudText.bed_line([])).is_empty()
