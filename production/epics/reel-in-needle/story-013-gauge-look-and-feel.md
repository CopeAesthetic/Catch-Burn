# Story 013: Gauge look and feel

> **Epic**: Reel-in Needle
> **Status**: Blocked — BLOCKED: ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided (the gauge is a HUD screen); the stop sound also waits on ADR-0014 (Proposed)
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (Visual/Audio Requirements; Game Feel; UI Requirements)
**Requirement**: `TR-reel-in-needle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Proposed; not yet a file), with ADR-0014: Audio Buses and Cue Routing (Proposed; not yet a file) and ADR-0003 for the events
**ADR Decision Summary**: Not yet decided. The HUD draws the gauge from `fish_hooked` and the fight's published state, and closes it on `catch_finished(player, outcome)`; this system supplies `needle_stopped` and `fish_escaped`. Add the ADR's summary here once accepted.
**ADR Version**: unversioned (ADR-0011 and ADR-0014 have no file yet)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version
**Engine Notes**: Verify against the ADRs once written.

**Control Manifest Rules (this layer)**:
- Required: The HUD closes the needle gauge on `catch_finished` for every outcome, not on `catch_cancelled`.
- Forbidden: none specific to this story.
- Guardrail: the needle drawn stopped within 3 frames (50 ms) of the `fish` press.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-25:** retained screenshots of fights at Common and Legendary, at Sober and under YAK LOCKED, show the gauge with green and blue zones, the needle, the pulls bar and, after a scoring stop, the needle drawn inside the zone it scored. *Waits on HUD & Catch Banner.*
- [ ] **AC-26:** on the Godot prototype at 60 fps a retained frame capture shows the needle drawn stopped no more than 3 frames (50 ms) after the `fish` press, and the stop's sound starts in the same frame as the drawn stop.

---

## Implementation Notes

- Evidence goes in `production/qa/evidence/reel-in-needle-evidence.md` with the screenshots and the frame capture; lead sign-off needed (Visual/Feel).
- Rework the Files list once ADR-0011 fixes where HUD scenes live.

---

## Out of Scope

- The fight logic (stories 001–012)
- The sound's content (Audio epic)

---

## Files

- src/hud/needle_gauge.gd *(provisional, depends on ADR-0011)*
- production/qa/evidence/reel-in-needle-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: retained screenshots and a frame capture plus sign-off in `production/qa/evidence/reel-in-needle-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-007-scoring-a-stop.md`, `story-010-escape-and-cancel.md`; the HUD & Catch Banner and Audio epics
- Unlocks: None
