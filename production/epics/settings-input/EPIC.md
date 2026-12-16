# Epic: Settings & Input

> **Layer**: Foundation
> **GDD**: design/gdd/settings-input.md
> **Architecture Module**: Settings & Input
> **Status**: Ready
> **Stories**: 24 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Action table check and InputMap fill | Logic | Ready | ADR-0005, ADR-0004 |
| 002 | Per-action state: edges, both families, one player | Logic | Ready | ADR-0005 |
| 003 | Stick response, trigger hysteresis and threshold checks | Logic | Ready | ADR-0005, ADR-0004 |
| 004 | Look: mouse and stick formulas, invert, swap sticks | Logic | Ready | ADR-0005 |
| 005 | Active device by event class | Logic | Ready | ADR-0005, ADR-0003 |
| 006 | Seven contexts and the transition table | Logic | Ready | ADR-0005, ADR-0003 |
| 007 | Leaving a context cancels holds | Logic | Ready | ADR-0005 |
| 008 | Menu navigation pulses and repeat | Logic | Ready | ADR-0005 |
| 009 | Two presses in one frame both delivered | Logic | Blocked (ADR-0005 has no press-count API) | ADR-0005 |
| 010 | Consumer formulas: UI scale, tangle assist, volume | Logic | Ready | ADR-0005, ADR-0004 |
| 011 | Setting values, defaults and setting_changed | Logic | Ready | ADR-0005, ADR-0003 |
| 012 | Settings file load: clamp, keep unknown keys, unreadable fallback | Logic | Ready | ADR-0005, ADR-0004 |
| 013 | Binding repair on load | Logic | Ready | ADR-0005 |
| 014 | Settings file write and quit-time save | Integration | Ready | ADR-0005, ADR-0002 |
| 015 | Solo pause: Settings, focus loss, gamepad disconnect | Integration | Ready | ADR-0005, ADR-0002 |
| 016 | Rebind capture | Logic | Ready | ADR-0005 |
| 017 | Conflicts and swap | Logic | Ready | ADR-0005 |
| 018 | Clear, no action left unbound, reset, fixed rows | Logic | Ready | ADR-0005 |
| 019 | Forced exits (rule 20) | Logic | Ready | ADR-0005 |
| 020 | Graphics apply and display confirmation countdown | Integration | Ready | ADR-0005 |
| 021 | Main wiring: step 3 action check, step 4 build, teardown | Integration | Ready | ADR-0002, ADR-0005 |
| 022 | Raw-device scan and frame budget | Integration | Ready | ADR-0005 |
| 023 | Settings screen: tabs, rows, ways in, back and close | UI | Ready | ADR-0011, ADR-0005 |
| 024 | Rebinding list screen | UI | Ready | ADR-0011, ADR-0005 |

GDD acceptance criteria left to other epics: AC-10, AC-39 (Flip Phone & FishMail, no epic yet); AC-16, AC-45, AC-50 integration part (Casting & Tangle); AC-40 (HUD & Catch Banner); AC-4 prompt screenshot (Interaction / HUD); AC-29, AC-43 (Multiplayer, Alpha).

## Overview

Settings & Input is the layer between the player's hands and every other system. It defines the named input actions with default bindings for keyboard and mouse and for gamepad, lets the player rebind every action except `menu`, `look` and the gamepad's `move` stick, and owns the one active input context, the Audio, Graphics and Controls menus, the accessibility options and the per-machine settings file that is never part of a save. No gameplay system reads a raw key or button; each asks whether an action was pressed, is held or was released. It also owns the solo pause (`game_time_paused`). The GDD's quick reference says Core; the architecture places it in Foundation because every system reads its actions.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0005: Input Actions, Contexts and Settings File | `InputMap` use and the action table; the context model and transitions including the dock-menu context; active-device detection under 4.7 device IDs; rebinding capture; the settings file and its clamps; focus under 4.6 dual focus | HIGH |
| ADR-0002: Game Composition, Session and Game Time | Solo pause `game_time_paused`; no pause in co-op | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | The three machine-local Settings & Input signals, never replicated | HIGH (engine version; the APIs used are LOW) |
| ADR-0004: Content Data Format | The `CLAMP` schema the settings file is checked against | HIGH (engine version) |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-settings-input-001 | Every input is a named action; no other system reads a device (rules 1–2) | ADR-0005 ✅ |
| TR-settings-input-002 | Two bindings per action per family; both families live; active device by threshold (rules 3–5, Formula 4) | ADR-0005 ✅ |
| TR-settings-input-003 | Exactly one input context; non-live actions dropped; leaving a context sends `cancelled` (rules 6–7) | ADR-0005 ✅ |
| TR-settings-input-004 | Rebinding: capture, conflict swap, no action left unbound, reset per family (rules 10–14) | ADR-0005 + ADR-0011 ✅ (logic in ADR-0005; screens in ADR-0011, Accepted 2026-12-16) |
| TR-settings-input-005 | One settings file per machine, never in a save; load clamps and validates (rules 15–16) | ADR-0005 ✅ |
| TR-settings-input-006 | Solo pause `game_time_paused` stops everything on game time; no pause in co-op (rule 17) | ADR-0002 ✅ |
| TR-settings-input-007 | Forced exits: overnight, scene load, Turn & Burn, quit request (rule 20) | ADR-0005 ✅ |
| TR-settings-input-008 | A dock-menu input context (C4-03; Inventory AC-19–21 wait on it) | ADR-0005 ✅ |
| TR-settings-input-009 | ≤ 0.1 ms per frame; an input reaches gameplay in the frame it arrives (AC-41) | ADR-0005 ✅ |
| TR-settings-input-010 | Graphics settings apply at run time; a display mode or window size change reverts after 10 s unless confirmed and is never written unconfirmed (rule 8) | ADR-0005 ✅ |

Open minor items from the 2026-12-15 review for the first stories to settle: I2 (`pressed()` and the live context), I3 (teardown and the quit-with-Settings-open save), I4 (the scope of "consumes the raw event").

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/settings-input.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
