# Story 004: YAK LOCKED, junk and out-of-range classes

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 11, 12; Edge Cases)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0004 for the knobs)
**ADR Decision Summary**: Reel-in Needle asks Chill Meter & Smoking `yak_locked(player)` as a query to a module built earlier, once at the hook-set. `yak_speed_mult`, `junk_pulls` and `junk_speed_mult` are knobs from `data/tuning/reel_in_needle.json`.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None. The 1.25× YAK LOCKED factor is named by no ADR (TR-reel-in-needle-001 is partial); it is a knob here.

**Control Manifest Rules (this layer)**:
- Required: Knob values come from data.
- Forbidden: Never let YAK LOCKED or gear change zones or pulls (Pillar 1).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-11:** `yak_locked` true at the start of a Legendary fight with no gear gives starting speed 1.8125 with zones and pulls needed equal to a non-YAK Legendary's; `yak_locked` false at the start and true one step later gives 1.45.
- [ ] **AC-12:** a junk catch result with no gear needs 2 pulls at speed 0.44 with zones 0.26 and 0.07; the same with a trophy flag set by test data still needs 2.
- [ ] **AC-24:** a catch result with rarity 7 from test data fights with rarity 5's numbers and a debug build logs it; a Lost Legend fights with rarity 5's numbers and a landing emits `fish_landed` like any fish.

---

## Implementation Notes

- Junk takes Common's zones and `junk_speed_mult` × Common speed; junk and Lost Legend ignore the trophy flag (owner decision 2026-11-23).
- The out-of-range log is a debug-build warning only; release clamps silently.
- The `fish_landed` emit for a Lost Legend is asserted against a fake hub here; the real order is story 009.

---

## Out of Scope

- Story 009: the landing sequence itself
- Fish Database's Lost Legend rules

---

## Files

- src/reel_in_needle/fight_formulas.gd
- tests/unit/reel_in_needle/reel_in_needle_classes_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_classes_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-003-fight-numbers-formulas-1-2.md`
- Unlocks: `story-011-gear-and-bite-timing-integration.md`
