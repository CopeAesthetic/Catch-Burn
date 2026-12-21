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
var _master_seed: int = 0
var _registration_closed: bool = false
var _deferred: Array[GameCommand] = []
var _coop: bool = false


## Draws the master seed once and registers the MVP streams [code]catch[/code] and
## [code]wait[/code] (host, saved) and [code]audio[/code] (local, never saved).
## A stream named in [member SessionConfig.stream_seeds] takes that seed as is (tests);
## every other stream derives its seed from the master seed ([method derive_seed]).
func setup(config: SessionConfig) -> void:
	_config = config
	_master_seed = draw_master_seed()
	for s: StringName in [&"catch", &"wait", &"audio"]:
		register_stream(s, s != &"audio")


## Registers a named random stream. Build time only: after [method close_registration]
## it is refused with an error. [param saved] marks a host stream whose state the
## [code]rng[/code] save section holds (story 002).
func register_stream(stream: StringName, saved: bool) -> void:
	if _registration_closed:
		push_error("Session: register_stream(%s) after the build" % stream)
		return
	if _streams.has(stream):
		push_error("Session: stream %s registered twice" % stream)
		return
	var rng := RandomNumberGenerator.new()
	if _config != null and _config.stream_seeds.has(stream):
		rng.seed = _config.stream_seeds[stream]
	else:
		rng.seed = derive_seed(stream, _master_seed)
	_streams[stream] = rng
	_saved_streams[stream] = saved


## Ends the build for Session: [method register_stream] and [method register_command]
## are refused from now on. [code]Main[/code] calls it once every module is built.
func close_registration() -> void:
	_registration_closed = true


## The one nondeterministic input (ADR-0002 Decision 5): wall-clock microseconds mixed
## with [code]Time.get_ticks_usec()[/code], which alone varies little between launches.
static func draw_master_seed() -> int:
	var wall_us: int = int(Time.get_unix_time_from_system() * 1000000.0)
	return wall_us ^ (Time.get_ticks_usec() * 1099511628211)


## A stream's seed: [code]FNV-1a-64(String(stream).to_utf8_buffer()) XOR master_seed[/code].
## Never [code]hash()[/code], whose value may change between engine versions.
static func derive_seed(stream: StringName, master_seed: int) -> int:
	return fnv1a(String(stream)) ^ master_seed


## FNV-1a 64-bit over a string's UTF-8 bytes. The multiply wraps at 64 bits.
static func fnv1a(text: String) -> int:
	var h: int = -3750763034362895579  # 0xcbf29ce484222325 as signed 64-bit
	for b in text.to_utf8_buffer():
		h = h ^ b
		h = h * 1099511628211
	return h


## The random stream named [param stream]. Never create your own RNG for game dice.
## An unregistered name is an error and returns [code]null[/code].
func rng(stream: StringName) -> RandomNumberGenerator:
	if not _streams.has(stream):
		push_error("Session: unknown rng stream %s" % stream)
		return null
	return _streams[stream]


## The player slots in this session. Solo: [code][0][/code]. A copy; callers cannot change it.
func players() -> Array[int]:
	return _players.duplicate()


## This machine's player slot. Solo: [constant HOST].
func local_player() -> int:
	return HOST


## True on the machine that runs shared-state commands. Always true in solo.
func is_host() -> bool:
	return true


## Multiplayer: NetSession marks the game as part of a co-op session (Host or Guest).
func set_coop(on: bool) -> void:
	_coop = on


## True while this game is a Host or Guest of a co-op session (Multiplayer rule 1).
func is_coop() -> bool:
	return _coop


## True when the session has one player.
func is_solo() -> bool:
	return _players.size() == 1


## Game-time delta (ADR-0002 Decision 6): [code]0.0[/code] while any named stop applies to
## [param player], else [param delta]. A [constant WORLD] stop applies to every player; a stop
## that names a player applies only to that player and never stops the [constant WORLD] clock.
## Every game-time timer reads this; the engine itself is never paused.
func game_dt(delta: float, player: int = WORLD) -> float:
	if not _stops.is_empty():
		return 0.0
	if player != WORLD and _player_stops.has(player) and not (_player_stops[player] as Dictionary).is_empty():
		return 0.0
	return delta


## Places the stop named [param reason] (&"settings", &"transition", &"overnight") for
## [param player], or for every player at [constant WORLD]. The reason is the identity:
## placing the same reason twice for the same scope is one stop, lifted by one
## [method resume_time] (story SC-003).
func stop_time(reason: StringName, player: int = WORLD) -> void:
	if player == WORLD:
		_stops[reason] = true
	else:
		if not _player_stops.has(player):
			_player_stops[player] = {}
		(_player_stops[player] as Dictionary)[reason] = true


## Lifts the stop named [param reason] for the same scope it was placed in; other reasons,
## and the same reason in another scope, stay. Lifting a stop that is not in place does nothing.
func resume_time(reason: StringName, player: int = WORLD) -> void:
	if player == WORLD:
		_stops.erase(reason)
	elif _player_stops.has(player):
		(_player_stops[player] as Dictionary).erase(reason)


## Whether a stop named [param reason] is in place, for [constant WORLD] or for any player
## (ADR-0002 Key Interfaces, added by ADR-0012). Any scope counts (story SC-003); its callers,
## SaveLoad's play time and Audio, ask only about &"settings", the solo pause.
func has_stop(reason: StringName) -> bool:
	if _stops.has(reason):
		return true
	for stops: Dictionary in _player_stops.values():
		if stops.has(reason):
			return true
	return false


## Registers the owner's [param handler] for a command [param kind]: [code](command: GameCommand) -> void[/code].
## Build time only, one handler per kind; a late or second registration is an error and is ignored.
func register_command(kind: StringName, handler: Callable) -> void:
	if _registration_closed:
		push_error("Session: register_command(%s) after the build" % kind)
		return
	if _handlers.has(kind):
		push_error("Session: command %s registered twice" % kind)
		return
	_handlers[kind] = handler


## The authority seam (ADR-0002 Decision 4): asks the host to change shared state.
## Solo: the handler runs now, synchronously, exactly once. With
## [member SessionConfig.defer_commands] it runs once at the next [method drain_commands].
## Returns nothing: the sender reacts to the resulting event or state.
## A kind with no handler, or [member GameCommand.args] holding anything but plain values,
## is a programming error: [code]push_error[/code] names it and the command is dropped.
func request(command: GameCommand) -> void:
	if not _handlers.has(command.kind):
		push_error("Session: no handler for command %s" % command.kind)
		return
	if not GameCommand.is_plain(command.args):
		push_error("Session: command %s carries a non-plain value" % command.kind)
		return
	if _config != null and _config.defer_commands:
		_deferred.append(command)
		return
	_handlers[command.kind].call(command)


## Runs the commands deferred since the last drain, in request order. [code]Main._process[/code]
## calls it first thing each frame (story 006), never through [code]call_deferred[/code].
## A command requested while draining waits for the next drain.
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
