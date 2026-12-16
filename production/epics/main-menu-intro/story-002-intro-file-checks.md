# Story 002: Intro file bake, structural check and missing-file fallbacks

> **Epic**: Main Menu & Intro
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rule 10, Formula 1, Edge Cases)
**Requirement**: `TR-main-menu-intro-002` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0004 for the intro data file)
**ADR Decision Summary**: The intro is Start's skippable cover; a bad or missing intro never blocks play. Content data is a validated external file (ADR-0004), checked in CI and again structurally at runtime.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0004)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-32:** the bake run sets each card's `words` to its English caption's whitespace-split count and a second run changes nothing; with a caption edited and no re-bake, CI's verify-only run refuses the file and writes nothing; a longer German caption still holds for the English `card_s`; a card with no `words`, or `words` of -1 or 2.5, fails the structural check at Start, no intro plays and an error is logged.
- [ ] **AC-24:** with the intro file missing, or holding 2 cards, New Sesh starts play with no intro, no skip prompt shows and an error is logged.
- [ ] **AC-35:** a card whose picture path points to no file shows its caption on Plate, logs an error, and the intro lasts the same as with the picture present.

---

## Implementation Notes

*Derived from GDD rule 10 and Edge Cases:*

- One check function shared by the bake tool, CI's verify-only run and the runtime structural check.
- Content-review items (card count and beats) are not tests (GDD AC note).
- Timing reuses story 001's functions.

---

## Out of Scope

- Story 001: the timing formulas
- Story 009: the Start flow that consumes the fallback
- Story 013: Plate's look

---

## Files

- src/main_menu_intro/intro_file_check.gd
- tools/ci/bake_intro_words.gd
- tests/unit/main_menu_intro/main_menu_intro_file_check_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_file_check_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/main-menu-intro/story-001-intro-card-timing.md`
- Unlocks: `production/epics/main-menu-intro/story-009-start-new-game.md`
