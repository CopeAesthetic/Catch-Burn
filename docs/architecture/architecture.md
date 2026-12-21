# Catch n' Burn — Master Architecture

## Document Status
- Version: 2
- Last Updated: 2026-12-15 (ADR status, data flow and routing refreshed after `/architecture-review`; see `architecture-review-2026-12-15.md`)
- Engine: Godot 4.7.2 (stable, official), Forward+, Jolt 3D physics, GDScript
- Settings: `workflow: standard` (simplified: full layer map and ADR plan; ownership, data flow and API boundaries condensed to what the ADRs need) · `review_mode: lean` · `automation: guided` · `docs.density: balanced`
- GDDs Covered (23, all Approved): retro-rendering, settings-input, day-night-sleep, save-load, scene-flow-loading, fish-database-spawn-tables, gear-item-database, player-controller, interaction, shade-sweet-spots, inventory-storage, fishing-log-unc, casting-tangle, bite-timing, reel-in-needle, chill-meter-smoking, hunger-munchies-drunk, strains-unlock-chain, economy, deliveries-drop-box, hud-catch-banner, main-menu-intro, audio
- Not covered (no GDD yet): Pond & Area Travel, Lost Legends, Shop (Jane), Multiplayer (Alpha); Flip Phone & FishMail, Home & Dock Menus (Vertical Slice); Cosmetics (Full Vision). Each is placed on the layer map provisionally.
- ADRs Referenced: ADR-0001 Rendering Pipeline (Accepted 2026-12-15 on the Mac interim run; Windows conditions 1b and 2 owed before outside testers); ADR-0002 Game Composition, Session and Game Time, ADR-0003 Event Hub and Interface Contracts, ADR-0004 Content Data Format and ADR-0005 Input Actions, Contexts and Settings File (all Accepted 2026-12-15); ADR-0006 Kayak Body and Player Physics, ADR-0007 Scene Structure and Transitions and ADR-0008 Save Section Registry and State Ownership (all Accepted 2026-12-16)
- Inputs: owner decisions `production/decisions/2026-11-30-technical-setup-owner-decisions.md` (D1 save stub, D2 loop milestone, D3 stage) and `production/decisions/2026-12-14-platform-priority-mac-windows.md` (Mac + Windows first); gate report `production/gate-checks/gate-technical-setup-2026-11-30.md`; cross-GDD review `design/gdd/gdd-cross-review-2026-12-01.md` (and Run 3, `gdd-cross-review-2026-11-30.md`, for the carried Warnings)
- Owner decisions taken in this run (2026-12-02): proceed with HIGH-risk flags; composition root with dependency injection; typed event hub for announcements plus direct calls for queries and commands; the layer map below
- TD-ARCHITECTURE: 2026-12-02 — skipped — lean mode
- LP-FEASIBILITY: 2026-12-02 — skipped — lean mode

---

## Engine Knowledge Gap Summary

The model's training covers Godot up to about 4.3. 4.5, 4.6 and 4.7 are post-cutoff (`docs/engine-reference/godot/VERSION.md`). Installed editor: 4.7.2, matching the pin, so there is no installed-version gap.

### HIGH risk (verify against `docs/engine-reference/godot/` before deciding)

| Domain | Post-cutoff changes that touch this game | Systems |
|---|---|---|
| Rendering | 4.6 glow before tonemap; 4.7 HDR output, stretch defaults for new projects (`canvas_items` / `expand`), `LinearToSRGB` unclamped; Compositor vs viewport chains | Retro Rendering (ADR-0001), Shade (drawing), Interaction (tint) |
| Physics | 4.6 Jolt default (`HingeJoint3D.damp` ignored); 4.7 Jolt `WorldBoundaryShape3D` sign flip, `Area3D` sees `SoftBody3D`; 4.5 3D physics interpolation moved to SceneTree | Player Controller (kayak, capsize, pushes), Interaction (reach queries) |
| Input | 4.7 mouse and keyboard report `DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD`, not 0; 4.6 dual focus; 4.5 SDL3 gamepads | Settings & Input (active device, rebinding), every menu |
| UI | 4.6 dual focus; 4.7 `RichTextLabel` image units, `accessibility_live` type; 4.5 AccessKit, recursive disable | HUD, Main Menu, Settings screens, dock stand-in |
| GDScript | 4.7 overrides inherit a typed return (need explicit `return`); packed-array element writes skip the setter; 4.5 `@abstract`, variadic args | Every system |

### MEDIUM risk
| Domain | Change | Systems |
|---|---|---|
| Audio | 4.7 `AudioStreamPlayer3D.area_mask` default 0; `tap_back_pos` removed | Audio |
| Resources | 4.5 `duplicate_deep()` for nested resources | Any `.tres` resource (content and tuning are JSON, ADR-0004) |

### LOW risk
Networking (no API changes 4.5–4.7), Animation (4.7 `Tween.tween_await`), Navigation (not used).

### NOT SOURCEABLE in the engine reference (never filled from memory here)
| Gap | Who needs it | Path |
|---|---|---|
| Background scene loading (threaded `ResourceLoader`), two scenes alive at once on the Deck, a real load fraction | Scene Flow rule 14, Open Question 2 | ADR-0013 (Accepted 2026-12-16) was written without the reference; verification in Scene Flow story 014 |
| Scripting and core: autoload lifetime, signal dispatch order, `Resource` serialisation, global shader uniforms, threaded file writes | ADR-0002, ADR-0003, ADR-0004, ADR-0001 (global uniforms), ADR-0012 | Add a core/scripting module reference; until then each ADR lists the behaviour it relies on as a verification item for its first story. These features exist before 4.3, so the training is a reasonable guide, but nothing local confirms 4.7.2 behaviour |
| GodotSteam on 4.7 (GDExtension 4.24 claims 4.4+, untested here) | Multiplayer, Save/Load slots per Steam user, Settings' Deck detection | ADR-0015 (Accepted 2026-12-16) was written without the reference; verification in the first Multiplayer story; MVP uses no Steam API |
| 3D physics interpolation behaviour for a kayak and camera above 60 Hz | Player Controller Open Question 5, AC-36 | Measured in the first Player Controller story under ADR-0006 |

---

## System Layer Map

```
┌───────────────────────────────────────────────────────────────────────────────────────┐
│ PRESENTATION  HUD & Catch Banner · Main Menu & Intro (VS) · Audio (VS) ·                │
│               dock order stand-in (MVP, owned by Deliveries & Drop Box)                 │
│               [Flip Phone & FishMail, Home & Dock Menus (VS) · Cosmetics (FV)]          │
├───────────────────────────────────────────────────────────────────────────────────────┤
│ FEATURE       Casting & Tangle · Bite Timing · Reel-in Needle · Chill Meter & Smoking · │
│               Hunger, Munchies & Drunk · Strains & Unlock Chain · Economy ·             │
│               Deliveries & Drop Box   [Shop (Jane), Pond & Area Travel, Lost Legends]   │
├───────────────────────────────────────────────────────────────────────────────────────┤
│ CORE          Player Controller · Interaction (E) · Shade Sweet Spots ·                 │
│               Inventory & Storage · Fishing Log & Unc                                   │
├───────────────────────────────────────────────────────────────────────────────────────┤
│ FOUNDATION    Session & Composition (players, host-authority seam, random streams,      │
│               game time) · Event Hub · Settings & Input · Day, Night & Sleep (clock and │
│               overnight step slots) · Scene Flow (transition contract) ·                │
│               Save/Load section registry · Fish Database & Spawn Tables ·               │
│               Gear & Item Database · Retro Rendering (RetroFrame, ADR-0001)             │
│               [Net transport (Alpha)]                                                   │
├───────────────────────────────────────────────────────────────────────────────────────┤
│ PLATFORM      Godot 4.7.2 Forward+ (Metal on macOS; Vulkan on Windows) · Jolt ·         │
│               InputMap/SDL3 · AudioServer · FileAccess · [Steam via GodotSteam (Alpha)] │
└───────────────────────────────────────────────────────────────────────────────────────┘
```

**Rule:** a module may call down any number of layers and call across within its layer. It never calls up and never names an upper-layer type. Upward communication goes only through the Event Hub, through a callback it registered (the overnight step slots, save sections, transition owners), or through the return value of a call. Platform is the engine; no GDD system lives in it.

**Why each layer holds what it holds (balanced density):**
- **Foundation** holds what every system needs before it can run: who the players are and who has authority, the clock and the pause, the input contexts, the frame, the transition contract, the save contract, and the two read-only databases. Session & Composition and the Event Hub have no GDD. They are this document's answer to two GDD-wide patterns: every interface already takes `player`, and the systems index says "no singleton state that can't be replicated".
- **Core** holds the body and the world: the player's body and aim, the one use button, the shade on the water, what a player carries, and what they have caught. Everything in the loop reads at least one of these.
- **Feature** holds the loop and the economy, each a set of per-player state machines that call down into Core and Foundation.
- **Presentation** turns state and events into pixels and sound. It decides nothing about play (HUD Overview; Audio Overview).

**Departures from the systems index (owner approved 2026-12-02):**
1. **Scene Flow & Loading moves from Core to Foundation.** Day, Night & Sleep (Foundation) asks it for the overnight transition, so it cannot sit above the clock.
2. **The overnight's steps are slots, not calls.** Day, Night & Sleep owns the fixed order (steps 1–5, the wake-up save between 4 and 5). Inventory (step 1), Deliveries & Drop Box with Economy (steps 2–3) and any `day_started` listener register handlers in those slots, so a Foundation module never calls a Feature one. This mirrors Save/Load's registered catch-up steps (rule 9), which run "in the order of the overnight steps they mirror".
3. **Multiplayer is split.** The authority seam (who may change shared state, how a request becomes a result) is Foundation now, inside Session & Composition. The transport (GodotSteam, ENet fallback) arrives at Alpha. Replication rules live in each system's own module.
4. **Settings & Input sits in Foundation.** Its GDD quick reference says Core; the index's Dependency Map already lists it in Foundation, and every system reads its actions.

**Engine-risk flags on Foundation and Core modules:**

| Module | Layer | Engine domain | Risk |
|---|---|---|---|
| Retro Rendering (RetroFrame) | Foundation | Rendering | HIGH (ADR-0001; Windows GPU-time run owed) |
| Settings & Input | Foundation | Input, UI | HIGH (4.7 device IDs; 4.6 dual focus) |
| Scene Flow | Foundation | Core/loading | NOT SOURCEABLE (loading) |
| Save/Load section registry | Foundation | Core/scripting | NOT SOURCEABLE at VS (threaded write); MVP stub is in-memory plain values only |
| Session & Composition, Event Hub | Foundation | Core/scripting | NOT SOURCEABLE (autoload lifetime, signal dispatch order) |
| Fish DB, Gear DB | Foundation | Resources | MEDIUM (4.5 `duplicate_deep`) |
| Day, Night & Sleep | Foundation | — | LOW (pure logic) |
| Player Controller | Core | Physics | HIGH (Jolt default 4.6, interpolation 4.5) |
| Interaction (E) | Core | Physics (sphere cast), Rendering (tint) | HIGH via ADR-0001's `RetroTint`; the sphere cast verified on 4.7.2 with Jolt (ADR-0006) |
| Shade Sweet Spots | Core | — | LOW (pure maths; drawing is ADR-0001's) |
| Inventory & Storage, Fishing Log & Unc | Core | — | LOW |

---

## Module Ownership

Condensed at `workflow: standard`: one line per module. "Events" are on the Event Hub; "calls" are direct.

### Foundation

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| Session & Composition | The player list (`PlayerId`, local or remote, host flag); the authority seam; named random streams (catch dice, wait dice, audio); game time (`game_dt`) | `players()`, `local_player()`, `is_host()`, `request(command)` (solo: runs at once); `rng(stream)`; `game_dt(delta)`; boot order | Settings & Input's pause and context; Scene Flow's stopped time | `Node`, `SceneTree` (LOW); one autoload at most (NOT SOURCEABLE: autoload lifetime) |
| Event Hub | Nothing but the typed signal list | One typed signal per announcement (see API Boundaries) | — | `Signal` (LOW; dispatch order NOT SOURCEABLE locally) |
| Settings & Input | Actions, bindings, the active device, the one input context, the settings file, `game_time_paused` | `pressed/held/released/cancelled(action)`, axis values, `context`, `active_device`, settings values | Multiplayer's "another player is connected" | `InputMap`, `InputEvent*`, `DEVICE_ID_*` (HIGH, 4.7), focus (HIGH, 4.6), `FileAccess` |
| Day, Night & Sleep | `time_of_day`, `day_number`, the warnings, midnight grace, the overnight's step order, who is in bed | Clock values, `phase`, `is_night`, `seconds_to_midnight`; overnight slots; `wake_in_bed(player, reason)`; events `phase_changed`, `day_started`, `warning_raised`, `woke_in_bed` | `catch_in_progress(player)` (Bite Timing, read through a registered query); Player Controller `place`, `lie_down`, `get_up`; Scene Flow | none beyond `Node` |
| Scene Flow | The transition per player: kind, phase (Cover, Hold, Reveal), owner, minimums, failure | `transition(kind, owner, target)`, `release()`; events `load_started`, `load_finished`, `transition_finished` | Settings & Input contexts; Player Controller `place` (through owners); RetroFrame UI layers | Scene change and background loading (NOT SOURCEABLE) |
| Save/Load section registry | Section registrations; at MVP, in-memory plain-value snapshots; from VS the envelope, slots, files | `register_section(...)`, `snapshot()`, `restore()`, `new_game()`; from VS the slot API | Each system's `to_plain` / `from_plain` / defaults / upgrade / catch-up callables | MVP: none. VS: `FileAccess`, threads (NOT SOURCEABLE) |
| Fish Database & Spawn Tables | The fish and junk catalogue; spawn tables; the catch rules (Formulas 1–4) | `roll(request, rng) -> CatchResult`; entry lookups by stable id | Gear (lure bias, soft) | Data format per ADR-0004 (MEDIUM) |
| Gear & Item Database | The item catalogue, stat keys, starting kit, retired flags | `resolve(stat_key, base, loadout)`, item lookups by stable id | Fish DB (soft) | Data format per ADR-0004 (MEDIUM) |
| Retro Rendering | The frame (ADR-0001): `RetroGrid`, `RetroFrame`, `RetroTint`, render config | ADR-0001's Key Interfaces | Settings (Brightness, wobble, CRT); Chill (vibrance, blur); clock; Shade wedges; Interaction tint | ADR-0001 (HIGH) |

### Core

| Module | Owns | Exposes | Consumes | Engine APIs (risk) |
|---|---|---|---|---|
| Player Controller | Per player: body, camera, state (On foot, Kayak, Boarding, Disembarking, Capsized, In Bed), kayak base speed and tip threshold | `aim_ray(player)`, `state(player)`, `place(point)`, `lie_down`, `get_up`, `apply_push(impulse, source)` | `move`, `look`; Gear `resolve`; Scene Flow push-off and climb-out | `CharacterBody3D` or a Jolt body (ADR-0006, HIGH), physics interpolation (NOT SOURCEABLE) |
| Interaction (E) | The focused object per player, prompt text, tint target | `focused(player)`; routes `query(player)` / `use(player)` to the object's owner | `aim_ray`; `interact`; `RetroTint` | `PhysicsDirectSpaceState3D` sphere `cast_motion` + `get_rest_info` (ADR-0006), `RetroTint` (ADR-0001) |
| Shade Sweet Spots | The pond's casters and `pond_north_deg`; this frame's wedges | `is_water(point)`, `in_shade(point)`, `sun_direction(time_of_day)`; wedges to RetroFrame | Clock; the pond scene's caster markers | none (pure maths) |
| Inventory & Storage | Per player: stringer, Cooler, Tackle Box loadout, owned gear, dresser, fridge | `loadout(player)`, `take_mg`, `take_food`, `add_gear`, `remove_catch`, `return_catch`; events `catch_kept`, `catch_let_go`; overnight step 1 handler; save section and catch-up | `fish_landed` (event); Gear, Fish DB | none |
| Fishing Log & Unc | Per player: rows per species per pond, counts, personal bests, milestones | `logged_set(player, pond)`, `has_reached(key)`; events `entry_logged`, `personal_best_set`, `trophy_landed`, `rarity_completed` | `fish_landed`, `fish_sold`, `item_received` (events); Fish DB | none |

### Feature

| Module | Owns | Exposes | Consumes |
|---|---|---|---|
| Casting & Tangle | Per player: line state, landing point, tangle mash | events `line_landed`, `line_lost(player, reason)`, `line_reeled_in`, `cast_refused` | `fish` action; `aim_ray`; `is_water`; Gear `resolve`; Hunger `can_fish`; Bite Timing callbacks `bite_started`, `catch_ended` |
| Bite Timing | Per player: wait, FISH ON window, `catch_in_progress`, bonus flags in flight | `catch_in_progress(player)`; events `line_shade_checked`, `fish_bit`, `fish_hooked`, `catch_cancelled`, `catch_finished`; calls `bite_started`, `catch_ended` (Casting), `yak_bonus_spent` (Chill), `lost_legend_spent` (ADR-0003) | `line_landed`; `in_shade`; `is_night`, `time_of_day`; Strains `tier_for`; Chill state; Log `logged_set`; Gear; Fish DB `roll`; Session rng (wait, catch) |
| Reel-in Needle | Per player: the gauge, pulls, misses | events `needle_stopped`, `fish_escaped`, `fish_landed(player, catch_result)`; calls `catch_resolved(player, landed or lost)` on Bite Timing | `fish_hooked`, `catch_cancelled`; `fish`; Gear; YAK LOCKED |
| Chill Meter & Smoking | Per player: meter, state, YAK LOCKED, re-arm, strain in effect | `chill_state(player)`, strain in effect; events `smoked`, `yak_locked`, `yak_ended`, `smoke_refused`; RetroFrame vibrance and blur (local player) | `smoke`, `strain_next`; Inventory `take_mg`; Hunger `can_smoke`; `day_started` |
| Hunger, Munchies & Drunk | Per player: phase, hunger, munchies, drunk | `can_fish(player)`, `can_smoke(player)`; events `eat_refused`, blackout; calls `wake_in_bed(player, blackout)`; save section and catch-up | `smoked`; `eat`, `drink`; Inventory `take_food`; `day_started` |
| Strains & Unlock Chain | The unlock state per player per pond (derived from the Log) | `tier_for(strain, pond)`, `highest_unlocked_tier`, `can_buy`; event `strain_unlocked` | Fishing Log; Fish DB |
| Economy | Per player: wallet in whole cents; every price | `price_box`, `order_strain`, `add_cash`, `can_afford`; event `cash_changed`, `fish_sold` | Fish DB, Gear, Strains, Log (`sold` count) |
| Deliveries & Drop Box | The Drop Box world section keyed by player: catches, order lines, payouts, arrivals | Drop, take back, order, cancel, collect; overnight step 2–3 handlers; event `item_received`; the MVP dock stand-in screen | Economy; Inventory; Interaction `use` |

### Presentation

| Module | Owns | Consumes |
|---|---|---|
| HUD & Catch Banner | Layout, timing and queues only (no game value) | Events from Chill, Hunger, Casting, Bite, Needle, Log, Inventory, Economy, Strains, Day/Night; Settings (UI scale, glyphs, subtitles); `RetroFrame.world_to_window` |
| Main Menu & Intro (VS) | Menu screens, the intro cover | Save/Load slot summaries; Scene Flow Start and Repack; Settings screen |
| Audio (VS) | Bus layout, cue variants, ducking, ambience by phase | Events from every system; Scene Flow covers; clock; Settings volumes; Session rng (audio stream) |

### Dependency diagram (Foundation and Core, plus the loop)

```
                 HUD ─────── Audio ────── Main Menu            (Presentation: events in, nothing out)
                  ▲            ▲              │
     ┌────────────┴────────────┴──────────────┼───────────── Event Hub (Foundation) ◄─── every emitter
     │                                        ▼
 Casting ─► Bite Timing ─► Reel-in Needle     Scene Flow ◄── Day, Night & Sleep (overnight slots ◄─ Inventory,
   │  ▲        │   │  ▲         │                 │              Deliveries, Hunger register handlers)
   │  └────────┘   │  └─────────┘ catch_resolved  │
   │ can_fish      ├─► Strains ─► Fishing Log     ▼
   ▼               ├─► Chill ◄─► Hunger (can_smoke / smoked)   Player Controller ◄── Interaction
 Hunger            ├─► Fish DB (roll, injected rng)              ▲ aim_ray
   │               └─► Shade (in_shade)  ◄── Casting (is_water)   │
   ▼                                                              │
 Inventory ◄── Deliveries ─► Economy        Settings & Input ─────┘ actions, contexts
     │               │                      Session & Composition (players, authority, rng, game_dt)
     └──── Save/Load section registry ◄──── every stateful system registers a section
```

---

## Data Flow

All game logic runs on the main thread. The only threads planned are the Vertical Slice's save write and background load (ADR-0012, ADR-0013), both NOT SOURCEABLE today and both kept off the gameplay data path: a thread receives a finished plain-value snapshot or a scene path, never a live object.

### 1. Frame update path (synchronous)

```
_physics_process (fixed step)                         _process (render frame)
  (input: Settings & Input held()/axis() only)          Session.game_dt(delta) → 0 when paused or in a transition (solo)
  Player Controller: move, paddle, capsize, pushes      Day, Night & Sleep: advance clock, warnings, midnight grace
  Interaction: one sphere cast per local player, focus          Casting / Bite / Needle / Chill / Hunger: per-player timers on game_dt
                                                        Shade: wedges from clock → RetroFrame.set_shade_wedges
                                                        Chill → RetroFrame vibrance / blur (local player)
                                                        HUD, Audio: react to this frame's events
                                                        RetroFrame: draws (ADR-0001)
```
- Settings & Input reads every raw event in `_input`, before both columns, and keeps per-action state (ADR-0005). Edges (`pressed`) are read only in `_process` time; physics code reads only `held` and `axis`.
- Every timer that runs "on game time" reads `Session.game_dt`, never the raw `delta`. That is how the solo pause (Settings rule 17), the stopped clock in transitions (Scene Flow rule 7) and the overnight stop all hold with one rule.
- Shared state (the clock, shade, the Drop Box, every roll) is computed by the host. At MVP the only player is the host.

### 2. Event path (synchronous, ordered)

```
Reel-in Needle ──emit fish_landed(player, catch_result)──► Event Hub
    subscribers, in boot order:  Fishing Log (entry_logged, personal_best_set, trophy_landed)
                                 Inventory (catch_kept | catch_let_go)
                                 HUD (collects this frame's follow-ons, then one banner)
                                 Audio
Reel-in Needle ──call catch_resolved(player, landed)──► Bite Timing ──call catch_ended──► Casting; call yak_bonus_spent──► Chill; emit catch_finished
```
- Events are delivered synchronously, in subscription order, inside the emitting call. Reel-in Needle rule 9 depends on it ("the landing is announced before the catch ends"), and HUD rule 11 collects "that frame's follow-on events".
- Subscription order is fixed by boot order, so tests and runs agree. Whether Godot 4.7.2 guarantees connection-order dispatch is NOT SOURCEABLE locally; ADR-0003 must verify it or implement ordered dispatch itself.
- Commands and queries (`is_water`, `tier_for`, `can_fish`, `place`, `price_box`) are direct calls on injected references, never events.

### 3. The catch (the loop's critical path)

```
fish held/released ─► Casting (can_fish? aim_ray, Gear resolve) ─► is_water(point) once per cast
   ─► line_landed ─► Bite Timing: wait (in_shade, is_night, wait dice)
   ─► FISH ON, catch_in_progress = true ─► hook-set within 1.5 s
   ─► catch request (tier_for, chill_state, logged_set, Gear, bonus flags) ─► Fish DB roll (catch dice) ─► fish_hooked
   ─► Reel-in Needle fight ─► fish_landed (event) ─► catch_resolved ─► catch_ended, catch_in_progress = false
```

### 4. The overnight handover (Day, Night & Sleep rule 8)

```
bed or midnight ─► overnight_started ─► Scene Flow transition(overnight, owner = Day, Night & Sleep)
  on acceptance: context Cutscene/Loading before input is read; game time stopped (solo)
  Cover (fade, cover_fade_s, real time)
  Hold:  slot 1 spoilage (Inventory handler; players in session only)
         slot 2 payout (Deliveries handler → Economy price_box)
         slot 3 deliveries (Deliveries handler; item_received)
         slot 4 new day: day_number + 1, clock to sunrise, emit day_started (Hunger, Chill, Log resets)
         wake-up save (MVP: in-memory snapshot only; VS: file write ≤ 1 s)
         overnight joiners' records (co-op, Alpha)
         slot 5 wake: wake_in_bed → Player Controller place (last act), release()
  Reveal (fade up) → transition_finished
```
Budget: at most 3.3 s from fade out to fade up: a 0.4 s fade, a black hold of 1.5 s or less for steps 1–4 plus up to 1.0 s for the wake-up save, and a 0.4 s fade (Day, Night & Sleep Game Feel, AC-22). Deliveries' share is 250 ms (its AC-20). These budgets are first-story acceptance criteria (Can defer to implementation), not ADR content.

### 5. Save and load path

- **MVP (owner decision D1):** each stateful system registers a section (name, world or player, version, `to_plain`, `from_plain`, new-game defaults, and for Inventory and Hunger a catch-up step). `snapshot()` produces a Dictionary of plain values; `restore()` feeds it back. Nothing touches disk. AC round trips (Log AC-22, Deliveries AC-18) run in memory.
- **Vertical Slice:** the envelope, slots, checksum, backup, atomic write and save moments wrap the same snapshot (ADR-0012). The section API does not change.
- Saved state is stable ids and plain values only, never node references (Save/Load rule 9, Gear stable ids).

### 6. Initialisation order (the composition root builds, in this order)

1. Session & Composition (players: one local host at MVP; random streams; game time)
2. Event Hub
3. Fish Database, Gear & Item Database, the strain catalogue, the input action table and every tuning file (JSON under `res://data/`, ADR-0004: load and validate; on any error the game does not start and every error is listed)
4. Settings & Input (load the settings file, clamp, apply bindings; context = Main Menu or Gameplay; after the data pass, ADR-0005)
5. Save/Load section registry
6. Day, Night & Sleep (the clock; overnight slots open for registration)
7. Retro Rendering: `RetroFrame` (one instance, never freed; ADR-0001)
8. Scene Flow
9. (The area is no longer built here: Scene Flow loads and binds it under `RetroFrame.get_world_viewport()` after step 12, before save registration is closed and `new_game()`; ADR-0007)
10. Core: Player Controller (per player), Interaction, Shade (reads the pond's casters), Inventory, Fishing Log
11. Feature: Strains, Economy, Deliveries, Hunger, Chill, Casting, Bite Timing, Reel-in Needle (Hunger before Chill: Chill calls `can_smoke`; ADR-0003)
12. Presentation: HUD (and from VS, Audio, Main Menu)
13. Each stateful system registers its save section and overnight handlers in its own `setup`, as it is built. After the area is bound: `close_registration()`, then `new_game()` applies defaults (MVP) or `restore()` (VS), then `Main` places slot 0 at the area's wake point and Scene Flow reveals (ADR-0007 point 4, ADR-0008).

Subscription order to the Event Hub follows this order, which puts Log and Inventory ahead of HUD and Audio.

---

## API Boundaries

GDScript, typed. These are contracts for the ADRs to fix; the ADRs may rename. Engine types used: `Node`, `RefCounted`, `Resource`, `Signal`, `Callable`, `Dictionary`, `PackedVector2Array` — all exist unchanged since 4.0 (LOW). The 4.7 rule that an override inherits a typed return applies to every interface below that a test fake overrides.

```gdscript
## Session & Composition (Foundation). One instance, built first.
class_name Session extends Node
func players() -> Array[PlayerId]
func local_player() -> PlayerId
func is_host() -> bool                       # true in solo
func rng(stream: StringName) -> RandomNumberGenerator   # &"catch", &"wait", &"audio"; tests inject seeded ones
func game_dt(delta: float) -> float          # 0 when game time is stopped (solo pause, transition, overnight)
## Authority seam: a change to shared state is a command the host runs. Solo/MVP: runs at once, locally.
func request(command: GameCommand) -> void

## Event Hub (Foundation). Announcements only. Past-tense names (project naming.signals).
class_name EventHub extends Node
signal fish_landed(player: PlayerId, result: CatchResult)
signal day_started(day_number: int)
signal phase_changed(phase: StringName)
signal warning_raised(player: PlayerId, which: StringName)    # C5-01, ADR-0003
signal woke_in_bed(player: PlayerId, reason: StringName)      # C5-01
signal smoked(player: PlayerId, strain: StringName, chill_gain: float, mg_taken: int)
signal fish_sold(player: PlayerId, entry: StringName)
signal item_received(player: PlayerId, item: StringName)
# … the full list, payload types and owners: ADR-0003 Key Interfaces

## Save/Load section registry (Foundation, MVP stub per D1).
class_name SaveRegistry extends RefCounted
enum Scope { WORLD, PLAYER }
func register_section(def: SectionDef) -> void   # name, scope, version, to_plain, from_plain (-> Error), new_game, upgrades, catch_up + step, budget_bytes (ADR-0008)
func snapshot() -> Dictionary                 # plain values only: no Object, no NodePath
func restore(data: Dictionary) -> Error       # canonical form; unknown sections kept; missing ones get new_game values (ADR-0008)

## Day, Night & Sleep overnight slots (Foundation).
func register_overnight_step(slot: int, handler: Callable) -> void   # slot 1–3; 4 is day_started
func wake_in_bed(player: PlayerId, reason: StringName) -> void

## Scene Flow (Foundation).
func transition(req: TransitionRequest) -> bool   # false = refused (one per player); req carries kind, player, target area, on_hold, on_ended (ADR-0007)
func release(player: int, ok: bool = true) -> void
func current_area() -> AreaRoot                    # earlier modules get it through register_transitions (ADR-0007)

## Content (Foundation). Pure; the random source is always passed in.
func roll(request: CatchRequest, rng: RandomNumberGenerator) -> CatchResult       # Fish DB
func resolve(stat_key: StringName, base: float, loadout: Loadout) -> float       # Gear DB
```

**Invariants every caller respects**
- Every per-player call and event carries a `PlayerId`. No module stores "the player" as a single global.
- Queries are side-effect free: `is_water`, `in_shade`, `tier_for`, `can_fish`, `can_smoke`, `resolve`, `roll` (apart from the rng it is given).
- No module reads input devices; only Settings & Input does (its rule 1).
- No module saves a node reference. Sections hold stable ids and plain values.
- Only RetroFrame touches the frame; UI lives only in root-viewport CanvasLayers above the upscale (ADR-0001).
- A module on game time uses `Session.game_dt`, never raw `delta`.

**Guarantees each owner gives**
- Events fire synchronously, once, in a fixed subscriber order.
- `roll` with the same seed and the same requests gives the same results (Fish DB AC-28).
- `place` happens only in a transition's Hold, as the owner's last act (Scene Flow rule 5). The exceptions are Player Controller's own faded placements (`lie_down`, `get_up`, the stuck placement; Scene Flow rule 4, ADR-0006 point 10) and `Main`'s boot placement (ADR-0007 point 4).
- `snapshot()` → `restore()` is lossless for every registered section (MVP round-trip tests).

---

## ADR Audit

| ADR | Engine Compat | Version | GDD Linkage | Conflicts with this map | Valid |
|---|---|---|---|---|---|
| ADR-0001 Rendering Pipeline (Accepted 2026-12-15) | ✅ | ✅ 4.7.2 | ✅ (retro-rendering rules 1–18, shade rule 3, art bible) | None. Layer Foundation matches. Its "RetroFrame created by Scene Flow at boot" becomes "built by the composition root after Scene Flow's dependencies" (initialisation step 7); this is wording, not a conflict. Its deliberate SubViewport chain departs from the engine reference on purpose and says so | ✅ for 4.7.2. Accepted on the Mac interim run (conditions 1a, 3, 4; `production/qa/evidence/adr-0001-acceptance-2026-12-15/`); 1b and 2 owed before outside testers |
| ADR-0002 Game Composition, Session and Game Time (Accepted 2026-12-15) | ✅ | ✅ 4.7.2 | ✅ (9 GDDs) | None. Amends §6 (data pass at step 3, Hunger before Chill) | ✅ for 4.7.2; review CONCERNS, nothing blocking (`architecture-review-2026-12-15.md`) |
| ADR-0003 Event Hub and Interface Contracts (Accepted 2026-12-15) | ✅ | ✅ 4.7.2 | ✅ (12 loop GDDs) | None. Closes C5-01, C2-03, C5-02, C5-03, S-10, C3-08 | ✅ for 4.7.2; as above |
| ADR-0004 Content Data Format (Accepted 2026-12-15) | ✅ | ✅ 4.7.2 | ✅ (Fish DB, Gear, Strains, every tuning file) | None. JSON under `res://data/` | ✅ for 4.7.2; as above |
| ADR-0005 Input Actions, Contexts and Settings File (Accepted 2026-12-15) | ✅ | ✅ 4.7.2 | ✅ (settings-input, inventory-storage, hud, casting) | None. Closes C4-03 | ✅ for 4.7.2; as above |
| ADR-0006 Kayak Body and Player Physics (Accepted 2026-12-16) | ✅ | ✅ 4.7.2 (slide and sphere cast probed) | ✅ (player-controller, interaction, inventory-storage) | None. Closes QQ-02; amends ADR-0002 Decision 7's physics sentence | ✅ for 4.7.2; ramp, AC-36, `top_level` and budgets owed in the first stories |
| ADR-0007 Scene Structure and Transitions (Accepted 2026-12-16) | ✅ | ✅ 4.7.2 (export order, layer order, freed bodies probed) | ✅ (scene-flow-loading, day-night-sleep, player-controller, shade, interaction) | None. Registration for Day, Night & Sleep and Save/Load; area bound after step 12; CRT at 110 above the cover | ✅ for 4.7.2; CRT-on cover screenshot, boot load time and `uid://` paths owed in the first stories |
| ADR-0008 Save Section Registry and State Ownership (Accepted 2026-12-16) | ✅ | ✅ 4.7.2 (JSON round trip probed) | ✅ (save-load, inventory-storage, fishing-log-unc, deliveries-drop-box, hunger-munchies-drunk, day-night-sleep, chill-meter-smoking) | None. Closes C3-06 and C3-07 (QQ-05) | ✅ for 4.7.2; byte-stable write-back and the section budgets measured in the first stories |

### Traceability coverage

129 requirements in the baseline (Appendix), plus TR-settings-input-010. ADR-0001 (Accepted) covers **10** (TR-retro-rendering-001 to 008, TR-shade-sweet-spots-003, and the frame setters of TR-chill-meter-smoking-004). ADR-0002 to ADR-0005 (all Accepted 2026-12-15) are routed **74** registered requirements: 55 covered, 14 partial, and the 5 rows run 1 found misrouted now go to ADR-0006 or to their system's first story (`architecture-review-2026-12-15.md`). ADR-0006 to ADR-0008 (Accepted 2026-12-16) are routed **31**: 25 covered and 6 partial (`architecture-review-2026-12-16.md`; the three budget partials are first-story criteria). The rest are routed to ADR-0009 to ADR-0015 (all Accepted 2026-12-16, owner-confirmed defaults; acceptance evidence owed by each ADR's first story).

---

## Required ADRs

Numbers are provisional; `/architecture-decision` assigns the real ones. At `workflow: standard` the Foundation and Core ADRs are critical and block coding; the rest are advisory until their system is built.

### Must have before coding starts (Foundation and Core) — in this order

| # | ADR | Decides | Covers | Loop milestone? |
|---|---|---|---|---|
| ✅ | **Accept ADR-0001** Rendering Pipeline (done 2026-12-15) | The Mac interim run (AC-31 frame time with 128 wedges in the water shader, AC-12 re-run, off-axis fog); Windows GPU time and tint cost owed before outside testers | retro-rendering-001–008, shade-003 | Yes |
| 1 | **ADR-0002 Game composition, session and game time** (written 2026-12-14, Accepted 2026-12-15) | The composition root and boot order; the one-autoload policy; `PlayerId` and per-player keyed state; the host-authority seam (`request(command)`), solo = host; named, injectable random streams; `game_dt` and the pause | settings-input-006, day-night-sleep-001, fish-database-spawn-tables-003/004, bite-timing-001/002, shade-sweet-spots-004, economy-004, interaction-002, deliveries-drop-box-001 (authority), every per-player requirement | Yes |
| 2 | **ADR-0003 Event and interface contracts** (written 2026-12-14, Accepted 2026-12-15) | The Event Hub, its full typed signal list, payload types (`CatchResult` and others) and owners; synchronous ordered dispatch; events vs direct calls; past-tense naming. **Closes the carried Warnings C5-01** (name `warning_raised` and the wake event), **S-10** (when the drift-off ends a line), **C3-08** (the payout route, through Deliveries), plus C5-02 and C5-03 (HUD's catch rows) | day-night-sleep-002/003/006, casting-tangle-003, bite-timing-003, reel-in-needle-002/003, chill-meter-smoking-003, fishing-log-unc-001/002, economy-001/003/005, hud-catch-banner-002, audio-002 | Yes |
| 3 | **ADR-0004 Content data format** (written 2026-12-14, Accepted 2026-12-15) | Fish and Gear databases as JSON or Godot `Resource` files (Fish DB Open Question 6); stable ids, retired flags, load-time validation; where tuning knobs live (decided: JSON under `res://data/`, tuning in `data/tuning/<system>.json`) | fish-database-spawn-tables-001/006, gear-item-database-001–004, strains-unlock-chain-001 | Yes |
| 4 | **ADR-0005 Input actions, contexts and settings file** (written 2026-12-15, Accepted 2026-12-15) | `InputMap` use and the action table; the context model and its transitions, **including the dock-menu context (C4-03)**; active-device detection under 4.7's device IDs; rebinding capture; the settings file and its clamps; focus under 4.6 dual focus | settings-input-001–005, 007, 008, 009 | Yes |
| 5 | **ADR-0006 Kayak body and player physics** (written 2026-12-15, Accepted 2026-12-16) | Kinematic body on a flat water plane vs a Jolt body (Player Controller Open Question 5); physics interpolation vs per-frame integration for >60 Hz; pushes and the soft capsize; per-step budget; `aim_ray` and Interaction's one sphere cast per step | player-controller-001, 002 (`aim_ray`), 003, 005, 007, interaction-001, 003 | Yes |
| 6 | **ADR-0007 Scene structure and transitions** (written 2026-12-15, Accepted 2026-12-16) | The scene tree under `RetroFrame.get_world_viewport()`; the pond scene, the greybox shack zone, caster and wake-point markers; the transition contract built at MVP as a fade-only Foundation stub (Cover/Hold/Reveal, `release()`), so Day, Night & Sleep and Player Controller use the real contract instead of their own fades. Background loading is **out of scope** here (ADR-0013) | scene-flow-loading-001–005, 007, 008, day-night-sleep-005, player-controller-004/006 | Yes (structure and fade stub) |
| 7 | **ADR-0008 Save section registry and state ownership** (written 2026-12-16, Accepted 2026-12-16) | The MVP stub of owner decision D1: the `register_section` interface, world vs player scope, versions and upgrade steps, catch-up steps for frozen guest records (**W-1**), plain-value rules, `new_game()`. **Owns the player-record budget problem (C3-06)**: Fishing Log's ~22 KB estimate vs Save/Load's 20 KB record. Format and write method wait for ADR-0012 | save-load-001, 005, 008, 009, inventory-storage-003/005, hunger-munchies-drunk-004, fishing-log-unc-004/005, day-night-sleep-009, deliveries-drop-box-005 (C3-07 size bound) | Yes (Hunger and Day/Night register sections) |

### Should have before the relevant system is built

| # | ADR | Before | Covers |
|---|---|---|---|
| 8 | **ADR-0009 Per-vertex local lights** (written and Accepted 2026-12-16) (`max_local_lights`, Deck fallback 4 → 2; ADR-0001 follow-up) | Any lit night scene or lamp | retro-rendering-010 |
| 9 | **ADR-0010 Interior light-profile switch** (written and Accepted 2026-12-16) (ADR-0001 follow-up; Retro rule 13) | The first shack interior story | retro-rendering-009 |
| 10 | **ADR-0011 HUD and UI layer** (written and Accepted 2026-12-16) (CanvasLayer stack over the upscale, theme, UI scale Formula 5, `world_to_window`, focus handling, accessibility hooks) | The first HUD story (loop milestone) | hud-catch-banner-001/003/004, main-menu-intro-001, settings-input-004 (screens) |
| 11 | **ADR-0012 Save file format, atomic write and threading** (written and Accepted 2026-12-16) (Save/Load Open Question 4) | The first Vertical Slice Save/Load story | save-load-002, 003, 004, 006, 007, main-menu-intro-003 |
| 12 | **ADR-0013 Background loading** (written and Accepted 2026-12-16) (needs a core/loading engine reference first) | Any Vertical Slice Scene Flow load story | scene-flow-loading-006, main-menu-intro-002 |
| 13 | **ADR-0014 Audio buses and cue routing** (written and Accepted 2026-12-16) | The first Audio story (VS) | audio-001, 003, 004 |
| 14 | **ADR-0015 Net transport and replication** (written and Accepted 2026-12-16) (GodotSteam, ENet fallback; needs a GodotSteam reference first) | The Multiplayer GDD (Alpha) | bite-timing-006, save-load-005 (co-op half), player-controller-005 (remote pushes), interaction-002 (round trip) |

### Can defer to implementation
- Water shader wedge storage (uniform array vs data texture): ADR-0001 verification item 5.
- The fish parts-kit art pipeline and import post-processing that swaps imported materials for `retro_land.gdshader` (ADR-0001 rule).
- Audio variant selection details (Audio Formula 3): decided in ADR-0014 point 5.
- Per-system CPU and time budgets with no other architectural content (TR-shade-sweet-spots-005, AC-14; TR-casting-tangle-005, AC-30; TR-strains-unlock-chain-003, AC-18; TR-day-night-sleep-008, AC-20 and AC-22; TR-deliveries-drop-box-004, AC-20; the 0.5 ms per landing of TR-fishing-log-unc-004, AC-25): each is an acceptance criterion of that system's first story, measured there against the 16.67 ms frame; no ADR carries them.
- Localisation: `tr()` on every player-facing string from the first UI story (engine best practice); a string-table ADR only if localisation is scoped.

---

## Architecture Principles

1. **Every state has one owner, and every per-player state is keyed by `PlayerId` from the first line.** Co-op is Alpha, but no system may hold "the player" as a global. Shared state is changed only by a command the host runs; in solo the local player is the host. (Systems index: "no singleton state that can't be replicated"; gate TD concern 3.)
2. **Built, not found.** One composition root builds every system in a fixed order and injects its dependencies; at most one autoload. Pure rules (`roll`, `resolve`, Formula functions, shade geometry, `RetroGrid`) are `RefCounted` or static and unit-tested with fakes and seeded random streams. (Coding standards: DI over singletons, deterministic tests.)
3. **Announce up, call down.** Upward and sideways announcements go through the typed Event Hub, delivered synchronously in a fixed order; queries and commands are direct calls downward or across. A Foundation module never names a Feature type; it offers slots and registrations instead (overnight steps, save sections, transition owners).
4. **One game time.** Everything that runs "on game time" advances by `Session.game_dt`, which is zero in a solo pause, a solo transition and the overnight. No system reads the wall clock for gameplay.
5. **Data out of code, plain values into saves.** Fish, gear, strains, prices and every tuning knob live in data files (ADR-0004). Saves hold stable ids and plain values only. The Vertical Slice adds files around the MVP's in-memory contract and changes no system.

---

## Open Questions

| ID | Question | Resolve in | Must close before |
|---|---|---|---|
| QQ-01 | Does Godot 4.7.2 dispatch a signal's connections in connection order, and does `emit` run them synchronously? (NOT SOURCEABLE locally; the event path depends on it) | ADR-0003 verification, first Event Hub story | Any story that subscribes to `fish_landed` |
| QQ-02 | ~~Kinematic kayak or Jolt body; physics interpolation behaviour above 60 Hz (Player Controller OQ5)~~ Answered: kinematic `CharacterBody3D`, own per-frame interpolation, engine interpolation off (ADR-0006, Accepted) | ADR-0006 | First Player Controller story |
| QQ-03 | ~~JSON or `Resource` files for the content databases (Fish DB OQ6)~~ Answered: JSON (ADR-0004, Accepted) | ADR-0004 | First Fish DB story |
| QQ-04 | Background loading and two live scenes on the Deck (Scene Flow OQ2) | ADR-0013 (Accepted; verification in Scene Flow story 014) | Any Vertical Slice load story |
| QQ-05 | ~~Player record over budget: ~22 KB of log vs a 20 KB record (C3-06); Drop Box section unbounded (C3-07)~~ Answered: per-section byte budgets in the 20 KB record (Log 10 KB compact, Inventory 8 KB, others 2 KB) and a 100 KB Deliveries budget, checked by a CI fill test (ADR-0008, Accepted) | ADR-0008 (budget owner), ADR-0012 (encoding) | First Fishing Log story (record size is measured there, its AC-25) |
| QQ-06 | ~~When the drift-off ends a line: at once, or at the wake's `place` (S-10)~~ Answered: on `overnight_started` (ADR-0003 Decision 8, Accepted) | ADR-0003, with a wording fix in the three GDDs that disagree | First Casting or Bite Timing story touching midnight |
| QQ-07 | ~~The payout route (C3-08): Deliveries calls `price_box`; Economy and Day, Night & Sleep must stop describing a direct flow~~ Answered: ADR-0003 Decision 10 (Accepted) | ADR-0003, plus GDD wording | First Deliveries story (full MVP) |
| QQ-08 | GodotSteam on 4.7: build, Deck detection for Settings' first-run UI scale, Steam user folders for slots | ADR-0015 (Accepted; verification in the first Multiplayer story) | Alpha; MVP uses no Steam API (Settings falls back to 100% UI scale) |
| QQ-09 | Global shader uniforms for `internal_size`, `snap_step_px`, `wobble` (ADR-0001: NOT SOURCEABLE) | ADR-0001's first rendering story | First land-shader story |
| QQ-10 | ~~ADR-0001 acceptance: the Mac interim run (AC-31 frame time, 128 wedges in the water shader, AC-12 re-run, off-axis fog)~~ Answered: Accepted 2026-12-15. Still owed: Windows GPU time and tint cost (platform decision 2026-12-14, P3) | ADR-0001 Status; the Deck run (`prototypes/retro-shade-concept/STEAM-DECK-TEST.md`) moves to the Linux/Deck milestone | Any Retro Rendering story |

---

## Appendix: Technical Requirements Baseline

Extracted from 23 GDDs | 129 requirements | 120 registered (73 on 2026-12-15, 28 + 19 on 2026-12-16), 9 provisional
(`tr-registry.yaml` holds the 73 rows routed to ADR-0002 to ADR-0005, the 28 routed to ADR-0006 to ADR-0008 and the 19 routed to ADR-0009 to ADR-0015 (registered at their acceptance, 2026-12-16; coverage not yet reviewed by `/architecture-review`), plus TR-settings-input-010 (rule 8, Graphics), which has no row here. The other IDs stay provisional until `/architecture-review` registers them; cite only registered IDs in stories.)

Coverage column: the existing or required ADR that answers it. ✅ = covered by ADR-0001 (Accepted).

| Req ID (provisional) | System | Requirement | Domain | ADR |
|---|---|---|---|---|
| TR-retro-rendering-001 | Retro Rendering | Fixed frame order: world → post → nearest upscale → native UI → optional CRT (rule 1) | Rendering | ✅ 0001 |
| TR-retro-rendering-002 | Retro Rendering | 270-line world at an even integer width from the window (Formula 1), bars outside 4:3–21:9 | Rendering | ✅ 0001 |
| TR-retro-rendering-003 | Retro Rendering | Per-vertex light, vertex snap, affine UVs, nearest textures; no shadows, glow, AA, AE, SS effects or HDR output (rules 3, 8, 9) | Rendering | ✅ 0001 |
| TR-retro-rendering-004 | Retro Rendering | Fixed depth fog 32–180 m; light, tint and fog colour follow the clock (rule 4) | Rendering | ✅ 0001 |
| TR-retro-rendering-005 | Retro Rendering | Flat hard-edged shade on water only, ≥ 3:1 against lit water at casting range at Brightness 0.8 with CRT on (rules 5–6, AC-12) | Rendering | ✅ 0001 |
| TR-retro-rendering-006 | Retro Rendering | Vibrance and YAK LOCKED blur for the local player, at internal resolution (rule 7) | Rendering | ✅ 0001 |
| TR-retro-rendering-007 | Retro Rendering | Per-object tint before fog, never on water or shade (rule 18, AC-33); no state, save or replication (rule 16) | Rendering | ✅ 0001 |
| TR-retro-rendering-008 | Retro Rendering | Deck: p99 ≤ 16.67 ms; post + upscale + CRT ≤ 1.0 ms GPU (AC-31) | Performance | ✅ 0001 (acceptance run owed) |
| TR-retro-rendering-009 | Retro Rendering | Interior light profile switched at the zone boundary (rule 13) | Rendering | 0010 |
| TR-retro-rendering-010 | Retro Rendering | Per-vertex local lights capped by `max_local_lights`, Deck fallback 4 → 2 (rules 3, 17) | Rendering | 0009 |
| TR-settings-input-001 | Settings & Input | Every input is a named action; no other system reads a device (rules 1–2) | Input | 0005 |
| TR-settings-input-002 | Settings & Input | Two bindings per action per family; both families live; active device by threshold (rules 3–5, Formula 4) | Input | 0005 |
| TR-settings-input-003 | Settings & Input | Exactly one input context; non-live actions dropped; leaving a context sends `cancelled` (rules 6–7) | Input | 0005 |
| TR-settings-input-004 | Settings & Input | Rebinding: capture, conflict swap, no action left unbound, reset per family (rules 10–14) | Input / UI | 0005, 0011 |
| TR-settings-input-005 | Settings & Input | One settings file per machine, never in a save; load clamps and validates (rules 15–16) | Core | 0005 |
| TR-settings-input-006 | Settings & Input | Solo pause `game_time_paused` stops everything on game time; no pause in co-op (rule 17) | Core | 0002 |
| TR-settings-input-007 | Settings & Input | Forced exits: overnight, scene load, Turn & Burn, quit request (rule 20) | Core | 0005 |
| TR-settings-input-008 | Settings & Input | A dock-menu input context (C4-03; Inventory AC-19–21 wait on it) | Input | 0005 |
| TR-settings-input-009 | Settings & Input | ≤ 0.1 ms per frame; an input reaches gameplay in the frame it arrives (AC-41) | Performance | 0005 |
| TR-day-night-sleep-001 | Day, Night & Sleep | One clock, advancing only in Gameplay and Phone contexts and unpaused; stopped in solo transitions (rules 1–2) | Core | 0002 |
| TR-day-night-sleep-002 | Day, Night & Sleep | Publishes `time_of_day`, `phase`, `is_night`, `seconds_to_midnight`, `day_number`; emits `phase_changed` (rule 3) | Core | 0003 |
| TR-day-night-sleep-003 | Day, Night & Sleep | Two warnings in real seconds, once a day, none for a player in bed; no named signal yet (rule 4, C5-01) | Core | 0003 |
| TR-day-night-sleep-004 | Day, Night & Sleep | Midnight drift-off waits up to 20 s of game time for any catch in progress (rule 6, Formula 3) | Core | 0003 |
| TR-day-night-sleep-005 | Day, Night & Sleep | Overnight handover: context change before input is read, steps 1–4 in fixed order, wake-up save, step 5 (rule 8) | Core | 0007 |
| TR-day-night-sleep-006 | Day, Night & Sleep | `wake_in_bed(player, reason)` shared by the overnight and the blackout; never two at once (rule 9) | Core | 0003 |
| TR-day-night-sleep-007 | Day, Night & Sleep | Co-op: host clock, overnight when all are in bed, per-player steps only for players in the session (rules 7–8) | Network | 0002 |
| TR-day-night-sleep-008 | Day, Night & Sleep | ≤ 0.05 ms per frame (AC-20); overnight ≤ 3.3 s, black hold ≤ 1.5 s for steps 1–4 (AC-22) | Performance | 0007 (the fade); budgets: first story |
| TR-day-night-sleep-009 | Day, Night & Sleep | `day_number` and `time_of_day` saved; a bad value clamped on load (rule 10) | Persistence | 0008 |
| TR-save-load-001 | Save/Load | Section registry: name, world or player scope, version, upgrades, catch-up step; stable ids and plain values only (rule 9; MVP stub, D1) | Persistence | 0008 |
| TR-save-load-002 | Save/Load | Envelope: header, world sections, player records with host flag, Steam ID, `last_seen_s`, `left_day` (rule 8) | Persistence | 0012 |
| TR-save-load-003 | Save/Load | Saves only at wake-up, Turn & Burn and a quit request; none in the overnight or a load; queued-quit rules (rules 5–6) | Persistence | 0012 |
| TR-save-load-004 | Save/Load | Never half-written: write beside, read back, replace, one backup, checksum; ≤ 2 MB, ≤ 1 s, no Deck frame > 16.67 ms (rules 10–11, AC-25) | Persistence / Performance | 0012 |
| TR-save-load-005 | Save/Load | Co-op: the host's save holds the session; guest records by Steam ID; absent records frozen, catch up once (rules 12–16, W-1) | Persistence / Network | 0008 (catch-up), 0015 (co-op) |
| TR-save-load-006 | Save/Load | Guest record cap and least-recently-seen eviction (Formula 1, rule 18) | Persistence | 0012 |
| TR-save-load-007 | Save/Load | Play time counts running time with a 1 s per-frame cap, not when paused (Formula 2) | Persistence | 0012 |
| TR-save-load-008 | Save/Load | A player record within 20 KB (AC-25); overrun owned by no GDD (C3-06) | Persistence | 0008 |
| TR-save-load-009 | Save/Load | Load: upgrade old sections in order, keep unknown sections and ids, create missing sections from new-game values (rule 11) | Persistence | 0008 |
| TR-scene-flow-loading-001 | Scene Flow | One per-player contract `transition(kind, owner, target)`; Cover, Hold, Reveal; the owner calls `release()` (rules 1–3) | Core | 0007 |
| TR-scene-flow-loading-002 | Scene Flow | Kinds: Start, Repack, Push-off, Climb-out, Back to menu, Overnight, Travel (rule 4) | Core | 0007 |
| TR-scene-flow-loading-003 | Scene Flow | Placement only in Hold, as the owner's last act (rule 5) | Core | 0007 |
| TR-scene-flow-loading-004 | Scene Flow | Context changes before input is read; game time stops in solo (rules 6–7) | Core | 0007 |
| TR-scene-flow-loading-005 | Scene Flow | Skip a cutscene by holding `interact` for `skip_hold_s` (rule 8) | Input | 0007 |
| TR-scene-flow-loading-006 | Scene Flow | Background level load; loading screen ≥ `load_min_s`; `hold_cap_s` failure; two scenes may coexist (rules 10, 14; OQ2 NOT SOURCEABLE) | Core | 0013 |
| TR-scene-flow-loading-007 | Scene Flow | Every cover drawn in the UI layer above HUD and phone (rule 11) | Rendering / UI | 0007 |
| TR-scene-flow-loading-008 | Scene Flow | Emits `load_started`, `load_finished(kind, ok)`, `transition_finished(player, kind, ok)` | Core | 0007 |
| TR-fish-database-spawn-tables-001 | Fish Database | Fish and junk catalogue in data files; JSON or resources is open (OQ6) | Core | 0004 |
| TR-fish-database-spawn-tables-002 | Fish Database | Pure catch rules: request → result (Formulas 1, 2, 4); no per-player state | Core | 0004 |
| TR-fish-database-spawn-tables-003 | Fish Database | Random source injected; same seed and requests give the same results (AC-28) | Core | 0002 |
| TR-fish-database-spawn-tables-004 | Fish Database | The host rolls every catch | Network | 0002 |
| TR-fish-database-spawn-tables-005 | Fish Database | 10,000 back-to-back requests within the Deck frame budget (AC-49) | Performance | 0004 |
| TR-fish-database-spawn-tables-006 | Fish Database | Stable ids; an unknown id in a logged set changes nothing (AC-41) | Core | 0004 |
| TR-gear-item-database-001 | Gear & Item Database | Item catalogue with stable ids, retired flag, starting kit, in data files | Core | 0004 |
| TR-gear-item-database-002 | Gear & Item Database | One modifier rule `resolve(stat_key, base, loadout)`: flats add, percents add clamped 0.5–2.0, smoking factors multiply | Core | 0004 |
| TR-gear-item-database-003 | Gear & Item Database | Gear owns the stat-key list and per-key bands; each system owns its base values | Core | 0004 |
| TR-gear-item-database-004 | Gear & Item Database | A retired id loads as an inert item | Persistence | 0004 |
| TR-player-controller-001 | Player Controller | Walking and paddling from `move`/`look`; kinematic or Jolt body open (OQ5); smooth camera above 60 Hz (AC-36) | Physics | 0006 |
| TR-player-controller-002 | Player Controller | `aim_ray` for every other system | Physics | 0006, 0003 |
| TR-player-controller-003 | Player Controller | Published states: On foot, Kayak, Boarding, Disembarking, Capsized, In Bed | Core | 0006 |
| TR-player-controller-004 | Player Controller | `place(point)` is the only placement; `lie_down`, `get_up` | Core | 0007 |
| TR-player-controller-005 | Player Controller | `apply_push(impulse, source)`; soft capsize that costs no items | Physics | 0006 |
| TR-player-controller-006 | Player Controller | One wake point per player slot (rule 17) | Core | 0007 |
| TR-player-controller-007 | Player Controller | ≤ 0.2 ms per physics step for four controllers on the host (AC-34) | Performance | 0006 |
| TR-interaction-001 | Interaction (E) | One focused object within reach along `aim_ray`; glyph, verb, name; tint through `RetroTint` | Physics / Rendering | 0006 |
| TR-interaction-002 | Interaction (E) | `query`/`use` routed to the object's owner; shared objects answered by the host (rule 15) | Network | 0002 |
| TR-interaction-003 | Interaction (E) | ≤ 0.1 ms per physics step (AC-24) | Performance | 0006 |
| TR-shade-sweet-spots-001 | Shade Sweet Spots | Wedges are a pure function of casters, `pond_north_deg` and the clock; `is_water`, `in_shade` | Core | 0003 |
| TR-shade-sweet-spots-002 | Shade Sweet Spots | No sweet spots at night | Core | 0003 |
| TR-shade-sweet-spots-003 | Shade Sweet Spots | Wedge quads handed to the frame each frame, up to `max_casters` (rule 3) | Rendering | ✅ 0001 |
| TR-shade-sweet-spots-004 | Shade Sweet Spots | Same shade for every peer; the host's `in_shade` counts (rule 10) | Network | 0002 |
| TR-shade-sweet-spots-005 | Shade Sweet Spots | ≤ 0.2 ms with 128 casters and 100 tests a frame (AC-14) | Performance | first story |
| TR-inventory-storage-001 | Inventory & Storage | Per-player stringer, Cooler, Tackle Box loadout, owned gear, dresser, fridge | Core | 0002 |
| TR-inventory-storage-002 | Inventory & Storage | Stringer keeps the best fish when full; one capped stack per Cooler slot | Core | 0003 |
| TR-inventory-storage-003 | Inventory & Storage | Carries out spoilage (overnight step 1) and the blackout loss; catch-up step for a frozen guest | Persistence | 0008 |
| TR-inventory-storage-004 | Inventory & Storage | `loadout(player)` for every gear resolve | Core | 0004 |
| TR-inventory-storage-005 | Inventory & Storage | Player section about 8 KB | Persistence | 0008 |
| TR-inventory-storage-006 | Inventory & Storage | Dock menus (Smoke & Tackle, Stash) at MVP need their own input context (C4-03) | Input / UI | 0005 |
| TR-fishing-log-unc-001 | Fishing Log & Unc | Per-player rows per species per pond, filled from `fish_landed`, `fish_sold`, `item_received` | Core | 0003 |
| TR-fishing-log-unc-002 | Fishing Log & Unc | Emits `entry_logged`, `personal_best_set`, `trophy_landed`, `rarity_completed`; `has_reached(key)` | Core | 0003 |
| TR-fishing-log-unc-003 | Fishing Log & Unc | Supplies the logged set for each catch request | Core | 0003 |
| TR-fishing-log-unc-004 | Fishing Log & Unc | ≤ 0.5 ms per landing; section size measured (AC-25; ~22 KB vs a 10 KB gate, C3-06) | Performance / Persistence | 0008 |
| TR-fishing-log-unc-005 | Fishing Log & Unc | Session-only at MVP, in the in-memory section (D1) | Persistence | 0008 |
| TR-casting-tangle-001 | Casting & Tangle | `fish` press, hold, release, cancel → charge and cast to the aim point; per-player line state | Input / Core | 0005 |
| TR-casting-tangle-002 | Casting & Tangle | `is_water` once per cast; the outcome is deterministic (rule 1) | Core | 0003 |
| TR-casting-tangle-003 | Casting & Tangle | Emits `line_landed`, `line_lost(player, reason)`, `line_reeled_in`, `cast_refused`; reads `can_fish` | Core | 0003 |
| TR-casting-tangle-004 | Casting & Tangle | Tangle mash and the Settings accessibility modes (assist mash rate) | Input | 0005 |
| TR-casting-tangle-005 | Casting & Tangle | ≤ 0.05 ms with four lines (AC-30) | Performance | first story |
| TR-bite-timing-001 | Bite Timing | Wait drawn from its own wait dice (Formulas 1–2), using `in_shade` and `is_night` | Core | 0002 |
| TR-bite-timing-002 | Bite Timing | Catch request at the bite from a separate catch-dice stream; simultaneous bites taken in player order | Core | 0002 |
| TR-bite-timing-003 | Bite Timing | 1.5 s hook-set; `bite_started`, `fish_hooked`, `catch_cancelled`, `catch_ended`; `catch_in_progress` for the whole catch | Core | 0003 |
| TR-bite-timing-004 | Bite Timing | No bite while the clock is held at 24:00 (rule 14) | Core | 0003 |
| TR-bite-timing-005 | Bite Timing | Bonus flags spent only when the fish is landed | Core | 0003 |
| TR-bite-timing-006 | Bite Timing | Host authority and a guest's hook-set timing (Multiplayer, provisional) | Network | 0015 |
| TR-reel-in-needle-001 | Reel-in Needle | Per-player gauge on game time; rarity speed and zones; gear resolve; YAK LOCKED 1.25× | Core | 0002 |
| TR-reel-in-needle-002 | Reel-in Needle | `fish_landed` announced before `catch_resolved` ends the catch (rule 9); `catch_cancelled` closes it silently | Core | 0003 |
| TR-reel-in-needle-003 | Reel-in Needle | Presentation events `needle_stopped`, `fish_escaped` | Core | 0003 |
| TR-chill-meter-smoking-001 | Chill Meter & Smoking | Per-player meter on game time; five states; 60 s YAK LOCKED; re-arm below 50 | Core | 0002 |
| TR-chill-meter-smoking-002 | Chill Meter & Smoking | A hit takes weed from the Cooler; `can_smoke` from Hunger | Core | 0003 |
| TR-chill-meter-smoking-003 | Chill Meter & Smoking | Emits `smoked`, `yak_locked`, `yak_ended`, `smoke_refused`; publishes the Chill state and the strain in effect | Core | 0003 |
| TR-chill-meter-smoking-004 | Chill Meter & Smoking | Drives the frame's vibrance and blur for the local player | Rendering | ✅ 0001 (setters), 0003 |
| TR-chill-meter-smoking-005 | Chill Meter & Smoking | Saves nothing; resets on `day_started` | Persistence | 0008 |
| TR-chill-meter-smoking-006 | Chill Meter & Smoking | ≤ 0.05 ms for four meters (AC-31) | Performance | 0002 |
| TR-hunger-munchies-drunk-001 | Hunger, Munchies & Drunk | Per-player Hunger, Munchies and Drunk on game time; each hit speeds them | Core | 0002 |
| TR-hunger-munchies-drunk-002 | Hunger, Munchies & Drunk | `can_fish` and `can_smoke` gates | Core | 0003 |
| TR-hunger-munchies-drunk-003 | Hunger, Munchies & Drunk | Eat and drink; the blackout calls `wake_in_bed(player, blackout)` and removes carried fish and the Cooler | Core | 0003 |
| TR-hunger-munchies-drunk-004 | Hunger, Munchies & Drunk | Overnight charge and top-up on `day_started`; a catch-up step; plain-value section | Persistence | 0008 |
| TR-strains-unlock-chain-001 | Strains & Unlock Chain | Four strains per pond, unlocked from the Log; a fixed starter strain at the loop milestone (D2) | Core | 0004 |
| TR-strains-unlock-chain-002 | Strains & Unlock Chain | `tier_for(strain, pond)`, `highest_unlocked_tier`; `strain_unlocked` event | Core | 0003 |
| TR-strains-unlock-chain-003 | Strains & Unlock Chain | `catalogue` < 1 ms, `tier_for` < 0.01 ms (AC-18) | Performance | first story |
| TR-economy-001 | Economy | One wallet per player in whole cents; `cash_changed` | Core | 0003 |
| TR-economy-002 | Economy | Prices from rarity, weight, trophy, area; Quick Sell; repeat-Legendary factor; items by tier | Core | 0004 |
| TR-economy-003 | Economy | Deliveries calls `price_box` and `order_strain`; Economy never calls Deliveries | Core | 0003 |
| TR-economy-004 | Economy | The host runs every transaction (rule 15) | Network | 0002 |
| TR-economy-005 | Economy | One payout route (C3-08) | Core | 0003 |
| TR-deliveries-drop-box-001 | Deliveries & Drop Box | One Drop Box world section keyed by player, run by the host | Persistence / Network | 0002 |
| TR-deliveries-drop-box-002 | Deliveries & Drop Box | Overnight steps 2 and 3: payout through Economy, arrivals; absent guests still credited | Core | 0003 |
| TR-deliveries-drop-box-003 | Deliveries & Drop Box | The MVP dock stand-in screen for The Guy and Quick Sell | UI | 0011 |
| TR-deliveries-drop-box-004 | Deliveries & Drop Box | ≤ 250 ms of the overnight with 200 catches and 50 lines (AC-20) | Performance | first story |
| TR-deliveries-drop-box-005 | Deliveries & Drop Box | Section size unbounded (C3-07) | Persistence | 0008 |
| TR-hud-catch-banner-001 | HUD & Catch Banner | Meters, cash, stringer, fishing cues, one message line, warnings, catch banner; owns no gameplay value | UI | 0011 |
| TR-hud-catch-banner-002 | HUD & Catch Banner | Collects a landing's follow-on events in the same frame; hidden in Cutscene / Loading | UI | 0003 |
| TR-hud-catch-banner-003 | HUD & Catch Banner | Native-resolution UI layer outside the world chain; UI scale; world-anchored UI through `world_to_window` | UI / Rendering | 0011 |
| TR-hud-catch-banner-004 | HUD & Catch Banner | ≤ 0.5 ms CPU (AC-20) | Performance | 0011 |
| TR-main-menu-intro-001 | Main Menu & Intro | Title at pinned dusk; New Sesh slots, Repack, Delete, Help, Credits, Settings, Quit | UI | 0011 |
| TR-main-menu-intro-002 | Main Menu & Intro | Asks Scene Flow for Start and Repack; the intro is Start's skippable cover | Core | 0013 |
| TR-main-menu-intro-003 | Main Menu & Intro | Shows slot summaries and Damaged and newer-version states | Persistence | 0012 |
| TR-audio-001 | Audio | Six buses with Settings volumes; mute when unfocused | Audio | 0014 |
| TR-audio-002 | Audio | Cues from other systems' events; a seedable random stream | Audio | 0003 |
| TR-audio-003 | Audio | Ambience by time of day; area music; announcer voice; ducking for covers, voice and FISH ON; YAK LOCKED muffle | Audio | 0014 |
| TR-audio-004 | Audio | Cover audio from Scene Flow's transitions | Audio | 0014 |
