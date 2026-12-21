# Epic: Save/Load (Repack)

> **Layer**: Foundation
> **GDD**: design/gdd/save-load.md
> **Architecture Module**: Save/Load section registry
> **Status**: Ready
> **Stories**: 14 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Section definitions and registration | Logic | Ready | ADR-0008 |
| 002 | Plain values and the canonical form | Logic | Ready | ADR-0008 |
| 003 | new_game, snapshot shape and slot binding | Logic | Ready | ADR-0008 |
| 004 | restore: upgrades, newer versions, missing and unknown sections | Logic | Ready | ADR-0008 |
| 005 | Catch-up for frozen guest records | Logic | Ready | ADR-0008 |
| 006 | Section budgets and the fill test | Integration | Ready | ADR-0008 |
| 007 | Main wiring: step 5, the rng section, close and new_game | Integration | Ready | ADR-0008, ADR-0002, ADR-0007 |
| 008 | Slots and the profile folder | Logic | Ready | ADR-0012, ADR-0008 |
| 009 | Save moments: wake-up, Turn & Burn, close request | Integration | Ready | ADR-0012, ADR-0008, ADR-0007 |
| 010 | The quit queue | Logic | Ready | ADR-0012, ADR-0013, ADR-0007 |
| 011 | Never half-written: atomic write, backup, checksum | Logic | Ready | ADR-0012, ADR-0008 |
| 012 | Envelope, slot summary and play time | Logic | Ready | ADR-0012, ADR-0008 |
| 013 | Save write performance | Integration | Ready | ADR-0012, ADR-0008 |
| 014 | Guest record cap and eviction | Logic | Ready | ADR-0015, ADR-0012, ADR-0008 |

GDD acceptance criteria left to other epics: AC-3 (Main Menu & Intro); AC-16 (Gear & Item Database, its AC-32); AC-28 (Pond & Area Travel); AC-17 to AC-22, AC-30, AC-32, AC-34 and the co-op parts of AC-35 and AC-36 (Multiplayer, ADR-0015, Alpha). The MVP registry tests live in `tests/unit/save_registry/` (ADR-0008); the file-side stories use `tests/unit/save_load/` (the GDD).

## Overview

Save/Load (Repack) keeps a player's game between sessions: three slots, saves written only at wake-up, Turn & Burn and a quit request, and a write that can never leave a half-written file. The GDD's priority is Vertical Slice for the file side. At MVP this epic is the section registry stub (owner decision D1): the `register_section` interface, world versus player scope, versions and upgrade steps, catch-up steps for frozen guest records, plain-value rules, and `new_game()`, `snapshot()` and `restore()`, all in memory. Each stateful system decides what goes into its own section. The envelope, slots, file format, atomic write and threading are ADR-0012's, so those stories are Blocked until it exists.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0008: Save Section Registry and State Ownership | The MVP stub: `register_section`, world vs player scope, versions, upgrade steps, catch-up for frozen guests, plain-value rules, `new_game()`, per-section size budgets | LOW at MVP (nothing touches disk) |
| ADR-0002: Game Composition, Session and Game Time | `rng_section()` / `restore_rng()` registered by `Main` | HIGH (engine version; the APIs used are LOW) |
| ADR-0007: Scene Structure and Transitions | Scene Flow's `area` world section; Repack must read the saved area before it loads | MEDIUM |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-save-load-001 | Section registry: name, world or player scope, version, upgrades, catch-up step; stable ids and plain values only (rule 9; MVP stub, D1) | ADR-0008 ✅ |
| TR-save-load-002 (provisional ID) | Envelope: header, world sections, player records with host flag, Steam ID, `last_seen_s`, `left_day` (rule 8) | ✅ ADR-0012 (Accepted 2026-12-16) |
| TR-save-load-003 (provisional ID) | Saves only at wake-up, Turn & Burn and a quit request; none in the overnight or a load; queued-quit rules (rules 5–6) | ✅ ADR-0012 (Accepted 2026-12-16) |
| TR-save-load-004 (provisional ID) | Never half-written: write beside, read back, replace, one backup, checksum; ≤ 2 MB, ≤ 1 s, no Deck frame > 16.67 ms (rules 10–11, AC-25) | ✅ ADR-0012 (Accepted 2026-12-16) |
| TR-save-load-005 | Co-op: the host's save holds the session; guest records by Steam ID; absent records frozen, catch up once (rules 12–16, W-1) | ADR-0008 ⚠️ partial: catch-up is decided; the co-op half is ADR-0015's (Alpha) |
| TR-save-load-006 (provisional ID) | Guest record cap and least-recently-seen eviction (Formula 1, rule 18) | ✅ ADR-0012 (Accepted 2026-12-16) |
| TR-save-load-007 (provisional ID) | Play time counts running time with a 1 s per-frame cap, not when paused (Formula 2) | ✅ ADR-0012 (Accepted 2026-12-16) |
| TR-save-load-008 | A player record within 20 KB (AC-25), split per section | ADR-0008 ✅ |
| TR-save-load-009 | Load: upgrade old sections in order, keep unknown sections and ids, create missing sections from new-game values (rule 11) | ADR-0008 ✅ |

## Untraced Requirements

⚠️ 5 requirements in Save/Load have no Accepted ADR: TR-save-load-002, 003, 004, 006 and 007. Their stories will be written with no governing ADR, or Blocked on a Proposed one. Run `/architecture-decision` for ADR-0012 (save file format, atomic write and threading) before the first Vertical Slice Save/Load story. The MVP registry stories are fully covered.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/save-load.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
