# Story 011: Box screens and the dock stand-in screen

> **Epic**: Deliveries & Drop Box
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Feature
> **Type**: UI
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (rules 2, 3, 8, 14, 15; UI Requirements)
**Requirement**: `TR-deliveries-drop-box-003` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011 (HUD and UI layer; Accepted 2026-12-16)
**ADR Decision Summary**: Not yet decided. The screens sit on the UI layer ADR-0011 sets; every price, charge, payment and refusal on them is Economy's, and the catalogue is Strains'. The stand is removed when the Flip Phone replaces it in the Vertical Slice.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: to be read from ADR-0011 when accepted
**Engine Notes**: None until ADR-0011 is accepted. UX specs for the box and the stand are also owed (GDD: "Waits on the UX specs").

**Control Manifest Rules (this layer)**:
- Required: screens read Economy's offers and Deliveries' `view(player)`; a Quick Sell of a selection takes one confirm.
- Forbidden: Never put a price, charge or eligibility check in screen code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-16:** on the stand's Jimmy tab with three catches selected, one confirm runs Economy's Quick Sell for each (Economy AC-7's totals) and exactly one confirm was needed.
- [ ] **AC-22:** retained screenshots in the MVP scenes show the drop list with a selection; the box with a waiting payout (each fish, its price, the total) and arrived items; "Stringer full"; the dock stand's Jimmy tab with quick prices; The Guy's tab with the catalogue, a pending line and "Not enough cash"; a refund.

---

## Implementation Notes

- One screen with two tabs for the stand (Jimmy, The Guy); the box has a drop list and a collect screen.
- The Economy epic's story 010 (sell-screen screenshots) reuses this screen; build both from one launched run.
- Screenshots come from a launched game, not a parse check, into `production/qa/evidence/`.

---

## Out of Scope

- The Flip Phone's replacement of the stand (Vertical Slice; no criterion until then)
- Story 008: the interactables that open the screens

---

## Files

- src/deliveries/ui/box_screen.gd
- src/deliveries/ui/stand_screen.gd
- tests/integration/deliveries/deliveries_stand_quick_sell_test.gd
- production/qa/evidence/deliveries-screens-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots of each screen state in `production/qa/evidence/deliveries-screens-evidence.md`
- Integration (AC-16): `tests/integration/deliveries/deliveries_stand_quick_sell_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-008-interactables.md`, `production/epics/deliveries-drop-box/story-006-collect-all.md`; Economy `story-005-quick-sell.md`, `story-006-appraise-and-spoiled-display.md`
- Unlocks: Economy `story-010-stand-in-sell-screen.md`
