# Story 010: Stand-in sell screen evidence

> **Epic**: Economy
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Feature
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/economy.md` (rules 7, 9, 10; UI Requirements)
**Requirement**: `TR-deliveries-drop-box-003` (provisional ID; Economy has no entry for the screen, which Deliveries & Drop Box draws)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011 (HUD and UI layer; Accepted 2026-12-16)
**ADR Decision Summary**: Not yet decided. The stand-in screen is drawn by Deliveries & Drop Box on the UI layer ADR-0011 sets; Economy supplies the offers (story 006) and refusals (stories 005, 006).
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: to be read from ADR-0011 when accepted
**Engine Notes**: None until ADR-0011 is accepted.

**Control Manifest Rules (this layer)**:
- Required: the screen shows only what Economy's offers return.
- Forbidden: Never put a price or a charge in the screen's code.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/economy.md`, scoped to this story:*

- [ ] **AC-21:** on the MVP stand-in sell screen, retained screenshots show a stringer with a quick price on every catch, an appraised fish with both prices, a spoiled fish with only its quick price, and the "Not enough cash" refusal.

---

## Implementation Notes

- Waits on the stand-in screen (Deliveries & Drop Box story 011) and its UX spec; capture after both exist.
- Screenshots run from a launched game, not a parse check, into `production/qa/evidence/`.

---

## Out of Scope

- Deliveries & Drop Box story 011: building the screen
- Stories 005, 006: the offers and refusals

---

## Files

- production/qa/evidence/economy-sell-screen-evidence.md
- production/qa/evidence/economy-sell-screen-*.png

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots of each screen state in `production/qa/evidence/economy-sell-screen-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/economy/story-005-quick-sell.md`, `production/epics/economy/story-006-appraise-and-spoiled-display.md`; Deliveries & Drop Box `story-011-box-and-stand-screens.md`
- Unlocks: Nothing
