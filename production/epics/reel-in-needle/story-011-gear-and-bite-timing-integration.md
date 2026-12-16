# Story 011: Gear and Bite Timing integration

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 2, 8, 11; Dependencies)
**Requirement**: `TR-reel-in-needle-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0004 for Gear's resolve)
**ADR Decision Summary**: Bite Timing reports a spent flag once, by the direct call `yak_bonus_spent(player)` to Chill, after `fish_landed`; a lost fish reports nothing. Gear's stats come through `resolve` on the shipped `gear.json`.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Bite Timing → Chill by call `yak_bonus_spent(player)`; Reel-in Needle → Bite Timing by call `catch_resolved`.
- Forbidden: Never let gear open a rarity (Pillar 1).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-18:** with the real Gear and shipped data, a Legendary fight with the Baitcaster equipped starts at speed 1.595 (+10%); with the Graphite Pro Rod a Common's green is 0.312; with Grandpa's Cane Pole and no line the Common values are AC-14's.
- [ ] **AC-19:** with the real Bite Timing, this system and a fake Fish Database whose result spent the YAK LOCK bonus, a hook set in the FISH ON step then a landing scores no stop on the hook-set press, Bite Timing emits `catch_finished(landed)`, `catch_in_progress` is false, and Chill receives `yak_bonus_spent` once, after `fish_landed`; the same fish lost sends Chill nothing.

---

## Implementation Notes

- Test with the real Gear and Bite Timing where they exist; use fakes for whichever is not built and leave a TODO linking this story so `/story-done` can confirm the real run.
- AC-19 also checks Bite Timing consumed the hook-set press (rule 1).

---

## Out of Scope

- Gear's data and Bite Timing's state machine
- Story 012: Settings & Input and Day, Night & Sleep

---

## Files

- tests/integration/reel_in_needle/reel_in_needle_gear_test.gd
- tests/integration/reel_in_needle/reel_in_needle_bite_timing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/reel_in_needle/reel_in_needle_gear_test.gd` and `reel_in_needle_bite_timing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-004-yak-junk-and-edge-classes.md`, `story-009-landing-the-fish.md`; the Gear & Item Database and Bite Timing epics' stories
- Unlocks: None
