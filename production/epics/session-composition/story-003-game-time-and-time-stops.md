# Story 003: Game time and named time stops

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 6, which answers settings-input rule 17 (TR-settings-input-006), day-night-sleep rules 1–2 (TR-day-night-sleep-001) and scene-flow-loading rule 7.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Every game-time timer reads `Session.game_dt(delta, player)`, which returns `0.0` while any time stop applies and `delta` otherwise. Owners place and lift named stops (`&"settings"`, `&"transition"`, `&"overnight"`). The engine is never paused, so the phone, HUD, menus and fades keep running.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: No post-cutoff API is used. `SceneTree.paused` and `Engine.time_scale` are deliberately not used.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt(delta, player)`; time stops are named.
- Forbidden: Never use `SceneTree.paused` or `Engine.time_scale` to stop game time. Never advance game-time state with raw `delta`.
- Guardrail: one `game_dt` call per ticking module per frame, negligible against 16.67 ms.

---

## Acceptance Criteria

*From ADR-0002 Decision 6, its Validation Criteria and its Key Interfaces (`has_stop`, added by ADR-0012 and folded in 2026-12-16), scoped to this story:*

- [ ] `game_dt(delta, player)` returns `0.0` while any stop applies to that player and `delta` otherwise, tested per reason (`&"settings"`, `&"transition"`, `&"overnight"`) and per player slot.
- [ ] A stop placed for `WORLD` applies to every player; a stop that names a player applies only to that player.
- [ ] `resume_time(reason, player)` lifts only that reason: `game_dt` stays `0.0` while another reason still applies and returns `delta` once none does.
- [ ] No script under `src/` uses `SceneTree.paused` or `Engine.time_scale` to stop game time (scan test).
- [ ] `has_stop(reason)` returns `true` while a stop with that reason is in place, for `WORLD` or for any player, and `false` once it is lifted; other reasons do not affect it (ADR-0002 Key Interfaces, added by ADR-0012).

---

## Implementation Notes

*Derived from ADR-0002 Decision 6:*

- `game_dt(delta: float, player: int = WORLD) -> float`, `stop_time(reason: StringName, player: int = WORLD) -> void`, `resume_time(reason: StringName, player: int = WORLD) -> void`. `WORLD` (`-1`) is for world timers such as the clock.
- Who places which stop is the owner's story, not this one: Settings & Input places `&"settings"` only in solo, Scene Flow places `&"transition"` for a solo transition, Day, Night & Sleep places `&"overnight"`.
- ADR-0002 is silent on two cases; this story proposes and records the answer in the method's doc comment: placing the same reason twice for the same scope is one stop (a reason name is the identity, so one `resume_time` lifts it), and a per-player stop does not stop the `WORLD` clock. In co-op which stops are per-player is Day, Night & Sleep's and Multiplayer's call; the `player` parameter is already in the signature for that.
- `has_stop(reason: StringName) -> bool` is a query over the same stop set. ADR-0012 does not say whether a stop for one player counts, and its only callers (SaveLoad's play time, Audio's pause) ask about `&"settings"`, the solo pause. This story answers "any scope counts" and records that in the doc comment; if co-op needs it narrowed, it gains a `player` parameter then.
- Tests free any `Session` they build.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 006: `Main` passing `delta` to each module's `tick`
- Settings & Input, Scene Flow and Day, Night & Sleep epics: placing and lifting their own stops

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/session/session.gd (time logic unchanged; doc comments record: one stop per reason and scope, a player stop never stops the WORLD clock, resume lifts only its own scope; `has_stop` added, any scope counts; unused `is_time_stopped` removed)
- tests/unit/session/session_game_time_test.gd (new, 10 tests)
- tests/unit/session/session_time_test.gd (deleted; its 3 tests are covered by the new file)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/session/session_game_time_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 10/10 pass (full suite 98/98, `commands.test`); headless boot clean

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: `production/epics/session-composition/story-006-main-tick-drivers.md`
