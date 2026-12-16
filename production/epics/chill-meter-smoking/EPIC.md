# Epic: Chill Meter & Smoking

> **Layer**: Feature
> **GDD**: design/gdd/chill-meter-smoking.md
> **Architecture Module**: Chill Meter & Smoking
> **Status**: Ready
> **Stories**: 17 stories created (see the table below)

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Knob checks and the state/vibrance table | Logic | Ready | ADR-0004, ADR-0002 |
| 002 | A hit: gain, weed taken and strain in effect | Logic | Ready | ADR-0003 |
| 003 | Refusals and the hit gap | Logic | Ready | ADR-0003 |
| 004 | Choosing a kind with `strain_next` | Logic | Ready | ADR-0003 |
| 005 | The hit hold | Logic | Ready | ADR-0003 |
| 006 | The meter's drain and when it runs | Logic | Ready | ADR-0002 |
| 007 | The full window and YAK LOCKED | Logic | Ready | ADR-0002, ADR-0003 |
| 008 | YAK LOCK bonus: raised or withheld | Logic | Ready | ADR-0003 |
| 009 | YAK LOCK bonus: spent or cleared | Logic | Ready | ADR-0003 |
| 010 | Resets and no save section | Integration | Ready | ADR-0008, ADR-0003 |
| 011 | Per-player meters and shared hits | Logic | Ready | ADR-0002 |
| 012 | Meter serialised for a peer | Logic | Ready | ADR-0015 |
| 013 | Pillar 1 with Strains, Bite Timing and Fish Database | Integration | Ready | ADR-0003 |
| 014 | Hunger gate and Retro Rendering setters | Integration | Ready | ADR-0003, ADR-0001 |
| 015 | `strain_next` action delivery | Integration | Ready | ADR-0005 |
| 016 | YAK LOCKED screenshot | UI | Ready | ADR-0011, ADR-0001 |
| 017 | Four-meter frame budget on the Steam Deck | Logic | Blocked (Steam Deck is not a first-release target) | ADR-0002 |

All 34 GDD acceptance criteria are covered (AC-24 is the co-op wire form, Multiplayer/Alpha, held in Blocked story 012; AC-31 is Steam Deck-only, held in Blocked story 017 and needs an owner decision on a Mac/Windows measurement; no registry TR exists for either of those, nor for `strain_next`).

## Overview

Chill Meter & Smoking is the rule behind the `smoke` action and the meter it fills. While fishing, the player takes a hit of the chosen strain from the Cooler using the smoking item in the Tackle Box. Each hit uses a measured amount of weed and raises a 0 to 100 Chill Meter by an amount set by the strain's tier and the gear; the meter then drains back to Sober. It reads as five states (Sober, Chill, High, Stoned, Zonked), and one more hit at a full meter tips the player into YAK LOCKED, a funny 60 s overload that blurs the screen, speeds the needle and, on Top Shelf, earns a bonus cast. It is Pillar 1 as something the player does: strains decide which fish can bite and the Chill state decides how likely the rarer ones are. Per player, on game time; it drives the frame's vibrance and blur for the local player, saves nothing, and resets on `day_started`.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Game Composition, Session and Game Time | Per-player meter on game time; tick order, Hunger before Chill | HIGH (engine version; the APIs used are LOW) |
| ADR-0003: Event Hub and Interface Contracts | `smoked`, `yak_locked`, `yak_ended`, `smoke_refused`; the Chill state and the strain in effect; `can_smoke` | HIGH (engine version; the APIs used are LOW) |
| ADR-0001: Rendering Pipeline | The vibrance and blur setters on the frame | HIGH |
| ADR-0008: Save Section Registry and State Ownership | Saves nothing; resets on `day_started` | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-chill-meter-smoking-001 | Per-player meter on game time; five states; 60 s YAK LOCKED; re-arm below 50 | ADR-0002 ✅ |
| TR-chill-meter-smoking-002 | A hit takes weed from the Cooler; `can_smoke` from Hunger | ADR-0003 ✅ |
| TR-chill-meter-smoking-003 | Emits `smoked`, `yak_locked`, `yak_ended`, `smoke_refused`; publishes the Chill state and the strain in effect | ADR-0003 ✅ |
| TR-chill-meter-smoking-004 | Drives the frame's vibrance and blur for the local player | ADR-0001 ✅ (setters), ADR-0003 |
| TR-chill-meter-smoking-005 | Saves nothing; resets on `day_started` | ADR-0008 ✅ |
| TR-chill-meter-smoking-006 | ≤ 0.05 ms for four meters (AC-31) | ADR-0002 ⚠️ partial: the tick order is covered; the budget is neither stated nor tested |

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/chill-meter-smoking.md verified
- Logic and Integration stories have passing tests in the test root
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)

> **2026-12-16:** ADR-0009 to ADR-0015 accepted by the owner (as written); the stories that waited only on them are now Ready (each story's Status line says which ADR). Stories still Blocked name another reason.
