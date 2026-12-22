# Epic: Lost Legends

> **Layer**: Feature
> **GDD**: design/gdd/lost-legends.md
> **Architecture Module**: Lost Legends
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 6 stories (see the table below)

This epic was written after the code. Lost Legends was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | Key pond and raise rule (Formulas 1-2) | Logic | Built, awaiting /story-done | tests/unit/travel/lost_legends_route_test.gd |
| 002 | Due, spent on landing, and lapses | Logic | Built, awaiting /story-done | tests/unit/travel/lost_legends_route_test.gd; lost_legends capture |
| 003 | Bite Timing reads due(): the Legend bite | Integration | Built, awaiting /story-done | tests/integration/lost_legends/lost_legends_capture.gd (16 checks) |
| 004 | Riddles data and the load check | Logic | Built, awaiting /story-done | tools/content/build_riddles.py; data load check |
| 005 | Straight Fire unlock from the Legend's entry | Integration | Built, awaiting /story-done | lost_legends capture; strains_unlock_test.gd |
| 006 | HUD lines, sting cue and banner (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/lost-legends-2026-12-20/ |

## Overview

Each area's Lost Legend: the key pond (Formula 1), raising it on a key hit once the area is logged (Formula 2), the bite ahead of the YAK bonus, the photograph-and-release landing, lapses, riddles on Unc's page and Straight Fire's unlock. Built in build-plan B5 (`src/lost_legends/lost_legends.gd`).

## Governing ADRs

ADR-0003 (lost_legend_raised / lapsed), ADR-0004 (riddle data)

## GDD Acceptance Criteria in scope

18 criteria: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-9, AC-10, AC-11, AC-12, AC-13, AC-14, AC-15, AC-16, AC-17, AC-18. Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

Riddle lines are generated placeholders for the writer; shared hits in co-op do not raise strain_in_effect_changed.

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/lost-legends.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
