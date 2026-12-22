class_name NetSession
extends Node
## Multiplayer's session layer (design/gdd/multiplayer.md, ADR-0015). The only node that owns a
## MultiplayerPeer or declares @rpc; every message is a plain-value Dictionary {k: kind, ...}.
##
## Transport: chosen by NetTransport (ADR-0015 point 2). GodotSteam is installed: when Steam is up the
## player's identity is their Steam ID and their name is their persona; sessions still connect over
## ENet by direct address in debug builds until Steam lobbies pass the spike (verification items
## 4-5). A release build without a transport has no co-op and Jordan reads "No signal." (rule 2).
##
## Model (departure from ADR-0015 point 3, logged in the build plan): each machine runs its own
## player's modules as slot 0 of its own world; the host owns the clock, the loaded pond and the
## guests' saved records. Network slots (0 = host, 1..3 guests) are NetSession's own numbering.

enum Role { SOLO, HOST, GUEST }

## Emitted on every machine when the roster changes (Jordan's page redraws).
signal roster_changed

const VERSION_SETTING := "application/config/version"

var _cosmetics: Cosmetics
var _session: Session
var _events: EventHub
var _k: Dictionary
var _pc: PlayerController
var _day: DayNightSleep
var _travel: PondAreaTravel
var _flow: SceneFlow
var _inv: InventoryStorage
var _chill: ChillMeterSmoking
var _strains: StrainsUnlockChain
var _cat: StrainCatalogue
var _registry: SaveRegistry
var _save_load: SaveLoad
var _input: SettingsInput
var _interaction: Interaction
var _casting: CastingTangle
var _bite: BiteTiming
var _phone: FlipPhone
var _to_title: Callable           # (line) -> void: back to the title with a line (rules 6-8)

var _role: Role = Role.SOLO
var _peer: MultiplayerPeer
var _transport: NetTransport
var _code: String = ""
var _open: bool = false
var _my_slot: int = 0
var _local_id: String = ""
## slot -> {peer, id, name, last_s, state}. On a guest, the roster as the host sent it (no peers).
var _slots: Dictionary = {}
var _peer_slot: Dictionary = {}    # peer id -> slot (host)
var _guest_records: Dictionary = {}   # Steam ID -> {data, left_day} (host's save, world section "coop")
var _remote: Dictionary = {}       # slot -> {root, tag, sign, pop, target, yaw, pop_t}
var _state_t: float = 0.0
var _sync_t: float = 0.0
var _clock: Dictionary = {}        # guest: {t, running, at_s}
var _pair_t: Dictionary = {}       # "a:b" -> real seconds of the last push (Formula 7)
var _offer: Dictionary = {}        # receiver's open pass offer {from, name, strain, gain, until}
## Day, Night & Sleep rule 7: slot -> true while that player lies in bed. The host's from guests'
## "bed" reports; a guest's from the host's "beds" broadcast. This machine's own is Player Controller's.
var _beds: Dictionary = {}
var _join_started_s: float = -1.0
var _join_target: String = ""
var _on_connected: Callable
var _rng := RandomNumberGenerator.new()
## The last refusal or end line shown on this machine (rules 6-8), for the title and tests.
var last_line: String = ""


static func knob_schema() -> KnobSchema:
	return NetRules.knob_schema()


func setup(session: Session, events: EventHub, knobs: Dictionary, save: SaveRegistry) -> void:
	_session = session
	_events = events
	_k = knobs
	_registry = save
	_rng.randomize()
	var def := SectionDef.new()
	def.name = &"coop"
	def.scope = SectionDef.Scope.WORLD
	def.to_plain = func(_p: int) -> Dictionary: return {"guests": _guest_records.duplicate(true)}
	def.from_plain = func(_p: int, d: Dictionary) -> Error:
		_guest_records = (d.get("guests", {}) as Dictionary).duplicate(true)
		return OK
	def.new_game = func(_p: int) -> void: _guest_records = {}
	def.budget_bytes = 80000
	save.register_section(def)


## The modules co-op reaches, all built before this step.
func bind_world(pc: PlayerController, day: DayNightSleep, travel: PondAreaTravel, flow: SceneFlow,
		inv: InventoryStorage, chill: ChillMeterSmoking, strains: StrainsUnlockChain, cat: StrainCatalogue,
		save_load: SaveLoad, input: SettingsInput, interaction: Interaction, casting: CastingTangle,
		bite: BiteTiming, phone: FlipPhone, menus: HomeDockMenus, to_title: Callable) -> void:
	_pc = pc
	_day = day
	_travel = travel
	_flow = flow
	_inv = inv
	_chill = chill
	_strains = strains
	_cat = cat
	_save_load = save_load
	_input = input
	_interaction = interaction
	_casting = casting
	_bite = bite
	_phone = phone
	_to_title = to_title
	travel.set_party(_host_picks, _party_busy, _on_host_trip)
	phone.register_contact_page(&"jordan", jordan_page)
	menus.set_give(give_targets, give)
	interaction.register_owner(&"friend", _friend_query, _friend_use)
	_events.overnight_started.connect(_on_overnight)
	_events.player_state_changed.connect(_on_player_state)
	_events.day_started.connect(func(_d: int) -> void:
		if _role == Role.HOST:
			_beds.clear()   # the new day: everyone wakes up out of bed (Day, Night & Sleep rule 9)
			_broadcast_beds())
	day.set_party(bed_party)
	_events.fish_hooked.connect(func(p: int, _r: CatchResult) -> void:
		if p == _session.local_player():
			_send_state(true))


## Where a guest goes when its session ends (Main's rebuild; captures record the line instead).
func set_to_title(to_title: Callable) -> void:
	_to_title = to_title


## Sets the transport (Main, from SteamPlatform); without one a debug build uses ENet.
func set_transport(transport: NetTransport) -> void:
	_transport = transport


func transport() -> NetTransport:
	if _transport == null:
		_transport = NetTransport.make(null, OS.is_debug_build(), OS.get_process_id())
	return _transport


## Rule 2: co-op needs a transport. Debug builds have ENet; release builds need Steam lobbies, which
## are not verified yet (ADR-0015 items 4-5), so a release build still reads "No signal.".
func available() -> bool:
	return transport().can_connect()


func role() -> Role:
	return _role


func is_guest() -> bool:
	return _role == Role.GUEST


func code() -> String:
	return _code


func my_slot() -> int:
	return _my_slot


## Display name of a network slot: "Player 1" for the host (dev builds have no Steam names).
func name_of(slot: int) -> String:
	return String(_slots.get(slot, {}).get("name", "Player %d" % (slot + 1)))


func host_name() -> String:
	return name_of(0)


## Slot -> name of everyone in the session, this machine included.
func roster() -> Dictionary:
	var out := {}
	for s: int in _slots:
		out[s] = name_of(s)
	return out


## True while any guest slot is filled (Settings & Input rule 17's "another player is connected").
func others_connected() -> bool:
	return _slots.size() > 1


# --- Opening, joining, leaving (rules 3-8) ------------------------------------------------------

## Rule 3, "Go Fishin'?": the solo game becomes the Host with a fresh code. A second press while
## open answers with the same code. [param port] 0 uses dev_port.
func host_session(port: int = 0) -> Error:
	if _role == Role.GUEST:
		return ERR_UNAVAILABLE
	if _role == Role.HOST:
		_open = true
		if _code.is_empty():
			_code = NetRules.draw_code(_rng)
		return OK
	if not available():
		return ERR_UNAVAILABLE
	if _flow != null and _flow.busy():
		return ERR_BUSY
	_peer = transport().create_host(port if port > 0 else int(_k["dev_port"]), NetRules.MAX_PLAYERS - 1)
	if _peer == null:
		return ERR_CANT_CREATE
	multiplayer.multiplayer_peer = _peer
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	_role = Role.HOST
	_open = true
	_code = NetRules.draw_code(_rng)
	_my_slot = 0
	_local_id = transport().local_id()
	_slots = {0: {"peer": 1, "id": _local_id, "name": transport().local_name("Player 1"), "last_s": _now(), "state": {}}}
	_session.set_coop(true)
	roster_changed.emit()
	return OK


## Rule 3, "Close the pond": no new joins; guests stay. With no guests the game is Solo again.
func close_pond() -> void:
	if _role != Role.HOST:
		return
	_open = false
	_code = ""
	if _slots.size() <= 1:
		_end_transport()
	roster_changed.emit()


## Rule 5: join by address and code (dev builds). Refused codes never connect.
func join_session(address: String, typed_code: String, port: int = 0) -> Error:
	if _role != Role.SOLO or not available():
		return ERR_UNAVAILABLE
	var read := NetRules.read_code(typed_code)
	if read["kind"] == "bad":
		last_line = String(read["line"])
		_say(last_line)
		return ERR_INVALID_PARAMETER
	_peer = transport().create_client(address, port if port > 0 else int(_k["dev_port"]))
	if _peer == null:
		return ERR_CANT_CONNECT
	multiplayer.multiplayer_peer = _peer
	_on_connected = func() -> void:
		_to_host.rpc_id(1, {"k": "hello", "code": String(read["code"]), "via_invite": false,
			"version": _version(), "id": _local_id, "name": transport().local_name("")})
	multiplayer.connected_to_server.connect(_on_connected, CONNECT_ONE_SHOT)
	multiplayer.server_disconnected.connect(_on_host_lost, CONNECT_ONE_SHOT)
	_role = Role.GUEST
	_local_id = transport().local_id()
	_join_started_s = _now()
	_join_target = address
	_save_load.guest = true
	_say("Paddling over to %s…" % address)
	return OK


## Rule 7: Bounce. The guest's record goes to the host; this game writes nothing.
func leave_session() -> void:
	if _role == Role.GUEST:
		if _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			_to_host.rpc_id(1, {"k": "bye", "record": _registry.player_record(_session.local_player())})
			# ENet: let the bye go out before the disconnect. Other transports close in _end_guest.
			if _peer is ENetMultiplayerPeer:
				var host_link := (_peer as ENetMultiplayerPeer).get_peer(1)
				if host_link != null:
					host_link.peer_disconnect_later()
		_end_guest("")
	elif _role == Role.HOST:
		end_session()


## Rule 8: the host's Turn & Burn or quit ends the session for everyone.
func end_session() -> void:
	if _role != Role.HOST:
		return
	for s: int in _slots:
		if s != 0:
			_to_peer.rpc_id(int(_slots[s]["peer"]), {"k": "end", "line": "%s called it a night." % host_name()})
	_peer.poll()
	_end_transport()


## Rule 8, "Send home": removes one guest as a leave.
func send_home(slot: int) -> bool:
	if _role != Role.HOST or not _slots.has(slot) or slot == 0:
		return false
	_to_peer.rpc_id(int(_slots[slot]["peer"]), {"k": "sent_home", "line": "%s sent you home." % host_name()})
	_peer.poll()
	_drop_guest(slot)
	return true


func _end_transport() -> void:
	for s: int in _remote.keys():
		_remove_remote(s)
	if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)
	if _on_connected.is_valid() and multiplayer.connected_to_server.is_connected(_on_connected):
		multiplayer.connected_to_server.disconnect(_on_connected)
	if multiplayer.server_disconnected.is_connected(_on_host_lost):
		multiplayer.server_disconnected.disconnect(_on_host_lost)
	if _peer != null:
		_peer.close()
	multiplayer.multiplayer_peer = null
	_peer = null
	_role = Role.SOLO
	_open = false
	_code = ""
	_slots = {}
	_peer_slot = {}
	_beds = {}
	if _session != null:
		_session.set_coop(false)
	roster_changed.emit()


## Cosmetics rules 12-13: friends' looks travel with the state; the host's decor is sent on join
## and on change, and a guest's Decor section is read-only.
func set_cosmetics(c: Cosmetics) -> void:
	_cosmetics = c
	c.set_coop(is_guest, func() -> String: return host_name())
	c.decor_changed.connect(func() -> void:
		if _role == Role.HOST:
			_broadcast({"k": "decor", "decor": c.decor_plain()}))


func _end_guest(line: String) -> void:
	if _cosmetics != null:
		_cosmetics.set_host_decor({})
	_end_transport()
	if _day != null:
		_day.follower = false
	last_line = line
	if _to_title.is_valid():
		_to_title.call(line)


func _on_host_lost() -> void:
	if _role == Role.GUEST:
		_end_guest("Lost %s's pond. Nothing of yours changed." % host_name())


func _on_peer_disconnected(peer_id: int) -> void:
	if _peer_slot.has(peer_id):
		_drop_guest(int(_peer_slot[peer_id]))


## Rule 7 on the host: the record is kept, the body removes, everyone sees "[name] paddled home."
func _drop_guest(slot: int, record: Dictionary = {}) -> void:
	if not _slots.has(slot):
		return
	var g: Dictionary = _slots[slot]
	if not record.is_empty():
		_guest_records[String(g["id"])] = {"data": record, "left_day": _day.day_number}
	_peer_slot.erase(int(g["peer"]))
	_slots.erase(slot)
	_beds.erase(slot)
	_remove_remote(slot)
	var line := "%s paddled home." % String(g["name"])
	_say(line)
	_broadcast({"k": "left", "slot": slot, "line": line})
	_broadcast_roster()
	_broadcast_beds()
	if not _open and _slots.size() <= 1:
		_end_transport()
	# Day, Night & Sleep Formula 4: they stop counting; if everyone left is in bed, the night starts now.
	if _day != null:
		_day.check_beds()


# --- Messages -------------------------------------------------------------------------------------

@rpc("any_peer", "call_remote", "reliable")
func _to_host(msg: Dictionary) -> void:
	if _role != Role.HOST:
		return
	var sender := multiplayer.get_remote_sender_id()
	var k := String(msg.get("k", ""))
	if k == "hello":
		_on_hello(sender, msg)
		return
	if not _peer_slot.has(sender):
		return   # a peer may only speak for its own, accepted slot (ADR-0015 point 1)
	var slot: int = _peer_slot[sender]
	_slots[slot]["last_s"] = _now()
	match k:
		"bye":
			_drop_guest(slot, msg.get("record", {}))
		"record":
			_guest_records[String(_slots[slot]["id"])] = {"data": msg.get("record", {}), "left_day": _day.day_number}
		"bed":
			# Day, Night & Sleep rule 7: a guest lay down or got up (its Player Controller's state).
			if bool(msg.get("in", false)):
				_beds[slot] = true
			else:
				_beds.erase(slot)
			_broadcast_beds()
			_day.check_beds()
		"relay":
			var to := int(msg.get("to", -1))
			var inner: Dictionary = msg.get("msg", {})
			inner["from"] = slot
			if to == 0:
				_on_relayed(inner)
			elif _slots.has(to):
				_to_peer.rpc_id(int(_slots[to]["peer"]), {"k": "relayed", "msg": inner})


@rpc("authority", "call_remote", "reliable")
func _to_peer(msg: Dictionary) -> void:
	if _role != Role.GUEST:
		return
	match String(msg.get("k", "")):
		"welcome":
			_on_welcome(msg)
		"refused":
			_end_guest(String(msg["line"]))
		"end", "sent_home":
			_end_guest(String(msg["line"]))
		"roster":
			_set_roster(msg["roster"])
		"left":
			_remove_remote(int(msg["slot"]))
			_say(String(msg["line"]))
		"clock":
			_clock = {"t": float(msg["t"]), "running": bool(msg["running"]), "at_s": _now()}
			_day.day_number = int(msg["day"])
		"travel":
			var kind := StringName(String(msg["kind"]))
			var slot := _my_slot
			# Rule 13: each guest arrives at the destination's entry point for their own slot (Formula 9's spacing).
			_travel.follow(_session.local_player(), kind, StringName(String(msg["area"])), StringName(String(msg["pond"])),
				func(pl: int, lvl: AreaRoot, put_in: bool) -> void:
					var kayak := kind == &"push_off" or put_in
					var base := lvl.launch_point.global_transform if kayak else \
						(lvl.disembark_point.global_transform if kind == &"climb_out" else lvl.wake_point(pl))
					_pc.set_travel_state(pl, &"kayak" if kayak else &"on_foot")
					_pc.place(pl, NetRules.join_position(base, slot + 1, float(_k["join_spacing_m"]))))
		"overnight":
			_day.start_overnight(&"host")
		"beds":
			_beds = {}
			for key: Variant in msg.get("beds", {}):
				if bool(msg["beds"][key]):
					_beds[int(key)] = true
		"decor":
			if _cosmetics != null:
				_cosmetics.set_host_decor(msg["decor"])
		"push":
			var v: Array = msg["impulse"]
			_pc.apply_push(_session.local_player(), Vector2(float(v[0]), float(v[1])), int(msg.get("from", 0)))
		"relayed":
			_on_relayed(msg["msg"])


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _state(msg: Dictionary) -> void:
	if _role == Role.HOST:
		var sender := multiplayer.get_remote_sender_id()
		if not _peer_slot.has(sender):
			return
		var slot: int = _peer_slot[sender]
		_slots[slot]["last_s"] = _now()
		_slots[slot]["state"] = msg
	elif _role == Role.GUEST:
		for key: Variant in msg.get("all", {}):
			var slot := int(key)
			if slot != _my_slot and _slots.has(slot):
				_slots[slot]["state"] = msg["all"][key]


## Rule 6: the host decides every join.
func _on_hello(sender: int, hello: Dictionary) -> void:
	var ids: Array = []
	for s: int in _slots:
		if s != 0:
			ids.append(String(_slots[s]["id"]))
	var pond := {"code": _code, "open": _open, "version": _version(), "host_id": _local_id, "ids": ids, "host_name": host_name()}
	var h := {"code": String(hello.get("code", "")), "via_invite": false, "version": String(hello.get("version", "")),
		"steam_id": String(hello.get("id", ""))}
	var line := NetRules.join_refusal(h, pond)
	if not line.is_empty():
		_to_peer.rpc_id(sender, {"k": "refused", "line": line})
		return
	var slot := NetRules.free_slot(_slots.keys())
	var id := String(hello["id"])
	var given := String(hello.get("name", "")).strip_edges().left(32)
	_slots[slot] = {"peer": sender, "id": id, "name": given if not given.is_empty() else "Player %d" % (slot + 1),
		"last_s": _now(), "state": {}}
	_peer_slot[sender] = slot
	var rec: Dictionary = _guest_records.get(id, {})
	_to_peer.rpc_id(sender, {"k": "welcome", "slot": slot, "roster": _roster_plain(), "first": rec.is_empty(),
		"record": rec.get("data", {}), "t": _day.time_of_day, "day": _day.day_number,
		"area": String(_travel.current_area()), "pond": String(_travel.current_pond())})
	if _cosmetics != null:
		_to_peer.rpc_id(sender, {"k": "decor", "decor": _cosmetics.decor_plain()})
	_say("%s joined." % name_of(slot))
	_broadcast_roster()
	_broadcast_beds()   # a joiner counts as up, and sees who is already in bed


func _on_welcome(msg: Dictionary) -> void:
	_my_slot = int(msg["slot"])
	_set_roster(msg["roster"])
	_join_started_s = -1.0
	_session.set_coop(true)
	_day.follower = true
	_day.day_number = int(msg["day"])
	_day.time_of_day = float(msg["t"])
	_clock = {"t": float(msg["t"]), "running": true, "at_s": _now()}
	var rec: Dictionary = msg.get("record", {})
	if not rec.is_empty():
		_registry.restore_player(_session.local_player(), rec)
		if _cosmetics != null:
			_cosmetics.backfill(_session.local_player())   # Cosmetics rule 10: silent, seen
	var slot := _my_slot
	_travel.follow(_session.local_player(), &"join", StringName(String(msg["area"])), StringName(String(msg["pond"])),
		func(pl: int, lvl: AreaRoot, put_in: bool) -> void:
			# Formula 9: the GDD's slot is ours + 1. A put-in level starts the guest in the kayak.
			var at := NetRules.join_position(lvl.launch_point.global_transform if put_in else lvl.join_point.global_transform,
				slot + 1, float(_k["join_spacing_m"]))
			_pc.set_travel_state(pl, &"kayak" if put_in else &"on_foot")
			_pc.place(pl, at))
	if bool(msg.get("first", false)):
		_say("Fishing at %s's: what you catch here stays in %s's world. Your looks come home with you." % [host_name(), host_name()])
	else:
		_say("Back at %s's pond." % host_name())
	roster_changed.emit()


func _set_roster(r: Dictionary) -> void:
	var keep := _slots.duplicate()
	_slots = {}
	for key: Variant in r:
		var s := int(key)
		_slots[s] = {"name": String(r[key]), "state": keep.get(s, {}).get("state", {}), "last_s": _now()}
	for s: int in _remote.keys():
		if not _slots.has(s):
			_remove_remote(s)
	roster_changed.emit()


func _roster_plain() -> Dictionary:
	var out := {}
	for s: int in _slots:
		out[str(s)] = name_of(s)
	return out


func _broadcast_roster() -> void:
	_broadcast({"k": "roster", "roster": _roster_plain()})
	roster_changed.emit()


func _broadcast(msg: Dictionary) -> void:
	if _role != Role.HOST:
		return
	for s: int in _slots:
		if s != 0:
			_to_peer.rpc_id(int(_slots[s]["peer"]), msg)


## Sends [param msg] to the machine of [param slot] (through the host when we are a guest).
func _send_to_slot(slot: int, msg: Dictionary) -> void:
	if slot == _my_slot:
		var m := msg.duplicate()
		m["from"] = _my_slot
		_on_relayed(m)
	elif _role == Role.HOST:
		var m2 := msg.duplicate()
		m2["from"] = 0
		_to_peer.rpc_id(int(_slots[slot]["peer"]), {"k": "relayed", "msg": m2})
	elif _role == Role.GUEST:
		_to_host.rpc_id(1, {"k": "relay", "to": slot, "msg": msg})


# --- Per frame ------------------------------------------------------------------------------------

func tick(delta: float) -> void:
	if _role == Role.SOLO:
		return
	var now := _now()
	_state_t -= delta
	if _state_t <= 0.0:
		_state_t = 1.0 / float(_k["state_hz"])
		_send_state(false)
	if _role == Role.HOST:
		_sync_t -= delta
		if _sync_t <= 0.0:
			_sync_t = float(_k["clock_sync_s"])
			_broadcast({"k": "clock", "t": _day.time_of_day, "running": _session.game_dt(1.0) > 0.0, "day": _day.day_number})
		for s: int in _slots.keys():
			if s != 0 and NetRules.timed_out(now, float(_slots[s]["last_s"]), float(_k["disconnect_timeout_s"])):
				_drop_guest(s)   # Formula 4: silence counts as a leave
		_bumps(now)
	elif _role == Role.GUEST:
		if _join_started_s >= 0.0 and NetRules.timed_out(now, _join_started_s, float(_k["join_timeout_s"])):
			_end_guest("Couldn't reach %s. Try again?" % _join_target)
			return
		_follow_clock(delta, now)
	_draw_remotes(delta)
	_tick_offer(now)


## Rule 21's plain state, 20 Hz: the guest sends its own; the host relays everyone's.
func _send_state(_now_too: bool) -> void:
	var p := _session.local_player()
	var pos := _pc.position(p)
	var v := _pc.velocity_2d(p)
	var mine := {"p": [pos.x, pos.y, pos.z], "y": _pc.yaw_deg(p), "st": String(_pc.state(p)), "v": [v.x, v.y],
		"c": _chill.chill_state(p), "yl": _chill.is_yak_locked(p), "fo": _bite.catch_in_progress(p) if _bite != null else false,
		"cap": _pc.is_capsized(p), "pond": String(_travel.current_pond())}
	if _cosmetics != null:
		mine["lk"] = _cosmetics.look_ids()
	if _role == Role.GUEST:
		if _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _join_started_s < 0.0:
			_state.rpc_id(1, mine)
	elif _role == Role.HOST:
		_slots[0]["state"] = mine
		var all := {}
		for s: int in _slots:
			all[str(s)] = _slots[s]["state"]
		for s: int in _slots:
			if s != 0:
				_state.rpc_id(int(_slots[s]["peer"]), {"all": all})


## Formula 3 on a guest.
func _follow_clock(delta: float, now: float) -> void:
	if _clock.is_empty() or _day == null:
		return
	var since := now - float(_clock["at_s"])
	var t := NetRules.clock_follow(_day.time_of_day, float(_clock["t"]), bool(_clock["running"]), _day.clock_rate(),
		0.0, since, minf(delta, 0.1), float(_k["clock_converge_s"]), float(_k["clock_snap_s"]))
	_day.follow_to(t)


## Formula 7 on the host: every kayak pair in contact, one push each, sent to the body's owner.
func _bumps(now: float) -> void:
	var slots: Array = _slots.keys()
	var radius := 0.6
	for i in slots.size():
		for j in range(i + 1, slots.size()):
			var a: Dictionary = _slots[slots[i]]["state"]
			var b: Dictionary = _slots[slots[j]]["state"]
			if a.get("st", "") != "kayak" or b.get("st", "") != "kayak":
				continue
			var pa := Vector2(float(a["p"][0]), float(a["p"][2]))
			var pb := Vector2(float(b["p"][0]), float(b["p"][2]))
			if pa.distance_to(pb) > radius * 2.0 or pa.distance_to(pb) < 0.001:
				continue
			var key := "%d:%d" % [slots[i], slots[j]]
			var recently := now - float(_pair_t.get(key, -100.0)) < float(_k["bump_pair_gap_s"])
			var push := NetRules.bump_push(Vector2(float(a["v"][0]), float(a["v"][1])), Vector2(float(b["v"][0]), float(b["v"][1])),
				(pb - pa).normalized(), float(_k["bump_impulse_scale"]), float(_k["bump_min_mps"]), recently)
			if push.is_empty():
				continue
			_pair_t[key] = now
			_push(int(slots[i]), push["a"], int(slots[j]))
			_push(int(slots[j]), push["b"], int(slots[i]))


func _push(slot: int, impulse: Vector2, source: int) -> void:
	if slot == 0:
		_pc.apply_push(_session.local_player(), impulse, source)
	else:
		_to_peer.rpc_id(int(_slots[slot]["peer"]), {"k": "push", "impulse": [impulse.x, impulse.y], "from": source})


## Host only: a test hook that feeds a remote state as if it had arrived (no network).
func debug_inject_state(slot: int, st: Dictionary) -> void:
	if _slots.has(slot):
		_slots[slot]["state"] = st
		_slots[slot]["last_s"] = _now()


# --- Seeing friends (rule 21) ---------------------------------------------------------------------

func _draw_remotes(delta: float) -> void:
	var here := String(_travel.current_pond())
	for s: int in _slots:
		if s == _my_slot:
			continue
		var st: Dictionary = _slots[s].get("state", {})
		if st.is_empty() or String(st.get("pond", here)) != here:
			if _remote.has(s):
				_remove_remote(s)
			continue
		if not _remote.has(s):
			_make_remote(s)
		var r: Dictionary = _remote[s]
		var root: Node3D = r["root"]
		var target := Vector3(float(st["p"][0]), float(st["p"][1]), float(st["p"][2]))
		root.global_position = root.global_position.lerp(target, clampf(delta / maxf(0.01, float(_k["remote_interp_delay_s"])), 0.0, 1.0)) \
			if root.global_position.distance_to(target) < 5.0 else target
		root.rotation.y = deg_to_rad(float(st.get("y", 0.0)))
		var kayak := String(st.get("st", "")) == "kayak"
		(r["hull"] as Node3D).visible = kayak
		(r["body"] as Node3D).position.y = 0.2 if kayak else 0.85
		var tag: Label3D = r["tag"]
		var badges := ["Sober", "Buzzed", "Toasted", "Baked", "Zonked"]
		tag.text = "%s  ·  %s" % [name_of(s), badges[clampi(int(st.get("c", 0)), 0, 4)]]
		(r["sign"] as Label3D).visible = bool(st.get("yl", false))
		if bool(st.get("fo", false)) and not bool(r["fo_was"]):
			r["pop_t"] = float(_k["fish_on_pop_s"])
		r["fo_was"] = bool(st.get("fo", false))
		r["pop_t"] = maxf(0.0, float(r["pop_t"]) - delta)
		(r["pop"] as Label3D).visible = float(r["pop_t"]) > 0.0
		(r["rod"] as Node3D).visible = kayak
		var lk: Dictionary = st.get("lk", {})
		if _cosmetics != null and lk != r.get("lk", {}):
			r["lk"] = lk
			_dress_remote(s, r, _cosmetics.friend_colours(lk))


## Cosmetics rule 13: a friend's hat, jacket, kayak, rod and smoke skins as colour swaps; Stock
## where a slot is empty or unknown.
func _dress_remote(s: int, r: Dictionary, cols: Dictionary) -> void:
	var stock := {"jacket": [Color("#d86a3a"), Color("#3a8ad8"), Color("#8ad83a"), Color("#d8c83a")][s % 4],
		"kayak": Color("#c8402a"), "hat": Color("#3a3a3a"), "rod": Color("#8a7a5a"), "smoke": Color("#e8e0d0")}
	for slot: String in stock:
		var node: MeshInstance3D = r["body" if slot == "jacket" else ("hull" if slot == "kayak" else slot)]
		var m := StandardMaterial3D.new()
		m.albedo_color = cols.get(slot, stock[slot])
		node.material_override = m


func _make_remote(s: int) -> void:
	var root := Node3D.new()
	root.name = "Remote%d" % s
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.3
	cap.height = 1.7
	body.mesh = cap
	var mat := StandardMaterial3D.new()
	mat.albedo_color = [Color("#d86a3a"), Color("#3a8ad8"), Color("#8ad83a"), Color("#d8c83a")][s % 4]
	body.material_override = mat
	root.add_child(body)
	var hull := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.7, 0.3, 2.6)
	hull.mesh = box
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color("#c8402a")
	hull.material_override = hm
	root.add_child(hull)
	var hat := MeshInstance3D.new()
	var hm2 := CylinderMesh.new()
	hm2.top_radius = 0.2
	hm2.bottom_radius = 0.33
	hm2.height = 0.22
	hat.mesh = hm2
	hat.position.y = 0.85
	body.add_child(hat)
	var rod := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(0.04, 0.04, 2.0)
	rod.mesh = rm
	rod.position = Vector3(0.35, 0.9, -0.8)
	rod.rotation_degrees.x = 25.0
	root.add_child(rod)
	var smoke := MeshInstance3D.new()
	var smm := BoxMesh.new()
	smm.size = Vector3(0.08, 0.08, 0.25)
	smoke.mesh = smm
	smoke.position = Vector3(-0.3, 0.2, -0.25)
	body.add_child(smoke)
	var tag := _label(2.2, 48, Color.WHITE)
	root.add_child(tag)
	var sign := _label(2.9, 96, Color("#ff4a8a"))
	sign.text = "YAK LOCKED"
	root.add_child(sign)
	var pop := _label(3.6, 80, Color("#ff5a2a"))
	pop.text = "FISH ON!"
	pop.visible = false
	root.add_child(pop)
	var target := Interactable.new()
	target.owner_kind = &"friend"
	target.id = StringName(str(s))
	target.collision_layer = CollisionLayers.INTERACTABLE
	var shape := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.0
	shape.shape = sph
	shape.position.y = 0.6
	target.add_child(shape)
	root.add_child(target)
	_pc.players_root().add_child(root)
	_interaction.add_interactable(target)
	var st: Dictionary = _slots[s]["state"]
	root.global_position = Vector3(float(st["p"][0]), float(st["p"][1]), float(st["p"][2]))
	_remote[s] = {"root": root, "body": body, "hull": hull, "tag": tag, "sign": sign, "pop": pop, "target": target, "pop_t": 0.0, "fo_was": false,
		"hat": hat, "rod": rod, "smoke": smoke}
	_dress_remote(s, _remote[s], {})


func _label(y: float, size: int, col: Color) -> Label3D:
	var l := Label3D.new()
	l.position.y = y
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = size
	l.pixel_size = 0.005
	l.modulate = col
	l.outline_size = 12
	l.no_depth_test = true
	return l


func _remove_remote(s: int) -> void:
	if not _remote.has(s):
		return
	var r: Dictionary = _remote[s]
	if _interaction != null:
		_interaction.remove_interactable(r["target"])
	(r["root"] as Node).queue_free()
	_remote.erase(s)


## Where a friend is drawn (horizontal), for Formulas 6 and rule 19.
func friend_position(slot: int) -> Vector3:
	if _remote.has(slot):
		return (_remote[slot]["root"] as Node3D).global_position
	var st: Dictionary = _slots.get(slot, {}).get("state", {})
	return Vector3(float(st["p"][0]), float(st["p"][1]), float(st["p"][2])) if st.has("p") else Vector3(INF, INF, INF)


# --- Passing a joint (rule 18) ---------------------------------------------------------------------

func _pass_target() -> int:
	var p := _session.local_player()
	var me := _pc.position(p)
	var aim3 := _pc.aim_direction(p)
	var friends := {}
	for s: int in _slots:
		if s != _my_slot:
			var f := friend_position(s)
			if f.x != INF:
				friends[s] = Vector2(f.x, f.z)
	return NetRules.pass_target(Vector2(me.x, me.z), Vector2(aim3.x, aim3.z).normalized(), friends,
		float(_k["pass_range_m"]), float(_k["pass_cone_deg"]))


func _friend_query(p: int, id: StringName) -> Dictionary:
	var slot := int(String(id))
	var ok := _pc.state(p) in [&"on_foot", &"kayak"] and not _chill.pass_offer(p).is_empty() and _pass_target() == slot
	return {"usable": ok, "verb": "Pass to", "label": name_of(slot)}


func _friend_use(p: int, id: StringName) -> void:
	var slot := int(String(id))
	var offer := _chill.pass_offer(p)
	if offer.is_empty() or _pass_target() != slot:
		return
	_say("Passing to %s…" % name_of(slot))
	_send_to_slot(slot, {"k": "pass_offer", "name": name_of(_my_slot), "strain": offer["strain"], "gain": offer["gain"]})


## Rule 18 for tests and the dev console: offer the chosen kind to [param slot] without aiming.
func pass_to(slot: int) -> bool:
	var offer := _chill.pass_offer(_session.local_player())
	if offer.is_empty() or not _slots.has(slot):
		return false
	_say("Passing to %s…" % name_of(slot))
	_send_to_slot(slot, {"k": "pass_offer", "name": name_of(_my_slot), "strain": offer["strain"], "gain": offer["gain"]})
	return true


## The receiver presses interact while the offer shows (with nothing else focused).
func take_offer() -> void:
	if _offer.is_empty():
		return
	var o := _offer
	_offer = {}
	var p := _session.local_player()
	var why := _chill.shared_hit_refusal(p)
	if not _pc.state(p) in [&"on_foot", &"kayak", &"in_bed"]:
		why = &"state"
	_send_to_slot(int(o["from"]), {"k": "pass_take", "strain": o["strain"], "refusal": String(why), "name": name_of(_my_slot)})


func _tick_offer(now: float) -> void:
	if _offer.is_empty():
		return
	if now >= float(_offer["until"]):
		_send_to_slot(int(_offer["from"]), {"k": "pass_ignored", "name": name_of(_my_slot)})
		_offer = {}
		return
	if _input.pressed(&"interact") and _interaction.focused(_session.local_player()) == null:
		take_offer()


func _on_relayed(m: Dictionary) -> void:
	var p := _session.local_player()
	match String(m.get("k", "")):
		"pass_offer":
			if not _offer.is_empty():
				return   # one offer at a time; the second waits (the giver may offer again)
			_offer = {"from": int(m["from"]), "name": String(m["name"]), "strain": String(m["strain"]),
				"gain": float(m["gain"]), "until": _now() + float(_k["pass_offer_s"])}
			_say("%s's passing %s: E to hit it" % [String(m["name"]), _cat.display_name(StringName(String(m["strain"])))])
		"pass_take":
			var friend := String(m["name"])
			var why := String(m["refusal"])
			var strain := StringName(String(m["strain"]))
			var offer := _chill.pass_offer(p)
			if why == "yak_locked":
				_say("%s's too baked" % friend)
			elif why == "munchies":
				_say("%s's got the munchies" % friend)
			elif not why.is_empty():
				_say("%s can't take it right now" % friend)
			elif offer.is_empty() or _inv.take_mg(p, strain, int(offer["mg"])) <= 0:
				_say("Out of %s" % _cat.display_name(strain))
			else:
				_send_to_slot(int(m["from"]), {"k": "pass_hit", "strain": String(strain), "gain": float(offer["gain"]), "name": name_of(_my_slot)})
		"pass_hit":
			var strain2 := StringName(String(m["strain"]))
			var unlocked := _strains.can_buy(p, StrainCatalogue.strain_of(strain2))
			_chill.apply_shared_hit(p, strain2, float(m["gain"]), unlocked)
			_say("Hit %s's %s." % [String(m["name"]), _cat.display_name(strain2)])
		"pass_ignored":
			_say("%s didn't take it." % String(m["name"]))
		"give":
			_on_gift(m)
		"give_result":
			var gk := String(m["kind"])
			var gid := String(m["id"])
			if String(m["line"]).is_empty():
				_inv.take_from_cooler(p, gk, gid, int(m["amount"]))
				_say("Gave %s." % String(m["what"]))
			else:
				_say(String(m["line"]))


# --- Giving (rule 19) ------------------------------------------------------------------------------

## Friends within give_range_m of this player: [{slot, name}] (the Stash's Give rows).
func give_targets(p: int) -> Array:
	var out: Array = []
	if _role == Role.SOLO:
		return out
	var me := _pc.position(p)
	for s: int in _slots:
		if s != _my_slot and friend_position(s).distance_to(me) <= float(_k["give_range_m"]):
			out.append({"slot": s, "name": name_of(s)})
	return out


## Rule 19: food one item per press, weed give_weed_mg per press (or what is left). The friend's
## game checks room and unlock; nothing moves on a refusal.
func give(p: int, slot: int, kind: String, id: String) -> void:
	if friend_position(slot).distance_to(_pc.position(p)) > float(_k["give_range_m"]):
		_say("%s's too far" % name_of(slot))
		return
	var have := _inv.cooler_amount(p, kind, id)
	var amount := mini(have, int(_k["give_weed_mg"])) if kind == "strain" else mini(have, 1)
	if amount <= 0:
		return
	_send_to_slot(slot, {"k": "give", "kind": kind, "id": id, "amount": amount, "name": name_of(_my_slot)})


func _on_gift(m: Dictionary) -> void:
	var p := _session.local_player()
	var kind := String(m["kind"])
	var id := String(m["id"])
	var amount := int(m["amount"])
	var me := name_of(_my_slot)
	var line := ""
	if kind == "strain" and not _strains.can_buy(p, StrainCatalogue.strain_of(StringName(id))):
		line = "%s hasn't earned that one" % me
	elif not _inv.gift_to_cooler(p, kind, id, amount):
		line = "%s's Cooler is full" % me
	var what := ("%.1f g %s" % [amount / 1000.0, _cat.display_name(StringName(id))]) if kind == "strain" else id.replace("_", " ")
	if line.is_empty():
		_say("%s gave you %s." % [String(m["name"]), what])
	_send_to_slot(int(m["from"]), {"k": "give_result", "kind": kind, "id": id, "amount": amount, "line": line, "what": what})


# --- Travel and the overnight (rules 12-13) --------------------------------------------------------

func _host_picks(_p: int) -> String:
	return "%s picks the pond" % host_name() if _role == Role.GUEST else ""


func _party_busy() -> String:
	if _role != Role.HOST:
		return ""
	for s: int in _slots:
		if s != 0 and bool(_slots[s].get("state", {}).get("fo", false)):
			return "%s has a fish on. Heading out after." % name_of(s)
	return ""


func _on_host_trip(kind: StringName, area: StringName, pond: StringName) -> void:
	_broadcast({"k": "travel", "kind": String(kind), "area": String(area), "pond": String(pond)})


func _on_overnight(reason: StringName) -> void:
	if _role == Role.HOST:
		_broadcast({"k": "overnight"})
	elif _role == Role.GUEST and reason == &"host" and _peer != null:
		# The guest's record reaches the host's save with the overnight (rule 17).
		_to_host.rpc_id(1, {"k": "record", "record": _registry.player_record(_session.local_player())})


# --- The bed (Day, Night & Sleep rule 7, Formula 4) ------------------------------------------------

## Day, Night & Sleep's party: this machine's player first, then the others in slot order, each
## {name, me, in_bed}. Empty in solo.
func bed_party() -> Array:
	if _role == Role.SOLO:
		return []
	var out: Array = [{"name": name_of(_my_slot), "me": true, "in_bed": _pc.in_bed(_session.local_player())}]
	var others: Array = _slots.keys()
	others.sort()
	for s: int in others:
		if s != _my_slot:
			out.append({"name": name_of(s), "me": false, "in_bed": _beds.has(s)})
	return out


## This machine's player lay down or got up (any route: the bed, a place, the blackout, the wake):
## a guest reports it to the host; the host tells everyone.
func _on_player_state(p: int, _st: StringName) -> void:
	if p != _session.local_player() or _role == Role.SOLO:
		return
	if _role == Role.GUEST:
		if _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and _join_started_s < 0.0:
			_to_host.rpc_id(1, {"k": "bed", "in": _pc.in_bed(p)})
	else:
		_broadcast_beds()


## The host's bed list to every guest: slot -> in bed, the host's own from its Player Controller.
func _broadcast_beds() -> void:
	if _role != Role.HOST:
		return
	var all := {}
	for s: int in _slots:
		all[str(s)] = _pc.in_bed(_session.local_player()) if s == 0 else _beds.has(s)
	_broadcast({"k": "beds", "beds": all})


# --- Jordan's page (Flip Phone rule 13) ------------------------------------------------------------

## Jordan: "No signal." without a transport; Go Fishin'? / the code and roster / Bounce.
func jordan_page(_p: int) -> Dictionary:
	if not available():
		return {"title": "Jordan (Homie)", "body": "No signal.", "options": []}
	var opts: Array = []
	var body := ""
	match _role:
		Role.SOLO:
			body = "Open your pond so friends can paddle over."
			opts.append({"label": "Go Fishin'?", "action": func() -> void:
				var err := host_session()
				_say("Pond's open. Code %s" % NetRules.show_code(_code) if err == OK else "Couldn't open the pond. Try again?")
				_phone.refresh()})
		Role.HOST:
			body = ("Code: %s" % NetRules.show_code(_code)) if _open else "The pond is closed."
			for s: int in _slots:
				body += "\n%d. %s%s" % [s + 1, name_of(s), " (you)" if s == 0 else ""]
			if _open:
				opts.append({"label": "Close the pond", "action": func() -> void:
					close_pond()
					_phone.refresh()})
			else:
				opts.append({"label": "Go Fishin'?", "action": func() -> void:
					host_session()
					_phone.refresh()})
			for s: int in _slots:
				if s != 0:
					opts.append({"label": "Send home: %s" % name_of(s), "action": func() -> void:
						_phone.confirm("Send %s home?" % name_of(s), func() -> void:
							send_home(s)
							_phone.refresh())})
		Role.GUEST:
			body = "At %s's pond." % host_name()
			for s: int in _slots:
				body += "\n%d. %s%s" % [s + 1, name_of(s), " (you)" if s == _my_slot else ""]
			opts.append({"label": "Bounce", "action": func() -> void:
				_phone.confirm("Paddle home from %s's?" % host_name(), func() -> void: leave_session(), false)})
	return {"title": "Jordan (Homie)", "body": body, "options": opts}


# --- Helpers ---------------------------------------------------------------------------------------

func _say(text: String) -> void:
	if _events != null:
		_events.announce_message_posted(_session.local_player(), text)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _version() -> String:
	return str(ProjectSettings.get_setting(VERSION_SETTING, "0.1"))


func teardown() -> void:
	if _role == Role.HOST:
		end_session()
	elif _role == Role.GUEST:
		leave_session()
