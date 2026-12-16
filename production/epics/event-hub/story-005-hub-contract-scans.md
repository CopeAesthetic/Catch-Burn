# Story 005: Hub contract scans and listener arity check

> **Epic**: Event Hub
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Validation Criteria (scans) and Risks (a listener with the wrong argument count).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Emitters use `announce_*`, never `emit` on the hub; listeners connect with default flags in `setup()` only, as bound methods. A listener with the wrong argument count fails only at `emit` (verification item 5), so a test compares every hub connection's argument count with `get_signal_list()`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Whether `Callable.get_argument_count()` is reliable for bound methods is settled by story 001 (item 5); use what it found. Filter GDScript in ripgrep with `--glob "*.gd"`, never `rg --type gdscript` (a hard error).

**Control Manifest Rules (this layer)**:
- Required: Listeners connect in `setup()` only, with default flags, as bound methods of the module.
- Forbidden: Never call `emit` on the hub's signal directly. Never connect with `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT`; never connect lambdas; never use `is_connected` checks.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0003 Validation Criteria and Risks, scoped to this story:*

- [ ] A scan test fails if any `.gd` file under `src/` other than `src/event_hub/event_hub.gd` calls `emit(` on a hub signal, or connects a hub signal with `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT`.
- [ ] A test walks every connection on a built hub and fails if a listener's argument count differs from its signal's in `get_signal_list()`, or if a listener is not a bound method of an object (a lambda).
- [ ] Both tests pass on today's `src/` and fail on a planted bad fixture (one direct `emit(`, one wrong-arity listener), so the checks are known to work.

---

## Implementation Notes

*Derived from ADR-0003 Implementation Guidelines and Risks:*

- The scan runs from the test suite over source text; keep its patterns narrow enough to avoid false hits on non-hub signals (match `events.<signal>.emit(` and the hub's field names).
- The arity test runs on whatever modules exist. Today that is only stubs; story 006 and every later listener story keep it green. Plant the bad fixtures under `tests/fixtures/`, never under `src/`.
- ADR-0003 also lists the scan "no module's `setup` takes a module built after it". That needs the real build list, so it lives with the Session & Composition epic's full build-order story (`production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`).
- Watch each check fail on its planted fixture before trusting it.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Session & Composition story 009: the "setup takes only earlier modules" scan
- Story 004: runtime guards

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- tests/unit/event_hub/event_hub_contract_scan_test.gd
- tests/fixtures/event_hub/ (planted bad fixtures)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/event_hub/event_hub_contract_scan_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/event-hub/story-001-dispatch-verification-probes.md`, `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: None
