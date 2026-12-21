# Epic: Economy

> **Layer**: Feature
> **GDD**: design/gdd/economy.md
> **Architecture Module**: Economy
> **Status**: Ready
> **Stories**: 10 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Wallet, add_cash and spend | Logic | Ready | ADR-0003, ADR-0002 |
| 002 | Price data, knob schema and load checks | Logic | Ready | ADR-0004 |
| 003 | Full price and quick price of a catch | Logic | Ready | ADR-0004 |
| 004 | Strain, item and travel prices; prices never move | Logic | Ready | ADR-0004 |
| 005 | Quick Sell from the stringer | Integration | Ready | ADR-0003 |
| 006 | Appraise and what the sell screen offers | Logic | Ready | ADR-0003 |
| 007 | order_strain and the first-day order | Integration | Ready | ADR-0003 |
| 008 | price_box and the overnight payout | Integration | Ready | ADR-0003 |
| 009 | Host-run transactions, save section and wiring | Integration | Ready | ADR-0002, ADR-0008 |
| 010 | Stand-in sell screen evidence | UI | Ready | ADR-0011 |

GDD acceptance criteria left to other epics: none in scope. AC-21 (the sell-screen screenshots) is story 010, blocked on the stand-in screen (Deliveries & Drop Box story 011). Co-op crediting of a guest who has left is tested with fakes only until Multiplayer (Alpha, ADR-0015) exists.

## Overview

Economy is the game's money: each player's cash in whole cents, what every catch sells for, and what everything costs. It prices a catch from what the Fish Database rolled (rarity, weight, trophy) and sells it two ways: the Drop Box pays full price overnight, Quick Sell pays a lower price at once, and a fish left outside the box at overnight spoils to the Quick Sell price. On the buying side it prices The Guy's strains, Jane's gear and food, and the Map's tickets. Money restocks strains, buys gear and pays for travel, and never opens a fish, a rarity, a pond or an area (Pillar 1). Being broke is a detour, never a dead end (Pillar 2). Deliveries & Drop Box calls `price_box` and `order_strain`; Economy never calls Deliveries. The host runs every transaction, and there is one payout route.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Event Hub and Interface Contracts | One wallet per player; `cash_changed`, `fish_sold`; the one payout route (C3-08); `add_cash` and `order_strain` only inside host-side handlers | HIGH (engine version; the APIs used are LOW) |
| ADR-0004: Content Data Format | Price data in JSON under `res://data/` | HIGH (engine version) |
| ADR-0002: Game Composition, Session and Game Time | The host runs every transaction | HIGH (engine version; the APIs used are LOW) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-economy-001 | One wallet per player in whole cents; `cash_changed` | ADR-0003 ✅ |
| TR-economy-002 | Prices from rarity, weight, trophy, area; Quick Sell; repeat-Legendary factor; items by tier | ADR-0004 ⚠️ partial: price data is covered; Quick Sell and the repeat-Legendary factor are not |
| TR-economy-003 | Deliveries calls `price_box` and `order_strain`; Economy never calls Deliveries | ADR-0003 ✅ |
| TR-economy-004 | The host runs every transaction (rule 15) | ADR-0002 ✅ |
| TR-economy-005 | One payout route (C3-08) | ADR-0003 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/economy.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
