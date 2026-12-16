# Story 004: Debug guards: closed-list reasons, re-entrancy, non-null CatchResult

> **Epic**: Event Hub
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Decisions 1, 3 and 4 and its Risks (the re-entrancy guard).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Reasons and outcomes are `StringName` from a closed list per signal; a debug build asserts an emitter never sends a value outside it (a `String` passed where a `StringName` is declared converts silently, so the analyzer cannot catch it). The wrappers assert a `CatchResult` argument is not `null`. Each `announce_*` asserts, in debug builds, that it is not already dispatching that signal, so a listener can never cause the signal it is handling to be emitted again. The hub's only state is that debug-only re-entrancy set.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `assert` is stripped from release builds, which is intended. A failed `assert` in a gdUnit4 run halts the test in the debugger; test the guard's predicate (a pure function) rather than tripping a real `assert`, or use the framework's assert-failure helper once it is checked.

**Control Manifest Rules (this layer)**:
- Required: Reasons and outcomes are `StringName` from the closed list beside the signal; compared against `Array[StringName]` lists.
- Forbidden: Never cause the signal being handled to be emitted again; never modify a `CatchResult` in a listener.
- Guardrail: the guards run only in debug builds; release dispatch stays a plain `emit`.

---

## Acceptance Criteria

*From ADR-0003 Decisions 1, 3, 4 and Risks, scoped to this story:*

- [ ] Each signal with a reason or outcome parameter has a closed `Array[StringName]` list matching ADR-0003's table (for example `catch_finished`: `&"landed"`, `&"lost"`, `&"hook_missed"`, `&"line_lost"`), and its wrapper asserts the value is in it in debug builds.
- [ ] Every wrapper that takes a `CatchResult` asserts it is not `null`.
- [ ] Each `announce_*` asserts, in debug builds, that the same signal is not already being dispatched; a nested emit of a different signal from inside a listener is allowed (depth-first, story 001 item 3).
- [ ] In a release build the wrappers do no checking and keep no state.

---

## Implementation Notes

*Derived from ADR-0003 Decisions 1, 3 and 4 and its Risks:*

- Keep each closed list as a `const` beside its signal, written with `&"..."` literals. Signals whose list is "Casting's closed list" (`cast_refused`, `line_lost` beyond `&"left_kayak"`) take their values from the Casting & Tangle GDD; if that list is not settled when this story starts, the guard admits the values the GDD names and the Casting epic extends the const.
- The re-entrancy set is the hub's only state: a set of signal names currently dispatching, added before `emit` and removed after, in debug builds only (`OS.is_debug_build()`).
- Write each guard's check as a small pure function so the test can call it without tripping `assert`.
- Tests free the hub they build.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 003: the signals and plain wrappers
- Story 005: scans for direct `emit(` calls and forbidden connect flags

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/event_hub/event_hub.gd
- tests/unit/event_hub/event_hub_guards_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/event_hub/event_hub_guards_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: None
