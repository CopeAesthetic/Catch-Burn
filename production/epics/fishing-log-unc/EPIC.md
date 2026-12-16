# Epic: Fishing Log & Unc

> **Layer**: Core
> **GDD**: design/gdd/fishing-log-unc.md
> **Architecture Module**: Fishing Log & Unc
> **Status**: Ready
> **Stories**: 15 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | One row per pond entry, new game and unknown ids | Logic | Ready | ADR-0003, ADR-0004 |
| 002 | A landing logs an entry: personal best and trophy | Logic | Ready | ADR-0003 |
| 003 | What counts: non-landings, Lost Legends, sales and permanence | Logic | Ready | ADR-0003 |
| 004 | Rarity and pond completion | Logic | Ready | ADR-0003 |
| 005 | Area and log completion, and the fixed event order | Logic | Ready | ADR-0003 |
| 006 | The milestone set and `has_reached` | Logic | Ready | ADR-0003 |
| 007 | The logged set for catch requests | Integration | Ready | ADR-0003 |
| 008 | Unc's title steps | Logic | Ready | ADR-0004 |
| 009 | Unc's stories | Logic | Ready | ADR-0004, ADR-0003 |
| 010 | Ask Unc | Logic | Ready | ADR-0002 |
| 011 | The log's save section, load catch-up and the in-memory MVP | Integration | Ready | ADR-0008 |
| 012 | Landing time and section size | Logic | Ready | ADR-0008 |
| 013 | Main wiring: step 10, listeners and registrations | Integration | Ready | ADR-0002, ADR-0003 |
| 014 | Co-op: each player keeps their own log | Integration | Ready | ADR-0015 |
| 015 | Unc's screen | UI | Ready | ADR-0011 |

Every GDD acceptance criterion (AC-1 to AC-28) is in exactly one story; AC-21 (co-op, Alpha) and AC-24 (Unc's screen, Vertical Slice) are the two Blocked ones. Story 013 has derived criteria. Stories 008, 010, 014 and 015 trace to `TR-fishing-log-unc-???` (no registry entry matches). QL-STORY-READY skipped — Lean mode.

## Overview

Fishing Log & Unc is the record of what each player has caught and the voice that reads it back. Per player it keeps one row per pond entry (one species in one pond, 320 in all): whether it is logged, how many were caught and sold, the heaviest and the day first landed. An entry is logged when a fish is landed, never on a bite or an escape. Every unlock reads this record: Strains & Unlock Chain opens the next strain, and Pond & Area Travel and the milestones follow. It fills from `fish_landed`, `fish_sold` and `item_received`, supplies the logged set for each catch request, and emits `entry_logged`, `personal_best_set`, `trophy_landed` and `rarity_completed`. At MVP it is session-only, in the in-memory save section (D1).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Event Hub and Interface Contracts | The events it consumes and emits; `logged_set(player, pond)`, `has_reached(key)` | HIGH (engine version; the APIs used are LOW) |
| ADR-0008: Save Section Registry and State Ownership | The in-memory MVP section, compact, within 10 KB (C3-06 closed) | LOW |
| ADR-0004: Content Data Format | Stable fish ids | HIGH (engine version) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-fishing-log-unc-001 | Per-player rows per species per pond, filled from `fish_landed`, `fish_sold`, `item_received` | ADR-0003 ✅ |
| TR-fishing-log-unc-002 | Emits `entry_logged`, `personal_best_set`, `trophy_landed`, `rarity_completed`; `has_reached(key)` | ADR-0003 ✅ |
| TR-fishing-log-unc-003 | Supplies the logged set for each catch request | ADR-0003 ⚠️ partial: the logged set is named as a call, but its shape is not defined |
| TR-fishing-log-unc-004 | ≤ 0.5 ms per landing; section within 10 KB, compact (AC-25) | ADR-0008 ⚠️ partial: the size is covered; the per-landing time is in no ADR and is a first-story acceptance criterion |
| TR-fishing-log-unc-005 | Session-only at MVP, in the in-memory section (D1) | ADR-0008 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/fishing-log-unc.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
