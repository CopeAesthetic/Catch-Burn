# Epic: Cosmetics

> **Layer**: Feature
> **GDD**: design/gdd/cosmetics.md
> **Architecture Module**: Cosmetics
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 5 stories (see the table below)

This epic was written after the code. Cosmetics was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | Wardrobe model: keys, slots, spots, back-fill, retired keys | Logic | Built, awaiting /story-done | tests/unit/cosmetics/cosmetics_wardrobe_test.gd (21) |
| 002 | Earning from milestones (this machine's player only) | Integration | Built, awaiting /story-done | tests/integration/cosmetics/cosmetics_capture.gd (30 checks) |
| 003 | Wardrobe file per account, .bad on unreadable | Integration | Built, awaiting /story-done | cosmetics capture |
| 004 | Dresser Wardrobe tab, skins and mounts (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/cosmetics-2026-12-21/ |
| 005 | Co-op looks and the host's decor | Integration | Built, awaiting /story-done | coop capture |

## Overview

The Wardrobe: earning looks from pond, area, trophy and Lost Legend milestones, five slots, mounts and photo spots, the shack set piece, skins on the rod, smoking item and hull, and the wardrobe file beside the settings. Built in build-plan C1 (`src/cosmetics/`).

## Governing ADRs

ADR-0003 (cosmetic_earned), ADR-0004

## GDD Acceptance Criteria in scope

29 criteria: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-9, AC-9b, AC-9c, AC-9d, AC-10, AC-11, AC-12, AC-13, AC-13b, AC-14, AC-15, AC-16, AC-17, AC-18, AC-19, AC-20, AC-21, AC-21b, AC-21c, AC-21d, AC-22. Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

Regional set names and colours are placeholders pending /asset-spec; mounts are a coloured block; one 'local' account (wardrobe per Steam account is the next GodotSteam step).

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/cosmetics.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
