# Epic: Hunger, Munchies & Drunk

> **Layer**: Feature
> **GDD**: design/gdd/hunger-munchies-drunk.md
> **Architecture Module**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Stories**: 14 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Config checks, new record and meter bounds | Logic | Ready | ADR-0004, ADR-0002 |
| 002 | Drain, fill, the flip and Maxed | Logic | Ready | ADR-0002 |
| 003 | The `can_fish` and `can_smoke` gates | Logic | Ready | ADR-0003 |
| 004 | The cost of a hit | Logic | Ready | ADR-0003 |
| 005 | The `eat` action's gating | Logic | Ready | ADR-0003 |
| 006 | What one `eat` does | Logic | Ready | ADR-0003 |
| 007 | Beer and the blackout rules | Logic | Ready | ADR-0003 |
| 008 | Blackout wake and fridge reach | Integration | Ready | ADR-0003 |
| 009 | Overnight charge | Logic | Ready | ADR-0008 |
| 010 | Morning top-up and the overnight order | Integration | Ready | ADR-0008 |
| 011 | Save section and the guest catch-up | Logic | Ready | ADR-0008 |
| 012 | Casting, Chill and multi-player integration | Integration | Ready | ADR-0003 |
| 013 | The Worked day | Logic | Ready | ADR-0002 |
| 014 | Bar and feel presentation | UI | Ready | ADR-0011, ADR-0014 |

All 32 GDD acceptance criteria are covered. Left to other epics: the networked guest (Multiplayer, Alpha); the fridge screen and Stash menu (Home & Dock Menus, Inventory & Storage).

## Overview

Hunger, Munchies & Drunk is the game's second meter and the brake on smoking. One 0 to 100 bar has two phases: it starts the day as Hunger, full, and runs down; at 0 it flips to Munchies and fills up. Every hit from Chill Meter & Smoking moves it along faster. At Munchies 100 the player cannot start a new cast or take a new hit until they eat, so it publishes the `can_fish` and `can_smoke` gates. A second meter, Drunk, is filled only by beer. All state is per player on game time. A blackout calls `wake_in_bed(player, blackout)` and removes carried fish and the Cooler. It charges and tops up overnight on `day_started`, with a plain-value save section and a catch-up step for a frozen guest. Hunger ticks before Chill in the frame.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | Per-player state on game time; tick order, Hunger before Chill | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | `can_fish`, `can_smoke`; `eat_refused`, blackout; `wake_in_bed(player, blackout)` | HIGH (engine version; the APIs used are LOW) |
| ADR-0008: Save Section Registry and State Ownership | The plain-value section, overnight charge and the catch-up step | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-hunger-munchies-drunk-001 | Per-player Hunger, Munchies and Drunk on game time; each hit speeds them | ADR-0002 ✅ |
| TR-hunger-munchies-drunk-002 | `can_fish` and `can_smoke` gates | ADR-0003 ✅ |
| TR-hunger-munchies-drunk-003 | Eat and drink; the blackout calls `wake_in_bed(player, blackout)` and removes carried fish and the Cooler | ADR-0003 ✅ |
| TR-hunger-munchies-drunk-004 | Overnight charge and top-up on `day_started`; a catch-up step; plain-value section | ADR-0008 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/hunger-munchies-drunk.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
