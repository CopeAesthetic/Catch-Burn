# Epic: Casting & Tangle

> **Layer**: Feature
> **GDD**: design/gdd/casting-tangle.md
> **Architecture Module**: Casting & Tangle
> **Status**: Ready
> **Stories**: 16 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Per-player line and the start of a charge | Logic | Ready | ADR-0005 |
| 002 | Charge, release and cancel (Hold and Toggle) | Logic | Ready | ADR-0005 |
| 003 | Cast distance and the landing point | Logic | Ready | ADR-0005, ADR-0006 |
| 004 | Flight and the once-per-cast water test | Logic | Ready | ADR-0003 |
| 005 | The water test against Shade Sweet Spots | Integration | Ready | ADR-0003 |
| 006 | The tangle: press count and freeing | Logic | Ready | ADR-0005 |
| 007 | Tangle Hold mode and the assist mash rate | Logic | Ready | ADR-0005 |
| 008 | Catch-in-progress reporter, midnight and context changes | Integration | Ready | ADR-0003 |
| 009 | Reeling in early, Busy and Recovering | Logic | Ready | ADR-0003 |
| 010 | The line holds the kayak, and leaving it ends the line | Integration | Ready | ADR-0003, ADR-0006 |
| 011 | `can_fish` refusal and what the line never touches | Integration | Ready | ADR-0003 |
| 012 | Knob load checks | Logic | Ready | ADR-0004 |
| 013 | Frame cost with four lines | Logic | Ready | ADR-0002 |
| 014 | The bobber reads at 29.9 m | Visual/Feel | Ready | ADR-0001 |
| 015 | Cast-power bar and tangle prompt | UI | Ready | ADR-0011, ADR-0005 |
| 016 | Main wiring: step 11, tick and registrations | Integration | Ready | ADR-0002, ADR-0003 |

Every GDD acceptance criterion (AC-1 to AC-34) is in exactly one story. AC-30 is measured on min-spec Mac and Windows hardware; its Steam Deck-class run is out of scope until the Linux/Deck milestone. Story 016 has derived criteria. QL-STORY-READY skipped — Lean mode.

## Overview

Casting & Tangle is the first beat of every catch. The player holds `fish` to charge a throw and releases to cast along the aim, farther the longer they held. Where the line lands decides what happens next: on water, the line is out and Bite Timing takes over; anywhere else it tangles and the player mashes `fish` until it comes free, a few seconds of silly effort with nothing lost. The module owns the charge, the throw's distance and flight, the water-or-land test (`is_water` once per cast, a deterministic outcome), the tangle and its press count, and the per-player line state that keeps the kayak still. It emits `line_landed`, `line_lost`, `line_reeled_in` and `cast_refused`, and reads Hunger's `can_fish`.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0005: Input Actions, Contexts and Settings File | `fish` press, hold, release and cancel; one `pressed` edge per frame for the tangle mash; assist modes through `value()` | HIGH |
| ADR-0003: Event Hub and Interface Contracts | The line events; `is_water`; `can_fish` | HIGH (engine version; the APIs used are LOW) |
| ADR-0002: Game Composition, Session and Game Time | Per-player line state | HIGH (engine version; the APIs used are LOW) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-casting-tangle-001 | `fish` press, hold, release, cancel → charge and cast to the aim point; per-player line state | ADR-0005 ✅ |
| TR-casting-tangle-002 | `is_water` once per cast; the outcome is deterministic (rule 1) | ADR-0003 ⚠️ partial: `is_water` is routed; once-per-cast and determinism are not stated |
| TR-casting-tangle-003 | Emits `line_landed`, `line_lost(player, reason)`, `line_reeled_in`, `cast_refused`; reads `can_fish` | ADR-0003 ✅ |
| TR-casting-tangle-004 | Tangle mash and the Settings accessibility modes (assist mash rate) | ADR-0005 ✅ |
| TR-casting-tangle-005 | ≤ 0.05 ms with four lines (AC-30) | ❌ No ADR (a budget with no architectural content; a first-story acceptance criterion) |

## Untraced Requirements

TR-casting-tangle-005, by design: `architecture.md` sends it to the first story as an acceptance criterion.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/casting-tangle.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
