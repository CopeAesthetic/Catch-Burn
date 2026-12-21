# Epic: Deliveries & Drop Box

> **Layer**: Feature
> **GDD**: design/gdd/deliveries-drop-box.md
> **Architecture Module**: Deliveries & Drop Box (also owns the MVP dock-order stand-in screen)
> **Status**: Ready
> **Stories**: 11 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Drop catches in the box and take them back | Logic | Ready | ADR-0002, ADR-0003 |
| 002 | The box through step 1 and a blackout | Integration | Ready | ADR-0007, ADR-0003 |
| 003 | Step 2, the payout | Integration | Ready | ADR-0003 |
| 004 | Step 3, arrivals and refunds | Integration | Ready | ADR-0003 |
| 005 | Place and cancel strain orders | Integration | Ready | ADR-0003 |
| 006 | Collect all | Integration | Ready | ADR-0003 |
| 007 | Gear and food lines; each player sees only their own | Integration | Ready | ADR-0002, ADR-0003 |
| 008 | Drop Box and dock stand interactables | Integration | Ready | ADR-0007, ADR-0003 |
| 009 | Deliveries save section and its 100 KB budget | Integration | Ready | ADR-0008 |
| 010 | Conservation of cash and items; the 250 ms budget | Logic | Ready | ADR-0007 |
| 011 | Box screens and the dock stand-in screen | UI | Ready | ADR-0011 |

GDD acceptance criteria left to other epics: none in scope. Rule 15 (the Flip Phone replacing the stand) has no criterion until the Vertical Slice; Shop (Jane), Pond & Area Travel and Multiplayer behaviour (per-area boxes, a guest rejoining; ADR-0015) are tested with fakes only. Economy story 010 shares story 011's screen.

## Overview

Deliveries & Drop Box is the shack's mailbox and the place where fish, cash and weed change hands overnight. The Drop Box takes the catches a player puts in it and has Jimmy buy them while the player sleeps; it also holds every player's pending orders from The Guy and delivers them the same night. In the morning the player opens the box and takes everything with one press. It is one world section keyed by player and run by the host, with overnight handlers in steps 2 and 3 (payout through Economy, then arrivals; absent guests are still credited). At MVP it also owns the stand-in screen on the dock where the player buys from The Guy and Quick Sells, until the Flip Phone replaces it in the Vertical Slice. That screen waits on ADR-0011.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | One Drop Box world section keyed by player, run by the host | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | Overnight steps 2 and 3; `item_received`; the payout through Economy | HIGH (engine version; the APIs used are LOW) |
| ADR-0007: Scene Structure and Transitions | The overnight slot and the transition's time budget | MEDIUM |
| ADR-0008: Save Section Registry and State Ownership | The world section within 100 KB; the owner fixes an overrun | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-deliveries-drop-box-001 | One Drop Box world section keyed by player, run by the host | ADR-0002 ✅ |
| TR-deliveries-drop-box-002 | Overnight steps 2 and 3: payout through Economy, arrivals; absent guests still credited | ADR-0003 ✅ |
| TR-deliveries-drop-box-003 (provisional ID) | The MVP dock stand-in screen for The Guy and Quick Sell | ✅ ADR-0011 (Accepted 2026-12-16) |
| TR-deliveries-drop-box-004 | ≤ 250 ms of the overnight with 200 catches and 50 lines (AC-20) | ADR-0007 ⚠️ partial: neither ADR states the budget; it is a first-story acceptance criterion |
| TR-deliveries-drop-box-005 | World section within 100 KB, owner fixes overrun | ADR-0008 ✅ |

## Untraced Requirements

TR-deliveries-drop-box-003, waiting on ADR-0011 (HUD and UI layer). The dock screen stories will block until it exists.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/deliveries-drop-box.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
