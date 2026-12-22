# Epic: Shop (Jane)

> **Layer**: Feature
> **GDD**: design/gdd/shop-jane.md
> **Architecture Module**: Shop (Jane)
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 5 stories (see the table below)

This epic was written after the code. Shop (Jane) was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | Stock rules by logged rarity, Unc Stick and regional items | Logic | Built, awaiting /story-done | tests/integration/shop_jane/shop_jane_capture.gd (25 checks) |
| 002 | One-of-each, ladder swap and max_line_qty | Logic | Built, awaiting /story-done | shop_jane capture |
| 003 | Order lines, cancel and refunds through Deliveries | Integration | Built, awaiting /story-done | shop_jane capture; tests/integration/deliveries/deliveries_capture.gd |
| 004 | Next-overnight delivery and Collect all | Integration | Built, awaiting /story-done | shop_jane capture; fullgame capture |
| 005 | Jane's page (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/shop-jane-2026-12-20/ |

## Overview

Jane's phone page: three tabs, stock by logged rarity plus the Unc Stick and regional rules, one-of-each, ladder swap, max_line_qty, cancel, next-overnight delivery and Collect all through Deliveries' item lines. Built in build-plan B1 (`src/shop_jane/shop_jane.gd`).

## Governing ADRs

ADR-0003 (stock_opened owed), ADR-0004

## GDD Acceptance Criteria in scope

25 criteria: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-9, AC-10, AC-11, AC-12, AC-13, AC-14, AC-15, AC-16, AC-17, AC-18, AC-19, AC-20, AC-21, AC-22, AC-23, AC-24, AC-25. Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

No unit suite of its own (logic runs through the capture); no `stock_opened` EventHub signal (ADR-0003 edit owed).

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/shop-jane.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
