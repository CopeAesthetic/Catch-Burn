# Epic: Session & Composition

> **Layer**: Foundation
> **GDD**: none (an `architecture.md` module; see Overview)
> **Architecture Module**: Session & Composition (composition root `Main`, boot order)
> **Status**: Ready
> **Stories**: 9 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Session players, stream seeds and FNV-1a derivation | Logic | Ready | ADR-0002 |
| 002 | Session rng save section, exact 64-bit round trip | Logic | Ready | ADR-0002, ADR-0008 |
| 003 | Game time and named time stops | Logic | Ready | ADR-0002 |
| 004 | GameCommand and the request seam | Logic | Ready | ADR-0002, ADR-0003 |
| 005 | Main composition root, zero autoloads, ordered build | Integration | Ready | ADR-0002 |
| 006 | Main tick drivers (_process and _physics_process) | Integration | Ready | ADR-0002 |
| 007 | Main.shutdown and reverse-order teardown | Integration | Ready | ADR-0002 |
| 008 | Services bundle and the bind() entry point | Logic | Ready | ADR-0002 |
| 009 | Full MVP build order and boot tail | Integration | Blocked (other epics' modules not built) | ADR-0002, ADR-0007, ADR-0008 |

## Overview

Session & Composition is the Foundation module that answers the GDDs' two shared patterns: every interface already takes `player`, and the systems index says "no singleton state that can't be replicated". It owns the player list (`PlayerId`, local or remote, host flag), the host-authority seam (`request(command)`, which in solo runs at once), the named injectable random streams (catch dice, wait dice, audio), game time (`game_dt`) with the pause, and the composition root that builds every module in the documented boot order. It has no GDD of its own; ADR-0002 is its design record. It is the mechanism behind the 16 requirements that the baseline routes to ADR-0002 in other systems' epics, and those stay with their own epics.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | Composition root and boot order; at most one autoload; `PlayerId` and per-player keyed state; `request(command)` host seam, solo = host; named injectable random streams; `game_dt` and the pause | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | The `request` command contract and which calls stay direct | HIGH (engine version; the APIs used are LOW) |
| ADR-0008: Save Section Registry and State Ownership | `Main` registers the random-stream section (`rng_section()`, `restore_rng()`); Session never calls SaveRegistry | LOW |

## GDD Requirements

This module has no GDD, so it has no TR-IDs of its own.

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| (none) | No GDD requirements of its own | n/a |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of the governing ADRs (ADR-0002 verification items) verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
