# Epic: Pond & Area Travel

> **Layer**: Feature
> **GDD**: design/gdd/pond-area-travel.md
> **Architecture Module**: Pond & Area Travel
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 6 stories (see the table below)

This epic was written after the code. Pond & Area Travel was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | Travel data, ownership and the save section | Logic | Built, awaiting /story-done | tests/unit/travel/travel_for_sale_test.gd |
| 002 | Picture and ticket prices (Formulas 1-2) and buying | Logic | Built, awaiting /story-done | tests/unit/travel/travel_for_sale_test.gd; Economy price tests |
| 003 | Go, Head home and Fly through Scene Flow's level swap | Integration | Built, awaiting /story-done | tests/integration/travel/travel_capture.gd (23 checks) |
| 004 | The overnight on a pond level and Repack to the saved area | Integration | Built, awaiting /story-done | tests/integration/travel/travel_capture.gd; fullgame capture |
| 005 | Pond levels generated from travel.json (32 ponds, 8 palettes) | Integration | Built, awaiting /story-done | tests/integration/travel/travel_capture.gd; tools/content/build_travel.py |
| 006 | The Map and Joe's page (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/travel-2026-12-20/ |

## Overview

Owned ponds and areas, the current area and pond, buying pond pictures and area tickets (Formulas 1-2), Go / Head home / Fly, the overnight on a pond level, and Repack to the saved area. Built in build-plan B3 (`src/pond_area_travel/pond_area_travel.gd`, `src/areas/pond_level/pond_level.gd`).

## Governing ADRs

ADR-0007 (level swap; amendment owed), ADR-0003 (pond_changed, pond_bought, area_bought; table edit owed), ADR-0008

## GDD Acceptance Criteria in scope

24 criteria: AC-22, AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-9, AC-10, AC-11, AC-12, AC-13, AC-14, AC-15, AC-16, AC-17, AC-18, AC-19, AC-20, AC-21, AC-23, AC-24. Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

No Held trip state (a trip with a line out is refused); no pond pictures (text Map); flight cutscene is the plain cover; AC Playtest item needs a human playtest.

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/pond-area-travel.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
