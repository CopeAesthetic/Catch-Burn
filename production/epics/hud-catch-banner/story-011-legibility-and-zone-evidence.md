# Story 011: Greyscale legibility and every zone in use (evidence)

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 16, 17, UI Requirements)
**Requirement**: `TR-hud-catch-banner-001` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted)
**ADR Decision Summary**: One project `Theme` and the `UiFrame` scale give every state its word, icon, pips, hatching or width; Subtitle size Large is honoured by the banner's quip.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: As story 009.

**Control Manifest Rules (this layer)**:
- Required: One project `Theme`; text sizes follow Settings & Input.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-15:** retained screenshots of the Chill Meter in each state and YAK LOCKED, the Hunger bar in Hunger, Munchies and Maxed, a banner of each rarity, junk, and the gauge with both zones, converted to greyscale, still name every state by its word, icon, pips, hatching or width; Subtitle size Large draws the banner quip at the Large size.
- [ ] **AC-21:** retained screenshots show every zone in use: the two meters; cash and stringer; a warning with a bed line; FISH ON with the hook-set bar; the gauge with a stop result; the cast-power bar; TANGLED! with its bar; a message; a catch banner with NEW and TROPHY tags and one with a PB tag; an unlock banner; the prompt band clear with Interaction's prompt in it. Waits on the UX spec.

---

## Implementation Notes

- Screenshot scripts under `tools/qa/`; greyscale conversion done in the script and retained next to each capture.

---

## Out of Scope

- Rule 18 (screen-reader announcements): no criterion until AccessKit live regions are verified on 4.7; listed as out of scope

---

## Files

- tools/qa/hud_screenshot_run.gd
- production/qa/evidence/hud-catch-banner-011-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: `production/qa/evidence/hud-catch-banner-011-evidence.md` — every screenshot listed above

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-005-catch-banner-content.md`, `story-008-line-state-cues-and-context.md`, `story-010-sober-anchor-and-fixed-positions.md`
- Unlocks: None
