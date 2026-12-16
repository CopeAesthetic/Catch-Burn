# Story 006: Main builds EventHub at step 2 and injects it

> **Epic**: Event Hub
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 1 (build step 2) and ADR-0003 Decisions 2 and 4 (connect in `setup`, build order = dispatch order).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0002: Game Composition, Session and Game Time for the build step)
**ADR Decision Summary**: `EventHub` is built second by `Main`, right after Session, and injected through `setup()` into every module that emits or listens. Because `Main` calls `setup` in build order and listeners connect only in `setup`, every signal's listeners run in build order. An event emitted during the build reaches only modules built earlier, so a module pulls its initial state by query in `setup()`.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: No post-cutoff API is used. Relies on connection-order dispatch, proven in story 001.

**Control Manifest Rules (this layer)**:
- Required: Build order = setup order = Event Hub subscriber order = tick order; `EventHub` is step 2. Listeners connect in `setup()` only.
- Forbidden: Never reach the hub through `get_node`, `/root`, a group, a static or a global; it is injected.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0002 Decision 1 and ADR-0003 Decisions 2 and 4, scoped to this story:*

- [ ] `Main.build()` constructs `EventHub` as build step 2, after Session, calls its `setup` and adds it as a child; it is the only `EventHub` in the tree.
- [ ] Stub modules built after it receive the same `EventHub` in `setup`, connect a listener there, and a probe `announce_*` reaches them in build order.
- [ ] `Services` gains a typed `events: EventHub` field that `Main` fills, so a scene root's `bind` can pass it on.

---

## Implementation Notes

*Derived from ADR-0002 Decision 1 and ADR-0003 Decisions 2 and 4:*

- Add the hub to `Main`'s ordered build list at step 2 (the mechanism is Session & Composition story 005). Its `setup()` takes nothing at MVP; keep the call so the build pattern stays uniform.
- The `events` field on `Services` was left for this epic by Session & Composition story 008.
- A module never learns its starting state from an event raised during the build; this story's stubs check that a probe emitted mid-build reaches only stubs built before the emitter.
- Tests free every node they build.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Session & Composition story 005: the build list mechanism
- Story 007: listener order for the real `fish_landed` listeners

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/main/main.gd (EventHub step calls `events.setup()`; new `make_services()`, used by `build()`)
- src/event_hub/event_hub.gd (empty documented `setup()`)
- docs/architecture/adr-0003-event-hub-and-interface-contracts.md (Key Interfaces lists `setup()`)
- tests/unit/event_hub/event_hub_signals_test.gd (allows `setup()` as the hub's one non-wrapper method)
- tests/integration/event_hub/main_builds_event_hub_test.gd (new, 6 tests)
- src/areas/services.gd unchanged (`events` was already a typed field, filled by Main)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/event_hub/main_builds_event_hub_test.gd` OR playtest doc

**Status**: [x] Created 2026-12-16; 6/6 pass (full suite 91/91, `commands.test`); headless boot clean; loop capture 13/13 in `production/qa/evidence/sprint-001/eh-006/`

---

## Dependencies

- Depends on: `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`, `production/epics/session-composition/story-005-main-composition-root.md`, `production/epics/session-composition/story-008-services-bundle-and-bind.md`
- Unlocks: `production/epics/event-hub/story-007-fish-landed-listener-order.md`, `production/epics/event-hub/story-008-midnight-drift-off.md`
