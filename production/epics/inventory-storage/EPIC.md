# Epic: Inventory & Storage

> **Layer**: Core
> **GDD**: design/gdd/inventory-storage.md
> **Architecture Module**: Inventory & Storage
> **Status**: Ready
> **Stories**: 15 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Per-player containers and the New Sesh starting kit | Logic | Ready | ADR-0002 |
| 002 | Landing a catch and keep-the-best | Logic | Ready | ADR-0003 |
| 003 | Keep-rank ties, spoiled fish and junk | Logic | Ready | ADR-0003 |
| 004 | Lost Legend release and Drop Box take-back | Integration | Ready | ADR-0003 |
| 005 | Loadout, capacities and equipping | Logic | Ready | ADR-0004, ADR-0006 |
| 006 | Cooler stacks, caps and the room for a move | Logic | Ready | ADR-0004 |
| 007 | Stack-cap load check | Logic | Ready | ADR-0004 |
| 008 | Using things up: `take_mg`, `take_food` | Logic | Ready | ADR-0003 |
| 009 | Overnight spoilage and the frozen-guest catch-up | Integration | Ready | ADR-0008, ADR-0003 |
| 010 | Blackout clear and the home stores | Logic | Ready | ADR-0003 |
| 011 | Player save section: round trip and size | Logic | Ready | ADR-0008 |
| 012 | Load repair: retired ids, unknown items and over-capacity saves | Logic | Ready | ADR-0008 |
| 013 | Dock objects, menu state and the running clock | Integration | Ready | ADR-0005, ADR-0007 |
| 014 | Main wiring: step 10, registrations and listeners | Integration | Ready | ADR-0002, ADR-0003 |
| 015 | Smoke & Tackle and Stash screens | UI | Ready | ADR-0011, ADR-0005 |

Every GDD acceptance criterion (AC-1 to AC-27) is in exactly one story. Story 014 has derived criteria (build wiring has no GDD criterion). QL-STORY-READY skipped — Lean mode.

## Overview

Inventory & Storage covers everything a player holds and where it is kept. Each player has six containers: the stringer (fish and junk), the Cooler (strains and food taken out on the water), the Tackle Box (five equipped slots), the gear owned, and two unlimited home stores, the dresser and the fridge. This module decides what fits where, carries out every move between containers, answers the Tackle Box and Cooler on the dock, marks fish spoiled at overnight step 1, empties the stringer and the Cooler at a blackout, and supplies `loadout(player)` for every gear resolve. It registers a player save section (about 8 KB) with a catch-up step for a frozen guest, and needs its own dock-menu input context.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | Per-player keyed state | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | `fish_landed` in; `catch_kept`, `catch_let_go` out; the overnight step 1 slot | HIGH (engine version; the APIs used are LOW) |
| ADR-0004: Content Data Format | `resolve(stat_key, base, loadout)` and the loadout | HIGH (engine version) |
| ADR-0005: Input Actions, Contexts and Settings File | The dock-menu input context | HIGH |
| ADR-0008: Save Section Registry and State Ownership | The player section within 8 KB, spoilage and blackout catch-up | LOW |
| ADR-0006: Kayak Body and Player Physics | The berthed-kayak "Get in" use collider | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-inventory-storage-001 | Per-player stringer, Cooler, Tackle Box loadout, owned gear, dresser, fridge | ADR-0002 ✅ |
| TR-inventory-storage-002 | Stringer keeps the best fish when full; one capped stack per Cooler slot | ADR-0003 ⚠️ partial: event routing is covered; the keep-best and capped-stack rules are not stated |
| TR-inventory-storage-003 | Carries out spoilage (overnight step 1) and the blackout loss; catch-up step for a frozen guest | ADR-0008 ✅ |
| TR-inventory-storage-004 | `loadout(player)` for every gear resolve | ADR-0004 ⚠️ partial: `resolve` is defined; who supplies `loadout(player)`, and when, is not |
| TR-inventory-storage-005 | Player section within 8 KB | ADR-0008 ✅ |
| TR-inventory-storage-006 | Dock menus (Smoke & Tackle, Stash) at MVP need their own input context (C4-03) | ADR-0005 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/inventory-storage.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
