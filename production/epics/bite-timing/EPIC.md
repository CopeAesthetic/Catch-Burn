# Epic: Bite Timing

> **Layer**: Feature
> **GDD**: design/gdd/bite-timing.md
> **Architecture Module**: Bite Timing
> **Status**: Ready
> **Stories**: 15 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | A landing starts a wait | Logic | Ready | ADR-0003, ADR-0002 |
| 002 | The wait runs on game time and leaks nothing | Logic | Ready | ADR-0002 |
| 003 | Average wait and the drawn wait (Formulas 1 and 2) | Logic | Ready | ADR-0002 |
| 004 | Hook-set window formula and knob load checks | Logic | Ready | ADR-0004 |
| 005 | Separate wait and catch streams, and player order | Logic | Ready | ADR-0002 |
| 006 | FISH ON: the one-step sequence | Logic | Ready | ADR-0003 |
| 007 | The catch request from published values | Integration | Ready | ADR-0004, ADR-0002 |
| 008 | The hook-set window | Integration | Ready | ADR-0005, ADR-0003 |
| 009 | Ending a catch and a lost line | Logic | Ready | ADR-0003 |
| 010 | Bonus flags are spent only when the fish is landed | Integration | Ready | ADR-0003 |
| 011 | No new bites while the clock is held at 24:00 | Logic | Ready | ADR-0003 |
| 012 | Wait averages with the real Shade and clock | Integration | Ready | ADR-0002 |
| 013 | Main wiring: step 11, listeners and registrations | Integration | Ready | ADR-0002, ADR-0003 |
| 014 | Host authority and a guest's hook-set timing | Integration | Ready | ADR-0015 |
| 015 | The FISH ON headline and feel | Visual/Feel | Ready | ADR-0011, ADR-0003 |

Every GDD acceptance criterion (AC-1 to AC-29) is in exactly one story. TR-bite-timing-006 (guest hook-set timing) has no GDD criterion: story 014 carries provisional ones from rule 17 and is Blocked on ADR-0015. Story 013 has derived criteria. QL-STORY-READY skipped — Lean mode.

## Overview

Bite Timing is the second beat of every catch: the quiet wait after the bobber lands, the moment FISH ON appears, and the 1.5 s the player has to press `fish` and set the hook. When Casting & Tangle reports a line on the water it asks Shade Sweet Spots once whether the bobber is in shade, rolls a wait from its own random stream (about 5 s open, about 2 s in shade, longer at night, shifted by gear), and at the bite assembles the catch request and asks the Fish Database what bit, from a separate catch-dice stream. It is the single place where every input to what bites meets, and it owns `catch_in_progress` for the whole catch. Simultaneous bites are taken in player order. Multiplayer timing (TR-bite-timing-006) waits for ADR-0015, so the epic stays solo and host-local until then.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | Separate wait and catch random streams; simultaneous bites in player order | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | `fish_bit`, `fish_hooked`, `catch_cancelled`, `catch_finished`; `catch_in_progress`; the bonus calls | HIGH (engine version; the APIs used are LOW) |
| ADR-0004: Content Data Format | `roll` through the Fish Database | HIGH (engine version) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-bite-timing-001 | Wait drawn from its own wait dice (Formulas 1–2), using `in_shade` and `is_night` | ADR-0002 ✅ |
| TR-bite-timing-002 | Catch request at the bite from a separate catch-dice stream; simultaneous bites taken in player order | ADR-0002 ✅ |
| TR-bite-timing-003 | 1.5 s hook-set; `bite_started`, `fish_hooked`, `catch_cancelled`, `catch_ended`; `catch_in_progress` for the whole catch | ADR-0003 ✅ |
| TR-bite-timing-004 | No bite while the clock is held at 24:00 (rule 14) | ADR-0003 ⚠️ partial: not stated |
| TR-bite-timing-005 | Bonus flags spent only when the fish is landed | ADR-0003 ⚠️ partial: the call is routed; "only when landed" is not stated as a rule |
| TR-bite-timing-006 (provisional ID) | Host authority and a guest's hook-set timing (Multiplayer, provisional) | ✅ ADR-0015 (Accepted 2026-12-16) |

## Untraced Requirements

TR-bite-timing-006, waiting on ADR-0015 (net transport and replication, Alpha).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/bite-timing.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
