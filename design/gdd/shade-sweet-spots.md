# Shade Sweet Spots

> **Status**: Approved 2026-11-22 (third `/design-review`, lean: APPROVED, 0 blocking, 4 recommended open: the AC-10 fixture source, the thin noon margin, AC-7's time notation, the effort row M vs L; log: `design/gdd/reviews/shade-sweet-spots-review-log.md`). Earlier: designed 2026-11-22 (`/design-system`, guided, lean); first `/design-review` (lean) 2026-11-22 found NEEDS REVISION (3 blocking, 8 recommended), all applied the same day; re-review (lean) 2026-11-22 found NEEDS REVISION (1 blocking: the scene check's defaults could not be met by bank casters on a sketch-sized pond), revised the same day. **2026-11-30, after approval, not re-reviewed:** Open Question 5 closed by the engine prototype; the stale Casting & Tangle, Bite Timing and HUD cross-references updated (Technical Setup gate, Concern 2)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean review)
> **Last Updated**: 2026-11-30
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Shade Sweet Spots is the game's one spatial decision: trees and structures on the bank throw dark wedges across the water that swing and stretch with the sun, and a line that lands in one gets a faster bite. It is computed from each pond's placed casters and the clock, so every co-op player fishes the same shade, and it disappears at night. Read it for where shade is, when there is none, and how a landing point is tested.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Day, Night & Sleep; Retro Rendering` (soft: Casting & Tangle)

## Overview

Shade Sweet Spots is the game's one spatial decision. Trees, brush and the dock on each pond's bank are placed by level design as **shade casters**; at any time of day each one throws a dark wedge across the water, pointing away from the sun that Retro Rendering moves across the sky (its Formula 2). Water under a wedge is a sweet spot: a line that lands there gets a faster bite (Bite Timing owns how much faster; the brief's sketch used about 2 s against 5 s in open water). Shade never changes *which* fish bites (Fish Database), and open water has no upside of its own (owner decision 2026-11-22), so the choice is simply how far to paddle for shade and how to follow it as the sun swings from east to west and the wedges lengthen toward evening. At night there is none: from the first "Getting late" warning (Day, Night & Sleep rule 4) the water goes flat, and that is the cue that night has come. The shapes are computed from the host's clock and the pond's data, never read back from the renderer, so every co-op player sees, and fishes, the same shade. This system decides where shade is; Retro Rendering draws it with its 3:1 contrast guarantee, and Bite Timing asks this system once, when the line lands, whether the bobber is in it. Without it the pond is one flat surface and the only reason to paddle anywhere is the dock.

## Detailed Design

*Specialist lens: `game-designer`'s supporting roles for this Gameplay system (`level-designer` for placement, `technical-artist` for the shapes, `systems-designer` for the geometry) were not consulted. Lean mode. Review manually before production.*

Three decisions here are the owner's (2026-11-22): shade is computed from placed casters (rule 1), the bobber is tested once at landing (rule 7), and open water has no upside (rule 8). Three more came from the first design review (2026-11-22): this system reads nothing from Player Controller, the dock and shack are casters only when level design flags them (rule 1), and shade ends in a deliberate one-frame cut at night (rules 4 and 5). Two came from the re-review (2026-11-22): casters standing in the water are a standard part of any pond wider than about 60 m (rule 9), and each pond's water plane is built from its water outline (rule 3). Every number is a starting value, defined with its range in Formulas and listed in Tuning Knobs.

### Core Rules

**Where shade comes from**

1. **Shade casters are part of each pond's data** (owner decision 2026-11-22). Level design places them on the bank, on structures and standing in the water (tree islands, snags, posts; rule 9): each has a position on the ground, a **height** in metres and a **crown width** in metres (trees and brush by default; the dock and the shack only when level design flags them as casters in that pond's data, off by default, so the greybox decides whether the berth is ever shaded: Open Question 3). Nothing else casts shade: not the player, not a kayak, not the terrain. Casters are data in the pond's scene, read at load, and never change during play.

2. **Each caster throws one wedge on the water.** While the sun is up (rule 5), a caster's shadow is a flat wedge on the water plane: it starts at the caster's foot, as wide as its crown, points directly away from the sun's azimuth, tapers toward its tip, and is as long as the caster's height over the tangent of the sun's elevation, capped (Formula 1). The sun's azimuth and elevation are Retro Rendering's `sun_direction(time_of_day)` (its Formula 2), so the sun the player sees and the shade they fish are the same sun. The shape is a chunky wedge with a straight, unbroken edge (art bible: "big, simple wedges"), never dappled.

3. **Shade is the union of the wedges, on water only.** A point is in shade when it lies inside any wedge and on the water. Overlapping wedges are one shade; the part of a wedge over land is not shade and is not drawn (Retro Rendering edge cases).

   **What is handed over.** The drawing handoff is the raw list of wedges: at most `max_casters` quads, one per caster, four points each in water-plane metres (base left, base right, tip right, tip left, Formula 1). This system does **not** union or clip them each frame: Retro Rendering fills every quad flat with Shade Water (overdraw is the union, so overlap is never darker) and draws only the part on the water plane (its edge cases). Only the build's scene check (Formula 3) computes the real union and its area, offline.

   **What "water" means.** `is_water(p)` reads the pond's one **water outline** in its scene data: a polygon with islands as holes. Casting & Tangle decides a tangle by calling `is_water` on this same outline (its rule 6), so the two systems never disagree at the shoreline. The pond's **water plane**, which Retro Rendering draws shade on (its rule 5 and edge cases), is built from the same outline by level design (re-review decision 2026-11-22), so the shade drawn at the bank is the shade the test answers (AC-13).

4. **Shade follows the clock smoothly.** The wedges are recomputed from `time_of_day` every frame for drawing and at each test (rule 7). They swing from pointing west in the morning, through north at solar noon, to east in the evening (before each pond's `pond_north_deg` rotation), and are shortest around noon and longest near sunrise and dusk. While the sun is up they never jump: the sun path is continuous (Retro Rendering Formula 2). The one exception is the cut at night (rule 5).

**When there is shade**

5. **No shade at night** (Day, Night & Sleep rule 3). While `is_night` is true this system provides no shapes and every test returns "not in shade". Night begins at the first warning ("Getting late", 180 real seconds before midnight at the defaults), so the chime, the banner and the flat water land together. **The cut is deliberate and takes one frame** (design review decision 2026-11-22): the last daytime frame shows wedges up to `shadow_max_m` long (the sun is at its minimum height at 20:59 at the defaults), and the next frame shows flat water, with no fade. The abrupt end is the cue that night has come, and Retro Rendering draws exactly what it receives (its edge cases). At sunrise the shade returns with the new day.

6. **Shade stops with the clock.** The wedges follow the clock, so they stop when the clock stops (Settings in solo, the overnight, a scene load; Day, Night & Sleep rule 2) and move when it moves. No test happens while it is stopped, because no line can land.

**The test**

7. **The bobber is tested once, when the line lands** (owner decision 2026-11-22). When a cast lands on the water, Bite Timing asks `in_shade(point)` for the landing point at that moment, and the answer holds for that whole wait, whatever the shade does afterwards. A long shadow's tip drifts about a tenth of a metre a second (Formula 2), so within a wait the answer would almost never change, and testing once means the player sees the result of their choice at once and is never punished for the sun moving (Pillar 2). A cast that lands on land or the bank is not tested (Casting & Tangle: a tangle).

8. **Shade only speeds bites** (owner decision 2026-11-22; cross-GDD review D-06). Being in shade is one yes/no fact that Bite Timing turns into a shorter wait. It never changes which fish bites, its weight or its rarity (Fish Database), and open water has no compensating bonus. The skill is reading the water and following the wedges as they move.

**Readable and fair**

9. **Every pond keeps shade within reach.** Level design places casters so that, at every daytime hour, the pond has at least `min_shade_area_m2` of shade on the water and some shade within `max_shade_distance_m` of any water point (Formula 3). Bank casters alone cannot do this on any pond wider than about 60 m: at noon a bank tree's wedge reaches only a few metres onto the water, and the middle of the pond lies more than `max_shade_distance_m` from any bank (Formula 3, "Noon is the binding hour"). **Casters standing in the water are therefore a standard part of such a pond, not an exception** (re-review decision 2026-11-22): tree islands, snags or posts in its middle. Both thresholds may be overridden per pond in its scene data, within their safe ranges (Tuning Knobs), for a pond much larger or smaller than the sketch's; the scene check refuses an override outside them. The scene check verifies all of this at sample hours across the day, so no hour of a pond leaves the player with nowhere to go.

10. **The same shade for everyone.** Shade is a pure function of the pond's casters, its `pond_north_deg` and the clock, so every co-op peer computes the same wedges from the host's clock. The host's answer to `in_shade` is the one that counts, because the host rolls every catch (Fish Database). A guest's drawn shade may lag the host's by the clock correction (Day, Night & Sleep edge case), which is far smaller than the width of a wedge.

### States and Transitions

| State | Shapes provided | `in_shade` answers | Entered when |
|---|---|---|---|
| **Day** | The wedges for the current `time_of_day` | Inside any wedge on water: true | `is_night` false (from sunrise, 06:00) |
| **Night** | None | Always false | `is_night` true (from the first warning to midnight) |

The transition is driven only by Day, Night & Sleep's `is_night`. During the overnight and while the clock is stopped, the state does not change; the next day starts in Day.

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Day, Night & Sleep (Approved) | `time_of_day`; `is_night` | — | Day, Night & Sleep owns the clock and when night begins |
| Retro Rendering (Approved) | `sun_direction(time_of_day)` and the pond's `pond_north_deg` (its Formula 2) | The raw wedges (at most `max_casters` quads, rule 3) each frame, none at night | Retro Rendering owns the sun path and how shade looks (its rules 5 and 6: drawn exactly, 3:1 at casting range); this system owns where shade is |
| Bite Timing (Approved) | `in_shade(point)` asked once when a line lands (Bite Timing rule 2) | true or false | Bite Timing owns how much faster a shaded bite comes; this system only answers |
| Casting & Tangle (Approved) | The landing point (through Bite Timing); `cast_max_m` (29.9 m), for the reach check (Formula 3); `is_water(point)` asked once when a flight ends (Casting & Tangle rule 6) | true or false from `is_water`, over the pond's one water outline (rule 3) | Casting owns where the line lands and how far it can go; this system owns `is_water`; the pond's scene owns the outline |
| HUD & Catch Banner (Approved) | — | Nothing directly; Bite Timing may pass the shade answer on for a hint ("Line in the shade") | The HUD owns hints |
| Multiplayer *(not designed)* | The host's clock (through Day, Night & Sleep) | Nothing: each peer computes the same shapes; the host's `in_shade` counts | Multiplayer carries the clock |
| Level design (scenes) | Each pond's shade casters (bank and in the water), its water outline and any threshold overrides | The water plane is built from the outline (rule 3) | Level design places casters; this system's scene check (rule 9) verifies them |

## Formulas

All `data file` values live in the shade config resource and in each pond's scene data, not in code. The `systems-designer` lens was applied in this conversation (lean mode runs it for Formulas); approved by the owner 2026-11-22.

### Formula 1: A caster's wedge

The shade_wedge formula is defined as:

`L = min(shadow_max_m, h / tan(el))`
`d = −(sin(az), −cos(az))` on the water plane (the horizontal direction away from the sun; +X east, −Z north, as Retro Rendering Formula 2)
`wedge = quad(c − n × cw/2, c + n × cw/2, c + d × L + n × tip_ratio × cw/2, c + d × L − n × tip_ratio × cw/2)`, where `n` is `d` turned 90°
`area = L × cw × (1 + tip_ratio) / 2`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| c | point (m) | on the pond | scene data, per caster | The caster's foot |
| h | float | `min_caster_m` (0.5) to 40 m | scene data, per caster | The caster's height (the sketch's trees: 8–17 m) |
| cw | float | `min_caster_m` (0.5) to 15 m | scene data, per caster | Crown width: the wedge's width at its base |
| az, el | float | az any; el 5°–80° (10° to 58° at the defaults) | Retro Rendering Formula 2 (`sun_direction(time_of_day)`, with `pond_north_deg`) | The sun's azimuth and elevation. Its `sun_elev_min_deg` is 5–20 and `sun_elev_max_deg` 30–80, so `el` stays within 5°–80° |
| shadow_max_m | float | 10–60 m | data file, default 38 | Longest a wedge may be (the browser sketch's value) |
| tip_ratio | float | 0–1 | data file, default 0.4 | The tip's width as a share of the base; 1 is the sketch's rectangle, 0 a pointed triangle |
| L | float | > 0 to `shadow_max_m` | calculated | The wedge's length |

**Output Range:** `L` from about 0.18 × `h` (1 / tan 80°, the sun at the data range's 80° maximum) to `shadow_max_m`; at the defaults (58° at noon) the shortest is 0.62 × `h`. It is never 0 and never unbounded, because the sun never rises above `sun_elev_max_deg` (at most 80°) or sinks below `sun_elev_min_deg` (at least 5°, Retro Rendering's load check). The load check refuses a caster with `h` or `cw` below `min_caster_m` (0.5, a zero-area wedge), `h` above 40 m or `cw` above 15 m, and a `tip_ratio` outside 0–1, naming the caster or knob.
**Example:** a 12 m conifer with a 6 m crown, default sun path (`night_start_hour` 21.0). At 13:30 (solar noon, 58°): `L` = 12 / tan 58° = **7.5 m**, area 7.5 × 6 × 1.4 / 2 = 31.5 m². At 09:00 (38.2°): **15.2 m**. At 19:00 (29.5°): **21.2 m**. At 06:00 (10°): 68 m, capped to **38 m** (area 159.6 m²).

### Formula 2: The shade test

The in_shade formula is defined as:

`in_shade(p) = (not is_night) and is_water(p) and ∃ caster: (−ε ≤ a ≤ L + ε) and (|s| ≤ w(a) + ε)`, with `ε = edge_epsilon_m`, where `a = (p − c) · d`, `s = (p − c) · n`, and `w(a) = (cw / 2) × (1 − (1 − tip_ratio) × a / L)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p | point (m) | the pond | calculated (the landing point, from Bite Timing) | Where the line landed |
| is_night | bool | — | Day, Night & Sleep | True from the first warning to midnight |
| is_water(p) | bool | — | scene data (the water outline) | Whether `p` is on the water |
| a, s | float (m) | any | calculated | Distance along the wedge and across it |
| w(a) | float (m) | `tip_ratio × cw/2` to `cw/2` | calculated | The wedge's half-width at distance `a` |
| edge_epsilon_m | float | 0.00001–0.001 m | data file, default 0.0001 | The tolerance that makes the edge inclusive in floating point |

**Output Range:** true or false. A point on a wedge's edge is in shade: the inequalities are inclusive with a tolerance of `edge_epsilon_m` (0.1 mm), so rounding after rotating a point into the wedge's frame can never turn an edge point into "not in shade". The drawn wedge is the exact quad (Retro Rendering rule 5), and the tolerance is far below one internal pixel, so a player cannot see the difference between the drawn edge and the test.
**Drift:** at the default 18-minute day the sun's azimuth turns about 0.2° per real second, so the tip of a 38 m wedge moves about **0.13 m/s**, roughly 0.7 m over a 5 s wait. That is why the test runs once per landing (rule 7).
**Example:** the conifer above at 09:00 (`L` 15.2 m, half-width 3 m at the base and 1.2 m at the tip). A bobber 10 m out along the wedge and 1.5 m to the side: `w(10)` = 3 × (1 − 0.6 × 10 / 15.2) = 1.82 m ≥ 1.5, so it is in shade.

### Formula 3: The pond's shade check

The shade_check formula is defined as, for every sample hour `t` from `sunrise_hour` to `night_start_hour − check_step_h` in steps of `check_step_h`:

`shade_area(t) = area((∪ wedges(t)) ∩ water) ≥ min_shade_area_m2`, and `max over q ∈ reachable_grid of dist(q, (∪ wedges(t)) ∩ water) ≤ max_shade_distance_m`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| check_step_h | float | 0.25–1 h | data file, default 0.5 | How often across the day the check samples |
| min_shade_area_m2 | float | 50–2,000 m² | data file, default 300; a pond's scene data may override, within this range | Least shade a pond must have on its water at any daytime hour |
| max_shade_distance_m | float | 20–100 m | data file, default 45; a pond's scene data may override, within this range | Farthest any water may be from shade: a 29.9 m cast (`cast_max_m`, Casting & Tangle Formula 4) plus about 3 s of paddling at the Rental's 4.5 m/s (`paddle_max_base`). A rationale only: this check reads no Player Controller data |
| reachable_grid | set of points | 2 m spacing | calculated from the pond's water outline | Every grid point on the water. This is conservative: it includes water by the bank a kayak cannot reach, so the check is never looser than the game |
| sunrise_hour, night_start_hour | float | 6.0; 16.5–22.5 | Day, Night & Sleep | The daytime the check covers |

**Output Range:** pass or fail per pond, run in the build's scene check. A failing pond fails the build and the message names the pond, the hour, the shade area found and the farthest reachable point from shade. A per-pond override outside its knob's safe range also fails the check, naming the pond and the value.
**Example:** at the defaults the check samples 06:00, 06:30 … 20:30 (30 samples). A pond with five 12 m conifers on its east bank gets plenty of shade area in the morning (long wedges westward over the water) but fails at 16:00 if their wedges then fall on land: level design adds casters on the west bank.

**Noon is the binding hour.** At 13:30 (58°) a 12 m conifer with a 6 m crown throws only a 7.5 m wedge of 31.5 m², and at `pond_north_deg` 0 it falls north of the tree, so only trees on the bank toward the noon sun (the south bank) shade water, and only the few metres of wedge past the shoreline. Reaching 300 m² then takes about ten such wedges wholly over water, and every water point must lie within 45 m of one. The far side of any pond more than about 60 m across (measured away from the bank toward the noon sun) is more than 45 m from shade cast from its banks, so such a pond needs casters standing in the water (rule 9).

**The sketch pond, checked** (re-review 2026-11-22). The browser sketch's pond is about 120 m across (bank 43–73 m from its middle, about 12,300 m² of water) with 74 bank trees, 8–17 m tall and set 1.8–11 m back from the water, and a treeless beach and dock on the south bank. With bank trees only it **fails at every hour**: 45 m² of shade at 13:30 and water up to 86 m from shade (65 m even at 06:00). Even a 17 m tree every 3 m around the whole shore leaves the middle 46 m from noon shade. Adding **nine casters standing in the water** (12 m tall, 6 m crown: one in the middle and eight in a ring about 32 m out) makes it **pass all 30 samples**, with at least 326 m² of shade and no water farther than 38 m from it. This is the starting pattern for a sketch-sized pond; level design tunes it in the greybox (Open Question 4).

**Feedback loops:** none. Shade feeds Bite Timing's wait; nothing feeds back into where shade is.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**Timing**

- **If a line lands on the same frame night begins**: `is_night` is read at the test, so the answer is "not in shade". The bite is a night bite (Bite Timing).
- **If a line lands in shade at 20:59 and night begins during the wait**: the answer given at landing holds for that whole wait (rule 7). The next cast is tested at night.
- **If the clock is held at 24:00 in the midnight grace**: `is_night` is true, so there is no shade and every test answers "not in shade".
- **If the clock is stopped** (Settings in solo, the overnight, a load): the wedges stop with it; no test happens while it is stopped, because no line lands.
- **If Day, Night & Sleep moves Night earlier or later** (`night_start_hour` 16.5–22.5): the sun's day stretches or shrinks with it (Retro Rendering Formula 2), the wedges follow, and the scene check samples the new daytime (Formula 3).

**Geometry**

- **If a landing point sits on a wedge's edge** (within `edge_epsilon_m`, 0.1 mm): it is in shade (Formula 2's inequalities are inclusive with that tolerance), matching the drawn edge.
- **If two wedges overlap**: the point is in shade once; the overlap is drawn once (Retro Rendering edge case). Overlap never makes shade "stronger".
- **If a wedge reaches over land**: only its part on the water is shade or drawn. A line that lands on the bank is a tangle (Casting & Tangle) and is never tested.
- **If a caster stands in the water** (a tree island, a snag or a dock post; standard on any pond wider than about 60 m, rule 9): it casts normally from its foot, like any caster. Its wedge is one quad that starts at the foot and runs away from the sun, so the water on the sun's side of it stays lit even if its crown overhangs that water. A level designer who wants shade on that side places another caster there.
- **If the water outline and Casting & Tangle's idea of "land" disagree at the shoreline**: they should not, because both read the pond's one water outline (rule 3). If Casting decides a point is water and the outline says land, the test answers "not in shade" and a debug build logs the point.
- **If the player or a kayak is between a caster and the water**: nothing changes. Only placed casters cast shade (rule 1).
- **If a shade wedge lies beyond casting range**: it is still shade and still drawn, fogged like any far surface; Retro Rendering's 3:1 guarantee covers only casting range.
- **If a pond has no casters, or fails the scene check**: the build fails and names the pond (Formula 3). If one is loaded anyway (a debug build), it has no shade and every test answers "not in shade".

**Co-op and look**

- **If a guest's clock lags the host's by the clock correction** (Day, Night & Sleep: a client clock never runs backwards): the guest's drawn wedges may sit a few centimetres from the host's. The host's `in_shade` answer counts, so a bobber the guest sees right on an edge may get the other answer. The gap is far smaller than any wedge, and a debug build logs any host-guest disagreement.
- **If the YAK LOCKED blur is on**: the edges look softer (Retro Rendering), but the test is unchanged. Whether the blur is part of "fishing gets harder" is Chill Meter & Smoking's call (systems index constraint D-09).
- **If the player is in the shack's Interior zone**: shade is still computed (the clock runs) but nothing on the water is in view; nothing special happens.

**Performance**

- **If a pond holds many casters**: the test and the shapes cost one check per caster. A pond holds at most `max_casters` (default 128, data file; AC-14 budget), and the scene check refuses more, naming the pond and its count (AC-16).

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Hard | `time_of_day`; `is_night`; `sunrise_hour` and `night_start_hour` for the scene check | No clock: the shade cannot move or end at night |
| Retro Rendering (`design/gdd/retro-rendering.md`, Approved) | Hard | `sun_direction(time_of_day)` with `pond_north_deg` (its Formula 2) | No sun: no wedges |
| Casting & Tangle (`design/gdd/casting-tangle.md`, Approved) | Soft | `cast_max_m` for the scene check's distance (29.9 m, its Formula 4) | The scene check has no reach distance; the water outline and `is_water` are unaffected |

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Casting & Tangle (MVP, Approved) | Hard | `is_water(point)` over the pond's one water outline (rule 3), once per flight end; it keeps no copy of the outline (Casting & Tangle rule 6, AC-12) |
| Bite Timing (MVP, Approved) | Hard | `in_shade(point)` once per landing (rule 7); it turns the answer into the 3 s shorter wait (Bite Timing Formula 1) |
| Retro Rendering (`design/gdd/retro-rendering.md`, Approved) | Soft (it draws a valid frame with no shapes) | The shade shapes each frame, none at night (its rule 5 and Interactions) |
| HUD & Catch Banner (MVP, Approved) | Soft, through Bite Timing | The shade answer, if it shows a hint |
| Multiplayer (Alpha, not designed) | Soft | Nothing replicated: each peer computes the same shapes from the host's clock (rule 10) |

**Not a dependency:** Player Controller (design review 2026-11-22: shade is a place on the water, the scene check reads the pond's own water outline, and Player Controller's own "Not a dependency" paragraph says the same; `paddle_max_base` is cited only as the rationale for `max_shade_distance_m`), Fish Database & Spawn Tables (shade never changes what bites), Gear & Item Database (no gear changes shade; its `sweet_spot_bonus` scales Bite Timing's wait, not where shade is), Chill Meter & Smoking (the blur is drawn, not a rule here), Interaction (E), Save/Load (nothing is saved: shade is a function of the clock and the pond).

**Bidirectional check** (2026-11-22):
- Day, Night & Sleep lists Shade Sweet Spots as a hard dependent (`time_of_day`, `phase`, `is_night`; no sweet spots at night). This matches.
- Retro Rendering lists Shade Sweet Spots under "Contracts this system owns that its dependents feed" as Hard for Shade (`sun_direction`, `pond_north_deg`) and takes the shapes. This matches.
- Fish Database says shade changes only how fast a bite comes. This matches rule 8.
- Player Controller says Shade Sweet Spots reads nothing from it (its "Not a dependency" paragraph). Shade no longer lists Player Controller, so this matches.
- The systems index row 7 lists Day, Night & Sleep, Retro Rendering and Casting & Tangle (soft). Row 9 (Bite Timing) already lists Shade Sweet Spots.
- Casting & Tangle (checked 2026-11-30) lists Shade Sweet Spots as Hard for `is_water` and Soft for `cast_max_m` (its Dependencies), and the systems index row 8 lists Shade Sweet Spots. This system now lists Casting as a Hard dependent for `is_water`. This matches.

## Tuning Knobs

Every value lives in the shade config resource or in a pond's scene data, never in code. Per-caster values (`position`, `h`, `cw`, the dock/shack flag) are level design's, set per pond.

| Knob | Default | Safe range | Affects | Formula |
|---|---|---|---|---|
| `shadow_max_m` | 38 m | 10–60 m | How far dawn and dusk wedges reach: higher is more shade, further out | F1 |
| `tip_ratio` | 0.4 | 0–1 | The wedge's shape: 0 a point, 1 the sketch's rectangle. Wider tips mean more shade area | F1, F2 |
| `min_caster_m` | 0.5 m | 0.25–1 m | Smallest `h` or `cw` a caster may have (load check) | F1 |
| `edge_epsilon_m` | 0.0001 m | 0.00001–0.001 m | Floating-point tolerance on the edge. Above 1 mm the test no longer matches the drawn edge | F2 |
| `check_step_h` | 0.5 h | 0.25–1 h | How closely the scene check samples the day (30 sampled hours at the default; 30 game minutes is 30 real seconds) | F3 |
| `min_shade_area_m2` | 300 m² | 50–2,000 m² | How much shade a pond must hold at any daytime hour (per-pond override allowed, within this range) | F3 |
| `max_shade_distance_m` | 45 m | 20–100 m | How far any water may be from shade (per-pond override allowed, within this range). At 45 m, a pond more than about 60 m across needs casters standing in the water (rule 9) | F3 |
| `max_casters` | 128 | 32–512 | A pond's caster budget, against AC-14's 0.2 ms | F1, F2 |

## Visual/Audio Requirements

- **Drawing belongs to Retro Rendering:** the wedges are filled with the region's Shade Water at the same light as Lit Water, with hard edges, no snap and the 3:1 guarantee at casting range (its rules 5 and 6). This system hands over the raw wedge quads (rule 3) each frame; Retro Rendering fills them flat, which makes the union, and draws only the part on the water.
- **Casters are art:** conifers and brush as chunky low-poly shapes with one memorable feature (art bible Principle 1). The casters standing in the water (rule 9) need art of their own: small tree islands, dead snags, old posts. The crown width in the data should match the model's silhouette from above, so the wedge looks like that tree's shadow. Land under a tree shows no shadow (no real-time shadows).
- **Night's flat water is the tell** (art bible): no extra cue is needed when shade ends; Day, Night & Sleep's chime and banner land at the same moment, and the wedges disappear in a single frame (rule 5).
- **Audio:** none. A shaded bite is Bite Timing's and Audio's to voice.

## Game Feel

Shade should read in half a second from the kayak: dark wedges on pale water, pointing away from a sun the player can see. Following it should feel like a slow tide, not a chase: the wedges creep (about 0.1 m/s at their tips), so a player who parks in a good wedge can fish it for a minute or two (a 6 m wedge 20 m out sweeps past a fixed point in about that long) and then nudge along it. The reward is a shorter, more satisfying wait, never a different fish, so a player who ignores shade still catches everything, just slower (Pillar 2).

**Playtest questions:** does a first-time player paddle to shade without being told (the sketch's hint line said "Paddle to the shade")? Is 2 s against 5 s enough difference to be worth the paddle? Do the long dusk wedges make the last hour before the warning feel generous?

## UI Requirements

None of its own. A hint such as "Line in the SHADE: quick bites" (the sketch's) belongs to the HUD, fed by Bite Timing. The Flip Phone's Weather Report page (owned by Flip Phone & FishMail; Settings & Input only supplies the bindings it lists) should carry one line: "Shade bites faster. Follow the shadows as the sun moves." (the sketch's tip).

## Cross-References

| Document | Section | What this GDD uses |
|---|---|---|
| Game brief (`design/game-brief.md`) | Sweet spots; Reading the pond; First minute | Tree shadows on the water are sweet spots where bites come faster; shade moves with the sun |
| Game concept (`design/gdd/game-concept.md`) | Key Dynamics; Core Mechanics 4; Pillars 2, 4, 5 | "Players read the shade and follow it across the pond as the sun moves" |
| Art bible (`design/art/art-bible.md`) | Principle 3; Shape Language (shadows as big, simple wedges); Night water | Wedges with unbroken edges; flat water at night |
| Retro Rendering (`design/gdd/retro-rendering.md`) | Rules 5, 6; Formula 2 (`sun_direction`, `pond_north_deg`); edge cases on shade | The sun path; drawn exactly; union and water-only drawing |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rule 3 (Night's rule effect), rule 4 (Night begins at the first warning) | No shade at night |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | What never changes which fish bites | Shade changes only how fast |
| Browser sketch (`prototypes/catch-n-burn/index.html`, `config.js`) | `inShade`, `shadowLen`, `shadow_max`, `bite_shade`, `bite_open` | The rectangle model, the 38 m cap, the test at landing |
| Systems index (`design/gdd/systems-index.md`) | Row 7; High-Risk Systems (compute shade from sun and tree positions); Constraints from the Cross-GDD Review (D-06) | Computed, not rendered; open water has no upside |

## Acceptance Criteria

Checked against the `qa-lead` lens in this conversation (lean mode runs it for Acceptance Criteria). Story types: **Logic** needs an automated unit test in `tests/unit/shade/`; **Integration** a test or documented playtest; **Visual** retained screenshots in `production/qa/evidence/` with lead sign-off; **Check** a scripted inspection. Fixtures: a flat test pond, `pond_north_deg` 0, the default sun path (`night_start_hour` 21.0), and single test casters.

- **AC-1** (Logic, Formula 1) — **GIVEN** a caster with `h` 12 m and `cw` 6 m, **WHEN** wedges are computed at 13:30, 09:00, 19:00 and 06:00, **THEN** their lengths are 7.5, 15.2, 21.2 and 38.0 m (± 0.1) and the 13:30 area is 31.5 m² (± 0.2).
- **AC-2** (Logic, Formula 1, rule 2) — **GIVEN** the same caster, **WHEN** the wedge is computed at 09:00 and at 19:00, **THEN** it points away from the sun's azimuth (west of north in the morning, east of north in the evening) and its base half-width is 3.0 m and tip half-width 1.2 m.
- **AC-3** (Logic, Formula 1, load check) — **GIVEN** a caster with `h` 0.4 m, one with `cw` 0, one with `h` 41 m, one with `cw` 16 m, or `tip_ratio` 1.5, **WHEN** the pond loads, **THEN** each is refused with a message naming the caster or knob.
- **AC-4** (Logic, Formula 2) — **GIVEN** the caster at 09:00 (`w(10)` about 1.816 m) and `edge_epsilon_m` 0.0001, **WHEN** points at (along 10 m, across 1.5 m), (along 10 m, across 1.9 m), (along 10 m, across `w(10) − 0.001` m), (along 10 m, across `w(10)`, built in the wedge's own frame and then rotated into world space) and (along 10 m, across `w(10) + 0.001` m) are tested, **THEN** the answers are true, false, true, true and false. The same holds for a pond rotated by `pond_north_deg` 37°, so rotation error cannot flip the edge point.
- **AC-5** (Logic, rule 3) — **GIVEN** a caster on the bank whose wedge covers both land and water, **WHEN** a point on the land under it and one on the water under it are tested, **THEN** the land point is false and the water point true; **GIVEN** two overlapping wedges, **THEN** a point in the overlap is true.
- **AC-6** (Logic, rule 5) — **GIVEN** `is_night` true, **WHEN** any point under any wedge is tested and the shapes are requested, **THEN** every test is false and no shape is returned; **WHEN** the clock crosses `night_start_hour` (21:00 at the defaults), **THEN** the last frame before returns the wedges and the first frame after returns none, in one frame with no fade (rule 5); **WHEN** the new day starts at 06:00, **THEN** shapes return.
- **AC-7** (Logic, rule 7, edge case) — **GIVEN** a line that lands in shade at 20:59:50, **WHEN** night begins during its wait, **THEN** the answer Bite Timing holds for that wait stays true; **GIVEN** a line landing on the frame night begins, **THEN** it is false.
- **AC-8** (Logic, rule 4) — **GIVEN** the caster, **WHEN** its wedge is computed every game minute from 06:00 to 20:59, **THEN** between consecutive minutes its tip moves no more than 1.0 m and its direction no more than 0.5°.
- **AC-9** (Logic, rule 10) — **GIVEN** two instances of the system with the same pond data, **WHEN** both compute shapes and tests from the same `time_of_day`, **THEN** the shapes are identical and every test agrees.
- **AC-10** (Check, Formula 3, rule 9) — **GIVEN** the MVP pond (Lil' Puffin' Pond), **WHEN** the scene check runs, **THEN** at every half hour from 06:00 to 20:30 its shade on water is at least 300 m² and no 2 m grid point on the water is farther than 45 m from shade (the pond's defaults, unless its scene data overrides them); **GIVEN** a test pond with all casters on one bank, **THEN** the check fails and names the hour and the farthest point; **GIVEN** the sketch-pond fixture (Formula 3, "The sketch pond, checked") with bank trees only, **THEN** it fails, and with its nine water casters added **THEN** it passes all 30 samples; **GIVEN** a pond whose scene data overrides `max_shade_distance_m` to 120 m, **THEN** the check fails and names the pond and the value.
- **AC-11** (Integration, rule 7, with Bite Timing or its stub) — **GIVEN** the bobber landing in a wedge and another landing in open water at 10:00, **WHEN** Bite Timing asks, **THEN** it receives true and false once each, and no further shade query is made during either wait.
- **AC-12** (Visual, rules 2 and 5, in engine) — **GIVEN** the MVP pond, **WHEN** screenshots are taken from the kayak at 07:00, 13:30, 19:30, 20:59 and 21:30, **THEN** the wedges point away from the visible sun, grow longer toward 19:30 and 20:59, have straight unbroken edges, and at 21:30 the water is flat (the one-frame cut itself is tested by AC-6). Screenshots retained.
- **AC-13** (Integration, Retro Rendering) — **GIVEN** the MVP pond at 13:30, **WHEN** a point a test reports in shade and one it reports not in shade are sampled on screen, **THEN** they are Shade Water and Lit Water respectively (the drawn shade matches the test); **GIVEN** a wedge crossing the shoreline, **WHEN** a water point within 0.5 m of the outline under the wedge and a land point within 0.5 m of it under the wedge are sampled, **THEN** the water point is drawn as Shade Water and tests true, and the land point shows no Shade Water and tests false (the water plane is the water outline, rule 3).
- **AC-14** (Check, performance) — **GIVEN** a pond with `max_casters` (128) casters on a Steam Deck, **WHEN** shapes are computed every frame and 100 tests run in one frame, **THEN** this system adds no more than 0.2 ms to the frame, as the mean and the worst of 600 profiled frames, with no per-frame polygon union or clip (rule 3).
- **AC-15** (Logic, rule 6) — **GIVEN** the clock stopped at 10:00 (Settings in solo), **WHEN** shapes are requested at two different real times, **THEN** the wedges are identical; **WHEN** the clock resumes, **THEN** they move on from where they stopped.
- **AC-16** (Check, edge case, rule 1) — **GIVEN** a test pond with 129 casters (`max_casters` 128), **WHEN** the scene check runs, **THEN** it fails and names the pond and the count; **GIVEN** a caster flagged as the dock with the flag off, **THEN** it casts nothing, and with the flag on it casts like any caster.
- **AC-17** (Check, rule 3, edge case) — **GIVEN** a wedge crossing the shoreline of a pond with an island in its outline, **WHEN** `in_shade` is tested on the water, on the bank and on the island, **THEN** only the water point is true.

**Gaps found by the `qa-lead` lens:** the bite-speed difference itself (2 s against 5 s) is Bite Timing's to test; whether players read the shade is a playtest question (Game Feel); AC-9 checks determinism between instances, and true co-op agreement waits for Multiplayer.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Is the bite-speed gap worth the paddle?** 2 s in shade against 5 s in open water is the sketch's; Bite Timing owns it, and the first Godot playtest decides. | Bite Timing; owner | First Godot playtest |
| 2 | **`max_casters` per pond** (128 here) is a budget guess until the North East ponds are blocked out. | Level design; performance | North East greybox |
| 3 | **Should the MVP pond flag the dock and shack as casters?** Decided 2026-11-22: allowed per pond, off by default. The MVP pond's layout decides whether turning it on puts the berth in shade at some hours (and so makes fishing right off the dock too easy). | Level design | MVP greybox |
| 4 | **How should each pond meet the scene check?** At the defaults (300 m², 45 m) a sketch-sized pond needs casters standing in the water (re-review 2026-11-22: nine pass it, Formula 3). The questions are how many each pond needs, whether they read well from the kayak, and how often a pond needs a per-pond override instead. | Level design | MVP greybox; North East greybox |
| 5 | ~~**The engine prototype** for the look and the 3:1 gap (systems index Next Steps) should include moving wedges, to confirm they read at 270 lines through dither.~~ **Closed 2026-11-30** (engine prototype, `prototypes/retro-shade-concept/REPORT.md`, PROCEED): moving wedges stay hard-edged through the 5-bit dither at 270 lines, and the owner judged far wedges (beyond about 15 m) to read as cast spots, though from kayak height they are thin bands. | Technical artist | Done |
