extends GdUnitTestSuite
## SteamPlatform and NetTransport (ADR-0015 point 2): Steam is optional, Steam IDs are decimal
## strings, the transport falls back to ENet in debug builds and to none in release builds. A fake
## stands in for GodotSteam's `Steam` singleton (no client, no network).


## The methods SteamPlatform calls, answering like GodotSteam 4.24.
class FakeSteam extends Object:
	var init_result: Dictionary = {"status": 0, "verbal": "Steamworks active."}
	var steam_id: int = 76561197960287930
	var persona: String = "Gabe"
	var callbacks: int = 0
	var shut: bool = false

	func steamInitEx(_app_id: int, _embed: bool) -> Dictionary:
		return init_result

	func getSteamID() -> int:
		return steam_id

	func getPersonaName() -> String:
		return persona

	func run_callbacks() -> void:
		callbacks += 1

	func steamShutdown() -> void:
		shut = true


func _fake() -> FakeSteam:
	var f := FakeSteam.new()
	return f




func test_without_the_extension_steam_is_not_installed_and_nothing_fails() -> void:
	# Arrange
	var p := SteamPlatform.new()
	p.setup(null)
	# Act
	var started := p.start()
	# Assert
	assert_bool(started).is_false()
	assert_int(p.status()).is_equal(SteamPlatform.Status.NOT_INSTALLED)
	assert_str(p.local_steam_id()).is_empty()
	assert_str(p.persona_name()).is_empty()
	p.run_callbacks()   # a no-op without Steam
	p.stop()


func test_a_failed_init_keeps_the_line_and_stays_down() -> void:
	# Arrange: the client is not running (what 4.24 returns on a Mac with Steam closed)
	var f := _fake()
	f.init_result = {"status": 1, "verbal": "Could not determine Steam client install directory."}
	var p := SteamPlatform.new()
	p.setup(f)
	# Act
	var started := p.start()
	# Assert
	assert_bool(started).is_false()
	assert_int(p.status()).is_equal(SteamPlatform.Status.FAILED)
	assert_str(p.status_line()).contains("client install directory")
	assert_str(p.local_steam_id()).is_empty()
	f.free()


func test_steam_id_is_an_exact_decimal_string() -> void:
	# Arrange: a real-shaped 64-bit Steam ID (above 2^53, below 2^63)
	var f := _fake()
	f.steam_id = 76561198123456789
	var p := SteamPlatform.new()
	p.setup(f)
	# Act
	p.start()
	var id := p.local_steam_id()
	# Assert
	assert_str(id).is_equal("76561198123456789")
	assert_str(SteamPlatform.steam_id_string(0)).is_empty()
	assert_str(p.persona_name()).is_equal("Gabe")
	f.free()


func test_callbacks_run_only_while_up_and_stop_shuts_steam_down() -> void:
	# Arrange
	var f := _fake()
	var p := SteamPlatform.new()
	p.setup(f)
	# Act
	p.run_callbacks()
	p.start()
	p.run_callbacks()
	p.stop()
	# Assert
	assert_int(f.callbacks).is_equal(1)
	assert_bool(f.shut).is_true()
	assert_bool(p.is_up()).is_false()
	f.free()


func test_steam_deck_is_read_from_the_environment() -> void:
	# Arrange / Act / Assert
	assert_bool(SteamPlatform.is_steam_deck("1")).is_true()
	assert_bool(SteamPlatform.is_steam_deck("")).is_false()
	assert_bool(SteamPlatform.is_steam_deck("0")).is_false()


func test_transport_uses_steam_identity_when_steam_is_up() -> void:
	# Arrange
	var f := _fake()
	var p := SteamPlatform.new()
	p.setup(f)
	p.start()
	# Act
	var t := NetTransport.make(p, true, 42)
	# Assert
	assert_int(t.kind).is_equal(NetTransport.Kind.STEAM)
	assert_str(t.local_id()).is_equal("76561197960287930")
	assert_str(t.local_name("Player 1")).is_equal("Gabe")
	f.free()


func test_transport_falls_back_to_enet_in_debug_and_none_in_release() -> void:
	# Arrange
	var p := SteamPlatform.new()
	p.setup(null)
	# Act
	var debug := NetTransport.make(p, true, 7)
	var release := NetTransport.make(p, false, 7)
	# Assert
	assert_int(debug.kind).is_equal(NetTransport.Kind.ENET)
	assert_str(debug.local_id()).is_equal("dev:7")
	assert_str(debug.local_name("Player 1")).is_equal("Player 1")
	assert_bool(debug.can_connect()).is_true()
	assert_int(release.kind).is_equal(NetTransport.Kind.NONE)
	assert_bool(release.can_connect()).is_false()
	assert_object(release.create_host(0, 3)).is_null()


func test_steam_release_build_does_not_connect_until_lobbies_pass_the_spike() -> void:
	# Arrange: Steam up in a release build
	var f := _fake()
	var p := SteamPlatform.new()
	p.setup(f)
	p.start()
	# Act
	var t := NetTransport.make(p, false, 1)
	# Assert (ADR-0015 Guidelines: no Steam lobby before items 4-5 are verified)
	assert_int(t.kind).is_equal(NetTransport.Kind.STEAM)
	assert_bool(t.can_connect()).is_false()
	f.free()
