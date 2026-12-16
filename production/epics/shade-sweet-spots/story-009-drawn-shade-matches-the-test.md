# Story 009: Drawn shade matches the test (screenshots)

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rules 2, 3, 5; AC-12, AC-13)
**Requirement**: `TR-shade-sweet-spots-???` (the epic's provisional ID is `-003`; no registry entry matches yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Shade is drawn in the water shader, exactly where Shade Sweet Spots' test says, on the water plane only, flat with hard edges (Retro Rendering rule 5, Shade rule 3, AC-13). ADR-0001 acceptance condition 3 re-measures the 30 AC-12 captures with the water-shader shade, and C >= 3.0 must hold in every capture.
**ADR Version**: 2026-11-30

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (rendering; see ADR-0001)
**Engine Notes**: Sampling "on screen" means reading the rendered world texture at the projected point; record how.

**Control Manifest Rules (this layer)**:
- Required: Drawn shade equals tested shade; water and shade are never snapped.
- Forbidden: Never fade the night cut.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md`, scoped to this story:*

- [ ] **AC-13:** on the MVP pond at 13:30, a point the test reports in shade and one it reports not in shade sample as Shade Water and Lit Water; a water point within 0.5 m of a wedge outline under the wedge draws as Shade Water and tests true, and a land point within 0.5 m of it under the wedge shows no Shade Water and tests false.
- [ ] **AC-12:** retained screenshots from the kayak at 07:00, 13:30, 19:30, 20:59 and 21:30 show the wedges pointing away from the visible sun, longer toward 19:30 and 20:59, with straight unbroken edges, and at 21:30 the water flat.

---

## Implementation Notes

- Evidence: retained screenshots and the sample log in `production/qa/evidence/shade-sweet-spots-evidence.md`, with lead sign-off (Visual/Feel).
- The one-frame cut itself is tested by story 003 (AC-6).
- Repeat the ADR-0001 condition 3 captures (C >= 3.0) with the real wedges.

---

## Out of Scope

- Art of the trees and the sky

---

## Files

- tests/integration/shade/shade_drawn_matches_test_test.gd
- production/qa/evidence/shade-sweet-spots-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: retained screenshots + lead sign-off in `production/qa/evidence/shade-sweet-spots-evidence.md`; AC-13: `tests/integration/shade/shade_drawn_matches_test_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-008-wedge-quad-handoff.md`, `production/epics/player-controller/story-006-camera-interpolation-and-fov.md`
- Unlocks: None
