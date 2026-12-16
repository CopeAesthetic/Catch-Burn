# Epic: Shade Sweet Spots

> **Layer**: Core
> **GDD**: design/gdd/shade-sweet-spots.md
> **Architecture Module**: Shade Sweet Spots
> **Status**: Ready
> **Stories**: 11 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Wedge geometry and caster load checks (Formula 1) | Logic | Ready | ADR-0003 |
| 002 | The shade test, water and the outline (Formula 2) | Logic | Ready | ADR-0003, ADR-0007 |
| 003 | No shade at night, the stopped clock and smooth movement | Logic | Ready | ADR-0003 |
| 004 | Tested once at landing; the answer is held | Integration | Ready | ADR-0003 |
| 005 | The same shade for every peer | Logic | Ready | ADR-0002 |
| 006 | Pond coverage and caster budget checks (Formula 3) | Integration | Ready | ADR-0007 |
| 007 | Config knobs and their ranges | Logic | Ready | ADR-0004 |
| 008 | Wedge quads handed to the frame | Integration | Ready | ADR-0001 |
| 009 | Drawn shade matches the test (screenshots) | Visual/Feel | Ready | ADR-0001 |
| 010 | Performance budget with 128 casters | Logic | Ready | ADR-0001 |
| 011 | Main wiring at step 10 | Integration | Ready | ADR-0002, ADR-0007 |

All 17 GDD acceptance criteria land in one story each (AC-1..3: 001; AC-4, 5, 17: 002; AC-6, 8, 15: 003; AC-7, 11: 004; AC-9: 005; AC-10, 16: 006; AC-12, 13: 009; AC-14: 010). Stories 008 and 011 carry criteria derived from ADR-0001 and ADR-0002; story 008's and 009's requirement is `TR-shade-sweet-spots-???` because the epic's `-003` is provisional and not in the registry. AC-14 names a Steam Deck in the GDD; story 010 runs it on min-spec Mac and Windows hardware per the 2026-12-14 platform decision. The networked half of rule 10 is left to Multiplayer (Alpha).

## Overview

Shade Sweet Spots is the game's one spatial decision. Trees, brush and the dock on each pond's bank are placed by level design as shade casters; at any time of day each throws a dark wedge across the water, pointing away from the sun that Retro Rendering moves across the sky. Water under a wedge is a sweet spot where a line gets a faster bite; Bite Timing owns how much faster. The module is pure maths: the wedges are a pure function of the casters, `pond_north_deg` and the clock, and it exposes `is_water`, `in_shade` and `sun_direction` while handing the wedge quads to the frame. There are no sweet spots at night, and every peer sees the same shade.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Event Hub and Interface Contracts | The `is_water`, `in_shade`, `sun_direction` interface | HIGH (engine version; the APIs used are LOW) |
| ADR-0002: Game Composition, Session and Game Time | Same shade for every peer; the host's `in_shade` counts | HIGH (engine version; the APIs used are LOW) |
| ADR-0001: Rendering Pipeline | Wedge quads handed to the frame each frame, up to `max_casters` | HIGH |
| ADR-0007: Scene Structure and Transitions | Caster markers in the pond scene | MEDIUM |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-shade-sweet-spots-001 | Wedges are a pure function of casters, `pond_north_deg` and the clock; `is_water`, `in_shade` | ADR-0003 ⚠️ partial: the calls are routed; the pure-function contract is not stated |
| TR-shade-sweet-spots-002 | No sweet spots at night | ADR-0003 ⚠️ partial: not stated |
| TR-shade-sweet-spots-003 (provisional ID) | Wedge quads handed to the frame each frame, up to `max_casters` (rule 3) | ADR-0001 ✅ |
| TR-shade-sweet-spots-004 | Same shade for every peer; the host's `in_shade` counts (rule 10) | ADR-0002 ✅ |
| TR-shade-sweet-spots-005 | ≤ 0.2 ms with 128 casters and 100 tests a frame (AC-14) | ❌ No ADR (a budget with no architectural content; a first-story acceptance criterion measured against the 16.67 ms frame) |

## Untraced Requirements

TR-shade-sweet-spots-005, by design: `architecture.md` sends it to the first story as an acceptance criterion.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/shade-sweet-spots.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
