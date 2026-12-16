# Story 014: Bar and feel presentation

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Blocked — BLOCKED: ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided (the bar is a HUD element); the crunch cue also waits on ADR-0014 (Proposed)
> **Layer**: Feature
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (UI Requirements; Game Feel)
**Requirement**: `TR-hunger-munchies-drunk-???` (no registry entry covers the bar's presentation; the registry has 001–004 only)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Proposed; not yet a file), with ADR-0014: Audio Buses and Cue Routing (Proposed; not yet a file)
**ADR Decision Summary**: Not yet decided. Hunger publishes `phase`, `hunger`, `munchies`, `maxed` and `drunk` as reads and `munchies_started`, `munchies_maxed`, `munchies_cleared`, `ate`, `eat_refused`, `drank`, `blacked_out` as events; the HUD draws and Audio plays. Add the ADRs' summaries here once accepted.
**ADR Version**: unversioned (ADR-0011 and ADR-0014 have no file yet)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version
**Engine Notes**: Verify against the ADRs once written.

**Control Manifest Rules (this layer)**:
- Required: Bar state is legible with no colour (the word is on the bar).
- Forbidden: none specific to this story.
- Guardrail: the bar changes and the crunch cue plays in the same frame, at most 16.7 ms apart.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-30:** retained screenshots in `production/qa/evidence/` show the bar in the Hunger phase (tan, fork icon, HUNGER), the Munchies phase (orange, MUNCHIES), Maxed (red, lock icon, hatched fill, MAXED), the snack counter with the `eat` glyph, and the "Munchies maxed. Eat first." line, and in each the word on the bar is legible with no colour.
- [ ] **AC-31:** at 60 fps, `eat` with food in the Cooler shows the bar's change and the crunch cue in the same frame in the frame log, at most 16.7 ms later; from the tenth beer to live Gameplay input is at most 4 s in the log.

---

## Implementation Notes

- Evidence in `production/qa/evidence/hunger-munchies-drunk-evidence.md` with the screenshots and frame log; Visual/Feel sign-off from the lead.
- The blackout clause needs the fridge (Home & Dock Menus) or a debug trigger.

---

## Out of Scope

- The meter logic (stories 001–013)
- The cue's content (Audio epic)

---

## Files

- src/hud/munchies_bar.gd *(provisional, depends on ADR-0011)*
- production/qa/evidence/hunger-munchies-drunk-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots, frame log and sign-off in `production/qa/evidence/hunger-munchies-drunk-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-006-what-one-eat-does.md`, `story-007-beer-and-the-blackout-rules.md`; the HUD & Catch Banner and Audio epics
- Unlocks: None
