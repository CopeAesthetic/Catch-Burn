# Epic: Event Hub

> **Layer**: Foundation
> **GDD**: none (an `architecture.md` module; see Overview)
> **Architecture Module**: Event Hub
> **Status**: Ready
> **Stories**: 8 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Dispatch verification probes (ADR-0003 items 1–5) | Logic | Ready | ADR-0003 |
| 002 | CatchResult plain-value record and dict round trip | Logic | Ready | ADR-0003 |
| 003 | EventHub signals and announce_* wrappers | Logic | Ready | ADR-0003 |
| 004 | Debug guards: closed-list reasons, re-entrancy, non-null CatchResult | Logic | Ready | ADR-0003 |
| 005 | Hub contract scans and listener arity check | Logic | Ready | ADR-0003 |
| 006 | Main builds EventHub at step 2 and injects it | Integration | Ready | ADR-0003, ADR-0002 |
| 007 | fish_landed listener order equals build order | Integration | Blocked (listener modules not built) | ADR-0003 |
| 008 | Midnight drift-off ends every line before overnight step 1 | Integration | Blocked (Casting, Bite Timing, Day/Night not built) | ADR-0003 |

## Overview

Event Hub is the Foundation module that holds nothing but the typed signal list. Every announcement in the game (`fish_landed`, `phase_changed`, `cash_changed` and the rest) is one typed signal with a past-tense name and a typed payload such as `CatchResult`, dispatched synchronously and in order. It also fixes which interactions are events and which stay direct calls, and carries the three machine-local Settings & Input signals, which are never replicated. It has no GDD of its own; ADR-0003 is its design record. It closes the carried Warnings C5-01 (`warning_raised`), S-10, C3-08, C5-02 and C5-03. ADR-0003 is the route for 35 requirements in other systems' epics, and those stay with their own epics.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Event Hub and Interface Contracts | One typed signal per announcement; payload types and owners; synchronous ordered dispatch; events vs direct calls; past-tense naming | HIGH (engine version; the APIs used are LOW; dispatch order NOT SOURCEABLE locally) |
| ADR-0002: Game Composition, Session and Game Time | The hub's position in the boot order | HIGH (engine version; the APIs used are LOW) |

## GDD Requirements

This module has no GDD, so it has no TR-IDs of its own.

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| (none) | No GDD requirements of its own | n/a |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of the governing ADRs (ADR-0003 verification items) verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
