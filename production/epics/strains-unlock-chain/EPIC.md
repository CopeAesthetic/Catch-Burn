# Epic: Strains & Unlock Chain

> **Layer**: Feature
> **GDD**: design/gdd/strains-unlock-chain.md
> **Architecture Module**: Strains & Unlock Chain
> **Status**: Ready
> **Stories**: 8 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Strain data and load checks | Logic | Ready | ADR-0004 |
| 002 | Effective tier: `tier_for` | Logic | Ready | ADR-0003 |
| 003 | Unlock from the log | Logic | Ready | ADR-0003 |
| 004 | Unlocks never stored, never relock | Logic | Ready | ADR-0003 |
| 005 | `can_buy` and the lookups | Logic | Ready | ADR-0003 |
| 006 | The catalogue for The Guy | Logic | Ready | ADR-0003 |
| 007 | Bite Timing and co-op integration | Integration | Ready | ADR-0003 |
| 008 | Catalogue and `tier_for` budgets | Logic | Blocked (the AC names the Steam Deck, not a first-release target) | N/A |

All 18 GDD acceptance criteria are covered. The GDD has no criterion for the fixed starter strain at the loop milestone (D2) named in TR-strains-unlock-chain-001; no story covers it, and it needs a GDD criterion first. Networked co-op is Multiplayer's (Alpha).

## Overview

Strains & Unlock Chain turns the Fishing Log into reach. Every pond has four strains, one per tier (Reggie, Home Grown, Top Shelf, Straight Fire), and the strain a player is under decides which rarities can bite there. This module owns the strains themselves (identity, pond, tier), when each unlocks, what The Guy shows of them, and the one number Bite Timing needs, the effective tier through `tier_for(strain, pond)` and `highest_unlocked_tier`. Unlocking is earned and never bought, and is derived per player per pond from the Log: Reggie when the pond's Commons are logged, Home Grown with its Uncommons, Top Shelf with its Rares, and Straight Fire when the pond's Lost Legend is photographed. A fixed starter strain covers the loop milestone (D2). It emits `strain_unlocked`.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Content Data Format | The strain catalogue as data in JSON under `res://data/` | HIGH (engine version) |
| ADR-0003: Event Hub and Interface Contracts | `tier_for`, `highest_unlocked_tier`, `can_buy`; the `strain_unlocked` event | HIGH (engine version; the APIs used are LOW) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-strains-unlock-chain-001 | Four strains per pond, unlocked from the Log; a fixed starter strain at the loop milestone (D2) | ADR-0004 ✅ |
| TR-strains-unlock-chain-002 | `tier_for(strain, pond)`, `highest_unlocked_tier`; `strain_unlocked` event | ADR-0003 ✅ |
| TR-strains-unlock-chain-003 | `catalogue` < 1 ms, `tier_for` < 0.01 ms (AC-18) | ❌ No ADR (a budget with no architectural content; a first-story acceptance criterion) |

## Untraced Requirements

TR-strains-unlock-chain-003, by design: `architecture.md` sends it to the first story as an acceptance criterion.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/strains-unlock-chain.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
