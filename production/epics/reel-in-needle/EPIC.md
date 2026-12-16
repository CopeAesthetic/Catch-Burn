# Epic: Reel-in Needle

> **Layer**: Feature
> **GDD**: design/gdd/reel-in-needle.md
> **Architecture Module**: Reel-in Needle
> **Status**: Ready
> **Stories**: 13 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Fight knobs and data checks | Logic | Ready | ADR-0004 |
| 002 | Fight start and fixed setup | Logic | Ready | ADR-0003, ADR-0002 |
| 003 | Fight numbers (Formulas 1 and 2) | Logic | Ready | ADR-0004 |
| 004 | YAK LOCKED, junk and out-of-range classes | Logic | Ready | ADR-0003, ADR-0004 |
| 005 | Stop presses, the pause and game time | Logic | Ready | ADR-0002 |
| 006 | Zone placement and per-player dice | Logic | Ready | ADR-0002 |
| 007 | Scoring a stop | Logic | Ready | ADR-0003 |
| 008 | Speed-up and new zones after a stop | Logic | Ready | ADR-0002 |
| 009 | Landing the fish | Integration | Ready | ADR-0003 |
| 010 | Escape and cancel | Logic | Ready | ADR-0003 |
| 011 | Gear and Bite Timing integration | Integration | Ready | ADR-0003, ADR-0004 |
| 012 | Input and midnight integration | Integration | Ready | ADR-0003, ADR-0005 |
| 013 | Gauge look and feel | Visual/Feel | Ready | ADR-0011, ADR-0014 |

All 29 GDD acceptance criteria are covered. Left to other epics: the guest's stop timing (Multiplayer, Alpha). No story wires the module into `Main`'s build order or tick; that lands with the Session Composition epic's wiring story.

## Overview

Reel-in Needle is the fight, the third beat of every catch. Once Bite Timing reports `fish_hooked`, a needle sweeps a gauge with a green and a smaller blue zone, and each `fish` press stops it: blue pulls the fish 3 closer, green 1, anything else lets it pull 1 away. Reach the needed pulls and the fish is landed; fall below 0 and it escapes. After each stop the zones move and the needle speeds up. The fish's rarity sets the needle speed, zone width and pulls; gear loosens them, and YAK LOCKED speeds the needle 1.25×. The gauge is per player and runs on game time. It announces `fish_landed` before calling `catch_resolved` on Bite Timing, and a lost fish costs one cast and nothing else.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | The gauge runs on game time, per player | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | `fish_landed` before `catch_resolved`; `needle_stopped`, `fish_escaped`; `catch_cancelled` closes a catch silently | HIGH (engine version; the APIs used are LOW) |
| ADR-0004: Content Data Format | `resolve` for gear stats | HIGH (engine version) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-reel-in-needle-001 | Per-player gauge on game time; rarity speed and zones; gear resolve; YAK LOCKED 1.25× | ADR-0002 ⚠️ partial: the game-time gauge is covered; the YAK LOCKED 1.25× factor is not tied to any ADR |
| TR-reel-in-needle-002 | `fish_landed` announced before `catch_resolved` ends the catch (rule 9); `catch_cancelled` closes it silently | ADR-0003 ✅ |
| TR-reel-in-needle-003 | Presentation events `needle_stopped`, `fish_escaped` | ADR-0003 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/reel-in-needle.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
