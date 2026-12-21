# Epic: Gear & Item Database

> **Layer**: Foundation
> **GDD**: design/gdd/gear-item-database.md
> **Architecture Module**: Gear & Item Database
> **Status**: Ready
> **Stories**: 14 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Catalogue checks: ids, ladders and the starting kit | Logic | Ready | ADR-0004 |
| 002 | Stat keys, modifier kinds and amounts | Logic | Ready | ADR-0004 |
| 003 | Lure tags, stacking knobs and food amounts | Logic | Ready | ADR-0004 |
| 004 | Load states, load order and refused calls | Logic | Ready | ADR-0004 |
| 005 | Starter data and data-only renames | Logic | Ready | ADR-0004 |
| 006 | Percent stacking, clamps and per-key bands | Logic | Ready | ADR-0004 |
| 007 | Flats, `flat_max` and the floor at zero | Logic | Ready | ADR-0004 |
| 008 | Factors: smoking items and the Gas Mask | Logic | Ready | ADR-0004 |
| 009 | Loadouts: ladders, rod trade-offs and per-player resolves | Logic | Ready | ADR-0004 |
| 010 | Retired items are inert | Logic | Ready | ADR-0004 |
| 011 | Lure tag and bias read | Logic | Ready | ADR-0004 |
| 012 | Gear never opens a rarity (Pillar 1) | Integration | Ready | ADR-0004 |
| 013 | Main step 3 wiring: Gear loads after Fish DB | Integration | Ready | ADR-0004, ADR-0002 |
| 014 | The full catalogue loads (AC-1) | Logic | Blocked (GDD Open Question 2) | ADR-0004 |

GDD acceptance criteria left to other epics: AC-18, AC-20 (Inventory & Storage; AC-20 also Hunger, Munchies & Drunk); AC-19, AC-30, AC-31 (Chill Meter & Smoking; AC-31 also Player Controller); AC-25 (the Smoke & Tackle menu, a UI epic). AC-22's debug toggle is Inventory's; story 009 proves the resolved value.

## Overview

The Gear & Item Database is the catalogue of everything the player can own or eat that is not a fish, a strain or a cosmetic: rods, lines, lures, smoking items, the gas mask, coolers, stringers, kayaks, food and beer. It defines the stat keys gear may change and the one rule for combining several items' changes, `resolve(stat_key, base, loadout)`: flats add, percents add clamped to 0.5–2.0, smoking factors multiply. Each gameplay system owns its own base values; this module owns what gear does to them. It holds Pillar 1's line for gear: an item may ease a catch, never open a fish. Prices are Economy's and what the player owns is Inventory's. Data is JSON under `res://data/` (ADR-0004).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Content Data Format | JSON under `res://data/`; stable ids, retired flags (a retired id loads as an inert item), load-time validation; the stat-key schema | HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-gear-item-database-001 | Item catalogue with stable ids, retired flag, starting kit, in data files | ADR-0004 ✅ |
| TR-gear-item-database-002 | One modifier rule `resolve(stat_key, base, loadout)`: flats add, percents add clamped 0.5–2.0, smoking factors multiply | ADR-0004 ✅ |
| TR-gear-item-database-003 | Gear owns the stat-key list and per-key bands; each system owns its base values | ADR-0004 ✅ |
| TR-gear-item-database-004 | A retired id loads as an inert item | ADR-0004 ✅ |

Who supplies `loadout(player)` to `resolve`, and when, is the open half of TR-inventory-storage-004, tracked in the Inventory & Storage epic.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/gear-item-database.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
