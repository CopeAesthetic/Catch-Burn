# ADR-0015: Net Transport and Replication

## Status
Accepted

## Date
2026-12-16

## Last Verified
2026-12-21 (GodotSteam 4.24 installed; spike items 1, 3 (class) and 6 checked on macOS; see the note below)

## Decision Makers
Drafted by technical-director with `/architecture-decision` in a non-interactive run the owner pre-approved (2026-12-16). No owner choice has been taken on this ADR yet; every decision marked **Owner-confirmed default (2026-12-16):** was taken as the recommended option. The Multiplayer GDD (Alpha) is not written; this ADR fixes the transport and authority seams the MVP and Vertical Slice code must already respect, and leaves session design (lobbies, codes, co-op clock, co-op Travel) to that GDD.

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

> **Spike progress note (2026-12-21, owner request "download GodotSteam and start that process"):**
> GodotSteam GDExtension 4.24 (Steamworks 1.65) is installed at `res://addons/godotsteam/`; the
> reference this ADR asked for is `docs/engine-reference/godotsteam/VERSION.md`. Checked on Godot
> 4.7.2, macOS: **item 1** the extension loads (`Steam` singleton, version 4.24); **item 2, half** —
> `steamInitEx` returns `{status, verbal}` and fails in 1 ms without the client, so a no-Steam start
> never blocks; **item 3, class half** — `SteamMultiplayerPeer` (a `MultiplayerPeerExtension`) exists
> with `host_with_lobby` / `connect_to_lobby` / `get_steam_id_for_peer_id`; **item 6** — 4.24 has no
> Deck query, so Deck detection reads the `SteamDeck` environment variable. Point 2's factory is
> built: `NetTransport` (`src/multiplayer/net_transport.gd`) over `SteamPlatform`
> (`src/multiplayer/steam_platform.gd`); Main starts Steam once per process with app id 480 and pumps
> callbacks; NetSession's identity is the Steam ID and its names are Steam personas when Steam is up.
> **Still owed before any Steam co-op story** (this ADR's Guidelines): items 2 (signed-in init and the
> 64-bit ID), 3 (RPCs over the Steam peer), 4 (lobbies), 5 (auth), 7 (relay RTT), 8 (overlay quit),
> and item 1 on Windows and in signed macOS exports. Until then sessions still connect over ENet in
> debug builds and a release build reads "No signal.".

> ### ⚠ NOT SOURCEABLE: written without a GodotSteam reference
> architecture.md (NOT SOURCEABLE row 3, QQ-08) asked for a GodotSteam reference **before** this ADR. None exists in `docs/engine-reference/` (and GodotSteam is a third-party GDExtension, not engine API). This ADR was written anyway, on the owner's instruction. **Every GodotSteam behaviour it relies on is a NOT SOURCEABLE verification item under Engine Compatibility, verified in the first Multiplayer story (a transport spike) before any other co-op story starts.** The Godot side (`MultiplayerPeer`, `ENetMultiplayerPeer`, `SceneMultiplayer`, `@rpc`) is sourced in `modules/networking.md`. **The MVP and the Vertical Slice use no Steam API and build no transport**; nothing here changes MVP code beyond rules it already follows (ADR-0002's `request`, slots, plain values). Per the coordination rules, GodotSteam's own repository is never contacted; findings go to a draft only.

## Summary
Co-op (Alpha, up to four players) needs a transport, a host-authority model, a rule for timing a guest's 1.5 s hook-set over the network, a way for the host's kayak-bump decisions to reach a guest's body, a round trip for Interaction's shared objects, and the co-op half of Save/Load (joins, leaves, guest records by Steam ID), but none is decided and the GodotSteam reference does not exist. This ADR puts one `NetSession` Foundation node behind ADR-0002's `Session.request` seam, carrying plain-value messages over Godot's `SceneMultiplayer` RPCs on a `SteamMultiplayerPeer` (ENet for development and as fallback), with the host authoritative for shared state and every saved player section, each player authoritative for their own body and skill minigames, the hook-set timed on the guest's screen within a bounded allowance, and joins and leaves applied to ADR-0008's record map at the GDD's moments.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript; GodotSteam (GDExtension) at Alpha |
| **Domain** | Networking |
| **Layer** | Foundation (the transport behind Session's authority seam) |
| **Knowledge Risk** | LOW for Godot networking (`modules/networking.md`: no API changes 4.5–4.7). **HIGH for GodotSteam**: not in the local reference; its 4.7 build is untested here (architecture.md: "GDExtension 4.24 claims 4.4+, untested") |
| **References Consulted** | `docs/engine-reference/godot/modules/networking.md` (`ENetMultiplayerPeer`, `@rpc` modes, `SceneMultiplayer.auth_callback`, `server_relay`, MultiplayerSpawner/Synchronizer), `VERSION.md`, `breaking-changes.md`, `current-best-practices.md`; **no GodotSteam reference exists**. ADR-0002 (slots, `request`, `GameCommand`, host rolls), ADR-0003 (events carry the slot), ADR-0006 (rule 21 plain state, `apply_push`, interpolation), ADR-0007 (per-player transitions), ADR-0008 (record map, catch-up), ADR-0012 (profile folder, eviction, quit table) |
| **Post-Cutoff APIs Used** | None in Godot. GodotSteam's 4.7-compatible build is post-cutoff by definition |
| **Verification Required** | **Godot, sourced (`networking.md`), confirmed in the spike:** `ENetMultiplayerPeer.create_server` / `create_client`; `@rpc("any_peer", "call_remote", "reliable")` and `"unreliable_ordered"`; `multiplayer.get_remote_sender_id()`; `SceneMultiplayer.auth_callback`; `peer_connected` / `peer_disconnected`. **NOT SOURCEABLE (GodotSteam), verified in the first Multiplayer story on 4.7.2, macOS and Windows:** (1) A GodotSteam GDExtension build loads in 4.7.2 editor and export templates on both platforms (macOS: signed and notarised with the Steam dylib). (2) `Steam.steamInitEx()` (or the build's init) succeeds with the dev app id; the signed-in user's Steam ID is readable as a GDScript `int` (64-bit, below 2^63) and converts exactly to a decimal `String`. (3) A `MultiplayerPeer` over Steam networking (GodotSteam's `SteamMultiplayerPeer`, or the separate steam-multiplayer-peer extension) exists for 4.7, works with `SceneMultiplayer` RPCs, and reports peer ids mappable to Steam IDs. (4) Steam lobbies (create, invite, join by lobby id) work for 2–4 players. (5) Steam's session authentication or the lobby gives the host a guest's Steam ID that the guest cannot forge. (6) Steam Deck detection (Settings' first-run UI scale; QQ-08) and the Steam user's data path for ADR-0012's profile folder. (7) Round-trip time over Steam relay between two home connections (measured; sets `hookset_allowance_s`). (8) Exit Game from the Steam overlay: how long before the process is killed (Save/Load Open Question 5; ADR-0012's `quit_wait_cap_s`) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Accepted): `int` slots, `Session.request(GameCommand)`, host rolls, `players()`. ADR-0003 (Accepted): every per-player event carries the slot; events are never nodes. ADR-0006 (Accepted): rule 21's plain state, `apply_push`, own interpolation. ADR-0007 (Accepted): per-player transitions, the overnight covers everyone. ADR-0008 (Accepted): records by Steam ID, `bind_player`, frozen records, catch-up. ADR-0012 (Accepted): profile folder, `evict_for_join`, `set_record_seen`, the quit table. ADR-0013 (Accepted): a joining guest loads the host's area |
| **Enables** | The Multiplayer GDD and epic (Alpha); Save/Load story 014's join half and AC-17 to AC-22, AC-30, AC-32, AC-34 to AC-36; Scene Flow AC-28; Player Controller's push stories; Bite Timing AC-27's guest half |
| **Blocks** | Every Multiplayer story (Alpha); `production/epics/save-load/story-014` (with ADR-0012) |
| **Ordering Note** | `NetSession` is built at step 1, inside Session & Composition, and exists only in Alpha builds with co-op enabled. Before a GodotSteam reference is added and the spike passes, no co-op story starts |

## Context

### Problem Statement
Every MVP system already keys state by slot, routes shared changes through `Session.request`, and stores plain values (ADR-0002, 0003, 0008), so co-op can be added without rewrites. What is missing is the layer under those seams: the transport (GodotSteam, with ENet as fallback, per the game concept), who is authoritative for what, how a guest's hook-set is timed against latency (Bite Timing Open Question 2), how the host's push decisions reach a body a guest drives (Player Controller rules 18–21), how a shared object's `query`/`use` crosses the network (Interaction rule 15), and how joins and leaves meet the save (Save/Load rules 12–18). Four registered or provisional requirements route here.

### Constraints
- MVP uses no Steam API (architecture.md); the transport is Alpha only.
- The host rolls every catch and wait (ADR-0002; Fish Database co-op); shared state changes only by `GameCommand` on the host.
- Events and commands carry plain values; Steam IDs are decimal strings (ADR-0008).
- A player's own look is applied on their machine the same frame; the camera never waits on the network (Player Controller rule 21).
- A capsize costs no items (Pillar 2); co-op adds and never requires (Pillar 5).
- 2–4 players; friends via Steam; no dedicated servers.

### Requirements
- Host authority and a guest's hook-set timing (TR-bite-timing-006, provisional ID).
- Co-op save: the host's save holds the session; guest records by Steam ID; joins, leaves, frozen records (TR-save-load-005, co-op half).
- `apply_push` from Multiplayer: remote pushes and the soft capsize (TR-player-controller-005, registered; ADR-0006 covers the local half).
- `query`/`use` routed to the owner; shared objects answered by the host (TR-interaction-002, registered; ADR-0002 covers the command half).

## Decision

**1. One transport node behind Session.** `NetSession` (`Node`, Foundation) is built by `Main` inside step 1 when co-op is enabled, at the fixed path `/root/Main/NetSession` on every peer (RPCs need matching paths). It owns the `MultiplayerPeer` and is the only code that sends or receives network messages. Modules never declare `@rpc`, never use `MultiplayerSpawner` or `MultiplayerSynchronizer`, and never see a peer id: they see slots (ADR-0002). `NetSession` maps peer ids to slots and Steam IDs. Every message is a plain-value `Dictionary` (ADR-0008 point 3's plain values) sent through a small set of RPCs on `NetSession` (`to_host`, `to_peer`, `to_all`, each reliable, plus `state_unreliable`), validated on receipt (`get_remote_sender_id()` must own the slot the message claims).

**2. Transport: Steam first, ENet as fallback.** **Owner-confirmed default (2026-12-16):** release builds use a Steam `MultiplayerPeer` (verification item 3) with Steam lobbies for invites and joins (item 4) and Steam relay, so no player opens a port; development, CI and the no-Steam case use `ENetMultiplayerPeer` by direct address (`networking.md`), with a debug-only fake Steam ID per instance (`"dev:<n>"`, never written to a real profile's save). The choice is behind a `NetTransport` factory, so the rest of `NetSession` is transport-blind. Main Menu & Intro rule 19's "session code" is the Multiplayer GDD's to define (a lobby id or a short code mapped to one).

**3. Authority.**
- **Host-authoritative:** all world state (clock, shade, the Drop Box, Deliveries, shared interactables), every roll, and **every saved player section of every player**: the host's modules hold each slot's state as they already do at MVP, so the host's `SaveRegistry.snapshot()` contains every present guest without asking them (Save/Load rule 12).
- **Owner-authoritative (the guest's own machine):** the guest's own body and look (Player Controller rule 21), and the per-player skill and timing pieces that run on input: casting charge, the hook-set press, the needle fight. These send their **results** to the host as `GameCommand`s (cast landed at point P with power X, hook set at elapsed t, catch landed or escaped), which the host validates for plausibility (ranges, state, timing; point 5) and applies.
- **Replication down:** the host sends (a) world-state deltas from each shared module as plain values on change (reliable), (b) each guest's own player-section state that its HUD and minigames need (reliable, to that guest only), (c) the Event Hub events a guest's presentation needs (its own per-player events, world events), re-emitted on the guest's Event Hub by `NetSession` (reliable, in emission order), and (d) every player's rule-21 plain state at 20 Hz (`state_unreliable`).
**Owner-confirmed default (2026-12-16):** owner-authoritative skill minigames. They make a guest's play feel exactly like solo under latency, at the cost of trusting a friend's client; this is friends-only co-op with no competitive stakes, and the host still rolls the fish and owns the money. The alternative (host simulates every minigame from forwarded input) is listed below.
`Session.request` on a guest sends the command to the host and returns; the guest reacts to the resulting event or state, exactly as ADR-0002 requires already. On the host it runs the handler as in solo.

**4. Remote players and pushes (TR-player-controller-005).** Each machine sends its own player's rule-21 state at 20 Hz; the host relays to the others. Remote bodies are drawn by **snapshot interpolation** 100 ms behind (`remote_interp_delay_s`), on visuals only, kinematic and with collision layers that let the local kayak touch them (ADR-0006 left remote smoothing here). The host detects kayak-to-kayak contacts from the poses it has (its own body and the relayed ones), computes each push (Formula 6's impulse from the relative velocity) and sends `push(slot, impulse_mps, source)` to the machine that owns that body, where `NetSession` calls `player_controller.apply_push(slot, impulse, source)`. The owning machine sums pushes per step and runs the tip test with its own equipped gear (ADR-0006 point 6), so the capsize state starts on the body that moves, and its result returns in the next rule-21 state. ADR-0006's "host only" for `apply_push` reads as "only on the host's instruction": the call site is `NetSession`, never gameplay code. A guest never decides a push on another body. **Owner-confirmed default (2026-12-16):** the host decides pushes, the body's owner applies them; a contact the guest saw but the host did not (latency) does not push.

**5. Guest hook-set timing (TR-bite-timing-006; Bite Timing Open Question 2).** **Owner-confirmed default (2026-12-16): timed on the guest's screen**, fair under lag. The host decides the bite (its wait dice) and sends `fish_on(slot, bite_id)`; the guest's Bite Timing opens the 1.5 s window when the message arrives and its FISH ON cue plays, and a press sends `hook_set(slot, bite_id, elapsed_s)`. The host accepts if `elapsed_s` ≤ the window and the message arrives within `window + rtt_s + hookset_allowance_s` of sending FISH ON (`rtt_s` measured continuously by `NetSession`; `hookset_allowance_s` default 0.25 s, range 0–0.5, set from verification item 7), then rolls the catch request from the guest's fields (Bite Timing rule 17). Late or duplicate presses for a `bite_id` are dropped. The midnight hold (Bite Timing rule 14) is the host's: a FISH ON never leaves the host once the clock is at 24:00.

**6. Interaction round trip (TR-interaction-002).** A shared object's state is host state replicated down (point 3a), so a guest's `query(player)` for the prompt is a **local read** of that replica, at most one round trip old (Interaction rule 15). A guest's `use(player)` on a shared object becomes a `GameCommand` to the host (ADR-0002 already says so); the host's owner checks the live state and either applies it (the resulting event comes back down) or refuses it, and `use_refused(player, …)` is sent to that guest only, who sees the dimmed prompt (Interaction Edge Cases). Personal objects (Tackle Box, Cooler) are answered locally on the guest and their changes go up as commands like any per-player change.

**7. The co-op half of save and load (TR-save-load-005).**
- **Join** (from the guest's main menu only, Save/Load rule 15): the guest connects; the host authenticates (item 5) and refuses: a different game version (`game_version` string equal, Save/Load edge case), the host's own Steam ID ("You're already in this game", AC-22), a full session (4 players). Otherwise the host assigns the next free slot (ADR-0002), and **outside the overnight** at once, **during the overnight** only after the wake-up save and before step 5's wake (Save/Load rule 18; AC-34): if a record exists for that Steam ID, `bind_player(slot, steam_id)` restores it (catch-up runs once if `day_number` > `left_day`, ADR-0008 point 7); otherwise `evict_for_join` (ADR-0012 point 10) runs, then a new record from new-game values (rule 13). The host then sends the guest what it needs (point 3b), and the guest loads the host's area through Scene Flow (a join transition, kind `&"join"`, added to ADR-0007's kinds by the Multiplayer GDD; ADR-0013's loader) and is placed at `join_point`.
- **Leave** (quit, Turn & Burn, lost connection; rule 17): the guest's game writes nothing and returns to its menu. On the host, `NetSession` reports the leave; the slot's record is copied by `SaveRegistry` (catch in progress dropped by its owner's leave handler; `set_record_seen` sets `last_seen_s` and `left_day`), the slot is unbound, and the record is frozen until the host's next save writes it. A leave during the overnight is applied after step 4 and before the wake-up save (rule 16); a joiner who leaves before their restore leaves the record untouched.
- **Host loss:** the session ends for everyone; guests return to their menus with nothing written (Save/Load co-op edge case).
- **Host's save:** only the host writes (ADR-0012's moments); guests never call `SaveLoad`. The profile folder becomes the Steam ID (ADR-0012 point 3; item 6), and an existing `offline` folder is offered for import once at the first Steam start (owner-confirmed default).
- **A host whose Steam ID matches a guest record** drops that record with one warning on load (AC-32).

**8. Per-player transitions and time.** A transition covers only its player's screen (Scene Flow rule 16); `NetSession` carries a guest's transition requests' effects (its state machine runs on its own machine; the host learns the context from the state stream). The overnight is the host's and covers everyone: the host's Scene Flow request reaches each guest as a forced overnight on their machine. Whose transition stops the host's clock (Scene Flow OQ 4, Day, Night & Sleep OQ 8) is the Multiplayer GDD's; the proposed rule (stop only when every connected player is in a transition) needs no transport change.

**9. Budgets.** **Owner-confirmed default (2026-12-16):** ≤ 64 kbit/s per guest each way in steady play (rule-21 state is about 48 bytes × 20 Hz ≈ 8 kbit/s per player plus events), ≤ 0.3 ms per frame on the host for `NetSession`; bursts at join (one guest's sections, ≤ 20 KB) are reliable and unbudgeted.

### Architecture Diagram

```
             Guest machine                                         Host machine
 Session.request(cmd) ──► NetSession.to_host(cmd) ════ Steam / ENet ═══► NetSession ──► Session.request ──► owner's handler
 PlayerController (own body, look) ── state_unreliable 20 Hz ═══════════► relay to others; contact test
                      ◄═══ push(slot, impulse, source) ═══════════════════ host decides pushes
 apply_push → tip test on own gear
 Bite Timing: FISH ON ◄═══ fish_on(slot, bite_id) ══════════════════════════ host wait dice
   press ══ hook_set(bite_id, elapsed) ═══════════════════════════════════► accept if ≤ 1.5 s and within rtt + allowance → roll
 Event Hub (re-emitted) ◄═══ events, world deltas, own player-section state ═ host modules (authoritative)
 Interaction: query = local replica │ use ═ GameCommand ═► host owner ─ applied event ═► / use_refused ═► that guest
 SaveLoad: never writes              join/leave ═══════════════════════════► SaveRegistry: bind/restore/catch-up | evict + new | copy + freeze
```

### Key Interfaces

```gdscript
## Net session (Foundation, Alpha only). Built inside step 1 when co-op is enabled.
class_name NetSession extends Node
enum Role { SOLO, HOST, GUEST }
func setup(session: Session, events: EventHub, transport: NetTransport, knobs: Dictionary) -> void
func role() -> Role
func host_session() -> Error
func join_session(lobby_or_address: String) -> Error
func leave_session() -> void
func slot_of_peer(peer_id: int) -> int
func steam_id(slot: int) -> String                      # decimal string; "dev:<n>" on ENet in debug
func rtt_s(slot: int) -> float
func send_command(cmd: GameCommand) -> void             # guest → host; Session.request calls it on a guest
func send_to(slot: int, kind: StringName, payload: Dictionary) -> void   # host → one guest, reliable
func broadcast(kind: StringName, payload: Dictionary) -> void            # host → all, reliable
## Registrations (ADR-0003 pattern), made by modules in their setup:
func register_replicated(kind: StringName, apply: Callable) -> void     # (payload: Dictionary) -> void on receivers
func register_join_handlers(on_join: Callable, on_leave: Callable) -> void   # SaveRegistry / Save/Load
# The only RPCs in the project (all on NetSession):
#   @rpc("any_peer", "call_remote", "reliable") func _to_host(msg: Dictionary)
#   @rpc("authority", "call_remote", "reliable") func _to_peer(msg: Dictionary)
#   @rpc("any_peer", "call_remote", "unreliable_ordered") func _state(msg: Dictionary)

class_name NetTransport extends RefCounted               # SteamTransport | EnetTransport
func create_host() -> MultiplayerPeer
func create_client(target: String) -> MultiplayerPeer
func local_steam_id() -> String
```

### Implementation Guidelines
- Only `NetSession` may declare `@rpc`, own a `MultiplayerPeer` or call a GodotSteam API (other than Settings' Deck detection and ADR-0012's profile id, both through `NetTransport`'s queries).
- `MultiplayerSpawner` and `MultiplayerSynchronizer` must not be used; nodes are never created by the network.
- Every network message must be a plain-value `Dictionary`; never a node, resource or `Object`.
- Steam IDs must travel and be stored as decimal strings.
- Every message received on the host must be checked against its sender: a peer may only send for its own slot.
- Gameplay code must reach the host only through `Session.request(GameCommand)` and must never read a command's result from the call.
- Modules must stay slot-keyed and must never assume slot 0 is the local player; use `session.local_player()`.
- `apply_push` may be called only by `NetSession` on the host's instruction.
- The host must roll every die; a guest must never roll a shared or saved outcome.
- A guest must never write or read a save; only the host's `SaveLoad` writes.
- Joins and leaves during the overnight must be applied at the GDD's moments (after the wake-up save; after step 4), never inside steps 1–4.
- No co-op story may start before the GodotSteam spike (verification items 1–5) passes.

## Alternatives Considered

### Alternative 1: Host simulates everything from forwarded input
- **Description**: Guests send raw actions; the host runs every body and minigame and streams results.
- **Pros**: No trust in clients; one simulation.
- **Cons**: Every guest action lags by a round trip, including the 1.5 s hook-set and the needle's timing; prediction and reconciliation for a kinematic kayak add a large system.
- **Rejection Reason**: Feel matters more than cheat-proofing in friends-only co-op (Pillar 5).

### Alternative 2: `MultiplayerSpawner` / `MultiplayerSynchronizer`
- **Description**: Godot's node replication.
- **Pros**: Built in; editor-configured.
- **Cons**: Replicates nodes and properties, which conflicts with ADR-0002 (no network-created nodes, state inside modules keyed by slot) and ADR-0008 (plain values).
- **Rejection Reason**: Our state is not in replicated nodes.

### Alternative 3: Hook-set timed on the host's clock
- **Description**: The window runs on the host from the moment FISH ON is decided.
- **Pros**: Strict; no trust.
- **Cons**: A guest at 150 ms RTT loses about 10 % of the window; unfair, and felt as a miss (Pillar 2).
- **Rejection Reason**: The owner confirmed the default, which prefers fairness.

### Alternative 4: ENet only, players host by IP
- **Description**: No Steam dependency.
- **Pros**: Sourced API; no GDExtension risk.
- **Cons**: Port forwarding and NAT; no friend invites; no Steam IDs for records.
- **Rejection Reason**: Kept as the development and fallback transport.

## Consequences

### Positive
- The MVP's seams (slots, `request`, plain values, sections) are used as designed; no module changes for co-op beyond registering what it replicates.
- One node owns every network concern; tests can fake it.
- Guests play with solo-like responsiveness.
- Save/Load's co-op rules map onto ADR-0008's record map without new save concepts.

### Negative
- Friends can cheat their own minigames (accepted).
- The host's machine carries every player's state and the contact test.
- A GDExtension dependency with its own release and notarisation cycle.
- The ADR rests on eight unverified GodotSteam behaviours until the spike runs.

## Risks
- **GodotSteam has no working 4.7.2 build or Steam peer** (items 1, 3). *Mitigation:* the spike first; fallback: ENet with Steam lobbies only for discovery (if the lobby API works), or the separate steam-multiplayer-peer extension.
- **Latency makes pushes feel wrong** (a bump seen but not applied). *Mitigation:* pushes are rare and soft; a playtest at 150 ms RTT; `remote_interp_delay_s` is a knob.
- **The replicated event order differs from the host's.** *Mitigation:* reliable ordered channel; events re-emitted in host order with a sequence number; a test compares event logs.
- **Overnight joins and leaves race the handover.** *Mitigation:* the GDD's moments are explicit; AC-34 to AC-36 as integration tests with a fake transport.
- **Exit Game kills the host's process before the save** (item 8). *Mitigation:* measured; `quit_wait_cap_s` lowered if needed (ADR-0012).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| bite-timing.md | Host authority and a guest's hook-set timing (rule 17, Open Question 2; TR-bite-timing-006, provisional ID) | Points 3, 5 |
| save-load.md | Co-op: the host's save holds the session; guest records by Steam ID; absent records frozen (rules 12–18; TR-save-load-005, co-op half; catch-up is ADR-0008's) | Point 7 |
| player-controller.md | `apply_push` from Multiplayer; soft capsize; rule-21 plain state (rules 18–21; TR-player-controller-005, remote pushes) | Point 4 |
| interaction.md | `query`/`use` routed to the owner; shared objects answered by the host; one round trip old (rule 15; TR-interaction-002, round trip) | Point 6 |
| scene-flow-loading.md | A transition covers only its player; the overnight covers everyone (rule 16; AC-28) | Point 8 |
| main-menu-intro.md | Join a friend from the menu only (rule 19) | Points 2, 7 (screen: Multiplayer GDD) |

## Performance Implications
- **CPU**: `NetSession` ≤ 0.3 ms per frame on the host (message handling, contact test for up to 4 kayaks).
- **Memory**: Absent guest records already counted by ADR-0008/0012; snapshot buffers of 3 remote players are small.
- **Load Time**: A join loads the host's area through ADR-0013 (the guest's own Hold).
- **Network**: About 8 kbit/s per player of state at 20 Hz plus events; budget 64 kbit/s per guest each way; join burst ≤ 20 KB per guest record.

## Migration Plan
No network code exists, and none is written before Alpha. When this ADR is Accepted:
- ADR-0006: `apply_push`'s "host only" reads "called only by `NetSession` on the host's instruction, on the machine that owns the body".
- ADR-0007: the transition kinds gain a provisional `&"join"` for the Multiplayer GDD.
- ADR-0012: the profile folder takes `NetTransport.local_steam_id()` at Alpha; the `offline` import.
- bite-timing.md Open Question 2, interaction.md rule 15's "its ADR", player-controller.md rule 21's "its ADR": point here (owner-confirmed defaults).
- architecture.md: Required ADRs row 14 written (Accepted); QQ-08 and NOT SOURCEABLE row 3 note "ADR written without the reference; verification in the first Multiplayer story".
- `docs/engine-reference/`: add a GodotSteam reference (third-party) before acceptance, recommended.

## Validation Criteria
- Spike (first Multiplayer story): every NOT SOURCEABLE item, with retained results on macOS and Windows.
- Unit with a fake `NetTransport` (`tests/unit/net/`): sender-slot validation; hook-set accept and reject at the window, `rtt + allowance` and duplicates; push routing to the owning machine; `use` refused to one guest only; join refusals (version, own Steam ID, full); join and leave at the overnight moments (Save/Load AC-34 to AC-36); host loss ends the session with no guest write (AC-21).
- Integration (two local instances over ENet): a guest's catch lands in the host's save under the guest's Steam ID (AC-17); a push capsizes the guest at the threshold and not below; a 150 ms artificial RTT playtest of the hook-set.

## Related
- ADR-0002 (authority seam, slots), ADR-0003 (events), ADR-0006 (pushes, rule-21 state), ADR-0007 (per-player transitions), ADR-0008 (record map), ADR-0012 (profile folder, eviction, quit), ADR-0013 (join load)
- GDDs: bite-timing.md, save-load.md, player-controller.md, interaction.md, scene-flow-loading.md, main-menu-intro.md, fish-database-spawn-tables.md; the Multiplayer GDD (not written)
- architecture.md: Required ADRs row 14, QQ-08, NOT SOURCEABLE row 3
