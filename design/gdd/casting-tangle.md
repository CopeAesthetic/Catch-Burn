# Casting & Tangle

> **Status**: Approved 2026-11-22 (first `/design-review`, lean: APPROVED, 0 blocking, 11 recommended open; log: `design/gdd/reviews/casting-tangle-review-log.md`). Designed 2026-11-22 (`/design-system`, guided, lean; CD-GDD-ALIGN skipped, lean mode). Later edits from neighbouring GDDs (Hunger, Reel-in Needle, HUD) made after approval, not re-reviewed. 2026-11-30: status line and stale Dependencies labels updated (Technical Setup gate, Concern 2); "minimum text size" reference dropped (owner decision, cross-GDD review C4-02); no rule changed
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-30
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Casting & Tangle is the first beat of every catch: the player holds `fish` to charge a throw and releases it to cast the line where they are looking, farther the longer they held. A line that lands on water goes on to Bite Timing; one that lands on land tangles, and a short mash that cannot be failed frees it. It gives the game its one choice of where to fish, lets gear feel like a better throw, and keeps every failure soft and funny (Pillar 2).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Player Controller; Gear & Item Database; Settings & Input; Shade Sweet Spots` (soft: Bite Timing, Hunger, Munchies & Drunk)

## Overview

Casting & Tangle is the first beat of every catch. The player holds `fish` to charge a throw and lets go to cast it: the line flies out along where they are looking, farther the longer they held, up to a longest cast. Where it lands decides what happens next. On water, the line is out and Bite Timing takes over with the landing point. Anywhere that is not water (the bank, the dock, an island) the line tangles, and the player mashes `fish` until it comes free, a few seconds of silly effort and nothing lost. The system owns the charge, the throw's distance and flight, the water-or-land test at the landing, the tangle and its press count, and the one fact every other system needs about a line: whether a player has one out. It does not decide when a fish bites, which fish, or what the needle does. Gear changes how far a full charge throws and how fast a tangle frees; two accessibility options (toggle the charge, hold to free a tangle) change how the player operates it, never what it does.

It exists because the cast is the player's only choice of *where*. The pond's one spatial decision, the moving shade, is only a decision if the player can put the line in it, and the throw's reach is the number the rest of the game is sized around: the fog starts just past it, and the shade must lie within a short paddle of any water. The tangle is the game's smallest failure, a comic setback in the first seconds of a catch (Pillar 2), and the line's "out" state is what keeps the kayak still and the dock's "Get out" dimmed. Every cast is per player and works solo (Pillar 5).

## Detailed Design

### Core Rules

1. **One line per player, and this system owns it.** Each player has at most one line, in exactly one state (States and Transitions). Everything here is per player and uses no random numbers: the same look direction, charge and loadout always give the same landing point, so a host can compute any player's cast (Pillar 5) and a test can fix the result.

2. **A charge starts only in the kayak, on a fresh press.** `fish` starts a charge when all of these hold: the player's Player Controller state is **Kayak**; the input context is Gameplay; the line is Idle; the press is a *new* one (a `fish` already down when Gameplay began, or still down from the tangle that just freed, does not count until released and pressed again; Settings & Input edge cases); and Hunger, Munchies & Drunk answers `can_fish` (rule 11). In every other state of Player Controller (On foot, Boarding, Disembarking, Capsized, In Bed) `fish` does nothing here and no feedback is raised (owner decision 2026-11-22: kayak only; Player Controller's "ignores `fish` in every state but On foot and Kayak" is an upper bound this system narrows, with a wording tidy owed to that GDD). When the charge starts, the loadout's `cast_distance` and `tangle_escape` are resolved once (Gear & Item Database, Formula 1) and kept until the line is Idle again. The loadout cannot change meanwhile: it is edited only at the dock, and a line is only ever out in the kayak.

3. **Charging.** The charge `c` rises from 0 to 1 over `cast_charge_s` of game time (Formula 1). In **Hold** mode it rises while `fish` is held and the cast is thrown on release. In **Toggle** mode (Settings & Input rule 9) the first press starts it and the next press throws; the charge is the time between the two presses, and nothing else differs. At `c` = 1 it **waits at full**: no auto-throw, no overcharge, nothing lost. A release always throws, even at `c` = 0, and the shortest cast is `cast_min_m`. A *cancelled* `fish` (the phone or Settings opening, window focus lost, a gamepad disconnect, a forced exit; Settings & Input rules 7 and 20) ends the charge with no throw; in Toggle mode a *cancelled* with no charge under way is ignored.

4. **The throw goes where the player looks, flat.** At the moment of release, the landing point is found from `aim_ray`: its origin's position on the water plane, and the **horizontal part** of its direction (sway-free; Player Controller rule 6), at the distance `d` of Formula 2. Looking up or down never changes the distance, and `head_yaw` (looking away from the bow) counts. The point is fixed at release: turning during the flight does not steer the line. Distance is measured from the eye, which is why the shortest cast of 5 m lands about 13° below the view, clear of the bow and hull (Player Controller, Visual/Audio).

5. **Flight.** The line takes `cast_flight_s` of game time to land whatever the distance, and passes over everything between (trees, the bank, other kayaks): only where it comes down matters. `fish` presses during the flight are ignored, not buffered, so a mashing player never reels the line in at the instant it lands. The solo pause (Settings & Input rule 17) freezes the flight with the rest of game time.

6. **Landing: water or tangle, tested once.** When the flight ends, this system asks Shade Sweet Spots' `is_water(point)` (the pond's one water outline, its rule 3, shared so the two never disagree at the shore). **Water** → the line is Waiting and `line_landed(player, point)` goes to Bite Timing, which asks Shade for the shade answer. **Not water** (the bank, the dock, an island, anywhere outside the outline) → the line is Tangled and `line_tangled(player)` is raised. A point outside any outline, or in a scene with no outline, is land, and a debug build logs it. There is no shore forgiveness: the outline is the shore.

7. **The tangle is a short, silly mash, and it cannot be failed.** While Tangled, every *counted press* adds the resolved `tangle_escape` weight `w` (base 1.0) to the tangle's progress (Formula 3); the line frees when progress reaches `tangle_presses_base` (15). A tangle has no timer and loses no progress: a slow presser always gets free (Pillar 2). In **Mash** mode each `fish` *pressed* signal is one counted press. In **Hold** mode it is the same, plus the presses Settings & Input's Formula 6 adds while `fish` is held; this system keeps the hold timer, which resets to 0 when the hold is released, cancelled or the tangle ends, and passes it to that function. A better line (`tangle_escape` above 1.0) needs fewer presses: `ceil(15 / w)`. The press that frees the line is used up: it does not start a charge. The line is then Recovering, and `tangle_freed(player)` is raised. While Tangled, this player's `catch_in_progress` is true (Day, Night & Sleep, rule 6 counts a tangle), so a midnight drift-off waits for the tangle for at most `midnight_grace_s`; it drops when the line is freed. That flag is otherwise raised by Bite Timing at the bite.

8. **Waiting, and reeling in early.** After `line_landed`, Bite Timing owns the wait. While the line is Waiting (no bite yet), a `fish` press pulls the line in: `line_reeled_in(player)` is raised, Bite Timing ends the wait, and the line is Recovering. This is how a player moves to better shade without waiting for a bite, and the sketch worked this way. When Bite Timing calls `bite_started(player)`, the line is Busy and this system stops reading `fish`: the hook-set belongs to Bite Timing and the needle to Reel-in Needle. If a press and `bite_started` arrive in the same step, the bite is first and the press is the hook-set.

9. **Busy lasts until the catch ends.** While Busy the line stays out. When Bite Timing calls `catch_ended(player)` (the fish was landed or got away, the hook-set was missed, or a junk catch finished), the line is Recovering. This system never decides whether a fish was caught.

10. **The line holds the kayak, by name.** From the start of Charging until the line is Recovering or Idle, this system holds the paddle through Player Controller (rule 13; the hold is named `casting`, and a hold is keyed by who holds it, so a capsize's hold is separate). That is what keeps the kayak still while a line is out, and it is what dims "Get out" with "Line is out" (Interaction rule 5). Turning and `look` stay live.

11. **Munchies maxed stops a new cast, never one under way.** `can_fish(player)` from Hunger, Munchies & Drunk gates only the start of a charge (rule 2). If it is false, no charge starts and `cast_refused(player, reason)` is raised for the HUD and audio (the brief: "cannot fish or smoke until you eat"). A line already out is never taken away when Munchies fills mid-catch (Pillar 2). Hunger, Munchies & Drunk defines `can_fish` as false exactly while Munchies is maxed, and confirms that it gates only a new charge (its rule 7).

12. **Leaving the kayak ends the line.** If the Player Controller state is anything but Kayak while the line is not Idle (a capsize, the blackout `place`, a scene load, a forced exit), the line is cancelled at once: a charge raises `charge_cancelled`; any thrown line raises `line_lost(player, reason)` to Bite Timing, which ends the wait or the catch as a failed catch and tells Reel-in Needle (Player Controller rule 20 and AC-37). **The overnight ends the line the same way** (owner decision 2026-12-14, ADR-0003, cross-GDD review S-10): when Day, Night & Sleep emits `overnight_started`, by bed or at midnight, every line that is not Idle is cancelled as above with reason `left_kayak`, before any overnight step runs. The hold is released and the line is Idle, with no Recovering delay. The fish on the stringer, the Cooler and the strains are untouched.

13. **Opening the phone or Settings mid-line.** Only a charge is cancelled by a context change (rule 3). A flying, waiting or busy line carries on in game time, because the phone never pauses play; in solo, Settings pauses everything on game time. A tangle waits: no presses arrive while the context is not Gameplay, none are lost, and its hold timer resets.

14. **A tangle is not "a cast" for any bonus.** Chill Meter & Smoking's YAK LOCK bonus pays "your next cast" when a fish is chosen at the bite, which is Bite Timing's catch request. This system never touches it, so a tangle can never use the bonus up (Pillar 2). Chill Meter and Bite Timing must keep it that way.

15. **What this system does not do.** There is no line tension, no lure physics, no stamina and no cost to cast (Anti-pillar: not a simulation). Gear changes how far the line goes and how fast a tangle frees, and nothing else: it never changes which fish can bite (Pillar 1). Which fish, how long the wait, and every number of the needle belong to Bite Timing, the Fish Database and Reel-in Needle.

### States and Transitions

| State | Entered when | The line | `fish` does | Paddle hold |
|---|---|---|---|---|
| **Idle** | Start; any state is cancelled (rule 12); Recovering ends | None | A fresh press starts a charge (rule 2) | No |
| **Charging** | A fresh `fish` press, all rule 2 conditions true | In the player's hands | Hold: release throws. Toggle: the next press throws | Yes |
| **Flying** | The throw (release, or the Toggle press) | In the air for `cast_flight_s` | Ignored | Yes |
| **Tangled** | Flight ends on a point that is not water | A heap on the bank | Counted press toward freeing (rule 7) | Yes |
| **Waiting** | Flight ends on water | On the water, no bite yet | Reels the line in (rule 8) | Yes |
| **Busy** | Bite Timing calls `bite_started` | On a fish | Not read here (Bite Timing, then the needle) | Yes |
| **Recovering** | The line is freed, reeled in, or the catch ended | Being gathered up for `line_recover_s` | Ignored, not buffered | No |

| From | To | Trigger |
|---|---|---|
| Idle | Charging | A fresh `fish` press, with Kayak, Gameplay context and `can_fish` all true |
| Charging | Flying | Hold: `fish` released. Toggle: `fish` pressed again |
| Charging | Idle | `fish` cancelled, or the state leaves Kayak (`charge_cancelled`) |
| Flying | Waiting | Flight ends and `is_water(point)` is true; `line_landed` |
| Flying | Tangled | Flight ends and `is_water(point)` is false; `line_tangled` |
| Flying, Tangled, Waiting, Busy | Idle | The state leaves Kayak (`line_lost`, rule 12) |
| Tangled | Recovering | Progress reaches `tangle_presses_base` (`tangle_freed`) |
| Waiting | Recovering | A `fish` press (`line_reeled_in`) |
| Waiting | Busy | `bite_started(player)` from Bite Timing |
| Busy | Recovering | `catch_ended(player)` from Bite Timing |
| Recovering | Idle | `line_recover_s` of game time has passed |

The line's state, the charge fraction `c` and the tangle's progress share are published per player (read-only) for the HUD, audio and the pose of the rod.

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Settings & Input | `fish` pressed, released and cancelled; the Cast charge and Tangle modes; `assist_presses` (Formula 6) and `assist_mash_rate`; the current context; `game_time_paused` | — | Settings & Input owns the signals, modes and Formula 6; this system keeps the charge, the hold timer and the count |
| Player Controller | The player's state; `aim_ray` (origin and direction, no sway); the capsize | The named paddle hold `casting` (rule 10) | Player Controller owns the ray, the state and the holds; this system owns when a line is out |
| Gear & Item Database | Resolved `cast_distance` (base `cast_base_max_m`) and `tangle_escape` (base 1.0), from the loadout | The two bases, and the per-key limit on `cast_distance` (Formula 4) | Gear owns each item's modifier and how they stack; this system owns the bases |
| Shade Sweet Spots | `is_water(point)` against the pond's water outline | `cast_max_m`, for its scene check | Shade Sweet Spots owns the outline and the function; this system calls it and keeps no copy |
| Bite Timing (Designed) | `bite_started(player)` and `catch_ended(player)` | `line_landed(player, point)`, `line_reeled_in(player)`, `line_lost(player, reason)` | Bite Timing owns the wait, the bite, the hook-set and ending the catch; this system owns the line, its landing and the early reel-in |
| Reel-in Needle (Designed 2026-11-23) | — | Nothing directly: it hears of a lost line through Bite Timing | None. Not a dependency |
| Hunger, Munchies & Drunk (Approved) | `can_fish(player)` | `cast_refused(player, reason)` | Hunger owns when fishing is blocked; this system owns the refusal feedback signal |
| Day, Night & Sleep | — | `catch_in_progress` true while the line is Tangled (rule 6 of that GDD counts a tangle) | Day, Night & Sleep owns the midnight grace |
| Interaction (E) | — | Nothing directly: the hold (rule 10) is what Player Controller reports and Interaction reads | Interaction owns the "Line is out" text |
| Retro Rendering | — | `cast_max_m` (Formula 4) for the fog constraint | Retro Rendering owns fog; this system owns the longest cast |
| Chill Meter & Smoking (Approved) | — | Nothing: a tangle never uses up the YAK LOCK bonus (rule 14) | None. A contract Chill Meter and Bite Timing keep |
| HUD & Catch Banner (Designed 2026-11-23); Audio (Designed 2026-11-24) | The published state, `c`, tangle share; the signals above; to the HUD only, `catch_in_progress(player)` while Tangled (its rule 15, cross-GDD review C5-02) | — | The HUD owns the cast-power bar and the tangle bar; Audio owns the sounds |
| Multiplayer *(not designed)* | — | Each player's line state and landing point | Multiplayer owns replication; the outcome is deterministic (rule 1) |

## Formulas

All `data file` values live in the casting config resource, never in code. Distances are metres on the water plane, times are game seconds (they stop with the solo pause). There is no random number anywhere in this system and no feedback loop: no output feeds back into one of its own inputs.

### Formula 1: Charge

The charge formula is defined as:

`c = min(1, t_charge / cast_charge_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_charge | float | ≥ 0 | calculated | Game seconds from the start of the charge to the throw. Hold: how long `fish` was held. Toggle: the time between the two presses |
| cast_charge_s | float | 0.3 to 4, default 1.3 | data file | Seconds from empty to full (the sketch's `cast_charge`, which the owner played) |

**Output Range:** 0 to 1. It waits at 1 until the throw (rule 3). A load check refuses `cast_charge_s` below 0.3, so the division is safe and a full charge is never instant.
**Example:** held 0.65 s: `c` = 0.5. Held 3 s: `c` = 1. Pressed and released in the same step: `c` = 0, the shortest cast.

### Formula 2: Cast distance

The cast distance formula is defined as:

`d = cast_min_m + (R − cast_min_m) × c`, where `R = stat_value(cast_distance)` (Gear & Item Database, Formula 1) with `base = cast_base_max_m`, percent modifiers only, and the key's own band `pct_floor` −0.5 to `pct_cap` = `cast_distance_cap`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| c | float | 0 to 1 | Formula 1 | The charge at the throw |
| cast_min_m | float | 4.5 to 8, default 5 | data file | The shortest cast, from the eye. At 5 m the water is 13° below a 1.15 m eye; Player Controller keeps everything it draws above 15° below the view, so any value from 4.3 m up is clear of the hull (the range starts at 4.5) |
| cast_base_max_m | float | 12 to 30, default 23 | data file | The longest cast with no gear (owner decision 2026-11-22; the sketch's 30 m is the geared maximum, not the base) |
| cast_distance_cap | float | 0 to 0.5, default 0.30 | data file (Gear's per-key `pct_cap` for `cast_distance`) | The most the summed percent gear may add |
| Σpercent | float | −0.5 to `cast_distance_cap` | calculated (Gear, Formula 1) | The loadout's summed `cast_distance` percents. Only the rod slot carries one today: Spincast Combo +0.10, Baitcaster +0.25 |
| R | float | 11.5 to 29.9 at the defaults | calculated | The reach of a full charge |

**Output Range:** `d` runs from `cast_min_m` at `c` = 0 to `R` at `c` = 1, so 5 to 29.9 m at the defaults, rising in a straight line with the charge. A load check refuses `cast_base_max_m × (1 + pct_floor) < cast_min_m + 1`, so a longer charge can never throw shorter (11.5 against 6 at the defaults).
**Example:** no gear (Grandpa's Cane Pole), `R` 23: `c` 0.5 gives 5 + 18 × 0.5 = **14.0 m**; full charge **23.0 m**. Spincast Combo (+10%), `R` 25.3: `c` 0.5 gives 5 + 20.3 × 0.5 = **15.15 m**; full **25.3 m**. Baitcaster (+25%), `R` 28.75: `c` 0.5 gives **16.875 m**; full **28.75 m**. A rod at +50% is held to +30% by the band: `R` 29.9.

### Formula 3: Landing point

The landing point formula is defined as:

`L = P + û × d`, where `û = D_xz / |D_xz|`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| P | point (x, z) | on the pond scene | calculated | The position of `aim_ray`'s origin on the water plane, taken at the throw |
| D_xz | vector (x, z) | length cos(pitch), at least cos 40° = 0.77 in the kayak | calculated | The horizontal part of `aim_ray`'s direction (no sway; includes `head_yaw`). Player Controller's kayak pitch limits are −40° to +30°, so it is never zero |
| û | unit vector | length 1 | calculated | The look heading, flat |
| d | float | 5 to 29.9 m | Formula 2 | The distance |

**Output Range:** a point exactly `d` from the eye along the heading, whatever the pitch. `is_water(L)` then decides the landing (rule 6).
**Example:** eye at (10, 20), looking with a horizontal part of (0.36, −0.48) and the view tilted down: `û` = (0.6, −0.8), `d` = 14 m gives `L` = (18.4, 8.8). Looking level at the same heading gives the same point.

### Formula 4: The geared ceiling, and the fog constraint

The geared ceiling formula is defined as:

`cast_max_m = cast_base_max_m × (1 + cast_distance_cap)`, with two load checks: `cast_max_m + fog_margin_m ≤ fog_start_m` (Retro Rendering, Formula 4), and no item's `cast_distance` modifier is above `cast_distance_cap`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| cast_base_max_m | float | 12 to 30 | data file | As Formula 2 |
| cast_distance_cap | float | 0 to 0.5 | data file | As Formula 2 |
| fog_margin_m | float | 0 to 10, default 2 | data file (Retro Rendering) | Clear water kept past the longest cast |
| fog_start_m | float | at least `cast_max_m` + `fog_margin_m`, default 32 | data file (Retro Rendering) | Where fog begins |

**Output Range:** `cast_max_m` is the longest cast any player can ever make, 29.9 m at the defaults, and the number Retro Rendering's fog and Shade Sweet Spots' scene check read. Gear's global band would let a rod double the reach (46 m); the per-key cap is what stops that.
**Example:** 23 × 1.30 = **29.9 m**; 29.9 + 2 = 31.9 ≤ 32, so the data loads, with 0.1 m to spare. With `cast_base_max_m` 23.1 it is 30.03 + 2 = 32.03 > 32, and the load is refused with the rule's name (move `fog_start_m` up or the base down). At `cast_distance_cap` 0 gear can add nothing, so the second check refuses any rod with a positive `cast_distance`: a rod card can never promise more than the band delivers (Gear's Formula 1 would otherwise clamp it silently).

### Formula 5: Tangle presses

The tangle formula is defined as:

`presses_needed = ceil(tangle_presses_base / w − 0.000001)`, where `w = stat_value(tangle_escape)` (Gear & Item Database, Formula 1), `base = tangle_escape_base`, percent modifiers only

The tangle frees on the counted press that brings `n` to `presses_needed`. `n` is the real presses in Mash mode, and real presses plus `assist_presses` (Settings & Input, Formula 6) in Hold mode. `presses_needed` is worked out once, when the tangle starts, so no float sum is compared along the way.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| tangle_presses_base | int | 6 to 40, default 15 | data file | Presses to free a line with no line gear (owner decision 2026-11-22; Settings & Input's examples and AC-45 use 15) |
| tangle_escape_base | float | 1.0 | constant | One counted press is one unit of progress; gear scales that |
| w | float | 0.5 to 2.0 at Gear's default band | calculated (Gear, Formula 1) | Progress per counted press. Only the line slot carries `tangle_escape` (Mono to Super Braid) |
| n | int | 0 upward | calculated | Counted presses so far this tangle |

**Output Range:** `presses_needed` runs from 8 (`w` 2.0) to 30 (`w` 0.5), and is 15 with no line gear. A load check refuses a band whose worst tangle would be over 40 presses (`tangle_presses_base / (1 + pct_floor) > 40`), about 6 seconds of mashing.
**Example:** `w` 1.0: 15 presses; 1.1: 14; 1.25: 12; 1.4: 11; 2.0: 8; 0.5: 30. At 7 presses a second a keen masher frees a 15-press tangle in about 2.1 s and an 8-press one in 1.1 s. In Hold mode with `assist_mash_rate` 5, one held press frees a 15-press tangle after 2.8 s (`1 + floor(5t) ≥ 15`; tests use 2.85 s, Settings & Input AC-45) and an 8-press one after 1.4 s.

**Specialist note:** the `systems-designer` lens was applied to this section (every variable worked at its minimum, maximum and zero). It shaped four things: the load check on `cast_charge_s` (a zero divides), the load check that keeps `R` above `cast_min_m` (a longer charge would throw shorter), the second check in Formula 4 (a rod's card cannot exceed its band), and fixing `presses_needed` at the start of the tangle (a running float sum could land a hair under). There is nothing to price here, so the costs check does not apply.

### Other data values

These are not formulas, so they are listed here to keep every number in data:

| Value | Type | Range | Default | What it sets |
|---|---|---|---|---|
| `cast_flight_s` | float | 0.2 to 2 | 0.7 | Seconds the line is in the air, whatever the distance (the sketch's `cast_flight`) |
| `line_recover_s` | float | 0 to 2 | 0.4 | Seconds the line is Recovering after a freed tangle, a reel-in or a finished catch, during which `fish` is ignored. It stops the last press of one catch from starting the next charge |

## Edge Cases

`systems-designer` was not consulted for this section (lean mode). Review manually before production.

**Charging**

- **If a charge sits at full and the player does nothing**: it waits at full, the paddle hold stays up and the kayak stays still, until the player throws or the context cancels it. A Toggle-mode player who forgets is never stuck: the next `fish` press throws.
- **If `fish` is pressed and released inside one step**: `c` is 0 and the line is thrown at `cast_min_m`. A tap is a valid, shortest cast, and the player can pull it straight back in (rule 8).
- **If the kayak drifts while charging**: the throw starts from where the eye is at the throw, not where the charge began (Formula 3). Player Controller's hold stops the drift within about a metre.
- **If the release and a state change leaving Kayak arrive in the same step**: the state is checked first, the charge is cancelled (`charge_cancelled`) and nothing is thrown.
- **If a friend tips the kayak mid-charge in co-op**: the capsize cancels that player's charge and no one else's.
- **If the context changes while a Toggle charge is under way** (the phone opens): `fish` *cancelled* ends the charge; no cast is thrown after the phone closes, and the next press starts a new charge (Settings & Input AC-50).
- **If `can_fish` is false and `fish` is pressed**: no charge starts and `cast_refused` is raised once for that press. Holding the key down raises nothing more; a new press raises it again.
- **If Munchies fills while a charge is under way**: the charge completes and throws; the gate only stops a new charge (rule 11).

**Landing and the tangle**

- **If the flight ends on the outline's edge**: `is_water` decides, and this system never re-tests or nudges the point (rule 6).
- **If the line lands on an island, the dock, the berth or a friend's kayak**: an island or the dock is not water, so the line tangles. A kayak sits on water, so the line lands in the water and nothing treats the kayak as a hit.
- **If the kayak sits against the bank facing it**: every cast of 5 m or more lands on land and tangles. The player frees it and turns; `look` and turning stay live while a line is out, and the hold ends when the line is Recovering, so the kayak is never pinned.
- **If `fish` is pressed in the step the flight ends**: the press arrived while the line was Flying and is ignored, so the throw's own mashing never counts as a tangle press or a reel-in.
- **If two presses arrive inside one frame while Tangled**: both count (Settings & Input AC-18, AC-45).
- **If `presses_needed` is reached in a Hold-mode assist**: the line frees on the step whose total reaches it, and the hold still down does not start a charge (rule 7).
- **If the phone or Settings opens during a tangle**: no presses arrive, the count is kept, and the hold timer resets (rule 13). In solo, Settings also freezes game time, which the hold timer uses.
- **If a loadout item changes `tangle_escape` while Tangled**: impossible, the loadout is edited only at the dock; the value was fixed when the charge started (rule 2).

**Waiting and the catch**

- **If a `fish` press and `bite_started` arrive in the same step**: the bite is first and the press is the hook-set (rule 8).
- **If `fish` is pressed while Waiting and then again within `line_recover_s`**: the first reels in; the second is ignored, not buffered.
- **If Bite Timing sends `bite_started` or `catch_ended` for a line that is not Waiting or Busy**: ignored, and a debug build logs it. This system never moves state on a stale message.
- **If a line is Waiting and midnight arrives**: it is not a catch in progress (that flag is raised at the bite), so the drift-off happens at once, the line is cancelled on `overnight_started` with `line_lost` (`left_kayak`; rule 12) and nothing is lost. A line that is Tangled holds the drift-off for at most `midnight_grace_s`; a line that is Busy is Bite Timing's to hold.
- **If the Munchies fill while the line is Waiting, Tangled or Busy**: nothing changes (rule 11).

**Leaving the kayak and co-op**

- **If a capsize, a `place` (drift-off, blackout, load) or a forced exit takes the player out of Kayak with a line out**: the line is cancelled with no Recovering delay (rule 12). Player Controller's AC-37 holds: the stringer, Cooler, strains and gear are unchanged.
- **If two players each have a line in co-op**: lines never interact. A tangle, a bite or a reel-in is that player's alone, and one player's hold never frees another's (Player Controller rule 13).
- **If a player's kayak and line cross another player's line**: nothing happens; lines have no collision.

**Data**

- **If `cast_charge_s` is below 0.3, `cast_base_max_m × (1 + pct_floor)` is below `cast_min_m + 1`, the geared ceiling breaks the fog constraint, an item's `cast_distance` is above `cast_distance_cap`, or the worst tangle needs over 40 presses**: the load is refused, the rule is named, and the game does not start with it (Gear & Item Database precedent; Formulas 1, 2, 4 and 5).
- **If `aim_ray`'s horizontal part were ever zero** (pitch limits at ±90°, which Player Controller's data check forbids): the throw uses the kayak's heading.

**Degenerate strategies considered**

- **Reeling in and recasting to hunt the shade is free and intended.** It is the point of rule 8. Bite Timing must not leak the pending bite (or its wait) before FISH ON, or a player could reel in just before a slow wait ends; that is Bite Timing's rule to keep.
- **Always charging to the maximum has no cost beyond about 1.3 s.** Distance is a choice of where to put the line, not a risk; there is no accuracy trade-off and none is wanted.
- **Casting at the shore on purpose gains nothing.** A tangle pays nothing and spends no bonus (rule 14).

## Dependencies

### What this system needs

| System | Type | What it provides | Without it |
|---|---|---|---|
| Player Controller (Approved) | **Hard** | The state (rule 2 and 12), `aim_ray` (rule 4), the capsize, and the named paddle hold (rule 10) | No cast can start and no line can hold the kayak |
| Settings & Input (Approved) | **Hard** | `fish` pressed, released and cancelled; the Cast charge and Tangle modes; Formula 6's `assist_presses` and `assist_mash_rate`; the input context; `game_time_paused` | There is no input |
| Gear & Item Database (Approved) | **Hard** (the index's label) | Resolved `cast_distance` and `tangle_escape` from the loadout | Not fatal: an empty loadout gives the base values (Gear AC-14), 23 m and 1.0 |
| Shade Sweet Spots (Approved) | **Hard** (the water test) | `is_water(point)` over the pond's one water outline | No landing can be judged |
| Bite Timing (Approved) | **Soft**, by contract | Two calls into this system: `bite_started(player)` and `catch_ended(player)` | The line lands and waits with nothing to end it. Tested with a fake until Bite Timing exists |
| Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`, Approved) | **Soft** | `can_fish(player)` | Treated as always true |

### What needs this system

| System | Type | What it reads |
|---|---|---|
| Bite Timing (Approved) | **Hard** | `line_landed(player, point)`, `line_reeled_in(player)`, `line_lost(player, reason)` |
| Shade Sweet Spots (Approved) | Soft | `cast_max_m`, for its scene check (Formula 3 there) |
| Retro Rendering (Approved) | Soft | `cast_max_m`, for the fog constraint (its Formula 4) |
| Day, Night & Sleep (Approved) | Soft | A per-player `catch_in_progress`, true while Tangled (rule 7) |
| Interaction (E) (Approved) | Soft, indirect | Nothing from this system: it reads Player Controller's hold, which this system raises |
| HUD & Catch Banner (Approved); Audio (Approved) | Soft | The published line state, `c` and the tangle share, and the signals (`cast_refused`, `line_tangled`, `tangle_freed`, `line_reeled_in`, `line_lost`, `charge_cancelled`) |
| Multiplayer *(not designed)* | Soft | Each player's line state and landing point; the outcome is deterministic (rule 1) |

### Not dependencies

- **Reel-in Needle** reads nothing from this system and this system reads nothing from it; a lost line reaches it through Bite Timing.
- **Chill Meter & Smoking** and **Strains & Unlock Chain**: no data crosses. Rule 14 is a contract on the YAK LOCK bonus, not a read.
- **Fish Database & Spawn Tables, Fishing Log & Unc, Inventory & Storage, Economy**: nothing crosses. The rod comes through Gear's loadout.
- **Interaction (E)** does not read `fish`, and this system does not use Interaction.

### Circular contracts

- **Casting & Tangle ↔ Bite Timing (soft in this direction).** Bite Timing depends on this system for the landing; this system takes two calls back from it. Neither reads the other's internals: this system holds only the line's state, Bite Timing only the wait and the bite. Add to the systems index's Circular Dependencies.
- **Casting & Tangle ↔ Shade Sweet Spots (no data cycle).** This system calls `is_water`; Shade reads `cast_max_m`, a constant. Neither reads the other's state.

### Edits owed to Approved GDDs (bidirectional check)

None of these is made by this GDD; each is for the owner of that document.

- **Player Controller:** its Dependencies row (Casting) and its state paragraph say `fish` is ignored "outside On foot and Kayak"; this system narrows that to **Kayak only** (rule 2). Interactions row for Casting needs the hold's name `casting`.
- **Day, Night & Sleep:** rule 6, Formula 3 and its Interactions row say the flag is raised "at the bite"; add "and while the line is Tangled" (rule 7).
- **Retro Rendering:** the provisional `cast_max_m` of 30 (Formula 4's table, Open Question 4, its Dependencies row) is now 29.9, derived (Formula 4 here). Its `fog_start_m` of 32 still satisfies the constraint with 0.1 m to spare. **Applied 2026-11-22** (`/consistency-check`): all three places, and its Open Question 4 closed.
- **Shade Sweet Spots:** its row for this system says the shared outline is "provisional"; it is now settled, and it should list `is_water` as flowing to this system. Its `max_shade_distance_m` rationale ("a 30 m cast") becomes 29.9, which changes nothing. **The 29.9 part was applied 2026-11-22** (`/consistency-check`); **the outline and `is_water` wording was applied 2026-11-30** (Shade's rule 3, Interactions and Dependencies).
- **Gear & Item Database:** ~~record the per-key band for `cast_distance` (−0.5 to +0.30, Formula 2) among its per-key overrides~~ **made 2026-11-30** (cross-GDD review C1-01: Gear Formula 1, its stat table and AC-37; re-approved 2026-12-01). Still open: the two bases it was waiting for (`cast_base_max_m` 23 m, `tangle_escape_base` 1.0) are not yet named in its Cross-References row for base values. The rod cards for the Baitcaster (+25%) and the unset Unc Stick must stay at or under +0.30.
- **Settings & Input:** none. Its Formula 6, AC-16, AC-18, AC-45 and AC-50 "wait on" this system and are answered by the acceptance criteria below.
- **Systems index:** row 8 should list Shade Sweet Spots, Bite Timing and Hunger, Munchies & Drunk (soft); the Circular Dependencies list takes the two contracts above.

## Visual/Audio Requirements

The art-director lens was applied from the art bible, sections 1 to 4 (Section 7, the HUD direction, is not written yet, so every HUD choice below is provisional until it is). `audio-director` and `sound-designer` were not consulted (lean mode); the audio column is a brief for them.

| Event | Visual | Audio |
|---|---|---|
| Charge starts | The held rod tilts back, more with `c`. The cast-power bar appears. | A soft rising tone whose pitch follows `c` |
| Charge full | The bar's ticks are all lit and its end cap pulses; the rod is at full pull-back. Shape, not colour | A short click, then the tone holds |
| Throw | The rod flicks forward; the line and bobber arc out over `cast_flight_s`. The bar goes | A whoosh, louder with distance |
| Landing on water | A small splash ring at the landing point that fades in about 0.6 s; the bobber floats there with the line to the rod tip | A "plip" |
| Landing on land (a tangle) | A knot of line on the bank at the landing point. The headline "TANGLED!" and the tangle bar appear (UI layer) | A dull thud, then a comic boing |
| Each counted press | The tangle bar steps up by one tick's worth; the knot loosens a little | A blip whose pitch climbs a step with each press |
| Tangle freed | The knot springs open and the line snaps back to the rod; a short "Free! Mind the bank." line | A pop and a quick rising sweep |
| Reeled in early | The bobber and line zip back to the rod in about 0.3 s | A short reel whirr |
| `cast_refused` | Nothing in the world; the HUD pulses the locked Munchies bar (HUD & Catch Banner) | The "no" buzz |
| Line lost (leaving the kayak) | The line goes slack and vanishes with the kayak's own dip (Player Controller owns the capsize look) | Nothing of its own |

**Style constraints**

- **The bobber is oversized on purpose.** At 29.9 m and the vertical field of view's widest setting (100°) one internal pixel is 0.37°, so a realistic 0.15 m bobber would be about 1 pixel and lost. The bobber is a chunky shape at least 0.45 m across (3.1 pixels at 75°, 2.3 at 100°), with one memorable feature, a pale band (Principle 1). It is a world asset in the sober palette (Principle 2) and is not exempt from the vertex wobble: Retro Rendering moves a vertex at most 0.75 px, so it is sized to stay visible when it does.
- **The line is the thinnest thing in the frame.** One internal pixel wide at any distance, pale, from the rod tip to the bobber. It is a world object: dithered, fogged and vibrance-shifted like the rest.
- **Nothing hides the water (Principle 3, Read the Water First).** The bobber, the line and the splash ring never cover more than a 1.2 m disc of water at the landing point, and the ring is gone in 0.6 s, so the shade edge beside the line stays readable.
- **The HUD pieces follow the art bible's UI grammar.** The cast-power bar and the tangle bar are thick-outlined pill bars with tick segments on a Plate backing (`#14171A`), filled in Label Cream (`#E4DCB8`). They avoid every colour the art bible has already given a meaning: gauge green and blue (the needle's), Chill lime, Hunger tan, Munchies orange, Warning red and the rarity colours. They never receive fog, tint, dither or vibrance. Full charge is shown by the ticks and the cap, never by colour alone (the colourblind rule).
- **A tangle is slapstick, never a failure state.** No red, no shake, no flash. The headline is large and silly; the bar is the same pill as the others.

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:casting-tangle` to produce per-asset visual descriptions, dimensions, and generation prompts from this section (the bobber, the line, the splash ring, the knot, the rod pose).

## Game Feel

The cast is the first thing the player does in every catch, so it has to be quick to learn, quick to repeat and never in the way (Pillar 2). The owner played the sketch's cast and said it "felt great"; where this document changes the sketch, the change is marked.

**Targets**

- **Input to feedback: within the same physics step.** A `fish` press in Idle puts the line in Charging and shows the bar that step (at most 16.7 ms at 60 fps). A release starts the throw that step. There is no input buffer: a press during Flying or Recovering is ignored, not queued, so a mashing player is never surprised by a cast they did not mean.
- **From first press to landing: at most 2.0 s** (1.3 s charge plus 0.7 s flight), and as little as 0.7 s for a tap. This is the rhythm of the game's 30-second loop.
- **Weight comes from the rod and the sound, never the camera.** The rod tilts back as the charge rises and flicks at the throw; the camera does not shake, kick or zoom (Player Controller owns the camera, and sway "can never spoil a cast").
- **Mash and Hold feel the same.** The tangle bar steps once per counted press in both; in Hold mode it climbs steadily at the assist rate. Toggle charging has the same timings as Hold.
- **A tangle is about 2 seconds of silly effort.** A keen masher (7 presses a second) frees a 15-press tangle in about 2.1 s and a Hold-mode player in about 2.8 s; each press has a visible and audible step, so the effort visibly pays.
- **Frame-rate independence.** All timers run on game seconds on the physics step; presses arrive as events, not per frame, so none is lost at 30 fps (Settings & Input).

**Changed from the sketch:** the starter's longest cast is 23 m, not 30 m (gear brings it back to 30), and a tangle loses no progress while the player pauses.

**Playtest questions** (put to the owner at the Godot prototype; none can be asserted from the document)

1. Does a 23 m starter reach feel too short next to the sketch's 30 m, and does the Baitcaster's extra 5.75 m feel like a real upgrade?
2. Does a 1.3 s charge feel right, or does the wait before the cast feel long in Toggle mode?
3. Does a 15-press tangle feel silly rather than tedious, for a casual presser and for a Hold-mode player?
4. Is the bobber easy to find at 25 m, with the 270-line frame, fog and wobble on?
5. Is a tap cast (5 m) useful, or only an accident?

## UI Requirements

This system publishes what the HUD needs and draws nothing itself (HUD & Catch Banner owns placement and layout; this section is the content).

| Element | Shown when | Content |
|---|---|---|
| Cast-power bar | Charging | A pill bar filled to `c`, with tick segments; at `c` = 1 all ticks lit and the end cap pulsing. The prompt names the bound input ("HOLD [glyph]" in Hold mode, "PRESS [glyph]" to throw in Toggle mode) |
| Tangle headline | Tangled | "TANGLED!" in the large headline type |
| Tangle bar and prompt | Tangled | A pill bar filled to `n × w / tangle_presses_base`, stepping per counted press, with the prompt "MASH [glyph]" or, in Tangle Hold mode, "HOLD [glyph]" |
| Cast refused | `cast_refused` | One line, "Munchies maxed. Eat first." (the sketch's wording; HUD & Catch Banner and Hunger own the final text) |

- **Nothing is shown while Waiting or Busy from this system.** The bobber in the world is the wait's only cue; Bite Timing and Reel-in Needle own FISH ON and the gauge.
- **The glyph follows the player's binding** for `fish` and the active device (keyboard, mouse or gamepad), through Settings & Input; a rebind or a switch of device changes it the same frame.
- **It follows the UI scale option** (Settings & Input Formula 5), and never receives fog, tint, dither or vibrance. Label Cream on Plate keeps 8.7:1 contrast on a CRT scanline row (Retro Rendering AC-25).
- **Nothing is carried by colour alone**: the charge's full state is a shape change, the tangle's progress is a count of ticks, and each prompt has a glyph and a word.

> **📌 UX Flag — Casting & Tangle**: This system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design` to create a UX spec for each screen or HUD element this system contributes to **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| This document references | At | Value or rule referenced | Why |
|---|---|---|---|
| Settings & Input (`design/gdd/settings-input.md`) | Rules 1, 6, 7, 9, 17 and 20; Formula 6; edge cases; AC-16, 18, 45 and 50 | `fish` is one action; held actions cancel on a context exit; Cast charge Toggle and Tangle Hold; `assist_presses` and `assist_mash_rate` 5; the solo pause | Rules 2, 3 and 7; Formula 5; AC-5, 6 and 16 answer the "waits on Casting & Tangle" criteria |
| Player Controller (`design/gdd/player-controller.md`) | Rules 6, 11, 13 and 20; States and Transitions (published state); Formula 4; Visual/Audio; AC-16 and AC-37 | `aim_ray` without sway; `head_yaw`; the named paddle hold; a capsize ends the catch; the kayak's pitch limits −40° to +30°; nothing drawn above 15° below the view | Rules 2, 4, 10 and 12; Formulas 2 and 3; AC-21 and 23 |
| Gear & Item Database (`design/gdd/gear-item-database.md`) | Stat keys; Formula 1; rule 9; ladder tables; AC-12 and 14 | `cast_distance` and `tangle_escape` are percent keys; the per-key band; the Baitcaster +25%, the Spincast Combo +10% | Formulas 2, 4 and 5 |
| Shade Sweet Spots (`design/gdd/shade-sweet-spots.md`) | Rule 3 (water outline), rule 7 (tested once at landing), Formula 3 | `is_water(point)`; a landing on land is never tested for shade | Rule 6; AC-12 and 13 |
| Retro Rendering (`design/gdd/retro-rendering.md`) | Formula 4 (fog), Formula 7 (vertex snap), rule 13 | `fog_start_m` 32 ≥ `cast_max_m` + `fog_margin_m` 2; the snap moves a vertex at most 0.75 px | Formula 4; the bobber's size |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rule 6, Formula 3 | A per-player `catch_in_progress`; the grace is at most `midnight_grace_s` | Rule 7; AC-18 |
| Interaction (E) (`design/gdd/interaction.md`) | Rule 5, AC-25 | "Get out" is Refused with "Line is out" while any hold is up | Rule 10; AC-21 |
| Game brief (`design/game-brief.md`) | Controls; The Pond; Challenge | Hold Space to charge, release to cast "straight ahead where you look"; a shore landing tangles; maxed Munchies blocks fishing | Rules 3, 4, 6, 7 and 11 |
| Game concept (`design/gdd/game-concept.md`) | Core Loop; Pillars 1, 2 and 5 | The 30-second loop; soft failures; per-player | Overview; rules 1, 7 and 15 |
| Art bible (`design/art/art-bible.md`) | Principles 1, 2 and 3; Section 3 (UI shape grammar); Section 4 (semantic colours, colourblind backups) | Chunky shapes, muted world, read the water first; pill bars with ticks; reserved colours | Visual/Audio Requirements; UI Requirements |
| Browser sketch (`prototypes/catch-n-burn/config.js`, `index.html`) | `cast_charge`, `cast_min`, `cast_max`, `cast_flight`, `tangle_presses`, `tangle_decay`; `tickCast` | 1.3 s, 5 m, 30 m, 0.7 s, 9 presses, 2 per second; waiting reels in on `Space` | Formulas 1, 2 and 5 (the 23 m base and the 15 presses with no loss are changes: Game Feel); rule 8 |
| Systems index (`design/gdd/systems-index.md`) | Row 8; Circular Dependencies; Constraints from the Cross-GDD Review (C-15, D-20) | The dependencies and the constraint "ignore `fish` outside On foot and Kayak" | Dependencies; rule 2 (narrowed to Kayak only) |

## Acceptance Criteria

Checked against the QA lens: every core rule and every formula has a criterion; formula criteria test a boundary (0, full, the cap) as well as a typical value; each THEN is a number, a state or a signal; and the cross-system criteria (AC-12, AC-13, AC-18, AC-21, AC-23, AC-24, AC-25) use fakes or the real neighbour for Bite Timing and Hunger, Munchies & Drunk until they exist. Logic and Config criteria are automated (`tests/unit/casting-tangle/`); Integration criteria are automated with fakes or a retained playtest note; Visual and Feel criteria are added with those sections.

**Rules**

- **AC-1** (Logic, rule 1) — **GIVEN** two lines with the same origin, direction, charge, loadout and outline, **WHEN** each is thrown, **THEN** both land on the same point exactly. **GIVEN** two players each with a line, **WHEN** one tangles, **THEN** the other's state, hold and signals are unchanged.
- **AC-2** (Logic, rule 2) — **GIVEN** Player Controller state Kayak, the Gameplay context, an Idle line and `can_fish` true, **WHEN** `fish` is pressed, **THEN** the line is Charging and the hold `casting` is up. **GIVEN** each of On foot, Boarding, Disembarking, Capsized and In Bed, **WHEN** `fish` is pressed, **THEN** the line stays Idle, no signal is raised and no hold is up. **GIVEN** the Phone or Settings context, **THEN** the same.
- **AC-3** (Logic, rule 2, edge case) — **GIVEN** `fish` already down when the Gameplay context begins, **WHEN** it is still down, **THEN** no charge starts; **WHEN** it is released and pressed again, **THEN** the line is Charging. **GIVEN** the Spincast Combo when a charge starts, **WHEN** the loadout is changed before the throw, **THEN** this throw still uses `R` 25.3 m and the next charge resolves again.
- **AC-4** (Logic, rule 3, Formula 1) — **GIVEN** Hold mode, **WHEN** `fish` is held 0.65 s and released, **THEN** `c` is 0.5 and the line is Flying. **WHEN** it is held 3 s, **THEN** the line is still Charging at `c` 1 until the release, with no auto-throw.
- **AC-5** (Logic, rule 3; answers Settings & Input AC-16) — **GIVEN** Cast charge Toggle, **WHEN** `fish` is pressed, released, and pressed again 0.8 s after the first press, **THEN** exactly one cast is thrown with `t_charge` 0.8 s (`c` 0.615).
- **AC-6** (Logic, rule 3; answers the logic part of Settings & Input AC-50) — **GIVEN** Hold mode and a charge under way, **WHEN** `fish` *cancelled* arrives, **THEN** nothing is thrown, `charge_cancelled` is raised once, the line is Idle and the hold is released. **GIVEN** Toggle mode and no charge, **WHEN** `fish` *cancelled* arrives, **THEN** nothing changes.
- **AC-7** (Logic, rule 3, edge case) — **GIVEN** `fish` pressed and released inside one step, **WHEN** the throw happens, **THEN** `c` is 0 and the distance is 5.0 m.
- **AC-8** (Logic, rule 4, Formula 3) — **GIVEN** an eye at (10, 20) and `aim_ray` with a horizontal part of (0.36, −0.48), tilted down 30°, **WHEN** a cast of 14 m is thrown, **THEN** `L` is (18.4, 8.8); with the view level at the same heading, `L` is the same. **GIVEN** `head_yaw` 90°, **THEN** the cast goes along the camera direction, not the bow.
- **AC-9** (Logic, rule 4, edge case) — **GIVEN** a throw at time 0, **WHEN** `aim_ray` turns 90° during the flight, **THEN** the landing point is unchanged.
- **AC-10** (Logic, rule 5) — **GIVEN** a throw of 5 m and another of 23 m, **WHEN** game time advances, **THEN** both are Flying at 0.69 s and land at 0.7 s. **GIVEN** the solo pause, **THEN** flight time does not advance. **GIVEN** `fish` pressed 3 times during the flight, **THEN** after landing the line is Waiting (not reeled in) or, if tangled, has 0 counted presses.
- **AC-11** (Logic, rule 6) — **GIVEN** a fake `is_water` returning true, **WHEN** the flight ends, **THEN** the line is Waiting and exactly one `line_landed(player, point)` is raised. **GIVEN** false, **THEN** the line is Tangled and exactly one `line_tangled` is raised. **GIVEN** a point outside every outline, or a scene with none, **THEN** it is Tangled and a debug build logs the point.
- **AC-12** (Integration, rule 6) — **GIVEN** the pond fixture with an island and the dock, **WHEN** a line lands on the island or the dock, **THEN** it tangles. **GIVEN** two points 0.01 m either side of the shore, **THEN** the landing agrees with Shade Sweet Spots' `is_water` for the same points, and the fake records that this system called that function and kept no copy of the outline.
- **AC-13** (Integration, rules 6 and 8) — **GIVEN** a cast that lands on water, **THEN** a fake Bite Timing receives `line_landed` with the point; **GIVEN** a cast that tangles, **THEN** it receives nothing, so Shade is never asked about the bank (Shade Sweet Spots rule 7).
- **AC-14** (Logic, rule 7, Formula 5) — **GIVEN** `tangle_presses_base` 15, **WHEN** `presses_needed` is worked out for `w` 1.0, 1.1, 1.25, 1.4, 1.5, 2.0 and 0.5, **THEN** it is 15, 14, 12, 11, 10, 8 and 30 (10 exactly for 1.5: the float guard).
- **AC-15** (Logic, rule 7) — **GIVEN** a Tangled line needing 15 presses in Mash mode, **WHEN** 14 presses arrive over 30 s with long gaps, **THEN** it is still Tangled (no loss, no timeout); **WHEN** the 15th arrives, **THEN** `tangle_freed` is raised once and the line is Recovering. **GIVEN** two presses in one step, **THEN** both count.
- **AC-16** (Logic, rule 7, Formula 5; answers Settings & Input AC-45) — **GIVEN** Tangle Hold mode, `assist_mash_rate` 5 and a tangle needing 15, **WHEN** one press is held 2.85 s, **THEN** it frees. **WHEN** `fish` is pressed 7 times a second with each press held under 0.2 s, **THEN** it frees on the 15th press. **WHEN** a hold is released and `fish` pressed again, **THEN** the new press counts 1 and its timer starts at 0.
- **AC-17** (Logic, rule 7, edge case) — **GIVEN** a Hold-mode tangle freed with `fish` still down, **WHEN** `line_recover_s` (0.4 s) has passed, **THEN** the line is Idle and no charge has started; **WHEN** `fish` is released and pressed, **THEN** it is Charging.
- **AC-18** (Integration, rule 7; Day, Night & Sleep rule 6) — **GIVEN** a Tangled line and a fake Day, Night & Sleep, **THEN** this player's `catch_in_progress` is true; **WHEN** midnight arrives, **THEN** the drift-off waits; **WHEN** the line frees, **THEN** the flag is false and the overnight starts. **GIVEN** a Waiting line at midnight, **THEN** the flag is false and the drift-off is not held.
- **AC-19** (Logic, rule 8) — **GIVEN** a Waiting line, **WHEN** `fish` is pressed, **THEN** `line_reeled_in` is raised once, a fake Bite Timing is told, and the line is Recovering. **GIVEN** a Busy line, **WHEN** `fish` is pressed, **THEN** nothing changes and nothing is raised. **GIVEN** a press and `bite_started` in the same step, **THEN** the line is Busy and no reel-in is raised.
- **AC-20** (Logic, rule 9, edge case) — **GIVEN** a Busy line, **WHEN** `catch_ended` arrives, **THEN** the line is Recovering and 0.4 s later is Idle; a `fish` press during Recovering is ignored and does not start a charge after it. **GIVEN** an Idle line, **WHEN** `bite_started` or `catch_ended` arrives, **THEN** nothing changes and a debug build logs it.
- **AC-21** (Integration, rule 10; Player Controller AC-16, Interaction AC-25) — **GIVEN** a kayak at its berth, **WHEN** a charge starts, **THEN** Player Controller reports a `casting` hold and "Get out" is Refused with "Line is out". **THEN** the hold is up in each of Charging, Flying, Tangled, Waiting and Busy, thrust is ignored and `move.x` still turns the kayak; **WHEN** the line is Recovering, **THEN** the hold is released that step and "Get out" is Ready on the next.
- **AC-22** (Logic, rule 11) — **GIVEN** `can_fish` false, **WHEN** `fish` is pressed, **THEN** the line stays Idle, one `cast_refused` is raised and no hold is up; holding the key raises no more, and a new press raises one. **GIVEN** `can_fish` turning false during Charging, Flying, Tangled, Waiting or Busy, **THEN** nothing changes.
- **AC-23** (Integration, rule 12; Player Controller AC-37) — **GIVEN** a line in each of Charging, Flying, Tangled, Waiting and Busy, **WHEN** a capsize or a `place(point)` takes the player out of Kayak, **THEN** a charge raises `charge_cancelled` and any thrown line raises `line_lost(player, left_kayak)` to a fake Bite Timing; the line is Idle that step with the hold released, and the stringer, Cooler, strains and gear are unchanged item for item. **GIVEN** a release and the state change in the same step, **THEN** nothing is thrown.
- **AC-24** (Integration, rule 13) — **GIVEN** a Flying, Waiting or Busy line, **WHEN** the phone opens, **THEN** the line carries on (a flight still lands 0.7 s after the throw). **GIVEN** a Tangled line with 5 counted presses, **WHEN** the phone opens and closes, **THEN** it has 5 and the hold timer is 0. **GIVEN** solo and Settings open, **THEN** the flight does not advance.
- **AC-25** (Integration, rule 14) — **GIVEN** a fake Chill Meter holding the YAK LOCK bonus, **WHEN** a cast tangles, **THEN** the bonus is still held; **WHEN** the next cast lands on water and a fake Bite Timing builds its catch request, **THEN** the bonus is used there, and this system never read or changed it.
- **AC-26** (Logic, rule 15) — **GIVEN** any loadout, **THEN** `line_landed` carries only the player and the point, and no signal or call from this system carries a rarity, a fish or an odds value.

**Formulas and data**

- **AC-27** (Logic, Formula 2) — **GIVEN** `R` 23, **WHEN** `c` is 0, 0.5 and 1, **THEN** `d` is 5.0, 14.0 and 23.0 m. **GIVEN** the Baitcaster (`R` 28.75), **THEN** 5.0, 16.875 and 28.75 m. **GIVEN** a +50% modifier with the cap at +0.30, **THEN** `R` is 29.9.
- **AC-28** (Config, Formula 4) — **GIVEN** the defaults, **THEN** `cast_max_m` is 29.9 and the data loads with `fog_start_m` 32. **GIVEN** `cast_base_max_m` 23.1, **THEN** the load is refused naming Retro Rendering's Formula 4 constraint. **GIVEN** `cast_distance_cap` 0 and a rod at +0.10, or a rod at +0.35 with the cap at 0.30, **THEN** the load is refused naming the item.
- **AC-29** (Config, Formulas 1, 2 and 5) — **GIVEN** `cast_charge_s` 0.2, or `cast_base_max_m` 6 with a floor of −0.5, or `tangle_presses_base` 15 with a floor of −0.7, **THEN** each load is refused and the message names the rule broken.
- **AC-30** (Performance) — **GIVEN** four players each with a line, one in every active state, **WHEN** a frame runs at 60 fps on the Steam Deck-class target, **THEN** this system adds under 0.05 ms and runs the water test once per cast, never per frame.

**Visual, UI and Feel** (retained screenshots in `production/qa/evidence/`)

- **AC-31** (Visual, Visual/Audio) — **GIVEN** a bobber at 29.9 m, fog, 5-bit dither and Vertex wobble On, **WHEN** the frame is captured at a field of view of 75° and of 100°, **THEN** the bobber covers at least 2 × 2 internal pixels at rest, and its pale band is visible. Both screenshots retained.
- **AC-32** (UI, UI Requirements) — **GIVEN** the cast-power bar at `c` 0, 0.5 and 1 on a 1280 × 800 and a 1920 × 1080 window at the default UI scale, **WHEN** each frame is captured and converted to greyscale, **THEN** the full state (all ticks lit, the pulsing end cap) differs from `c` 0.95 by shape alone. Screenshots retained.
- **AC-33** (UI, UI Requirements) — **GIVEN** a tangle needing 15 presses, **WHEN** 7 counted presses have arrived, **THEN** the tangle bar shows 7 of 15 ticks and the prompt reads "MASH" with the bound glyph in Mash mode and "HOLD" in Hold mode. **WHEN** `fish` is rebound to the left mouse button or the gamepad's right trigger, **THEN** the glyph changes the same frame. Screenshots retained.
- **AC-34** (Integration, Game Feel) — **GIVEN** 60 fps and a Kayak state with `can_fish` true, **WHEN** `fish` is pressed in Idle, **THEN** the line is Charging and the cast-power bar is drawn in that frame (at most 16.7 ms later) in the frame log; and **WHEN** `fish` is pressed in Flying or Recovering, **THEN** nothing is queued and no cast starts afterwards. The timing questions of Game Feel stay playtest questions, not criteria.

## Open Questions

| # | Question | Who settles it | By when |
|---|---|---|---|
| 1 | **Is a 23 m starter reach right?** The sketch had 30 m and the owner liked it; the base is 23 m so the geared maximum stays 29.9 m and no Approved GDD changes (owner decision 2026-11-22, provisional). Charge time, flight time and the 15 presses are also sketch-derived starting values. | Owner, at the Godot prototype | The first prototype playtest |
| 2 | **Does the bobber read at 25 to 30 m** through the 270-line frame, fog, dither and vertex wobble, at 75° and 100° field of view (AC-31)? | Technical artist and owner; Retro Rendering's prototype (its Open Question 2) | The engine prototype |
| 3 | **The Unc Stick's `cast_distance`** must be at or under +0.30, and the line ladder's `tangle_escape` steps must keep a worst tangle at 8 presses or more (Formula 4 and 5 checks). | Owner and content work (Gear & Item Database Open Question 2) | Before the MVP's starter items |
| 4 | **Where the water outline meets the dock and berth.** A cast from the berth toward the dock must land on land and tangle (AC-12); the pond scene's outline must leave the dock footprint out. | Level design, with Shade Sweet Spots' scene check | Pond scene authoring |
| 5 | ~~**Hunger's `can_fish(player)` contract**~~ **Closed 2026-11-22**: Hunger, Munchies & Drunk lists this system and confirms that maxed Munchies gates only a new charge (its rule 7). | Hunger, Munchies & Drunk GDD | Done |
| 6 | ~~**Bite Timing's two calls and its duty**~~ **Closed 2026-11-23** by `design/gdd/bite-timing.md`: `bite_started` at FISH ON and `catch_ended` at the end of every catch (not after `line_lost`, when the line is already Idle), its rules 6 and 10; nothing leaks before FISH ON, its rule 4; a tangle never builds a catch request, so rule 14 holds (its AC-20); it lists this system as Hard. | Bite Timing GDD | Done |
| 7 | **Casting from the dock** (on foot) is not in the MVP (owner decision 2026-11-22). Revisit only if wanted: it needs a walking hold and edits to Player Controller and Interaction. | Owner | Vertical Slice, if at all |
| 8 | **Do friends see each other's bobber and line in co-op?** The outcome is deterministic, so replicating the cast is cheap. | Multiplayer GDD | When that GDD is written |
| 9 | **The sounds and the final HUD wording** (the `cast_refused` line, the tangle prompts) belong to Audio, HUD & Catch Banner and the writer. | Audio, HUD & Catch Banner | Their GDDs |
| 10 | **Edits owed to Approved GDDs** are listed under Dependencies (Player Controller, Day, Night & Sleep, Retro Rendering, Shade Sweet Spots, Gear & Item Database, the systems index). None is made by this document. | The owner of each GDD | The next revision of each |
