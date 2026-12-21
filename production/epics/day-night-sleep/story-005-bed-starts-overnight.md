# Story 005: Bed use starts the overnight (solo)

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 5, Formula 4)
**Requirement**: `TR-day-night-sleep-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0007 for the bed as an interactable owner)
**ADR Decision Summary**: The bed is an `Interactable` in the area whose answers (`query(player)`, `use(player)`) come from its owner, Day, Night & Sleep. Because this module is built before Interaction, Interaction registers this module's bed handlers itself in its own `setup` from the reference it is given. A bed use requests the overnight; `overnight_started(&"bed")` is announced before the transition's Cover.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Direct calls go only to modules built earlier; an earlier module that must ask a later one uses a registration.
- Forbidden: Never call a module built later.
- Guardrail: ≤ 0.05 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-8:** in solo at 07:00, a bed use starts the overnight in the same frame (`overnight_starts` per Formula 4: 1 == 1).
- [ ] In the Cutscene / Loading context the bed cannot be used: its `query(player)` reports it unusable and `use(player)` does nothing.
- [ ] A bed use on the same frame as midnight gives one overnight, recorded with reason `&"midnight"`.

---

## Implementation Notes

*Derived from GDD rule 5 and Formula 4:*

- Expose `bed_query(player)` and `bed_use(player)` for Interaction to register (ADR-0007 point 5). The bed is never dimmed for a waiting co-op player; "Waiting for [names]" is a HUD line, not prompt text (Interaction rule 9).
- Starting the overnight hands over to story 007's handover; until that lands, assert the request reached a fake transition registration.
- Co-op (lie down and wait) is story 010.

---

## Out of Scope

- Story 007: the handover itself
- Story 010: the co-op bed
- Interaction epic: the prompt

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_bed_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_bed_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-001-clock-advance.md`
- Unlocks: `production/epics/day-night-sleep/story-007-overnight-handover.md`, `story-010-coop-bed.md`
