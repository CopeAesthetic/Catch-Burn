# Story 009: Overnight charge

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rule 14; Formula 4)
**Requirement**: `TR-hunger-munchies-drunk-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership (with ADR-0003 for `day_started`)
**ADR Decision Summary**: Hunger charges each player's meters once on `day_started`, the step after the new day and before the wake-up save; a load and a blackout's wake apply no charge. The same arithmetic is the guest catch-up at step 4 (story 011).
**ADR Version**: 2026-12-16 (ADR-0008); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The overnight charge is a `day_started` handler in step order.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-19:** on `day_started`, `hunger` 55 becomes 35, 25 becomes 12 and 8 stays 8; `munchies` 85 becomes 97 and 95 becomes 100; a Maxed player stays 100; `drunk` 60 becomes 0; the phase is unchanged in every case; a load applies no charge; the blackout's wake applies none.
- [ ] **AC-20:** `hunger` 100 with `day_started` five times gives 80, 60, 40, 20 and 12, still the Hunger phase; the Munchies phase at 0 reaches 100 after nine nights.

---

## Implementation Notes

- Formula 4 is a pure static function; the floor `overnight_hunger_floor` (12) means sleep never starts Munchies, and a value already below the floor stays.
- The overnight can take Munchies to Maxed raising no event (the HUD reads state).

---

## Out of Scope

- Story 010: the top-up and step order
- Story 011: the saved section

---

## Files

- src/hunger/hunger.gd
- src/hunger/overnight.gd
- tests/unit/hunger/hunger_overnight_charge_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hunger/hunger_overnight_charge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-002-drain-fill-flip-and-maxed.md`
- Unlocks: `story-010-morning-top-up-and-overnight-order.md`, `story-011-save-section-and-guest-catch-up.md`
