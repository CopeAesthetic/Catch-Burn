# Story 007: Scoring a stop

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rule 5; Formula 4)
**Requirement**: `TR-reel-in-needle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Presentation events use the ADR-0003 names: `needle_stopped` (not the GDD's `needle_stop`). Events are typed signals on the Event Hub with a payload per signal; a module emits through the hub wrapper, never a free-form signal.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Use `needle_stopped`, not `needle_stop`.
- Forbidden: Never use the GDD names `needle_stop`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-5:** with zones placed by the test (blue 0.20–0.25, green 0.50–0.70) and pulls 1, spare 0, a blue stop gives pulls 4, green 2 and 0.40 a `miss` and 0; with spare 1 a miss is `held` with pulls unchanged and spare 0; the needle exactly at 0.70 is green; each stop emits one `needle_stopped` with the result and the new pulls.
- [ ] **AC-16:** a needle at 0.500 moving right at 1.45 sweeps/s with blue at 0.52–0.56 scores `blue` on the next step and is drawn at 0.5242; blue at 0.525–0.565 with no green touched and spare 0 is `miss`; a needle at 0.99 moving right at 1.2 sweeps/s (bounces, ends 0.99 moving left) with a zone at 0.995–1.0 scores the zone and is drawn at 0.995; with blue at 0.510–0.520 the result is `blue`, the needle is drawn at 0.5200 and set to 0.5200 moving right, and after the pause and one step it is at 0.5454 (not 0.5496) at speed 1.5225.
- [ ] **AC-27:** green 0.50–0.60, blue 0.61–0.64 and a needle at 0.5900 moving right at 1.7 sweeps/s: `S` (0.5900–0.6183) touches both and the result is `blue` (+3, not +1), drawn at 0.6183; a needle at 0.99 moving right at 1.2 sweeps/s with green 0.97–0.99 and blue 0.995–1.0 touches both and scores `blue`.

---

## Implementation Notes

- Formula 4 sweeps the segment `S` the needle covered in the step of the press (including a bounce), not the end point; blue wins over green when both are touched.
- The drawn position is clamped to the scoring zone's edge, and the needle position is reset there, so the next sweep starts from the drawn spot (AC-16's 0.5454 vs 0.5496 check).
- Speed-up and re-zone on the pause's end are story 008; assert only the position and speed after one step here.

---

## Out of Scope

- Story 008: speed-up and new zones
- Story 009 and 010: landing and escape that a stop can cause

---

## Files

- src/reel_in_needle/stop_scoring.gd
- src/reel_in_needle/fight.gd
- tests/unit/reel_in_needle/reel_in_needle_scoring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_scoring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-005-stop-presses-and-pause.md`, `story-006-zone-placement-and-player-seeds.md`
- Unlocks: `story-008-speed-up-and-re-zone.md`, `story-009-landing-the-fish.md`, `story-010-escape-and-cancel.md`
