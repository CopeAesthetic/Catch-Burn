# Shade Sweet Spots

> **Status**: Designed — 2026-11-22 (`/design-system`, guided, lean); not yet reviewed
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean review)
> **Last Updated**: 2026-11-22
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Shade Sweet Spots is the game's one spatial decision: trees and structures on the bank throw dark wedges across the water that swing and stretch with the sun, and a line that lands in one gets a faster bite. It is computed from each pond's placed casters and the clock, so every co-op player fishes the same shade, and it disappears at night. Read it for where shade is, when there is none, and how a landing point is tested.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Day, Night & Sleep; Retro Rendering` (soft: Casting & Tangle, Player Controller)

## Overview

Shade Sweet Spots is the game's one spatial decision. Trees, brush and the dock on each pond's bank are placed by level design as **shade casters**; at any time of day each one throws a dark wedge across the water, pointing away from the sun that Retro Rendering moves across the sky (its Formula 2). Water under a wedge is a sweet spot: a line that lands there gets a faster bite (Bite Timing owns how much faster; the brief's sketch used about 2 s against 5 s in open water). Shade never changes *which* fish bites (Fish Database), and open water has no upside of its own (owner decision 2026-11-22), so the choice is simply how far to paddle for shade and how to follow it as the sun swings from east to west and the wedges lengthen toward evening. At night there is none: from the first "Getting late" warning (Day, Night & Sleep rule 4) the water goes flat, and that is the cue that night has come. The shapes are computed from the host's clock and the pond's data, never read back from the renderer, so every co-op player sees, and fishes, the same shade. This system decides where shade is; Retro Rendering draws it with its 3:1 contrast guarantee, and Bite Timing asks this system once, when the line lands, whether the bobber is in it. Without it the pond is one flat surface and the only reason to paddle anywhere is the dock.

## Detailed Design

*Specialist lens: `game-designer`'s supporting roles for this Gameplay system (`level-designer` for placement, `technical-artist` for the shapes, `systems-designer` for the geometry) were not consulted. Lean mode. Review manually before production.*

Three decisions here are the owner's (2026-11-22): shade is computed from placed casters (rule 1), the bobber is tested once at landing (rule 7), and open water has no upside (rule 8). Every number is a starting value, defined with its range in Formulas.

### Core Rules

**Where shade comes from**

1. **Shade casters are part of each pond's data** (owner decision 2026-11-22). Level design places them on the bank and on structures: each has a position on the ground, a **height** in metres and a **crown width** in metres (trees, brush, the dock, the shack). Nothing else casts shade: not the player, not a kayak, not the terrain. Casters are data in the pond's scene, read at load, and never change during play.

2. **Each caster throws one wedge on the water.** While the sun is up (rule 5), a caster's shadow is a flat wedge on the water plane: it starts at the caster's foot, as wide as its crown, points directly away from the sun's azimuth, tapers toward its tip, and is as long as the caster's height over the tangent of the sun's elevation, capped (Formula 1). The sun's azimuth and elevation are Retro Rendering's `sun_direction(time_of_day)` (its Formula 2), so the sun the player sees and the shade they fish are the same sun. The shape is a chunky wedge with a straight, unbroken edge (art bible: "big, simple wedges"), never dappled.

3. **Shade is the union of the wedges, on water only.** A point is in shade when it lies inside any wedge and on the water. Overlapping wedges are one shade; the part of a wedge over land is not shade and is not drawn (Retro Rendering edge cases).

4. **Shade follows the clock smoothly.** The wedges are recomputed from `time_of_day` every frame for drawing and at each test (rule 7). They swing from pointing west in the morning, through north at solar noon, to east in the evening (before each pond's `pond_north_deg` rotation), and are shortest around noon and longest near sunrise and dusk. They never jump: the sun path is continuous (Retro Rendering Formula 2).

**When there is shade**

5. **No shade at night** (Day, Night & Sleep rule 3). While `is_night` is true this system provides no shapes and every test returns "not in shade". Night begins at the first warning ("Getting late", 180 real seconds before midnight at the defaults), so the chime, the banner and the flat water land together. At sunrise the shade returns with the new day.

6. **Shade does not stop for menus, but its tests do.** The wedges follow the clock, so they stop when the clock stops (Settings in solo, the overnight, a scene load; Day, Night & Sleep rule 2) and move when it moves.

**The test**

7. **The bobber is tested once, when the line lands** (owner decision 2026-11-22). When a cast lands on the water, Bite Timing asks `in_shade(point)` for the landing point at that moment, and the answer holds for that whole wait, whatever the shade does afterwards. A long shadow's tip drifts about a tenth of a metre a second (Formula 2), so within a wait the answer would almost never change, and testing once means the player sees the result of their choice at once and is never punished for the sun moving (Pillar 2). A cast that lands on land or the bank is not tested (Casting & Tangle: a tangle).

8. **Shade only speeds bites** (owner decision 2026-11-22; cross-GDD review D-06). Being in shade is one yes/no fact that Bite Timing turns into a shorter wait. It never changes which fish bites, its weight or its rarity (Fish Database), and open water has no compensating bonus. The skill is reading the water and following the wedges as they move.

**Readable and fair**

9. **Every pond keeps shade within reach.** Level design places casters so that, at every daytime hour, the pond has at least `min_shade_area_m2` of shade on the water and some shade within `max_shade_distance_m` of any point a player can paddle to (Formula 3). The scene check verifies it at sample hours across the day, so no hour of a pond leaves the player with nowhere to go.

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
| Retro Rendering (Approved) | `sun_direction(time_of_day)` and the pond's `pond_north_deg` (its Formula 2) | The shade shapes on the water plane each frame, none at night | Retro Rendering owns the sun path and how shade looks (its rules 5 and 6: drawn exactly, 3:1 at casting range); this system owns where shade is |
| Bite Timing *(not designed)* | `in_shade(point)` asked once when a line lands (provisional) | true or false | Bite Timing owns how much faster a shaded bite comes; this system only answers |
| Casting & Tangle *(not designed)* | The landing point (through Bite Timing); `cast_max_m`, for the reach check (Formula 3) | — | Casting owns where the line lands and how far it can go |
| Player Controller (Approved) | The kayak's reachable water (the pond's water minus the bank collision), for the reach check | — | Player Controller owns where a kayak can go |
| HUD & Catch Banner *(not designed)* | — | Nothing directly; Bite Timing may pass the shade answer on for a hint ("Line in the shade") | The HUD owns hints |
| Multiplayer *(not designed)* | The host's clock (through Day, Night & Sleep) | Nothing: each peer computes the same shapes; the host's `in_shade` counts | Multiplayer carries the clock |
| Level design (scenes) | Each pond's shade casters and water outline | — | Level design places casters; this system's scene check (rule 9) verifies them |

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
| h | float | 0.5–40 m | scene data, per caster | The caster's height (the sketch's trees: 8–17 m) |
| cw | float | 0.5–15 m | scene data, per caster | Crown width: the wedge's width at its base |
| az, el | float | az any; el 10°–80° | Retro Rendering Formula 2 (`sun_direction(time_of_day)`, with `pond_north_deg`) | The sun's azimuth and elevation |
| shadow_max_m | float | 10–60 m | data file, default 38 | Longest a wedge may be (the browser sketch's value) |
| tip_ratio | float | 0–1 | data file, default 0.4 | The tip's width as a share of the base; 1 is the sketch's rectangle, 0 a pointed triangle |
| L | float | > 0 to `shadow_max_m` | calculated | The wedge's length |

**Output Range:** `L` from about 0.07 × `h` (sun at the 80° maximum) to `shadow_max_m`; never 0, never unbounded, because the sun never rises above 80° or sinks below 10° (Retro Rendering's load check). The load check refuses a caster with `h` or `cw` below 0.5 m (a zero-area wedge) and a `tip_ratio` outside 0–1, naming the caster or knob.
**Example:** a 12 m conifer with a 6 m crown, default sun path (`night_start_hour` 21.0). At 13:30 (solar noon, 58°): `L` = 12 / tan 58° = **7.5 m**, area 7.5 × 6 × 1.4 / 2 = 31.5 m². At 09:00 (38.2°): **15.2 m**. At 19:00 (29.5°): **21.2 m**. At 06:00 (10°): 68 m, capped to **38 m** (area 159.6 m²).

### Formula 2: The shade test

The in_shade formula is defined as:

`in_shade(p) = (not is_night) and is_water(p) and ∃ caster: (0 ≤ a ≤ L) and (|s| ≤ w(a))`, where `a = (p − c) · d`, `s = (p − c) · n`, and `w(a) = (cw / 2) × (1 − (1 − tip_ratio) × a / L)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p | point (m) | the pond | calculated (the landing point, from Bite Timing) | Where the line landed |
| is_night | bool | — | Day, Night & Sleep | True from the first warning to midnight |
| is_water(p) | bool | — | scene data (the water outline) | Whether `p` is on the water |
| a, s | float (m) | any | calculated | Distance along the wedge and across it |
| w(a) | float (m) | `tip_ratio × cw/2` to `cw/2` | calculated | The wedge's half-width at distance `a` |

**Output Range:** true or false. A point exactly on a wedge's edge is in shade (the inequalities are inclusive), so the drawn edge and the test agree to the pixel.
**Drift:** at the default 18-minute day the sun's azimuth turns about 0.2° per real second, so the tip of a 38 m wedge moves about **0.13 m/s**, roughly 0.7 m over a 5 s wait. That is why the test runs once per landing (rule 7).
**Example:** the conifer above at 09:00 (`L` 15.2 m, half-width 3 m at the base and 1.2 m at the tip). A bobber 10 m out along the wedge and 1.5 m to the side: `w(10)` = 3 × (1 − 0.6 × 10 / 15.2) = 1.82 m ≥ 1.5, so it is in shade.

### Formula 3: The pond's shade check

The shade_check formula is defined as, for every sample hour `t` from `sunrise_hour` to `night_start_hour − check_step_h` in steps of `check_step_h`:

`shade_area(t) = area((∪ wedges(t)) ∩ water) ≥ min_shade_area_m2`, and `max over q ∈ reachable_grid of dist(q, (∪ wedges(t)) ∩ water) ≤ max_shade_distance_m`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| check_step_h | float | 0.25–1 h | data file, default 0.5 | How often across the day the check samples |
| min_shade_area_m2 | float | 50–2,000 m² | data file, default 300 | Least shade a pond must have on its water at any daytime hour |
| max_shade_distance_m | float | 20–100 m | data file, default 45 | Farthest any reachable water may be from shade: a 30 m cast (`cast_max_m`, provisional) plus about 3 s of paddling at the Rental's 4.5 m/s (Player Controller) |
| reachable_grid | set of points | 2 m spacing | calculated (the water a kayak can reach) | Where a player can be |
| sunrise_hour, night_start_hour | float | 6.0; 16.5–22.5 | Day, Night & Sleep | The daytime the check covers |

**Output Range:** pass or fail per pond, run in the build's scene check. A failing pond fails the build and the message names the pond, the hour, the shade area found and the farthest reachable point from shade.
**Example:** at the defaults the check samples 06:00, 06:30 … 20:30 (30 samples). A pond with five 12 m conifers on its east bank passes in the morning (long wedges westward over the water) but fails at 16:00 if their wedges then fall on land: level design adds casters on the west bank.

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

- **If a landing point sits exactly on a wedge's edge**: it is in shade (Formula 2's inequalities are inclusive), matching the drawn edge.
- **If two wedges overlap**: the point is in shade once; the overlap is drawn once (Retro Rendering edge case). Overlap never makes shade "stronger".
- **If a wedge reaches over land**: only its part on the water is shade or drawn. A line that lands on the bank is a tangle (Casting & Tangle) and is never tested.
- **If a caster stands in the water** (a stump or a dock post): it casts normally from its foot; its wedge may cover the water on every side of it.
- **If the player or a kayak is between a caster and the water**: nothing changes. Only placed casters cast shade (rule 1).
- **If a shade wedge lies beyond casting range**: it is still shade and still drawn, fogged like any far surface; Retro Rendering's 3:1 guarantee covers only casting range.
- **If a pond has no casters, or fails the scene check**: the build fails and names the pond (Formula 3). If one is loaded anyway (a debug build), it has no shade and every test answers "not in shade".

**Co-op and look**

- **If a guest's clock lags the host's by the clock correction** (Day, Night & Sleep: a client clock never runs backwards): the guest's drawn wedges may sit a few centimetres from the host's. The host's `in_shade` answer counts, so a bobber the guest sees right on an edge may get the other answer. The gap is far smaller than any wedge, and a debug build logs any host-guest disagreement.
- **If the YAK LOCKED blur is on**: the edges look softer (Retro Rendering), but the test is unchanged. Whether the blur is part of "fishing gets harder" is Chill Meter & Smoking's call (systems index constraint D-09).
- **If the player is in the shack's Interior zone**: shade is still computed (the clock runs) but nothing on the water is in view; nothing special happens.

**Performance**

- **If a pond holds many casters**: the test and the shapes cost one check per caster. A pond holds at most `max_casters` (default 128, data file; AC-14 budget), and the scene check refuses more.

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Hard | `time_of_day`; `is_night`; `sunrise_hour` and `night_start_hour` for the scene check | No clock: the shade cannot move or end at night |
| Retro Rendering (`design/gdd/retro-rendering.md`, Approved) | Hard | `sun_direction(time_of_day)` with `pond_north_deg` (its Formula 2) | No sun: no wedges |
| Casting & Tangle (MVP, not designed) | Soft | `cast_max_m` for the scene check's distance (provisional 30 m, as Retro Rendering uses) | The provisional 30 m |
| Player Controller (`design/gdd/player-controller.md`, Approved) | Soft | The water a kayak can reach (bank collision), and the Rental's 4.5 m/s behind `max_shade_distance_m`'s rationale | The scene check samples all water |

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Bite Timing (MVP, not designed) | Hard | `in_shade(point)` once per landing (rule 7) |
| Retro Rendering (`design/gdd/retro-rendering.md`, Approved) | Soft (it draws a valid frame with no shapes) | The shade shapes each frame, none at night (its rule 5 and Interactions) |
| HUD & Catch Banner (MVP, not designed) | Soft, through Bite Timing | The shade answer, if it shows a hint |
| Multiplayer (Alpha, not designed) | Soft | Nothing replicated: each peer computes the same shapes from the host's clock (rule 10) |

**Not a dependency:** Fish Database & Spawn Tables (shade never changes what bites), Gear & Item Database (no gear changes shade), Chill Meter & Smoking (the blur is drawn, not a rule here), Interaction (E), Save/Load (nothing is saved: shade is a function of the clock and the pond).

**Bidirectional check** (2026-11-22):
- Day, Night & Sleep lists Shade Sweet Spots as a hard dependent (`time_of_day`, `phase`, `is_night`; no sweet spots at night). This matches.
- Retro Rendering lists Shade Sweet Spots under "Contracts this system owns that its dependents feed" as Hard for Shade (`sun_direction`, `pond_north_deg`) and takes the shapes. This matches.
- Fish Database says shade changes only how fast a bite comes. This matches rule 8.
- The systems index row 7 lists Day, Night & Sleep and Retro Rendering. It could add Casting & Tangle (soft) and Player Controller (soft) for the scene check. Row 9 (Bite Timing) already lists Shade Sweet Spots.

## Visual/Audio Requirements

- **Drawing belongs to Retro Rendering:** the wedges are filled with the region's Shade Water at the same light as Lit Water, with hard edges, no snap and the 3:1 guarantee at casting range (its rules 5 and 6). This system hands over polygons on the water plane each frame.
- **Casters are art:** conifers and brush as chunky low-poly shapes with one memorable feature (art bible Principle 1). The crown width in the data should match the model's silhouette from above, so the wedge looks like that tree's shadow. Land under a tree shows no shadow (no real-time shadows).
- **Night's flat water is the tell** (art bible): no extra cue is needed when shade ends; Day, Night & Sleep's chime and banner land at the same moment.
- **Audio:** none. A shaded bite is Bite Timing's and Audio's to voice.

## Game Feel

Shade should read in half a second from the kayak: dark wedges on pale water, pointing away from a sun the player can see. Following it should feel like a slow tide, not a chase: the wedges creep (about 0.1 m/s at their tips), so a player who parks in a good wedge can fish it for minutes and then nudge along it. The reward is a shorter, more satisfying wait, never a different fish, so a player who ignores shade still catches everything, just slower (Pillar 2).

**Playtest questions:** does a first-time player paddle to shade without being told (the sketch's hint line said "Paddle to the shade")? Is 2 s against 5 s enough difference to be worth the paddle? Do the long dusk wedges make the last hour before the warning feel generous?

## UI Requirements

None of its own. A hint such as "Line in the SHADE: quick bites" (the sketch's) belongs to the HUD, fed by Bite Timing. The Weather Report help (Settings & Input) should carry one line: "Shade bites faster. Follow the shadows as the sun moves." (the sketch's tip).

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
- **AC-3** (Logic, Formula 1, load check) — **GIVEN** a caster with `h` 0.4 m, one with `cw` 0, or `tip_ratio` 1.5, **WHEN** the pond loads, **THEN** each is refused with a message naming the caster or knob.
- **AC-4** (Logic, Formula 2) — **GIVEN** the caster at 09:00, **WHEN** points at (along 10 m, across 1.5 m), (along 10 m, across 1.9 m) and exactly on the edge at (along 10 m, across `w(10)` as Formula 2 computes it, about 1.82 m) are tested, **THEN** the answers are true, false and true.
- **AC-5** (Logic, rule 3) — **GIVEN** a caster on the bank whose wedge covers both land and water, **WHEN** a point on the land under it and one on the water under it are tested, **THEN** the land point is false and the water point true; **GIVEN** two overlapping wedges, **THEN** a point in the overlap is true.
- **AC-6** (Logic, rule 5) — **GIVEN** `is_night` true, **WHEN** any point under any wedge is tested and the shapes are requested, **THEN** every test is false and no shape is returned; **WHEN** the new day starts at 06:00, **THEN** shapes return.
- **AC-7** (Logic, rule 7, edge case) — **GIVEN** a line that lands in shade at 20:59:50, **WHEN** night begins during its wait, **THEN** the answer Bite Timing holds for that wait stays true; **GIVEN** a line landing on the frame night begins, **THEN** it is false.
- **AC-8** (Logic, rule 4) — **GIVEN** the caster, **WHEN** its wedge is computed every game minute from 06:00 to 20:59, **THEN** between consecutive minutes its tip moves no more than 1.0 m and its direction no more than 0.5°.
- **AC-9** (Logic, rule 10) — **GIVEN** two instances of the system with the same pond data, **WHEN** both compute shapes and tests from the same `time_of_day`, **THEN** the shapes are identical and every test agrees.
- **AC-10** (Check, Formula 3, rule 9) — **GIVEN** the MVP pond (Lil' Puffin' Pond), **WHEN** the scene check runs, **THEN** at every half hour from 06:00 to 20:30 its shade on water is at least 300 m² and no reachable 2 m grid point is farther than 45 m from shade; **GIVEN** a test pond with all casters on one bank, **THEN** the check fails and names the hour and the farthest point.
- **AC-11** (Integration, rule 7, with Bite Timing or its stub) — **GIVEN** the bobber landing in a wedge and another landing in open water at 10:00, **WHEN** Bite Timing asks, **THEN** it receives true and false once each, and no further shade query is made during either wait.
- **AC-12** (Visual, rules 2 and 5, in engine) — **GIVEN** the MVP pond, **WHEN** screenshots are taken from the kayak at 07:00, 13:30, 19:30 and 21:30, **THEN** the wedges point away from the visible sun, grow longer toward 19:30, have straight unbroken edges, and at 21:30 the water is flat. Screenshots retained.
- **AC-13** (Integration, Retro Rendering) — **GIVEN** the MVP pond at 13:30, **WHEN** a point a test reports in shade and one it reports not in shade are sampled on screen, **THEN** they are Shade Water and Lit Water respectively (the drawn shade matches the test).
- **AC-14** (Check, performance) — **GIVEN** a pond with `max_casters` (128) casters on a Steam Deck, **WHEN** shapes are computed every frame and 100 tests run in one frame, **THEN** this system adds no more than 0.2 ms to the frame.

**Gaps found by the `qa-lead` lens:** the bite-speed difference itself (2 s against 5 s) is Bite Timing's to test; whether players read the shade is a playtest question (Game Feel); AC-9 checks determinism between instances, and true co-op agreement waits for Multiplayer.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Is the bite-speed gap worth the paddle?** 2 s in shade against 5 s in open water is the sketch's; Bite Timing owns it, and the first Godot playtest decides. | Bite Timing; owner | First Godot playtest |
| 2 | **`max_casters` per pond** (128 here) is a budget guess until the North East ponds are blocked out. | Level design; performance | North East greybox |
| 3 | **Does the dock and the shack count as casters by default?** Rule 1 allows it; the MVP pond's layout decides whether the berth sits in shade at some hours (and whether that makes fishing right off the dock too easy). | Level design | MVP greybox |
| 4 | **The scene check's thresholds** (300 m², 45 m) assume a pond the size of the sketch's. Larger ponds may need them per pond. | Level design | North East greybox |
| 5 | **The engine prototype** for the look and the 3:1 gap (systems index Next Steps) should include moving wedges, to confirm they read at 270 lines through dither. | Technical artist | Before art production |
