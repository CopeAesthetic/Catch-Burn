# Bite Timing

> **Status**: Approved 2026-11-23 (third `/design-review`, lean: APPROVED, 0 blocking, 5 recommended open; log: `design/gdd/reviews/bite-timing-review-log.md`). Earlier: designed 2026-11-23 (lean, guided); first and second `/design-review` (lean) 2026-11-23 each NEEDS REVISION with 2 blocking, all fixed the same day. 2026-11-30: status line updated (Technical Setup gate, Concern 2); "minimum text size" reference dropped (owner decision, cross-GDD review C4-02); no rule changed
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode (not an approval)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-30
> **Last Verified**: 2026-11-23
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 1 (The High Is the Progression)

## Summary

Bite Timing is the wait after the line lands, the FISH ON moment and the 1.5 s hook-set. It rolls a wait of about 5 s on open water or 2 s in shade (longer at night, ±1 s so it can't be counted), builds the catch request at the bite so Fish Database can say what bit, and ends every catch for Casting, the clock and the bonus flags. It makes shade the payoff for reading the water and keeps every failure soft: a missed bite costs one cast, and a bonus fish is spent only when it is landed.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Casting & Tangle; Shade Sweet Spots; Fish Database & Spawn Tables; Strains & Unlock Chain; Chill Meter & Smoking; Gear & Item Database; Settings & Input; Fishing Log & Unc` (soft: Day, Night & Sleep; Reel-in Needle; Lost Legends; Pond & Area Travel; Multiplayer)

## Overview

Bite Timing is the second beat of every catch: the quiet wait after the bobber lands, the moment **FISH ON** pops up, and the 1.5 s the player has to press `fish` and set the hook. When Casting & Tangle reports a line on the water, this system asks Shade Sweet Spots once whether the bobber is in shade, and rolls a wait: about 5 s on open water, about 2 s in shade, longer at night, shifted by gear and a second of jitter either way so it cannot be counted out. When the wait runs out it raises FISH ON and, in that same moment, assembles the catch request (the pond, the strain tier, the Chill state, the logged set, the lure, the bonus flags) and asks the Fish Database what bit. A press inside the hook-set window hands that catch to Reel-in Needle; a late press loses it ("It spat the hook"), and nothing else is lost.

The player feels it as the rhythm of fishing: shade means fast bites, so it is the payoff for reading the water (Pillar 2, a reward and never a penalty), and the hook-set is the one reaction test before the needle. Underneath, it is the single place where every input to *what bites* meets: the strain sets the tier and nothing here can raise it (Pillar 1). Without it there is no wait to shorten, no moment for the catch to be decided, and no one to tell Casting, the Needle, the clock and the Chill Meter when a catch starts and ends.

## Detailed Design

### Core Rules

*`game-designer` and `systems-designer` not consulted — Lean mode. Review manually before production.*

Three owner decisions were made on 2026-11-22 and are marked in the rules: a bonus flag is spent only when its fish is **landed**; no wait reaches FISH ON while the clock is held at midnight; and the jitter is ±1 s **capped at half the average wait**. Three more were made at the first design review on 2026-11-23: summed flats on `hookset_window` are never negative (Formula 3), the wait and the catch use **separate random streams** (rule 2), and letting a bonus fish go to reroll it is accepted (Edge Cases). Every number is a starting value from the brief and the browser sketch, untuned, with its range in Formulas.

**The wait**

1. **A wait starts when a line lands on water.** Casting & Tangle sends `line_landed(player, point)` (its rule 6); a tangled line never reaches this system. Each player has at most one line, so at most one wait or catch (rule 15).
2. **The wait is decided once, at landing, and never changes.** In the step `line_landed` arrives, this system:
   - asks Shade Sweet Spots `in_shade(point)` once (its rule 7);
   - reads `is_night` from Day, Night & Sleep once;
   - asks Gear & Item Database for the player's resolved `bite_wait` and `sweet_spot_bonus` (Gear Formula 1, with this system's bases);
   - computes the average wait (Formula 1) and draws the actual wait from it (Formula 2), using the session's **wait dice**: a random stream of its own, separate from the catch dice of rule 7, so a wait draw can never move any player's catch sequence (a test passes a fixed seed to each). Every landing takes exactly one wait draw, whatever the jitter or the floor do with it, and lines that land in the same step draw in player order, so a fixed wait seed always gives the same waits.

   Nothing that happens during the wait changes it: not the sun moving the shade, not night beginning, not a smoke or a change in Chill. The shade answer is published once as `line_shade_checked(player, in_shade)` for the HUD's hint ("Line in the SHADE: quick bites"), and that is all the player is told.
3. **The wait runs on game time.** It stops while `game_time_paused` is true (Settings & Input rule 17, the solo pause) and resumes where it was. In co-op, game time never pauses, so an open phone does not stop it.
4. **Nothing leaks before FISH ON.** Until the wait ends: no catch is rolled, no flag is read, nothing about the wait's length or the fish is published, and the bobber floats without a tell. This keeps Casting & Tangle's rule 8 contract: reeling in and recasting to chase shade is free, but it can never be used to dodge a slow wait or fish for a rarity, because there is nothing to see. (Formula 2 also makes recasting useless once a line has waited: see its note.)
5. **Reeling in early ends the wait.** `line_reeled_in(player)` from Casting (its rule 8) ends the wait at once: nothing is rolled, nothing is reported, no flag is touched, and the player is Idle here.

**FISH ON and the catch**

6. **FISH ON happens when the wait reaches 0**, and everything below happens in that same step, in this order:
   1. `catch_in_progress(player)` becomes true (Day, Night & Sleep rule 6 counts the catch from here);
   2. Casting & Tangle is called with `bite_started(player)`, so the line is Busy and stops reading `fish` (its rule 8);
   3. the catch request is built and sent (rule 7), and the catch result is held, not shown;
   4. the hook-set window opens (rule 8);
   5. `fish_bit(player)` is emitted for the HUD and Audio.
7. **The catch request is built at FISH ON from the values at that moment** (Fish Database, "How a cast becomes a catch"; Chill Meter & Smoking rule 11):

   | Field | Comes from |
   |---|---|
   | pond | The pond the player is fishing in (Pond & Area Travel's current pond; provisional until that GDD exists) |
   | effective tier | Strains & Unlock Chain `tier_for(strain_in_effect(player), pond)` (0 to 4) |
   | Chill state | Chill Meter & Smoking `chill_state(player)` (YAK LOCKED counts as 4) |
   | logged set | Fishing Log & Unc, the player's logged entries in this pond |
   | lure bias | Gear & Item Database: the equipped lure's tag and bias, or none |
   | Lost Legend due | Lost Legends `lost_legend_due(player)`; false while that system does not exist |
   | YAK LOCK bonus due | Chill Meter & Smoking `yak_bonus_due(player)` |
   | random source | The session's catch dice, passed in; a stream separate from the wait dice of rule 2 (a test passes a fixed seed) |

   This system passes each value as it is published and never adjusts one: it computes no tier, adds no odds, and nothing it reads from money, gear stats, shade, time of day or cast distance can change which rarities bite (Pillar 1; Strains & Unlock Chain rule 5). Fish Database clamps out-of-range inputs.
8. **The hook-set window.** For `hookset_window` seconds of game time from FISH ON (Formula 3; 1.5 s base), the first `fish` *pressed* signal sets the hook. A press in the same step as FISH ON counts (Casting edge case: the bite is first, the press is the hook-set). Holding `fish` from before FISH ON does not count; only a new press does. Any press in the window counts, so there is no "too early" and no penalty for mashing (before FISH ON, a press already means "reel in", which is its own small cost).
   - **Hook set** → `fish_hooked(player, catch_result)` goes to Reel-in Needle, and the catch is Hooked.
   - **The window closes with no press** → the catch ends as `hook_missed` (rule 10). The fish is gone ("Too slow. It spat the hook."), and nothing else is lost.
9. **Hooked belongs to Reel-in Needle.** The press that set the hook is consumed here: Reel-in Needle reads only `fish` presses that come after `fish_hooked`, so the hook-set press is never also the needle's first press, including when it arrives in the FISH ON step (confirmed by Reel-in Needle rule 1; Open Question 5 is closed). This system does not run, read or judge the needle. It waits for the Needle to say how it ended: `catch_resolved(player, landed)` or `catch_resolved(player, lost)` (names confirmed by Reel-in Needle rules 8 and 9). Junk goes the same way. Whether junk plays the needle, and how, is the Needle's call; this system treats every catch result alike.

**Ending a catch**

10. **Every catch ends through one routine, with one of these outcomes:** `landed`, `lost` (on the needle), `hook_missed`, or `line_lost(reason)` (rule 12). Ending a catch:
    1. sets `catch_in_progress(player)` false;
    2. calls Casting & Tangle `catch_ended(player)`, except after `line_lost`, when Casting has already made the line Idle (its rule 12);
    3. sends the flag report (rule 11);
    4. emits `catch_finished(player, outcome)` for the HUD and Audio.

    A wait that ends without a bite (reel-in, line lost) is not a catch: no `catch_finished`, no `catch_ended`, no report.
11. **A bonus flag is spent only when its fish is landed** (owner decision 2026-11-22). When the outcome is `landed` and the catch result says it spent a flag, this system reports it once: `yak_bonus_spent(player)` to Chill Meter & Smoking, or `lost_legend_spent(player)` to Lost Legends. On any other outcome nothing is reported, so the flag stays raised and the next FISH ON builds a new request with it (a fresh roll: the bonus may pay an Epic this time and a Legendary the next). The flag's owner still applies its own lapse rules in the meantime (Chill rule 11); a flag that lapsed is simply absent from the next request. A missed hook-set or a fish that got away never costs the player a guaranteed fish (Pillar 2).
12. **A lost line ends whatever is under way.** `line_lost(player, reason)` from Casting & Tangle (its rule 12: a capsize, the midnight drift-off or blackout, a scene load) ends a wait silently (rule 5) and ends a catch as `line_lost`. If the catch was Hooked, Reel-in Needle is told `catch_cancelled(player)` so it closes the gauge (provisional name). Nothing is caught, nothing is spent.

**Night and midnight**

13. **Night lengthens the wait.** If `is_night` was true at landing, the average wait is multiplied by `night_bite_mult` (Formula 1; 1.5, the sketch's). Shade Sweet Spots reports no shade at night, so a night wait is always an open-water wait (Day, Night & Sleep rule 3).
14. **No new bites while the clock is held at midnight** (owner decision 2026-11-22; answers Day, Night & Sleep Open Question 12). From the step the clock reaches 24:00 (`time_of_day` 24.0), no wait reaches FISH ON: every running wait is frozen where it is. A catch already past FISH ON goes on until it ends or the grace runs out (Day, Night & Sleep rule 6). So a bite on another co-op player's line can never stretch the midnight hold, and the hold ends when the last catch already under way ends. The drift-off then cancels every line (rule 12).

**Limits**

15. **One line, one wait.** A `line_landed` for a player who already has a wait or a catch is ignored and a debug build logs it; the same for `line_reeled_in` with no wait, or `catch_resolved` with no Hooked catch. This system never moves state on a stale message (as Casting & Tangle does).
16. **What this system does not do.** It never changes which rarities can bite, never decides whether a fish is landed, and never makes the wait depend on the fish (a long wait never means a rare fish, so the wait can never leak the catch). The Chill state, YAK LOCKED and Drunk do not touch the wait or the hook-set window; "YAK LOCKED makes fishing harder" is Reel-in Needle's (Chill Meter & Smoking rule 10). There is no stamina, no line tension and no cost to a missed bite (Anti-pillar: not a simulation).
17. **Co-op** (provisional until Multiplayer is designed). Each player has their own line, wait, request, window and outcome. The host runs every wait and makes every roll (Fish Database, Co-op); a guest's request carries the guest's own tier, Chill state, logged set, lure and flags. How a guest's hook-set press is timed against network delay is Multiplayer's to settle (Open Questions).

### States and Transitions

The state is per player.

| State | Meaning | `fish` here means | `catch_in_progress` |
|---|---|---|---|
| **Idle** | No line on the water, or the line is Casting's (charging, flying, tangled, recovering) | Nothing (Casting reads it) | False (Casting raises it while Tangled) |
| **Waiting** | Line on water; the wait is counting down | Reel in (Casting reads it) | False |
| **Biting** | FISH ON; the hook-set window is open | Set the hook | True |
| **Hooked** | The Needle has the catch | The needle (Reel-in Needle reads it) | True |

| From | To | Trigger |
|---|---|---|
| Idle | Waiting | `line_landed(player, point)` |
| Waiting | Idle | `line_reeled_in` or `line_lost` (no catch, nothing reported) |
| Waiting | Biting | The wait reaches 0, and the clock is not held at midnight (rules 6 and 14) |
| Biting | Hooked | `fish` pressed inside the window |
| Biting | Idle | The window closes (`hook_missed`) or `line_lost` |
| Hooked | Idle | `catch_resolved(player, landed or lost)` from the Needle, or `line_lost` |

While the clock is held at midnight, a Waiting line stays Waiting with its wait frozen (rule 14). While the solo pause is on, every timer in every state stops (rule 3).

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns the line between them |
|---|---|---|---|
| Casting & Tangle (Approved) | `line_landed(player, point)`, `line_reeled_in(player)`, `line_lost(player, reason)` | `bite_started(player)`, `catch_ended(player)` | Casting owns the line and its landing; this system owns the wait, the bite and ending the catch |
| Shade Sweet Spots (Approved) | `in_shade(point)`, once per landing | — | Shade only answers; this system owns how much faster shade is |
| Day, Night & Sleep (Approved) | `is_night` at landing; `time_of_day` (the midnight hold, rule 14) | `catch_in_progress(player)`, from FISH ON to the end of the catch | Day, Night & Sleep owns the clock and the grace |
| Gear & Item Database (Approved) | Resolved `bite_wait`, `sweet_spot_bonus` (at landing) and `hookset_window` (at FISH ON); the equipped lure's tag and bias | The bases (Formulas 1 and 3) | Gear owns modifiers and stacking; this system owns the bases |
| Strains & Unlock Chain (Approved) | `tier_for(strain, pond)` | — | Strains owns the tier |
| Chill Meter & Smoking (Approved) | `chill_state`, `strain_in_effect`, `yak_bonus_due` (at FISH ON) | `yak_bonus_spent(player)`, only for a landed fish | Chill owns the state and the flag's life; this system decides when it is spent |
| Fishing Log & Unc (Approved) | The player's logged set in this pond | — | The Log owns the record; it hears landings from the Needle, not from here |
| Fish Database & Spawn Tables (Approved) | The catch result (with which flag it spent) | The catch request | This system decides *when*; Fish Database decides *what* |
| Lost Legends *(Alpha, not designed)* | `lost_legend_due(player)` | `lost_legend_spent(player)`, only for a landed fish | Lost Legends owns when the flag is raised; provisional |
| Reel-in Needle (Designed 2026-11-23) | `catch_resolved(player, landed or lost)` | `fish_hooked(player, catch_result)`; `catch_cancelled(player)` | The Needle owns everything after the hook-set (its rules 1 and 8–10) |
| Settings & Input (Approved) | `fish` pressed (the hook-set); `game_time_paused` | — | Settings owns the binding and the pause |
| HUD & Catch Banner (Designed 2026-11-23) | — | `line_shade_checked`, `fish_bit`, the window's time left, `catch_finished(player, outcome)`, `catch_in_progress(player)` (the midnight lines; HUD rule 15, cross-GDD review C5-02) | The HUD owns how it looks |
| Audio (Designed 2026-11-24) | — | `fish_bit`, `catch_finished` | Audio owns the sounds |
| Multiplayer *(Alpha, not designed)* | — | Per-player state; the host rolls | Multiplayer owns replication and the guest's press timing |
| Save/Load (Approved) | — | Nothing: saves are written on waking and on Turn & Burn, never mid-catch; a load starts Idle | None |

## Formulas

Starting values are the brief's and the browser sketch's (`prototypes/catch-n-burn/config.js`: `bite_open` 5, `bite_shade` 2, `bite_jitter` 1, `hookset_window` 1.5, `night_bite_mult` 1.5, the 0.6 s floor), untuned. `stat(key, base)` is Gear & Item Database Formula 1 resolved for the player's loadout with the base this system supplies. The `systems-designer` lens was applied to every formula below (boundaries at minimum, maximum and 0).

### Formula 1: Average wait

Worked out once, when the line lands (rule 2).

The mean_wait formula is defined as:

`gap = stat(sweet_spot_bonus, bite_open_base − bite_shade_base)`
`base_wait = shaded ? max(0, bite_open_base − gap) : bite_open_base`
`mean_wait = stat(bite_wait, base_wait) × (night ? night_bite_mult : 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| bite_open_base | float (s) | 3–10 (start 5) | data file | The average wait on open water with no gear (brief) |
| bite_shade_base | float (s) | above `bite_open_base` × `cap` ÷ (1 + `cap`) (a third of `bite_open_base` at the +0.5 cap) up to `bite_open_base` − 1 (start 2) | data file | The average wait in shade with no gear (brief). The data check refuses a value that is not at least 1 s below `bite_open_base`, and one at or below that floor, so that the largest gap, (1 + `cap`) × (`bite_open_base` − `bite_shade_base`), stays under `bite_open_base`. `cap` is the loaded `sweet_spot_bonus` pct_cap (AC-17) |
| gap | float (s) | 1.5–4.5 at the starts | calculated | The time shade saves. `sweet_spot_bonus` scales it, never the whole wait (Gear, owner decision 2026-11-16) |
| shaded | bool | true / false | Shade Sweet Spots `in_shade(point)`, at landing | Always false at night (Shade Sweet Spots) |
| night | bool | true / false | Day, Night & Sleep `is_night`, at landing | |
| night_bite_mult | float | 1.0–3.0 (start 1.5) | data file | How much slower night bites are (sketch) |
| `sweet_spot_bonus` percent | float | per-key clamp −0.5 to **+0.5** | Gear data | **Per-key cap +0.5** (owner decision 2026-11-22; Gear's global cap is +1.0): the gap can reach 4.5 s at the starting values, and the data check on `bite_shade_base` keeps it below `bite_open_base` for any data that loads, so a shaded base wait is never 0 |
| `bite_wait` percent | float | per-key clamp **−0.3** to +1.0 | Gear data | **Per-key floor −0.3** (owner decision 2026-11-22; Gear's global floor is −0.5): gear can shorten a wait by at most 30% |
| mean_wait | float (s) | 0.35–15 | calculated | The average the actual wait is drawn around |

**Output Range:** at the starting values, open water 3.5 s (best gear) to 10 s (`bite_wait` +100%); shade 0.35 s (`sweet_spot_bonus` +50% and `bite_wait` −30%) to 7 s (`sweet_spot_bonus` −50% and `bite_wait` +100%); night 5.25 to 15 s. With no gear: 5 s open, 2 s shade, 7.5 s night. The `max(0, …)` is a guard only: the data check on `bite_shade_base` (AC-17) keeps `gap` below `bite_open_base` for any data that loads, so it never fires. The ranges above are at the starting values; other legal data moves them, and a `bite_shade_base` just above its floor allows a shaded mean close to 0, where Formula 2's floor applies.

**Examples:**
- No gear, shade, day: gap = 3; base_wait = 5 − 3 = 2; mean_wait = 2 s.
- `sweet_spot_bonus` +20%, shade: gap = 3 × 1.2 = 3.6; base_wait = 1.4; mean_wait = 1.4 s (Gear's own example).
- That, plus a lure at −15% `bite_wait`: 1.4 × 0.85 = 1.19 s.
- No gear, open water, night: 5 × 1.5 = 7.5 s.
- `sweet_spot_bonus` items summing +90%: clamped to +50%; gap = 4.5; base_wait = 0.5.

**Boundaries checked:** with Gear's global cap of +1.0, `sweet_spot_bonus` above +67% made the gap pass 5 s and was inert; the per-key cap removes that, so every percent point stays live. With Gear's global floor of −0.5, the best shaded wait was 0.25 s and spent every bite on the floor (Formula 2); the per-key floor of −0.3 keeps typical geared shade waits near 1 s. Both caps are owed edits to Gear's data (Dependencies). The cap alone is not enough: with `bite_open_base` 10 s and `bite_shade_base` 2 s the capped gap would be 12 s and the guard would pin every shaded wait at 0, so the floor on `bite_shade_base` above ties the two data values together (second design review, 2026-11-23).

### Formula 2: Actual wait

Drawn once, at landing, from the wait dice (rule 2).

The wait formula is defined as:

`j = min(bite_jitter_s, jitter_cap_frac × mean_wait)`
`wait = max(bite_wait_min_s, mean_wait + j × (2u − 1))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| mean_wait | float (s) | 0.35–15 | Formula 1 | |
| bite_jitter_s | float (s) | 0–2 (start 1) | data file | The most the wait may move either side of its average (brief: about ±1 s) |
| jitter_cap_frac | float | 0–0.8 (start 0.5) | data file | Caps the jitter at this share of the average, so a short wait is never swamped (owner decision 2026-11-22). Below 1, a wait is always above 0 before the floor |
| u | float | 0 to under 1 | the wait dice | One uniform draw |
| bite_wait_min_s | float (s) | 0.3–1.5 (start 0.6) | data file | The shortest wait there can be (the sketch's floor), so FISH ON never lands with the splash |
| j | float (s) | 0 to `bite_jitter_s` | calculated | The jitter used for this wait |
| wait | float (s) | 0.6–16 | calculated | Seconds of game time until FISH ON |

**Output Range:** with no gear: open 4–6 s, shade 1–3 s, night 6.5–8.5 s, exactly the brief's ±1 s. With a 1.4 s shaded mean: j = 0.7, so 0.7–2.1 s. The fastest geared shade (mean 0.35 s, j 0.175) is always 0.6 s on the floor. The slowest (mean 15 s) is 14–16 s. **Where the floor bites:** with `j = min(1, 0.5 × mean)` the lowest draw is `mean / 2`, so any mean **below 1.2 s** touches the 0.6 s floor sometimes (a mean of 1.19 s has a lowest raw draw of 0.595 s), and any mean of 0.4 s or less is always on it. The floor lifts the effective average by a hair (1.19 s becomes about 1.19001 s).

**Example:** open water, no gear, u = 0.25: j = min(1, 2.5) = 1; wait = 5 + 1 × (−0.5) = 4.5 s.

**Why uniform, and why it cannot be gamed:** a uniform draw on mean ± j has no memoryless tail. Once a line has waited t seconds, the expected time left is at most mean − t (before the band) or at most j (inside it), and both are less than a fresh mean because j < mean (j is at most half the mean at the start values and at most 0.8 of it across the data range). Reeling in and recasting only to reroll the wait therefore never pays, before counting the cast's own time. Recasting to *reach shade* is the intended move.

### Formula 3: Hook-set window

Resolved once, at FISH ON.

The hookset_window formula is defined as:

`resolved = stat(hookset_window, hookset_window_base) = hookset_window_base + min(Σflat, flat_max)`
`hookset_window = max(hookset_window_base, resolved)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hookset_window_base | float (s) | 1.0–2.0 (start 1.5) | data file | Time to press `fish` after FISH ON, no gear (brief) |
| Σflat | float (s) | 0 or more | Gear data | Summed flat modifiers on `hookset_window`. **Never negative** (owner decision 2026-11-23): gear only ever widens the window. Gear's load check must refuse a negative flat on this key (owed edit 8, Dependencies); a percent modifier on this key already fails it (its AC-3). Until that check exists, and as a safety net after it, this system holds the result at `hookset_window_base` or more (the `max` above), so a bad flat can never narrow the window |
| flat_max | float (s) | 0.1–1.0 (start +0.5) | Gear data | Gear's ceiling on summed flats (its data rule 10; this doc adopts the +0.5 start, Gear Open Question 13) |
| resolved | float (s) | 1.5–2.0 at the starts | Gear Formula 1 | What Gear's resolve returns for this loadout, before this system's floor |
| hookset_window | float (s) | 1.5–2.0 at the starts | calculated | The window for this bite |

**Output Range:** 1.5 s with no gear to 2.0 s with the most gear can add; across the safe ranges 1.0–3.0 s (`hookset_window_base` 1.0 with no gear, up to 2.0 plus a `flat_max` of 1.0). Never below the base, so gear only ever helps (Pillar 2).

**Example:** the Ultralight Spinner (+0.2 s): 1.5 + 0.2 = 1.7 s. Three +0.2 s items: 1.5 + min(0.6, 0.5) = 2.0 s (Gear AC-27). A stray −0.3 s flat: resolved 1.2 s, held at 1.5 s.

**Feedback loops:** one, mild and intended. Faster bites (Formula 1 gear) mean more catches an hour, so more money, so more gear. It is bounded: no gear makes a wait more than 30% shorter, the 0.6 s floor holds, and the cast, the hook-set and the needle take the same time whatever the gear. Nothing in this system feeds back into what bites.

## Edge Cases

*`systems-designer` not consulted — Lean mode. Review manually before production.*

**Same-step order**

- **If the wait reaches 0 in the same step as a `fish` press**: the bite comes first and the press is the hook-set, so the catch goes straight to Hooked (Casting & Tangle's matching edge case). No `line_reeled_in` is raised.
- **If `line_lost` arrives in the same step the wait reaches 0**: the lost line is handled first. There is no FISH ON, no request, and nothing is reported.
- **If a `fish` press arrives in the step the hook-set window runs out**: it counts. The window is checked before it closes, which is the generous reading (Pillar 2).
- **If two players reach FISH ON in the same step**: each one is handled on its own, with its own request, its own draws from the shared catch dice and its own window. They are taken in player order so that a fixed seed gives the same result every time.
- **If two lines land in the same step**: each gets its own wait, one draw each from the shared wait dice, taken in player order (rule 2).

**Timing**

- **If the solo pause starts during a wait or a hook-set window**: the timer stops and starts again where it left off (rule 3). A window is never used up while the game is paused.
- **If the phone is open when FISH ON comes, or during the window**: the window runs on, because the phone blocks gameplay input and never pauses. If no press arrives, the result is `hook_missed` (Settings & Input's edge case). In solo, the Settings screen pauses; the phone does not.
- **If `bite_jitter_s` or `jitter_cap_frac` is 0**: every wait equals its average, so the bite can be counted out. That is legal data for tests and a possible future accessibility option. It is not the shipped value.
- **If the average wait is below 1.2 s**: some of its draws land on the 0.6 s floor, and all of them do at 0.4 s or less (Formula 2). A modest shade loadout does this (Gear's own example, +20% `sweet_spot_bonus` with a −15% lure, is 1.19 s), and it is accepted: the floor is what keeps FISH ON from landing with the splash.

**Night and midnight**

- **If night begins during a wait**: the wait does not change (rule 2). The shade answer it holds stays as it was (Shade Sweet Spots AC-7).
- **If a line lands in the same step night begins**: `is_night` is read at landing, so this is a night wait, and Shade answers "not in shade".
- **If the clock reaches 24:00 with a line Waiting**: the wait freezes (rule 14). In solo, nothing is in progress, so the drift-off comes at once and `line_lost` ends the wait silently. In co-op, the wait stays frozen until another player's catch ends or the grace runs out, and then the drift-off ends it the same way.
- **If a wait reaches 0 in the same step the clock reaches 24:00**: rule 14 holds from that step, so there is no FISH ON. The line stays Waiting with its wait frozen, and solo drift-off or co-op grace then proceed as above. A wait that reached 0 one step earlier was a bite, and the catch holds the clock.
- **If the clock reaches 24:00 during a hook-set window**: the catch is already in progress, so the window runs on. A hook-set leads to the Needle, and the grace covers the whole catch, up to `midnight_grace_s`.
- **If the grace runs out while a catch is Hooked or Biting**: the overnight starts (`overnight_started`, ADR-0003), Casting sends `line_lost`, and the catch ends as `line_lost`. The Needle gets `catch_cancelled`. The fish is not caught and no flag is spent.

**Flags**

- **If `yak_bonus_due` is raised while a line is Waiting**: it is read at FISH ON, so this bite gets it (Chill Meter & Smoking rule 11).
- **If Lost Legend due and the YAK LOCK bonus are both raised**: Fish Database's rule 1 gives the cast to the Lost Legend and reports the bonus as not spent. When the Legend is landed, only `lost_legend_spent` is sent, and the bonus stays for a later bite.
- **If a bonus flag lapses while its catch is Hooked, and the fish is then landed**: the spent report is still sent. The fish was rolled while the flag was valid. The flag's owner treats a report for a flag that is already lowered as doing nothing (provisional for Chill; owed to Lost Legends).
- **If the catch result says a flag was not spent** (the tier is below 3, or a Lost Legend took the cast): nothing is reported, whatever the outcome.
- **If a bonus catch is missed, or lost on the needle, again and again**: the flag stays raised each time and each FISH ON rolls it fresh (rule 11). The only things that limit this are the player's skill and Chill's lapse rules. That is intended: the bonus is a fish in hand, not a bite.

**Inputs and failures**

- **If the strain in effect is from another pond, or there is none**: `tier_for` returns 0 and the request is sober, junk included. This system does not check it.
- **If a strain is in effect but the meter reads Sober**: the request passes `chill_state` 0 as published, and Fish Database treats it as 1 when the tier is above 0 (its Edge Cases).
- **If no lure is equipped**: the request carries no lure bias.
- **If Fish Database refuses the request** (it is not Ready, which cannot happen once the game has started): a debug build stops with the error. A release build ends the catch as `hook_missed`, so the line is never left Busy. Rule 6 stops after the request: no window opens and `fish_bit` is not emitted, so the HUD never announces a bite it cannot offer; `catch_finished(hook_missed)` still goes out, and the HUD shows the miss line only after a `fish_bit`.
- **If the Needle never reports the end of a Hooked catch** (a bug): this system has no timeout of its own. `line_lost` (the drift-off, a capsize or a scene load) still ends it. A debug build logs any Hooked catch older than 120 s.
- **If Hold mode is on** (Settings & Input): the presses Hold mode adds while `fish` is held belong to Casting's tangle and never count as a hook-set. Only a real `fish` press does.

**Degenerate strategies checked**

- **Recasting to reroll the wait**: this never pays (Formula 2, "why uniform").
- **Mashing `fish` to never miss a hook-set**: before FISH ON, a press reels the line in, so mashing throws the cast away. During the window, any press counts anyway.
- **Fishing only in shade**: this is intended. It is the one spatial decision, and night takes it away.
- **Farming a guaranteed bonus fish by missing on purpose**: missing gains nothing. The flag stays, but every attempt still costs a full cast, a wait and a hook-set.
- **Letting a bonus fish go to reroll it** (owner decision 2026-11-23: accepted): the Needle's difficulty shows the rarity (Fish Database), so a player holding an Epic can fail the needle on purpose and roll again for the Legendary. Every try costs a full cast, a wait, a hook-set and the needle, and the flag only ever buys one fish in hand, so it is accepted as cheap. It does mean `yak_legendary_share` is a share per try, not per bonus: the Legendary is a few casts away for a player who wants it. Chill and Economy tuning should read it that way.

## Dependencies

### What this system needs

| System | Type | What it uses | Without it |
|---|---|---|---|
| Casting & Tangle (Approved) | Hard | `line_landed(player, point)`, `line_reeled_in(player)`, `line_lost(player, reason)` | No wait ever starts |
| Shade Sweet Spots (Approved) | Hard | `in_shade(point)`, asked once for each landing | Every wait is an open-water wait |
| Fish Database & Spawn Tables (Approved) | Hard | The catch result for a request, including the flag it spent | No catch can be decided |
| Strains & Unlock Chain (Approved) | Hard | `tier_for(strain, pond)` | Every request is sober (tier 0) |
| Chill Meter & Smoking (Approved) | Hard | `chill_state`, `strain_in_effect` and `yak_bonus_due`, read at FISH ON | No strain or Chill state reaches the odds |
| Gear & Item Database (Approved) | Hard | `bite_wait`, `sweet_spot_bonus` and `hookset_window` resolved for the loadout; the equipped lure's tag and bias | Only the base values are used, with no lure bias |
| Settings & Input (Approved) | Hard | `fish` pressed (the hook-set); `game_time_paused` | No hook-set is possible |
| Fishing Log & Unc (Approved) | Hard (the Log's own Dependencies list it this way) | The player's logged set in the current pond | The request carries an empty set and the catch-up bias does nothing |
| Day, Night & Sleep (Approved) | Soft | `is_night` at landing; `time_of_day` for the midnight hold | No night slowdown and no midnight freeze |
| Lost Legends *(Alpha, not designed)* | Soft, provisional | `lost_legend_due(player)` | Lost Legend due is always false |
| Reel-in Needle (Designed 2026-11-23) | Soft, by contract | `catch_resolved(player, landed or lost)` | A Hooked catch only ends through `line_lost`. Tested with a fake until the Needle is built |
| Pond & Area Travel *(not designed)* | Soft, provisional | The pond the player is fishing in | The scene's own pond id |
| Multiplayer *(Alpha, not designed)* | Soft, provisional | Host authority, and how a guest's hook-set is timed | Solo only |

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Reel-in Needle (Designed 2026-11-23) | Hard | `fish_hooked(player, catch_result)`; `catch_cancelled(player)` |
| Casting & Tangle (Approved) | Soft, by contract | `bite_started(player)`, `catch_ended(player)` (its rules 8 and 9) |
| Day, Night & Sleep (Approved) | Soft | `catch_in_progress(player)` from FISH ON to the end of the catch (its rule 6) |
| Chill Meter & Smoking (Approved) | Soft | `yak_bonus_spent(player)`, sent only when the fish is landed |
| Lost Legends *(Alpha, not designed)* | Hard (index row 15) | `lost_legend_spent(player)`, sent only when the fish is landed; the request that carries its flag |
| HUD & Catch Banner (Designed 2026-11-23) | Hard (index row 26) | `line_shade_checked`, `fish_bit`, the time left in the window, `catch_finished(player, outcome)` |
| Audio (Designed 2026-11-24) | Soft | `fish_bit`, `catch_finished` |

*"Hard" means this system cannot do its job as designed without the neighbour. The "Without it" column is the fallback the tests and the build order use, not a supported mode of play.*

### Not dependencies

Hunger, Munchies & Drunk: a Maxed player cannot cast at all (Casting & Tangle rule 11), so no line reaches this system, and Drunk does not touch the wait. Player Controller: shade is a place on the water, and leaving the kayak arrives through Casting's `line_lost`. Interaction (E). Inventory & Storage: the catch reaches the stringer through the Needle, not through this system. Economy. Retro Rendering. Save/Load: nothing here is saved.

### Circular contracts

- **Casting & Tangle ↔ Bite Timing**: already in the systems index. This doc confirms both calls and the "no leak" duty (rule 4).
- **Bite Timing ↔ Reel-in Needle (new).** The Needle depends on this system for the hooked catch. This system takes one call back, `catch_resolved`, to end the catch. Neither reads the other's internals. Add this to the systems index's Circular Dependencies.
- **Bite Timing ↔ Chill Meter & Smoking, Lost Legends.** Each one reads the other's flag or report, and nothing else.

### Edits owed to Approved GDDs (bidirectional check)

**All seven made 2026-11-23** (owner request, the same session). They were applied to Approved GDDs after those GDDs' approvals and have not been re-reviewed. Day, Night & Sleep OQ12 was narrowed rather than closed: its first half (telling the player the day ends when the catch does) now waits on HUD & Catch Banner. The list below is kept as the record.

1. **Gear & Item Database.** Add the per-key percent pairs: `sweet_spot_bonus` pct_cap +0.5, and `bite_wait` pct_floor −0.3 (owner decision 2026-11-22; Formula 1). Note that Bite Timing adopts `flat_max` +0.5 s for `hookset_window` (Open Question 13, narrowed). In Cross-References, Bite Timing's base values are now written.
2. **Day, Night & Sleep.** Close Open Question 12: no wait reaches FISH ON while the clock is held at 24:00, so only catches already in progress hold the drift-off (rule 14). AC-7 can use the real Bite Timing.
3. **Casting & Tangle.** Close Open Question 6: both calls are defined, the no-leak duty is rule 4, and rule 14 is kept because a tangle never builds a request. The Interactions and Dependencies rows lose "not designed".
4. **Chill Meter & Smoking.** Rule 11 and the Bite Timing rows: the spent report is `yak_bonus_spent(player)`, sent only for a **landed** fish. A miss or a lost fish keeps the flag raised. A report for a flag that is already lowered does nothing. The row loses "provisional".
5. **Shade Sweet Spots.** The Interactions and Dependencies rows lose "not designed". Open Question 1 (is the 3 s gap worth the paddle?) stays open for the playtest.
6. **Strains & Unlock Chain** and **Fishing Log & Unc.** Their Bite Timing rows lose "not designed".
7. **Systems index.** Row 9 gains Fishing Log & Unc, Lost Legends (soft) and Reel-in Needle (soft, `catch_resolved`). Add the Bite Timing ↔ Reel-in Needle circular contract.

**Owed, not yet made (from the 2026-11-23 design review):**

8. **Gear & Item Database.** Add a load check that refuses a negative flat on `hookset_window` (Formula 3: summed flats are never negative), with an AC beside its AC-3 and AC-27.

Lost Legends, Reel-in Needle, HUD & Catch Banner, Audio and Multiplayer must list this system, with the interfaces above, when they are written.

## Visual/Audio Requirements

The art-director lens was applied using the art bible (`design/art/art-bible.md`), sections 1 to 4 and the semantic colours. Section 7, the HUD direction, is not written yet, so every HUD choice below is provisional. `audio-director` and `sound-designer` were not consulted (lean mode), so the audio column is a brief for them.

| Event | Visual | Audio |
|---|---|---|
| Waiting | The bobber sits still with a slow idle bob, the same as every other wait. There are no nibbles and no tell (rule 4). | Ambient pond only |
| FISH ON | The bobber dunks under and jerks. Ripple rings pulse out from it (as in the sketch), staying inside the 1.2 m disc that Casting allows. The headline "FISH ON" appears at the far end of the owner-fixed ramp (`#D8342B`), and the hook-set bar appears under it. | A sharp two-note rising chirp (the sketch's `bite`), with a splash hiss. This is the highest-priority cue in the fishing mix. |
| Hook set | The bar disappears and FISH ON stays up. From here the Needle owns the red-to-green ramp and its chevrons. | A short reel click, then the Needle's sounds |
| `hook_missed` | The bobber pops back up and the line goes slack. The line "Too slow. It spat the hook." appears in Label Cream. | A soft comic "bloop", never a fail sting |
| `line_shade_checked` | A one-line hint, "Line in the SHADE: quick bites" or "Line on OPEN WATER: slower bites" (the sketch's wording, HUD & Catch Banner's call) | None |

**Style constraints**

- **FISH ON is the brightest thing on screen** (art bible, "The fight" mood row and the Hero tier). It keeps its fixed meaning at every vibrance level and is never fogged, dithered or tinted. Its colourblind backup is the Needle's chevron row. At the bite, the shape and the sound carry the cue.
- **The hook-set bar is a draining pill** with tick segments, in Label Cream on Plate, the same grammar as Casting's bars. It is not Warning red, because red means "blocked" and nothing else. Urgency comes from the fill emptying and the headline shaking, not from colour.
- **A miss is never punished in the picture.** No red flash and no camera shake (Pillar 2).
- **Read the Water First (Principle 3).** The ripple rings fade within about 0.6 s and never cover the shade edge next to the line.

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:bite-timing` (bobber dunk animation, ripple rings, FISH ON headline treatment, hook-set bar).

## Game Feel

**Targets**

- **FISH ON lands in the same physics step the wait ends**, with the sound and the visuals together, at most 16.7 ms at 60 fps. The hook-set press is read as an event, so none is lost at 30 fps (Settings & Input).
- **The window is about 1.5 s, which is generous on purpose.** A typical reaction to a sudden sound and picture takes about 0.25 to 0.4 s, so a player who is looking at the screen almost never misses (a starting target, untuned: attentive testers miss at most 1 FISH ON in 20). The test is attention, not reflex (Pillar 2: Chill First). Gear widens the window to at most 2.0 s.
- **The wait should feel like a breath, not a chore.** About 5 s in open water and about 2 s in shade, and you can never count it out (±1 s). Shade should feel clearly faster: the difference between 2 s and 5 s is meant to be felt within a few casts.
- **A miss costs about one cast cycle** (about 3 to 7 s) and nothing else.
- **Weight comes from the sound and the bobber, never the camera** (Player Controller owns the camera).

**Playtest questions** (these go to the owner at the Godot prototype)

1. Is the 3 s shade gap worth paddling for (Shade Sweet Spots Open Question 1)?
2. Is 1.5 s too easy? Does anyone ever miss while they are looking at the screen?
3. Does 7.5 s at night feel slow in a good way, or just slow?
4. Would occasional fake nibbles before FISH ON add tension without breaking the no-tell rule (Open Questions)?

## UI Requirements

This system publishes what the HUD needs and draws nothing itself. HUD & Catch Banner owns placement and layout.

| Element | Shown when | Content |
|---|---|---|
| Shade hint | Waiting | One line, from `line_shade_checked` |
| FISH ON headline | From FISH ON until the catch ends | "FISH ON", large headline type, shaking during Biting |
| Hook-set bar and prompt | Biting | A pill bar that drains over `hookset_window`, with the prompt "[glyph] SET THE HOOK!" |
| Miss line | `hook_missed` | "Too slow. It spat the hook." for about 1.5 s |

- **The glyph follows the player's binding** for `fish` and the active device (Settings & Input).
- **It follows the UI scale option** (Settings & Input Formula 5). Nothing is carried by colour alone: the bar's time left is its fill length, and the prompt has a glyph and a word.

> **📌 UX Flag — Bite Timing**: This system has UI requirements. In Pre-Production, run `/ux-design` for the HUD elements above before writing epics.

## Cross-References

| Source | Section | What this doc takes from it | Where used |
|---|---|---|---|
| Game brief (`design/game-brief.md`) | The 1.5 s hook-set; Bite | 5 s / 2 s averages, ±1 s jitter, 1.5 s window, a miss loses the fish | Formulas 1–3; rule 8 |
| Browser sketch (`prototypes/catch-n-burn/config.js`, `index.html`) | Bite tunables; `pickCatch` at the bite | `night_bite_mult` 1.5, the 0.6 s floor, the catch rolled at FISH ON, the miss line | Formulas; rules 6, 13; Visual/Audio |
| Casting & Tangle (`design/gdd/casting-tangle.md`) | Rules 6, 8, 9, 12, 14; Edge Cases | The three calls in, the two back, the no-leak duty, the same-step order | Rules 1, 4–6, 10, 12; Edge Cases |
| Shade Sweet Spots (`design/gdd/shade-sweet-spots.md`) | Rules 7, 8; AC-7, AC-11 | One shade test per landing, held for the wait; shade only speeds bites | Rule 2; Formula 1 |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | "How a cast becomes a catch"; Co-op; Edge Cases | The request fields, the catch result and its spent flag, host rolls, input clamping | Rules 7, 11, 17 |
| Gear & Item Database (`design/gdd/gear-item-database.md`) | Stat keys; Formula 1; data rule 10; OQ13 | `bite_wait`, `sweet_spot_bonus` (on the 3 s gap), `hookset_window` with `flat_max` +0.5 | Formulas 1, 3 |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`) | Rules 10, 11, 14 | `chill_state`, `strain_in_effect`, `yak_bonus_due` read at the bite; the spent report | Rules 7, 11, 16 |
| Strains & Unlock Chain (`design/gdd/strains-unlock-chain.md`) | Rules 5, 11; Formula 2 | `tier_for`; nothing else raises a tier | Rule 7 |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | Rule on queries | The logged set per pond | Rule 7 |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rules 3, 6; Formula 3; OQ12 | `is_night`, `catch_in_progress`, the midnight hold | Rules 6, 13, 14 |
| Settings & Input (`design/gdd/settings-input.md`) | Rules 17; the phone edge case; OQ2 | `fish` pressed; the solo pause; a window closing behind the phone is a miss | Rules 3, 8; Edge Cases |
| Art bible (`design/art/art-bible.md`) | Semantic colours; "The fight"; Principle 3 | FISH ON's fixed red end; Warning red means blocked only; nothing hides the water | Visual/Audio |

## Acceptance Criteria

The `qa-lead` lens was applied: every core rule and formula has a criterion, formula criteria test a boundary as well as a typical value, and cross-system criteria use fakes until the neighbour exists. Logic and Config criteria are automated (`tests/unit/bite-timing/`), with a fixed-seed random source and a fake game clock; Integration criteria are automated with fakes or the real neighbour; Visual and Feel criteria need a retained screenshot or a playtest note (`production/qa/evidence/`). Times compare within one physics step (1/60 s); formula results within 0.0001.

- **AC-1** (Logic, rules 1–2) — **GIVEN** a fake Casting, **WHEN** `line_landed(p, point)` arrives, **THEN** the state is Waiting and a fake Shade receives exactly one `in_shade(point)` call; **WHEN** the fake Shade's answer flips mid-wait, **THEN** no further call is made and the wait is unchanged.
- **AC-2** (Logic, rule 2, Formula 2) — **GIVEN** a fixed seed, **WHEN** the same landing is replayed, **THEN** the drawn wait is identical; **GIVEN** `is_night` turns true mid-wait, **THEN** the wait is unchanged.
- **AC-3** (Logic, rule 3) — **GIVEN** a wait with 3.0 s left, **WHEN** `game_time_paused` is true for 10 s, **THEN** 3.0 s are still left when it clears; the same for a window with 1.0 s left.
- **AC-4** (Logic, rule 4) — **GIVEN** a Waiting line, **THEN** no catch request has been sent, no flag has been read, and no signal other than `line_shade_checked` has been emitted since landing.
- **AC-5** (Logic, rule 5) — **GIVEN** a Waiting line, **WHEN** `line_reeled_in` arrives, **THEN** the state is Idle, and no request, `catch_finished`, `catch_ended` or flag report is produced.
- **AC-6** (Logic, rule 6) — **GIVEN** a wait reaching 0, **THEN** in that one step, in order: `catch_in_progress` true, `bite_started` to the fake Casting, one request to the fake Fish Database, the window opened, `fish_bit` emitted; the state is Biting.
- **AC-7** (Integration, rule 7) — **GIVEN** fakes publishing pond P, strain S with `tier_for` 3, `chill_state` 2, logged set {a, b}, lure (`bass`, 2.0), Lost Legend due false, YAK bonus due true, **WHEN** FISH ON, **THEN** the request carries exactly those values and the injected random source; **GIVEN** `yak_bonus_due` raised after landing but before FISH ON, **THEN** the request carries it.
- **AC-8** (Logic, rule 8) — **GIVEN** Biting with a 1.5 s window, **WHEN** `fish` is pressed at 1.49 s, **THEN** `fish_hooked` reaches the fake Needle with the held catch result and the state is Hooked; **WHEN** no press by 1.5 s, **THEN** the outcome is `hook_missed`; **GIVEN** `fish` held since before FISH ON and never re-pressed, **THEN** the outcome is `hook_missed`; **GIVEN** the press in the same step as FISH ON, **THEN** Hooked.
- **AC-9** (Logic, rules 9–10) — **GIVEN** Hooked, **WHEN** `catch_resolved(landed)` arrives, **THEN** `catch_in_progress` false, `catch_ended` to Casting, `catch_finished(landed)` emitted, state Idle; the same for `lost` and `hook_missed`. **GIVEN** `line_lost` while Biting or Hooked, **THEN** outcome `line_lost`, no `catch_ended`, and (Hooked) `catch_cancelled` to the Needle.
- **AC-10** (Integration, rule 11) — **GIVEN** a catch result that spent the YAK LOCK bonus, **WHEN** the outcome is `landed`, **THEN** the fake Chill receives `yak_bonus_spent` once; **WHEN** the outcome is `lost`, `hook_missed` or `line_lost`, **THEN** it receives nothing and the next FISH ON's request still carries the flag. The same with Lost Legend due and `lost_legend_spent`. **GIVEN** a result that reports a raised flag as not spent, **THEN** nothing is sent on any outcome.
- **AC-11** (Logic, rule 14) — **GIVEN** two players, A Hooked and B Waiting with 0.5 s left, **WHEN** the fake clock reaches 24.0, **THEN** B never reaches FISH ON while the clock is held, and `catch_in_progress` for B stays false; **WHEN** A's catch ends, **THEN** B is still Waiting with 0.5 s left and no `catch_in_progress` is true, so the fake Day, Night & Sleep's drift-off condition holds.
- **AC-12** (Logic, rule 15) — **GIVEN** Waiting, **WHEN** a second `line_landed` arrives, **THEN** it is ignored and the original wait continues; **GIVEN** Idle, **WHEN** `catch_resolved` or `line_reeled_in` arrives, **THEN** nothing changes.
- **AC-13** (Logic, rule 16) — **GIVEN** 10,000 fixed-seed waits with a fake Fish Database returning a Common for half and a Legendary for half, **THEN** the two groups get the same waits, draw for draw (the wait is drawn before and independent of the catch); **GIVEN** the real Fish Database consuming the catch dice between landings, **THEN** the sequence of waits for a fixed wait seed is unchanged (the streams are separate, rule 2); **GIVEN** `chill_state` 0 vs 4 or `yak_locked` true, **THEN** the mean wait and the window are unchanged.
- **AC-14** (Logic, Formula 1) — **GIVEN** no gear: open day 5.0, shade 2.0, night 7.5. **GIVEN** `sweet_spot_bonus` +0.2 in shade: 1.4. **GIVEN** that plus `bite_wait` −0.15: 1.19. **GIVEN** `sweet_spot_bonus` +0.9 (clamped +0.5) in shade: 0.5. **GIVEN** `bite_wait` −0.5 (clamped −0.3) on open water: 3.5. **GIVEN** `bite_wait` +1.0 at night: 15.0.
- **AC-15** (Logic, Formula 2) — **GIVEN** mean 5 and u 0, 0.5 and 0.999999: waits 4.0, 5.0 and ≈6.0. **GIVEN** mean 1.4 and u 0: 0.7. **GIVEN** mean 0.35 and any u: 0.6. **GIVEN** mean 1.2 and u 0: 0.6 (the floor is not touched); mean 1.19 and u 0: 0.6 (raw 0.595, floor applied); mean 0.4 and u 1 (just under): 0.6. **GIVEN** `bite_jitter_s` 0: every wait equals the mean.
- **AC-16** (Logic, Formula 3) — **GIVEN** no gear: 1.5; one +0.2 flat: 1.7; three +0.2 flats with `flat_max` 0.5: 2.0. **GIVEN** a negative flat reaches this system (a test passes −0.3), **THEN** the window is still 1.5 (the result is held at `hookset_window_base` or more, Formula 3), and the Gear load check refuses such data (Gear's AC).
- **AC-17** (Config, Formulas) — **GIVEN** data with `bite_shade_base` not at least 1 s below `bite_open_base`, or any knob outside its range, **WHEN** it loads, **THEN** the load fails naming the knob. **GIVEN** `bite_shade_base` at or below `bite_open_base` × `cap` ÷ (1 + `cap`) (with `cap` +0.5: open 10 with shade 2, open 5 with shade 1.6, open 6 with shade 2), **THEN** the load fails naming `bite_shade_base`; **GIVEN** open 5 with shade 2 (above the floor of 1.667), **THEN** it loads, and at `sweet_spot_bonus` +0.5 the shaded `base_wait` is 0.5, so the `max(0, …)` guard is never reached for data that loads.
- **AC-18** (Integration, Shade Sweet Spots AC-11; Day, Night & Sleep AC-7) — **GIVEN** the real Shade and a fake clock at 10:00, a bobber in a wedge and one in open water, **THEN** 1,000 fixed-seed waits average 2.0 ± 0.05 s and 5.0 ± 0.05 s; **GIVEN** `is_night`, **THEN** open water averages 7.5 ± 0.05 s.
- **AC-19** (Integration, Strains AC-15) — **GIVEN** the real Strains and Fish Database, Bluegill Dream in effect at Lil' Puffin' Pond, **WHEN** 1,000 fixed-seed bites are rolled, **THEN** every catch is Common or Uncommon.
- **AC-20** (Integration, Casting AC-25; Chill rule 11) — **GIVEN** the YAK LOCK bonus raised, **WHEN** a cast tangles, **THEN** no request is built and the bonus is still raised; **WHEN** the next cast lands and bites at tier 3 and the fish is landed, **THEN** the bonus is lowered once.
- **AC-21** (Visual, Visual/Audio) — **GIVEN** a FISH ON at Sober and at YAK LOCKED vibrance, **THEN** a retained screenshot shows the headline at `#D8342B`, brighter than any world pixel, the bar in Label Cream on Plate, and the ripple inside 1.2 m of the bobber.
- **AC-22** (Feel, Game Feel) — **GIVEN** the Godot prototype, **THEN** FISH ON's sound and headline appear in the same frame as the wait ends (frame capture, retained), and a retained playtest note records each tester's misses while looking at the screen: **pass** when attentive testers miss at most 1 FISH ON in 20 (a starting target, untuned; the owner confirms or changes it at the first playtest). An attentive tester is one told to watch the screen, with the phone closed and no second task; the build logs each FISH ON as hooked or missed, and a miss counts only when the tester confirms they were looking. The note also answers playtest questions 1–3, which are findings, not criteria.
- **AC-23** (Logic, rule 8, edge case) — **GIVEN** Biting with a 1.5 s window, **WHEN** `fish` is pressed in the step the window runs out, **THEN** the state is Hooked; **WHEN** it is pressed one step later, **THEN** the outcome is `hook_missed`.
- **AC-24** (Logic, edge case) — **GIVEN** a wait reaching 0 and `line_lost` arriving in the same step, **THEN** there is no FISH ON, no request, no `catch_in_progress`, no `catch_finished` and no flag report; the wait ends silently.
- **AC-25** (Integration, edge cases) — **GIVEN** Hold mode on and `fish` held through FISH ON, **THEN** the presses Hold mode adds never hook and the outcome is `hook_missed`, while a real new press hooks; **GIVEN** the phone open at FISH ON, **THEN** the window runs on (`game_time_paused` false) and with no press the outcome is `hook_missed`.
- **AC-26** (Integration, edge cases) — **GIVEN** Lost Legend due and the YAK LOCK bonus both raised and a fake Fish Database that gives the cast to the Legend, **WHEN** the fish is landed, **THEN** only `lost_legend_spent` is sent and `yak_bonus_due` is still raised for the next request; **GIVEN** a Fish Database that refuses the request, **THEN** a release build ends the catch as `hook_missed` and sends `catch_ended` (the line is never left Busy), and a debug build stops with the error.
- **AC-27** (Logic, rule 17, edge case) — **GIVEN** two players reaching FISH ON in the same step, **THEN** each gets its own request, window and outcome, taken in player order, so a fixed seed gives the same result every run; **WHEN** one misses the hook-set, **THEN** the other's catch is unaffected. **GIVEN** two lines landing in the same step, **THEN** their waits are drawn in player order, one wait draw each, and a fixed wait seed gives the same two waits every run.
- **AC-28** (Logic, rule 14, edge case) — **GIVEN** a Waiting line whose wait reaches 0 in the same step the fake clock reaches 24.0, **THEN** there is no FISH ON, no request, no `bite_started`, `catch_in_progress` stays false and the line stays Waiting with its wait frozen; **GIVEN** the wait reached 0 one step earlier, **THEN** FISH ON happened and `catch_in_progress` is true when the clock reaches 24.0.
- **AC-29** (Logic, rule 9) — **GIVEN** a press that sets the hook (including one in the FISH ON step), **WHEN** `fish_hooked` reaches a fake Needle, **THEN** that press is not delivered to it as a `fish` press, and the next press is.

**Gaps found by the `qa-lead` lens:** the guest's hook-set timing waits on Multiplayer (AC-27 tests only the host's own per-player handling); the Needle's `catch_resolved` and Lost Legends' flag are tested with fakes until those GDDs exist; whether the shade gap is worth the paddle is a playtest question, not a criterion.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Is the 3 s shade gap worth the paddle?** (Shade Sweet Spots OQ1) 5 / 2 s is the brief's. | Owner | First Godot playtest |
| 2 | **Answered 2026-12-16 by ADR-0015 (Accepted) point 5:** timed on the guest's screen; the host accepts within the window plus measured RTT plus `hookset_allowance_s` (0.25 s). The Multiplayer GDD may revisit. ~~**Guest hook-set timing in co-op.**~~ Is a guest's window timed on the guest's screen (fair under lag, trusts the guest) or the host's (strict, punishes lag)? | Multiplayer GDD, owner | When Multiplayer is designed |
| 3 | **Fake nibbles.** Should the bobber sometimes twitch before FISH ON for tension? Allowed only if random and independent of the real wait and the catch (rule 4). Not in the MVP. | Owner | After the first Godot playtest |
| 4 | **Timing assist** (Settings & Input OQ2). A longer hook-set window as an accessibility option would add to Formula 3's base. | Owner, Settings & Input | After the first Godot playtest |
| 5 | ~~**The Needle's names and press contract.**~~ **Closed 2026-11-23 (Reel-in Needle rules 1 and 8–10):** `fish_hooked`, `catch_resolved` and `catch_cancelled` are confirmed, and so is the consumed hook-set press (rule 9, AC-29). | Reel-in Needle GDD | Closed |
| 6 | **The current pond.** Read from Pond & Area Travel (provisional); the scene's pond id until then. | Pond & Area Travel GDD | When that GDD is written |
| 7 | **Spent report for a lowered flag** (Edge Cases). Lost Legends must treat it as a no-op. Chill already does (its rule 11, made 2026-11-23). | Lost Legends | Lost Legends GDD |
