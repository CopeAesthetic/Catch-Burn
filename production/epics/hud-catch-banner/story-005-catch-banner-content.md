# Story 005: Catch banner content, stringer line and long names

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rule 11, Edge Cases)
**Requirement**: `TR-hud-catch-banner-001` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted), with ADR-0003
**ADR Decision Summary**: Every UI layer has one `UiFrame` root that `RetroFrame` keeps sized to the used rectangle and scaled by Settings & Input Formula 5 (a logical canvas of `used_rect / s`); one project `Theme`; the HUD is passive (no focus, no input). The banner is drawn inside that frame.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: 4.5 AccessKit and recursive disable, 4.6 dual focus, 4.7 `accessibility_live` retype and stretch defaults are post-cutoff; read the engine reference before layout code.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale, laid out inside the used rectangle.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-10:** a first 0.66 lb Yellow Perch landed with `entry_logged` and `catch_kept` at 1/5 shows one banner "Yellow Perch", COMMON with 1 pip and the stripe, "11 oz", NEW, a quip and "On the stringer 1/5" for 4.6 s; a Rare onto a full stringer bumping a Pumpkinseed reads "Let the Pumpkinseed go: kept your Rare"; `catch_let_go(stringer_full)` reads "Stringer full: let it go"; an old boot at 2/5 shows JUNK with the grey stripe, no pips, weight or tags, and "On the stringer 3/5".
- [ ] **AC-23:** a name wider than the strip at UI scale 150% shows the short name, then an ellipsis at the strip's end, never cutting the rarity word, pips or weight; NEW, PB and TROPHY raised together with a long name wrap to a second row inside the strip and none is dropped.

---

## Implementation Notes

- Fakes for Fish Database, Fishing Log and Inventory in `tests/integration/hud/`.

---

## Out of Scope

- Story 004: ordering and timeline
- Story 010: greyscale legibility screenshots

---

## Files

- src/hud/hud_banner.gd
- src/hud/hud_banner.tscn
- tests/integration/hud/hud_catch_banner_content_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hud/hud_catch_banner_content_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-004-banner-queue-and-timeline.md`
- Unlocks: None
