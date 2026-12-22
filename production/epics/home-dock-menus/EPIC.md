# Epic: Home & Dock Menus

> **Layer**: Presentation
> **GDD**: design/gdd/home-dock-menus.md
> **Architecture Module**: Home & Dock Menus
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 6 stories (see the table below)

This epic was written after the code. Home & Dock Menus was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | PackPlan (Formula 1): the usual and the fallback | Logic | Built, awaiting /story-done | tests/unit/home_dock_menus/pack_plan_test.gd |
| 002 | Smoke & Tackle: equip at once, best Cooler used | Integration | Built, awaiting /story-done | tests/integration/home_menus/home_menus_capture.gd (31 checks) |
| 003 | Stash moves and Pack (Inventory Formula 4) | Integration | Built, awaiting /story-done | home_menus capture; tests/unit/inventory/inventory_move_test.gd |
| 004 | Fridge: eat and beer; blackout | Integration | Built, awaiting /story-done | home_menus capture |
| 005 | Dresser, Map and the Drop Box screen | Integration | Built, awaiting /story-done | home_menus capture; deliveries capture |
| 006 | Home screens (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/home-menus-2026-12-20/ |

## Overview

Smoke & Tackle at the Tackle Box, Stash and Pack (Formula 1's PackPlan) at the Cooler, the fridge, the dresser (with the Wardrobe), the Map and the Drop Box screen. Built in build-plan A5 (`src/home_dock_menus/`).

## Governing ADRs

ADR-0011, ADR-0005 (Dock Menu context)

## GDD Acceptance Criteria in scope

29 criteria: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-9, AC-10, AC-11, AC-12, AC-13, AC-14, AC-15, AC-16, AC-17, AC-18, AC-19, AC-20, AC-21, AC-22, AC-23, AC-24, AC-25, AC-26, AC-27, AC-28, AC-29. Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

MenuScreen, not ADR-0011 ScreenBase/Theme; Stash is one list instead of two panes; no per-food bar preview widget.

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/home-dock-menus.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
