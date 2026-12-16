# Epic: Scene Flow & Loading

> **Layer**: Foundation
> **GDD**: design/gdd/scene-flow-loading.md
> **Architecture Module**: Scene Flow
> **Status**: Ready
> **Stories**: 17 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Cover layer and fade alpha | UI | Ready | ADR-0007 |
| 002 | Transition phases, release and the Hold minimum | Logic | Ready | ADR-0007 |
| 003 | Context, time stop and dropped input | Logic | Ready | ADR-0007, ADR-0005 |
| 004 | First request wins and the forced overnight | Logic | Ready | ADR-0007, ADR-0003 |
| 005 | Hold watchdog and the Aborted outcome | Logic | Ready | ADR-0007 |
| 006 | Scene Flow knobs and fade-kind timing | Logic | Ready | ADR-0004, ADR-0007 |
| 007 | Area contract and area check | Logic | Ready | ADR-0007 |
| 008 | Area catalogue and the area save section | Logic | Ready | ADR-0007, ADR-0008 |
| 009 | Boot: build at step 8, load and bind the area, reveal | Integration | Ready | ADR-0007, ADR-0002 |
| 010 | Overnight through Scene Flow | Integration | Ready | ADR-0007 |
| 011 | Scene contract scans | Logic | Ready | ADR-0007 |
| 012 | Push-off and climb-out cutscene covers | Logic | Blocked (Vertical Slice scope) | ADR-0007 |
| 013 | Skip hold | Logic | Blocked (Vertical Slice scope) | ADR-0007, ADR-0005 |
| 014 | Load events and the Failed outcome | Logic | Ready | ADR-0013, ADR-0007 |
| 015 | Start (New Sesh) | Integration | Ready | ADR-0013, ADR-0012, ADR-0007 |
| 016 | Repack and the loading card | Integration | Ready | ADR-0013, ADR-0012, ADR-0007 |
| 017 | Back to the menu | Integration | Ready | ADR-0013, ADR-0007 |

GDD acceptance criteria left to other epics: AC-6, AC-7 (Player Controller); AC-26 (HUD & Catch Banner); AC-27 (ADR-0010, Retro Rendering); AC-28 (Multiplayer, Alpha); AC-14, AC-23, AC-38 (Pond & Area Travel, not designed). Stories 007–008 have no Scene Flow TR-ID (the area contract comes from ADR-0007 point 2). No epic owns the greybox home-and-pond scene ADR-0007 blocks.

## Overview

Scene Flow & Loading moves a player from one place to another and covers the move, so the player never sees a half-built level or a hard cut. It takes one kind of request, a transition, that names the kind, the owner and the target, and runs it per player as Cover, Hold, Reveal. The GDD's quick reference says Core; owner decision 2026-12-02 moved it to Foundation because Day, Night & Sleep asks it for the overnight transition. At MVP it is a fade-only stub (ADR-0007) so Day, Night & Sleep and Player Controller use the real contract instead of their own fades. Background loading is the Vertical Slice's work and waits on ADR-0013. It also owns the `area` world section (256 B).

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0007: Scene Structure and Transitions | Scene tree under the frame's world viewport; pond scene and markers; the transition contract (Cover/Hold/Reveal, `release()`); cover layers (`CanvasLayer` 100, CRT 110); the `area` bind | MEDIUM (loading is NOT SOURCEABLE) |
| ADR-0003: Event Hub and Interface Contracts | `load_started`, `load_finished`, `transition_finished` | HIGH (engine version; the APIs used are LOW) |
| ADR-0008: Save Section Registry and State Ownership | The `area` world section and `close_registration()` after the bind | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-scene-flow-loading-001 | One per-player contract `transition(kind, owner, target)`; Cover, Hold, Reveal; the owner calls `release()` (rules 1–3) | ADR-0007 ✅ |
| TR-scene-flow-loading-002 | Kinds: Start, Repack, Push-off, Climb-out, Back to menu, Overnight, Travel (rule 4) | ADR-0007 ✅ |
| TR-scene-flow-loading-003 | Placement only in Hold, as the owner's last act (rule 5) | ADR-0007 ✅ |
| TR-scene-flow-loading-004 | Context changes before input is read; game time stops in solo (rules 6–7) | ADR-0007 ✅ |
| TR-scene-flow-loading-005 | Skip a cutscene by holding `interact` for `skip_hold_s` (rule 8) | ADR-0007 ✅ (specified; built at the Vertical Slice) |
| TR-scene-flow-loading-006 (provisional ID) | Background level load; loading screen ≥ `load_min_s`; `hold_cap_s` failure; two scenes may coexist (rules 10, 14) | ✅ ADR-0013 (Accepted 2026-12-16) |
| TR-scene-flow-loading-007 | Every cover drawn in the UI layer above HUD and phone (rule 11) | ADR-0007 ✅ |
| TR-scene-flow-loading-008 | Emits `load_started`, `load_finished(kind, ok)`, `transition_finished(player, kind, ok)` | ADR-0007 ✅ (load events arrive with the load kinds in ADR-0013) |

## Untraced Requirements

⚠️ TR-scene-flow-loading-006 has no Accepted ADR. Its stories will be written with no governing ADR, or Blocked on a Proposed one. Run `/architecture-decision` for ADR-0013 before any Vertical Slice load story; the MVP fade-only stub does not need it.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/scene-flow-loading.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
