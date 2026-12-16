# Story 003: EventHub signals and announce_* wrappers

> **Epic**: Event Hub
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Decisions 1, 5 and 6, and its Key Interfaces signal table.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `EventHub` is one `Node` of typed, past-tense signals and nothing else: no game state, no logic, no queue. Each signal has a wrapper `announce_<name>(...)` with the same typed parameters that only emits, so an emitter holding a typed `EventHub` reference has its argument types checked. Every per-player signal takes `player: int` first; Settings & Input's three machine-local signals carry no player.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: The `announce_*` wrappers return `void`, so the 4.7 typed-return rule for overrides does not touch them; tests use the real hub, not a fake. Whether the analyzer checks `emit` arguments is story 001's item 4; the wrappers exist because of it.

**Control Manifest Rules (this layer)**:
- Required: One `EventHub` `Node` of typed signals, built second; emitters call `announce_<signal>(...)`, which only emits. Every per-player signal takes `player: int` first. Every signal name is past tense.
- Forbidden: Never call `emit` on the hub's signal directly. Never pass a `Node`, a non-content `Resource`, a `Callable` or a live module object in a signal. Never use a string-keyed message bus.
- Guardrail: Event dispatch is synchronous; the hub adds no per-frame allocation.

---

## Acceptance Criteria

*From ADR-0003 Decisions 1, 3, 5, 6 and the Key Interfaces table, scoped to this story:*

- [ ] `EventHub` declares every signal in ADR-0003's Key Interfaces table, with the listed names and parameter types, and nothing else besides the wrappers (no game state, no logic, no queue); a test compares `get_signal_list()` with the table.
- [ ] Each signal has an `announce_<name>` wrapper with the same typed parameters that only emits; calling it reaches a connected listener with the same arguments.
- [ ] Every signal whose table entry has a `player` parameter takes `player: int` first; `phase_changed`, `day_started`, `overnight_started`, the Scene Flow load signals, `area_ready` and the three Settings & Input signals carry none.
- [ ] Every parameter type is `int`, `float`, `bool`, `StringName`, `String`, `Vector3` or `CatchResult`.

---

## Implementation Notes

*Derived from ADR-0003 Decision 1 and its Implementation Guidelines:*

- `class_name EventHub extends Node`. Copy the signal table from ADR-0003 Key Interfaces exactly, grouped by owner with the owner as a comment. The reason lists beside each signal become constants in story 004.
- Adding a signal, a parameter or a reason value is an edit to ADR-0003's table first. Do not add signals the table does not have.
- The comparison test should read the expected table from one constant in the test (names and parameter types), so a later ADR edit changes one place.
- Doc-comment each signal with its owner (the emitter) and any ordering obligation beside it (`fish_landed` before `catch_resolved`; `sobered` before `bonus_lapsed(&"sober")`; `overnight_started` before the transition's Cover).
- Tests free the hub they build.
- Depends on story 001: do not build on connection-order dispatch until items 1 and 2 have passed.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 004: closed-list reason asserts, the re-entrancy guard and the non-null `CatchResult` assert
- Story 006: `Main` building the hub at step 2
- Each emitting epic: calling its own `announce_*`

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/event_hub/event_hub.gd (regenerated from ADR-0003's table: 64 signals grouped by owner with doc comments, one `announce_*` wrapper each; 8 table signals added, none of the 56 existing ones changed)
- tests/unit/event_hub/event_hub_signals_test.gd (new, 6 tests; expected table in one constant)
- docs/architecture/adr-0003-event-hub-and-interface-contracts.md (table gains `focus_changed`, `stash_changed`, `message_posted`, owner decision; amendment line)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/event_hub/event_hub_signals_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 6/6 pass (full suite 85/85, `commands.test`); headless boot clean; loop capture 13/13 in `production/qa/evidence/sprint-001/eh-003/`

---

## Dependencies

- Depends on: `production/epics/event-hub/story-001-dispatch-verification-probes.md`, `production/epics/event-hub/story-002-catch-result-record.md`
- Unlocks: `production/epics/event-hub/story-004-debug-guards.md`, `production/epics/event-hub/story-005-hub-contract-scans.md`, `production/epics/event-hub/story-006-main-builds-event-hub.md`
