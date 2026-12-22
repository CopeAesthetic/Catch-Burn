extends GdUnitTestSuite
## Day, Night & Sleep Formula 4 and rule 7 (design/gdd/day-night-sleep.md, AC-8 and AC-11):
## overnight_starts = (players_in_bed == players_connected) OR (time_of_day == 24 AND drift_off).
## The host counts beds through a party list (Multiplayer's NetSession in the game, a fake here).

const KNOBS := {"day_length_s": 1080.0, "sunrise_hour": 6.0, "dawn_end_hour": 8.0, "dusk_start_hour": 19.0,
	"warn1_lead_s": 180.0, "warn2_lead_s": 60.0, "midnight_grace_s": 20.0, "new_game_hour": 7.0}


# --- Formula 4, pure ---------------------------------------------------------------------------

func test_four_players_three_in_bed_waits_and_the_fourth_starts_it() -> void:
	# Arrange / Act / Assert (Formula 4 example: four players, 14:00)
	assert_bool(DayNightSleep.overnight_starts(3, 4, 14.0, false)).is_false()
	assert_bool(DayNightSleep.overnight_starts(4, 4, 14.0, false)).is_true()


func test_solo_bed_is_one_of_one_at_once() -> void:
	# Arrange / Act / Assert (Formula 4 example: solo at 07:00 with the bed used)
	assert_bool(DayNightSleep.overnight_starts(1, 1, 7.0, false)).is_true()
	assert_bool(DayNightSleep.overnight_starts(0, 1, 7.0, false)).is_false()


func test_a_disconnect_while_the_others_are_in_bed_starts_it() -> void:
	# Arrange: three of four in bed; the fourth leaves, so players_connected drops to 3
	# Act / Assert (Formula 4 output range and Edge Cases)
	assert_bool(DayNightSleep.overnight_starts(3, 3, 14.0, false)).is_true()


func test_midnight_drift_off_starts_it_whoever_is_up() -> void:
	# Arrange / Act / Assert: midnight needs the drift-off as well as 24:00 (Formula 3's grace)
	assert_bool(DayNightSleep.overnight_starts(1, 4, 24.0, true)).is_true()
	assert_bool(DayNightSleep.overnight_starts(1, 4, 24.0, false)).is_false()
	assert_bool(DayNightSleep.overnight_starts(1, 4, 23.9, true)).is_false()


func test_an_empty_room_is_never_everyone_in_bed() -> void:
	# Arrange / Act / Assert: players_connected is never 0 (the host); a 0 == 0 is not a bed
	assert_bool(DayNightSleep.overnight_starts(0, 0, 14.0, false)).is_false()


# --- Rule 7 on the host: the bed in co-op lies down and waits ---------------------------------

## A DayNightSleep with fakes for the transition, the bed body and the party.
## Returns {day, started: Array[StringName], lain: Array[int], got_up: Array[int], party: Array}.
func _host_day() -> Dictionary:
	var events: EventHub = auto_free(EventHub.new())
	var day: DayNightSleep = auto_free(DayNightSleep.new())
	day._session = auto_free(Session.new())
	day._events = events
	day._k = KNOBS.duplicate()
	day.time_of_day = 14.0
	var started: Array[StringName] = []
	events.overnight_started.connect(func(reason: StringName) -> void: started.append(reason))
	day.register_transitions(func(_r: TransitionRequest) -> void: pass, Callable(), Callable())
	var lain: Array[int] = []
	var got_up: Array[int] = []
	var beds := {}
	day.register_bed_body(
		func(pl: int, _lie: Transform3D, _side: Transform3D) -> void:
			lain.append(pl)
			beds[pl] = true,
		func(pl: int) -> void:
			got_up.append(pl)
			beds.erase(pl),
		func(pl: int) -> bool: return beds.has(pl))
	# The party: this machine first ("me"), then the others with their reported bed state.
	var party: Array = [{"name": "Sam", "me": true, "in_bed": false}]
	day.set_party(func() -> Array:
		party[0]["in_bed"] = beds.has(0)
		return party)
	return {"day": day, "started": started, "lain": lain, "got_up": got_up, "party": party}


func test_coop_bed_use_lies_down_and_does_not_start_the_night() -> void:
	# Arrange: the host and one guest, the guest up
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	(h["party"] as Array).append({"name": "Alex", "me": false, "in_bed": false})
	# Act
	day.bed_use(0, &"bed")
	day.check_beds()
	# Assert (rule 7, AC-11: one of two in bed waits)
	assert_array(h["lain"]).contains_exactly([0])
	assert_array(h["started"]).is_empty()
	assert_int(day.players_in_bed()).is_equal(1)
	assert_int(day.players_connected()).is_equal(2)
	assert_str(String(day.bed_query(0, &"bed")["verb"])).is_equal("Get up")


func test_the_last_player_into_bed_starts_it_that_frame() -> void:
	# Arrange: four players, three in bed (the host and two guests); Jo is up
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	var party: Array = h["party"]
	party.append({"name": "Alex", "me": false, "in_bed": true})
	party.append({"name": "Jo", "me": false, "in_bed": false})
	party.append({"name": "Kit", "me": false, "in_bed": true})
	day.bed_use(0, &"bed")
	day.check_beds()
	assert_array(h["started"]).is_empty()
	# Act: Jo's report arrives
	party[2]["in_bed"] = true
	day.check_beds()
	# Assert (Formula 4 example)
	assert_array(h["started"]).contains_exactly([&"bed"])


func test_a_guest_leaving_while_the_rest_are_in_bed_starts_it() -> void:
	# Arrange: the host in bed, one guest up
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	var party: Array = h["party"]
	party.append({"name": "Alex", "me": false, "in_bed": false})
	day.bed_use(0, &"bed")
	day.check_beds()
	assert_array(h["started"]).is_empty()
	# Act: Alex disconnects
	party.remove_at(1)
	day.check_beds()
	# Assert (Edge Cases: they stop counting, and it starts that frame)
	assert_array(h["started"]).contains_exactly([&"bed"])


func test_getting_up_stops_counting() -> void:
	# Arrange: the host in bed, one guest up
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	(h["party"] as Array).append({"name": "Alex", "me": false, "in_bed": false})
	day.bed_use(0, &"bed")
	# Act: interact again on the bed ("Get up")
	day.bed_use(0, &"bed")
	# Assert (AC-11: players_in_bed drops by 1 and get_up is called)
	assert_array(h["got_up"]).contains_exactly([0])
	assert_int(day.players_in_bed()).is_equal(0)
	assert_str(String(day.bed_query(0, &"bed")["verb"])).is_equal("Go to bed")


func test_a_joiner_counts_as_up() -> void:
	# Arrange: the host and Alex both in bed would start it; Jo joins first
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	var party: Array = h["party"]
	party.append({"name": "Alex", "me": false, "in_bed": true})
	party.append({"name": "Jo", "me": false, "in_bed": false})
	# Act
	day.bed_use(0, &"bed")
	day.check_beds()
	# Assert (Edge Cases: a player who joins while everyone else is in bed counts as up)
	assert_array(h["started"]).is_empty()


func test_solo_bed_use_starts_the_overnight_in_the_same_frame() -> void:
	# Arrange: no party (solo)
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	day.set_party(Callable())
	# Act
	day.bed_use(0, &"bed")
	# Assert (AC-8: 1 == 1 at once, and In Bed is never entered in solo)
	assert_array(h["started"]).contains_exactly([&"bed"])
	assert_array(h["lain"]).is_empty()
	assert_str(String(day.bed_query(0, &"bed")["verb"])).is_equal("Sleep")


func test_a_guest_lies_down_but_never_starts_the_night_itself() -> void:
	# Arrange: on a guest the clock is the host's (follower); everyone else already in bed
	var h := _host_day()
	var day: DayNightSleep = h["day"]
	day.follower = true
	(h["party"] as Array).append({"name": "Host", "me": false, "in_bed": true})
	# Act
	day.bed_use(0, &"bed")
	day.check_beds()
	# Assert: the guest lies down; the host decides (Multiplayer rule 10)
	assert_array(h["lain"]).contains_exactly([0])
	assert_array(h["started"]).is_empty()
