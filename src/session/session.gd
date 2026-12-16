class_name Session
extends Node
## Session & Composition (Foundation, built first). Players, the authority seam,
## named random streams and game time (ADR-0002). Pre-alpha: solo, one local host.

const HOST: int = 0
const WORLD: int = -1

var _players: Array[int] = [HOST]
var _streams: Dictionary[StringName, RandomNumberGenerator] = {}
var _saved_streams: Dictionary[StringName, bool] = {}
var _stops: Dictionary[StringName, bool] = {}
var _player_stops: Dictionary[int, Dictionary] = {}
var _handlers: Dictionary[StringName, Callable] = {}
var _config: SessionConfig
var _deferred: Array[GameCommand] = []


## Seeds the default streams. Tests pass fixed per-stream seeds through [param config].
func setup(config: SessionConfig) -> void:
	_config = config
	for s: StringName in [&"catch", &"wait", &"audio"]:
		register_stream(s, s != &"audio")


## Registers a named random stream at build time. Seeds derive from FNV-1a over the name.
func register_stream(stream: StringName, saved: bool) -> void:
	var rng := RandomNumberGenerator.new()
	if _config != null and _config.stream_seeds.has(stream):
		rng.seed = _config.stream_seeds[stream]
	else:
		rng.seed = fnv1a(String(stream)) ^ int(Time.get_unix_time_from_system() * 1000.0)
	_streams[stream] = rng
	_saved_streams[stream] = saved


## FNV-1a 64-bit over a string's UTF-8 bytes.
static func fnv1a(text: String) -> int:
	var h: int = -3750763034362895579  # 0xcbf29ce484222325 as signed 64-bit
	for b in text.to_utf8_buffer():
		h = h ^ b
		h = h * 1099511628211
	return h


## The random stream named [param stream]. Never create your own RNG for game dice.
func rng(stream: StringName) -> RandomNumberGenerator:
	assert(_streams.has(stream), "unknown rng stream %s" % stream)
	return _streams[stream]


func players() -> Array[int]:
	return _players


func local_player() -> int:
	return HOST


func is_host() -> bool:
	return true


func is_solo() -> bool:
	return _players.size() == 1


## Game-time delta: 0 while any named stop applies to [param player] (or the world).
func game_dt(delta: float, player: int = WORLD) -> float:
	if not _stops.is_empty():
		return 0.0
	if player != WORLD and _player_stops.has(player) and not (_player_stops[player] as Dictionary).is_empty():
		return 0.0
	return delta


## Stops game time for a named reason. WORLD stops every player.
func stop_time(reason: StringName, player: int = WORLD) -> void:
	if player == WORLD:
		_stops[reason] = true
	else:
		if not _player_stops.has(player):
			_player_stops[player] = {}
		(_player_stops[player] as Dictionary)[reason] = true


func resume_time(reason: StringName, player: int = WORLD) -> void:
	if player == WORLD:
		_stops.erase(reason)
	elif _player_stops.has(player):
		(_player_stops[player] as Dictionary).erase(reason)


func is_time_stopped() -> bool:
	return not _stops.is_empty()


## Registers the handler for a command kind (build time only).
func register_command(kind: StringName, handler: Callable) -> void:
	assert(not _handlers.has(kind), "command %s registered twice" % kind)
	_handlers[kind] = handler


## Runs a shared-state change. Solo: the handler runs now (or next frame when deferring).
func request(command: GameCommand) -> void:
	if not _handlers.has(command.kind):
		push_error("Session: no handler for command %s" % command.kind)
		return
	if _config != null and _config.defer_commands:
		_deferred.append(command)
		return
	_handlers[command.kind].call(command)


## Main calls this at the top of _process to drain deferred commands.
func drain_commands() -> void:
	var pending := _deferred.duplicate()
	_deferred.clear()
	for c: GameCommand in pending:
		_handlers[c.kind].call(c)


## Saved streams' seed and state as decimal strings (no 64-bit JSON numbers).
func rng_section() -> Dictionary:
	var out := {}
	for s: StringName in _streams:
		if _saved_streams[s]:
			out[String(s)] = {"seed": str(_streams[s].seed), "state": str(_streams[s].state)}
	return out


func restore_rng(section: Dictionary) -> Error:
	for key: String in section:
		var sn := StringName(key)
		if not _streams.has(sn):
			continue
		var d: Dictionary = section[key]
		_streams[sn].seed = String(d.get("seed", "0")).to_int()
		_streams[sn].state = String(d.get("state", "0")).to_int()
	return OK


func rng_new_game() -> Dictionary:
	return rng_section()
