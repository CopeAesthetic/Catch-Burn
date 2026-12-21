# Story 015: Unc's screen

> **Epic**: Fishing Log & Unc
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Core
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 12; UI Requirements)
**Requirement**: `TR-fishing-log-unc-???` — no TR covers the screen; it is Vertical Slice and arrives with the Flip Phone.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing matches)*

**ADR Governing Implementation**: ADR-0011 (Accepted; HUD and UI screens)
**ADR Decision Summary**: ADR-0011 is not Accepted, so screen structure, UI layers and the focus pattern are undecided. ADR-0001 already puts UI in root-viewport CanvasLayers above the upscale.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (UI focus changed in 4.6; ADR-0011 pending)
**Engine Notes**: Re-read ADR-0011's Engine Compatibility once Accepted.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport CanvasLayers above the upscale.
- Forbidden: Never put game logic in the screen: it reads the log's query functions.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-24:** with 3 of 9 entries logged at Lil' Puffin' Pond and the Lost Legend unlogged, opening Unc's screen shows 3 rows with short names, counts and best weights, 6 rows with their rarity and "???", no Lost Legend row, and the title and totals as Formulas 1 and 2 say; once the area is complete the Lost Legend row appears with its rarity and "???". Screenshots are retained in `production/qa/evidence/`.

---

## Implementation Notes

- Rows list by area then pond for every reachable pond (the phone passes which); a logged Lost Legend always shows with its photo; locked ponds show as locked; the title, totals and the "Ask Unc" button sit above.
- Layout and art belong to the Flip Phone's UX spec: do not start before ADR-0011 is Accepted and that spec exists.

---

## Out of Scope

- Story 010: the Ask Unc line itself
- Flip Phone & FishMail: the phone shell

---

## Files

- src/fishing_log_unc/ui/unc_screen.gd
- production/qa/evidence/fishing-log-unc-screen-evidence.md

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

- Depends on: `production/epics/fishing-log-unc/story-005-area-log-completion-and-event-order.md`, `story-010-ask-unc.md`; ADR-0011 accepted
- Unlocks: None
