# Story 003: Refusals and the hit gap

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 2; Formula 5)
**Requirement**: `TR-chill-meter-smoking-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `smoke_refused(player, reason)` is a hub event raised by Chill; `can_smoke(player)` is a side-effect-free direct query to Hunger, built earlier. No refusal takes weed or moves the meter.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Chill asks Hunger `can_smoke` by direct call.
- Forbidden: Never raise a signal from a read or query.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-2:** with the fixture, a `smoke` press in Boarding, Disembarking or Capsized raises nothing; YAK LOCKED raises `smoke_refused(yak_locked)`; `can_smoke` false raises `smoke_refused(munchies)`; an empty smoking slot with the Gas Mask equipped raises `smoke_refused(no_item)`; a Cooler with no strain raises `smoke_refused(no_weed)`; in each, no weed is taken and the meter is unchanged. On foot and In Bed, the hit happens as in AC-1 with no hold taken.
- [ ] **AC-32:** in the Kayak state, `smoke` at 0.0 s and again at 0.3 s is one hit (Cooler 6,900 mg, meter 13.0) and the second press raises nothing and uses nothing; at 0.7 s a second hit happens (meter 26.0, Cooler 6,800 mg) and the `smoking` hold is released at 1.9 s, not 1.2 s; the Puff-Go with Trout Runtz concentrate and two presses 0.3 s apart is one hit; a config with `hit_gap_s` 0.1 or 2.1 is refused, naming the value.

---

## Implementation Notes

- Check order is the GDD's rule 2 list; the first failing check wins, so a Capsized press stays silent even when YAK LOCKED.
- The gap is a game-time timer started by a hit, not by a refusal.

---

## Out of Scope

- Story 002: the hit itself
- Story 005: the hold's length rules beyond AC-32's release time

---

## Files

- src/chill_meter/chill_meter.gd
- tests/unit/chill_meter/chill_meter_refusals_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_refusals_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-002-a-hit-gain-weed-and-strain.md`
- Unlocks: `story-005-the-hit-hold.md`
