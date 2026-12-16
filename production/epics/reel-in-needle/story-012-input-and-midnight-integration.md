# Story 012: Input and midnight integration

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 1, 10; Dependencies)
**Requirement**: `TR-reel-in-needle-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0005 for Hold mode and contexts)
**ADR Decision Summary**: Day, Night & Sleep cancels a catch in progress when its 20 s midnight grace runs out by raising `catch_cancelled`; it asks each registered `catch_in_progress` reporter. Settings & Input delivers `fish` only in the Gameplay context; Hold mode's assist presses belong to the tangle. The phone context stops input, not game time.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Bite Timing and Casting register `catch_in_progress` reporters with Day, Night & Sleep.
- Forbidden: Never leave a catch alive into overnight steps 1–4.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-20:** with Hold mode on and `fish` held down from the hook-set press onwards, no stop is scored however long it is held; released and pressed again, exactly one stop is scored; with the phone open during a fight no stop is scored, the needle keeps moving and no outcome is emitted, and after the phone closes a `fish` press scores a stop.
- [ ] **AC-21:** with the real clock, a fight under way at 24:00 and `midnight_grace_s` 20, a landing at 15 s emits `fish_landed` and the drift-off follows; with no deciding stop by 20 s `catch_cancelled` arrives, nothing is emitted, and no fish reaches the stringer or the log.

---

## Implementation Notes

- AC-20 uses the real Settings & Input action routing with a fake hub; AC-21 uses the real Day, Night & Sleep clock (story 006 of that epic is the grace).
- Note the needle keeps running with the phone open (game time runs there).

---

## Out of Scope

- Settings & Input's Hold mode itself and Day, Night & Sleep's grace logic

---

## Files

- tests/integration/reel_in_needle/reel_in_needle_input_test.gd
- tests/integration/reel_in_needle/reel_in_needle_midnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/reel_in_needle/reel_in_needle_input_test.gd` and `reel_in_needle_midnight_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-005-stop-presses-and-pause.md`, `story-010-escape-and-cancel.md`, `production/epics/day-night-sleep/story-006-midnight-grace.md`
- Unlocks: None
