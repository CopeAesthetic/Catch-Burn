# Hunger, Munchies & Drunk

> **Status**: Approved (re-review 2026-12-01, lean, 0 blockers, 3 recommended not applied; covers the W-1 catch-up in rule 14 and AC-32). Before that Approved (re-review 2026-11-22, lean, 0 blockers). First `/design-review` the same day (lean): NEEDS REVISION, 2 blocking and 5 recommended; the 2 blocking and 4 of the recommended items were applied. The re-review added 2 text fixes (the overnight entering Maxed, and a stale "mid-blackout" edge case). The nine owed edits to Approved GDDs were made the same day (Dependencies), applied after their approvals and not re-reviewed.
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: Owner + Claude Code (lean mode, standard tier; Player Fantasy and Tuning Knobs added by owner choice)
> **Last Updated**: 2026-12-01 (W-1: an absent guest's record takes one night on restore, rule 14, AC-32; after approval, not re-reviewed). Before that 2026-11-22
> **Last Verified**: 2026-12-01
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 1 (The High Is the Progression, as its damper); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Hunger, Munchies & Drunk is the game's second meter and the brake on smoking. One bar drains as Hunger, flips to Munchies and fills, every hit speeds it up, and at Munchies 100 the player cannot start a new cast or a new hit until they eat; a separate Drunk counter, filled by fridge beer, ends in a comic blackout that costs the day's carried fish and the Cooler. It exists because the progression is getting high, and without this system smoking would be a button to spam. It owns the three meters, what a hit and a meal do to them, the overnight charge, the free morning top-up and the blackout, and it gives Chill Meter & Smoking and Casting & Tangle their can-act gates.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Chill Meter & Smoking; Inventory & Storage; Gear & Item Database; Settings & Input (soft); Day, Night & Sleep (soft); Player Controller (soft)`

## Overview

Hunger, Munchies & Drunk is the game's second meter and the brake on smoking. One bar, 0 to 100, has two phases: it starts the day as **Hunger**, full, and runs down over time; when it reaches 0 it flips to **Munchies** and fills up. Every hit from Chill Meter & Smoking moves it along faster in whichever phase it is in, so the more the player smokes, the sooner the Munchies arrive. At Munchies 100 the player cannot start a new cast or take a new hit until they eat: food from the Cooler on the water, or from the Cooler or the fridge at home, lowers Munchies and, once it is back to 0, refills Hunger, with stronger food doing more. A second meter, **Drunk**, is filled only by beer from the fridge, in steps of 10, and the tenth beer is a blackout: the screen goes black and the player wakes in bed having lost the fish they carried and the Cooler's contents, and nothing else. The player meets this system as a bar in the corner, an eat key on the water, a fridge at home, and one small decision made again and again: one more hit, or a bite first. It exists because without it smoking is a button to spam. Chill Meter & Smoking makes getting high the progression (Pillar 1); this system is what makes it cost something, and Pillar 2 decides the shape of that cost: a stall and a blackout that are soft and a bit funny, never a punishment.

## Player Fantasy

You are a guy on a kayak with a cooler and nowhere to be, and your stomach has opinions. Hunger is the quiet part, a tan bar running down while you fish that you barely notice. Then it flips and the Munchies start to climb, orange and nagging, and every hit you take makes them climb faster. The fantasy is the small, deadpan negotiation of a stoner afternoon: one more hit, or the Cheese Puffs? You pack snacks before a long session the way you would for a road trip, and the crunch is a reward, not a chore.

When you push it, the day stalls politely: the bar goes red and locked, the line already in the water stays yours, and the game says, in effect, "go eat something, bud." Nothing is lost and nothing is scolded (Pillar 2: *every failure is soft and a bit funny; nothing ends the save*). The beer in the fridge is the same joke turned up: ten of them and the screen goes black, and you wake in your own bed with an empty Cooler and no catch. That is the pillar's own design test, a comic setback chosen over losing progress, and it costs the day's carry, never the save.

*Specialist step: `creative-director` not consulted (Lean mode). Review manually before production.*

## Detailed Design

### Core Rules

> **Owner change 2026-12-22 (rebalance for the 12-minute day; not re-reviewed).** `hunger_drain` 0.14 → **0.21** and `munchies_fill` 0.22 → **0.33** (× 1.5), so an idle Hunger bar still lasts 66% of a day (476 s of 720 s) and "eat before you sleep" still holds. The cost of a hit is unchanged, so smoking makes you no hungrier than before; the morning's free food now covers about 73% of a day holding Stoned (528 s; was 56%). Worked examples and Acceptance Criteria below still use the old rates. Pinned by `tests/unit/economy/day_pace_test.gd`.


Every number named here is a starting value from the browser sketch the owner played (`prototypes/catch-n-burn/config.js`) unless a rule says otherwise. All are data, listed in Tuning Knobs. The decisions below were made by the owner on 2026-11-22 and are tagged where they matter.

**The meters**

1. **Everything here is per player** (Pillar 5; Save/Load rule 9). Each player record holds four plain values: `phase` (Hunger or Munchies), `hunger` (0 to 100, new record 100), `munchies` (0 to 100, new record 0) and `drunk` (0 to 100, new record 0). Munchies, Hunger and Drunk each run 0 to 100 points (owner decision 2026-11-16, Gear & Item Database OQ14). No player's meters are read by, or shared with, another's.
2. **One bar, two phases.** Only one of `hunger` and `munchies` is live at a time: in the Hunger phase `munchies` is 0, in the Munchies phase `hunger` is 0. The player sees one bar: tan and draining in Hunger ("full is good"), orange and filling in Munchies, red and locked at 100. The phase is stored because both values can be 0 at the moment of the flip.
3. **When the meters run.** They move only while game time runs for the player: the Gameplay and Phone contexts with `game_time_paused` false, the same rule as Day, Night & Sleep's clock (its rule 2). Dock menus and the phone keep time running; Settings in solo, Cutscene / Loading and the Main Menu stop it. They run in every Player Controller state, In Bed included. The overnight and a blackout's wake do not run them; the overnight has its own rule (14).
4. **Drain and fill.** In the Hunger phase `hunger` falls by `hunger_drain` per second; in the Munchies phase `munchies` rises by `munchies_fill` per second, up to 100 (Formula 2).
5. **The flip to Munchies.** When `hunger` reaches 0, by the drain or by a hit, the phase becomes Munchies, `munchies` is 0 and `munchies_started(player)` is raised. **Any cost left over from a hit that crosses 0 is discarded**, so a flip always begins at an empty Munchies bar (a rule proposed here, not an owner decision: Pillar 2, the flip never lands the player deep in Munchies). The way back is only by eating (rule 10).
6. **Maxed.** `munchies` at 100 is **Maxed**: `munchies_maxed(player)` is raised once on entering it and `munchies_cleared(player)` once on leaving it. Nothing in the world changes (art bible: Munchies changes nothing in the world); the mood is the bar alone.

**What Maxed stops, and what a hit costs**

7. **Two gates, one rule.** `can_smoke(player)` and `can_fish(player)` both return false exactly while the player is Maxed and true otherwise (the brief: "cannot fish or smoke until you eat"). They are pure reads: they change nothing and raise nothing. The refusal feedback belongs to the callers (Chill's `smoke_refused(munchies)`, Casting's `cast_refused`). **Maxed gates only the start of a new hit or a new charge.** It never takes away a line already out, never undoes a hit already taken, and never touches walking, paddling, `interact`, the phone or eating (Casting rule 11; Chill rule 12). Drunk never gates anything.
8. **Every hit costs something.** When Chill Meter & Smoking raises `smoked(player, strain, chill_gain, mg_taken)`, the cost is **proportional to `chill_gain`, capped** (owner decision 2026-11-22; Chill Meter & Smoking OQ4): `0.7 × chill_gain` Hunger in the Hunger phase, `1.0 × chill_gain` Munchies in the Munchies phase, never more than `hit_cost_cap` (50) either way (Formula 1). It is applied the moment `smoked` arrives. `mg_taken` is not used: grams cost the Cooler's weed, and Hunger follows the chill, so heavy gear is faster, never cheaper per point of chill. A hit that arrives while the player is already Maxed (a hold that finished as the bar filled) still happened: the bar stays at 100 and nothing is raised.

**Eating**

9. **The `eat` action** (new; owner decision 2026-11-22; Settings & Input OQ7): `R` on keyboard and mouse, D-pad left on gamepad (the D-pad is then right = `strain_next`, left = `eat`; Chill Meter OQ7). It is live only in the Gameplay context and only in Player Controller's On foot and Kayak states. A press in Boarding, Disembarking, Capsized or In Bed, or in any other context, is dropped, as Settings & Input rule 6 says. It never holds the paddle: eating is instant (owner decision 2026-11-22), so the kayak keeps coasting and a line already out is untouched. After a real `eat` further presses are ignored for `eat_gap_s` (0.5 s), with no signal, so a double press cannot waste two foods.
10. **What one `eat` does.** Hunger asks Inventory & Storage for `first_food(player)`, the first food kind in the Cooler's slot order (the Stash menu sets that order, as in the sketch), and then:
    - no food in the Cooler: `eat_refused(player, no_food)`, nothing happens;
    - the Hunger phase with `hunger` at 100: `eat_refused(player, stuffed)`, nothing is taken. Eating at 99 or less takes the food and wastes the overflow;
    - otherwise it calls `take_food(player, food, cooler)` for one item, applies Formula 3 with that food's `munchies` and `hunger` amounts, and raises `ate(player, food, munchies_before, munchies_after)`.

    In the Hunger phase only the food's `hunger` amount counts, because there is no Munchies to lower. In the Munchies phase the food lowers `munchies`; when that reaches 0 the phase goes back to Hunger and `hunger` is set to the food's `hunger` amount, so a bigger meal clears the Munchies and fills the tank, a small one only buys time. **A food's `hunger` amount is not banked while Munchies is still above 0** (the sketch's rule).
11. **Eating at home.** The same effect (Formula 3) runs from the fridge screen, which Home & Dock Menus draws in the Vertical Slice, as `eat(player, food, source)` with the source the player picks (the Cooler, or the fridge when at home), and takes no `eat_gap_s`, because a menu choice is already deliberate. **At MVP the greybox shack has no fridge object** (Interaction rule 7), so the only way to eat is the `eat` action from the Cooler, and food reaches the Cooler by the Stash menu at the dock, which reads the fridge as data (Inventory & Storage rule 13 and AC-18).

**Beer and the blackout**

12. **Drinking.** Beer is fridge only (Gear), so `drink(player)` exists only through the fridge screen, On foot, in the shack. It calls `take_food(player, beer, fridge)`; if it returns 0, nothing happens. Each beer adds the beer's `drunk` amount (+10, Gear's key) to `drunk` and raises `drank(player, drunk)`. A beer changes neither Hunger nor Munchies. **Nothing is reachable In Bed** (Interaction rule 2: the bed is the only target there), so there is no drinking and no blackout in bed, which answers the index's open question. **A `drink` is accepted only while the Gameplay context is live and no overnight handover has begun.** Day, Night & Sleep rule 8 enters the Cutscene / Loading context at the start of the handover's fade-out, and `day_started` follows only after the fade-out and steps 1 to 3 (midnight's grace of up to 20 s only waits for a catch). From the frame the handover begins, a `drink` is dropped: no beer is taken from the fridge, `drunk` does not move and no blackout can start. The reverse also holds: **a blackout's wake and the handover never run at once.** The wake holds the Cutscene / Loading context, so a handover that falls due during it (the last co-op player getting into bed) starts when the wake ends (owed to Day, Night & Sleep, item 6). **At MVP no beer can be drunk**, because the fridge is not built; the logic ships and is tested with a fake fridge (Acceptance Criteria), and the HUD's Drunk pips arrive with the fridge.
13. **The blackout.** When `drunk` reaches 100, which is the tenth beer from 0 (owner decision, the brief: "10 beers = blackout"):
    1. `blacked_out(player)` is raised for the HUD and Audio;
    2. Hunger calls Inventory's `blackout_clear(player)`: the stringer and the Cooler are emptied, and nothing else (gear, the Tackle Box, the dresser, the fridge, cash, The Drop Box, the Fishing Log and every saved milestone are untouched; Inventory rule 12);
    3. `drunk` goes to 0, and `hunger`, `munchies` and `phase` are **unchanged**;
    4. Hunger calls Day, Night & Sleep's wake-in-bed routine for the blackout (its rule 9): fade, place the player in the shack bed with the kayak at its dock, restore Gameplay input. **The blackout does not run the overnight handover and does not change the clock:** no new day, no spoilage, no payout, no save, `time_of_day` unchanged. This confirms Day, Night & Sleep's provisional answer (its Open Question 2). Chill Meter & Smoking resets through the same routine (its rule 13).
    The player is On foot at the fridge when this happens (rule 12), so no line is out (Casting rule 12 cancels a line the moment the player leaves the kayak). In co-op only the player who blacked out is placed, at their own slot's wake point; everyone else carries on.

**The day**

14. **Overnight** (owner decision 2026-11-22). When Day, Night & Sleep raises `day_started`, the step after the new day and before the wake-up save, each player's meters are charged for the night once (Formula 4): in the Hunger phase `hunger` falls by `overnight_hunger_cost` (20) but never below `overnight_hunger_floor` (12) and never rises, so sleep never starts the Munchies; in the Munchies phase `munchies` rises by `overnight_munchies_cost` (12), capped at 100. **Sleep is never a refill** (Day, Night & Sleep Open Question 3): early or at midnight it costs the same, nothing is restored, and a Maxed player wakes Maxed. `drunk` goes to 0 (sleeping it off). A load does not raise `day_started`, so a load charges nothing, and a blackout's wake does not either. The charge and rule 15's top-up run for **players in the session only**: an absent guest's record is frozen, and when it is restored after a day has passed it takes exactly one night (this charge, the `drunk` reset and the top-up), however many days passed (Save/Load rule 14; owner decision 2026-12-01, cross-GDD review W-1).
15. **The morning top-up** (owner decision 2026-11-22). At the same `day_started`, after rule 14, Hunger calls Inventory's `top_up_home(player, food, fridge_topup_each)` for **every Common-rarity food** (Sunflower Seeds, Cheese Puffs and Gummy Worms in the shipped data), so the fridge holds at least 2 of each. It never removes anything, and anything bought or delivered is kept. This is the MVP's only food source (Jane's shop and the food in Deliveries arrive later) and it is what keeps the loop soft: a player who has run out of food can always go to bed and wake to a stocked fridge. The same top-up runs when a player record is created (New Sesh, a guest's first join). **At MVP this ration is the ceiling on smoking time** (owner decision 2026-11-22, design review): 6 foods a day carry the starter kit about 56% of a day holding Stoned (the Worked day), and Jane's shop and Deliveries lift it later. If a playtest shows the ceiling holds Pillar 1 back, `fridge_topup_each` 3 is the first lever (about 68% of a day; Open Questions 11).
16. **A new record** starts at `phase` Hunger, `hunger` 100, `munchies` 0, `drunk` 0, with the rule 15 top-up and **2 Gas-Station Cheese Puffs in the Cooler** (owner decision 2026-11-22, design review; the sketch's one, plus one; closes Open Question 1). The Cooler's snack is a change to the brief's starting kit and to Inventory & Storage's new-record contents (owed, Dependencies item 2). A guest's new record gets the same two.

**Saving and data**

17. **Saved with each player** (Save/Load rule 9, a provisional per-player section): `phase`, `hunger`, `munchies` and `drunk`, plain values. Save/Load writes on Turn & Burn as well as at the wake-up, so the meters must be saved or quitting would refill Hunger. A load restores them exactly, raises no events (the HUD reads the state), and clamps any value outside 0 to 100; a phase that disagrees with its values is rebuilt from the phase (the other value set to 0), never refused. The wake-up save is written after rules 14 and 15 have run.
18. **Everything tunable is data.** Rates, costs, the cap, the gap and the overnight values live in the hunger config resource. Each food's `munchies` and `hunger` amounts and the beer's `drunk` amount are Gear & Item Database data; this document sets the ladder they follow (Formula 3's table), and a food record outside 1 to 100 on either amount refuses to load, a **negative** `munchies` included: the sign is not Gear's old "negative lowers it" (Formula 3).

### States and Transitions

| State | Meaning | `can_smoke`, `can_fish` | Bar |
|---|---|---|---|
| **Hunger** | `hunger` above 0, `munchies` 0 | true | Tan, draining; full is good |
| **Munchies** | `hunger` 0, `munchies` from 0 to just below 100 | true | Orange, filling |
| **Maxed** | `munchies` 100 | **false** | Red, locked, hatched |

| From | To | Trigger |
|---|---|---|
| Hunger | Munchies | `hunger` reaches 0 by the drain (rule 4) or a hit (rule 5); `munchies_started` |
| Munchies | Maxed | `munchies` reaches 100 by the fill or a hit; `munchies_maxed`. The overnight (rule 14) can also do it (95 + 12): it raises **no event**, like a load, and the HUD reads the state, so the player wakes to a red bar |
| Maxed | Munchies | Eating lowers `munchies` below 100 without clearing it; `munchies_cleared` |
| Munchies or Maxed | Hunger | Eating lowers `munchies` to 0 or below (rule 10); `hunger` becomes the food's amount; `munchies_cleared` if it was Maxed |
| Any | the same | The overnight (rule 14): only the numbers move, and sleep never changes the phase from Hunger to Munchies. The one state change it can make is Munchies to Maxed (above) |
| Any | the same | A blackout (rule 13): `drunk` clears, the three other values stay |

**Drunk** is a separate counter beside this bar, not a state of it: 0 to 90 does nothing, and reaching 100 starts the blackout, which sets it back to 0.

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Chill Meter & Smoking (Approved) | `smoked(player, strain, chill_gain, mg_taken)` after every hit | `can_smoke(player)` | Chill decides whether a hit happens and how big; this system decides whether it may and what it costs. Neither reads the other's meters |
| Casting & Tangle (Approved) | Nothing | `can_fish(player)` | Casting owns `cast_refused` and the refusal feedback |
| Inventory & Storage (Approved) | Food removed by `take_food(player, food, source)`; the first food in the Cooler (`first_food(player)`, **new**) | `take_food`, `blackout_clear(player)`, `top_up_home(player, food, floor)` (**new**) | Inventory owns what is held and what fits; this system decides whether eating happens and calls the blackout |
| Gear & Item Database (Approved) | Each food's `munchies` and `hunger` amounts and the beer's `drunk` amount (data) | — | Gear owns the food list and its numbers; this system owns what they do at 0 and at full |
| Settings & Input (Approved) | The `eat` action; the input context; `game_time_paused` | — | Settings owns the action's row and rebinding (owed: a new row) |
| Day, Night & Sleep (Approved) | `day_started`; whether game time is running | The blackout's call to the wake-in-bed routine (its rule 9) | Day, Night & Sleep owns the clock and the routine; this system owns when a blackout happens |
| Player Controller (Approved) | The state (On foot, Kayak and the others), to gate `eat` | Nothing: the blackout's `place` is Day, Night & Sleep's call | Player Controller owns where the player stands |
| Home & Dock Menus *(not designed)* | `eat(player, food, source)`, `drink(player)` from the fridge screen | The Cooler's and the fridge's food for the screen, via Inventory | The menus own the screen; this system owns the effect |
| HUD & Catch Banner (Designed 2026-11-23) | — | The bar's `phase`, `hunger`, `munchies`, `maxed` and `drunk`; `munchies_started`, `munchies_maxed`, `munchies_cleared`, `ate`, `eat_refused`, `drank`, `blacked_out` | The HUD draws; this system publishes |
| Save/Load *(Approved)* | A restored player section on load | `phase`, `hunger`, `munchies`, `drunk` at every save (rule 17) | Save/Load owns the slot; this system owns its section |
| Audio (Designed 2026-11-24) | — | The signals above | Audio owns the mix |
| Interaction (E) (Approved) | — | The fridge's `query` and `use` (Vertical Slice), through Home & Dock Menus | Interaction owns the prompt |
| Multiplayer *(Alpha, not designed)* | — | Each player's meters, as that player's record | Multiplayer owns the transport; it must not share one player's meters with another |

Not a dependency: Bite Timing, Reel-in Needle and Shade Sweet Spots read nothing from this system. Strains & Unlock Chain, Fish Database and the Fishing Log never see it; Economy sets food prices but not what food does.

## Formulas

All `data file` values live in the hunger config resource, and each food's and beer's amounts in Gear & Item Database's data. Every value is a starting value, untuned: the rates, the food sizes and the overnight numbers are the browser sketch's (the owner played it and said it "felt great"), and the cost-per-chill terms, the cap and the gap are new, chosen to reproduce the sketch's numbers at the starter kit. The concept lists "the Chill and Munchies balance is tuned on guessed numbers" as a design risk, so the Worked day below shows what these numbers mean before the first Godot playtest. A value outside its range refuses to load, naming the key.

### Formula 1: Cost of a hit

The hit_cost formula is defined as:

`hit_cost = min(hit_cost_cap, k × chill_gain)`, with `k = hit_hunger_per_chill` in the Hunger phase and `k = hit_munchies_per_chill` in the Munchies phase

In the Hunger phase `hunger = hunger − hit_cost`, and if that is 0 or less the phase flips with the remainder discarded (rule 5). In the Munchies phase `munchies = min(100, munchies + hit_cost)`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `chill_gain` | float | 0.5 to 480 (shipped data 13 to 210) | calculated (Chill Meter & Smoking Formula 1, raised unclamped in `smoked`) | Chill the hit gave, or would have given at a full meter |
| `hit_hunger_per_chill` | float | 0.1 to 2.0 (start 0.7) | data file | Hunger lost per point of chill, in the Hunger phase. 0.7 × 13 = 9.1, the sketch's flat 9 |
| `hit_munchies_per_chill` | float | 0.1 to 3.0 (start 1.0) | data file | Munchies gained per point of chill, in the Munchies phase. 1.0 × 13 = 13, the sketch's flat 13 |
| `hit_cost_cap` | float | 10 to 100 (start 50) | data file | The most one hit can cost in either phase |

**Load check:** `hit_munchies_per_chill` is at least `hit_hunger_per_chill`, so the Munchies phase is never the cheaper one.

**Output Range:** from 0.35 (Hunger) or 0.5 (Munchies) at Chill's legal floor of 0.5 up to `hit_cost_cap`. Below the cap the cost per point of chill is the same for every item, so gear makes the player faster, never cheaper. The cap binds above a chill gain of 71.4 in the Hunger phase and 50 in the Munchies phase. **At the extremes:** a cap of 100 lets one heavy hit fill an empty Munchies bar, which is not soft (Pillar 2), and below 10 every strong hit costs the same flat amount, the flat-cost weakness this formula replaces; either term at 0 makes hits free (hence the 0.1 minimum), and `chill_gain` cannot be 0 because gear factors are at least 0.25 (Chill Meter Formula 1).
**Example:** the starter kit, Reggie flower, One Hitter, `chill_gain` 13. Hunger phase, `hunger` 100: cost 9.1, `hunger` 90.9. Munchies phase, `munchies` 40: cost 13, `munchies` 53. A Dab Rig with the Gas Mask on a tier 4 strain, `chill_gain` 210: the cost is min(50, 147) = 50 in the Hunger phase and min(50, 210) = 50 in the Munchies phase, so `hunger` 100 falls to 50, and `munchies` 60 rises to 100 and is Maxed (Gear's "drains Hunger faster", capped so that one hit never empties a clean bar).

| `chill_gain` | 0.5 | 13 | 19 | 26 | 35 | 52.5 | 105 | 210 | 480 |
|---|---|---|---|---|---|---|---|---|---|
| Hunger cost | 0.35 | 9.1 | 13.3 | 18.2 | 24.5 | 36.8 | 50 | 50 | 50 |
| Munchies cost | 0.5 | 13 | 19 | 26 | 35 | 50 | 50 | 50 | 50 |

### Formula 2: Drain and fill

The bar_step formula is defined as:

`hunger = max(0, hunger − hunger_drain × dt)` in the Hunger phase, and `munchies = min(100, munchies + munchies_fill × dt)` in the Munchies phase

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `hunger_drain` | float, points per second | 0.02 to 1.0 (start 0.21) | data file | Hunger lost per second of running game time |
| `munchies_fill` | float, points per second | 0.02 to 1.0 (start 0.33) | data file | Munchies gained per second of running game time |
| `dt` | float, seconds | ≥ 0 | calculated | Running game time since the last step (rule 3). 0 while paused, in a cutscene or loading |
| `day_length_s` | float, seconds | 720 to 1440 (start 1080) | Day, Night & Sleep (registry), not owned here | The day the rates are judged against |

**Output Range:** `hunger` 0 to 100 and `munchies` 0 to 100. With the defaults a full Hunger bar lasts 100 ÷ 0.14 = **714 s**, 66% of the 1,080 s day, and an empty Munchies bar takes 100 ÷ 0.22 = **455 s** to fill. **At the extremes:** a rate of 0 means that phase never moves by itself, and below 0.02 a phase would last more than a day (5,000 s), so the bar would never turn over without hits, which is why the minimum is 0.02; at 1.0 a bar turns over in 100 s and the player lives at the fridge. Changing `day_length_s` changes how much of a day each phase takes, so Day, Night & Sleep, Economy and this system re-check each other when it moves (Day, Night & Sleep, Feedback loops).
**Example:** a new record that smokes nothing: `hunger` reaches 0 after 714 s, the Munchies run for the 366 s left of the day and reach 80.5 at midnight, the night adds 12 (Formula 4) to make 92.5, and the player is Maxed **34 s into the next morning** unless they ate before bed. That is a designed rhythm: eat before you sleep, or first thing.

### Formula 3: Eating

The eat formula is defined as:

Hunger phase: `hunger = min(100, hunger + food.hunger)`.
Munchies phase (Maxed included): `m = munchies − food.munchies`; if `m ≤ 0` the phase becomes Hunger, `munchies = 0` and `hunger = min(100, food.hunger)`; otherwise `munchies = m` and `hunger` stays 0.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `food.munchies` | int | 1 to 100 | Gear & Item Database data | Munchies the food removes. **Stored as a positive amount** that the formula subtracts (the content file's "Munchies ↓" column reads the same way). Gear's stat table says "negative lowers it" (gear-item-database.md:86), which is owed a change (Dependencies, item 3). Counts only in the Munchies phase |
| `food.hunger` | int | 1 to 100 | Gear & Item Database data | Hunger the food gives. Counts in the Hunger phase, and as the new `hunger` when a meal clears the Munchies |
| `hunger`, `munchies`, phase | float, float, enum | 0 to 100 | calculated | The player's bar |

**The ladder** the food data follows (owner decision 2026-11-22; closes Gear & Item Database OQ6): tiny 10, small 25, medium 45, large 70, huge 90, full 100. One ladder serves both columns, as the sketch did. The shipped foods, from the content file:

| Food | Rarity | Munchies ↓ | Hunger ↑ |
|---|---|---|---|
| Sunflower Seeds | Common | small 25 | tiny 10 |
| Gas-Station Cheese Puffs | Common | small 25 | small 25 |
| Gummy Worms | Common | medium 45 | small 25 |
| Instant Ramen | Uncommon | medium 45 | medium 45 |
| Frozen Burrito | Uncommon | medium 45 | large 70 |
| Honey Bun | Uncommon | large 70 | small 25 |
| Pizza Rolls | Rare | large 70 | medium 45 |
| Cold Pizza | Rare | large 70 | large 70 |
| Bodega Chopped Cheese | Epic | huge 90 | large 70 |
| Lobster Roll and the regional legendary snacks | Legendary | full 100 | full 100 |

**Output Range:** every result stays between 0 and 100. A "full" food clears any Munchies and fills Hunger. **At the extremes:** both amounts have a minimum of 1 because of two failures at 0: a food with `munchies` 0 does nothing in the Munchies phase, and a food with `hunger` 0 would clear the Munchies, set `hunger` to 0, and flip straight back to Munchies on the next frame. A food that overflows (a Large at Hunger 90) wastes the excess; that is allowed, and only 100 is refused (rule 10).
**Example:** Hunger phase, `hunger` 40, Cheese Puffs: `hunger` 65. Munchies phase, `munchies` 80, Gummy Worms: `munchies` 35, still Munchies. Munchies phase, `munchies` 30, Frozen Burrito: 30 − 45 is below 0, so the phase is Hunger and `hunger` is 70. Maxed, Lobster Roll: Hunger phase, `hunger` 100.

### Formula 4: The overnight

The overnight formula is defined as:

Hunger phase: `hunger = min(hunger, max(overnight_hunger_floor, hunger − overnight_hunger_cost))`.
Munchies phase: `munchies = min(100, munchies + overnight_munchies_cost)`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `overnight_hunger_cost` | float | 0 to 60 (start 20) | data file | Hunger the night takes (the sketch's) |
| `overnight_hunger_floor` | float | 1 to 50 (start 12) | data file | The lowest the night alone can leave `hunger`, so sleep never starts the Munchies (the sketch's) |
| `overnight_munchies_cost` | float | 0 to 40 (start 12) | data file | Munchies the night adds (the sketch's) |

**Output Range:** the phase never changes and `hunger` never rises. **At the extremes:** the floor has a minimum of 1 because a floor of 0 would let a night end the Hunger phase; both costs at 0 make sleep free, which turns skipping the day into a way to dodge the idle drain (rule 14).
**Example:** `hunger` 55 becomes 35; 25 becomes 12 (the floor); 8 stays 8 (the night never raises it). `munchies` 85 becomes 97; 95 becomes 100. Sleeping at 06:00 and at midnight cost the same, and sleeping again and again takes 5 nights to bring a full Hunger bar down to its floor and 9 to fill an empty Munchies bar, with nothing restored in between.

### Formula 5: Drunk and the blackout

The drunk formula is defined as:

`drunk = drunk + beer.drunk`; if `drunk ≥ blackout_at`, the blackout runs (rule 13) and `drunk = 0`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `beer.drunk` | int | 1 to 100 (start 10) | Gear & Item Database data (`drunk` key) | Drunk one beer adds |
| `blackout_at` | int | 100 | constant (the brief: 10 beers) | The Drunk level that is a blackout |

**Output Range:** `drunk` 0 to 99 between beers; it is never left at 100 or more. Beers to a blackout from 0 is `ceil(100 ÷ beer.drunk)`: 10 at the start value. **At the extremes:** `beer.drunk` of 0 would make the blackout impossible (the 1 minimum), and 100 would make every beer a blackout.
**Example:** from 0, nine beers leave `drunk` 90; the tenth makes 100, the blackout runs and `drunk` is 0. With `beer.drunk` 33, the fourth beer is the blackout (132).

### The Worked day

This is a balance check, not a formula: the starter kit (Reggie flower, One Hitter, `chill_gain` 13) holding the Chill meter around Stoned, which is one hit about every 26 s (Chill Meter Formula 3), from a fresh bar.

| Step | Result |
|---|---|
| Rate in the Hunger phase | 0.14 idle + 9.1 ÷ 26 per hit = **0.49 points/s**; a full bar lasts **204 s** (about 8 hits) |
| Rate in the Munchies phase | 0.22 idle + 13 ÷ 26 = **0.72 points/s**; an empty bar maxes in **139 s** (about 5 hits) |
| Fresh bar to Maxed | **343 s**, about 13 hits |
| One Medium food (45) | buys about 62 s more; a Small about 35 s; a Large about 97 s |
| The morning top-up (2 each of Seeds, Puffs, Worms: 190 Munchies) | about 264 s, so free food carries the player about **607 s, 56% of the 1,080 s day**, holding Stoned |
| Holding Stoned the whole day | about 41 hits and 4.1 g, which needs about **12 Medium foods** after the first bar |

So Hunger roughly halves the starter kit's smoking, and Chill Meter's "a starting stack lasts nearly two days before Hunger limits anything" is the weed side only; the food side limits sooner. Heavier gear reaches Stoned in fewer hits, but costs the same Hunger per point of chill until the cap binds. The table starts from a full bar and ignores the 2 Cheese Puffs in a new Cooler (rule 16, 50 Munchies, about 70 s); from day 2 a player who ate to full before bed starts at 80, not 100, which takes about 41 s off the fresh-bar totals. At MVP this ration is the ceiling on smoking time (rule 15). These are estimates from the sketch's numbers and are the first thing the Godot playtest tunes.

### Feedback loops, dominant choices and checks

- **Smoke, Munchies, stall, eat, smoke again** is a negative loop, and it is the point: each hit moves the player toward the stall, and food is the only way out. It is damped from outside by the free top-up's ceiling (6 foods a day, topped up to a floor, never accumulating).
- **Staying in the Hunger phase is cheaper.** A hit costs 0.7 per chill instead of 1.0, the idle rate is 0.14 instead of 0.22, and a Cheese Puffs buys about 51 s in the Hunger phase against 35 s in the Munchies. Eating before the Munchies is therefore the efficient play. That is intended (the concept: "weigh one more hit against the Munchies, and pack snacks"), bounded because a food's Hunger amount cannot exceed 100.
- **Heavy gear is not a loophole.** Below the cap the cost per chill point is the same for every item; above it the cap makes every heavy hit cost 50, so a Dab Rig with the Gas Mask maxes a Munchies bar in two hits. That is Gear's "drains Hunger faster" at its extreme (Gear rule: Dab Rig plus Gas Mask for instant YAK LOCK). Above the cap a heavy hit is cheaper per point of chill, but the Chill meter holds only 100: a 210-chill hit buys at most 100 usable chill for 50 Hunger, about 0.5 per usable point against the starter kit's 0.7, so the saving is about 30%, not threefold. Open Question 6 owns whether that is wanted.
- **Sleep is not a free refill** (Formula 4): nothing is restored and the night costs the same at any hour.
- **Two pairs of foods are strictly better than their neighbour at the same rarity:** Frozen Burrito (45 / 70) over Instant Ramen (45 / 45), both Uncommon; and Cold Pizza (70 / 70) over Pizza Rolls (70 / 45), both Rare. No decision is left in either pair unless Economy prices them apart. Flagged for the Economy and Shop docs (Open Questions 3). Elsewhere the foods trade Munchies relief against Hunger: Honey Bun (70 / 25) is the Munchies food and Frozen Burrito (45 / 70) the Hunger food.
- **Registry:** `chill_gain` (range 0.5 to 480), `day_length_s` (1080, range 720 to 1440) and `food_cap` (5) are read as registered. `food_cap` stays 5: a full stack of Cheese Puffs is 125 Munchies of relief, over a full bar, and 15 foods fit a Lunchbox with one slot of weed (Inventory & Storage Formula 3; it is no longer provisional).

## Edge Cases

*Specialist step: `systems-designer` not consulted for this section (Lean mode). The cases below were walked from Sections C and D by hand; Review manually before production.*

**Time and the bar**

- **If game time is not running** (Settings in solo, Cutscene / Loading, the Main Menu): the bar does not move (rule 3). The phone and the dock menus keep it running, as they keep the clock running.
- **If one step is long** (an alt-tab, a slow frame): the bar moves by the whole step and is clamped. A step that carries `hunger` past 0 flips the phase once and **discards the rest of that step's time**, as a hit discards its remainder (rule 5); the Munchies never start part-filled.
- **If a drain step, a `smoked` and an `eat` fall in the same frame**: the drain or fill runs first, then the other two in the order they arrived.
- **If `smoked` carries a `chill_gain` that is 0, negative or not a number**: the call is refused with an error naming the value. It is never costed as 0, which would hide a Chill Meter bug as free hits.
- **If the Hunger phase is at 0 and the phase has not flipped yet** (the frame boundary): the flip happens in that same step, never one frame later, so no frame has a Hunger phase at 0 (rule 5).

**Maxed**

- **If Munchies reaches 100 while a charge, a thrown line, a tangle, a hook-set, the needle, a YAK LOCKED window or a hit hold is under way**: nothing changes. Maxed only blocks the next charge and the next hit (rule 7).
- **If a hit's hold finishes after the bar filled**: the hit counts (Chill rule 12), `munchies` stays 100 and `munchies_maxed` is not raised a second time (rule 8).
- **If the player is Maxed and eats a food that lowers Munchies but not to 0**: Maxed ends (`munchies_cleared`), and the next cast or hit is allowed at once.
- **If the player is Maxed with food in the fridge and an empty Cooler**: `eat` is refused with `no_food`. They paddle to the berth, get out, and use the dock's Cooler (Stash) to move food from the fridge, then eat (at MVP; rule 11). Maxed stops no movement.
- **If the player is Maxed and has no food anywhere**: nothing is lost. The bed works at any hour, the morning top-up refills the fridge (rule 15), and the night adds 12 Munchies, so they wake Maxed and eat at once. It costs them the rest of the day and never the save (Pillar 2).
- **If Maxed is held through midnight**: the overnight (Formula 4) leaves it at 100, and the player wakes Maxed beside a stocked fridge.
- **If a player is Maxed in co-op**: only they are stopped. Everyone else carries on, and the shared line, kayak and clock are untouched (Pillar 5).

**Eating**

- **If `eat` is pressed with no food in the Cooler**: `eat_refused(no_food)`, nothing taken, no cooldown started.
- **If `eat` is pressed at `hunger` 100**: `eat_refused(stuffed)`, nothing taken. At 99 or less the food is taken and the overflow is wasted. The first food in the Cooler's slot order is eaten, even a Lobster Roll at Hunger 90; the Stash menu is where the player decides the order.
- **If `take_food` returns 0 after `first_food` named a food** (the stack changed in between): treated as `no_food`, and no amount is applied.
- **If `eat` is held down**: it is a press, so one food is eaten, not one per frame (Settings & Input).
- **If `eat` is pressed twice within `eat_gap_s`**: the second press is ignored, with no signal and no sound.
- **If `eat` is pressed while the line is out, mid-needle or YAK LOCKED**: it works. Eating is instant, takes no hold and is a different button from `fish`.
- **If `eat` is pressed in the phone, a menu, a cutscene, Boarding, Disembarking, Capsized or In Bed**: dropped (rule 9).
- **If a food record carries an amount outside 1 to 100**: the data refuses to load, naming the food and the amount (Formula 3).
- **If the Cooler is full and the fridge screen cannot move food** (Vertical Slice): not this system's call; Inventory refuses the move.

**Beer and the blackout**

- **If a beer would take `drunk` past 100** (a `beer.drunk` of 33 at 99): the blackout runs and `drunk` is 0, not 32. The overshoot is never carried.
- **If the fridge holds no beer, or `take_food` returns 0**: nothing happens, no beer is counted.
- **If the player is In Bed**: no drinking and no blackout. The fridge cannot be a target there (rule 12).
- **If midnight arrives in the same frame as the tenth beer, or the tenth beer is pressed any time after the handover has begun and before `day_started`**: the handover wins. It begins at the first frame its trigger is true (24:00 with no catch in progress, the end of the midnight grace, or the last player in bed) and Day, Night & Sleep enters the Cutscene / Loading context before input is read, so the `drink` is dropped (rule 12): no beer is taken and no blackout runs. `day_started` then sets `drunk` to 0 as usual. A blackout therefore never starts a second wake on top of the overnight's.
- **If a handover falls due while a blackout's wake is running** (co-op: the last other player gets into bed): the handover waits for the wake to end, then starts (rule 12).
- **If the stringer and the Cooler are already empty at the blackout**: the blackout still runs and loses nothing. A player cannot gain anything from it (Inventory & Storage Edge Cases: "a blackout to clear the stringer only loses things").
- **If the blackout is used as a way to get home**: it needs ten beers from the fridge and loses everything carried, so it is no shortcut. Not stopped; it is a comic exit, not a degenerate one.
- **If the player was high or YAK LOCKED at the blackout**: Chill Meter & Smoking resets through the wake routine (its rule 13); this system does nothing more.
- **If two players blackout in the same frame in co-op**: each is placed at their own slot's wake point. No state is shared (rule 1).
- **If the player blacks out and the day was near midnight**: the clock is unchanged (rule 13). They wake at 23:58 and the drift-off still comes two minutes later.

**The overnight and the top-up**

- **If `hunger` is already below `overnight_hunger_floor`** (8 against 12): the night leaves it at 8 (Formula 4: never raises).
- **If the player sleeps in the Hunger phase with `hunger` 12 or less**: it stays in the Hunger phase. Sleep never starts the Munchies.
- **If a Common food is already in the fridge in quantity** (a delivery of 10): the top-up adds nothing and takes nothing (rule 15).
- **If the data holds no Common-rarity food**: the load is refused, naming the rule, because the loop's safety floor would be gone (rule 15).
- **If a new Common food is added to Gear's data**: it joins the top-up at once. This is a content decision, and is flagged in Open Questions.
- **If a player sleeps again and again to collect top-ups**: each sleep is a full day, costing 20 Hunger or 12 Munchies, and nothing can be sold from it. Not a problem; not blocked.
- **If `day_started` arrives while the player is Maxed**: the overnight runs as normal (rule 14) and the player wakes Maxed. `day_started` never arrives during a blackout's wake, because the two never overlap (rule 12); a blackout's wake does not raise `day_started`.
- **If the overnight takes Munchies to 100** (95 + 12): the player enters Maxed with no `munchies_maxed` raised, as after a load; the HUD reads the state (the transitions table).

**Saving and loading**

- **If a saved value is outside 0 to 100**: it is clamped. **If the phase disagrees with the values** (Hunger phase with `munchies` above 0): the phase wins and the other value is set to 0. **If a field is missing**: that field takes a new record's value. A damaged section never refuses the load (rule 17).
- **If the save has no section from this system** (a save from before it existed): the player gets a new record's values (the starting Cooler snack included, rule 16), and the top-up waits for the next `day_started`.
- **If a player quits mid-day with Munchies Maxed**: the Turn & Burn save holds Maxed, and the reload is Maxed. Quitting never refills the bar (rule 17).
- **If a load happens**: no `day_started`, so no overnight charge and no top-up. No event is raised; the HUD reads the loaded state.
- **If a guest joins a co-op game on day 4**: they get a new record, Hunger 100 and the top-up, whatever day it is (rule 16).

**With Chill Meter & Smoking**

- **If Munchies fills while the Chill meter is at 60**: the Chill meter keeps draining and is not reset. The two meters never read each other's values (Chill rule 12 and AC-27).
- **If `can_smoke` is true but Chill refuses for another reason** (`yak_locked`, `no_weed`, `no_item`): Chill's refusal wins; this system is not told and charges nothing, because `smoked` is raised only for a hit that happened.

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`, Approved) | Hard | `smoked(player, strain, chill_gain, mg_taken)` after every hit (`mg_taken` unused, rule 8) | Hits cost nothing, so there is no brake on smoking, only the idle drain |
| Inventory & Storage (`design/gdd/inventory-storage.md`, Approved) | Hard | `take_food(player, food, source)`; `blackout_clear(player)`; `first_food(player)` (new); `top_up_home(player, food, floor)` (new) | No food can be eaten, no beer drunk, no top-up, no blackout loss |
| Gear & Item Database (`design/gdd/gear-item-database.md`, Approved) | Hard | Each food's `munchies` and `hunger` amounts, the beer's `drunk` amount, and each food's rarity (the top-up reads Common) | Nothing to eat or drink |
| Settings & Input (`design/gdd/settings-input.md`, Approved) | Soft | The `eat` action (new row); the input context; `game_time_paused` | No way to eat on the water, and the bar runs through a pause |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Soft | `day_started`; whether game time is running; the wake-in-bed routine (its rule 9) | No overnight charge or top-up, and the blackout cannot wake the player |
| Player Controller (`design/gdd/player-controller.md`, Approved) | Soft | The published state (On foot and Kayak allow `eat`) | `eat` is allowed in every state |

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Casting & Tangle (Approved) | Soft | `can_fish(player)`; maxed Munchies gates only a new charge (its rule 11) |
| Chill Meter & Smoking (Approved) | Soft | `can_smoke(player)`; the cost of a hit stays out of Chill's meter (its rule 12) |
| HUD & Catch Banner (Designed 2026-11-23) | Hard | The bar's phase and values, `maxed`, `drunk` and every signal in the Interactions table |
| Save/Load (Approved) | Hard | The player section (rule 17) |
| Home & Dock Menus *(Vertical Slice, not designed)* | Hard | `eat(player, food, source)` and `drink(player)` from the fridge screen |
| Interaction (E) (Approved) | Soft | The fridge's `query` and `use` (Vertical Slice), through Home & Dock Menus |
| Audio (Vertical Slice, Designed 2026-11-24) | Soft | The same signals, for the crunch, the locked buzz and the blackout |
| Economy (Approved 2026-11-23) and Shop *(not designed)* | Soft | The food ladder, to price food (Open Questions 3; Economy Formula 5). Prices are Economy's; what a food does is here |
| Multiplayer *(Alpha, not designed)* | Soft | Each player's meters as that player's own record (rule 1) |

**Not a dependency:** Bite Timing, Reel-in Needle, Shade Sweet Spots, Strains & Unlock Chain, Fish Database & Spawn Tables, Fishing Log & Unc (a blackout never touches the log; Fishing Log rule 5) and Retro Rendering (Munchies and Drunk change nothing on screen; Retro Rendering Open Question 8 is answered "no"). Deliveries & Drop Box adds food and beer to the fridge through Inventory's `add_home`, and never calls this system.

**Bidirectional check:**
- **Already listed correctly:** Chill Meter & Smoking (rule 12 and its Dependencies, `can_smoke` and `smoked`), Casting & Tangle (`can_fish`), Inventory & Storage (`take_food`, `blackout_clear`; Hard), Gear & Item Database (its `munchies`, `hunger` and `drunk` keys; Hard), Day, Night & Sleep (`day_started`, the wake routine), Settings & Input (its Hunger row, soft), Save/Load (the provisional per-player section row), Interaction (the fridge) and the systems index (row 12's five dependencies).
- **One was missing in the other direction** (fixed 2026-11-22, item 7): Player Controller now lists Hunger, Munchies & Drunk as a soft reader of its state, as it does for Chill Meter & Smoking.
- **Systems index row 12** gains Player Controller (soft) and the status Designed. Neither Casting & Tangle's row 8 nor Chill's row 11 needs a new entry.
- **Owed edits to Approved GDDs** (each follows from an owner decision of 2026-11-22; **all nine made 2026-11-22**, with the brief's starting kit, after this GDD's approval and not re-reviewed in those GDDs):
  1. **Settings & Input**: add the `eat` row to rule 1's table (Button; "Eat the first food in the Cooler"; R; D-pad left), live in the Gameplay context, and add it to the Gameplay row of the contexts table. Close Open Question 7. The D-pad map is right = `strain_next`, left = `eat`.
  2. **Inventory & Storage** (and the brief's starting kit): a new player record's Cooler holds 2 Gas-Station Cheese Puffs (rule 16). Add `first_food(player)` (the first food kind in the Cooler's slot order, or none) and `top_up_home(player, food, floor)` (adds only what is missing; returns the amount added). `food_cap` stays 5 and is no longer provisional (Open Question 3), and its Hunger rows can drop "(not designed)". Confirm that beer goes through `take_food(player, beer, fridge)` (an open item of its third review).
  3. **Gear & Item Database**: close Open Question 6 with Formula 3's ladder and food table. **Change the `munchies` key's description from "negative lowers it" to a positive amount the food removes** (line 86; the content file's "Munchies ↓" column and every number here already read it that way; a record written with Gear's old sign would refuse to load, AC-27). State the data rules (each food's `munchies` and `hunger` between 1 and 100; the beer's `drunk` between 1 and 100; at least one Common-rarity food) and that every Common food joins the morning top-up. AC-20 can now run.
  4. **Chill Meter & Smoking**: `can_smoke` is no longer provisional (rule 12, its Dependencies rows); close Open Question 4 (the cost scales with `chill_gain`, capped, rule 8 here) and Open Question 7 (the D-pad map); AC-27 can now run.
  5. **Casting & Tangle**: `can_fish` is defined here; close Open Question 5, and AC-22's "no Hunger system" clause no longer needs its default.
  6. **Day, Night & Sleep**: close Open Question 2 (the blackout wake is confirmed, rule 13) and Open Question 3 (the night costs and never refills, Formula 4). Name the wake-in-bed routine as a call this system makes, `wake_in_bed(player, reason)`, with reason `blackout` or `overnight` (the open recommended item of the Chill review: a named blackout-wake signal). State that the handover and a blackout's wake never run at once (a handover that falls due during a wake starts when it ends), and that Day, Night & Sleep enters the Cutscene / Loading context before input is read on the frame the handover begins (rule 12 here; AC-18). Its Hunger row can drop "provisional".
  7. **Player Controller**: add this system as a soft reader of the published state; close Open Question 7 (Drunk gives no movement hook, and neither does Munchies). Eating takes no paddle hold, so no new hold is needed.
  8. **Save/Load**: replace the provisional Hunger entry in lines 84 and 188 with the real section: `phase`, `hunger`, `munchies`, `drunk` (rule 17).
  9. **Retro Rendering**: close Open Question 8 (no Drunk or Munchies effect).
- **Not designed yet:** Home & Dock Menus, Economy, Shop and Multiplayer must each list this system when they are written, with the interfaces above. Audio does (`design/gdd/audio.md`, Designed 2026-11-24). Its blackout thud, snore loop and groan are cover cues there (Audio rule 14): heard behind the black with no cover duck.

## Tuning Knobs

Every value is a starting value, to tune in the first Godot playtest (the concept's design risk: "The Chill and Munchies balance is tuned on guessed numbers"). A value outside its safe range refuses to load (Formulas). The knobs interact more than most: the two rates and the two cost terms set how long a bar lasts together, so the Worked day (Formulas) should be re-run after changing any of them.

*Specialist step: `systems-designer` lens applied by hand (the knobs interact, so Lean mode runs it).*

| Knob | Default | Safe range | Too high | Too low | Interacts with | Source |
|---|---|---|---|---|---|---|
| `hunger_drain` | 0.21 points/s | 0.02–1.0 | Hunger is gone in minutes and the player lives at the Cooler | The Munchies never start in a day, so smoking is the only thing that moves the bar | `hit_hunger_per_chill`; `day_length_s` (Day, Night & Sleep) | Formula 2; the sketch |
| `munchies_fill` | 0.33 points/s | 0.02–1.0 | Maxed arrives before the player can smoke at all | An idle player never maxes, so only hits stall them | `hit_munchies_per_chill`; the overnight cost | Formula 2; the sketch |
| `hit_hunger_per_chill` | 0.7 | 0.1–2.0 | Hits empty the Hunger phase in a few puffs and the cap binds sooner | Hits are nearly free in the Hunger phase, so the Munchies only come from the clock | `chill_base_pct` and `chill_drain_base` (Chill Meter: they set the hit cadence); `hit_cost_cap`; must not exceed `hit_munchies_per_chill` | Formula 1; the sketch's 9 ÷ 13 |
| `hit_munchies_per_chill` | 1.0 | 0.1–3.0 (at least `hit_hunger_per_chill`) | One hit can stall the player, against Pillar 2 | Maxed is far away and Munchies is no pressure | Same as above | Formula 1; the sketch's 13 ÷ 13 |
| `hit_cost_cap` | 50 | 10–100 | A heavy hit can fill a clean Munchies bar | Strong hits all cost the same flat amount, so heavy gear is cheap per point of chill | Gear's heavy loadouts (chill gain above 50); both cost terms (below 50 chill the cap is inert) | Formula 1; Gear loop check |
| `eat_gap_s` | 0.5 s | 0.1–2.0 | Eating feels ignored when a food is wanted twice | A double press wastes two foods | Nothing else (the fridge screen has no gap) | Rule 9 |
| `overnight_hunger_cost` | 20 | 0–60 | Waking up hungry is a chore | Sleep skips the idle drain for free (0 makes sleep a way to dodge it) | `overnight_hunger_floor` (above `hunger − cost` the floor is inert) | Formula 4; the sketch |
| `overnight_hunger_floor` | 12 | 1–50 | A night barely costs anything because the floor sits high | 1 is the lowest, so a night can take Hunger almost to 0 | `overnight_hunger_cost` | Formula 4; the sketch |
| `overnight_munchies_cost` | 12 | 0–40 | Waking up Maxed is common | Sleeping in the Munchies phase is free | `munchies_fill` | Formula 4; the sketch |
| `fridge_topup_each` | 2 | 1–10 | The fridge is an endless larder: the pack-your-snacks decision goes (6 each means 18 free foods a day) | 0 would remove the loop's safety floor, so 1 is the lowest | The Common foods in Gear's data (each one added raises the free ration); Economy's food prices | Rule 15 |
| Food ladder: tiny, small, medium, large, huge, full | 10, 25, 45, 70, 90, 100 | each 1–100, never falling by rank | Small meals clear the Munchies and the food decision flattens | A meal barely helps, so the player eats constantly | Each food record's amounts (Gear data); `food_cap` | Formula 3; the sketch |
| `beer.drunk` | 10 | 1–100 | The blackout comes in a few beers and the fridge is a trap | A blackout takes dozens of beers and the joke is lost | `blackout_at` (a constant, 100) | Formula 5; the brief |

**Not knobs:** `blackout_at` (100; the brief's 10 beers), the 0 to 100 range of each meter (owner decision 2026-11-16), the stuffed refusal at exactly `hunger` 100 (rule 10), and the rule that sleep never starts the Munchies.

**Owned elsewhere, not duplicated here:** `chill_base_pct`, `chill_drain_base` and `hit_hold_s` (Chill Meter & Smoking); each item's chill and grams factors and `gas_mask_factor` (Gear & Item Database Formula 2); `food_cap` (Inventory & Storage Formula 3, 5 and no longer provisional); `day_length_s` (Day, Night & Sleep); each food's and beer's own amounts (Gear's data, following the ladder above); food prices (Economy).

## Visual/Audio Requirements

*`art-director` view applied in this session from the art bible, sections 1–4 (lean mode, not an independent review). `audio-director` not consulted — Lean mode. Review manually before production.*

**Art bible principles that govern this system:** Principle 1, *Budget Charm* (a chunky food icon with one memorable feature beats a detailed model; the beer-sign glow is the shack's one warm punch); Principle 2, *Muted Until Moved* (the Munchies must not move the world, which stays quiet for the Chill Meter's escalation); the Mood table's "Munchies maxed" row (*comic stalemate: stuck, not punished; world untouched; stalled, nagging, deadpan, blinking; the locked red bar, the only persistent red on screen*); "Fight and Munchies change nothing in the world"; the UI shape grammar (thick-outlined pill bars with tick segments on dark plates); the semantic colours (Hunger `#C9A66B`, Munchies `#FF8A3C`, Maxed `#FF4A3A`); and the colourblind backups (fixed positions, text labels, a fork icon, and a lock with a hatched fill for Maxed).

| Event | Visual | Audio |
|---|---|---|
| The flip to Munchies | The bar changes from tan to orange with a short sweep. The world is unchanged. A one-line toast ("Here come the Munchies.") | A single comic stomach rumble |
| Munchies climbing | Nothing extra: the bar fills. No tick or flash, so the nagging comes from the bar and the player's own sense of time | None |
| Maxed | The bar goes red with a lock icon and a hatched fill, and blinks slowly (the "low pulse"). It is the only persistent red on screen. The world is unchanged | One deflating "womp", once on entering Maxed, never a loop |
| A refusal (`cast_refused`, `smoke_refused(munchies)`) | The locked bar pulses once (Casting's HUD piece) and the line "Munchies maxed. Eat first." shows | The soft "nope" click, in the same family as Casting's and Chill's refusals |
| An `eat` | A food icon flicks up from the bottom of the view for 0.4 s and drops away (no held model; Pillar 4), and the bar eases to its new value over 0.25 s | A crunch with three variants by size (crisp for small, chewy for medium, wet for large and up), then a short satisfied "mm" |
| Munchies clear, back to Hunger | The bar sweeps from orange back to tan | A soft relief chime |
| A hit's cost | The bar eases down (tan) or up (orange) by the cost over 0.25 s, with a small nudge | None of its own (the hit's sound is Chill's) |
| A beer (Vertical Slice) | A beer-can icon flicks up as the food icon does, and a Drunk pip fills | A can-open "psst", a glug |
| The blackout | The screen cuts to black through Day, Night & Sleep's fade (the world has no effect before it). On wake a one-line card ("10 beers. Lights out. The Cooler and the catch are gone.") shows once on the HUD | A thud, a snore loop through the black, a groan on wake |
| The morning top-up | A one-line toast on waking ("The fridge has snacks again.") | None |

**Constraints:** food icons are chunky, flat-shaded and dithered, in the HUD layer where they never take vibrance or blur, so they read at any Chill state. Food names are generic store-brand parodies, and the beer is a plain can with no real brand (the brief's anti-pillar). There is no screen effect for Drunk and none for Munchies (Retro Rendering Open Question 8 answered "no"), so nothing here touches the post-pass or Formula 5.

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:hunger-munchies-drunk` to produce per-asset visual descriptions, dimensions, and generation prompts from this section.

## Game Feel

The bar should feel like a patient, slightly passive-aggressive friend: it never nags the world, only the corner of the screen, and every answer to a press comes in the same frame.

| Moment | Target | Why |
|---|---|---|
| `eat` press to the crunch starting and the bar moving | Same frame (≤ 1 frame at 60 fps) | A snack must feel eaten the moment it is pressed |
| A bar change shown | Eases over 0.25 s | The number is exact at once; the picture is not a snap |
| A refusal | The nope click starts the same frame; the locked bar pulses once | A refusal must read as an answer, never a lag |
| Maxed pulse | One slow blink about every 1.2 s | "Low, with a pulse": deadpan, never alarming |
| The Munchies flip | The bar sweep lasts 0.4 s | A beat of "uh oh", not a siren |
| Two presses inside `eat_gap_s` | The second is ignored silently | A double press must not read as a bug or waste a food |
| The blackout | Black for no more than about 4 s from the tenth beer to Gameplay input | A gag, not a stall; Day, Night & Sleep's fade owns the exact timing |

**Feel risks to watch in playtest:** the morning after a day with no eating (Formula 2: Maxed 34 s after waking) feeling like a punishment instead of a joke; `eat` always taking the first food, so a Lobster Roll can be wasted by a player who did not read the Cooler's order; a long paddle home while Maxed (the trek is the cost, and it should read as funny, not a wait); and a Hunger bar that is too quiet for a first-time player to notice before the Munchies arrive.

## UI Requirements

This system has no screen of its own besides the fridge screen, which Home & Dock Menus draws. It needs the HUD and Catch Banner to show:

- **The Hunger / Munchies bar**: one pill bar on a Plate backing. Tan `#C9A66B` with the word HUNGER and a fork icon while in the Hunger phase; orange `#FF8A3C` with MUNCHIES while in the Munchies phase; red `#FF4A3A` with MAXED, a lock icon and a hatched fill while Maxed. Fixed position, with a text label in every state, so it is readable without colour.
- **The snack counter**: "SNACKS n", with the `eat` glyph from Settings & Input's active device and the name and icon of the food `eat` would eat next (the first in the Cooler's order). With none: "No snacks".
- **The Drunk pips** (Vertical Slice, with the fridge): ten small beer-can pips beside the bar, shown only while `drunk` is above 0. At the first beer a line reads "Easy, there."
- **Lines in the game's voice, never scolding:** the flip ("Here come the Munchies."); Maxed ("Munchies maxed. Eat first."), with "Munchies maxed. No snacks: the fridge is at the shack." when the Cooler holds none (the sketch's wording; Chill's `munchies` refusal and Casting's `cast_refused` use this line); `no_food` ("No snacks. Stash some at the dock."); `stuffed` ("Stuffed."); the blackout card; the top-up toast.
- **The fridge screen** (Home & Dock Menus): the foods with their Munchies and Hunger amounts, a preview of the bar after eating, and the beer with the pip count. It calls `eat(player, food, source)` and `drink(player)`.
- All text in string tables for localisation, with room for longer translations.

> **📌 UX Flag — Hunger, Munchies & Drunk**: This system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design` to create a UX spec for each screen or HUD element this system contributes to **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| This document references | Mechanic, value or rule | Where it is defined | Status |
|---|---|---|---|
| One bar, two phases; Maxed blocks fishing and smoking; food lowers Munchies then refills Hunger; 10 beers is a blackout losing only the carried fish and the Cooler's contents | Brief decisions | `design/game-brief.md`, Hunger → Munchies meter; The beer | Decided |
| The sketch's rates (0.14 and 0.22 a second), costs (9 and 13), overnight (−20 with a floor of 12, +12) and daily fridge | Starting values the owner played and called "felt great" | `prototypes/catch-n-burn/config.js`, `index.html` | Sketch, untuned |
| `smoked(player, strain, chill_gain, mg_taken)`; `can_smoke(player)`; rule 12 (a hit already taken is never undone); rule 13 (the resets) | Chill Meter's side of the contract; `chill_gain` range 0.5 to 480 | `design/gdd/chill-meter-smoking.md`, rules 12 and 13, Formula 1, OQ4 and OQ7 | Approved |
| `can_fish(player)` gates only a new charge; `cast_refused` | Casting's side of the contract | `design/gdd/casting-tangle.md`, rules 2, 11 and 12, OQ5 | Approved |
| `take_food`, `blackout_clear`, the Cooler's slot order, `food_cap` 5, beer fridge only, `add_home` | Inventory's calls and rules | `design/gdd/inventory-storage.md`, rules 5, 7, 12 and 13, Formula 3, OQ3 | Approved |
| The `munchies`, `hunger` and `drunk` keys, each 0 to 100; beer +10; food amounts per item | Gear's food and beer records | `design/gdd/gear-item-database.md`, stat keys, OQ6 and OQ14 | Approved |
| The Food Items table (names, rarity, size words) | Source of Formula 3's seeded foods | `design/catch-n-burn/content-areas-fish-strains.md`, Food Items | Content |
| `day_started`; the clock's running rule; the wake-in-bed routine; `day_length_s` 1080 | Day, Night & Sleep's hooks | `design/gdd/day-night-sleep.md`, rules 2, 8 and 9, OQ2 and OQ3 | Approved |
| `game_time_paused`; contexts; the rule that a press in a non-Gameplay context is dropped; actions are named | Settings & Input's rules | `design/gdd/settings-input.md`, rules 1, 6 and 17, OQ7 | Approved |
| The state names; `place(point)` for the blackout's wake; no movement hook | Player Controller's rules | `design/gdd/player-controller.md`, rule 17, OQ7 | Approved |
| Interaction is live On foot, Kayak and In Bed, and only the bed is a target In Bed; the fridge is a shack object | Interaction's rules and the MVP frame | `design/gdd/interaction.md`, rules 2 and 7 | Approved |
| A player section holds plain values; Turn & Burn saves mid-day | Save/Load's rules | `design/gdd/save-load.md`, rules 9 and the wake-up save | Approved |
| A blackout never removes a log entry | Fishing Log's rule 5 | `design/gdd/fishing-log-unc.md` | Approved |
| No Drunk or Munchies effect on screen | Retro Rendering's open question | `design/gdd/retro-rendering.md`, OQ8 | Approved |
| The three semantic colours, the Maxed mood, the pill-bar grammar, the colourblind backups | Art bible | `design/art/art-bible.md`, sections 2, 3 and 4 | Draft (sign-off skipped, lean) |
| The Munchies, Hunger and Drunk meters in the MVP; the frame with no fridge object | The concept's MVP list; the owner's MVP frame | `design/gdd/game-concept.md`; `design/gdd/interaction.md` rule 7 | Decided |

## Acceptance Criteria

*Specialist step: the `qa-lead` lens was applied by hand (Lean mode runs it for this section).* Checked against it: every core rule (1 to 18) and every formula (1 to 5) has a criterion, formula criteria test a boundary as well as a typical value, each THEN is a number, a state or a signal, and AC-6, AC-16, AC-17, AC-22 and AC-24 to AC-26 check interactions with other systems. Unless a criterion says otherwise, the fixture is: a new player record (Hunger phase, `hunger` 100, `munchies` 0, `drunk` 0), Day 1 at 06:00, the Gameplay context with game time running, Player Controller state Kayak, the defaults in Tuning Knobs, a Cooler holding 3 Cheese Puffs and nothing else, a fake fridge, and fakes for Chill Meter's `smoked`, Inventory and Day, Night & Sleep where the real system is absent. Times are game time, with float comparisons to 0.01.

**The meters, the clock and the flip**

- **AC-1** (Logic, rules 1 and 2) — **GIVEN** the fixture, **THEN** `phase` is Hunger, `hunger` 100, `munchies` 0, `drunk` 0. **GIVEN** a fixed table of 1,000 steps (or a generator with a fixed seed written in the test) of drain, hits (`chill_gain` 0.5 to 480) and eats, **THEN** after every step `hunger` and `munchies` are each between 0 and 100, and `munchies` is 0 in the Hunger phase and `hunger` is 0 in the Munchies phase.
- **AC-2** (Logic, rules 3 and 4, Formula 2) — **GIVEN** the fixture, **WHEN** 100 s of game time pass, **THEN** `hunger` is 86.00. **WHEN** the context is Settings in solo, Cutscene / Loading or the Main Menu for 100 s, **THEN** nothing moves. **WHEN** the Phone context is open for 100 s, or the player is In Bed in co-op, **THEN** `hunger` falls by 14.00 as in Gameplay.
- **AC-3** (Logic, rule 5, Formula 2 boundary) — **GIVEN** `hunger` 0.05, **WHEN** one step of 1.0 s arrives, **THEN** the phase is Munchies, `munchies` is 0.00 (the rest of the step is discarded), and `munchies_started` is raised once. **GIVEN** `hunger` 5 and `chill_gain` 13 (cost 9.1), **WHEN** `smoked` arrives, **THEN** the same result.
- **AC-4** (Logic, rule 6, Formula 2) — **GIVEN** Munchies phase, `munchies` 99.9, **WHEN** 1 s passes, **THEN** `munchies` is 100 and `munchies_maxed` is raised once; **WHEN** 10 s more pass, **THEN** it is still 100 and nothing more is raised.

**The gates**

- **AC-5** (Logic, rule 7) — **GIVEN** Maxed, **THEN** `can_smoke` and `can_fish` are false. **GIVEN** `munchies` 99.99, or the Hunger phase, **THEN** both are true. **GIVEN** any state, **WHEN** either is called, **THEN** no signal is raised and no value changes.
- **AC-6** (Integration, rule 7, with Casting & Tangle) — **GIVEN** a line Flying, Waiting or Busy when the player becomes Maxed, **THEN** the line is not cancelled and the catch continues. **GIVEN** Maxed and an Idle line, **WHEN** `fish` is pressed, **THEN** no charge starts and one `cast_refused` is raised. **GIVEN** Maxed, **THEN** paddling, `interact`, the phone and `eat` all still work.

**The cost of a hit**

- **AC-7** (Logic, rule 8, Formula 1) — **GIVEN** the fixture, **WHEN** `smoked` arrives with `chill_gain` 13 in the Hunger phase, **THEN** `hunger` is 90.90. **GIVEN** Munchies phase, `munchies` 40, **THEN** 53.00. **GIVEN** `chill_gain` 210, **THEN** both phases take 50.00. **GIVEN** `chill_gain` 0.5, **THEN** 0.35 (Hunger) and 0.50 (Munchies). **GIVEN** 71.43 in the Hunger phase and 50 in the Munchies phase, **THEN** the cost is exactly 50.00 (the cap's edge), and 480 costs 50.00.
- **AC-8** (Logic, rule 8) — **GIVEN** two hits with the same `chill_gain` and `mg_taken` of 80 and 600, **THEN** the cost is identical. **GIVEN** `chill_gain` 0, −1 or not a number, **THEN** the call is refused with an error naming the value and no meter moves.
- **AC-9** (Logic, rule 8) — **GIVEN** Maxed, **WHEN** `smoked` arrives (a hold that finished as the bar filled), **THEN** `munchies` stays 100 and no `munchies_maxed` is raised.

**Eating**

- **AC-10** (Logic, rule 9) — **GIVEN** the fixture, **WHEN** `eat` is pressed, **THEN** one Cheese Puffs is taken. **GIVEN** each of Boarding, Disembarking, Capsized, In Bed, the Phone and Settings, **THEN** the press is dropped: nothing taken, no signal, no gap started. **GIVEN** `eat` held for 3 s, **THEN** one food is eaten. **GIVEN** a second press 0.3 s after an `eat`, **THEN** it is ignored with no signal; a press at 0.6 s eats the next.
- **AC-11** (Logic, rule 10, Formula 3) — **GIVEN** the Hunger phase and `hunger` 40, **WHEN** Cheese Puffs are eaten, **THEN** `hunger` is 65 and `ate` is raised. **GIVEN** Munchies 80 and Gummy Worms, **THEN** `munchies` 35 and still the Munchies phase. **GIVEN** Munchies 30 and a Frozen Burrito, **THEN** the Hunger phase, `munchies` 0, `hunger` 70. **GIVEN** Maxed and a Lobster Roll, **THEN** `hunger` 100 and `munchies_cleared` raised. **GIVEN** `hunger` 99 and a Large (70), **THEN** `hunger` 100 and the food is taken. **GIVEN** `hunger` 100, **THEN** `eat_refused(stuffed)` and nothing is taken. **GIVEN** an empty Cooler, **THEN** `eat_refused(no_food)`.
- **AC-12** (Logic, rule 10) — **GIVEN** `first_food` names a food but `take_food` returns 0, **THEN** `eat_refused(no_food)` is raised and no meter moves.
- **AC-13** (Logic, rule 11) — **GIVEN** the fridge screen's `eat(player, food, fridge)` called twice within 0.1 s, **THEN** both work. **GIVEN** the MVP shack with no fridge object, **THEN** the Stash menu lists the fridge's foods, and a food moved to the Cooler can be eaten with `eat`.

**Beer and the blackout**

- **AC-14** (Logic, rule 12, Formula 5) — **GIVEN** a fake fridge with 10 beers, **WHEN** 9 are drunk, **THEN** `drunk` is 90, 9 `drank` signals were raised and no blackout ran. **WHEN** the tenth is drunk, **THEN** the blackout runs and `drunk` is 0. **GIVEN** `beer.drunk` 33, **THEN** the fourth beer (132) is the blackout and `drunk` is 0, not 32. **GIVEN** an empty fridge, **THEN** `drink` does nothing.
- **AC-15** (Logic, rule 13) — **GIVEN** 3 catches on the stringer, 2 Cooler stacks, strains in the dresser, food and beer in the fridge, a full Tackle Box, cash, a Drop Box and 4 log entries, with `hunger` 40, **WHEN** the blackout runs, **THEN** the stringer and the Cooler are empty and everything else is unchanged; `drunk` is 0; `phase`, `hunger` and `munchies` are unchanged; `time_of_day` and `day_number` are unchanged; no `day_started` is raised and no save is written; and `wake_in_bed(player, blackout)` is called once.
- **AC-16** (Integration, rule 13, with Chill Meter, Day, Night & Sleep and Player Controller) — **GIVEN** a Chill meter of 60 and YAK LOCKED, **WHEN** the blackout runs, **THEN** the player is placed in the shack bed with the kayak at its dock, Gameplay input is live, the meter is 0, the state is Sober and `yak_locked` is false. **GIVEN** a co-op session, **THEN** only the player who blacked out is placed, at their own slot's wake point. *The co-op clause waits on Day, Night & Sleep's per-player `wake_in_bed(player, reason)` (owed edit 6); until then it runs against a fake.*
- **AC-17** (Integration, rule 12) — **GIVEN** a co-op player In Bed, **THEN** the fridge is not their target and `drink` cannot be called. **GIVEN** the MVP shack (no fridge object), **THEN** no beer can be drunk in play (the logic is checked by AC-14 with a fake).
- **AC-18** (Logic, rule 12, edge) — **GIVEN** `drunk` 90 with the clock at 23:59:59.9 and a fake Day, Night & Sleep, **WHEN** midnight and the tenth `drink` fall in the same frame, **THEN** the handover begins first, the `drink` is dropped (no beer taken, `drunk` still 90, no `blacked_out`, no `wake_in_bed` call), and when the fake raises `day_started` `drunk` is 0. **GIVEN** the handover has begun and `day_started` has not been raised, **WHEN** `drink` is called, **THEN** the same: dropped. **GIVEN** a blackout's wake is running and a handover falls due, **THEN** the handover starts only after the wake ends and the two never overlap.

**The day**

- **AC-19** (Logic, rule 14, Formula 4) — **WHEN** `day_started` is raised, **THEN**: `hunger` 55 becomes 35, 25 becomes 12 and 8 stays 8; `munchies` 85 becomes 97 and 95 becomes 100; a Maxed player stays at 100; `drunk` 60 becomes 0; and the phase is unchanged in every case. **GIVEN** a load, **THEN** no charge is applied. **GIVEN** the blackout's wake, **THEN** none.
- **AC-20** (Logic, Formula 4) — **GIVEN** `hunger` 100, **WHEN** `day_started` is raised five times, **THEN** `hunger` is 80, 60, 40, 20 and 12 and the phase is still Hunger. **GIVEN** the Munchies phase at 0, **THEN** nine nights reach 100.
- **AC-21** (Logic, rule 15) — **GIVEN** a fridge holding 0 Sunflower Seeds, 1 Cheese Puffs and 10 Gummy Worms and a Pizza Rolls, **WHEN** `day_started` is raised, **THEN** it holds 2, 2, 10 and the Pizza Rolls, and nothing was removed. **GIVEN** a new record, **THEN** the fridge holds 2 of each Common food and the Cooler holds 2 Gas-Station Cheese Puffs (rule 16). **GIVEN** data with no Common-rarity food, **THEN** the load is refused, naming the rule.
- **AC-22** (Integration, rules 14, 15 and 17, with Save/Load) — **GIVEN** the overnight, **THEN** the order is the overnight charge, the top-up, then the wake-up save, and the saved section holds the charged values.

**Saving**

- **AC-23** (Logic, rule 17) — **GIVEN** Maxed with `drunk` 40, **WHEN** saved and loaded, **THEN** every value is equal and no event is raised. **GIVEN** a saved `munchies` of 140, **THEN** it loads as 100. **GIVEN** the Hunger phase with `munchies` 30, **THEN** it loads with `munchies` 0. **GIVEN** a missing field, **THEN** it takes a new record's value. **GIVEN** a save with no section, **THEN** a new record's values and no top-up. **GIVEN** Turn & Burn while Maxed, **THEN** the reload is Maxed.

**With other systems**

- **AC-24** (Integration, rule 7, with Chill Meter & Smoking; unblocks Chill AC-27) — **GIVEN** Maxed, **WHEN** `smoke` is pressed, **THEN** no hit happens and `smoke_refused(munchies)` is raised. **GIVEN** `munchies` filling while the Chill meter is 60, **THEN** the meter keeps draining at 0.5 points/s and is not reset. **GIVEN** `can_smoke` true but the player is YAK LOCKED, **THEN** Chill's refusal wins and no `smoked` is raised, so nothing is charged.
- **AC-25** (Integration, rule 1, with Multiplayer fakes) — **GIVEN** two players in one session, **WHEN** player A eats and smokes, **THEN** player B's values are unchanged. **GIVEN** a guest who joins on day 4, **THEN** they get a new record and the top-up.
- **AC-26** (Integration, rule 13, with Inventory & Storage; unblocks Gear AC-20) — **GIVEN** a player with non-starter gear owned and equipped, **WHEN** they drink the tenth beer, **THEN** owned and equipped gear is identical before and after.

**Config and balance**

- **AC-27** (Config, rule 18, Formulas 1 to 5) — **GIVEN** each of: a food with `munchies` 0, `hunger` 0, either 101, or a negative `munchies` (Gear's old sign); a beer with `drunk` 0 or 101; `hit_munchies_per_chill` below `hit_hunger_per_chill`; `overnight_hunger_floor` 0; and each Tuning Knobs value one step outside its range, **THEN** the load is refused, naming the key and the value.
- **AC-28** (Logic, the Worked day) — **GIVEN** the fixture with no food and a fake Chill Meter raising `smoked(chill_gain 13)` at 0 s and every 26 s after, **WHEN** the bar is stepped at 0.01 s, **THEN** the phase flips to Munchies at 194.3 s (after the 8th hit) and `munchies_maxed` is raised at 338.0 s (the 14th hit), each within 1 s. *(The Worked day table's 204 s and 343 s are the continuous averages; the discrete result is the check.)*
- **AC-29** (Logic, Formula 2 example) — **GIVEN** the fixture and nothing smoked or eaten, **THEN** the phase flips at 714.3 s, `munchies` is 80.5 at 1,080 s, 92.5 after `day_started`, and `munchies_maxed` is raised 34.3 s into the next day.

**Presentation (blocking evidence per the Testing Standards; waits on HUD & Catch Banner)**

- **AC-30** (Visual/UI, UI Requirements) — **GIVEN** the HUD, **THEN** retained screenshots in `production/qa/evidence/` show the bar in the Hunger phase (tan, fork icon, HUNGER), the Munchies phase (orange, MUNCHIES), Maxed (red, lock icon, hatched fill, MAXED), the snack counter with the `eat` glyph, and the "Munchies maxed. Eat first." line, and in each the word on the bar is legible with no colour.
- **AC-31** (Visual/Feel, Game Feel) — **GIVEN** 60 fps, **WHEN** `eat` is pressed with food in the Cooler, **THEN** the frame log shows the bar's change and the crunch cue in the same frame, at most 16.7 ms later. **GIVEN** the blackout, **THEN** the time from the tenth beer to live Gameplay input is at most 4 s in the log.
- **AC-32** (Logic, rules 14 and 15; added 2026-12-01, cross-GDD review W-1) — **GIVEN** an absent guest record in the Munchies phase at `munchies` 40 and `drunk` 20, **WHEN** three overnights run without them, **THEN** the record is unchanged. **WHEN** it is restored with a catch-up (Save/Load rule 14), **THEN** `munchies` is 52 (one night, not 76), `drunk` is 0 and the fridge holds the morning top-up, with no event raised.

**Playtest questions (not pass/fail):** does the starter kit's smoking stop feeling like a decision after the free ration (the Worked day says it halves); is waking Maxed 34 s into the morning a joke or a chore; does the first-food `eat` waste a Lobster Roll often enough to want `food_next`; is 1.0 of Munchies per chill too punishing or too light; does the blackout feel like a gag or a loss.

**Gaps found by the QA lens, left open:** AC-30 and AC-31 cannot pass until HUD & Catch Banner exists, and AC-17 and the blackout's play-through cannot run until Home & Dock Menus builds the fridge (the logic is covered by fakes). AC-13's Stash clause waits on Inventory & Storage's `first_food` and the Stash menu. AC-22 waits on Save/Load's real wake-up save. There is no performance criterion because the project has no frame budget to source one from.

## Open Questions

Questions this document inherited and settled are closed in the owed edits (Dependencies). What is left:

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Closed 2026-11-22 (design review).** The starting Cooler holds 2 Gas-Station Cheese Puffs (rule 16). Still owed: the brief's starting-kit line and Inventory & Storage's new-record contents (Dependencies, item 2). A first-time player must still learn the dock Stash for later days (Open Questions 9). | Owner, with Inventory & Storage | Owed edits |
| 2 | **The morning stall.** A player who goes to bed without eating wakes at about 92 Munchies and is Maxed 34 s later (Formula 2). It is designed as "eat before bed", but it may read as a chore. If so, lower `overnight_munchies_cost`, or let the wake-in-bed beat show the fridge's snack. | Owner | First Godot playtest |
| 3 | **Food prices and two dominated pairs.** Frozen Burrito (45 / 70) beats Instant Ramen (45 / 45) at Uncommon, and Cold Pizza (70 / 70) beats Pizza Rolls (70 / 45) at Rare. Price them apart, or change an amount, so no item is strictly better at the same price. **Answered 2026-11-23:** food is priced by the average of its two amounts (Economy Formula 5), so Frozen Burrito ($5.75) costs more than Instant Ramen ($4.50) and Cold Pizza ($7.00) more than Pizza Rolls ($5.75). | Economy and Shop docs | Closed |
| 4 | **Should `eat` pick a food, not just the first?** The first-food rule can waste a Lobster Roll at Hunger 90. If a playtest shows it, add a `food_next` action in the `strain_next` pattern (one more row in Settings & Input and a D-pad slot). | Owner, with Settings & Input | First Godot playtest |
| 5 | **Does a new Common food join the free top-up on its own?** Rule 15 derives the staples from rarity, so adding a Common food raises the free ration. Confirm, or move the staples to a data list. | Gear & Item Database owner | When the food data is authored |
| 6 | **Is a flat 50 for a heavy hit what the owner wants?** Above a chill gain of 50 (Munchies) the cap makes the Dab Rig with the Gas Mask cost the same as a Blunt Wrap on a tier 4 strain. It stops one hit from emptying a bar, but it flattens the top of the gear ladder in Hunger terms. | Owner, with the Gear loop check | First Godot playtest |
| 7 | **A visible Drunk before the blackout.** Declined for the MVP (no effect before 100). A mild sway from 50 would be funnier and needs a post-pass input in Retro Rendering (Formula 5) and a hook in Player Controller. | Owner | After the Vertical Slice, with the fridge |
| 8 | **Sharing food in co-op.** Pillar 5 invites a "share a snack" moment, and the Rolling Papers are already shareable. Not designed; each player's meters are their own (rule 1). | Multiplayer doc | Alpha |
| 9 | **How the stall is told on the first Munchies.** A first-time player may not notice the Hunger bar before the Munchies arrive. The toast "Here come the Munchies." and the bar's colour change are the whole signal; a one-time Unc text could help. | HUD & Catch Banner; Fishing Log & Unc | When those docs are written |
| 10 | **Day length coupling.** Every rate here is in real seconds, so changing `day_length_s` changes how much of a day each phase takes. Re-run the Worked day when it moves (Day, Night & Sleep Open Question 6). | Day, Night & Sleep, with this doc | First Godot playtest |
| 11 | **The MVP food ceiling.** With no shop or delivery at MVP, the morning top-up is the only food: 6 foods a day, about 56% of a day holding Stoned. The owner kept 2 each on 2026-11-22 (rule 15). If playtest shows Pillar 1 (the High is the progression) held back, raise `fridge_topup_each` to 3 (about 68%) or bring Jane's food forward. | Owner; Economy and Shop | First Godot playtest |
