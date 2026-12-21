# Fishing Log & Unc

> **Status**: Approved — third `/design-review` 2026-11-22, lean, 0 blockers; 6 recommended items, the 5 inside this GDD applied after approval, not re-reviewed (the Strains contract, Ask Unc reads `highest_unlocked_tier`, milestones back-fill silently on every load, `title_raised` only when the shown step rises, a strain story triggers on either form); Day, Night & Sleep now lists this system (its l.254, 2026-11-22). Earlier: (first `/design-review` 2026-11-22, lean: NEEDS REVISION, 3 blockers, 9 recommended, all applied the same day — Lost Legends open per area not at 288, milestones remembered in the save, fixture and weight-range fixes; second review 2026-11-22, lean: NEEDS REVISION, 1 blocker (a repeat Lost Legend's personal best), 7 recommended, the six inside this GDD applied the same day — title steps keep their index, load-time catch-up for the title and stories, `is_night` in the phone's request)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean review)
> **Last Updated**: 2026-11-22
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 1 (The High Is the Progression); Pillar 3 (Real Fish, Real Places, Pun Names); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Fishing Log & Unc is each player's record of what they have caught: one row per species per pond, filled the moment a fish is landed, with counts, a personal best and the day it was first caught. Every unlock in the game (strains, ponds, areas, Lost Legends, cosmetics) reads it, and Unc on the flip phone reads it back with "???" rows, fitting tips, three true stories and a title that rises to "Top Fisherman in the USA". Read it for anything that asks what a player has caught, or for Unc.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Fish Database & Spawn Tables; Save/Load (Repack)` (soft: Day, Night & Sleep, Multiplayer; event sources: Reel-in Needle, Economy, Deliveries & Drop Box)

## Overview

Fishing Log & Unc is the record of what each player has caught and the voice that reads it back to them. Underneath, it keeps one row per **pond entry** (one species in one pond, 320 in all; Fish Database & Spawn Tables): whether the player has logged it, how many they have caught and sold, the heaviest one and the day they first landed it. An entry is logged the moment a fish is **landed**, never when it only bites or gets away, and a Lost Legend is logged when it is photographed. Every unlock in the game reads this one record: Strains & Unlock Chain opens the next strain when a rarity is fully logged, Pond & Area Travel puts the next pond's picture on sale at nine and the next area's ticket at thirty-six, an area's four Lost Legends wake at the same thirty-six, and Bite Timing passes the logged set into every catch so a missing fish turns up sooner. On top sits **Unc** (John, on the flip phone): the log screen with its "???" rows, Ask Unc's quotes and tips, the true stories behind the three tribute names, and a title that rises as the log fills until, at 320, Unc calls you the top fisherman in the USA. In the MVP only the record exists; Unc's screen, Ask Unc and the stories arrive with the Flip Phone in the Vertical Slice. Each player's log is their own, in solo and in co-op, so a friend's catch never fills your page (Pillar 5). Without this system the game has no memory of what you have caught: no unlocks, no collection, and nothing to be quietly hooked on.

## Player Fantasy

You are quietly hooked on filling a page. Every fish you land goes in your own log, and every new row feels like a small private win: a "NEW" and a weight, not a fanfare. Finishing a pond is the bigger beat, because something opens. Unc, the old relative on the flip phone, has seen it all: he tells you what you are still missing, gives you a true story when a tribute name turns up, and one day calls you the top fisherman in the USA. Nothing here ever takes anything back, so the page only fills (Pillar 1: the high is the progression; Pillar 3: real fish, real places). In co-op each friend fills their own page, and nobody's catch fills yours (Pillar 5).

## Detailed Design

*Specialist lens: `game-designer`'s supporting roles for a Progression system (`systems-designer`, `economy-designer`) were not consulted. Lean mode. Review manually before production.*

Four decisions in the rules below are the owner's (2026-11-22): what logs an entry (rule 3), what each row keeps (rule 2), Unc's title (rule 9), and the three Vertical Slice choices for stories, Ask Unc and the "???" rows (rules 10 to 12). Every number is a starting value, defined with its range in Formulas.

### Core Rules

**The record (MVP)**

1. **One log per player.** Each player has their own log. It has one **row** per pond entry in the loaded Fish Database (one species in one pond; 320 in the full game, 10 in the MVP's one pond). A new game, and a guest's first join to a save, starts with every row empty (Save/Load rule 13). The log is a player section of the save (Save/Load rule 9) and holds only entry ids and plain values.

2. **What a row keeps** (owner decision 2026-11-22):
   - `caught`: how many of this entry the player has landed (0 means not logged);
   - `sold`: how many of them the player has sold (brief: "how many caught and sold");
   - `best_lb`: the heaviest one landed, in pounds, and `best_trophy`, whether that one was a trophy (Fish Database rule 7);
   - `first_day`: the `day_number` (Day, Night & Sleep) on which the first one was landed.
   An entry is **logged** when `caught` is at least 1. There is no other flag.

3. **Landing logs an entry** (owner decision 2026-11-22). When Reel-in Needle reports `fish_landed(player, catch_result)` for a fish (not junk), the log, for that player and that entry: adds 1 to `caught`; on the first one, sets `first_day` and emits `entry_logged`; and if the weight beats `best_lb`, records it and its trophy flag and emits `personal_best_set` (not on the first one, Formula 4). A trophy (Fish Database rule 7) also emits `trophy_landed`, first catch or not, whether or not it beats the best. A fish counts the moment it is landed, whatever happens to it next (sold, spoiled, eaten by the overnight, released). A bite, a fish that escapes, a tangle, a catch cut off by the midnight drift-off, and junk never touch the log. A **Lost Legend** is landed the same way and is logged then; it is photographed and released, so it is never sold (brief), and it is never a trophy (Fish Database rule 7).

4. **Selling counts, never logs.** When Economy reports `fish_sold(player, entry)` (Jimmy's overnight payout from The Drop Box or a Quick Sell, spoiled fish included), the log adds 1 to that row's `sold`. A sale can only follow a landing, so it never makes an entry logged. Who is credited for a sale in a shared Drop Box is Economy's rule (systems index constraint D-13).

5. **A logged entry stays logged.** Nothing removes a landing, lowers a count or clears a row: not a sale, spoilage, a blackout, a capsize or a load. Only Delete or New Sesh on a save slot (Save/Load rules 2 and 4) empties a log, with the rest of that save.

6. **The log reports; other systems unlock.** It decides nothing about strains, ponds, areas, Lost Legends or cosmetics. It answers queries and emits events, and each owner decides what they unlock:
   - **Queries:** whether an entry is logged; the **logged set** of a pond (the ids logged there, which Bite Timing puts in every catch request: Fish Database rule "the logged set"); how many entries of a rarity in a pond are logged; whether a pond is **complete** (all its non-Lost-Legend entries, 9 per pond); whether an area is **complete** (every pond in it complete, 36 per area); the totals (Formula 1); and `has_reached(key)`, whether a milestone below has ever been emitted for this player.
   - **Events.** Each carries the player and the facts named here; the HUD, the phone and Cosmetics read the payload, never the log's rows.
     - Per landing: `entry_logged(player, entry, weight_lb, is_trophy)` on a first catch; `personal_best_set(player, entry, weight_lb, is_trophy, previous_best_lb)` on a heavier catch of a logged entry; `trophy_landed(player, entry, weight_lb)` for every trophy landed, which is how Cosmetics sees a trophy that is a first catch or does not beat the best.
     - Milestones: `rarity_completed(pond, rarity)` for the five fish rarities, Common to Legendary, only (a Lost Legend is the only entry of its rarity in its pond and is reported by `entry_logged`; it never emits `rarity_completed`); `pond_completed(pond)`; `area_completed(area)`, the event Lost Legends hears, because an area's four Lost Legends open when its 36 other fish are logged (brief, concept; this replaced waiting for all 288); and `log_completed(total)`, every entry of the loaded data logged.
     - Unc: `title_raised(step)` and `story_unlocked(story)` (rules 9 and 10).
   Pond and area completion never count Lost Legends, because those open only after them (brief).

   **Milestones fire once, and the log remembers that they did** (design review 2026-11-22). Each milestone has a key: `rarity:<pond>:<rarity>`, `pond:<pond>`, `area:<area>` and `log:<total>`, where `total` is the entry count of the loaded data when it was reached. A landing that completes a scope emits the milestone only if its key is not in the player's saved **milestone set**, and then adds the key. Keys use the Fish Database's ids, with rarity ids in lowercase (`rarity:<pond_id>:common`), as Strains & Unlock Chain reads them. A load also adds, silently, any key whose scope the rows already satisfy (Edge Cases: milestones catch up on every load). A key is never removed. So a load never repeats an event; an update that grows the data never takes one back; and `has_reached(key)` stays true when the live `complete(scope)` query later goes false. Owners who mean "has ever been complete" (Pond & Area Travel, Lost Legends, Strains) read `has_reached`. After an update adds entries, finishing the new ones emits the new scopes' milestones once each, and `log_completed` once more for the new total (owner decision 2026-11-22).

7. **Counting comes from the data.** Which entries a pond, a rarity or an area holds is read from the Fish Database at load, never stored here. A pond's completion is "all its non-Lost-Legend entries", not "9", so the MVP's one pond and a future pond with different counts both work. The numbers 9, 36 and 320 are what the full game's data gives, not constants of this system. (288 appears only as a default title step.)

8. **The host keeps every log in co-op.** The host's game applies every landing and sale to the right player's log, as it rolls every catch (Fish Database rule "the host makes every roll"). A fish landed by one player counts only for that player: a friend's catch never fills your log, and nothing is shared or merged (Pillar 5). Each player's log lives in their record in the host's save (Save/Load rules 12 to 14); a guest's own saves are never touched, so a guest's progress on a friend's pond stays in that friend's save (Save/Load rule 15).

**Unc** (Unc's screen, Ask Unc and the stories arrive with the Flip Phone, Vertical Slice; the title and the story unlocks are recorded from the MVP)

9. **Unc's title** (owner decision 2026-11-22). Unc calls the player by a title that rises with their total logged entries (Formula 2): a short ladder whose last step, at every entry logged, is "Top Fisherman in the USA", the game's goal (brief). It counts every logged entry, Lost Legends included (owner decision 2026-11-22, design review), so the step at 288 means 288 entries of any kind, not "every ordinary fish". It is cosmetic: nothing reads it to unlock anything. The title shown is the higher of Formula 2's step and the highest step this player has reached (Edge Cases: data update); `title_raised` is emitted, for the phone and the banner, only when that shown step rises, never when Formula 2's step climbs back to a step already reached (design review 2026-11-22, third). The step names are the writer's.

10. **Unc's stories** (owner decision 2026-11-22: a strain counts when it arrives). Each story in the content file names one trigger: a **strain arriving** for the first time in the player's Drop Box, in either form, flower or concentrate (Strains & Unlock Chain rule 2: a form is not a second strain) (Deliveries & Drop Box reports `item_received(player, item)` after the overnight), or an **entry being logged** (rule 3). The three tribute stories are Jack Herring (a strain), Jenny Kush Jig (a strain) and Les Anderson's King (a Lost Legend). The first time a trigger fires for a player, that story unlocks for them, is recorded in their log section, and emits `story_unlocked`; it never locks again. Stories unlock from the MVP on, though nothing can show them until the Flip Phone.

11. **Ask Unc** (owner decision 2026-11-22: mostly fitting tips). Pressing "Ask Unc" on Unc's screen gives one line. Most of the time it is a **tip** that fits what the player is missing right now; otherwise it is a random **quote** (Formula 3). The press arrives from the Flip Phone with the player's current pond, their highest unlocked strain tier there (Strains & Unlock Chain `highest_unlocked_tier(player, pond)`, 0 when none is: what the log has earned, not the strain being smoked; owner decision 2026-11-22, third review), whether the next pond's picture is bought (or that the pond has no next pond) and whether it is night (Day, Night & Sleep `is_night`), assembled by the phone as Bite Timing assembles a catch request, so this system reads no other system for it. Each tip in the content file names one condition from a fixed list this system owns:
    - `missing_in_tier`: the current pond has an entry still unlogged in a rarity the player's tier opens (Fish Database's fixed table of rarities per tier; a Lost Legend never counts);
    - `needs_next_strain`: every entry in every rarity the player's tier opens in the current pond is logged, and the pond has an unlogged entry in a higher rarity (Lost Legend excluded): the player is waiting for a better strain (Strains & Unlock Chain owns when it arrives);
    - `next_pond_picture`: the current pond is complete and the next pond's picture is not bought (false when the request says the current pond has no next pond, the last in its area);
    - `night`: the request says it is night.

    Tips with no condition true are not offered. A line is never the same as the one before it (the previous line is saved by its id; a saved id that the content file no longer has is ignored). The lines, each with a stable id, and their conditions are content (the writer's), not code.

12. **Unc's screen** (owner decision 2026-11-22: rarity plus "???"). The screen lists, by area and then by pond, every entry of every pond the player can reach (the phone passes which, from Pond & Area Travel). A logged row shows the short name (Fish Database), `caught`, `sold`, the best weight with a trophy mark if `best_trophy`, and, for a Lost Legend, its photo. An unlogged row shows its rarity and "???" in place of the name. A pond's Lost Legend row stays hidden until its area is complete (`has_reached` the area's key), then shows its rarity and "???" until it is landed; a logged Lost Legend row always shows. Ponds the player cannot reach yet show as locked. Above the list: Unc's title, the totals (Formula 1) and the "Ask Unc" button. Layout and art belong to the Flip Phone's UX spec.

### States and Transitions

| Thing | States | Transition | Trigger |
|---|---|---|---|
| A player's log | **Empty** → **In progress** ⇄ **Complete** | Empty → In progress; In progress → Complete; Complete → In progress | The first `entry_logged`; `log_completed`; a data update that adds entries (Edge Cases: the milestone set and the title are kept, nothing is taken back) |
| A row | **Unlogged** → **Logged** | One way only (rule 5) | The first `fish_landed` for that entry |
| A story | **Locked** → **Unlocked** | One way only | Its trigger, the first time (rule 10) |
| Unc's title | One step of the ladder | Only upward | The total logged reaches the next step's threshold (Formula 2) |

The log has no paused, saving or co-op state of its own: game time, saving and replication belong to Settings & Input, Save/Load and Multiplayer. A row's `caught`, `best_lb`, `best_trophy` and `first_day` change only inside the Logged state; `sold` can rise on an unlogged row (a sale credited for a fish this player never landed, Edge Cases: Selling).

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Fish Database & Spawn Tables (Approved) | Entry facts: pond, area, species, rarity, short name, whether it is a Lost Legend; the catch result inside `fish_landed` (entry, weight in lb, trophy flag); the fixed table of rarities each tier opens (for tip conditions) | Nothing (Fish Database never reads the log; Bite Timing carries the logged set) | Fish Database owns entries; this system owns the record |
| Reel-in Needle (Designed 2026-11-23) | `fish_landed(player, catch_result)`, also sent for junk, which this system ignores (rule 3; Reel-in Needle rule 8) | — | Reel-in Needle owns when a fish is landed; this system only hears it |
| Bite Timing (Designed) | — | The logged set of the current pond, read at FISH ON for each catch request (Bite Timing rule 7) | Bite Timing assembles the request |
| Economy (Approved 2026-11-23) | `fish_sold(player, entry)` for the overnight payout and Quick Sell, credited to the player who dropped the catch (Economy rule 8) | A player's `sold` count for an entry, read by Economy to price a repeat Legendary (its Formula 2) | Economy owns sales and who is credited |
| Deliveries & Drop Box (Designed 2026-11-23) | `item_received(player, item)` at the overnight's step 3, once for each item that arrives in the player's Drop Box (Deliveries & Drop Box rule 6; for story triggers; the log keeps only the first, rule 10) | — | Deliveries owns what arrives |
| Day, Night & Sleep (Approved) | `day_number` (for `first_day`); `is_night` reaches this system only inside the phone's Ask Unc request (rule 11) | — | Day, Night & Sleep owns the clock |
| Strains & Unlock Chain (Designed) | — (`highest_unlocked_tier` for Ask Unc arrives with the phone's request, rule 11) | `has_reached("rarity:<pond_id>:<rarity>")`; `rarity_completed`; `entry_logged` for a pond's Lost Legend (Straight Fire); whether an entry is logged; logged counts per pond and rarity; whether a pond has any logged entry (its catalogue) | Strains owns which strain unlocks when |
| Pond & Area Travel *(not designed)* | — (reachable ponds and the bought picture arrive with the phone's request, rules 11 and 12) | `pond_completed`, `area_completed` and the completion queries | Travel owns what goes on sale |
| Lost Legends *(not designed)* | — | `area_completed` (an area's four Lost Legends open when it is emitted); `has_reached`; whether a pond's Lost Legend is logged | Lost Legends owns when one can bite |
| Cosmetics *(not designed)* | — | Milestone events: `pond_completed`, `area_completed`, `trophy_landed`, `personal_best_set`, a Lost Legend's `entry_logged`, `title_raised` | Cosmetics owns which milestone gives what |
| Save/Load (Repack) (Approved) | The player section on load (rule 11 there: a missing section starts empty) | The player section: every non-empty row, unlocked stories, the milestone set, the highest title step reached, the last Ask Unc line's id | Save/Load owns the envelope; this system owns its section |
| Flip Phone & FishMail *(not designed)* | The "Ask Unc" press, with the player's current pond, highest unlocked tier, bought pictures (or no next pond), `is_night` and reachable ponds (provisional) | Unc's screen data (rule 12), the Ask Unc line, `story_unlocked`, `title_raised` | The phone owns the screen and notifications |
| HUD & Catch Banner (Designed 2026-11-23) | — | `entry_logged` (a first catch), `personal_best_set`, `trophy_landed` | The HUD decides whether the banner shows "NEW" or "PB" |
| Multiplayer *(not designed)* | Which player landed or sold (the host applies it, rule 8) | Each player's log to that player's machine, for their screen | Multiplayer owns the transport |

## Formulas

All `data file` values live in the fishing log's config resource and the content file, not in code. The `systems-designer` lens was applied in this conversation (lean mode runs it for Formulas); approved by the owner 2026-11-22.

### Formula 1: Logged totals and completion

The logged_count formula is defined as:

`logged_count(S) = |{ e ∈ S : caught(e) ≥ 1 }|`, and `complete(S) = (|S| > 0) and (logged_count(S) = |S|)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| S | set of entry ids | any scope | calculated (Fish Database data) | A scope: one pond's entries, one pond's entries of one rarity, one area's entries, every non-Lost-Legend entry, or every entry. Pond and area scopes leave out Lost Legends (rule 6) |
| caught(e) | int | 0 to 2,147,483,647 | calculated (rule 3) | How many of entry `e` this player has landed |
| \|S\| | int | 0+ | calculated (Fish Database data) | How many entries the scope holds |

**Output Range:** `logged_count` from 0 to `|S|` (0 to 320 for every entry in the full game; 0 to 10 in the MVP). `complete` is true or false. **An empty scope is never complete**, so a pond with no entries of some rarity can never emit `rarity_completed` for it.
**Example:** Lil' Puffin' Pond, Pumpkinseed and Yellow Perch landed, nothing else. The Commons scope has 3 entries, 2 logged: not complete. The pond scope (9 non-Lost-Legend entries): 2 of 9. Landing the Brown Bullhead makes the Commons complete and emits `rarity_completed(Lil' Puffin' Pond, Common)` once.
**Boundaries:** at 0 landings every count is 0 and nothing is complete; at every entry landed, every non-empty scope is complete. `caught` is never negative (rule 5).

### Formula 2: Unc's title step

The title_step formula is defined as:

`title_step = max { k : title_threshold[k] ≤ logged_count(every entry) }`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| title_threshold | list of int | starts at 0, strictly rising, ends with `all` | data file, default `[0, 9, 36, 72, 144, 216, 288, all]` | Entries logged to reach each step; a step's number is its index in this configured list (0 to 7 by default). `all` is resolved at load to the data's total number of entries, so the last step is exactly a complete log |
| logged_count(every entry) | int | 0 to the data's total | Formula 1 | The player's total logged entries, Lost Legends included |

**Output Range:** a step index from 0 to the configured list's last index (7 by default). A threshold at or above the loaded data's total, other than `all`, is skipped at load: its step can never be reached, but **no step is renumbered**, so the last step is always `all` and a saved step names the same title whatever the data's size (owner decision 2026-11-22, second review). The MVP's one pond (10 entries) reaches steps 0, 1 and 7 (thresholds 0, 9 and 10). The load check, run on the configured list before `all` is resolved, refuses a list that does not start at 0, does not rise strictly, does not end with `all`, or has fewer than two steps, and names the problem.
**Example:** the full game, 40 entries logged: thresholds 0, 9 and 36 are met, 72 is not, so the step is 2 (one area's worth). Landing the 72nd entry raises it to 3 and emits `title_raised` once.
**Why these steps:** the first two land on milestones the player already feels (a pond, then an area); the gaps widen so the title keeps moving through the long middle of the game; 288 is the brief's "288 fish" count, a milestone near the end of the ordinary fish; Lost Legends count toward the total and open per area, so 288 logged entries may include some of them and the step does not mean every ordinary fish is logged; the last step needs all of them and is the brief's goal. The step names are the writer's (Open Questions).

### Formula 3: Ask Unc's line

The ask_unc_line formula is defined as:

`line = pick(T', v) if (u < tip_chance and T' ≠ ∅) else pick(Q', v)`, where `T' = { t ∈ tips : condition(t) true } − {previous}`, `Q' = quotes − {previous}`, and `pick(L, v)` is the line at index `floor(v × |L|)` of `L`, in content-file order (index 0 first)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| u | float | 0 to under 1 | calculated (random source, passed in so tests can fix it) | The first draw of a press: tip or quote |
| v | float | 0 to under 1 | calculated (the same random source) | The second draw of a press: which line of the chosen list |
| tip_chance | float | 0–1 | data file, default 0.7 | How often a fitting tip is preferred to a quote (owner decision 2026-11-22: mostly fitting tips) |
| tips, quotes | lists of lines | 1+ each | content file | Unc's lines; each tip names one condition (rule 11) |
| previous | line id or none | — | calculated (saved by id in the player section) | The last line given, never repeated next |

**Output Range:** one line. **Draws:** every press takes `u`, then `v`, from the random source in that order, even when only one line is possible, so a test can fix both and predict the line (as Fish Database fixes its draw order). If `Q'` is empty too (the only quote is the previous line and no tip fits), the previous line may repeat: a repeat is better than no answer. At `tip_chance` 0 Unc gives only quotes; at 1, a tip whenever one fits.
**Example:** night, and the current pond has an Uncommon the player's tier opens that is still unlogged: two tips are offered. At `tip_chance` 0.7, with a quote as the previous line, each tip comes up 35% of the time and some quote 30%; had one of the tips been the previous line, the other tip would come up 70%.

### Formula 4: Personal best

The new_best formula is defined as:

`new_best = (caught_before = 0) or (weight_lb > best_lb)`, and `personal_best_set` is emitted when `caught_before ≥ 1 and weight_lb > best_lb`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| caught_before | int | 0+ | calculated | `caught` before this landing |
| weight_lb | float | the entry's weight range | calculated (Fish Database catch result) | This catch's weight in pounds |
| best_lb | float | the entry's weight range | calculated (saved) | The heaviest one landed so far |

**Output Range:** true or false. A tie keeps the earlier catch, and its trophy flag, as the best. A first catch is always the best but emits only `entry_logged`, so the banner can say "NEW" and never "PB" for it.
**Example:** best 1.1 lb Yellow Perch (range 0.3–1.4 lb); a 1.1 lb catch changes nothing; a 1.38 lb catch (a trophy: the top 5% of the range starts at 1.345 lb) sets `best_lb` 1.38, `best_trophy` true and emits `personal_best_set` and `trophy_landed`; a later 1.36 lb trophy emits only `trophy_landed`, because `trophy_landed` does not depend on the best.

**Feedback loops:** none of these formulas is a positive loop. The log feeds the Fish Database's catch-up rule (`new_entry_bias`, its Formula 2) through the logged set, which favours what the player still lacks and so damps progress rather than snowballing it.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**Landing and losing**

- **If a fish is landed during the midnight grace** (Day, Night & Sleep rule 6): it is landed, so it is logged now. It spoils overnight like any fish outside The Drop Box; the log keeps it.
- **If a catch is cut off by the midnight drift-off, a capsize, or the grace running out**: it was never landed, so nothing changes in the log (rule 3).
- **If the same Lost Legend is landed a second time** (Fish Database edge case: Lost Legend due raised again): `caught` goes up by 1, and if it is heavier than the best, `best_lb` is recorded and `personal_best_set` is emitted, as for any entry (rule 3, Formula 4; owner decision 2026-11-22, second review). Nothing else is emitted again: no `entry_logged`, no `story_unlocked`, and never `trophy_landed`.
- **If `fish_landed` names an entry id that is not in the loaded data**: it is ignored, a warning names the id, and play continues.
- **If junk is landed**: nothing changes; junk has no rows.

**Order of events**

- **If one landing completes several things at once** (the last Common of the last pond in an area): the events are emitted in this fixed order, each at most once: `entry_logged` or `personal_best_set` (never both), `trophy_landed`, `rarity_completed`, `pond_completed`, `area_completed`, `log_completed`, `title_raised`, `story_unlocked`. Listeners can rely on the order.
- **If two players land the same entry at the same instant in co-op**: each landing goes to its own player's log; neither affects the other (rule 8).

**Selling**

- **If `fish_sold` arrives for an entry this player has never landed** (a fish another player put in a shared Drop Box, if Economy credits the seller that way; constraint D-13): `sold` still goes up by 1 and the entry stays unlogged. `sold` may then exceed `caught`; the screen shows both as they are.
- **If a Lost Legend is reported sold**: it cannot be (it is never sold, brief); the report is ignored with a warning.

**Data and saves**

- **If an update adds entries** (a new pond or area): their rows start empty. A log that was complete is no longer complete (the live `complete(scope)` queries go false), but the milestone set keeps every key it holds: events already emitted are not taken back or repeated, `has_reached` stays true, and nothing already unlocked is taken back (each owner's rule). Finishing the new entries emits the new scopes' milestones once each and `log_completed` for the new total once more (rule 6). Unc's title never goes down: the title shown is the higher of Formula 2's step and the highest step this player has reached, which is saved as its index in the configured list (Formula 2), so it keeps its name when the data grows.
- **If a saved row names an entry the data no longer has**: the row is kept as written (Save/Load rule 11) but counts toward nothing, and Unc's screen does not show it.
- **If a save has no Fishing Log section** (made before this system, or a guest record from before it): the log starts empty (Save/Load rule 11).
- **On every load, milestones catch up silently** (owner decision 2026-11-22, third review): every milestone the rows already satisfy whose key is not in the set is added silently, with no events, so nothing fires late. This covers a section written before the set existed and a data update that removes or moves entries so a scope is complete with no landing; without it such a pond or area would never be `has_reached`, and what Pond & Area Travel, Lost Legends and Strains open from it would stay shut.
- **On every load, the title and the entry-triggered stories catch up silently** (design review 2026-11-22): if the rows meet a higher title step than the saved one, or a story's trigger entry is logged but the story is still locked (a save from before the title was saved, or a content update that adds a story), the step is raised and the story unlocked on load, with no `title_raised` and no `story_unlocked`, as milestones are back-filled. A strain-triggered story cannot be back-filled, because the log does not keep what has arrived; it unlocks at that strain's next arrival (Deliveries reports every arrival).
- **If a Lost Legend is landed before its area is complete** (a debug toggle, as the brief's vertical slice uses for the Silver Trout): it is logged like any landing, its row shows (rule 12), and no milestone changes.
- **If the game closes without a save after a landing**: that landing is lost with the rest of the unsaved day (Save/Load rule 5). Unlocks that other systems granted from it are lost the same way, because they are saved in the same envelope.
- **If a count reaches the integer limit**: it stays there. No real play gets near it.

**Content**

- **If a story names a trigger strain or entry that is not in the data, or a tip names a condition not on rule 11's list, or there is no quote at all**: the load check refuses the content and names the line, as the Fish Database's checks do (its rule 4), so a story can never be locked forever by a typo.
- **If a tip's condition becomes false between the press and the line showing**: the line chosen at the press is shown; conditions are read once per press.

**Co-op**

- **If a guest leaves in the middle of a session**: their log is copied with their record (Save/Load rule 16); landings already made stay logged.
- **If a guest lands a fish on a friend's pond**: it fills the guest's log in the friend's save only. The guest's own saves never change (Save/Load rule 15), so the same fish must be landed again in the guest's own game to count there.
- **If a guest's record is removed by `guest_record_cap`** (Save/Load rule 18): their log on that save goes with it; if they join again, they start with an empty log there (Save/Load rule 13).

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`, Approved) | Hard | Entry facts (pond, area, species, rarity, short name, Lost Legend or not, weight range); the catch result's entry, weight and trophy flag; the fixed table of rarities each tier opens (tip conditions) | There are no rows and nothing to count |
| Save/Load (Repack) (`design/gdd/save-load.md`, Approved) | Hard (as Save/Load's own table lists every stateful system) | Registers the player section (Save/Load rule 9); creates it empty for a new game or a guest's first join (rules 11, 13) | At MVP, where Save/Load is not built yet, the log lives for the session only |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Soft | `day_number` for `first_day`; `is_night` arrives inside the phone's Ask Unc request (rule 11), not read here | `first_day` is 0 and the night tips never fit |
| Multiplayer (Alpha, not designed) | Soft | Which player landed or sold; sending each log to its player's machine | Solo: one log |

**Event sources (not dependencies).** Reel-in Needle (`fish_landed`), Economy (`fish_sold`) and Deliveries & Drop Box (`item_received`) announce events this system hears. It reads nothing else from them, which is how the systems index cuts the Strains → Fishing Log → Reel-in Needle → Bite Timing → Strains loop (index, Circular Dependencies). Without an event source, its counter simply never moves: without Reel-in Needle nothing is ever logged, which is why the MVP needs it, but the log's rules do not change.

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Bite Timing (MVP, Designed 2026-11-23) | Hard | The logged set of the current pond, put in every catch request (Fish Database Formulas 1 and 2 read it) |
| Strains & Unlock Chain (MVP, Designed) | Hard | `has_reached` the rarity keys; `rarity_completed`; a Lost Legend's `entry_logged` and whether it is logged; logged counts per pond and rarity; whether a pond has any logged entry |
| Pond & Area Travel (Alpha, not designed) | Hard | `pond_completed`, `area_completed` and the completion queries |
| Lost Legends (Alpha, not designed) | Hard | `area_completed` (or `has_reached` the area's key): an area's four Lost Legends open at its 36; whether each pond's Lost Legend is logged |
| Cosmetics (Full Vision, not designed) | Hard | Milestone events: `pond_completed`, `area_completed`, `trophy_landed`, `personal_best_set`, a Lost Legend's `entry_logged`, `title_raised` |
| Flip Phone & FishMail (Vertical Slice, not designed) | Hard for Unc's contact | Unc's screen data, the Ask Unc line, `story_unlocked`, `title_raised` |
| HUD & Catch Banner (MVP, Designed 2026-11-23) | Soft | `entry_logged` and `personal_best_set`, if the banner marks "NEW" or "PB" |

**Not a dependency:** Gear & Item Database (gear never changes what is logged), Economy's prices (the log counts sales, it does not price them), Chill Meter & Smoking, Player Controller, Interaction (E), Settings & Input, Retro Rendering.

**Bidirectional check** (2026-11-22):
- Fish Database lists Fishing Log & Unc as a hard dependent ("Entry and species facts for its 320 rows; the definition of 'an entry'") and says it never writes to the log. This matches, and its Cross-References row for "already logged" entries now reads Designed (2026-11-22).
- Save/Load lists Fishing Log & Unc among the systems that register a player section, and rule 13 starts a guest with an empty fishing log. This matches.
- Strains & Unlock Chain (Designed 2026-11-22) lists this system as a Hard upstream with `has_reached`, `rarity_completed`, `entry_logged`, the per-rarity counts and the logged queries. This matches the rows above; its question on which tier Ask Unc wants is answered by rule 11 (`highest_unlocked_tier`), and its Open Questions should be closed to say so.
- Day, Night & Sleep (re-approved 2026-11-22) lists Fishing Log & Unc as a soft dependent (`day_number`; `is_night` in the phone's Ask Unc request, added 2026-11-22). This matches.
- The systems index row 16 now lists Fish Database & Spawn Tables, Save/Load (Repack) and Day, Night & Sleep (soft). Rows 13, 14, 15 and 23 already list Fishing Log & Unc; row 9 (Bite Timing) lists it since 2026-11-23; row 26 (HUD) does not, and should when that GDD is written.
- The brief (Lost Legends, `[DECIDED]`), the concept (l.131), the systems index (l.40) and the registry note on `non_legend_entries_per_pond` all say an area's Lost Legends open at its 36; this GDD now agrees with them.

## Visual/Audio Requirements

This system draws nothing and plays nothing; it emits events that the phone, the HUD and Audio turn into presentation.

| Event | Suggested presentation (owner of the look) |
|---|---|
| `entry_logged` | A "NEW" mark on the catch banner (HUD & Catch Banner) and a short log jingle (Audio) |
| `personal_best_set` | A "PB" mark on the banner (HUD) |
| `trophy_landed` | Nothing from this system; the HUD may mark the banner and Cosmetics may count it |
| `rarity_completed`, `pond_completed`, `area_completed` | A text from Unc on the flip phone in the Vertical Slice (Flip Phone & FishMail); at MVP, a banner line (HUD) |
| `story_unlocked`, `title_raised` | A phone notification from Unc (Flip Phone); in the MVP, nothing is shown |

Unc's screen follows the art bible's chunky UI style and the 2008 flip-phone frame (brief): one short name per row, "???" rows in the UI palette's muted text colour, a trophy mark beside a trophy best, and Lost Legends as a small photo. Unc's voiced lines, if any, belong to Audio and the writer.

## Game Feel

The log should feel like a page filling in, never a checklist nagging. A first catch is a small, warm beat ("NEW"), not a fanfare; finishing a pond is the bigger one, because that is when something opens. Unc's tips should read like an old relative who has seen it all ("Them Uncommons won't bite on nothin' but Reggie, kid"), and they always point at something the player can do next (a fish still missing, or the strain that opens the next rarity once the log has earned it), never at a fish their tier and log do not yet reach. Nothing here can make the player feel they lost progress: rows only fill (rule 5), and the title only rises.

**Playtest questions:** does a "NEW" mark on the banner make players chase the missing row (the catch-up rule makes it come sooner)? Is "Ask Unc" pressed more than once a session? Does the title's long middle (36 to 144) feel like progress?

## Tuning Knobs

All values are data (the log's config resource and content file), never code. Pond, rarity and area counts come from the Fish Database, so they are not knobs here.

| Knob | Default | Safe range | Affects |
|---|---|---|---|
| `tip_chance` | 0.7 | 0–1 | How often Unc gives a fitting tip rather than a quote (Formula 3). At 0 he only quotes; at 1 he gives a tip whenever one fits. Too high makes him a checklist (Game Feel) |
| `title_threshold` | `[0, 9, 36, 72, 144, 216, 288, all]` | Starts at 0, strictly rising, ends with `all`, at least 2 steps (the load check refuses anything else) | How fast Unc's title rises (Formula 2); cosmetic only. Saved steps are indexes into this list, so after release a change to its length or order needs a Save/Load upgrade step (Save/Load rule 11); changing a threshold's value does not |
| Count display cap | 9,999 | 999–99,999 | Where the screen switches to "9,999+" (UI Requirements) |

Content knobs (Unc's quotes, tips and stories, and the title step names) are the writer's and live in the content file (Open Questions 1 to 3).

## UI Requirements

Unc's screen lives in the Flip Phone (Vertical Slice) and needs a UX spec (`/ux-design`) before it is built: the area and pond grouping, "???" rows, totals, title, "Ask Unc", the stories list, and how it scrolls on a gamepad and at UI scale 150% (Settings & Input). Counts display as written up to 9,999 and as "9,999+" beyond. In the MVP there is no log screen: a debug readout of the record (rows, totals, events) stands in for testing.

## Cross-References

| Document | Section | What this GDD uses |
|---|---|---|
| Game brief (`design/game-brief.md`) | Flip Phone contacts (John / Unc); Progression; Lost Legends; Goal | Caught and sold counts, Ask Unc, Unc's stories, Lost Legends as trophy photos (an area's four open when its 36 others are caught, `[DECIDED]`), the 320-entry goal, the unlock chain |
| Game concept (`design/gdd/game-concept.md`) | Core Fantasy; Pillars 1, 3, 5; Core Loop; area unlocks and Lost Legends per area (l.131); MVP Definition | "Quietly hooked on filling the log"; the log unlocks a strain (Pillar 1 design test); real names; each player's own progress; MVP is the record only |
| Content file (`design/catch-n-burn/content-areas-fish-strains.md`) | Unc's stories (draft v0.1); tribute names | The three stories and their triggers (Jack Herring, Jenny Kush Jig, Les Anderson's King) |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | Data model (pond entry); "the logged set"; Formulas 1 and 2 (`new_entry_bias`, missing term); rule 7 (trophy); co-op (each player's own inputs) | What a row is; what Bite Timing passes; trophy flag; per-player logs |
| Save/Load (Repack) (`design/gdd/save-load.md`) | Rules 9, 11, 12–16 | The player section; a missing section starts empty; guest records in the host's save |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rule 3 (`day_number`, `is_night`); rule 6 (midnight grace) | `first_day`; a night tip; a fish landed in the grace is logged |
| Systems index (`design/gdd/systems-index.md`) | Row 16; Circular Dependencies; Constraints from the Cross-GDD Review | The log owns the caught record; the needle's event cuts the loop; the "top fisherman" title |

## Acceptance Criteria

Checked against the `qa-lead` lens in this conversation (lean mode runs it for Acceptance Criteria). Story types: **Logic** needs an automated unit test in `tests/unit/fishing-log/`; **Integration** needs an integration test or a documented playtest; **UI** needs retained screenshots in `production/qa/evidence/`; **Check** is a scripted inspection. Fixtures: the MVP pond data (Lil' Puffin' Pond, 3 Common, 2 Uncommon, 2 Rare, 1 Epic, 1 Legendary, 1 Lost Legend) and a fixture area of 4 such ponds; events are recorded by a test listener; the random source is injected.

**The record**

- **AC-1** (Logic, rules 1, 2) — **GIVEN** a new game on the MVP data, **WHEN** the log loads, **THEN** it has exactly 10 rows, every `caught` and `sold` is 0, every `best_lb` is unset and `logged_count(every entry)` is 0.
- **AC-2** (Logic, rule 3, Formula 4) — **GIVEN** an empty log on day 3, **WHEN** `fish_landed` reports a 1.2 lb Yellow Perch, **THEN** its row has `caught` 1, `best_lb` 1.2, `first_day` 3, and exactly one `entry_logged` (Yellow Perch, 1.2 lb, not a trophy) was emitted, with no `personal_best_set` and no `trophy_landed`.
- **AC-3** (Logic, rule 3, Formula 4, boundary) — **GIVEN** a Yellow Perch row (range 0.3–1.4 lb) with `best_lb` 1.1, **WHEN** a 1.1 lb Yellow Perch is landed, **THEN** `caught` rises by 1, `best_lb` stays 1.1 with its original trophy flag, and no event is emitted; **WHEN** a 1.38 lb trophy Yellow Perch is landed, **THEN** `best_lb` is 1.38, `best_trophy` is true, and one `personal_best_set` and one `trophy_landed` are emitted.
- **AC-4** (Logic, rule 3) — **GIVEN** an empty log, **WHEN** a bite, an escape, a tangle loss and a junk catch are each reported (no `fish_landed` for a fish), **THEN** every row is unchanged and no event is emitted.
- **AC-5** (Logic, rule 3) — **GIVEN** an empty log, **WHEN** the pond's Lost Legend is landed, **THEN** its row is logged with `caught` 1 and `best_trophy` false, and `entry_logged` is emitted but no `rarity_completed` and no `trophy_landed`; **WHEN** it is landed again at a weight no heavier than the first, **THEN** `caught` is 2 and no event is emitted; **WHEN** it is landed a third time heavier than its best, **THEN** `caught` is 3, `best_lb` is the new weight with `best_trophy` false, and only `personal_best_set` is emitted.
- **AC-6** (Logic, rule 4) — **GIVEN** a Pumpkinseed row with `caught` 2, **WHEN** `fish_sold` is reported twice for it, **THEN** `sold` is 2 and `caught` is still 2; **GIVEN** a Brown Bullhead row with `caught` 0, **WHEN** `fish_sold` is reported for it, **THEN** `sold` is 1 and it is still unlogged.
- **AC-7** (Logic, rule 5) — **GIVEN** a log with 4 logged rows, **WHEN** a sale, a spoilage overnight, a blackout `place` and a capsize are applied, **THEN** every `caught` and every logged state is unchanged.

**Reporting and completion**

- **AC-8** (Logic, rule 6, Formula 1) — **GIVEN** Pumpkinseed and Yellow Perch logged, **WHEN** the Brown Bullhead is landed, **THEN** `rarity_completed(Lil' Puffin' Pond, Common)` is emitted exactly once, the Common count reads 3 of 3 and the pond reads 3 of 9; **WHEN** another Brown Bullhead is landed, **THEN** no `rarity_completed` is emitted.
- **AC-9** (Logic, rule 6, Formula 1, boundary) — **GIVEN** a stub data source handed straight to the log (it bypasses Fish Database rule 1, which makes such a pond impossible in real data) with one pond and no Epic entry, **WHEN** every one of its other entries is landed, **THEN** no `rarity_completed` for Epic is ever emitted and `complete(Epic scope)` is false.
- **AC-10** (Logic, rules 6, 7) — **GIVEN** all 9 non-Lost-Legend entries of the pond logged and the Lost Legend not, **THEN** `pond_completed` has been emitted once; **GIVEN** the Lost Legend logged and one Common not, **THEN** `pond_completed` has not been emitted.
- **AC-11** (Logic, rule 6, edge case: order) — **GIVEN** the fixture data (one area of 4 ponds, 40 entries; reachable steps 0, 1, 2 and 7, at thresholds 0, 9, 36 and 40) with every non-Lost-Legend entry logged except the last pond's last Common and no Lost Legend logged, **WHEN** that Common is landed, **THEN** the listener records, in this order, each once: `entry_logged`, `rarity_completed` (Common), `pond_completed`, `area_completed`, `title_raised` (the 36th entry crosses a threshold); no `log_completed` is emitted. **WHEN** the four Lost Legends are then landed, **THEN** each emits `entry_logged`, and the fourth also emits `log_completed(40)` then `title_raised`; none emits `rarity_completed`.
- **AC-12** (Logic, rule 6, rule 12) — **GIVEN** the MVP data (one pond, which is its whole area) with 8 of the 9 other entries logged and the Lost Legend not, **WHEN** the 9th is landed, **THEN** `area_completed` is emitted once, `has_reached` the area's key is true, Unc's screen data includes the Lost Legend row (rarity and "???"), and `log_completed` has not been emitted; **WHEN** the Lost Legend is landed, **THEN** `log_completed(10)` is emitted once.
- **AC-13** (Integration, rule 6, Fish Database Formula 2) — **GIVEN** Pumpkinseed logged at Lil' Puffin' Pond, **WHEN** Bite Timing (or its stub) builds a catch request, **THEN** the request's logged set is exactly {Pumpkinseed's id}, and Fish Database AC-20's shares hold for 100,000 sober catches.

**Title, stories and Ask Unc**

- **AC-14** (Logic, rule 9, Formula 2) — **GIVEN** the full-game thresholds `[0, 9, 36, 72, 144, 216, 288, all]` and full-game data, **THEN** the step is 0 at 0 logged, 1 at 9, 1 at 35, 2 at 36 and 7 at 320; **GIVEN** the MVP data, **THEN** the reachable steps are 0, 1 and 7 (thresholds 0, 9 and 10), and landing the 10th entry raises the step from 1 to 7.
- **AC-15** (Logic, Formula 2, load check) — **GIVEN** a threshold list `[5, 9, all]`, `[0, 9, 9, all]`, `[0, 9, 36]` or `[0]`, **WHEN** the config loads, **THEN** each is refused with a message naming the problem.
- **AC-16** (Logic, rule 9, edge case: data update) — **GIVEN** a player at the last step with every entry of a 10-entry fixture logged, **WHEN** the data grows to 20 entries, **THEN** the title shown is still the last step reached, `log_completed` and `title_raised` are not emitted again, and `has_reached` the 10-entry log's key is still true; **WHEN** the 10 new entries are all landed, **THEN** `log_completed(20)` is emitted once and `title_raised` is not (the shown step was already the last).
- **AC-17** (Logic, rule 10) — **GIVEN** the content file's three stories, **WHEN** `item_received` reports Jack Herring for the first time, **THEN** that story unlocks and `story_unlocked` is emitted once; **WHEN** it arrives again, **THEN** nothing is emitted; **WHEN** Les Anderson's King is landed, **THEN** its story unlocks.
- **AC-18** (Logic, rule 10, edge case: content) — **GIVEN** a story whose trigger names a strain not in the data, or a tip with an unknown condition, or no quotes, **WHEN** the content loads, **THEN** it is refused with a message naming the line.
- **AC-19** (Logic, rule 11, Formula 3) — **GIVEN** an injected random source, `tip_chance` 0.7, two tips whose conditions are true and four quotes, **WHEN** Ask Unc is pressed 10,000 times, **THEN** tips are between 68% and 72% of lines, no line ever equals the one before it, and a tip whose condition is false never appears. **GIVEN** a fixed random source returning `u` 0.5 and `v` 0 (Formula 3's two draws), **THEN** the first fitting tip in content order is given.
- **AC-20** (Logic, Formula 3, boundary) — **GIVEN** `tip_chance` 0, **THEN** 1,000 presses give only quotes; **GIVEN** `tip_chance` 1 and one fitting tip, **THEN** every press alternates between that tip and a quote; **GIVEN** one quote, no fitting tip and that quote as the previous line, **THEN** the quote is given again; **GIVEN** a saved previous line id the content file no longer has, **THEN** no line is excluded and no error is raised.

**Co-op, saves and screen**

- **AC-21** (Integration, rule 8; cannot run until Multiplayer exists) — **GIVEN** a host and a guest with empty logs, **WHEN** the guest lands a Yellow Perch, **THEN** only the guest's row is logged and the host's log is unchanged; **WHEN** both land a Pumpkinseed in the same step, **THEN** each log has its own row logged once.
- **AC-22** (Integration, Save/Load rules 9, 11) — **GIVEN** a log with 5 logged rows, one story unlocked, title step 1, a previous Ask Unc line and a milestone set holding a completed rarity and pond, **WHEN** it is saved and loaded, **THEN** every row, the story, the step, the previous line and the milestone set are identical and no milestone event is emitted on load; **GIVEN** a section with rows but no milestone set, **WHEN** it loads, **THEN** the milestones the rows satisfy are added silently, with no events; **GIVEN** a section with a milestone set and a data update that removes the one unlogged Common of a pond whose other entries are logged, **WHEN** it loads, **THEN** `has_reached` that pond's key is true and no `pond_completed` is emitted; **GIVEN** a save with no Fishing Log section, **WHEN** it loads, **THEN** the log is empty and play continues.
- **AC-23** (Logic, edge case) — **GIVEN** a saved row for an entry id not in the data and a `fish_landed` for an unknown id, **WHEN** the log loads and the event arrives, **THEN** the row is kept but counted nowhere, the event changes nothing, and one warning names each id.
- **AC-24** (UI, rule 12; Vertical Slice) — **GIVEN** a player with 3 of 9 entries logged at Lil' Puffin' Pond and the Lost Legend unlogged, **WHEN** Unc's screen opens, **THEN** 3 rows show short names, counts and best weights, 6 rows show their rarity and "???", no Lost Legend row is shown, and the title and totals read as Formulas 1 and 2 say; **WHEN** the area is then complete, **THEN** the Lost Legend row appears with its rarity and "???". Screenshots retained.
- **AC-25** (Check, performance) — **GIVEN** full-game data and a log with every entry logged and every milestone reached, **WHEN** 1,000 landings are applied on min-spec hardware (platform decision 2026-12-14), **THEN** no landing takes longer than 0.5 ms, and the saved player section's size is measured and recorded with the save format in use. The gate is under 10 KB (provisional: half of Save/Load's 20 KB player-record budget); it is advisory until Open Question 4 settles the format, because as text a row alone is about 70 bytes (about 22 KB for 320 rows) before the milestone keys.
- **AC-26** (Logic, rule 6, milestones) — **GIVEN** a log whose first Common of Lil' Puffin' Pond is completed, saved and loaded, **WHEN** another Common is landed, **THEN** no `rarity_completed` is repeated; **GIVEN** the 10-entry fixture log complete (`log:10` reached), **WHEN** the data grows to 20 entries and a new pond's entries are logged, **THEN** the new pond's milestones fire once each, `has_reached` for the old pond and `log:10` stays true, and `complete` queries for the old log read false only while entries are missing.
- **AC-27** (Logic, rule 3, `trophy_landed`) — **GIVEN** an empty log, **WHEN** a 1.38 lb Yellow Perch (a trophy) is landed as the first catch, **THEN** `entry_logged` then `trophy_landed` are emitted and no `personal_best_set`; **WHEN** a lighter 1.36 lb trophy is landed, **THEN** only `trophy_landed` is emitted; **WHEN** a non-trophy catch or the Lost Legend is landed, **THEN** no `trophy_landed` is emitted.
- **AC-28** (Logic, edge case: load catch-up) — **GIVEN** a saved section whose rows meet title step 2 but whose saved step is 1, and Les Anderson's King logged with its story locked, **WHEN** it loads, **THEN** the title step is 2 and the story is unlocked, and no `title_raised` or `story_unlocked` is emitted; **GIVEN** the default thresholds and a data update from 10 to 40 entries, **WHEN** a player whose saved step is 7 loads, **THEN** the title shown is still step 7's.

**Gaps found by the `qa-lead` lens** (put to the owner, not fixed by design changes):
- Rule 11's tip *conditions* need their own Logic test each once the Flip Phone's request shape is designed (each needs a fixture for pond, tier and bought picture).
- The Game Feel playtest questions (does "NEW" make players chase rows; is Ask Unc pressed more than once) are playtest checks, not automated ones.
- AC-13, AC-17 and AC-21 depend on stubs until Bite Timing, Deliveries & Drop Box and Multiplayer exist.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Title step names.** Formula 2 has eight steps; only the last ("Top Fisherman in the USA", brief) is named. | Writer | With the Flip Phone's UX spec (Vertical Slice) |
| 2 | **Ask Unc's lines.** The quotes, the tips and which of rule 11's conditions each tip uses; and the exact shape of the phone's request (current pond, tier, bought picture or no next pond, `is_night`, reachable ponds); and whether a tip should point at the next area's ticket (no condition covers it). | Writer; Flip Phone & FishMail | Flip Phone design (Vertical Slice) |
| 3 | **Unc's stories are drafts.** The content file says to verify every fact before shipping. | Writer; owner | Before the Vertical Slice |
| 4 | ~~**Size of the log in a save.**~~ **Closed 2026-12-16 by ADR-0008:** the log's player section has a 10 KB budget inside the 20 KB record and uses a compact row shape (arrays of short ids and ints, about 30 bytes a row); a CI fill test checks it, and AC-25's 10 KB gate stands. *Original question:* Save/Load gives each player record 20 KB, "a 320-entry log plus inventory". AC-25 assumes the log takes at most half (10 KB), but as text a row is about 70 bytes (about 22 KB for 320 rows) and the milestone keys add a few KB more, so the log alone may exceed that and the whole record. Save/Load's format decision (its Open Question 4: text or binary) and Fish Database's stable ids (short ids) settle it; otherwise the log's share of the record must grow. Save/Load and Inventory & Storage should confirm the split. | Save/Load; Inventory & Storage | When Inventory & Storage is designed |
| 5 | **A guest's catches count only in the host's save.** Save/Load rule 15 keeps a guest's own saves untouched, so fish logged on a friend's pond do not appear in the guest's own game. Is that the intended co-op feel (Pillar 5), or should a guest's own log also learn what they landed elsewhere? | Owner; Multiplayer | Multiplayer design (Alpha) |
| 6 | ~~**Who is credited for a sale from a shared Drop Box** (rule 4; systems index constraint D-13).~~ **Closed 2026-11-23 (Economy rule 8, owner decision):** the player who dropped the catch is paid and credited. | Economy; Deliveries & Drop Box | Closed |
| 7 | **"NEW" and "PB" on the catch banner.** This system emits the events; whether the banner uses them is the HUD's call. **Answered 2026-11-23** (HUD & Catch Banner rules 11 and 12): the banner carries NEW, PB and TROPHY tags; milestones are one-line banners at the MVP. | HUD & Catch Banner | Closed |
