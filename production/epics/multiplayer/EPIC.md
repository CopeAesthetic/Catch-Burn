# Epic: Multiplayer

> **Layer**: Foundation
> **GDD**: design/gdd/multiplayer.md
> **Architecture Module**: Net Session
> **Status**: Built (retroactive epic, 2026-12-21)
> **Stories**: 8 stories (see the table below)

This epic was written after the code. Multiplayer was built in the full-game run
(production/build-plan-full-game.md) before an epic existed. The design audit of 2026-12-21
found the gap. Each story names the slice that was built and the evidence on file. A story moves
to Done only through `/story-done` with the owner's sign-off. "Built, awaiting /story-done"
means that the code and its evidence exist, and that nobody has checked them against the GDD's
criteria one by one yet.

## Stories

| # | Story | Type | Status | Evidence |
|---|-------|------|--------|----------|
| 001 | Net rules: Formulas 1-4 and 6-9, join checks, free slots | Logic | Built, awaiting /story-done | tests/unit/multiplayer/net_rules_test.gd |
| 002 | Host, join, close, Send home, Bounce, host end (ENet) | Integration | Built, awaiting /story-done | tests/integration/coop/coop_host_capture.gd + coop_guest.gd (36 checks) |
| 003 | State, remote bodies, bumps and soft capsize | Integration | Built, awaiting /story-done | coop capture |
| 004 | Passing a joint, Give, guest records, party travel | Integration | Built, awaiting /story-done | coop capture |
| 005 | GodotSteam: SteamPlatform and the NetTransport factory | Logic | Built, awaiting /story-done | tests/unit/multiplayer/steam_platform_test.gd; docs/engine-reference/godotsteam/VERSION.md |
| 006 | ADR-0015 spike items 2, 3 (RPCs), 4, 5, 7, 8 on macOS and Windows | Integration | Blocked | BLOCKED: needs two Steam accounts and a Windows machine (owner) |
| 007 | Steam lobbies: host_with_lobby / connect_to_lobby, invites | Integration | Blocked | BLOCKED on the spike story |
| 008 | Jordan's page and co-op HUD (UI evidence) | UI | Built, awaiting /story-done | production/qa/evidence/coop-2026-12-21/ |

## Overview

Co-op for 2-4 players: hosting, joining, codes, roster, state at 20 Hz, kayak bumps and soft capsize, passing a joint, Give, guest records, party travel, Jordan's page; the transport factory over GodotSteam. Built in build-plan B6 (`src/multiplayer/`) plus the GodotSteam start (2026-12-21).

## Governing ADRs

ADR-0015 (transport and replication), ADR-0008, ADR-0012

## GDD Acceptance Criteria in scope

51 criteria (AC-1 to AC-51, in groups by rule; the [Steam] ones are manual two-machine runs on real accounts and wait on story 006). Each story's `/story-done` lists the ones it closes. The criteria
that no automated check covers yet are in production/qa/ac-sweep-2026-12-21.md.

## Known gaps

Each machine simulates its own player (ADR-0015 point 3 departure, owner question open); co-op bed count (Day/Night Formula 4) not wired; no voice or shouts.

## Definition of Done

- Every story closed with `/story-done`
- Every acceptance criterion of design/gdd/multiplayer.md verified
- Logic and Integration stories have passing tests in the test root
- UI and Visual stories have retained screenshots in `production/qa/evidence/` (and a lead sign-off for Visual)
