# Day, Night & Sleep

> **Status**: **Approved 2026-12-01** (fifth review, lean, 0 blocking: the W-1 note confirmed against Save/Load, Inventory & Storage and Hunger; 4 recommended text fixes applied after approval). Before that: Approved 2026-12-01 (fourth review, lean, 0 blocking: the C3-04 fix confirmed). Before that: Needs Revision 2026-11-30 (`/review-all-gdds` Run 3, blocker C3-04, fixed the same day; see `design/gdd/gdd-cross-review-2026-11-30.md`). Before that: Approved (third `/design-review` 2026-11-22, lean, 0 blockers: re-approval after `/review-all-gdds` 2026-11-17 set it to Needs Revision for S4, SB, D-19 and C-07; 17 recommended items, 14 applied the same day, 5 of them as Open Questions 8–12; see `design/gdd/reviews/day-night-sleep-review-log.md`)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean review)
> **Last Updated**: 2026-12-02 (a guest leaving during the overnight now matches Save/Load rule 16 from its sixth review: copied after step 4 with the new day's `left_day`, in Edge Cases and rule 8's note; owner approved, after approval, not re-reviewed). Earlier 2026-12-01 (fifth design review, owner approved: "in the session" is read as each step runs; the W-1 note adds "after a day has passed", the `drunk` reset, and steps 2 and 3 for an absent guest's box entries; rule 8's joiner sentence says "no record is created, restored or removed"; the overnight joiner's catch-up and a guest leaving during the overnight in Edge Cases). Earlier 2026-12-01 (W-1: steps 1 and 4 act on players in the session, absent records catch up on rejoin; re-reviewed in the fifth review). Earlier 2026-12-01 (design review: an overnight joiner's record is made after the wake-up save and before step 5, Save/Load rule 18; "the Cooler's contents" in rule 8 step 1 and AC-13; stale Reel-in Needle clause in rule 6). Before that 2026-11-30 (AC-13 and the spoilage edge case to the stringer only, Open Question 4 closed; cross-GDD review C3-04)
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Day, Night & Sleep is the game's clock and its bed: an in-game day of about 18 real minutes from sunrise to midnight, two warnings before it ends, and a bed the player can use at any hour. When a day ends, by bed or by drifting off at midnight, one overnight handover pays Jimmy for the fish in The Drop Box, delivers the orders, spoils every fish left out and starts the next sunrise. It gives the game a gentle daily rhythm and a soft deadline, in solo and in co-op where everyone sleeps together. Read it for anything that depends on the time of day, the overnight, or spoilage.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `None` (soft: Settings & Input, Scene Flow & Loading, Multiplayer, Player Controller, and catch state from Casting & Tangle, Bite Timing and Reel-in Needle)

## Overview

Day, Night & Sleep is the game's clock and its bed. It runs one in-game day from sunrise to midnight in about 15 to 20 real minutes, tells every other system what time of day it is, and ends the day in one of two ways: the player goes to bed, or at midnight they drift off and wake up in the bed. It then owns the overnight handover, the single moment when Jimmy's payout for the fish in The Drop Box, The Guy's deliveries and the spoiling of everything left out all take effect before the next sunrise. It does not own the rules behind any of those: Economy sets what a fish is worth, Deliveries & Drop Box sets what arrives, and Inventory & Storage sets what spoils. Players meet it as the light changing over the water, a warning that the day is nearly over, and the bed in the shack. Shade Sweet Spots, Bite Timing, Retro Rendering's lighting, the HUD and Audio all read its clock. Without it the day has no shape: no deadline to race, no morning payout, and nothing that makes an overnight delivery mean anything.

## Detailed Design

### Core Rules

> **Owner change 2026-12-22 (after playtest: the day felt too long; not re-reviewed):** `day_length_s` is 720 (12 minutes, was 1080) and `warn1_lead_s` is 120 (was 180), so Night still begins at 21:00. `warn2_lead_s` stays 60, so "Last call" is at 22:30. One real second is 1.5 in-game minutes. Worked examples below that say "at the defaults" still use 1080 and 180. The per-day pace of Economy, Hunger and Chill was set against 1080 s and is owed a re-check.


1. **One clock, one day.** The game has one in-game clock. It runs from sunrise (06:00) to midnight (24:00) once per day, and a day takes `day_length_s` real seconds of running time (Formula 1, about 18 minutes, a starting value to tune). At the default one real second is one in-game minute. Days are counted from 1. A new game starts on day 1 at sunrise.

2. **When the clock runs.** It advances only in the Gameplay and Phone contexts and only while `game_time_paused` (Settings & Input rule 17) is false. It keeps running while the phone is open (brief). It stops in the Main Menu, in Settings in solo, and during the overnight (rule 8). It also stops during Cutscene / Loading, in every kind of transition in solo (Scene Flow & Loading rule 7), so loading or a cutscene never takes time from the day (Pillar 2); in co-op, whose transition stops the host's clock is Open Question 8. In co-op the clock never stops for one player's menu.

3. **Phases and what this system publishes.** The phase is derived from the clock, never stored: **Dawn** 06:00–08:00, **Day** 08:00–19:00, **Dusk** 19:00–21:00, **Night** 21:00–24:00 (the Dawn and Dusk boundaries are data, and Night begins when the first warning fires, Formula 2). This system publishes `time_of_day` (hours, 6.0 to 24.0), `phase`, `is_night`, `seconds_to_midnight` and `day_number`, and emits `phase_changed`. It also emits `warning_raised(player, which)` for each warning (rule 4; `which` is `getting_late` or `last_call`), `overnight_started(reason)` when the handover begins (rule 8; `reason` is `bed` or `midnight`) and `woke_in_bed(player, reason)` after the wake (rule 9). Names and payloads are fixed by ADR-0003 (cross-GDD review C5-01). Dawn and Dusk change the light only. **Night is the one phase with a rule effect** (owner decision 2026-11-17, kept from the brief): while `is_night` is true, Shade Sweet Spots offers no sweet spots and Bite Timing lengthens waits. Those two systems own the numbers; this system owns only when night begins.

4. **Two warnings before midnight** (owner decision 2026-11-17). **"Getting late"** at `warn1_lead_s` (180 s) before midnight and **"Last call"** at `warn2_lead_s` (60 s) before. They are set in real seconds, so they hold if the day length changes. Each shows a banner (HUD & Catch Banner) with a phone chime (Audio). Neither takes input or interrupts play. Night begins at the first warning (owner decision 2026-11-17), so the chime, the banner and the loss of shade spots land together at any day length. At the defaults the first falls at 21:00 and the second at 23:00. Each fires once a day. A player who is already in bed gets neither.

5. **Going to bed** (owner decision 2026-11-17: any hour). The bed is an `interact` object in the shack (Interaction owns the prompt). A player can use it at any hour, and sleeping early skips the rest of the day, so a player with nothing left to do can move on. In solo the overnight starts at once. In co-op, rule 7 applies. The bed cannot be used in the Cutscene / Loading context.

6. **Midnight.** When the clock reaches 24:00 each player drifts off wherever they are, and the overnight starts (reason: midnight). If a catch is in progress at that moment (from the bite, when FISH ON shows, until the fish is landed or lost, including a tangle), the drift-off waits for it to end, for at most `midnight_grace_s` (20 s, Formula 3). The clock stays at 24:00 meanwhile. The grace is counted in game time, so it stops while `game_time_paused` is true (rule 2). A fish landed in that time is kept and, like every fish outside The Drop Box, spoils overnight. In co-op the overnight starts when no player has a catch in progress, or after 20 s. Casting & Tangle, Bite Timing and Reel-in Needle each report a per-player `catch_in_progress` flag, raised at the bite and cleared when the fish is landed or lost (Bite Timing holds the flag for the whole catch, from FISH ON to its end, through Reel-in Needle's fight). **No bite starts after midnight** (Bite Timing rule 14, owner decision 2026-11-22): while the clock is held at 24:00 no waiting line reaches FISH ON, so only catches already in progress at 24:00 hold the drift-off, and the hold can never be stretched by a new bite. This system reads only the flag and never asks how long a catch has left.

7. **Co-op: everyone sleeps together** (owner decision 2026-11-17). There is one clock, the host's. A player who uses the bed while another is still up lies in bed and waits (Player Controller's In Bed state, entered with its `lie_down`; owner decision 2026-11-17, cross-GDD review S4); the world runs on around them. The overnight starts when every connected player is in bed, or at midnight for everyone. A waiting player can get up with `interact` (Player Controller's `get_up`, which stands them beside the bed). A player whose Player Controller leaves In Bed by any other route (a `place`, such as the blackout) also stops counting as in bed (cross-GDD review SB); this system reads Player Controller's published state to know it. Everyone in bed sees who is still up, and everyone still up sees who is in bed (a small HUD line such as "Sam's in bed"; owner decision 2026-11-17, cross-GDD review D-19), so the last player up knows the others are waiting. A player who disconnects stops counting. A player who joins counts as up. A joiner who arrives during the overnight waits for it to finish. In co-op nothing here ever pauses (Pillar 5).

8. **The overnight handover** runs once whenever a day ends, by bed or by midnight. The screen fades to black and the Cutscene / Loading context begins (held actions are cancelled, Settings & Input rule 7). On the frame the handover begins, the context changes **before input is read**, so an action pressed in that frame (a 10th `drink`) is dropped (Hunger, Munchies & Drunk rule 12 and AC-18). On that frame, before the fade, this system emits `overnight_started(reason)`, and Casting & Tangle ends every line that is not Idle on it, so no line, wait or catch survives into the steps below (ADR-0003; cross-GDD review S-10). From MVP the handover is Scene Flow & Loading's **overnight** transition, built at MVP as a fade-only stub (ADR-0007; it replaces the stand-in fade of owner decision 2026-11-17, cross-GDD review C-07): Scene Flow plays the fade and holds the context, the steps below run in its Hold, and this system releases it after the wake-up save and the wake's `place` (step 5 below), so the fade up begins on a placed player (Scene Flow & Loading rules 3, 4 and 5). The steps run in this fixed order, each finishing before the next starts:
   1. **Spoilage.** Every fish the player holds outside The Drop Box is marked spoiled (Inventory & Storage carries it out). A spoiled fish stays in the inventory and sells only at the Quick Sell price, even in The Drop Box (brief). Only fish are touched: gear, weed, food and the Cooler's contents are unchanged.
   2. **Payout.** Every fish in The Drop Box is sold to Jimmy, and the cash is placed in the box (this step calls Deliveries & Drop Box, which hands the box to Economy to price; Economy sets the value, Deliveries & Drop Box keeps the payout and moves the cash). Each catch is credited to the player who dropped it, and the cash waits in the box until that player collects it (Economy rule 8).
   3. **Deliveries.** Every order now due arrives in the box (The Guy's and Jane's); this step calls Deliveries & Drop Box, and the player collects the arrivals from the box (its rule 8). The first strain arrives after the first sleep.
   4. **New day.** `day_number` goes up by 1, the clock returns to sunrise, and `day_started` is emitted. Hunger, Chill and any other system with a daily reset decides its own reset.
   After step 4 and before step 5, **Save/Load's wake-up save** is written (Save/Load rule 5). It is not a numbered step: it changes no game state, and step 5 waits for it. If a quit request is waiting, the game exits after the save without waking the player (Save/Load rule 6). **A guest who joined during the overnight** has their record created or restored next, after the wake-up save and before step 5 (Save/Load rule 18; owner decision 2026-11-30, cross-GDD review C3-01), so step 5 places them with everyone else and no record is created, restored or removed inside steps 1 to 4.
   5. **Wake.** The player is placed in the shack bed (rule 9) and the screen fades up into Gameplay.

   The per-player effects of steps 1 and 4 (spoilage, and Hunger's night charge, `drunk` reset and top-up on `day_started`) touch **players in the session only**, read as each step runs, never from a list taken when the handover begins. A guest who leaves during the handover is still in the session on the host's side until their copy is taken after step 4 (Save/Load rule 16). An absent guest's record is frozen and catches up once when they rejoin after a day has passed (Save/Load rule 14; owner decision 2026-12-01, cross-GDD review W-1). Steps 2 and 3 act on The Drop Box, which is world state keyed by player, so an absent guest's boxed catches are still paid and their due orders still arrive, waiting for them to collect (Deliveries & Drop Box rule 16; Save/Load rule 14).

9. **Wake in bed** is one routine: fade, place the player in the current area's shack, each at their player slot's wake point (slot 1 in the bed, the others at their own `bedside_point`; Player Controller rule 17), with the kayak back at its dock, restore Gameplay input. The `place` (Player Controller rule 17) happens while the screen is still black, as the last act of the handover's Hold before it is released (so the fade up begins on a placed player; Scene Flow & Loading rule 5), and adds no fade of its own. It is called as `wake_in_bed(player, reason)`, with reason `overnight` or `blackout`. The overnight uses it, and so does the 10-beer blackout. The blackout does not run the handover and does not change the clock; Hunger, Munchies & Drunk owns it and calls this routine (confirmed, its rule 13). **A blackout's wake and the handover never run at once:** the wake holds the Cutscene / Loading context, and a handover that falls due during it (in co-op, the last other player getting into bed) starts when the wake ends (Scene Flow refuses the second request, and this system asks again on `transition_finished`, Scene Flow & Loading rule 15).

10. **Saving.** `day_number` and `time_of_day` are part of a save, so a save made mid-day resumes at the same time of day. Save/Load (Repack) decides when a save can be made.

### States and Transitions

| State | The clock | What the player sees |
|---|---|---|
| **Running** | Advances | Normal play. The sky follows the phase. |
| **Paused** | Stopped | Settings in solo, Cutscene / Loading in solo (co-op: Open Question 8), the Main Menu. Entered and left through `game_time_paused` and the input context. |
| **Midnight Grace** | Held at 24:00 | Play continues for at most `midnight_grace_s` of game time while a catch finishes. |
| **In Bed (waiting)** | Advances | Co-op only: this player is lying in bed, others are up. |
| **Overnight** | Stopped | Black screen while rule 8's steps run. |

| From | To | Trigger |
|---|---|---|
| Running | Paused | `game_time_paused` becomes true, or the context becomes Cutscene / Loading (solo; co-op: Open Question 8), Settings (solo) or Main Menu |
| Paused | Running | `game_time_paused` false and the context is Gameplay or Phone |
| Running | Overnight | The bed used in solo, or every connected player in bed in co-op (reason: bed) |
| Running | In Bed (waiting) | The bed used in co-op while another player is up |
| In Bed (waiting) | Running | That player gets up with `interact` |
| In Bed (waiting) | Running | That player's Player Controller leaves In Bed by any other route (a `place` other than the overnight's), or the player disconnects (rule 7) |
| In Bed (waiting) | Overnight | The last player gets into bed, or midnight |
| Running | Midnight Grace | The clock reaches 24:00 while a player has a catch in progress |
| Running | Overnight | The clock reaches 24:00 with no catch in progress (reason: midnight) |
| Midnight Grace | Overnight | No player has a catch in progress, or `midnight_grace_s` of game time has passed |
| Midnight Grace | Paused | `game_time_paused` becomes true (solo): the grace timer and the catch both stop |
| Paused | Midnight Grace | `game_time_paused` false again: the grace timer resumes where it stopped |
| Overnight | Running | Rule 8 step 5 finishes (day `n+1`, sunrise) |
| Overnight | Running | Scene Flow aborts the overnight at its watchdog (Scene Flow & Loading rule 14; a defect path, never a design path). The steps already run stay applied; what happens to the rest, and to a clock still at 24:00, is Open Question 13 (added 2026-11-24, consistency check, not re-reviewed) |

The clock reads 06:00 to 24:00 only. There is no 00:00 to 06:00 state, because the night is the overnight handover, not a stretch of play.

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Settings & Input | `game_time_paused` (solo pause, rule 17); the active input context | — | Settings & Input owns the flag; this system stops its clock on it |
| Interaction (E) | `interact` on the bed (and to get up) | Whether the bed is usable. The bed is never dimmed for a waiting player: "Waiting for [names]" is this system's HUD line, not prompt text (Interaction rule 9) | Interaction owns the prompt |
| Player Controller | Its published state: a player leaving In Bed by any route (rule 7, cross-GDD review SB) | Wake placement in the bed; the drift-off (input cancelled); `lie_down` and `get_up` for a co-op player waiting in bed (its rule 22) | Player Controller owns movement |
| Scene Flow & Loading (Approved 2026-11-24) | Time never runs in a transition in solo (rule 2; its rule 7; co-op is Open Question 8); `transition_finished` | Asks it to start and end the Cutscene / Loading context and play the overnight's fade (rule 8). At MVP that is Scene Flow's fade-only stub (ADR-0007), which replaces this system's stand-in fade (cross-GDD review C-07). The wake's placement is Player Controller's `place`, not Scene Flow's | Scene Flow |
| Shade Sweet Spots | — | `time_of_day`, `phase`, `is_night` | Shade Sweet Spots owns where shade is; none at night |
| Bite Timing, Casting & Tangle | Per-player `catch_in_progress` flag: Bite Timing raises it at the bite and lowers it when the catch ends, through Reel-in Needle's fight; Casting raises it while Tangled | `is_night` (Bite Timing lengthens waits) | Bite Timing owns the wait and the flag for the whole catch; Reel-in Needle reports only how the fight ended, to Bite Timing |
| Economy (Jimmy; Approved 2026-11-23) | — | — (step 2 is Deliveries & Drop Box's handler, which has Economy price the box; ADR-0003, cross-GDD review C3-08) | Economy owns fish value and the Quick Sell price |
| Deliveries & Drop Box (Designed 2026-11-23) | The delivered items and cash | Rule 8 steps 2 and 3 triggers; `day_number` | Deliveries & Drop Box owns the box |
| Inventory & Storage | The spoiled flag on fish | Rule 8 step 1 trigger | Inventory & Storage owns which fish are held where |
| Hunger, Munchies & Drunk; Chill Meter & Smoking | — | `day_started`; the wake-in-bed routine for the blackout | Each owns its own daily reset |
| Retro Rendering | — | `time_of_day`, `phase` (sun direction, tint and fog colour, never fog density); the phase-boundary hours `dawn_end_hour`, `dusk_start_hour`, `night_start_hour` (Formula 2), so its light keys and sun path line up with the phases (added 2026-11-17 for `design/gdd/retro-rendering.md`) | Retro Rendering draws it and owns the sun's path |
| Audio (`design/gdd/audio.md`, Designed 2026-11-24) | — | `phase_changed`, the current phase when a scene is shown, the two warnings, sleep and wake cues | Audio owns the mix (its rules 11, 14, 18) |
| HUD & Catch Banner; Flip Phone & FishMail | — | The warnings, `seconds_to_midnight`, who is still up and who is in bed in co-op; the phone LCD shows the time and day number (provisional) | The HUD and the phone draw them |
| Multiplayer (Alpha) | Players connected, who is in bed | The host-authoritative clock; the overnight start | Multiplayer carries the sync |
| Save/Load (Repack) | — | `day_number`, `time_of_day`; the wake-up save, written between steps 4 and 5, before the wake's `place` (the handover's last act, rule 9; Save/Load rule 5) | Save/Load owns the file |
| Main Menu & Intro (`design/gdd/main-menu-intro.md`, Designed 2026-11-24) | New Sesh | Starts day 1 at sunrise; reads `night_start_hour` for the menu's pinned light (its Formula 3) | Main Menu |

## Formulas

All `data file` values below live in the day-clock config resource, not in code. Time of day is in in-game hours (06:00 is 6.0, midnight is 24.0).

### Formula 1: Clock advance

The clock_advance formula is defined as:

`clock_rate = (24 − sunrise_hour) / day_length_s`
`time_of_day = min(24, time_of_day + clock_rate × dt)` on each frame the clock is running (rule 2)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| sunrise_hour | float | 6.0 | constant | The hour a day starts. Fixed: the art bible's sunrise and the brief's "sunrise to midnight" |
| day_length_s | float | 720–1440 | data file, default 720 | Real seconds of running time from sunrise to midnight (12–24 min; the brief's start is 15–20) |
| clock_rate | float | 0.0125–0.025 | calculated | In-game hours per real second: 1/60 at the default, one in-game minute per real second |
| dt | float | 0–0.1 s | calculated (frame time, capped at 0.1 s) | Time since the last frame. The cap stops a hitch from eating a stretch of the day |
| time_of_day | float | 6.0–24.0 | calculated | The clock. Set to `sunrise_hour` at the new-day step (rule 8) and never goes past 24 |

**Output Range:** 6.0 to 24.0. At `dt` = 0 the clock does not move. `day_length_s` is never 0 because the load check refuses a value under 720. A frame longer than 0.1 s counts as 0.1 s, so a long stall slightly slows the day instead of skipping it.

**Example:** at the defaults, `clock_rate` = 18 / 1080 = 1/60 h/s. After 540 s of running time `time_of_day` = 6 + 540/60 = **15.0**. At 1080 s it is **24.0**. At the maximum `day_length_s` of 1440 the rate is 0.0125 h/s (80 s per in-game hour), at the minimum of 720 it is 0.025 (40 s per hour).

### Formula 2: Phases, night start and warnings

The day_phase formula is defined as:

`night_start_hour = 24 − warn1_lead_s × clock_rate`
`warn2_hour = 24 − warn2_lead_s × clock_rate`
`seconds_to_midnight = (24 − time_of_day) / clock_rate`
`phase = Dawn if time_of_day < dawn_end_hour; Day if < dusk_start_hour; Dusk if < night_start_hour; else Night`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| warn1_lead_s | float | 120–300 | data file, default 120 | Real seconds before midnight of "Getting late". Night begins at this moment (owner decision 2026-11-17) |
| warn2_lead_s | float | 30–120 | data file, default 60 | Real seconds before midnight of "Last call"; must be less than `warn1_lead_s` |
| dawn_end_hour | float | 7.0–10.0 | data file, default 8.0 | Hour Dawn ends and Day begins |
| dusk_start_hour | float | 17.0–20.0 | data file, default 19.0 | Hour Day ends and Dusk begins |
| night_start_hour | float | 16.5–22.5 | calculated | Hour Night begins; the first warning fires here |
| warn2_hour | float | 21.0–23.625 | calculated | Hour "Last call" fires |
| seconds_to_midnight | float | 0–`day_length_s` | calculated | Real seconds of running time left in the day |

The load check refuses a config unless `dawn_end_hour` < `dusk_start_hour` < `night_start_hour` and `warn2_lead_s` < `warn1_lead_s`, naming the first rule broken. Not every pair of in-range knobs is valid together: `day_length_s` 720 with `warn1_lead_s` 300 puts `night_start_hour` at 16.5, below the lowest `dusk_start_hour` (17.0), and `day_length_s` 720 with `warn1_lead_s` 240 puts it at 18.0, below the default 19.0. The load check decides, and its message names the rule broken.

**Output Range:** the four phases tile 6.0 to 24.0 with no gap or overlap. `is_night` is true from `night_start_hour` until the new-day step.

**Example:** at the defaults `night_start_hour` = 24 − 180/60 = **21.0** and `warn2_hour` = 24 − 60/60 = **23.0**. Dawn is 6–8, Day 8–19, Dusk 19–21, Night 21–24: the player gets 3 real minutes of Night and 2 of Dusk. At `day_length_s` = 1440 (rate 0.0125): `night_start_hour` = 24 − 2.25 = 21.75, so the chime and the loss of shade spots still land together, and Dusk is 2.75 hours long.

### Formula 3: Midnight grace

The drift_off rule is defined as:

`midnight_hold_s` = game-time seconds since the clock reached 24:00
`drift_off = (no player has catch_in_progress) OR (midnight_hold_s >= midnight_grace_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| catch_in_progress | bool, per player | true / false | Casting & Tangle (while Tangled), Bite Timing (from FISH ON to the end of the catch, including the needle) | True from the bite (FISH ON) until the fish is landed or lost; false when no catch is under way |
| midnight_grace_s | float | 5–45 | data file, default 20 | The longest the overnight waits for catches to finish |
| midnight_hold_s | float | 0–`midnight_grace_s` | calculated | Game-time seconds the overnight has waited since 24:00; stops while `game_time_paused` is true |

**Output Range:** the overnight starts after 0 to `midnight_grace_s` of game time. With no catch in progress it is 0, so midnight is instant. A catch that is still going at 20 s is cut off by the drift-off like any other action (held actions are cancelled), and the fish is lost as in any failed catch.

**Example:** two players in co-op, one whose flag clears 8 s after midnight and one with none: the rule turns true when that flag clears, at `midnight_hold_s` = **8 s**. A needle fight still going at 20 s: true at **20 s**, and the catch is cancelled. Solo, Settings opened 5 s into the grace and closed 10 s later: the overnight starts 20 s of game time after midnight, which is 30 s of real time.

### Formula 4: Overnight start

The overnight_start rule is defined as:

`overnight_starts = (players_in_bed == players_connected) OR (time_of_day == 24 AND drift_off)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| players_connected | int | 1–4 | calculated (Multiplayer; 1 in solo) | Players currently in the game, the host included |
| players_in_bed | int | 0–`players_connected` | calculated | Players currently lying in the bed (rule 7) |

**Output Range:** boolean, evaluated every frame while Running. `players_connected` is never 0, since the host is always connected, so "everyone in bed" cannot be true of an empty room. If a player disconnects while the others are in bed, `players_connected` drops and the overnight starts that frame.

**Example:** four players, three in bed at 14:00: false, the fourth is still up. The fourth goes to bed: **true**, the overnight starts, and day 2 begins at sunrise for everyone. Solo at 07:00 with the bed used: 1 == 1, **true** at once.

**Feedback loops:** none. The clock depends on nothing the player does. `day_length_s` is the one number the whole economy's per-day cadence hangs on: changing it changes income, hunger and spoilage per real minute, so Economy, Hunger and Chill must tune against it and re-check when it moves.

## Edge Cases

`game-designer`, `systems-designer` and `ux-designer` were not consulted for Detailed Design and this section (Lean mode). Review manually before production.

**The clock and pausing**

- **If the Settings screen is open in solo when midnight would arrive**: it does not arrive. The clock is stopped (rule 2), so midnight waits until Settings closes.
- **If Settings is open in co-op when the clock reaches 24:00**: the clock never stopped, so the drift-off happens. Settings closes as for any context exit and its file is written (Settings & Input rule 15).
- **If the phone is open at midnight**: it closes with the drift-off, and held actions are cancelled (Settings & Input rule 7).
- **If the gamepad disconnects or the window loses focus during the overnight**: the handover continues, because it runs on no game time. The notice shows when Gameplay resumes.
- **If a frame hitch lasts longer than 0.1 s**: the clock advances by 0.1 s only (Formula 1), so a stall slightly slows the day and never skips a warning or midnight.
- **If the clock would show an earlier time than it did a moment ago on a co-op client**: it never runs backwards. A correction from the host that would move it back holds the client's clock until the host catches up.

**Midnight, the bed and the warnings**

- **If the bed is used on the same frame as midnight**: the result is the same overnight. The reason is recorded as midnight, with no other difference.
- **If the player is on the kayak, or on any pond, at midnight**: they drift off there and wake in the current area's shack bed, and the kayak returns to its dock (rule 9). Nothing is lost beyond rule 8.
- **If a catch is still going when `midnight_grace_s` runs out**: the drift-off cancels it like any other held action, and the fish is lost as in a failed catch (Formula 3).
- **If FISH ON shows before midnight and the hook-set comes after it**: the catch counts as in progress from the bite, so the drift-off waits for it, up to `midnight_grace_s` (rule 6).
- **If Settings opens in solo during Midnight Grace**: the grace timer stops with the catch and resumes when Settings closes, so opening Settings never costs the fish (rule 6, Formula 3).
- **If a fish is placed in The Drop Box before the overnight starts, including during the grace seconds**: it counts as in the box at rule 8 step 2. Step 2 reads the box at that moment.
- **If a save is made during Midnight Grace**: a catch in progress is not saved, so loading it starts the overnight at once.
- **If a save is loaded, or a player joins, after a warning's hour has passed**: that warning is not replayed. A later warning still fires when its hour arrives.
- **If the loaded `time_of_day` is above 24 or below 6**: it is clamped into 6.0 to 24.0. A save at exactly 24.0 starts the overnight on load.
- **If `day_length_s` changes between a save and its load**: `time_of_day` is saved in in-game hours, so it stays valid, and only the speed changes.

**Spoilage and the overnight**

- **If a fish is on the stringer when the overnight starts**: it spoils. Only The Drop Box protects a fish (brief). The stringer is the only fish container: no Cooler holds fish and none keeps one fresh (Inventory & Storage rules 5 and 11, which close Open Question 4).
- **If the player sleeps with nothing to sell and no orders due**: the overnight still runs, and the day number still goes up. Nothing else changes.
- **If the player sleeps at 06:00, again and again**: each sleep is a full day. No limit applies (Pillar 2). Any daily reset in Hunger or Chill would be available on demand, so those systems must not make sleep a free refill (Open Question 3).
- **If the game is closed during the overnight**: the quit is queued (Save/Load rule 6). The handover finishes, the wake-up save is written, and the game exits without fading up. The next load is the new morning, with every step applied. The handover is never half-applied. If Scene Flow aborts the overnight instead (its watchdog, a defect path), the queued quit exits without saving, so the next load is the save from before that overnight, never a half-applied one (Save/Load rule 6; owner decision 2026-11-24, consistency check, not re-reviewed).

**Co-op**

- **If a player disconnects while the others are in bed**: they stop counting (Formula 4), and the overnight starts that frame if everyone left is in bed.
- **If a player joins while everyone else is in bed**: they count as up, so the overnight waits for them or for midnight.
- **If a player joins during the overnight**: they wait on a black screen and wake with the others at sunrise (Multiplayer owns the join). Their record is created or restored after the wake-up save and before step 5's wake, so no overnight step touches it and step 5 places them (rule 8; Save/Load rule 18). A returning guest whose `left_day` is before the new day catches up once in that slot: their stringer fish spoil and they take one night of Hunger (Save/Load rule 14).
- **If a guest leaves during the overnight** (a quit or a lost connection after the handover begins and before the wake-up save, Save/Load rule 17): their own game leaves at once, but on the host's side they stay in the session for the handover. Their record is copied after step 4 and before the wake-up save, so it holds the night's spoilage and Hunger charge, its `left_day` is the new day, and the wake-up save writes it (Save/Load rule 16). They catch up nothing when they rejoin, and one overnight never charges a guest twice. A guest who leaves after the wake-up save is copied as they leave. A guest who joined during the overnight and leaves before their record is restored leaves that record as it was, so a later restore still catches up; one who leaves and rejoins within the same overnight is restored from the after-step-4 copy (Save/Load rules 14, 16 and 18).
- **If two players use the bed on the same frame**: both count, and the order does not matter.
- **If the host leaves**: the session ends (Multiplayer owns it, Open Question 5). This system keeps no clock of its own for a guest.

## Dependencies

**Upstream (this system depends on):** none that are hard. It works with nothing else built, and each link below degrades to a simpler day.

| System | Hard / soft | What it needs | Without it |
|---|---|---|---|
| Settings & Input | Soft | `game_time_paused` and the input context (rule 2) | The clock never pauses for Settings, the pad disconnect or focus loss |
| Scene Flow & Loading (Approved 2026-11-24) | Soft | The Cutscene / Loading context and the overnight's fade (rule 8; its overnight kind, rule 4); the wake's placement is Player Controller's `place` (rule 9) | At MVP Scene Flow's fade-only overnight transition (ADR-0007); its fade is `cover_fade_s` |
| Multiplayer (Alpha) | Soft | Players connected; who is in bed; the host-authoritative clock (rule 7, Formula 4) | Treated as solo: one player, no waiting in bed |
| Casting & Tangle, Bite Timing | Soft | A per-player `catch_in_progress` flag, raised at the bite (rule 6, Formula 3); Reel-in Needle's fight is covered by Bite Timing's flag | No grace: midnight cuts in at once |
| Player Controller (`design/gdd/player-controller.md`) | Soft | Its `place` for the wake in bed (rule 9; also the blackout), and `lie_down` / `get_up` for a co-op player waiting in bed (rule 7; its rule 22). Moved from Downstream 2026-11-17 (cross-GDD review C-04): this system calls Player Controller, not the reverse | No placement: the player wakes where they drifted off |

**Downstream (depends on this system):**

| System | Hard / soft | Interface |
|---|---|---|
| Shade Sweet Spots | Hard | `time_of_day`, `phase`, `is_night`; no sweet spots at night |
| Deliveries & Drop Box (Designed 2026-11-23) | Hard | Rule 8 steps 2 and 3; `day_number`; the box as the one place fish are safe |
| Economy (Jimmy) | Hard | Rule 8 step 2: the payout runs inside the handover |
| Inventory & Storage | Hard | Rule 8 step 1: the spoiled flag on every fish outside the box |
| Interaction (E) | Soft | The bed as an `interact` object, and getting up (settled soft both ways with the owner 2026-11-17, Interaction design review C-06: every other object works without the bed) |
| Save/Load (Repack) | Hard | `day_number` and `time_of_day` are saved (rule 10); the wake-up save runs inside the handover after step 4 (rule 8) |
| Main Menu & Intro (`design/gdd/main-menu-intro.md`, Designed 2026-11-24) | Hard | New Sesh starts day 1 at sunrise at slot 1's wake point (rules 1 and 9); `night_start_hour` for the menu's pinned light (its Formula 3) |
| Bite Timing | Soft | `is_night` (longer waits); `time_of_day` 24.0 (no new bites while the clock is held, its rule 14) |
| Retro Rendering | Soft | `time_of_day`, `phase` and the three phase-boundary hours, for light direction, tint and fog colour |
| Audio (Designed 2026-11-24) | Soft | `phase_changed`, the current phase when a scene is shown, the two warnings, sleep and wake cues |
| HUD & Catch Banner; Flip Phone & FishMail | Soft | The warnings; `seconds_to_midnight`; who is still up and who is in bed; the phone LCD shows time and day |
| Hunger, Munchies & Drunk; Chill Meter & Smoking | Soft | `day_started`; the wake-in-bed routine (blackout) |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | Soft | `day_number` (a row's first day); `is_night`, passed in the phone's Ask Unc request (added 2026-11-22) |

**Not a dependency:** Fish Database & Spawn Tables. It states that time of day never changes which fish bites (its "What never changes which fish bites"), so this system never feeds a pool. Gear & Item Database: gear is never lost to a drift-off.

**Bidirectional check.** The systems index listed Day, Night & Sleep as a dependency of only Shade Sweet Spots (row 7), Deliveries & Drop Box (row 22) and Audio (row 29). Since this GDD was written the index also lists it on the rows for Interaction (E), Bite Timing, Hunger, Inventory & Storage, Economy, Save/Load and Main Menu & Intro, and row 3 now shows its soft upstream links. Retro Rendering's row (6) and GDD list it too (2026-11-17). Chill Meter & Smoking, HUD & Catch Banner and Flip Phone & FishMail (all soft dependents) are not on the index yet. Player Controller is now upstream of this system (index row 3, 2026-11-17). Each dependent's GDD must list Day, Night & Sleep as a dependency when it is written.

## Visual/Audio Requirements

Optional for a Core system; kept short. `art-director` and `audio-director` were not consulted (Lean mode).

- **Light follows the phase** and only the light. Time of day changes light direction, tint and fog colour, **never fog density** (art bible). Dusk carries the Ember sun (`#E08A3C`), and Night is the art bible's cool indigo-slate with top-down moonlight and flat, low-contrast water. Dawn and Dusk blend smoothly across the whole phase, however long it is (two in-game hours each at the defaults; Dusk runs 0.5 to 2.75 hours across the day-length range), with no pop at a phase boundary. The blend follows Retro Rendering's light keys (its Formula 3), which key off the phase-boundary hours this system publishes. Retro Rendering owns the look.
- **The 3:1 shade gap is checked at every time of day** (art bible, Open risk), so the sweet spots stay readable through Dusk and are gone, not merely faint, at Night.
- **The two warnings** are a banner on a Plate backing (HUD & Catch Banner) with a flip-phone chime (Audio). "Last call" is a little more insistent than "Getting late" but never an alarm (Pillar 2). A banner always accompanies the chime, so the warning never depends on hearing it.
- **Ambience follows the phase** (Audio owns it; Audio rules 9-11, a 20 s crossfade on `phase_changed`): dawn birdsong, daytime pond, dusk loons and peepers (the brief's dusk-pond reference), night crickets and lapping water.
- **Sleep and wake:** a fade to black, a "Day N" card, a fade up on the bed. A drift-off at midnight uses the same fade, so it reads as nodding off, never as a game over. It never uses a flash.

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:day-night-sleep` to produce per-asset visual descriptions, dimensions, and generation prompts from this section.

## Game Feel

Optional for a Core system. The day's pace and the overnight's brevity are what the player feels.

- **Pace:** one real minute is one in-game hour at the default, so the three real minutes of Night are felt as a short, quiet last stretch. The day length is judged in the first Godot playtest (Open Question 6).
- **Warnings never startle:** no sound above the ambience's own level, no screen shake, no input taken.
- **The overnight is short.** At the defaults the overnight takes at most 3.3 s from the start of the fade out to the end of the fade up: a 0.4 s fade out (Scene Flow & Loading's `cover_fade_s`, its fade-only stub from MVP; ADR-0007), a black hold of 1.5 s or less while steps 1 to 4 of rule 8 run plus up to 1.0 s for Save/Load's wake-up save (its write budget, Save/Load rule 10), and a 0.4 s fade up. Step 5 (the wake) places the player while the screen is still black, as the last act of the black hold before the fade up begins, with no fade of its own (rule 9, AC-22). The three systems whose steps take time (Inventory & Storage, Economy, Deliveries & Drop Box) share a combined budget of 1.5 s for them, so waiting overnight never feels like a loading screen.
- **Waking gives control back at once:** the player can move as soon as the fade up ends.

## UI Requirements

- **Phone LCD:** shows the in-game time (12-hour, "6:00 AM") and "Day N" (provisional, Open Question 7).
- **HUD:** no permanent clock; the sky is the clock. It shows the two warning banners, and in co-op a small list of who is still up while this player lies in bed ("Waiting for Sam, Alex"), and, to players still up, who is in bed ("Sam's in bed", rule 7).
- **Bed prompt (Interaction):** "Sleep" in solo, "Go to bed" in co-op while others are up, "Get up" while waiting.
- **Overnight card:** "Day N" on black, for the length of the hold.

> **📌 UX Flag — Day, Night & Sleep**: This system has UI requirements. In Pre-Production, run `/ux-design` for the warning banners, the co-op waiting list and the overnight card **before** writing epics. Stories that touch these screens should cite `design/ux/` specs, not this GDD.

## Cross-References

| This document references | Where | What |
|---|---|---|
| Game brief (`design/game-brief.md`) | Timescale; Fail states; Features, Inside the shack (Bed, Drop Box); Jimmy | A day lasts about 15–20 minutes, sunrise to midnight; midnight drift-off; fish outside The Drop Box spoil to the Quick Sell price; Jimmy pays and deliveries arrive overnight; proposed: night has no shade and slower bites, bed at any hour |
| Game concept (`design/gdd/game-concept.md`) | Pillars 2 and 5; Risks (the midnight deadline) | A deadline in a "nowhere to be" game must rarely surprise a player and warn clearly; co-op never pauses |
| Player Controller (`design/gdd/player-controller.md`) | Rules 17 and 22 | `place` for the wake and the blackout; `lie_down` and `get_up` for waiting in bed (rule 7) |
| Settings & Input (`design/gdd/settings-input.md`) | Rule 17; rule 7; the context table | `game_time_paused`; held actions cancelled on a context change; the Phone and Gameplay contexts run game time |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | "What never changes which fish bites" | Time of day never changes which fish bites, only how fast (Bite Timing), so this system feeds no pool |
| Gear & Item Database (`design/gdd/gear-item-database.md`) | Edge cases | Gear is never lost to a drift-off. Its "fish and Cooler contents only" is an upper bound covering the blackout too, and its edge case defers to this GDD for what a drift-off does (checked by /consistency-check 2026-11-17: not a conflict) |
| Art bible (`design/art/art-bible.md`) | Time of day; Night water; the 3:1 shade gap | Light direction, tint and fog colour change, never fog density; night water is flat; the shade check holds at every time of day |

## Acceptance Criteria

Test types: **Logic** = automated unit test in `tests/unit/day_night_sleep/`. **Integration** = automated test or documented playtest with the named system. **UI** = retained screenshot in `production/qa/evidence/`. **Check** = a scripted or profiler check. Criteria marked *waits on* cannot run until that system exists. Until then, Logic tests may stand in a fake consumer for it. Defaults below are `day_length_s` 1080, `warn1_lead_s` 180, `warn2_lead_s` 60, `dawn_end_hour` 8, `dusk_start_hour` 19, `midnight_grace_s` 20.

**The clock**

- **AC-1** (Logic, rule 1, Formula 1) — **GIVEN** a new game, **THEN** `day_number` is 1 and `time_of_day` is 6.0. **WHEN** 540 s of running time pass at 60 fps, **THEN** `time_of_day` is 15.0 (± 0.01). **WHEN** 1080 s have passed, **THEN** it is 24.0 and never exceeds 24.0 after that.
- **AC-2** (Logic, Formula 1 boundaries) — **GIVEN** `day_length_s` = 720, **WHEN** 360 s pass, **THEN** `time_of_day` is 15.0 (± 0.01). **GIVEN** `day_length_s` = 1440, **WHEN** 720 s pass, **THEN** it is 15.0 (± 0.01). **WHEN** a frame has `dt` = 0, **THEN** the clock does not move. **WHEN** a frame has `dt` = 0.5, **THEN** it advances as if `dt` were 0.1. **GIVEN** a config with `day_length_s` = 600, **WHEN** it loads, **THEN** the load is refused, naming `day_length_s`.
- **AC-3** (Logic, rule 2) — **GIVEN** solo with `game_time_paused` true, **WHEN** 10 s pass, **THEN** `time_of_day` is unchanged (± one frame). **GIVEN** the Phone context, **WHEN** 10 s pass, **THEN** it has advanced 0.1667 h (10 in-game minutes, ± 0.01). **GIVEN** the Cutscene / Loading context, **WHEN** 10 s pass, **THEN** it is unchanged. **GIVEN** co-op with Settings open for 10 s, **THEN** it has advanced 0.1667 h. *The co-op part waits on Multiplayer.*

**Phases and warnings**

- **AC-4** (Logic, rule 3, Formula 2) — **GIVEN** the defaults, **WHEN** `time_of_day` is 7.99, 8.0, 18.99, 19.0, 20.99 and 21.0, **THEN** `phase` is Dawn, Day, Day, Dusk, Dusk and Night, and `is_night` is true only at 21.0. **THEN** `phase_changed` is emitted exactly once at each of 8.0, 19.0 and 21.0. **GIVEN** `day_length_s` = 1440, **THEN** `night_start_hour` is 21.75 and `warn2_hour` is 23.25 (± 0.01).
- **AC-5** (Logic, Formula 2 load check) — **GIVEN** a config with `warn2_lead_s` = 200 and `warn1_lead_s` = 180, **WHEN** it loads, **THEN** the load is refused, naming `warn2_lead_s`. **GIVEN** `dusk_start_hour` = 22, **THEN** it is refused, naming `dusk_start_hour`. **GIVEN** `day_length_s` = 720 with the other defaults, **THEN** it loads, with `night_start_hour` 19.5. **GIVEN** `day_length_s` = 720 and `warn1_lead_s` = 300, **THEN** it is refused, naming `dusk_start_hour`.
- **AC-6** (Logic + UI, rule 4) — **GIVEN** a day running at the defaults, **WHEN** `time_of_day` reaches 21.0, **THEN** "Getting late" is shown once with its chime, and at 23.0 "Last call" once. Neither takes input or pauses the clock. **GIVEN** a player in bed at 21.0, **THEN** neither is shown. **GIVEN** a save loaded at 22.5, **THEN** "Getting late" is not shown, and "Last call" is shown at 23.0. Screenshots of both banners retained. *The banner part waits on HUD & Catch Banner.*
- **AC-7** (Integration, rule 3) — **GIVEN** `is_night` is true, **WHEN** Shade Sweet Spots is queried, **THEN** it reports no sweet spots, and Bite Timing's wait is longer than at `is_night` false (Bite Timing Formula 1: 7.5 s against 5 s with no gear; its AC-18).

**Bed and midnight**

- **AC-8** (Logic, rule 5, Formula 4) — **GIVEN** solo at 07:00, **WHEN** the bed is used, **THEN** the overnight starts in the same frame. **GIVEN** the Cutscene / Loading context, **THEN** the bed cannot be used.
- **AC-9** (Logic, rule 6, Formula 3) — **GIVEN** no catch in progress, **WHEN** the clock reaches 24.0, **THEN** the overnight starts at once. **GIVEN** a fake `catch_in_progress` flag that clears 8 s after midnight, **THEN** it starts 8.0 s later, with the clock held at 24.0. **GIVEN** a flag that never clears, **THEN** it starts 20.0 s later and the catch is cancelled. **GIVEN** the flag raised 0.5 s before midnight (FISH ON shown, hook not yet set), **THEN** the clock holds at 24.0 and the overnight starts when the flag clears, or 20.0 s after midnight if it never does. **GIVEN** co-op where one player's flag clears at 8 s and another has none, **THEN** it starts 8.0 s later. **GIVEN** solo, a flag that never clears, and Settings opened 5 s into the grace for 10 s, **THEN** the overnight starts 20.0 s of game time after midnight (30 s of real time) and the catch is not cancelled earlier.
- **AC-10** (Integration, rule 6) — **GIVEN** a fish landed 5 s into the grace, **WHEN** the overnight runs, **THEN** the fish is kept and marked spoiled. *Waits on Casting & Tangle and Inventory & Storage* (fakes until then).
- **AC-11** (Logic, rule 7, Formula 4) — **GIVEN** four connected players, three in bed, **THEN** the overnight has not started. **WHEN** the fourth gets into bed, **THEN** it starts that frame. **GIVEN** three in bed and the fourth disconnects, **THEN** it starts that frame. **GIVEN** a waiting player presses `interact`, **THEN** `players_in_bed` drops by 1, Player Controller's `get_up` is called and the player is up; a bed use while another player is up calls `lie_down`. **GIVEN** a waiting player moved out of In Bed by a `place` other than the overnight, **THEN** `players_in_bed` drops by 1. **GIVEN** a player joins while the others are in bed, **THEN** it does not start until they get in bed or midnight. *Waits on Multiplayer* (a fake player count until then).
- **AC-23** (UI, rule 7; added 2026-11-22, design review) — **GIVEN** co-op with Sam in bed and Alex up, **THEN** Sam's HUD shows "Waiting for Alex" and Alex's HUD shows "Sam's in bed". **WHEN** Sam gets up, **THEN** both lines are gone within one frame of `players_in_bed` changing. Screenshots of both lines retained. *Waits on HUD & Catch Banner and Multiplayer.*

**The overnight**

- **AC-12** (Logic + Integration, rule 8) — **GIVEN** fakes for Inventory, Economy and Deliveries, each logging its call and taking 1 s, and a fake wake-up save that logs its call, **WHEN** the overnight runs, **THEN** the log reads spoilage, payout, deliveries, new day, wake-up save, wake, each beginning only after the one before has finished.
- **AC-13** (Integration, rule 8 step 1) — **GIVEN** one fish in The Drop Box and two on the stringer, **WHEN** the overnight runs, **THEN** the two on the stringer are spoiled and the one in the box is not (corrected 2026-11-30, cross-GDD review C3-04: the Cooler holds no fish, Inventory & Storage rule 5). **THEN** gear, weed, food and the Cooler's contents are unchanged. **WHEN** a spoiled fish is later dropped in the box, **THEN** it is paid at the Quick Sell price. *Waits on Inventory & Storage and Economy.*
- **AC-14** (Logic, rule 8 step 4) — **GIVEN** day 1 at the overnight's end, **THEN** `day_number` is 2, `time_of_day` is 6.0, and `day_started` is emitted exactly once.
- **AC-15** (Integration, rule 9) — **GIVEN** the player on the kayak at midnight, **WHEN** the overnight ends, **THEN** the player is in the shack bed, the kayak is at its dock, and Gameplay input is live. **GIVEN** a blackout, **WHEN** the wake routine runs, **THEN** none of rule 8's steps run and `time_of_day` is unchanged. *Waits on Scene Flow & Loading and Hunger, Munchies & Drunk* (fakes until then).

**Saving and edge cases**

- **AC-16** (Logic, rule 10, edge cases) — **GIVEN** a save at day 3, 15.5, **WHEN** it loads, **THEN** `day_number` is 3 and `time_of_day` is 15.5. **GIVEN** a save with `time_of_day` 30.0, **THEN** it loads as 24.0 and the overnight starts. **GIVEN** 2.0, **THEN** it loads as 6.0. **GIVEN** `day_length_s` changed between save and load, **THEN** `time_of_day` is unchanged.
- **AC-17** (Integration, edge case) — **GIVEN** a quit request during the overnight, **WHEN** the game restarts and the last save is loaded, **THEN** it is the wake-up save of that overnight: `day_number` is one higher, `time_of_day` is `sunrise_hour`, and steps 1 to 4 are all applied (fish spoiled, payout in the box, orders arrived), with no step half-applied. **GIVEN** the request arrives before step 1 has started, **THEN** the same.
- **AC-18** (Logic, edge case) — **GIVEN** a co-op client whose clock is ahead of the host's by 0.5 s, **WHEN** it receives the host's time over 1000 frames of simulated jitter, **THEN** its `time_of_day` never decreases between frames. *Waits on Multiplayer.*
- **AC-19** (Integration, edge case) — **GIVEN** the phone open and `fish` held at midnight, **WHEN** the clock reaches 24.0, **THEN** the phone closes and `fish` sends *cancelled* (Settings & Input rule 7). **GIVEN** Settings open in co-op at midnight, **THEN** it closes and the settings file is written.

**Performance and look**

- **AC-20** (Check, performance) — **GIVEN** a day running at 60 fps on min-spec hardware (platform decision 2026-12-14), **WHEN** profiled for 60 s, **THEN** this system's own processing averages ≤ 0.05 ms per frame.
- **AC-21** (UI, rule 3) — **GIVEN** a day on the home pond, **WHEN** `time_of_day` is 6.0, 12.0, 19.5, 21.0 and 23.9, **THEN** the sky, light direction and tint differ at each, and fog density is identical at all five (screenshots retained). *Waits on Retro Rendering.*
- **AC-22** (Check, Game Feel) — **GIVEN** the defaults and fakes that each take 0.5 s, **WHEN** the overnight runs, **THEN**, with Scene Flow & Loading's overnight transition at its defaults (`cover_fade_s` 0.4; its fade-only stub from MVP, ADR-0007), the time from the start of the fade out to the end of the fade up is no more than 3.3 s (0.4 + 1.5 + 1.0 for the save + 0.4), and the player can move on the frame the fade up ends (the 4.25 s stand-in fade case retired 2026-12-15). The fakes also include a wake-up save that takes 1.0 s. *The fakes stand in for Inventory & Storage, Economy and Deliveries & Drop Box until they exist.*

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | ~~**Beds in a shared shack.**~~ **Resolved** (2026-11-22, design review): Player Controller gives every shack four player slots, each with a `lie_point` and a `bedside_point` (its rule 22 and Edge Cases), and the bed's place point is one per slot: slot 1 wakes at the bed, every other slot at its own `bedside_point`, so co-op players never wake on one spot (its rule 17). | Player Controller | Resolved |
| 2 | ~~**The blackout's wake**~~ **Closed 2026-11-22 (Hunger, Munchies & Drunk rule 13)**: confirmed. It wakes the player in bed at the same time of day, runs none of the overnight steps, and loses carried fish and the Cooler's contents (rule 9). | Hunger, Munchies & Drunk | Done |
| 3 | ~~**Sleep on demand.**~~ **Closed 2026-11-22**: sleep is never a free refill. The night costs Hunger 20 (never below 12) or adds 12 Munchies, at any hour, and restores nothing (Hunger, Munchies & Drunk rule 14 and Formula 4); Chill resets to Sober, which is not a refill (Chill Meter & Smoking rule 13). | Hunger, Munchies & Drunk; Chill Meter & Smoking | Done |
| 4 | ~~**Does a better Cooler or stringer keep fish fresh?**~~ **Closed** by Inventory & Storage rule 11 (owner decision 2026-11-22): only The Drop Box keeps a fish fresh. Recorded here 2026-11-30. | Owner, with Gear & Item Database and Inventory & Storage | Done |
| 5 | **The host leaves.** What happens to the clock and the overnight for the guests? | Multiplayer | When Multiplayer is designed |
| 6 | **Day length and "rarely a surprise".** 1080 s (18 min) is a starting value inside the brief's 15–20. Playtest question: how often does a day end by drift-off with fish still outside the box that the player did not choose to leave there? | Owner | After the first Godot playtest |
| 7 | **Where the time shows.** The phone LCD shows time and day, the HUD shows none. Confirm in the two GDDs. **Answered 2026-11-23** (HUD & Catch Banner rule 13): the HUD shows no clock; the sky is the clock and the phone shows the time. | Flip Phone & FishMail; HUD & Catch Banner | When those GDDs are written |
| 8 | **Co-op clock and contexts** (rule 2). In co-op, whose Cutscene / Loading context stops the host's clock? One player's kayak push-off must not stop the day for everyone. Proposed: only a context every connected player is in, such as the overnight. Scene Flow & Loading makes every transition per player (its rule 16) and carries this question as its Open Question 4. | Multiplayer with Scene Flow & Loading | When Multiplayer is designed |
| 9 | **Warning lead vs the trip home** (rule 4). `warn1_lead_s` (180 s) should cover the worst-case return to The Drop Box from any pond; ponds 2–4 are separate levels reached from the Map. Scene Flow & Loading sketches the Travel kind and carries this as its Open Question 6. | Pond & Area Travel with Scene Flow & Loading and level design | When Pond & Area Travel is designed |
| 10 | **`phase_changed` at the new day and on load** (rules 3 and 8). Does it fire at the new-day step (Night to Dawn) and when a save loads mid-phase? Retro Rendering and Audio need the answer; AC-4 covers only in-day boundaries. **Audio's half answered 2026-11-24:** Audio reads the current phase when a scene is shown and starts that bed directly (Audio rule 11), so it does not need `phase_changed` on a load or at the new day; Retro Rendering's half is open. | Owner, with Retro Rendering and Audio | Before the clock is implemented |
| 11 | **Missed warnings in bed** (rules 4 and 7). A co-op player who gets up during Night has seen neither warning. Show the latest missed one once on getting up? **Answered 2026-11-23** (HUD & Catch Banner rule 13, owner decision): yes, the latest missed warning is shown once when the player gets up during Night. | Owner, with HUD & Catch Banner | Closed |
| 12 | **Midnight Grace** (rule 6, Formula 3). Nothing tells the player the day will end when the catch does. ~~Does a bite that starts after 24:00 (another co-op player's line) extend the wait?~~ **Second half closed 2026-11-23** (Bite Timing rule 14): no wait reaches FISH ON while the clock is held at 24:00, so it cannot. The first half (telling the player) stays open. **First half answered 2026-11-23** (HUD & Catch Banner rule 15, owner decision): at 24:00 with a catch in progress the HUD shows "Midnight. Land it and you're out.", and a fish landed in the grace gets its banner after the wake with "Didn't keep till morning." | Owner, with HUD & Catch Banner | Closed |
| 13 | **An aborted overnight** (rule 8; Scene Flow & Loading rule 14). Scene Flow's watchdog can abort a stuck overnight after `hold_cap_s` (a defect path). It rolls nothing back, and this system is told. Are the remaining steps re-run, and how, given the handover must never be half-applied? With the clock still at 24:00, does the next frame start a second overnight? (Closed part: a quit queued during an overnight that ends Aborted exits without saving, owner decision 2026-11-24; Save/Load rule 6.) Added 2026-11-24 by the consistency check, not re-reviewed | Owner, with Scene Flow & Loading and Save/Load | Before the first Day, Night & Sleep story that uses Scene Flow |
