# Story 006: Main tick drivers (_process and _physics_process)

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 7 (explicit tick order), as amended by ADR-0006 Decision 2 (`Main._physics_process`).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Main._process(delta)` drains deferred commands, then calls each game-time module's `tick(delta)` in build order, and each module asks `Session.game_dt` for its own scaled delta. A game-time module never implements `_process`. Physics modules never implement `_physics_process`: `Main._physics_process(delta)` calls each one's `physics_tick(delta)` in build order (ADR-0006).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: No post-cutoff API is used. Physics runs at 60 Hz and `physics/common/physics_interpolation` stays off (ADR-0006 Decision 3); that is the Player Controller epic's, not this story's.

**Control Manifest Rules (this layer)**:
- Required: `Main._process(delta)` calls each game-time module's `tick(delta)` in build order; `Main._physics_process(delta)` calls each physics module's `physics_tick(delta)` in build order.
- Forbidden: Never use raw `delta` to advance game-time state, and never implement `_process` in a game-time module or `_physics_process` in a physics module.
- Guardrail: one `game_dt` call per ticking module per frame, negligible against 16.67 ms.

---

## Acceptance Criteria

*From ADR-0002 Decision 7 and its Implementation Guidelines, and ADR-0006 Decision 2, scoped to this story:*

- [ ] `Main._process(delta)` first drains deferred commands (story 004), then calls `tick(delta)` on each game-time module in build order, passing the raw `delta` (each module asks `Session.game_dt` itself); recording stubs prove the order.
- [ ] `Main._physics_process(delta)` calls `physics_tick(delta)` on each physics module in build order.
- [ ] No game-time module implements `_process` and no physics module implements `_physics_process` (scan test over `src/`); Presentation nodes (HUD, Audio, RetroFrame) are not ticked by `Main` and use the engine's own `_process`.

---

## Implementation Notes

*Derived from ADR-0002 Decision 7 and ADR-0006 Decision 2:*

- Which modules tick, and which are physics modules, is declared by the build-list entry (this story fixes how: a flag on the entry, or the module having the method; record the choice in the doc comment). At MVP the physics modules are Player Controller, then Interaction.
- Scene Flow's `tick` is the one game-time module that receives and uses real `delta` (its covers run on real time; ADR-0007 Decision 7). `Main` still passes raw `delta` to every module; the choice to call `game_dt` is the module's.
- The drain runs before any tick so a command queued by the previous frame's code is handled first.
- The scan test and the order tests use stubs, since the real modules arrive in other epics; those epics must keep the scan green.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 003 and story 004: `game_dt` and the command queue themselves
- Player Controller and Interaction epics: their `tick` / `physics_tick` bodies and `Session.game_dt` use

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/main/main.gd
- tests/integration/session/main_tick_order_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/session/main_tick_order_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-004-game-command-request-seam.md`, `story-005-main-composition-root.md` (and story 003 for the `game_dt` the modules call)
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
