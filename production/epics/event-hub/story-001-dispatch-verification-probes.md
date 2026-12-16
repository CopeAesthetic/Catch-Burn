# Story 001: Dispatch verification probes (ADR-0003 items 1–5)

> **Epic**: Event Hub
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Decision 4 (synchronous dispatch in build order) and its Verification Required items 1–5.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The hub relies on Godot's own connection-order dispatch: listeners connect in `setup()` in build order, so every signal's listeners run in build order, synchronously, before `emit` returns. The first Event Hub story proves this on 4.7.2. If item 1 or 2 fails, ADR-0003 is revised to an ordered list inside the hub (Alternative 3) before any listener story.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used (`signal`, `Signal.connect`/`emit`, `Callable`) are unchanged since 4.0 (LOW), but dispatch order is NOT SOURCEABLE locally
**Engine Notes**: Items 1–5 are all NOT SOURCEABLE locally; this story is what sources them. gdUnit4's `monitor_signals`, `assert_signal` and `auto_free()` are also NOT SOURCEABLE: record into a shared `Array` and free nodes by hand until those helpers are checked. Lambdas capture locals by value, so recorders append to a reference type (`Array`), not to a local.

**Control Manifest Rules (this layer)**:
- Required: Listeners connect in `setup()` only, with default flags, as bound methods. Order and depth tests record into a shared `Array`.
- Forbidden: Never connect with `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT`; never connect or disconnect during dispatch.
- Guardrail: Event dispatch is synchronous, a few dozen events per second.

---

## Acceptance Criteria

*From ADR-0003 Verification Required items 1–5 and its Validation Criteria, scoped to this story:*

- [ ] **Items 1 and 2:** `emit` calls every connected bound method synchronously, before `emit` returns, and in the order the connections were made (tested with at least three listeners connected in a known order, and again in reverse order).
- [ ] **Item 3:** an `emit` from inside a listener runs its own listeners to completion before the outer dispatch continues (depth-first), shown by the recorded sequence.
- [ ] **Item 4:** the behaviour of a wrongly typed argument to a typed signal is recorded for 4.7.2, for both a direct `emit` and a typed `announce_*`-style wrapper; the test asserts whichever outcome 4.7.2 gives and documents it.
- [ ] **Item 5:** a listener whose argument count does not match its signal errors at `emit`, and dispatch still reaches the other listeners; whether `Callable.get_argument_count()` reports the bound method's count is recorded.

---

## Implementation Notes

*Derived from ADR-0003 Decision 4, Engine Compatibility and Risks:*

- Probe with a small test-only `Node` that declares a few typed signals, not the real `EventHub` (story 003). The real hub builds on whatever this story proves.
- Record the 4.7.2 result of each item in the test's doc comment and in the story's completion notes, so ADR-0003's "NOT SOURCEABLE" can be marked verified.
- **Stop condition:** if item 1 or 2 fails, do not continue to story 003. Raise it: ADR-0003 is revised to Alternative 3 (the hub keeps its own ordered listener lists behind the same `announce_*` wrappers) first.
- Item 5's result decides how story 005's arity check is written (via `get_argument_count()` if it is reliable, otherwise via `get_method_list()` on the listener's object).
- Free every node the test builds; gdUnit4 exits 101 on orphans.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 003: the real `EventHub` and its signal table
- Story 005: the arity check against every hub connection

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- tests/unit/event_hub/event_hub_dispatch_test.gd (new, 9 tests; probe node, errors recorded with a Godot `Logger`)
- docs/architecture/adr-0003-event-hub-and-interface-contracts.md (new Verification Result row)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/event_hub/event_hub_dispatch_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 9/9 pass (full suite 69/69, `commands.test`)

**Completion notes (Godot 4.7.2)**: items 1, 2, 3 and 5 verified as ADR-0003 states; `get_argument_count()` is reliable (EH-005 can use it). Item 4: signal types are not checked at `emit`; a String errors only at the typed listener, and a float is silently truncated for an `int` listener. The typed `announce_*` wrappers are the type boundary (a Variant String is a runtime error at the call, nothing emitted). The stop condition did not trigger: EH-003 may proceed. The parse-time case (a String literal passed to a typed wrapper) was seen in a scratch probe but is not asserted, because gdUnit4 reports the analyzer's parse errors as test errors.

---

## Dependencies

- Depends on: None (needs the test framework from `/test-setup`)
- Unlocks: `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`, `production/epics/event-hub/story-005-hub-contract-scans.md`
