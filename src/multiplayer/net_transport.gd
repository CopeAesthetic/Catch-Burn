class_name NetTransport
extends RefCounted
## ADR-0015 point 2: the transport choice behind one factory, so the rest of NetSession is
## transport-blind. Release builds use Steam (a SteamMultiplayerPeer over Steam lobbies and relay);
## development, CI and the no-Steam case use ENet by direct address with a "dev:<n>" identity.
##
## Status (2026-12-21): GodotSteam 4.24 is installed and loads in 4.7.2; SteamMultiplayerPeer exists
## (verification items 1 and 3, class half). Lobby host/join (items 4, 5, 7) is not verified, so the
## Steam kind supplies identity and names only and co-op still connects over ENet. `can_connect()`
## says which: NetSession opens no Steam lobby until the spike passes (ADR-0015 Guidelines).

enum Kind { NONE, ENET, STEAM }

var kind: Kind = Kind.NONE
var _platform: SteamPlatform
var _debug: bool = false
var _dev_id: String = ""


## Picks the transport: STEAM when Steam is up, ENET in a debug build without Steam, NONE otherwise
## (a release build without Steam has no co-op: Jordan reads "No signal.", Multiplayer rule 2).
static func make(platform: SteamPlatform, debug: bool, dev_n: int) -> NetTransport:
	var t := NetTransport.new()
	t._platform = platform
	t._debug = debug
	t._dev_id = "dev:%d" % dev_n
	if platform != null and platform.is_up():
		t.kind = Kind.STEAM
	elif debug:
		t.kind = Kind.ENET
	else:
		t.kind = Kind.NONE
	return t


## True when this build can open or join a session right now. Steam lobbies are not verified yet
## (ADR-0015 items 4-5), so a Steam build connects over ENet in debug builds only.
func can_connect() -> bool:
	return _debug


## The network identity of this machine's player: the Steam ID (decimal string) when Steam is up,
## else "dev:<n>" in a debug build (never written to a real profile's save; ADR-0015 point 2).
func local_id() -> String:
	if kind == Kind.STEAM:
		var id := _platform.local_steam_id()
		if not id.is_empty():
			return id
	return _dev_id


## The local player's display name: the Steam persona when Steam is up, else [param fallback].
func local_name(fallback: String) -> String:
	if kind == Kind.STEAM:
		var n := _platform.persona_name().strip_edges()
		if not n.is_empty():
			return n
	return fallback


## Opens a host peer. ENet by port until Steam lobbies pass the spike.
func create_host(port: int, max_clients: int) -> MultiplayerPeer:
	if not can_connect():
		return null
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(port, max_clients) != OK:
		return null
	return peer


## Opens a client peer to [param address]:[param port] (ENet until Steam lobbies pass the spike).
func create_client(address: String, port: int) -> MultiplayerPeer:
	if not can_connect():
		return null
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address, port) != OK:
		return null
	return peer


## The transport's name for logs and the Jordan page.
func kind_name() -> String:
	return ["none", "enet", "steam"][kind]
