# Epic: Fish Database & Spawn Tables

> **Layer**: Foundation
> **GDD**: design/gdd/fish-database-spawn-tables.md
> **Architecture Module**: Fish Database & Spawn Tables
> **Status**: Ready
> **Stories**: 18 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | DataReader and DataReport | Logic | Ready | ADR-0004 |
| 002 | KnobSchema: refuse, fallback and clamp | Logic | Ready | ADR-0004 |
| 003 | Main data pass at step 3 and the data error screen | Integration | Ready | ADR-0004, ADR-0002 |
| 004 | Data access scan and the export filter | Integration | Ready | ADR-0004 |
| 005 | Pond structure checks | Logic | Ready | ADR-0004 |
| 006 | References, tags, areas and junk checks | Logic | Ready | ADR-0004 |
| 007 | Fish DB knobs and tier weights | Logic | Ready | ADR-0004 |
| 008 | Typed read-only records, states and refusals | Logic | Ready | ADR-0004 |
| 009 | MVP content and the full-game fixture | Logic | Ready | ADR-0004 |
| 010 | Catch request, draw order, repeatability and roll budget | Logic | Ready | ADR-0002, ADR-0004 |
| 011 | Lost Legend due and spent flags | Logic | Ready | ADR-0004 |
| 012 | YAK LOCK bonus split | Logic | Ready | ADR-0004 |
| 013 | Sober catches and junk | Logic | Ready | ADR-0004 |
| 014 | What each tier opens; clamped inputs | Logic | Ready | ADR-0004 |
| 015 | Formula 1: rarity odds and the Chill bonus | Logic | Ready | ADR-0004 |
| 016 | The missing-rarity term and unknown logged ids | Logic | Ready | ADR-0004 |
| 017 | Formula 2: entry pick and lure bias | Logic | Ready | ADR-0004 |
| 018 | Formula 4: weight and trophies | Logic | Ready | ADR-0004 |

Stories 001–004 build ADR-0004's shared data layer (DataReader, KnobSchema, the step-3 data pass, the export check) for every system; owner decision 2026-12-16 to keep it in this epic. GDD acceptance criteria left to other epics: AC-29 and AC-34 (Multiplayer, Alpha); AC-30 (HUD & Catch Banner with Bite Timing and Reel-in Needle).

## Overview

The Fish Database is the catalogue of everything a cast can bring up: 320 fish across 32 ponds, plus junk. The Spawn Tables are the rules that turn one cast into one catch (`roll(request, rng) -> CatchResult`, Formulas 1–4). It is a data-and-rules module with no per-player state and nothing on screen; the data ships as JSON under `res://data/` (ADR-0004). It is where Pillar 1 is enforced: which fish can be hooked comes from the strain, never from money or gear. The random source is always injected, so the same seed and requests give the same results, and the host rolls every catch.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0004: Content Data Format | JSON under `res://data/`; stable ids, retired flags, load-time validation; tuning in `data/tuning/<system>.json`; pure content API with the random source passed in | HIGH (engine version; no engine-reference file covers `JSON` or `FileAccess` reading) |
| ADR-0002: Game Composition, Session and Game Time | Named injectable random streams; the host rolls every catch | HIGH (engine version; the APIs used are LOW) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-fish-database-spawn-tables-001 | Fish and junk catalogue in data files; JSON or resources is open (OQ6) | ADR-0004 ✅ (JSON) |
| TR-fish-database-spawn-tables-002 | Pure catch rules: request → result (Formulas 1, 2, 4); no per-player state | ADR-0004 ✅ |
| TR-fish-database-spawn-tables-003 | Random source injected; same seed and requests give the same results (AC-28) | ADR-0002 ✅ |
| TR-fish-database-spawn-tables-004 | The host rolls every catch | ADR-0002 ✅ |
| TR-fish-database-spawn-tables-005 | 10,000 back-to-back requests within the Deck frame budget (AC-49) | ADR-0004 ⚠️ partial: the budget is neither stated nor tested; it is a first-story acceptance criterion |
| TR-fish-database-spawn-tables-006 | Stable ids; an unknown id in a logged set changes nothing (AC-41) | ADR-0004 ✅ |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/fish-database-spawn-tables.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
