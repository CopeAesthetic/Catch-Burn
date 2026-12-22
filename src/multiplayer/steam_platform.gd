class_name SteamPlatform
extends RefCounted
## The one place that talks to GodotSteam's `Steam` singleton for platform facts (ADR-0015 point 2
## and its Implementation Guidelines: only NetSession and NetTransport's queries reach GodotSteam).
## It answers: is Steam up, who is signed in (Steam ID as a decimal String, ADR-0008), their persona
## name, and whether this is a Steam Deck. Every answer degrades to "no Steam" when the extension is
## missing, the client is not running, or init fails, so solo play never depends on Steam.
##
## The singleton is injected ([method setup]) so tests pass a fake; [method from_engine] reads the
## real one. GodotSteam 4.24 (GDExtension), verified on Godot 4.7.2 macOS: docs/engine-reference/godotsteam/.

## The development app id (Valve's Spacewar test app) until the store app id exists.
const DEV_APP_ID := 480

enum Status { NOT_INSTALLED, NOT_STARTED, OK, FAILED }

var _steam: Object = null
var _status: Status = Status.NOT_INSTALLED
var _init_line: String = "GodotSteam is not installed."
var _app_id: int = 0


## Reads the real GodotSteam singleton if the extension loaded.
static func from_engine() -> SteamPlatform:
	var p := SteamPlatform.new()
	p.setup(Engine.get_singleton("Steam") if Engine.has_singleton("Steam") else null)
	return p


## [param steam] is GodotSteam's `Steam` singleton, a fake with the same methods, or null.
func setup(steam: Object) -> void:
	_steam = steam
	_status = Status.NOT_STARTED if steam != null else Status.NOT_INSTALLED
	_init_line = "" if steam != null else "GodotSteam is not installed."


## Starts Steam for [param app_id] (steamInitEx; no restart through the Steam client). Returns true
## when Steam is up. A failure is kept as a line for logs and never stops the game.
func start(app_id: int = DEV_APP_ID) -> bool:
	if _steam == null:
		return false
	if _status == Status.OK:
		return true
	_app_id = app_id
	var r: Variant = _steam.call("steamInitEx", app_id, false)
	var code := int((r as Dictionary).get("status", -1)) if r is Dictionary else -1
	if code == 0:
		_status = Status.OK
		_init_line = ""
		return true
	_status = Status.FAILED
	_init_line = String((r as Dictionary).get("verbal", "Steam init failed.")) if r is Dictionary else "Steam init failed."
	return false


## True once [method start] succeeded.
func is_up() -> bool:
	return _status == Status.OK


func status() -> Status:
	return _status


## Why Steam is not up ("" when it is).
func status_line() -> String:
	return _init_line


func app_id() -> int:
	return _app_id


## Pumps Steam's callbacks; Main calls it once a frame while Steam is up.
func run_callbacks() -> void:
	if is_up():
		_steam.call("run_callbacks")


## The signed-in user's Steam ID as a decimal String (ADR-0008: Steam IDs travel and are stored as
## strings), or "" without Steam. A 64-bit Steam ID fits a GDScript int below 2^63 (verification
## item 2), so str() is exact.
func local_steam_id() -> String:
	if not is_up():
		return ""
	var id: Variant = _steam.call("getSteamID")
	return steam_id_string(int(id))


## Exact decimal form of a Steam ID; "" for 0 (Steam's "no user").
static func steam_id_string(id: int) -> String:
	return "" if id <= 0 else str(id)


## The signed-in user's persona name, or "" without Steam.
func persona_name() -> String:
	if not is_up():
		return ""
	return String(_steam.call("getPersonaName"))


## Steam Deck detection for Settings' first-run UI scale (verification item 6). GodotSteam 4.24
## exposes no Deck query, so this reads the SteamDeck environment variable the Deck's Steam client
## sets for games ("1" on a Deck).
static func is_steam_deck(env_value: String = OS.get_environment("SteamDeck")) -> bool:
	return env_value == "1"


## Shuts Steam down (Main's shutdown). Safe to call when Steam never started.
func stop() -> void:
	if is_up():
		_steam.call("steamShutdown")
	if _status == Status.OK:
		_status = Status.NOT_STARTED
