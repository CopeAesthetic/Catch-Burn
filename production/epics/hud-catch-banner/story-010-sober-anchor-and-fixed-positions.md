# Story 010: Sober anchor: identical UI under any world effect, fixed positions

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 2, 4, 6)
**Requirement**: `TR-hud-catch-banner-003` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted), with ADR-0001
**ADR Decision Summary**: UI draws at native resolution in root-viewport layers above the upscale, so it receives no fog, tint, dither, vibrance, blur or Brightness; positions are fixed per zone at every Chill level.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: As story 009.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale; no HUD pixel takes the world's effects.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-2:** UI-layer captures alone at Sober, Brightness 1.0, noon and at YAK LOCKED, Brightness 1.2, 20:00, with the world's effects on, and fake sources feeding identical values on a fixed fake clock on the same frame, are pixel-identical (difference 0). Screenshots retained.
- [ ] **AC-6:** the Chill Meter and the Hunger bar with the snack counter sit in the same place in the line states Idle, Waiting, Biting, Fighting and Tangled. Screenshots retained.
- [ ] **AC-25:** at 1280×720 and UI scale 100% in those five line states, no HUD pixel lies within 16 px of the window's centre and the prompt band (0.55 to 0.75) holds only Interaction's prompt. Screenshots retained. Waits on the UX spec; 16 px is a starting value.

---

## Implementation Notes

- Capture the UI layer alone with a mask; compare with a diff of 0.

---

## Out of Scope

- Story 009: the layout fixtures
- Story 011: screenshots of every zone in use

---

## Files

- src/hud/hud.tscn
- production/qa/evidence/hud-catch-banner-010-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: `production/qa/evidence/hud-catch-banner-010-evidence.md` — retained screenshots and diff results

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-009-layout-zones-and-ui-scale.md`, and `production/epics/retro-rendering/story-002-frame-chain-and-upscale.md`
- Unlocks: `story-011`
