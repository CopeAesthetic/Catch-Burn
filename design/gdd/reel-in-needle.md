# Reel-in Needle

> **Status**: Approved 2026-11-23 (third `/design-review`, lean: APPROVED, 0 blocking, 6 recommended open; log: `design/gdd/reviews/reel-in-needle-review-log.md`). Earlier: designed 2026-11-23 (lean, guided); first `/design-review` 2026-11-23 NEEDS REVISION (3 blocking, fixed the same day); second 2026-11-23 NEEDS REVISION (1 blocking and 9 recommended, all revised the same day). 2026-11-30: status line updated (Technical Setup gate, Concern 2); "minimum text size" reference dropped (owner decision, cross-GDD review C4-02); no rule changed
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode (not an approval)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-30
> **Last Verified**: 2026-11-23
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); the concept's Mastery goal ("landing a Legendary on a faster needle")

## Summary

Reel-in Needle is the fight after the hook-set: a needle sweeps a gauge and each press of `fish` stops it, with blue +3 pulls, green +1 and a miss −1, until the fish is landed or falls below 0 and escapes. Rarity sets the speed, the zone widths and the pulls needed; gear loosens the speed and the zones by a bit more than one rarity step at most (and adds spare misses), and YAK LOCKED makes it 1.25× faster. It is where the loop's skill lives and the concept's Mastery goal (a Legendary on a faster needle), while a lost fish costs one cast and nothing else (Pillar 2).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Bite Timing; Fish Database & Spawn Tables; Gear & Item Database; Settings & Input` (soft: Chill Meter & Smoking; Day, Night & Sleep)

## Overview

Reel-in Needle is the fight: the third beat of every catch, after the cast and the bite. Once Bite Timing reports the hook set (`fish_hooked`), a needle sweeps back and forth across a gauge with a green zone and a smaller blue zone on it, and each press of `fish` stops it. Stopping on blue pulls the fish 3 closer, green 1, anything else lets it pull 1 away; reach the pulls the fish needs and it is landed, fall below 0 and it escapes. After each stop the zones move and the needle gets a little faster. The fish's rarity, set by the Fish Database at the bite, decides how fast the needle runs, how wide the zones are and how many pulls it takes; the player's gear (rod, line) loosens the speed and the zones and can add spare misses (it never changes the pulls needed, rule 13), and YAK LOCKED makes the needle faster. When the fight ends, this system announces the landing to the Fishing Log and the stringer and tells Bite Timing how the catch ended.

It is where the loop's skill lives (systems index: "the owner played it in the sketch and said it felt great") and the game's one real test of hands: the hook-set checks that you are watching, the needle checks that you can time it. It serves the concept's Mastery goal, landing a Legendary on a faster needle, while keeping Pillar 2: a lost fish costs one cast and nothing else, a miss is a step back rather than a fail state, and the player always has at least one miss to spare. Without it there would be no fight at all, no reason for rarer fish to feel rarer in the hand, and nothing for rods and lines to improve.

## Detailed Design

### Core Rules

*`game-designer`, `ux-designer` and `gameplay-programmer` not consulted — Lean mode. Review manually before production.*

Four owner decisions were made on 2026-11-23 and are marked in the rules: junk plays a short, easy fight; YAK LOCKED makes the needle faster, read once at the hook-set; a trophy needs more pulls; and difficulty does not rise between ponds at the MVP (Open Questions). The motion model is the browser sketch's, which the owner played and liked: a needle that bounces end to end, zones that move after every stop, a short pause after each stop, and a needle that gets a little faster each time. Every number is a starting value from the brief and the sketch, untuned, with its range in Formulas.

**Starting the fight**

1. **A fight starts when Bite Timing reports the hook set.** `fish_hooked(player, catch_result)` (Bite Timing rules 8 and 9) starts it in that step. The press that set the hook is consumed by Bite Timing: this system counts only `fish` presses that arrive after `fish_hooked`, so the hook-set press is never also the first stop (Bite Timing AC-29). Each player has at most one fight (rule 16).
2. **Everything about the fight is fixed when it starts and never changes**, except the speed-up after each stop (rule 6). In the step `fish_hooked` arrives, this system:
   - takes the **class** from the catch result: the rarity (Common 0 to Lost Legend 5) for a fish, or **junk** (rule 12);
   - reads `yak_locked(player)` from Chill Meter & Smoking once (rule 11);
   - asks Gear & Item Database for the player's resolved `needle_speed`, `green_zone`, `blue_zone` and `line_forgiveness`, with this system's bases for the class (Gear Formula 1; this doc's Formula 1);
   - works out the **pulls needed** from the class, plus `trophy_pulls` if the catch result's trophy flag is set, except for junk and a Lost Legend, whose flag is ignored (owner decision 2026-11-23; Formula 2; Fish Database rule 7);
   - sets **pulls** to `pulls_start` (1) and **spare misses** to the resolved `line_forgiveness`;
   - places the zones (rule 4) and puts the needle at the left end of the gauge, moving right.

   Nothing that happens during the fight changes these: not a hit, not YAK LOCKED starting or ending, not the sun, not a change of gear (gear cannot be changed mid-fight anyway).
3. **The needle sweeps on game time.** The gauge runs from 0 (left) to 1 (right). The needle moves at its current speed in sweeps per second (one sweep is end to end) and bounces off each end. It stops while `game_time_paused` is true (Settings & Input rule 17, the solo pause; Settings' edge case allows opening Settings mid-fight, with no penalty) and resumes from the same place and direction. In co-op, game time never pauses.
4. **The zones.** The gauge carries one green zone and one smaller blue zone, each a share of the gauge's width (Formula 1). They never overlap, and a gap of at least `zone_gap` separates them. Where they sit is drawn from the player's own **needle dice**, a random stream per player, separate from Bite Timing's wait dice and the Fish Database's catch dice (a test passes a fixed seed for each); Formula 3 defines the draw. They are placed when the fight starts and again each time the pause after a stop ends (rule 6); a deciding stop ends the fight and places nothing. One player's fight never changes where another's zones sit.

**Stopping the needle**

5. **Each new `fish` press stops the needle where it is and scores the stop.** Only a press counts: holding `fish` does nothing, and Hold mode's extra presses belong to Casting's tangle, never to the needle (Settings & Input Formula 6). The stop is scored against everything the needle passed over during the step of the press, so a fast needle can never jump over a zone (owner decision 2026-11-23; Formula 4), and the needle is drawn stopped inside the zone it scored:
   - **the needle touched the blue zone** (edges included): pulls + `pulls_blue` (3);
   - **otherwise it touched the green zone** (edges included): pulls + `pulls_green` (1);
   - **otherwise, a miss**: if a spare miss is left, one is used up and pulls do not change ("the line held"); if none is left, pulls − `pulls_miss` (1).

   The stop is published as `needle_stopped(player, result, pulls, pulls_needed)`, with `result` one of `blue`, `green`, `held` or `miss`, for the HUD and Audio.
6. **A stop that decides the fight ends it at once**, in the step of the press:
   - **pulls below 0** → the fish escapes: the fight ends as `lost` (rule 9);
   - **pulls at or above the pulls needed** → the fish is landed: the fight ends as `landed` (rule 8).

   The needle stays drawn where it stopped while the HUD plays the result, but nothing is left to decide, so a capsize or the midnight cut-off a moment later can never take a fish already won (Pillar 2). **Any other stop holds the needle still for `stop_pause_s` (0.4 s)**, so the player sees where it stopped. Presses during the pause are ignored, not buffered, so mashing never queues stops. When the pause ends, the zones are placed again (rule 4), the speed is multiplied by 1 + `needle_ramp` (5%), never past `ramp_max_mult` (2×) the fight's starting speed (owner decision 2026-11-23; Formula 2), and the needle moves on from the point it is drawn at, in the direction it was going. A scoring stop sets the needle's position to that drawn point (Formula 4), so it never jumps when it moves on.
7. **There is no clock on the fish.** A fish never escapes because time passes: only misses lose it, and a player may watch the needle as long as they like before pressing. The fight ends only through rules 8 to 10.

**Ending the fight**

8. **Landed.** In the step of the stop that reaches the pulls needed, this system emits, in this order:
   1. `needle_stopped(player, result, pulls, pulls_needed)` for the deciding stop (rule 5), for the HUD and Audio;
   2. `fish_landed(player, catch_result)`: Fishing Log & Unc logs it (its rule 3; it ignores junk) and Inventory & Storage puts it on the stringer (its rule 3; a Lost Legend never goes on it);
   3. `catch_resolved(player, landed)` to Bite Timing, which ends the catch, lowers `catch_in_progress` and sends any landed-only bonus report (Bite Timing rules 10 and 11).

   The landing is announced before the catch ends, so every system that hears `fish_landed` has the catch before Bite Timing reports a bonus flag as spent.
9. **Lost.** In the step of the stop that takes pulls below 0, this system emits `needle_stopped` for that stop, then `fish_escaped(player)` for the HUD and Audio ("It got away."), then `catch_resolved(player, lost)` to Bite Timing. Nothing else is lost: no gear, no bait, no money (Pillar 2). A bonus flag on the catch stays raised for the next bite (Bite Timing rule 11).
10. **Cancelled.** `catch_cancelled(player)` from Bite Timing (sent when `line_lost` ends a Hooked catch: a capsize, the midnight drift-off or blackout, a scene load; Bite Timing rule 12) closes the gauge at once, in any state. Nothing is emitted: no `fish_landed`, no `fish_escaped`, no `catch_resolved` (Bite Timing has already ended the catch).

**Modifiers**

11. **YAK LOCKED makes the needle faster** (owner decision 2026-11-23; answers Chill Meter & Smoking Open Question 3). If `yak_locked(player)` is true when the fight starts, the starting speed is multiplied by `yak_speed_mult` (1.25) for the whole fight (Formula 1). A YAK LOCKED that starts after the hook-set does not touch this fight, and one that ends mid-fight does not ease it. Zones and pulls are unchanged. YAK LOCKED's blur falls on the world only, and the gauge stays crisp (art bible, Vibrance rule 1), so on the needle the speed is all of "tougher". No other Chill state touches the needle.
12. **Junk plays a short, easy fight** (owner decision 2026-11-23; the sketch's). Junk uses the Common zones and `junk_pulls` (2) pulls needed, at `junk_speed_mult` (0.8) of the Common speed. Gear and YAK LOCKED apply to it as to a fish. Junk has no trophy flag. A landed junk catch is announced with `fish_landed` like a fish.
13. **Gear loosens the fight through four stat keys only** (Gear & Item Database's stat table): `needle_speed` (slower is easier), `green_zone` and `blue_zone` (wider is easier), and `line_forgiveness` (spare misses). Gear never changes the pulls needed, `pulls_start` or the scoring. Each key's per-key limits are in Formula 1 (cross-GDD review D-04). **This steps away from the brief and the concept**, which say gear modifies "all of" speed, zones and pulls required: the owner chose on 2026-11-23 (re-review) that spare misses (`line_forgiveness`, already in Gear) take the place of cheaper pulls, so a fish's pulls needed depend on the fish alone.

**Limits**

14. **What this system does not do.** It never changes what was caught, its rarity, weight or trophy flag, and never decides when a bite happens. It reads no Chill state other than `yak_locked`, nothing from Hunger, Munchies & Drunk, money or the time of day, and difficulty does not rise between ponds or areas at the MVP (Open Questions). It does not own `catch_in_progress`: Bite Timing raises it at FISH ON and lowers it when the catch ends (Day, Night & Sleep rule 6). There is no line tension, no stamina and no reeling-in by holding (Anti-pillar: not a simulation).
15. **What the player sees.** The needle shows the fish's rarity by feel: a Legendary is visibly faster with smaller zones. That is intended (the brief: "rarer fish = faster needle") and Bite Timing accepts the consequence that a player can let a bonus fish go to reroll it (Bite Timing Edge Cases).
16. **One fight per player.** A `fish_hooked` for a player who already has a fight is ignored and a debug build logs it; the same for `catch_cancelled` with no fight. This system never moves state on a stale message.
17. **Co-op** (provisional until Multiplayer is designed). Each player has their own fight, gauge, needle-dice stream and outcome. The host runs every fight and places every zone; how a guest's stop is timed against network delay is Multiplayer's to settle (Bite Timing Open Question 2 asks the same of the hook-set).

### States and Transitions

The state is per player.

| State | Meaning | `fish` here means |
|---|---|---|
| **Idle** | No fight. The line is Casting's or Bite Timing's | Nothing to this system |
| **Fighting** | The needle is sweeping | Stop the needle (rule 5) |
| **Settling** | The needle is held after a stop, for `stop_pause_s` | Nothing: ignored, not buffered (rule 6) |

| From | To | Trigger |
|---|---|---|
| Idle | Fighting | `fish_hooked(player, catch_result)` (rule 1) |
| Fighting | Settling | A new `fish` press that leaves pulls from 0 up to one below the pulls needed (rule 6) |
| Fighting | Idle | A new `fish` press that takes pulls below 0 (`lost`, rule 9) or to the pulls needed or more (`landed`, rule 8) |
| Settling | Fighting | `stop_pause_s` has passed (rule 6) |
| Fighting or Settling | Idle | `catch_cancelled(player)` (rule 10) |

While the solo pause is on, the needle and the pause timer both stop (rule 3).

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns the line between them |
|---|---|---|---|
| Bite Timing (Approved) | `fish_hooked(player, catch_result)`; `catch_cancelled(player)` | `catch_resolved(player, landed or lost)` | Bite Timing owns the bite, the hook-set and ending the catch; this system owns the fight |
| Fish Database & Spawn Tables (Approved) | The catch result's kind, rarity and trophy flag (carried by `fish_hooked`; this system never calls the Fish Database) | — | Fish Database owns what was caught; this system owns every difficulty number (its Interactions row) |
| Gear & Item Database (Approved) | Resolved `needle_speed`, `green_zone`, `blue_zone`, `line_forgiveness`, at the start of the fight | The bases (Formula 1) and the per-key limits | Gear owns modifiers and stacking; this system owns the bases and the per-rarity numbers |
| Settings & Input (Approved) | `fish` pressed (stop the needle); `game_time_paused` | — | Settings owns the binding and the pause |
| Chill Meter & Smoking (Approved) | `yak_locked(player)`, at the start of the fight | — | Chill owns YAK LOCKED; this system owns how much tougher the needle is |
| Fishing Log & Unc (Approved) | — | `fish_landed(player, catch_result)` | The Log owns the record; this system only announces the landing |
| Inventory & Storage (Approved) | — | `fish_landed(player, catch_result)` | Inventory owns the stringer and keep-the-best |
| Day, Night & Sleep (Approved) | — (the midnight grace reaches this system as `catch_cancelled`, through Casting and Bite Timing) | — | Bite Timing owns `catch_in_progress` for the whole catch |
| Lost Legends *(Alpha, not designed)* | — | `fish_landed` for a Lost Legend (its fight uses rarity 5's numbers) | Lost Legends owns release and repeats; provisional |
| HUD & Catch Banner (Designed 2026-11-23) | — | The gauge each step (needle position, zones, pulls, pulls needed), `needle_stopped`, `fish_escaped`, and `fish_landed` for the banner | The HUD owns how it looks |
| Audio (Designed 2026-11-24) | — | `needle_stopped` (by result), `fish_escaped`, `fish_landed` | Audio owns the sounds |
| Multiplayer *(Alpha, not designed)* | — | Per-player fights; the host places the zones | Multiplayer owns replication and the guest's stop timing |
| Save/Load (Approved) | — | Nothing: saves are never written mid-catch; a load starts Idle | None |

## Formulas

Starting values are the browser sketch's (`prototypes/catch-n-burn/config.js`: `needle_start` 1, `needle_green` 1, `needle_blue` 3, `needle_miss` 1, `needle_ramp` 0.05, the per-rarity speeds, zone widths and pulls, the 0.4 s pause, junk at 2 pulls and 0.8× speed), untuned. Four values were set by the owner on 2026-11-23 at this design: the per-key gear limits (Formula 1), `yak_speed_mult` 1.25, `trophy_pulls` 2 and `ramp_max_mult` 2.0. `stat(key, base)` is Gear & Item Database Formula 1 resolved for the player's loadout with the base this system supplies. The `systems-designer` lens was applied to every formula below (boundaries at minimum, maximum and 0).

**The class.** `c` is the catch result's rarity (0 Common, 1 Uncommon, 2 Rare, 3 Epic, 4 Legendary, 5 Lost Legend) for a fish, or `junk`. Every per-class value below is a six-entry list in the data file, indexed by rarity. Junk borrows the Common entries (rule 12).

### Formula 1: Fight setup

Worked out once, when the fight starts (rule 2).

The fight_setup formula is defined as:

`speed_0 = stat(needle_speed, speed_base[c] × (junk ? junk_speed_mult : 1)) × (yak ? yak_speed_mult : 1)`
`green = stat(green_zone, green_base[c])`
`blue = stat(blue_zone, blue_base[c])`
`spare = floor(stat(line_forgiveness, 0))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| speed_base[c] | float (sweeps/s) | 0.2–3.0 each; start 0.55 / 0.75 / 0.95 / 1.2 / 1.45 / 1.7 | data file | Needle speed with no gear, by rarity (sketch). Must not fall as rarity rises (data check) |
| green_base[c] | float (share of gauge) | 0.03–0.5 each; start 0.26 / 0.21 / 0.17 / 0.14 / 0.115 / 0.095 | data file | Green zone width with no gear (sketch). Must not grow as rarity rises |
| blue_base[c] | float (share of gauge) | 0.01–0.2 each, and below that rarity's green; start 0.07 / 0.06 / 0.05 / 0.045 / 0.04 / 0.035 | data file | Blue zone width with no gear (sketch; the brief: "smaller, harder"). Must not grow as rarity rises |
| junk_speed_mult | float | 0.5–1.0 (start 0.8) | data file | Junk's speed as a share of the Common speed (sketch; owner decision 2026-11-23) |
| yak | bool | true / false | Chill Meter & Smoking `yak_locked(player)`, at the start of the fight | Rule 11 |
| yak_speed_mult | float | 1.0–2.0 (start 1.25) | data file | How much faster the needle is under YAK LOCKED (owner decision 2026-11-23) |
| `needle_speed` percent | float | per-key clamp **−0.25** to +1.0 | Gear data | **Per-key floor −0.25** (owner decision 2026-11-23; Gear's global floor is −0.5): gear slows the needle by at most a quarter |
| `green_zone`, `blue_zone` percent | float | per-key clamp −0.5 to **+0.25** | Gear data | **Per-key cap +0.25** (owner decision 2026-11-23; Gear's global cap is +1.0): gear widens a zone by at most a quarter |
| `line_forgiveness` flat | int | 0 to `flat_max` | Gear data | Spare misses. Base 0: with no gear, the first miss costs a pull |
| flat_max (`line_forgiveness`) | int | 1–4 (start **+2**) | Gear data | Gear's ceiling on summed `line_forgiveness` (its data rule 10). This doc adopts +2 (owner decision 2026-11-23; closes Gear Open Question 13's second half) |
| speed_0 | float (sweeps/s) | 0.33–2.34 at the starts | calculated | Starting speed of this fight. The top is a Lost Legend under YAK LOCKED with the Baitcaster (1.7 × 1.1 × 1.25) |
| green, blue | float (share of gauge) | green 0.048–0.325, blue 0.018–0.088 at the starts | calculated | This fight's zone widths; they do not change during the fight (only their place does) |
| spare | int | 0–2 at the starts | calculated | Misses the line absorbs this fight (rule 5) |

**Output Range:** at the starting values, `speed_0` runs from 0.33 (junk, a −25% needle: 0.44 × 0.75) to 2.34 sweeps/s (Lost Legend under YAK LOCKED with the Baitcaster: 1.7 × 1.1 × 1.25; 2.13 with no gear). With no gear and no YAK LOCKED: 0.44 (junk) to 1.7 (Lost Legend). A hypothetical +100% `needle_speed` item would give 4.25 under YAK LOCKED; none is planned. At the time of writing the Baitcaster is the only item with a `needle_speed` number, so the "best gear" columns below are the per-key limits, not a shipped loadout. Zones are never below half their base (Gear's global floor) and never above 1.25× it. `spare` is 0 with no gear and at most 2.

**How hard each fight is.** What the player has to hit is a *time window*: a zone's width divided by the needle's speed, the time the needle spends inside it on one pass. At the starting values:

| Class | Pulls needed | Green window, no gear | Green window, best gear | Blue window, no gear | Blue window, best gear | Green window, YAK LOCKED, no gear |
|---|---|---|---|---|---|---|
| Junk | 2 | 0.59 s | 0.98 s | 0.16 s | 0.27 s | 0.47 s |
| Common | 3 | 0.47 s | 0.79 s | 0.13 s | 0.21 s | 0.38 s |
| Uncommon | 4 | 0.28 s | 0.47 s | 0.080 s | 0.13 s | 0.22 s |
| Rare | 5 | 0.18 s | 0.30 s | 0.053 s | 0.088 s | 0.14 s |
| Epic | 6 | 0.12 s | 0.19 s | 0.037 s | 0.062 s | 0.093 s |
| Legendary | 8 | 0.079 s | 0.13 s | 0.028 s | 0.046 s | 0.063 s |
| Lost Legend | 10 | 0.056 s | 0.093 s | 0.021 s | 0.034 s | 0.045 s |

Rarity spreads the green window about 6× from Common to Legendary (8.4× to the Lost Legend); one rarity step is a factor of 1.4 to 1.7 (Common to Uncommon 1.69, Epic to Legendary 1.47). Best gear widens a window by at most 1.25 ÷ 0.75 ≈ 1.67×, so **gear is worth a bit more than one rarity step and well under two**: a fully geared Legendary (0.13 s) is a little easier than an ungeared Epic (0.12 s) but still harder than an ungeared Rare (0.18 s), and a fully geared Rare (0.30 s) is a little easier than an ungeared Uncommon (0.28 s) but still harder than an ungeared Common (0.47 s). The data check holds the "under two steps" bound for any data that loads (AC-17). YAK LOCKED narrows every window by 20%, a little less than one rarity step.

**What the player actually gets.** Swept scoring (Formula 4) adds 1/60 s (16.7 ms) to every window, which the table above leaves out. The effective windows, in seconds:

| Class | Green, no gear | Green, best gear | Blue, no gear | Blue, best gear |
|---|---|---|---|---|
| Junk | 0.61 | 1.00 | 0.18 | 0.28 |
| Common | 0.49 | 0.80 | 0.14 | 0.23 |
| Uncommon | 0.30 | 0.48 | 0.097 | 0.15 |
| Rare | 0.20 | 0.31 | 0.069 | 0.10 |
| Epic | 0.13 | 0.21 | 0.054 | 0.079 |
| Legendary | 0.096 | 0.15 | 0.044 | 0.063 |
| Lost Legend | 0.073 | 0.11 | 0.037 | 0.051 |

The extra 16.7 ms helps a hard fight most (a Lost Legend's blue grows by 80%, a Common's green by 4%), so the effective spread is narrower than the raw one: Common to Legendary about 5×, not 6×. YAK LOCKED shrinks the raw window by 20% but the effective one by less (a Legendary's green goes from 0.096 s to about 0.080 s, 17%). Playtest question 1 and Open Question 6 use the effective figures.

**Examples:**
- Common, no gear, no YAK: speed 0.55, green 0.26, blue 0.07, spare 0.
- Legendary with the Baitcaster (`needle_speed` +10%, a faster needle for further casts, Gear AC-21; settled at the re-review of 2026-11-23): speed 1.45 × 1.1 = 1.595; green 0.115; raw green window 0.072 s.
- Common with the Graphite Pro Rod (`green_zone` +20%, Gear AC-22): green 0.26 × 1.2 = 0.312.
- Items summing `needle_speed` −40%: clamped to −25%; Epic speed 1.2 × 0.75 = 0.9.
- Junk under YAK LOCKED: 0.55 × 0.8 × 1.25 = 0.55.
- Lines summing `line_forgiveness` +3: held at `flat_max` 2; spare 2.

**Boundaries checked:** with Gear's global band (speed to half, zones to double) best gear widened the window 4×, and a geared Legendary (0.32 s) was easier than a no-gear Uncommon (0.28 s), which is cross-GDD review D-04; the per-key limits remove that. A zone cannot reach 0 (Gear never takes a stat below half its base). Speed cannot reach 0 for the same reason, and the slowest legal needle (0.2 × 0.75 = 0.15 sweeps/s, 6.7 s a sweep) is slow but works. `yak_speed_mult` 1.0 makes YAK LOCKED do nothing to the needle (legal for tests). Both per-key limits were made in Gear's data (Dependencies).

### Formula 2: Pulls needed and the speed-up

The pulls formula is defined as:

`pulls_needed = (junk ? junk_pulls : pulls_base[c]) + (trophy ? trophy_pulls : 0)`
`speed_n = speed_0 × min((1 + needle_ramp)^n, ramp_max_mult)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| pulls_base[c] | int | 2–15 each, above `pulls_start`; start 3 / 4 / 5 / 6 / 8 / 10 | data file | Pulls to land a fish with no trophy, by rarity (sketch). Must not fall as rarity rises |
| junk_pulls | int | 2–5 (start 2) | data file | Pulls to land junk (sketch) |
| trophy | bool | true / false | the catch result's trophy flag, ignored for junk and for a Lost Legend | Never true for junk or a Lost Legend (Fish Database rule 7; this doc ignores the flag on both even if bad data sets it); about 1 other fish in 32 |
| trophy_pulls | int | 0–5 (start 2) | data file | Extra pulls for a trophy (owner decision 2026-11-23) |
| pulls_start | int | 1–3 (start 1) | data file | Pulls at the start of the fight (sketch). At least 1 and at least `pulls_miss`, so the first miss never loses the fish, whatever the spares (Pillar 2; data check, AC-17) |
| pulls_green / pulls_blue / pulls_miss | int | 1–3 / 1–5 / 1–3 (start 1 / 3 / 1) | data file | The brief's +1, +3 and −1. `pulls_blue` must be above `pulls_green`, and `pulls_miss` must not exceed `pulls_start` |
| n | int | 0 or more | calculated | Stops made so far in this fight |
| needle_ramp | float | 0–0.3 (start 0.05) | data file | How much faster the needle gets after each stop (sketch) |
| ramp_max_mult | float | 1.0–3.0 (start 2.0) | data file | The most the speed-up can multiply `speed_0` by (owner decision 2026-11-23) |
| pulls_needed | int | 2–10 at the starts | calculated | Pulls at which the fish is landed |
| speed_n | float (sweeps/s) | `speed_0` to 2 × `speed_0` | calculated | Speed after `n` stops |

**Output Range:** `pulls_needed` is 2 (junk) to 10 (a trophy Legendary, or any Lost Legend) at the starting values; a Lost Legend is never a trophy, so 12 cannot occur. `speed_n` rises 5% a stop and reaches the 2× cap after 15 stops; a Legendary landed on clean greens takes 7 stops and ends at 1.34× (the deciding stop is never followed by a ramp, so 6 ramps, 1.05⁶), a Lost Legend at 9 stops and 1.48× (1.05⁸). The cap is reached only in long see-saw fights (green, miss, green), and there it keeps the needle readable instead of letting it blur. With `needle_ramp` 0 the speed never changes.

**Examples:**
- A Rare, no trophy: 5 pulls needed. From 1: blue (4), green (5): landed in 2 stops.
- A trophy Epic: 6 + 2 = 8.
- A Legendary after 4 stops: 1.45 × 1.05⁴ = 1.76 sweeps/s.

**Boundaries checked:** `pulls_base` equal to `pulls_start` would land a fish on any first scoring stop and give one free miss before even that; the data check refuses any `pulls_needed` that is not above `pulls_start` (AC-17). `pulls_start` 0 would lose the fish on the first miss with no gear, against Pillar 2, so its floor is 1. For the same reason a `pulls_miss` above `pulls_start` (2 against 1, say) would lose the fish on the first miss with no spare, even though both values are in range; the data check refuses it (AC-17). A player who never scores loses the fish: each miss spends a spare (spares run out) or costs a pull, so after the spares are gone they fall below 0 in at most `pulls_start` + 1 stops. A see-saw fight (green, miss, green, miss) can go on as long as the player keeps it level; it is the player's choice, the ramp cap keeps it readable, and the midnight grace or a capsize can still end it (rule 10).

### Formula 3: Where the zones sit

Drawn when the fight starts and each time the pause after a stop ends, from the player's own needle dice (rule 4).

The zone_place formula is defined as:

`g0 = m + u1 × (1 − 2m − green)`
`L_left = max(0, g0 − gap − blue − m)`, `L_right = max(0, (1 − m − blue) − (g0 + green + gap))`
`t = u2 × (L_left + L_right)`
`b0 = t < L_left ? m + t : g0 + green + gap + (t − L_left)`

Green covers `[g0, g0 + green]` and blue `[b0, b0 + blue]`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| m (`edge_margin`) | float | 0–0.1 (start 0.04) | data file | No zone comes closer than this to either end. At an end the needle turns round and passes the same spot twice in quick succession, which would make an end zone easier (the sketch used 0.04) |
| gap (`zone_gap`) | float | 0–0.1 (start 0.02) | data file | The least space between green and blue (the sketch's 0.02) |
| u1, u2 | float | 0 to under 1 | the needle dice | Two uniform draws per placement |
| green, blue | float | Formula 1 | Formula 1 | This fight's widths |
| g0, b0 | float | 0–1 | calculated | Left edges of green and blue |

**Output Range:** both zones lie inside `[m, 1 − m]` and never overlap; blue is equally likely to sit anywhere it is allowed, left or right of green. The space blue may use is at least `1 − 2m − green − 2 × blue − 2 × gap`, which the data check keeps above 0 for the widest geared zones (AC-17): at the starting values 1 − 0.08 − 0.325 − 0.175 − 0.04 = 0.38.

**Example:** Common, no gear (green 0.26, blue 0.07), u1 0.5, u2 0.25: g0 = 0.04 + 0.5 × 0.66 = 0.37; L_left = 0.37 − 0.02 − 0.07 − 0.04 = 0.24; L_right = 0.89 − 0.65 = 0.24; t = 0.12, so b0 = 0.04 + 0.12 = 0.16. Green 0.37–0.63, blue 0.16–0.23.

**Boundaries checked:** with the widest legal data (green 0.5 and blue 0.2, each ×1.25) the space for blue goes negative and placement is impossible, so the data check refuses `green_max + 2 × blue_max + 2 × gap + 2 × m ≥ 1`, taken over every class with the per-key cap applied. `m` 0 allows zones at the ends, which is legal but easier.

### Formula 4: Scoring a stop

Applied to each new `fish` press while Fighting (rule 5).

The stop_score formula is defined as:

`S = the set of gauge positions the needle passed through during the step of the press (from where it was at the end of the previous step to where it is now, including a bounce)`
`result = S ∩ blue ≠ ∅ ? blue : S ∩ green ≠ ∅ ? green : spare > 0 ? held : miss`
`pulls += {blue: pulls_blue, green: pulls_green, held: 0, miss: −pulls_miss}[result]`; `held` also takes 1 from `spare`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| S | interval (one or two pieces after a bounce) | width up to `speed_n` × step | calculated | Where the needle was during the step the press arrived in |
| step | float (s) | 1/60 | constant (the physics step) | The fixed gameplay step, whatever the frame rate |
| spare | int | 0–2 at the starts | Formula 1 | Spare misses left |

**Output Range:** one of `blue`, `green`, `held`, `miss`. The needle is drawn stopped where it scored: on a blue or green, at the point of that zone inside `S` nearest to where the needle is now; on a miss, where it is now. **The drawn point is the needle's position from then on** (first design review, 2026-11-23): the needle's position is set to it, it keeps the direction it had at the end of the step, and it moves on from it when the pause ends, so the next stop's `S` is measured from that point and the needle never jumps. On a miss the drawn point is the position it already has.

**Why swept, and what it costs** (owner decision 2026-11-23): scoring only where the needle sits at the step would let a fast needle jump over a zone between two steps (a Lost Legend under YAK LOCKED at the 2× cap moves 0.071 of the gauge a step, twice the 0.035 blue; 0.078 with the Baitcaster), so some zones could never be hit. Scoring everything the needle passed over makes every zone hittable at any speed and gives the same result at any frame rate, because the step is fixed. It is generous on purpose (Pillar 2): it widens each zone by one step of travel, from 0.009 of the gauge (a Common at the start) to 0.024 (a Legendary at the start), and up to 0.071 at the very top. Measured in time, that is the same for every needle: one step of travel at speed `v` is `v × step`, which the needle crosses in exactly one step, so **every time window gains 1/60 s (16.7 ms)**, whatever the speed. A faster needle therefore never becomes easier than a slower one, and YAK LOCKED stays harder. The raw windows table in Formula 1 leaves this 16.7 ms out; its effective-windows table puts it back.

**Example:** a Legendary at speed 1.45 sweeps/s moves 0.0242 a step. It is at 0.500 at the end of one step and 0.524 at the end of the next, when `fish` is pressed; blue covers 0.52–0.56, so `S` (0.500–0.524) touches it: **blue**, +3, and the needle is drawn at 0.524 (already inside). Had blue covered 0.525–0.565, `S` would miss it by 0.001, and the stop scores green if green is touched, else `held` or `miss`.

**Feedback loops:** one, mild and intended: easier needles (gear) land more fish, which earns money, which buys more gear. It is bounded: the per-key limits cap gear at a bit more than one rarity step, gear never changes the pulls needed, and nothing here feeds back into what bites.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode (its lens ran for Formulas). Review manually before production.*

**Same-step order**

- **If `fish_hooked` and a `fish` press arrive in the same step**: the press is the hook-set, consumed by Bite Timing (its rule 9). The fight starts and no stop is scored in that step.
- **If two `fish` presses arrive in one step**: one stop is scored. The second falls in the pause and is ignored (rule 6).
- **If a `fish` press arrives in the step the pause ends**: it counts. The pause is checked first, the needle moves on from where it stopped, and the stop is scored against what it passed over since (Formula 4).
- **If `catch_cancelled` and a `fish` press arrive in the same step**: the cancel is handled first. No stop is scored and nothing is emitted.
- **If the deciding stop and `catch_cancelled` arrive in the same step**: the cancel comes from a `line_lost` that Bite Timing has already handled, so the catch is over and the stop is not scored. Nothing is emitted. One step later, the stop would already have ended the fight (rule 6) and the cancel would find no fight (rule 16).
- **If two players stop in the same step** (co-op): each is scored on its own, in player order. Each player's zones come from that player's own needle dice (rule 4), so the order of the two stops changes nothing and a fixed seed per player gives the same result every time.
- **If a new zone is placed where the stationary needle already sits** (the pause ended, the zones were drawn, the needle is drawn at its stop point): allowed. The next press in the first step after the pause scores it, because the stop is scored on what the needle passed over in that step (Formula 4). The player gets a free hit only by pressing in that one step, so it is a gift of luck, not a tactic.

**Timing and pauses**

- **If the solo pause starts during a fight or a pause after a stop**: the needle and the pause timer stop, and both resume where they left off (rule 3). Settings & Input allows opening Settings mid-fight to stop and study the needle, with no penalty (its edge case).
- **If the gamepad disconnects mid-fight in solo**: the game pauses, and the needle resumes from the same position when the pad reconnects (Settings & Input AC-30).
- **If the phone is open during a fight**: the phone blocks gameplay input and never pauses, so no stop can be made and the needle keeps sweeping. Nothing is lost, because the fish has no clock (rule 7). The player closes the phone and carries on.
- **If YAK LOCKED begins in the same step as `fish_hooked`**: the fight uses `yak_locked` as Chill Meter & Smoking published it at the end of the previous step, so a hit taken in the hook-set step does not make that fight harder.
- **If the speed reaches the `ramp_max_mult` cap**: it stays there for the rest of the fight (Formula 2).

**Midnight and lost lines**

- **If midnight comes during a fight**: the catch is in progress (Bite Timing raised `catch_in_progress` at FISH ON), so the clock holds for up to `midnight_grace_s` (20 s, Day, Night & Sleep rule 6). A fight that ends inside the grace ends normally.
- **If the grace runs out mid-fight**: the drift-off moves the player, Casting sends `line_lost`, Bite Timing ends the catch as `line_lost`, and this system gets `catch_cancelled` (rule 10). The fish is not caught and no bonus flag is spent. A Legendary on clean greens is 7 stops, about 6 to 8 s, well inside 20 s. At a 70% hit rate it is about 17 stops and about 19 s (Game Feel), so a middling player's Legendary or Lost Legend fight can run into the cut-off, and a long see-saw fight can run past it; playtest question 5 asks whether 20 s is enough.
- **If the kayak capsizes or a scene loads mid-fight**: the same, through `line_lost` and `catch_cancelled`.

**Catch results**

- **If the catch is junk**: the junk fight (rule 12). Its trophy flag is ignored even if bad data sets one (the Fish Database says junk has none).
- **If the catch is a Lost Legend**: it fights with rarity 5's numbers (provisional until Lost Legends is designed) and is announced with `fish_landed` like any fish. Its trophy flag is ignored even if bad data sets one (Fish Database rule 7: a Lost Legend is never a trophy), so its fight is 10 pulls, never 12. Inventory & Storage never puts it on the stringer (its rule 3), and Bite Timing reports the Lost Legend flag as spent (its rule 11).
- **If the catch result carries a rarity outside 0 to 5**: it is clamped into range and a debug build logs it. The Fish Database never sends one.
- **If the stringer is full when a fish is landed**: this system announces the landing as usual. Inventory & Storage's keep-the-best decides what stays (its rule 3); the fight does not care.

**Gear and data**

- **If the player has no line equipped**: `line_forgiveness` resolves to 0, so there are no spare misses.
- **If summed `needle_speed` percents pass −25%, or `green_zone` / `blue_zone` percents pass +25%**: Gear holds them at the per-key limit (Formula 1). Every percent point up to the limit stays live.
- **If `line_forgiveness` flats pass `flat_max`**: held at `flat_max` (2) by Gear.
- **If loaded data would give overlapping zones, a `pulls_needed` not above `pulls_start`, a `pulls_miss` above `pulls_start`, a rarity easier than the one below it, or gear worth two rarity steps or more**: the load fails and names the knob (AC-17).

**Degenerate strategies checked**

- **Mashing `fish`**: each press stops the needle wherever it is, and presses during the pause are ignored, so mashing stops at random points and misses; with no spare misses the fish is gone within a few stops. Mashing never pays.
- **Waiting for the perfect pass**: allowed and intended. The fish has no clock (rule 7), so a careful player can watch as many sweeps as they like. The needle's speed only rises with stops, never with time.
- **Pausing in solo to study the needle**: allowed (Settings & Input). It is a slow three-input detour that gains little; the zones do not move while paused, but neither does the needle.
- **Aiming only for blue**: legal. Blue is +3 but its window is about a quarter of green's, and a miss costs as much as ever. It is the risky, skilful line the brief intends.
- **Letting a bonus fish go to reroll it**: the needle shows the rarity by feel (rule 15). Bite Timing accepts this (its Edge Cases): each try costs a full cast, wait, hook-set and fight.
- **Holding the speed down with a see-saw**: impossible. The speed rises after every stop, whatever it scored, up to the cap.

## Dependencies

### What this system needs

| System | Type | What it uses | Without it |
|---|---|---|---|
| Bite Timing (Approved) | Hard | `fish_hooked(player, catch_result)`, with the hook-set press consumed; `catch_cancelled(player)` | No fight ever starts |
| Fish Database & Spawn Tables (Approved) | Hard | The catch result's kind, rarity and trophy flag (through `fish_hooked`) | No class to set the difficulty |
| Gear & Item Database (Approved) | Hard | Resolved `needle_speed`, `green_zone`, `blue_zone`, `line_forgiveness`; the per-key limits in its data | Only the base values are used, with no spare misses |
| Settings & Input (Approved) | Hard | `fish` pressed (a stop); `game_time_paused` | No stop is possible |
| Chill Meter & Smoking (Approved) | Soft | `yak_locked(player)`, at the start of the fight | YAK LOCKED does not touch the needle |
| Multiplayer *(Alpha, not designed)* | Soft, provisional | Host authority, and how a guest's stop is timed | Solo only |

*"Hard" means this system cannot do its job as designed without the neighbour. The "Without it" column is the fallback the tests use, not a supported mode of play.*

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Bite Timing (Approved) | Soft, by contract (its Dependencies) | `catch_resolved(player, landed or lost)` |
| Fishing Log & Unc (Approved) | Event source, not a dependency (its Dependencies; the systems index's cut loop) | `fish_landed(player, catch_result)` |
| Inventory & Storage (Approved) | Hard (its Dependencies) | `fish_landed(player, catch_result)` |
| Lost Legends *(Alpha, not designed)* | Soft | `fish_landed` for a Lost Legend |
| HUD & Catch Banner (Designed 2026-11-23) | Hard (index row 26) | The gauge each step, `needle_stopped`, `fish_escaped`, `fish_landed` |
| Audio (Designed 2026-11-24) | Soft | `needle_stopped`, `fish_escaped`, `fish_landed` |

### Not dependencies

Day, Night & Sleep: the midnight grace reaches this system only as `catch_cancelled`, and Bite Timing owns `catch_in_progress` for the whole catch. Casting & Tangle: the line is Busy from the bite until the catch ends, and nothing passes between the two. Strains & Unlock Chain, Shade Sweet Spots, Hunger, Munchies & Drunk, Economy, Retro Rendering (the YAK LOCKED blur is Retro Rendering's and Chill's), Save/Load (nothing here is saved; a load starts Idle).

### Circular contracts

- **Bite Timing ↔ Reel-in Needle** (already in the systems index): this doc confirms `fish_hooked`, `catch_resolved` and `catch_cancelled`, and the consumed hook-set press (Bite Timing Open Question 5).
- **Strains → Fishing Log → Reel-in Needle → Bite Timing → Strains** stays cut: the Log only hears `fish_landed`, and this system reads nothing from the Log or from Strains.

### Edits owed to Approved GDDs (bidirectional check)

**All ten made 2026-11-23** (owner request; items 9 and 10 at the re-review, the same day). They were applied to Approved GDDs after those GDDs' approvals and have not been re-reviewed. The Baitcaster question in item 1 was settled at the re-review (item 9, Open Question 5 closed). The list below is kept as the record.

1. **Gear & Item Database.** Add the per-key percent limits: `needle_speed` pct_floor −0.25, `green_zone` pct_cap +0.25, `blue_zone` pct_cap +0.25 (owner decision 2026-11-23; Formula 1). Close Open Question 13: `line_forgiveness` `flat_max` +2 is adopted. In Cross-References, the Needle's base values are now written. Flag to the owner: Gear's costs check calls the Baitcaster's "slower needle" a trade-off, but its stat table says a slower needle is easier and AC-21 gives the Baitcaster −10%, so as written the Baitcaster has no downside on the needle.
2. **Chill Meter & Smoking.** Close Open Question 3: YAK LOCKED makes the needle 1.25× faster, read once when the fight starts, so only fights that start under YAK LOCKED are harder (rule 11). The Reel-in Needle rows lose "not designed" and "provisional"; the "YAK LOCKED needle difficulty" cross-reference row is now written.
3. **Bite Timing.** Open Question 5: the three names and the press contract are confirmed. The Reel-in Needle rows lose "not designed" and "provisional".
4. **Fishing Log & Unc.** `fish_landed(player, catch_result)` is confirmed (no longer provisional); it is sent for junk too, which the Log ignores (its rule 3). The Reel-in Needle row loses "not designed".
5. **Inventory & Storage.** The "fish landed" event is `fish_landed(player, catch_result)`. The Reel-in Needle rows lose "not designed".
6. **Fish Database & Spawn Tables.** The "Needle difficulty by rarity" cross-reference row is now written; the trophy flag adds `trophy_pulls`.
7. **Day, Night & Sleep.** Its interface rows list Reel-in Needle as raising `catch_in_progress`. Bite Timing raises it at FISH ON and lowers it when the catch ends, so the Needle never touches it; reword those rows.
8. **Systems index.** Row 10 gains Chill Meter & Smoking (soft, `yak_locked`). Cross-GDD review D-04 is answered by the per-key limits; D-16 stays open (Open Questions).
9. **Gear & Item Database** (re-review, owner decision 2026-11-23). The Baitcaster's `needle_speed` becomes **+10%** (a faster needle, the price of further casts): the costs check now reads "further casts, faster needle", AC-21 and AC-33 say "10% higher", and the stale example of three needle items summing −75% now clamps at −25% (the per-key floor), not −50%. The source list `design/catch-n-burn/content-areas-fish-strains.md` (Baitcaster: "needle speed −10%") is the owner's original and was not edited; it now disagrees with Gear and should be corrected by the owner.
10. **Casting & Tangle.** The Reel-in Needle row in its interactions table read "not designed"; it now reads "Designed 2026-11-23".

Lost Legends, HUD & Catch Banner, Audio and Multiplayer must list this system, with the interfaces above, when they are written.

## Visual/Audio Requirements

The art-director lens was applied using the art bible (`design/art/art-bible.md`), sections 1 to 4: "The fight" and "The catch" mood rows, the needle gauge's shape grammar, the semantic colours and the colourblind backups. Section 7, the HUD direction, is not written yet, so placement is provisional. `audio-director` and `sound-designer` were not consulted (lean mode), so the audio column is a brief for them.

| Event | Visual | Audio |
|---|---|---|
| Fight starts | The gauge appears under the FISH ON text: a long horizontal pill on a Plate, with flat zone blocks (gauge green `#62C94F`, the narrower blue `#6AB8FF`) on a dark miss field (`#2A2D30`) and a sweeping needle. The pulls bar appears above it | The reel click from the hook-set runs into a steady, quiet reel-tick loop |
| Sweeping | The needle moves at its physics position each step, with no easing and no trail, so what the player sees is what is scored | The tick loop; its rate may follow the needle's speed |
| Stop: blue | The needle holds inside blue; the zone flashes white for one beat; "BLUE! +3" in blue; three pull segments fill | The brighter of two "pull" sounds, distinct from green (art bible: distinct hit sounds) |
| Stop: green | Same, "GREEN +1", one segment fills | The softer pull sound |
| Stop: held | The needle holds; "LINE HELD" in Label Cream; one spare-miss icon goes dark | A creak: the line took it |
| Stop: miss | The needle holds; "MISS −1" in Label Cream; a segment empties | A comic slack "boing" or line zip, never a fail sting |
| Landed | The rainbow flash, then the broadcast banner (the art bible's "The catch" row; HUD & Catch Banner) | The catch jingle |
| Escaped | The gauge empties and fades; "It got away." in Label Cream | A soft splash, never a fail sting |
| Cancelled | The gauge closes with no result line | None of its own; the cause (capsize, drift-off) has its sound |

**Style constraints**

- **The gauge and FISH ON are the brightest things on screen during the fight** (art bible, "The fight" mood row and the Hero tier). The world is untouched; all of the fight's mood is UI.
- **The gauge stays crisp under YAK LOCKED.** The blur and vibrance are on the world only (art bible, Vibrance rule 1). The HUD looks the same at every Chill level.
- **Blue is always the narrower zone, hatched, with taller end caps** (colourblind backup), and the two pull sounds differ, so green and blue never depend on colour alone.
- **FISH ON runs from `#D8342B` to `#8CF25A` as pulls ÷ pulls needed goes from 0 to 1**, with the chevron row under it as its colourblind backup (art bible). Pulls below 0 show the red end.
- **A miss is never punished in the picture.** No red flash and no camera shake; Warning red (`#FF4A3A`) is never used on the gauge, because red means blocked (Pillar 2).
- **The miss field is dark** (`#2A2D30`): only the scoring zones carry colour (art bible, Gauge miss).

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:reel-in-needle` (gauge pill and zone blocks, needle, pull segments, spare-miss icons, stop result text, escape fade).

## Game Feel

**Targets**

- **A stop is felt at once.** The needle is drawn stopped no more than 3 frames (50 ms) after the press at 60 fps, which is Settings & Input's budget for the whole chain. The stop's sound starts in the same frame. A press is read as an event, so none is lost at 30 fps (Settings & Input).
- **What you see is what is scored.** The needle is drawn where the game has it each step, and a scoring stop is drawn inside its zone (Formula 4). The player never sees the needle in green and gets a miss.
- **The rarity is felt in the hand.** A Common is slow and roomy and lands in 1 or 2 stops on clean play (a blue lands it in one, two greens do too), a few seconds. A Legendary is fast and tight: on all-green play it takes 7 stops, 6 to 10 s; at a 70% hit rate about 17 stops and about 19 s (an estimate: pulls drift up 0.4 a stop, about 1.1 s a stop, before the ramp, to be checked in the Godot prototype). The difference should be obvious from the first sweep.
- **The 0.4 s pause after a stop is a breath, not a wait.** It lets the player see where they stopped and read the result before the zones move.
- **A lost fish costs one cast cycle** (about 10 to 20 s with the cast, wait and fight) and nothing else.
- **Weight comes from the sound, the segments and FISH ON's colour, never the camera** (Player Controller owns the camera).

**Playtest questions** (these go to the owner at the Godot prototype)

1. Is a Legendary's green window (0.079 s raw, 0.096 s effective with swept scoring, no gear) hard in a good way, or too tight for a chill game?
2. Under YAK LOCKED, is 60 s of a 1.25× needle funny or a slog (Chill Meter & Smoking Open Question 1)?
3. Does the 5% per-stop speed-up read as the fish fighting harder, or as noise?
4. Do players go for blue, or play safe on green? Should blue be worth more or less?
5. How long does a Legendary fight take for a typical player, and does the 20 s midnight grace cover it (the estimate is about 19 s at a 70% hit rate)?

## UI Requirements

This system publishes what the HUD needs and draws nothing itself. HUD & Catch Banner owns placement and layout.

| Element | Shown when | Content |
|---|---|---|
| Gauge | Fighting and the pause after a stop | The bar, both zones in their current places, the needle at its current position |
| Pulls bar | Fighting | One segment per pull needed; filled segments = pulls (none while pulls is 0 or below) |
| Spare misses | Fighting, when spare was above 0 at the start | One small line icon per spare miss; it goes dark when used |
| Stop result | For the pause after each stop | "BLUE! +3", "GREEN +1", "LINE HELD" or "MISS −1" |
| FISH ON ramp | From FISH ON until the catch ends | FISH ON's colour and chevron row from pulls ÷ pulls needed |
| Escape line | `fish_escaped` | "It got away." for about 1.5 s |
| Prompt | The first sweep of each fight | "[glyph] STOP THE NEEDLE" |

- **The glyph follows the player's binding** for `fish` and the active device (Settings & Input).
- **It follows the UI scale option** (Settings & Input Formula 5). Nothing is carried by colour alone: the zones differ in width, hatching and end caps, the pulls bar by filled segments, and the stop result by its word.
- **The gauge never takes UI focus.** `fish` is a gameplay action, and in Godot 4.6 and later mouse focus and keyboard/gamepad focus are separate (engine reference, UI module), so no Control in the gauge may grab either.

> **📌 UX Flag — Reel-in Needle**: This system has UI requirements. In Pre-Production, run `/ux-design` for the HUD elements above before writing epics.

## Cross-References

| Source | Section | What this doc takes from it | Where used |
|---|---|---|---|
| Game brief (`design/game-brief.md`) | The Pond: reel-in mini-game | Green +1, blue +3 and smaller, miss −1, below 0 escapes; rarer is faster, smaller, more pulls; FISH ON red to green, rainbow on a catch. The brief also says gear modifies speed, zones and pulls required; this doc keeps pulls fixed and gives gear spare misses instead (rule 13, owner decision 2026-11-23) | Rules 5–9, 13; Formulas 1–2; Visual/Audio |
| Game concept (`design/gdd/game-concept.md`) | Mastery; difficulty scaling | "Landing a Legendary on a faster needle" | Overview; Formula 1 (gear limits) |
| Browser sketch (`prototypes/catch-n-burn/config.js`, `index.html`) | Needle tunables; `newZones`; the reel step | Every per-rarity starting value, `needle_start` 1, the 5% ramp, the 0.4 s pause, the 0.04 margin and 0.02 gap, junk's 2 pulls at 0.8× | Formulas 1–3; rules 4–6, 12 |
| Bite Timing (`design/gdd/bite-timing.md`) | Rules 8–12; Edge Cases; Open Question 5 | `fish_hooked`, the consumed hook-set press, `catch_resolved`, `catch_cancelled`; landed-only bonus reports; the accepted reroll | Rules 1, 8–10, 15 |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | Rarity list; the catch result; Interactions | Rarity 0–5, junk, the trophy flag; the Needle owns every difficulty number | Rules 2, 12; Formula 2 |
| Gear & Item Database (`design/gdd/gear-item-database.md`) | Stat keys; Formula 1; data rule 10; OQ13; AC-21, AC-22 | `needle_speed`, `green_zone`, `blue_zone`, `line_forgiveness` and `flat_max`; the Baitcaster and Graphite Pro Rod values | Formula 1; rule 13 |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`) | Rule 10; Open Questions 1 and 3 | `yak_locked`, "a tougher needle", next catch only | Rule 11; Formula 1 |
| Settings & Input (`design/gdd/settings-input.md`) | Rules 1 and 17; Formula 6; the mid-needle Settings edge case; AC-30; the 50 ms budget | `fish` pressed; the solo pause; Hold mode's presses are the tangle's | Rules 3, 5; Edge Cases; Game Feel |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rule 6; Formula 3 | The 20 s midnight grace, ended as a cancel | Edge Cases |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | Rule 3; Dependencies | `fish_landed`; junk ignored; the event cuts the loop | Rule 8 |
| Inventory & Storage (`design/gdd/inventory-storage.md`) | Rule 3 | The landed catch goes to the stringer; a Lost Legend never does | Rule 8; Edge Cases |
| Cross-GDD review (`design/gdd/gdd-cross-review-2026-11-17.md`) | D-04, D-16 | Gear vs rarity spread; no ramp between ponds | Formula 1; Open Questions |
| Art bible (`design/art/art-bible.md`) | "The fight" and "The catch"; UI shape grammar; semantic colours; colourblind backups; Vibrance rule 1 | Gauge colours and shapes, FISH ON ramp, crisp HUD under YAK LOCKED | Visual/Audio; UI Requirements |

## Tuning Knobs

Every knob is a value in the data file, never in code; starting values are the sketch's unless marked. Ranges are what AC-17 enforces at load. Gear's own limits are listed last because they live in Gear's data.

| Knob | Start | Safe range | Too low | Too high |
|---|---|---|---|---|
| `speed_base[c]` (sweeps/s) | 0.55 / 0.75 / 0.95 / 1.2 / 1.45 / 1.7 | 0.2–3.0 each, never falling with rarity | A slow needle is a wait, not a test | Windows too short to read |
| `green_base[c]`, `blue_base[c]` (share of the gauge) | green 0.26 → 0.095; blue 0.07 → 0.035 | green 0.03–0.5; blue 0.01–0.2 and below that rarity's green; never growing with rarity | Zones too small to hit | Too easy; zones may not fit (Formula 3) |
| `pulls_base[c]` | 3 / 4 / 5 / 6 / 8 / 10 | 2–15, above `pulls_start`, never falling with rarity | Fish land in one stop | Fights drag past the midnight grace |
| `junk_pulls`, `junk_speed_mult` | 2, 0.8 | 2–5; 0.5–1.0 | Junk is a free catch | Junk is a chore |
| `trophy_pulls` | 2 | 0–5 | A trophy feels like any fish | A trophy fight is a slog |
| `yak_speed_mult` | 1.25 | 1.0–2.0 | YAK LOCKED does nothing to the needle | Sixty seconds of a needle that punishes (Pillar 2) |
| `pulls_start` | 1 | 1–3 | (floor 1: the first miss must not lose the fish) | Fights are short and forgiving |
| `pulls_green`, `pulls_blue`, `pulls_miss` | 1, 3, 1 | 1–3; 1–5 (above green); 1–3 (not above `pulls_start`) | Blue no longer worth the risk | A miss loses fish too fast |
| `needle_ramp`, `ramp_max_mult` | 0.05, 2.0 | 0–0.3; 1.0–3.0 | The fish never fights harder | A long fight becomes a blur |
| `stop_pause_s` | 0.4 s | 0.1–1.0 s | The result flashes by unread | Fights feel slow |
| `edge_margin`, `zone_gap` (share of the gauge) | 0.04, 0.02 | 0–0.1 each | Zones at the ends are easier (the needle passes them twice) | Zones may not fit (Formula 3) |
| Gear per-key limits (Gear data) | `needle_speed` floor −0.25; `green_zone`, `blue_zone` cap +0.25; `line_forgiveness` `flat_max` +2 | per Formula 1 and Gear rules 8 and 10 | Gear does too little | Gear is worth two rarity steps or more (AC-17) |

## Acceptance Criteria

The `qa-lead` lens was applied: every core rule and formula has a criterion, formula criteria test a boundary as well as a typical value, and cross-system criteria use fakes until the neighbour exists. Logic and Config criteria are automated (`tests/unit/reel-in-needle/`), with a fixed-seed needle dice, a fake game clock stepping at 1/60 s, and zones that a test may place directly; Integration criteria are automated with fakes or the real neighbour; Visual and Feel criteria need a retained screenshot, frame capture or playtest note (`production/qa/evidence/`). Positions and speeds compare within 0.0001; times within one physics step.

- **AC-1** (Logic, rules 1–2) — **GIVEN** a fake Bite Timing and a fake Gear returning the bases, **WHEN** `fish_hooked(p, Common)` arrives, **THEN** the state is Fighting, pulls is 1, spare is 0, the needle is at 0 moving right, and no stop has been scored in that step; **WHEN** the next `fish` press arrives, **THEN** it is the first stop.
- **AC-2** (Logic, rule 2) — **GIVEN** a fight under way, **WHEN** the fake Chill's `yak_locked` turns true and the fake Gear's answers change, **THEN** the speed (before the per-stop speed-up), zone widths, pulls needed and spare are unchanged, and Gear was asked exactly once for each of the four keys at the start.
- **AC-3** (Logic, rule 3) — **GIVEN** a needle at 0.30 moving right, **WHEN** `game_time_paused` is true for 10 s, **THEN** it is still at 0.30 moving right when the pause clears; **GIVEN** a stop pause with 0.2 s left, **THEN** 0.2 s are still left after the same pause.
- **AC-4** (Logic, rule 4, Formula 3) — **GIVEN** a fixed seed and Common zones with best gear (green 0.325, blue 0.0875), **WHEN** 10,000 placements are drawn, **THEN** every green and blue lies inside [0.04, 0.96], they never overlap, and the space between them is at least 0.02; blue sits left of green in 50% ± 2% of draws. **GIVEN** u1 0.5 and u2 0.25 with green 0.26 and blue 0.07, **THEN** green is 0.37–0.63 and blue 0.16–0.23.
- **AC-5** (Logic, rule 5) — **GIVEN** zones placed by the test (blue 0.20–0.25, green 0.50–0.70) and pulls 1, spare 0, **WHEN** a stop scores on blue, **THEN** pulls is 4; on green, 2; at 0.40, `miss` and 0. **GIVEN** spare 1, **WHEN** a stop misses, **THEN** the result is `held`, pulls is unchanged and spare is 0. **GIVEN** the needle exactly at 0.70 (green's edge), **THEN** green. Each stop emits one `needle_stopped` with the result and the new pulls.
- **AC-6** (Logic, rule 6, Formula 2) — **GIVEN** a stop that leaves pulls between 0 and the pulls needed, **WHEN** `fish` is pressed 0.1, 0.2 and 0.3 s later, **THEN** no further stop is scored; **WHEN** 0.4 s have passed, **THEN** the zones have new places, the speed is 1.05× what it was, and the needle moves on from the stop position in the same direction.
- **AC-7** (Logic, rule 7) — **GIVEN** a fight with no press, **WHEN** 600 s of game time pass, **THEN** the state is still Fighting, pulls is unchanged and no `fish_landed`, `fish_escaped` or `catch_resolved` has been emitted.
- **AC-8** (Integration, rule 8) — **GIVEN** a Common at pulls 2 of 3 with the real Fishing Log and a fake Inventory and Bite Timing, **WHEN** a green stop is scored, **THEN** in that same step `fish_landed(p, catch_result)` reaches both, then `catch_resolved(p, landed)` reaches Bite Timing, in that order, the state is Idle, and the Log's `caught` for that entry has risen by 1.
- **AC-9** (Logic, rule 9) — **GIVEN** pulls 0 and spare 0, **WHEN** a stop misses, **THEN** in that same step `fish_escaped(p)` then `catch_resolved(p, lost)` are emitted and the state is Idle; no `fish_landed` is emitted.
- **AC-10** (Logic, rule 10) — **GIVEN** a fight in Fighting, and separately one in the stop pause, **WHEN** `catch_cancelled(p)` arrives, **THEN** the state is Idle and no `fish_landed`, `fish_escaped`, `needle_stopped` or `catch_resolved` is emitted.
- **AC-11** (Logic, rule 11) — **GIVEN** `yak_locked` true at the start of a Legendary fight with no gear, **THEN** the starting speed is 1.8125 and the zones and pulls needed equal a non-YAK Legendary's; **GIVEN** `yak_locked` false at the start and true one step later, **THEN** the starting speed is 1.45.
- **AC-12** (Logic, rule 12) — **GIVEN** a junk catch result, with no gear, **THEN** the pulls needed are 2, the speed is 0.44 and the zones are 0.26 and 0.07; **GIVEN** the same with a trophy flag set by test data, **THEN** the pulls needed are still 2.
- **AC-13** (Logic, rule 16) — **GIVEN** a fight, **WHEN** a second `fish_hooked` arrives, **THEN** it is ignored and the fight goes on unchanged; **GIVEN** Idle, **WHEN** `catch_cancelled` arrives, **THEN** nothing changes and nothing is emitted.
- **AC-14** (Logic, Formula 1) — **GIVEN** no gear: Common speed 0.55, green 0.26, blue 0.07, spare 0; Lost Legend speed 1.7, green 0.095, blue 0.035. **GIVEN** `needle_speed` −0.40 (clamped −0.25), Epic: 0.9. **GIVEN** `green_zone` +0.5 (clamped +0.25), Common: 0.325. **GIVEN** `line_forgiveness` flats summing 3 (held at `flat_max` 2): spare 2. **GIVEN** junk under YAK LOCKED: 0.55.
- **AC-15** (Logic, Formula 2) — **GIVEN** no trophy: Rare 5 pulls needed; **GIVEN** a trophy: Epic 8, Legendary 10; **GIVEN** a Lost Legend with a trophy flag set by test data: 10 (the flag is ignored, as junk's is). **GIVEN** a Legendary after 4 stops: speed 1.7625 (1.45 × 1.05⁴); after 14 stops 2.8709; after 15 and after 30 stops: 2.9, the 2× cap. **GIVEN** `needle_ramp` 0: the speed never changes.
- **AC-16** (Logic, Formula 4) — **GIVEN** a needle at 0.500 moving right at 1.45 sweeps/s and blue placed at 0.52–0.56, **WHEN** `fish` is pressed in the next step (the needle reaches 0.5242), **THEN** the result is `blue` and the needle is drawn at 0.5242; **GIVEN** blue at 0.525–0.565, no green touched and spare 0, **THEN** `miss`. **GIVEN** a needle at 0.99 moving right at 1.2 sweeps/s (it bounces and ends at 0.99 moving left) and a zone placed by the test at 0.995–1.0, **THEN** the zone is scored and the needle is drawn at 0.995. **GIVEN** a needle at 0.500 moving right at 1.45 sweeps/s and blue placed at 0.510–0.520, **WHEN** `fish` is pressed in the next step (the needle would be at 0.5242), **THEN** the result is `blue`, the needle is drawn at 0.5200 and its position is set to 0.5200 moving right; **WHEN** the pause ends and one step passes, **THEN** the speed is 1.5225 (the 5% speed-up of rule 6, the stop being a non-deciding one: pulls 4 of 8) and the needle is at 0.5454 (0.5200 + 1.5225 ÷ 60); it is not at 0.5496, which would mean it jumped to 0.5242 first.
- **AC-17** (Config, Formulas 1–3) — **WHEN** data loads, **THEN** it fails, naming the knob, in each of these cases, each its own test on a fixture with that one fault: (a) any knob outside the range in the Tuning Knobs table (e.g. `stop_pause_s` 1.5); (b) a `speed_base` that falls as rarity rises; (c) a `green_base`, `blue_base` or `pulls_base` that moves the easy way as rarity rises; (d) a `blue_base` not below its rarity's `green_base`; (e) `pulls_blue` not above `pulls_green`; (f) a `pulls_miss` above `pulls_start` (`pulls_start` 1, `pulls_miss` 2); (g) a `pulls_needed` (any class, trophy or not) not above `pulls_start`; (h) the widest geared zones with `green + 2 × blue + 2 × zone_gap + 2 × edge_margin` of 1 or more (`green_base` 0.5 and `blue_base` 0.2 for Common); (i) any rarity whose best-geared green window, using the loaded per-key limits, is not below the no-gear green window two rarities lower (a `needle_speed` per-key floor of −0.5). **GIVEN** the shipped data, **THEN** it loads.
- **AC-18** (Integration, Gear & Item Database) — **GIVEN** the real Gear with the shipped data, **WHEN** a Legendary fight starts with the Baitcaster equipped, **THEN** its speed is 1.595 (+10%); with the Graphite Pro Rod, a Common's green is 0.312; with Grandpa's Cane Pole and no line, the Common values of AC-14.
- **AC-19** (Integration, Bite Timing) — **GIVEN** the real Bite Timing and this system with a fake Fish Database whose result spent the YAK LOCK bonus, **WHEN** the hook is set in the FISH ON step and the fish is landed, **THEN** the hook-set press scored no stop, Bite Timing emits `catch_finished(landed)`, `catch_in_progress` is false, and Chill receives `yak_bonus_spent` once, after `fish_landed`; **WHEN** the same fish is lost, **THEN** Chill receives nothing.
- **AC-20** (Integration, Settings & Input) — **GIVEN** Hold mode on and `fish` held down from the hook-set press onwards, **THEN** no stop is scored however long it is held (Hold mode's assist presses belong to the tangle); **WHEN** it is released and pressed again, **THEN** exactly one stop is scored; **GIVEN** the phone open during a fight, **THEN** no stop is scored, the needle keeps moving and no outcome is emitted; **WHEN** the phone closes and `fish` is pressed, **THEN** a stop is scored.
- **AC-21** (Integration, Day, Night & Sleep) — **GIVEN** the real clock, a fight under way at 24:00 and `midnight_grace_s` 20, **WHEN** the fight is landed at 15 s, **THEN** `fish_landed` is emitted and the drift-off follows; **WHEN** instead no deciding stop comes by 20 s, **THEN** `catch_cancelled` arrives, nothing is emitted, and no fish reaches the stringer or the log.
- **AC-22** (Logic, edge cases) — **GIVEN** the stop pause ending in a step, **WHEN** `fish` is pressed in that step, **THEN** a stop is scored; **GIVEN** two presses in one step, **THEN** one stop is scored; **GIVEN** `catch_cancelled` and a press in the same step, **THEN** no stop is scored and nothing is emitted; **GIVEN** `yak_locked` turning true in the same step as `fish_hooked`, **THEN** the fight is not under YAK LOCKED.
- **AC-23** (Logic, rule 17, edge case) — **GIVEN** two players' fights, each with its own fixed seed, **WHEN** both stop in the same step, **THEN** each is scored on its own in player order and each player's next zone places are the same on every run, whichever player is scored first; **WHEN** one fish escapes, **THEN** the other fight, and every later draw of its zones, is the same as in a run where the first player never fought.
- **AC-24** (Logic, edge cases) — **GIVEN** a catch result with rarity 7 from test data, **THEN** the fight uses rarity 5's numbers and a debug build logs it; **GIVEN** a Lost Legend, **THEN** its fight uses rarity 5's numbers and a landing emits `fish_landed` like any fish.
- **AC-25** (Visual, Visual/Audio and UI Requirements) — **GIVEN** fights at Common and Legendary, at Sober and under YAK LOCKED, **THEN** retained screenshots show the gauge with green and blue zones, the needle, the pulls bar, and, after a scoring stop, the needle drawn inside the zone it scored. *Waits on HUD & Catch Banner.*
- **AC-26** (Feel, Game Feel) — **GIVEN** the Godot prototype at 60 fps, **THEN** a retained frame capture shows the needle drawn stopped no more than 3 frames (50 ms) after the `fish` press (Settings & Input's budget for the whole chain), and the stop's sound starts in the same frame as the drawn stop.

- **AC-27** (Logic, rule 5, Formula 4) — **GIVEN** zones placed by the test (green 0.50–0.60, blue 0.61–0.64) and a needle at 0.5900 moving right at 1.7 sweeps/s (a Lost Legend's speed, used as a test value; the step is 0.0283), **WHEN** `fish` is pressed in the next step, **THEN** `S` (0.5900–0.6183) touches both zones, the result is `blue` (+3, not +1), and the needle is drawn at 0.6183. **GIVEN** a needle at 0.99 moving right at 1.2 sweeps/s (it bounces and ends at 0.99 moving left), green placed at 0.97–0.99 and blue at 0.995–1.0, **THEN** both are touched and the result is `blue`.
- **AC-28** (Logic, Formula 2, rule 6) — **GIVEN** a Lost Legend fight (10 pulls needed, spare 0) and a scripted player who alternates a green stop and a miss, **THEN** pulls goes 2, 1, 2, 1… with no outcome emitted; the speed after the 14th stop is 1.7 × 1.05¹⁴ = 3.3659, and after the 15th, 16th and 30th stops it is 3.4 (2 × `speed_0`), unchanged.
- **AC-29** (Logic, rules 6 and 10, Edge Cases) — **GIVEN** a stop that lands the fish, **WHEN** `catch_cancelled(p)` arrives one step later, **THEN** `needle_stopped`, `fish_landed` and `catch_resolved(landed)` were already emitted in the step of the stop, and the cancel finds no fight and emits nothing. **GIVEN** the same deciding stop and `catch_cancelled(p)` in the same step, **THEN** the cancel is handled first: no stop is scored and nothing is emitted.

**Gaps found by the `qa-lead` lens:** the guest's stop timing waits on Multiplayer (AC-23 covers only the host's own per-player handling); AC-25 needs the HUD; whether the windows feel fair at each rarity, and whether 60 s of a 1.25× needle under YAK LOCKED is funny or a slog, are playtest questions, not criteria (Game Feel); there is no project performance budget to give this system a per-step cost limit.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Difficulty between ponds** (cross-GDD review D-16). The needle is harder by rarity only, so the curve is a sawtooth with no rising baseline across ponds and areas. Add an area multiplier on speed, or leave it to gear and rarity? | Owner, with Pond & Area Travel | Alpha, after more than one pond is playable |
| 2 | **Guest stop timing in co-op.** Is a guest's stop scored on the guest's screen (fair under lag, trusts the guest) or the host's (strict, punishes lag)? The same question as Bite Timing Open Question 2. | Multiplayer GDD, owner | When Multiplayer is designed |
| 3 | **Timing assist** (Settings & Input Open Question 2). A slower needle as an accessibility option would multiply `speed_0`; it must sit outside Formula 1's gear-limit check, or that check would refuse it. | Owner, Settings & Input | After the first Godot playtest |
| 4 | **Lost Legend fight.** Rarity 5's numbers are the sketch's and provisional. Should a Lost Legend fight differ in kind (no blue, a moving zone), not just in size? | Lost Legends GDD | When that GDD is written |
| 5 | ~~**The Baitcaster's trade-off.**~~ **Closed 2026-11-23 (re-review, owner decision):** the Baitcaster's `needle_speed` is **+10%**, a faster needle as the price of further casts. Gear's costs check, AC-21 and AC-33 are edited to match (Dependencies, item 9). Consequence to watch: the Baitcaster is now the only item with a `needle_speed` number, so no shipped item slows the needle until the line and rod ladders are written. | Owner, Gear & Item Database | Closed |
| 6 | **Is the windows spread right?** The sketch's values give a Legendary a 0.079 s raw green window with no gear, 0.096 s effective with swept scoring. The first Godot playtest checks whether that is a fair test for a chill game (Game Feel, playtest question 1). | Owner | First Godot playtest |
