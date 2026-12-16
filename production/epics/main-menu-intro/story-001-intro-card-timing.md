# Story 001: Intro card timing and file bounds

> **Epic**: Main Menu & Intro
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 10-11, Formulas 1-2)
**Requirement**: `TR-main-menu-intro-002` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0004 for the intro data file)
**ADR Decision Summary**: The intro is Start's skippable cover: it plays inside the Start transition and ends on its last card's last frame, where Scene Flow's fade starts. Timing is pure logic from stored card data; gameplay values come from external config (ADR-0004).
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

- [ ] **AC-10:** seven cards with stored `words` 12, 14, 10, 15, 12, 14, 13 at the defaults: each card holds its `card_s` (±1 frame), each cut is 0.25 s, the intro lasts 43.5 s (±0.05) and ends on the last card's last frame, where Scene Flow's fade starts.
- [ ] **AC-12:** at the defaults 0 words give 3.0 s and 18 words 7.8 s; a 19-word caption fails CI's content check and, loaded at runtime anyway, shows 8.0 s, logs an error and the intro still plays; `words_max` is 12 for (3.0, 0.25, 6.0) and 14 for (0.5, 0.4, 6.1); a stored `words` that differs from the English count fails CI and is the one used at runtime.
- [ ] **AC-13:** an intro file of 2 or 11 cards is refused by CI's content check and skipped at Start with an error logged; an intro of 50 s warns and does not refuse.

---

## Implementation Notes

*Derived from GDD Formulas 1-2:*

- Pure functions over the card list (`card_s`, `words_max`, total length); no scene dependency.
- Values (`card_base_s`, `read_s_per_word`, `card_max_s`, cut length) come from data, not literals.
- Drive timing from a stepped clock in tests, not wall time.

---

## Out of Scope

- Story 002: the bake tool and the missing-file cases
- Story 003: the skip hold
- Story 009: playing the intro inside Start

---

## Files

- src/main_menu_intro/intro_timing.gd
- tests/unit/main_menu_intro/main_menu_intro_timing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_timing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/main-menu-intro/story-002-intro-file-checks.md`, `story-003-intro-skip-hold.md`, `story-009-start-new-game.md`
