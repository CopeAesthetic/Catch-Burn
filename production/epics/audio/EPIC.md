# Epic: Audio

> **Layer**: Presentation
> **GDD**: design/gdd/audio.md
> **Architecture Module**: Audio
> **Status**: Ready
> **Stories**: 12 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Bus tree, duck math and config check | Logic | Ready | ADR-0014 |
| 002 | Voice duck envelope and moment ducks | Integration | Ready | ADR-0014 |
| 003 | Cue table, event dispatch and variant picks | Logic | Ready | ADR-0014 |
| 004 | Voice pool, priority and gap limits | Logic | Ready | ADR-0014 |
| 005 | Ambience spot sounds, gaps and placement | Integration | Ready | ADR-0014 |
| 006 | Ambience beds and phase crossfade | Logic | Ready | ADR-0014 |
| 007 | Area music, menu and intro music | Integration | Ready | ADR-0014 |
| 008 | Cover audio: cover duck, Repack bed and Reveal start | Integration | Ready | ADR-0014, ADR-0013 |
| 009 | Overnight beds and cover cues (sleep, wake, blackout) | Integration | Ready | ADR-0014 |
| 010 | Announcer voice on the catch banner | Integration | Ready | ADR-0014 |
| 011 | YAK LOCKED muffle and refusal cue level check | Logic | Ready | ADR-0014 |
| 012 | Pause, focus mute and slider preview limit | Integration | Ready | ADR-0014 |

Review: QL-STORY-READY skipped — Lean mode. All 12 are Blocked: every Audio requirement routes through ADR-0014 (Proposed).

GDD acceptance criteria left to other epics or later: AC-34 (waits on Pond & Area Travel), AC-35 (waits on Multiplayer, Alpha) and the co-op run of AC-30 (Alpha). AC-1 to AC-38 are otherwise each covered by exactly one story.

## Overview

Audio is everything the player hears: the pond's ambience for each area and time of day, the effects other systems' events ask for, the voiced catch-banner lines, the phone and UI sounds, and the mix that keeps them in their places (Vertical Slice priority). It owns the six buses that Settings & Input's volume sliders drive. It turns the events that fifteen other systems already emit into sounds; those systems never play sound themselves. Cues use a seedable audio random stream from Session & Composition, cover audio follows Scene Flow's transitions, and the mix ducks for covers, voice and FISH ON. Most of its requirements wait on ADR-0014 (audio buses and cue routing), needed before the first Audio story.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Event Hub and Interface Contracts | The events cues are built from | HIGH (engine version; the APIs used are LOW) |
| ADR-0002: Game Composition, Session and Game Time | The seedable audio random stream | HIGH (engine version; the APIs used are LOW) |
| ADR-0007: Scene Structure and Transitions | Cover audio from Scene Flow's transitions | MEDIUM |
| ADR-0005: Input Actions, Contexts and Settings File | Volume settings | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-audio-001 (provisional ID) | Six buses with Settings volumes; mute when unfocused | ✅ ADR-0014 (Accepted 2026-12-16) |
| TR-audio-002 | Cues from other systems' events; a seedable random stream | ADR-0003 ✅ |
| TR-audio-003 (provisional ID) | Ambience by time of day; area music; announcer voice; ducking for covers, voice and FISH ON; YAK LOCKED muffle | ✅ ADR-0014 (Accepted 2026-12-16) |
| TR-audio-004 (provisional ID) | Cover audio from Scene Flow's transitions | ✅ ADR-0014 (Accepted 2026-12-16) |

## Untraced Requirements

TR-audio-001, 003 and 004, waiting on ADR-0014 (audio buses and cue routing), needed before the first Audio story.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/audio.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
