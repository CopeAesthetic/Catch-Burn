# Epic: Retro Rendering

> **Layer**: Foundation
> **GDD**: design/gdd/retro-rendering.md
> **Architecture Module**: Retro Rendering (`RetroGrid`, `RetroFrame`, `RetroTint`, render config)
> **Status**: Ready
> **Stories**: 17 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Internal resolution (RetroGrid, Formula 1) | Logic | Ready | ADR-0001 |
| 002 | Frame chain, nearest upscale and the native UI layer | Visual/Feel | Ready | ADR-0001 |
| 003 | Sun direction and light keys over the day | Logic | Ready | ADR-0001 |
| 004 | Time-of-day look, overnight continuity and pinned menu time | Visual/Feel | Ready | ADR-0001 |
| 005 | Fog function and its load check | Logic | Ready | ADR-0001 |
| 006 | Land shader colour fidelity, textures and the project-settings scan | Logic | Ready | ADR-0001 |
| 007 | Vertex snap and wobble | Visual/Feel | Ready | ADR-0001 |
| 008 | Water shader and the shade wedges | Visual/Feel | Ready | ADR-0001 |
| 009 | Shade-gap check tool and region matching | Logic | Ready | ADR-0001 |
| 010 | Vibrance function and ramp | Logic | Ready | ADR-0001 |
| 011 | YAK LOCKED blur state and kernel | Logic | Ready | ADR-0001 |
| 012 | Brightness, 5-bit dither and the output functions | Logic | Ready | ADR-0001 |
| 013 | CRT filter over world and UI, and Brightness behind Settings | UI | Ready | ADR-0001 |
| 014 | Per-object tint (RetroTint) and the no-state check | Logic | Ready | ADR-0001 |
| 015 | Performance check and the fallback order | Logic | Ready (GPU half owed: min-spec PC) | ADR-0001 |
| 016 | Per-vertex local lights and the cap | Logic | Ready | ADR-0009 |
| 017 | Interior light-profile switch at the zone boundary | Visual/Feel | Ready | ADR-0010, ADR-0009 |

GDD acceptance criteria left out: AC-19 (two co-op peers' separate frames; Multiplayer, Alpha). AC-31's Steam Deck run waits for the Deck to become a target.

## Overview

Retro Rendering is the frame every visual system is drawn through. It renders the 3D world at a fixed 270-line internal resolution with per-vertex light that follows the clock, vertex snapping for the PS1 wobble and fixed-density fog, runs one world-only post pass (YAK LOCKED blur, Brightness, Chill vibrance, 5-bit ordered dithering), scales the result with nearest-neighbour pixels, draws the HUD over it at native resolution, and lays the optional CRT filter over the finished frame. It also draws the shade on the water from the shapes Shade Sweet Spots supplies. ADR-0001 is Accepted on the Mac interim run; the Windows GPU-time run and tint cost (conditions 1b and 2) are owed before outside testers.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Rendering Pipeline | The `SubViewport` chain: fixed frame order, `RetroGrid`, `RetroFrame`, `RetroTint`, render config; flat shade wedges on water only | HIGH |

## GDD Requirements

None of these ten has a registry ID yet, so every ID below is provisional.

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-retro-rendering-001 (provisional ID) | Fixed frame order: world → post → nearest upscale → native UI → optional CRT (rule 1) | ADR-0001 ✅ |
| TR-retro-rendering-002 (provisional ID) | 270-line world at an even integer width from the window (Formula 1), bars outside 4:3–21:9 | ADR-0001 ✅ |
| TR-retro-rendering-003 (provisional ID) | Per-vertex light, vertex snap, affine UVs, nearest textures; no shadows, glow, AA, AE, SS effects or HDR output (rules 3, 8, 9) | ADR-0001 ✅ |
| TR-retro-rendering-004 (provisional ID) | Fixed depth fog 32–180 m; light, tint and fog colour follow the clock (rule 4) | ADR-0001 ✅ |
| TR-retro-rendering-005 (provisional ID) | Flat hard-edged shade on water only, ≥ 3:1 against lit water at casting range at Brightness 0.8 with CRT on (rules 5–6, AC-12) | ADR-0001 ✅ |
| TR-retro-rendering-006 (provisional ID) | Vibrance and YAK LOCKED blur for the local player, at internal resolution (rule 7) | ADR-0001 ✅ |
| TR-retro-rendering-007 (provisional ID) | Per-object tint before fog, never on water or shade (rule 18, AC-33); no state, save or replication (rule 16) | ADR-0001 ✅ |
| TR-retro-rendering-008 (provisional ID) | Deck: p99 ≤ 16.67 ms; post + upscale + CRT ≤ 1.0 ms GPU (AC-31) | ADR-0001 ✅ (Windows acceptance run owed) |
| TR-retro-rendering-009 (provisional ID) | Interior light profile switched at the zone boundary (rule 13) | ✅ ADR-0010 (Accepted 2026-12-16) |
| TR-retro-rendering-010 (provisional ID) | Per-vertex local lights capped by `max_local_lights`, Deck fallback 4 → 2 (rules 3, 17) | ✅ ADR-0009 (Accepted 2026-12-16) |

## Untraced Requirements

⚠️ 2 requirements in Retro Rendering have no Accepted ADR: TR-retro-rendering-009 (ADR-0010, needed before the first shack interior story) and TR-retro-rendering-010 (ADR-0009, needed before any lit night scene or lamp). Their stories will be written with no governing ADR, or Blocked on a Proposed one. Run `/architecture-decision` for them first if they need a decision.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/retro-rendering.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
