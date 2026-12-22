# Epic: Flip Phone & FishMail

> **Layer**: Presentation
> **GDD**: design/gdd/flip-phone-fishmail.md
> **Architecture Module**: Flip Phone & FishMail
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 6 stories (see the table below)

This epic was written after the code. Flip Phone & FishMail was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | Phone formulas (inbox cap, peeks) | Logic | Built, awaiting /story-done | tests/unit/flip_phone/phone_formulas_test.gd |
| 002 | Tab opens Home in the Phone context; the world keeps running | Integration | Built, awaiting /story-done | tests/integration/flip_phone/flip_phone_capture.gd (24 checks) |
| 003 | Speed Dial: The Guy, Jimmy (Quick Sell, Appraise), Unc | Integration | Built, awaiting /story-done | flip_phone capture |
| 004 | Texts: unlocks, milestones, wake texts, peeks | Integration | Built, awaiting /story-done | flip_phone capture |
| 005 | Menu and Weather Report; FishMail at the Computer | Integration | Built, awaiting /story-done | flip_phone capture |
| 006 | Phone screens (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/flip-phone-2026-12-20/ |

## Overview

The phone: Home, Speed Dial (The Guy, Jimmy, Unc, Joe, Jane, Jordan), Texts (inbox cap, peeks, junk nudge), Menu (Turn & Burn, Settings, Weather Report) and FishMail at the shack Computer. Built in build-plan A6 (`src/flip_phone/flip_phone.gd`).

## Governing ADRs

ADR-0011 (HUD and UI layer), ADR-0005 (Phone context), ADR-0003

## GDD Acceptance Criteria in scope

43 criteria: AC-1, AC-2, AC-3, AC-4a, AC-4b, AC-5, AC-6, AC-6b, AC-7, AC-8, AC-9, AC-10, AC-11, AC-12, AC-13, AC-14, AC-15, AC-16, AC-17, AC-18, AC-19, AC-20, AC-21, AC-21b, AC-22, AC-23, AC-24, AC-25, AC-26, AC-27, AC-28, AC-29, AC-30, AC-31, AC-32, AC-33, AC-34, AC-35, AC-36, AC-37, AC-38, AC-39, AC-40. Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

Esc opens the pause menu, not the phone's Menu page; no Waiting/request_id state; keypad drawn as a list; no flip animation (Visual AC).

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/flip-phone-fishmail.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
