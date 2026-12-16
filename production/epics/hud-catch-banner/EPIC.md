# Epic: HUD & Catch Banner

> **Layer**: Presentation
> **GDD**: design/gdd/hud-catch-banner.md
> **Architecture Module**: HUD & Catch Banner
> **Status**: Ready
> **Stories**: 12 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Weight text, FISH ON and hook-set formulas, config load check | Logic | Ready | ADR-0003 |
| 002 | Cash and stringer fades, and the "Head home" cue | Logic | Ready | ADR-0003 |
| 003 | One-line message queue and priorities | Logic | Ready | ADR-0003 |
| 004 | Banner queue, timeline and quip rotation | Logic | Ready | ADR-0003 |
| 005 | Catch banner content, stringer line and long names | Integration | Ready | ADR-0011, ADR-0003 |
| 006 | Midnight warnings, bed lines and banners through the overnight | Integration | Ready | ADR-0011, ADR-0003, ADR-0007 |
| 007 | Passive HUD: no calls into sources, no focus | Integration | Ready | ADR-0011, ADR-0005 |
| 008 | Line-state cues, context hide and pause behaviour | Integration | Ready | ADR-0011, ADR-0003, ADR-0005, ADR-0007 |
| 009 | Layout zones and UI scale | Integration | Ready | ADR-0011, ADR-0001 |
| 010 | Sober anchor: identical UI under any world effect, fixed positions | UI | Ready | ADR-0011, ADR-0001 |
| 011 | Greyscale legibility and every zone in use (evidence) | UI | Ready | ADR-0011 |
| 012 | HUD CPU budget check | Logic | Ready | ADR-0011 |

Left out: rule 18 (screen-reader announcements; no criterion until AccessKit live regions are verified on Godot 4.7) and the voiced quip (Vertical Slice, needs Audio). Stories 009 to 011 also wait on the UX spec for the HUD.

## Overview

HUD & Catch Banner is everything drawn over the world while the player plays: the Chill Meter and the Hunger / Munchies bar, cash, the stringer count, the fishing cues from the cast to the landing, the one-line messages, the two midnight warnings, and the catch banner, a "TV broadcast" lower-third announcing every landed fish. It draws and decides nothing about play; every number and event it shows is published by another system, and it owns layout, timing and queues only. It is the sober anchor of the art bible: crisp and in the same place at every Chill level. It draws at native resolution outside the world chain, uses `world_to_window` for world-anchored UI, and collects a landing's follow-on events in the same frame. Most of its work waits on ADR-0011, so its stories are Blocked until that ADR exists.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Event Hub and Interface Contracts | The events the HUD collects, including C5-02 and C5-03 (the catch rows) | HIGH (engine version; the APIs used are LOW) |
| ADR-0001: Rendering Pipeline | The native-resolution UI layer over the upscale; `world_to_window` | HIGH |
| ADR-0007: Scene Structure and Transitions | Covers sit above the HUD (`CanvasLayer` 100) | MEDIUM |
| ADR-0005: Input Actions, Contexts and Settings File | Glyph source and focus handling | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-hud-catch-banner-001 (provisional ID) | Meters, cash, stringer, fishing cues, one message line, warnings, catch banner; owns no gameplay value | ✅ ADR-0011 (Accepted 2026-12-16) |
| TR-hud-catch-banner-002 | Collects a landing's follow-on events in the same frame; hidden in Cutscene / Loading | ADR-0003 ✅ |
| TR-hud-catch-banner-003 (provisional ID) | Native-resolution UI layer outside the world chain; UI scale; world-anchored UI through `world_to_window` | ✅ ADR-0011 (Accepted 2026-12-16) |
| TR-hud-catch-banner-004 (provisional ID) | ≤ 0.5 ms CPU (AC-20) | ✅ ADR-0011 (Accepted 2026-12-16) |

## Untraced Requirements

TR-hud-catch-banner-001, 003 and 004, waiting on ADR-0011 (HUD and UI layer: CanvasLayer stack over the upscale, theme, UI scale Formula 5, `world_to_window`, focus handling, accessibility hooks). `architecture.md` marks it "before the first HUD story (loop milestone)".

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/hud-catch-banner.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
