# Epic: Main Menu & Intro

> **Layer**: Presentation
> **GDD**: design/gdd/main-menu-intro.md
> **Architecture Module**: Main Menu & Intro
> **Status**: Ready
> **Stories**: 14 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Intro card timing and file bounds | Logic | Ready | ADR-0007, ADR-0004 |
| 002 | Intro file bake, structural check and missing-file fallbacks | Logic | Ready | ADR-0007, ADR-0004 |
| 003 | Intro skip by holding interact, and the skip prompt | Logic | Ready | ADR-0011 |
| 004 | Title items, default highlight and Quit | Logic | Ready | ADR-0011 |
| 005 | Title launch fade, input context, back behaviour and Settings icon | UI | Ready | ADR-0011 |
| 006 | Notice line and return to the title | Logic | Ready | ADR-0011, ADR-0013, ADR-0012 |
| 007 | New Sesh slot list and default highlight | Logic | Ready | ADR-0012, ADR-0011 |
| 008 | Replace and Delete confirmation dialogs | Logic | Ready | ADR-0012, ADR-0011 |
| 009 | Start a new game: intro, set-up, first save and quit during the intro | Integration | Ready | ADR-0013, ADR-0012 |
| 010 | Start failure: late level failure and a missing entry point | Integration | Ready | ADR-0013, ADR-0012 |
| 011 | Repack list and loading a save | UI | Ready | ADR-0013, ADR-0012, ADR-0011 |
| 012 | Help and Credits screens | UI | Ready | ADR-0011 |
| 013 | Title diorama light, Plate fallback and intro card framing | Visual/Feel | Ready | ADR-0013, ADR-0011 |
| 014 | Maximum UI scale, input response and UI evidence set | UI | Ready | ADR-0011 |

Review: QL-STORY-READY skipped — Lean mode. Stories 001 and 002 are Ready because ADR-0007 and ADR-0004 are Accepted and they touch no Proposed ADR; the other 12 are Blocked on ADR-0011, ADR-0012 or ADR-0013 (Proposed).

GDD acceptance criteria left to other epics or later: the shown case of AC-20 (Join a friend, Multiplayer, Alpha) and the Weather Report half of AC-17 (Flip Phone & FishMail). AC-1 to AC-36 are otherwise each covered by exactly one story.

## Overview

Main Menu & Intro is the game's front door (Vertical Slice priority). It owns the title screen the game opens on, the screens behind its items (the slot lists for New Sesh and Repack, Help, Credits) and the placeholder intro that plays at the start of every new game: a few still cards with captions, skippable by holding `interact`. It owns what the player sees and chooses before play begins, not the save, the transition or the settings: Save/Load owns the slots, Scene Flow owns the covers and the load, and Settings & Input owns the Settings screen. No save is replaced or deleted without a confirmation, and a failed load comes back here with "Your save is untouched". All three of its requirements wait on ADRs that are not written yet (ADR-0011, 0012 and 0013), so this epic cannot start before them.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0007: Scene Structure and Transitions | The Start and Repack transitions; the intro as Start's skippable cover | MEDIUM |
| ADR-0005: Input Actions, Contexts and Settings File | The menu input context; the Settings screen | HIGH |
| ADR-0008: Save Section Registry and State Ownership | `new_game()` | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-main-menu-intro-001 (provisional ID) | Title at pinned dusk; New Sesh slots, Repack, Delete, Help, Credits, Settings, Quit | ✅ ADR-0011 (Accepted 2026-12-16) |
| TR-main-menu-intro-002 (provisional ID) | Asks Scene Flow for Start and Repack; the intro is Start's skippable cover | ✅ ADR-0013 (Accepted 2026-12-16) |
| TR-main-menu-intro-003 (provisional ID) | Shows slot summaries and Damaged and newer-version states | ✅ ADR-0012 (Accepted 2026-12-16) |

## Untraced Requirements

All three, waiting on ADR-0011 (HUD and UI layer), ADR-0013 (background loading) and ADR-0012 (save file format). Its stories will be written with no governing ADR, or Blocked on a Proposed one.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/main-menu-intro.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
