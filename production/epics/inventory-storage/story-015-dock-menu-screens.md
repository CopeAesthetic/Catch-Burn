# Story 015: Smoke & Tackle and Stash screens

> **Epic**: Inventory & Storage
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Core
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 6, 8, 14; UI Requirements)
**Requirement**: `TR-inventory-storage-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011 (Accepted; HUD and UI screens), with ADR-0005 for the Dock Menu context
**ADR Decision Summary**: ADR-0011 is not Accepted, so the screen structure, UI layers and menu focus pattern are undecided. ADR-0005 already fixes the Dock Menu context (`ui_*` and `menu` live, `phone` not live) and ADR-0001 puts UI in root-viewport CanvasLayers above the upscale.
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (input and UI focus changed in 4.6; ADR-0011 pending)
**Engine Notes**: Re-read ADR-0011's Engine Compatibility once Accepted; use `grab_focus()` for keyboard and gamepad focus under 4.6 dual focus.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport CanvasLayers above the upscale; the Dock Menu context carries the screens.
- Forbidden: Never put game logic in the screen: it reads the model of stories 006, 008, 010 and 013.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-25:** at the MVP dock, with Smoke & Tackle and Stash each opened with the starting kit and one delivered strain, a screenshot of each is retained in `production/qa/evidence/`, showing the five Tackle Box slots, the Cooler's slots with capacity, and home contents.

---

## Implementation Notes

- Smoke & Tackle edits the Tackle Box; Stash moves amounts between home and Cooler in `gram_step_mg` steps plus "All", food by count, and shows "No room in the Cooler" when 0 moves.
- Finalise this note from ADR-0011's Implementation Guidelines once it is Accepted; do not start before then.

---

## Out of Scope

- Story 013: the menu state model and the context change
- Home & Dock Menus (Vertical Slice): its own screens replace these

---

## Files

- src/inventory_storage/ui/stash_screen.gd
- src/inventory_storage/ui/smoke_and_tackle_screen.gd
- production/qa/evidence/inventory-storage-dock-menus-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-013-dock-menu-state-and-clock.md`; ADR-0011 accepted
- Unlocks: None
