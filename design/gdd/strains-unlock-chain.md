# Strains & Unlock Chain

> **Status**: Approved — first `/design-review` 2026-11-22, lean, 0 blockers; 6 recommended items, 4 applied after approval, not re-reviewed (the milestone event is the unlock, `strain_unlocked` only on Locked to Unlocked, the silent load back-fill in Edge Cases and AC-10, AC-4 names the Chill states), plus nits and a Tuning Knobs table. Not applied (owner's choice): closing Open Question 1 (Fishing Log rule 11 now passes `highest_unlocked_tier`) and marking the approval bookkeeping as done (Open Question 6)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean review)
> **Last Updated**: 2026-11-22
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 1 (The High Is the Progression); Pillar 2 (Chill First, Never Punishing); Pillar 3 (Real Fish, Real Places, Pun Names); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Strains & Unlock Chain owns the four strains of every pond (Reggie, Home Grown, Top Shelf, Straight Fire), when each one unlocks from the player's Fishing Log, what The Guy shows of them, and the effective tier that tells Bite Timing which rarities can bite. It exists so that the player's fishing record, never money or gear, opens rarer fish (Pillar 1), and so the next strain always feels one finished rarity away. Read it for anything about which strain is unlocked, buyable or in effect, or how a tier is decided.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Fishing Log & Unc (hard); Fish Database & Spawn Tables (hard)`

## Overview

Strains & Unlock Chain is the rule that turns the Fishing Log into reach. Every pond has four strains, one per tier (Reggie, Home Grown, Top Shelf and Straight Fire), and the strain the player is under decides which rarities can bite there (Fish Database & Spawn Tables). This system owns the strains themselves (each one's identity, pond and tier), when each one unlocks, what The Guy shows of them, and the one number Bite Timing needs from them, the effective tier. Unlocking is earned and never bought: Reggie when the pond's Commons are logged, Home Grown with its Uncommons, Top Shelf with its Rares, and Straight Fire when the pond's Lost Legend is photographed. An unlocked strain can be bought from The Guy; money only restocks it (Pillar 1). The player meets it as a new name appearing at The Guy the moment a rarity is finished, and as the difference between a sober cast and one under the pond's own strain. Nothing here can cost the player progress: an unlock is read from the log and never goes away, and a player with no grams and no cash can always fish sober for Commons (Pillar 2). Every player's unlocks are their own (Pillar 5). It does not own how strong a strain is (Chill Meter & Smoking), what it costs (Economy), what each tier lets bite (Fish Database), or how the next pond and area open (Pond & Area Travel).

## Detailed Design

*Specialist lens: `game-designer`'s supporting roles for a Progression system (`systems-designer`, `economy-designer`) were not consulted. Lean mode. Review manually before production.*

Four design decisions were made by the owner on 2026-11-22 and are marked in the rules: concentrate is a form of each strain, a strain from another pond is fully sober, unlocks are derived from the log (this system saves nothing), and The Guy teases the next locked strain as "???" with its goal.

### Core Rules

**The strain**

1. **A strain is one data row.** Its facts are a stable `id`, its `pond`, its `tier` (1 to 4) and its `name` (the pun name; the content file also keeps the real strain beside it, for reference and for Unc, never shown as the name). There are 128 strains, four per pond, and **every pond has exactly one strain of each tier** (a load check refuses data that breaks this, naming the pond). Numbers about a strain live elsewhere: how strong it is and how many grams a hit uses belong to Chill Meter & Smoking, its price to Economy, and what its tier lets bite to Fish Database & Spawn Tables. Ids are stable and never reused (Save/Load).

2. **Every strain comes in two forms, flower and concentrate** (owner decision 2026-11-22; closes Gear & Item Database Open Question 4). A form is a property of the item the player holds (Inventory & Storage keeps a strain `id` and a form), not a second strain: the two forms have the same tier, pond and unlock. Which smoking items need concentrate is Gear & Item Database's; what a form costs and how it smokes belongs to Economy and Chill Meter & Smoking. The Guy sells either form of an unlocked strain; this system does not gate concentrate separately.

**Tiers**

3. **The four tiers**, the same in every pond (brief):

   | Tier | Name | Unlocked when (rule 6) | What it lets bite (Fish Database owns the odds) |
   |---|---|---|---|
   | 1 | Reggie | the pond's Commons are all logged | Commons, Uncommons |
   | 2 | Home Grown | its Uncommons are all logged | up to Rares |
   | 3 | Top Shelf | its Rares are all logged | up to Epic and Legendary |
   | 4 | Straight Fire | its Lost Legend is logged | Commons to Legendary, with boosted odds and sale value; never the Lost Legend |

   A tier opens everything up to its rarity, not only the top one. Sober, only Commons bite (tier 0).

4. **A strain from another pond is fully sober** (owner decision 2026-11-22; closes Fish Database Open Question 4). Its effective tier is 0: the player gets the Chill visuals and a Chill state from smoking it, but only Commons can bite and junk can still turn up, exactly as sober.

5. **Only a strain's own tier sets the effective tier.** No gear, price, item, Chill state or amount of money can raise it: the player gets a higher tier only by unlocking the strain through the log and smoking it in its own pond (Pillar 1). Buying only restocks a strain already unlocked.

**Unlocking**

6. **An unlock is read from the log, never stored** (owner decision 2026-11-22). A strain is unlocked for a player when the Fishing Log says so:

   | Tier | Unlocked when |
   |---|---|
   | 1 Reggie | `has_reached("rarity:<pond_id>:common")` |
   | 2 Home Grown | `has_reached("rarity:<pond_id>:uncommon")` |
   | 3 Top Shelf | `has_reached("rarity:<pond_id>:rare")` |
   | 4 Straight Fire | the pond's Lost Legend entry is logged (it is logged when photographed) |

   `has_reached` is true for ever once the milestone has fired (Fishing Log rule 6), so a strain never relocks, not after a load, an update that adds fish, or a change to the data. This system keeps no save section: a player's unlocks cannot disagree with their log.

7. **Landing the last fish of a rarity is the unlock.** A fish is logged when it is landed, sober or not, so the Commons that unlock Reggie are caught sober, the Uncommons that unlock Home Grown under Reggie, and so on. This system listens to the log's `rarity_completed(pond, rarity)` and `entry_logged(entry)` (for a Lost Legend) events and raises `strain_unlocked(player, strain)` once. **The event itself is the unlock** (design review 2026-11-22): from the step it arrives, the strain of that tier counts as Unlocked whether or not `has_reached` has caught up in the same step, so the catalogue rebuilt on `strain_unlocked` never shows it Locked. `strain_unlocked` is raised only when the strain was Locked just before the event: a Silver Smoke the debug toggle already unlocked raises none when Silver Trout is then logged. The log fires each milestone once and never again on a load (Fishing Log rule 6), so neither does this event. A strain that is unlocked without a live event (a debug toggle, a data change) raises none, and nothing is announced.

8. **Money restocks, it never unlocks.** `can_buy(player, strain)` is true when the strain is unlocked. Economy prices and sells; The Guy's screen asks this system. An order arrives in The Drop Box after the player sleeps (brief), so a strain unlocked today is smoked tomorrow.

**What The Guy shows**

9. **The catalogue is a list of ponds, each with four strain states** (owner decision 2026-11-22). `catalogue(player)` lists the home pond and every pond where the player has logged at least one entry. For each listed pond, each strain is in one **display state**:

   | Display state | When | The screen shows |
   |---|---|---|
   | Unlocked | the strain is unlocked | its name, buyable in either form |
   | Teased | it is the **lowest locked tier from 1 to 3** in the pond | "???", the goal and the progress (rule 10) |
   | Hidden | any other locked strain, and Straight Fire while it is locked | nothing |

   At most one strain per pond is Teased. Straight Fire is never Teased: the player finds it by photographing the Lost Legend.

10. **A teased strain shows its goal and progress.** For tiers 1 to 3 the goal is "log all [n] [rarity] fish in [pond]" and the progress is `logged / n` from the log's counts (Formula 3), so a player can see Reggie is two Commons away. The words are the screen's and the writer's; this system supplies the rarity, the pond and the two counts.

**Effective tier**

11. **`tier_for(strain, pond)` is the one answer Bite Timing needs.** Bite Timing assembles the catch request (Fish Database), asks Chill Meter & Smoking which strain is in effect and where the player is fishing, and asks this system for the tier (Formula 2): 0 for no strain or a strain from another pond, otherwise the strain's tier. This system never reads the Chill meter, and `tier_for` does not check whether the strain is unlocked for the player: whatever strain is in effect counts, however it reached them. Whether passing a joint passes a strain is Chill Meter & Smoking's and Multiplayer's rule (systems index D-14).

12. **Other systems may look up** `strain_of(pond, tier)`, `pond_of(strain)`, `tier_of(strain)` and `highest_unlocked_tier(player, pond)` (0 when none is). Lost Legends uses `strain_of` to name the Top Shelf its route needs; the phone may pass `highest_unlocked_tier` for Ask Unc (Fishing Log rule 11 says only "their strain tier there": its doc confirms which tier it wants, Open Questions).

**Co-op and the MVP**

13. **Every player's unlocks are their own.** Each is derived from that player's own log, so a guest's strains are the guest's and the host's are the host's (Fish Database: each player's log and strain stay their own). `strain_unlocked` and the catalogue are local to the player. Nothing here needs a second player (Pillar 5).

14. **At MVP only Lil' Puffin' Pond's four strains exist**: Bluegill Dream (Reggie), Devil Driftwood (Home Grown), Trout Runtz (Top Shelf) and Silver Smoke (Straight Fire). The first three are reachable by the real rules. Silver Smoke needs the pond's Lost Legend, Silver Trout, whose route needs Pond 2's Top Shelf (Alpha), so in the slice a **debug toggle**, `debug_unlock_straight_fire`, unlocks tier 4 for testing. It exists in development builds only; a release build refuses to load it set. (The brief's slice note says Silver Smoke "needs 288 fish and Pond 2", which predates the owner's 2026-11-16 decision that an area's Lost Legends open at its 36 other fish; the brief needs that line updated.)

### States and Transitions

A strain has one unlock state per player, derived from the log (rule 6). It is not stored, so there is no state to load or lose.

| State | Meaning | Entered by | Leaves when |
|---|---|---|---|
| **Locked** | the log has not reached the strain's milestone | the start of a player's game | the log reaches it |
| **Unlocked** | the milestone has been reached | `has_reached` turns true, or the Lost Legend entry is logged | never |

| From | To | Trigger |
|---|---|---|
| Locked | Unlocked | `rarity_completed` for tiers 1 to 3, `entry_logged` for the pond's Lost Legend (tier 4), or the debug toggle |

The display state at The Guy (Unlocked, Teased, Hidden; rule 9) is a function of the unlock states of a pond's four strains, recomputed whenever the catalogue is opened or `strain_unlocked` is raised. Smoking, buying and selling change no state here.

### Interactions with Other Systems

Of the systems below, only Fish Database & Spawn Tables, Fishing Log & Unc and Save/Load have a design doc, so every other row is this system's side of a contract the other doc must confirm.

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | `has_reached(key)`; `rarity_completed`, `entry_logged`; per-rarity logged counts for a pond; whether a pond has any logged entry; whether an entry is logged | `highest_unlocked_tier` (for the phone's Ask Unc request) | The log owns the record and the milestones; this system owns what they unlock |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | The ponds, each pond's entries by rarity (counts per rarity; which entry is the Lost Legend) | — (it receives the tier from Bite Timing, not from here) | Fish Database owns the entries and what a tier lets bite |
| Bite Timing (Designed) | The strain in effect (from Chill Meter & Smoking) and the current pond, at FISH ON (Bite Timing rule 7) | `tier_for(strain, pond)` (0 to 4) | Bite Timing assembles the catch request; this system owns the tier |
| Chill Meter & Smoking (Approved) | — | A strain's `id`, `pond`, `tier`; the form is on the item | Chill Meter owns which strain is in effect and every per-strain Chill and grams number |
| Economy (Approved 2026-11-23) | A purchase of an unlocked strain, in a form | The catalogue (`catalogue`, `can_buy`) for The Guy | Economy owns prices and the sale; this system owns what may be bought |
| Inventory & Storage *(not designed)* | — | The strain and form identity of a stack | Inventory owns slots, stacks and the Cooler |
| Lost Legends *(not designed)* | — | `strain_of(pond, tier)` (to name the Top Shelf its route needs) | Lost Legends owns the route and the hooking |
| Deliveries & Drop Box (Designed 2026-11-23) | — | — (an order arrives as an item; no data crosses here) | Deliveries owns delivery; it also tells the log when a strain arrives (Fishing Log rule 10) |
| HUD & Catch Banner (Designed 2026-11-23); Audio (Designed 2026-11-24) | — | `strain_unlocked(player, strain)` | HUD owns the banner; Audio owns the sound |
| Flip Phone & FishMail *(not designed)* | The Guy's screen reads the catalogue (at MVP a stand-in order screen does) | The catalogue | The phone owns the screen and the wording |
| Save/Load (Repack) (`design/gdd/save-load.md`) | — | **Nothing: this system registers no section** (rule 6) | Save/Load's provisional per-player row for Strains is removed when this doc is approved |
| Multiplayer *(not designed)* | — | Nothing crosses the network: each machine derives its own player's unlocks | Multiplayer owns the netcode |

## Formulas

All `data file` values live in the strain data file, one row per strain, not in code. There is no random roll and no balance curve in this system: the formulas are thresholds and a lookup, so they are exact. The odds a tier produces are Fish Database & Spawn Tables Formula 1 (registry: `rarity_chance`), and the Chill numbers and prices are other systems' formulas.

**Specialist lens:** the `systems-designer` lens was applied (every variable worked at its minimum, maximum and zero). Findings that shaped the formulas: a rarity with no entries in a pond could never fire its milestone, so a strain would be locked for ever (load check, Formula 1); a tier is only meaningful in its own pond, so a strain from elsewhere must read as 0 and never as the nearest tier (Formula 2); the progress count has no division, so there is nothing to divide by zero (Formula 3). There is no feedback loop inside this system. The one outside loop (a better strain opens rarer fish, which sell for more, which buys more strain) is the game's intended core loop (Pillar 1), damped by the grams a strain uses, the Munchies and the price of the next restock.

### Formula 1: Strain unlock

The strain_unlock formula is defined as:

`unlocked(player, s) = debug_unlock_straight_fire and tier(s) = 4`
`  or has_reached(player, "rarity:" + pond(s) + ":" + unlock_rarity[tier(s)])` for tier 1 to 3
`  or is_logged(player, lost_legend(pond(s)))` for tier 4

`unlock_rarity` is the fixed map 1 → common, 2 → uncommon, 3 → rare. `has_reached` and `is_logged` are Fishing Log queries; `lost_legend(pond)` is the pond's one Lost Legend entry from Fish Database. In the step a `rarity_completed` or Lost Legend `entry_logged` arrives, that event counts as the query being true (rule 7).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| tier(s) | int | 1–4 | data file | The strain's tier; exactly one strain per tier per pond |
| pond(s) | pond id | any of the 32 | data file | The strain's own pond |
| unlock_rarity | map | tiers 1–3 only | constant | The rarity that must be completed to unlock that tier |
| has_reached | boolean | true, false | calculated (Fishing Log) | Whether the milestone `rarity:<pond>:<rarity>` has ever fired for this player; never turns false |
| is_logged | boolean | true, false | calculated (Fishing Log) | Whether this player has logged the entry (a Lost Legend is logged when photographed) |
| lost_legend(pond) | entry id | one per pond | calculated (Fish Database) | The pond's Lost Legend entry |
| debug_unlock_straight_fire | boolean | false (true in development builds only) | data file | Unlocks every tier-4 strain for testing (rule 14); refused set in a release build |

**Output Range:** a boolean. It never goes from true to false, because both queries it reads never do.
**Example:** Lil' Puffin' Pond has 3 Commons, 2 Uncommons and 2 Rares. A player has logged Pumpkinseed and Yellow Perch: Reggie (Bluegill Dream) is locked. They land a Brown Bullhead: the log fires `rarity_completed` for the Commons, `has_reached` is true, Bluegill Dream is unlocked, `strain_unlocked` is raised once, and Home Grown (Devil Driftwood) becomes the teased strain. They land a Chain Pickerel and a Black Crappie under Bluegill Dream: Devil Driftwood unlocks. Trout Runtz needs both Rares (Smallmouth and Largemouth Bass). Silver Smoke needs Silver Trout, which no real route reaches at MVP, so only the debug toggle unlocks it.
**Boundaries:** a rarity with **no entries** in the pond never fires, so its strain could never unlock; a load check refuses strain data whose pond has no entry of the rarity its tier needs (and no Lost Legend for a tier-4 strain), naming the pond. A rarity with the minimum of one entry works (the milestone fires on that one). Out-of-order unlocks are allowed (Edge Cases): each tier reads only its own rarity.

### Formula 2: Effective tier

The effective_tier formula is defined as:

`tier_for(s, pond) = 0` if `s` is none or `pond(s) ≠ pond`, otherwise `tier(s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| s | strain id or none | any strain, or none (sober) | calculated (Chill Meter & Smoking, via Bite Timing) | The strain in effect |
| pond | pond id | any of the 32 | calculated (Bite Timing) | The pond the player is fishing in |
| pond(s), tier(s) | pond id, int | as in Formula 1 | data file | The strain's own pond and tier |

**Output Range:** an integer, 0 to 4. 0 means the sober rules apply in full, junk included (Fish Database); 1 to 4 are the rows of the table in rule 3.
**Example:** under Bluegill Dream (Reggie, Lil' Puffin' Pond), fishing in Lil' Puffin' Pond gives 1. Carried to Lake Winnipe-SMOKE-ee it gives 0: the Chill visuals stay, only Commons bite and junk can turn up. Under no strain it gives 0 everywhere.
**Boundaries:** `s` none gives 0. An unknown `s` (a strain id the data no longer has) gives 0 and logs a warning, so a stale item can never raise a tier. There is no pond argument that gives more than `tier(s)`, so 4 is the maximum. The function does not read whether the strain is unlocked (rule 11).

### Formula 3: Unlock progress

The unlock_progress formula is defined as:

`progress(player, s) = (logged_n, n)` for tier 1 to 3, where `logged_n = count of the pond's entries of unlock_rarity[tier(s)] that player has logged` and `n = the pond's entry count of that rarity`; the goal is met when `logged_n = n`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| logged_n | int | 0 to n | calculated (Fishing Log) | Entries of that rarity this player has logged in the pond |
| n | int | 1–3 | calculated (Fish Database) | Entries of that rarity in the pond (3 Commons, 2 Uncommons, 2 Rares in every pond) |

**Output Range:** two integers with `0 ≤ logged_n ≤ n`; there is no division. Tier 4 has no count and is never Teased (rule 9): its goal is the one Lost Legend, which the player finds for themselves.
**Example:** in Lil' Puffin' Pond with Pumpkinseed and Yellow Perch logged, the teased Reggie shows Commons 2 / 3. After the first Chain Pickerel, the teased Home Grown shows Uncommons 1 / 2.
**Boundaries:** `n` 0 is refused by the Formula 1 load check. `logged_n` never passes `n`: rows for entries the data no longer has count toward nothing (Fishing Log Edge Cases). If the data grows after a rarity was completed, `logged_n < n` but the strain stays Unlocked (rule 6), so the count is not displayed.

## Edge Cases

*Specialist lens: the `systems-designer` edge-case pass was not run. Lean mode. Review manually before production.*

**Unlocking**

- **If the last fish of a rarity is landed under any strain, or sober**: it is logged and the strain unlocks. The unlock does not depend on how the fish was caught.
- **If a landing completes a rarity and, on the same landing, a pond or an area**: this system raises `strain_unlocked` for its own tier only; the pond and area events are Pond & Area Travel's. A landing can complete at most one rarity, so at most one strain unlocks from it.
- **If a rarity is completed out of order** (a guest under a friend's joint, if Chill Meter & Multiplayer let one pass a tier, D-14; or the debug toggle): each tier reads only its own rarity, so Top Shelf can unlock while Reggie is still locked. The catalogue then shows Top Shelf as Unlocked and the lowest locked tier from 1 to 3 as Teased. Nothing breaks and no one is stuck.
- **If a data update adds entries to a pond whose rarity the player has already completed**: `has_reached` stays true, so the strain stays unlocked (Fishing Log rule 6). The new entries count toward later milestones only.
- **If a load or an update makes a strain unlocked without a live event** (the player's log already held the milestone, or the log back-filled it silently on load, Fishing Log Edge Cases: for example a data update removed the pond's one unlogged Common): no `strain_unlocked` is raised and no banner shows; the strain is simply available.
- **If the player starts a new game or a new save slot**: their log is empty and every strain is Locked again, because nothing is stored here.
- **If the debug toggle is set in a release build**: the load is refused, naming `debug_unlock_straight_fire`.

**The tier**

- **If the strain in effect is from another pond**: `tier_for` gives 0 (rule 4). The player keeps the Chill visuals and Chill state; the sober rules apply, junk included. This is a strain of the wrong pond, never a lower tier.
- **If the strain in effect is a pond's Top Shelf, for that pond's Lost Legend route**: `tier_for` still reads the pond the player is fishing in. The Lost Legend is reached by the route's own flag (Lost Legends and Fish Database rule 1), never by the tier, so this system knows nothing of the route and Straight Fire never includes it.
- **If a strain id in an item or a save is not in the data** (a strain renamed or removed): `tier_for` gives 0 and a warning names the id. A stale item can never raise a tier.
- **If no strain is in effect** (sober, or the Chill meter has run out): 0.
- **If gear, a price, an item or a Chill state is changed**: the tier is unchanged. Nothing but a strain's own row sets it (rule 5; Gear & Item Database).

**The catalogue**

- **If a player has logged nothing at all**: the catalogue lists the home pond only, with Reggie Teased and its goal, so a new player sees what the first strain needs.
- **If a player has logged an entry in a pond other than the home pond**: that pond is listed from then on, even if its picture is not bought (the log is the only test, so this system does not depend on Pond & Area Travel).
- **If a pond's lowest locked tier from 1 to 3 does not exist** (all of 1 to 3 are unlocked): nothing is Teased in that pond, and Straight Fire stays Hidden until its Lost Legend is logged.
- **If the player is out of cash and out of grams, with a strain unlocked**: they can fish sober, which always lets Commons bite (Fish Database), and sell them (Economy). Nothing is lost and no state is stuck; the unlock stays.
- **If two players share a Drop Box or a pond**: each sees their own catalogue and their own `strain_unlocked`; nothing crosses the network (rule 13).

**Data**

- **If a pond has no strain of a tier, two strains of one tier, or a Lost Legend missing for a tier-4 strain**: the load is refused, naming the pond and the tier (rule 1, Formula 1).
- **If the strain data names a pond that Fish Database does not have**: the load is refused, naming the strain `id`.
- **If Chill Meter & Smoking's data has no row for a strain `id`**: that system refuses its own load, naming the id; this system does not read its numbers.

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`, In Review) | Hard | `has_reached(key)`; `rarity_completed`, `entry_logged`; logged counts per pond and rarity; whether an entry is logged; whether a pond has any logged entry | Nothing unlocks |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`, Approved) | Hard | The ponds; each pond's entries by rarity; the pond's Lost Legend entry | No ponds, no strains to attach and no counts for the goals |

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Bite Timing (MVP, Designed 2026-11-23) | Hard | `tier_for(strain, pond)`: the effective tier for every catch request |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`, Approved) | Hard | A strain's `id`, `pond`, `tier`; the form is on the item |
| Economy (Approved 2026-11-23) | Hard | `catalogue` and `can_buy`: what The Guy may sell; it owns prices (its Formula 4) |
| Lost Legends (Alpha, not designed) | Hard | `strain_of(pond, tier)`, to name the Top Shelf its route needs; the Lost Legend's logging is what unlocks tier 4 |
| Inventory & Storage (MVP, not designed) | Soft | A strain's `id` and form as an item identity |
| Flip Phone & FishMail (Vertical Slice, not designed) | Soft | The catalogue, for The Guy's screen (at MVP a stand-in order screen reads it) |
| HUD & Catch Banner (MVP, Designed 2026-11-23); Audio (Vertical Slice, Designed 2026-11-24) | Soft | `strain_unlocked` |
| Fishing Log & Unc | Soft | `highest_unlocked_tier(player, pond)`, if the phone passes it for Ask Unc (Open Questions) |
| Pond & Area Travel (Alpha, not designed) | None | Reads the log, not this system. Pond and area purchases are its own, so no dependency either way |

**Not a dependency:** Save/Load (this system registers no section, rule 6), Multiplayer (nothing crosses the network, rule 13), Deliveries & Drop Box (it tells the log when a strain arrives, which is Unc's trigger; no data crosses here), Casting & Tangle, Reel-in Needle and Shade Sweet Spots.

**Bidirectional check:**
- **Already listed correctly:** Fishing Log & Unc lists this system as a Hard downstream with the counts and `rarity_completed` (its Dependencies); Fish Database lists it (Hard) as getting the entries of each pond by rarity (its Dependencies and Interactions); the systems index rows for Bite Timing, Chill Meter & Smoking, Economy and Lost Legends list it.
- **Needs updating when this GDD is approved:** Fish Database's wording says Strains need the entries "to know when a rarity is fully logged", but the log tells it (this doc reads the counts and the Lost Legend entry only), and its Open Question 4 closes (a foreign strain is fully sober). Gear & Item Database's Open Question 4 closes (concentrate is a form). Save/Load's provisional per-player row for Strains is removed. The brief's slice note ("Silver Smoke needs 288 fish and Pond 2") is stale. The systems index row 13 shows the two upstream systems already and gains its downstream list.
- **Bite Timing** lists this system (Hard; designed 2026-11-23). **Not designed yet:** Chill Meter & Smoking, Economy, Lost Legends, Inventory & Storage and Flip Phone & FishMail must each list this system when they are written. Audio does (`design/gdd/audio.md`, Designed 2026-11-24).

## Tuning Knobs

This system has one knob; every other value is a fixed rule (four tiers per pond, the `unlock_rarity` map) or data owned elsewhere (Chill Meter & Smoking, Economy, Fish Database).

| Knob | Default | Safe range | Affects | Source |
|---|---|---|---|---|
| `debug_unlock_straight_fire` | false | false in release builds (a release build refuses to load it set); true only in development builds | Unlocks every tier-4 strain for testing the slice | Rule 14, Formula 1 |

## Visual/Audio Requirements

*Specialist lens: `art-director` and `audio-director` not consulted. Lean mode. Review manually before production.*

This system draws and plays nothing itself. It raises one event and gives the screens that show strains their states.

**Event this system exposes** (HUD & Catch Banner and Audio own the banner and the sound):
| Event | When | Carries |
|---|---|---|
| `strain_unlocked` | A strain turns Unlocked from a live log event (rule 7) | The player, the strain `id`, its pond and its tier |

It is raised once per unlock, the same step as the log's `rarity_completed` or `entry_logged`, so the banner and the log's own beat land together. It is not raised on a load, a data change or the debug toggle.

**What the screens that show strains need from it** (the screen owns the look):
- Three looks per strain: Unlocked (the pun name), Teased ("???" with the goal and progress) and nothing (Hidden). A teased row must read as "not yet", never as broken or missing.
- The tier is a word and a position, not a colour alone: Reggie, Home Grown, Top Shelf and Straight Fire, in that order, so a colour-blind player reads the same ladder (art bible Principle 1: chunky, one memorable feature).
- The unlock banner's wording is provisional ("New at The Guy: [name]"); the writer and HUD & Catch Banner own it.

## Game Feel

**Finishing a rarity should feel like a door opening, and a quiet one.** A new name appears at The Guy the moment the last fish of a rarity lands, sitting beside the log's own warm beat (Fishing Log: "finishing a pond is the bigger one, because that is when something opens"). It never interrupts a cast, a bite or the needle, and nothing here can make the player feel they lost progress.

**Response budgets**
- **The unlock**: `strain_unlocked` is raised the same step the log fires its milestone. This system adds no delay of its own.
- **The catalogue**: opens with its states already known, because they are derived from the log's answers, with no wait on a network (rule 13).
- **The tier**: `tier_for` is a lookup, answered within the step Bite Timing builds a request.

**Playtest questions** (first Godot playtest, with the owner)
1. After the third Common, does the player know to go and order Reggie, or do they wait to be told?
2. Is "???" with its goal and progress enough guidance, or does the player need Unc's tips to know what to log next?
3. Is the gap between unlocking a strain and smoking it (the order arrives after sleep) a pleasant "tomorrow" or a lull?
4. Does it feel fair that a strain from another pond gives the Chill visuals and nothing else?

## UI Requirements

This system draws no screen of its own, but two screens depend on what it provides:

- **The Guy's catalogue** (at MVP the stand-in order screen at the dock; from the Vertical Slice the Flip Phone): a list of ponds, and for each pond four strain rows in the three display states of rule 9. It needs the pond name, each strain's tier word, the name when Unlocked, and for the Teased row the goal and the two counts of Formula 3. It must stay legible at UI scale 80% to 150%, show the active device's glyph for any button, and never leave a Teased row looking like an error.
- **The unlock banner** (HUD & Catch Banner): one line on `strain_unlocked`, shown in the same family as the log's "NEW" beat.

Who owns the order screen at MVP (Economy or Home & Dock Menus) is not settled; this system only supplies the catalogue.

> **📌 UX Flag — Strains & Unlock Chain**: This system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design` to create a UX spec for The Guy's catalogue and the unlock banner **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| Document | Section | What this GDD uses |
|---|---|---|
| Game brief (`design/game-brief.md`) | Progression (unlock chain, what each tier lets you hook, Lost Legends, Straight Fire); Smoking & the Chill Meter | The four tiers and what unlocks each; a strain from another pond opens no rarity; Straight Fire never includes Lost Legends. Its slice note (l.289) is stale (rule 14) |
| Game concept (`design/gdd/game-concept.md`) | Pillars 1, 2, 5; Core Loop; MVP Definition | "Which fish you can hook comes from the strain, never from money or gear"; the log unlocks a strain and money only restocks it; every player's own progress |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | Rule 1 and the effective tier (0 to 4); `rarity_chance`; Dependencies and Interactions; Open Question 4 | What each tier lets bite; tier 0 is the sober rules including junk; the entries of each pond by rarity; this doc closes Open Question 4 |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | Rule 6 (queries, events, milestone keys, `has_reached`); rule 10; rule 11 | The unlock source: `rarity_completed`, `entry_logged`, `has_reached`; strain arrival as Unc's trigger; Ask Unc's "strain tier there" |
| Gear & Item Database (`design/gdd/gear-item-database.md`) | Open Question 4; AC-30; the stat-key rules | Concentrate is a form of each strain (closes OQ4); no gear opens a rarity |
| Save/Load (Repack) (`design/gdd/save-load.md`) | Rule 9 and its provisional per-player row for Strains | This system registers no section; the row is removed on approval |
| Systems index (`design/gdd/systems-index.md`) | Row 13; Circular Dependencies; Constraints from the Cross-GDD Review (D-14) | Its dependencies, the cut loop (Strains → Fishing Log → Needle → Bite Timing → Strains), and the open joint-passing question |
| Registry (`design/registry/entities.yaml`) | `rarity_chance` (`tier`) | The tier this system supplies is the `tier` input of that formula |
| Content file (`design/catch-n-burn/content-areas-fish-strains.md`) | Each pond's four strains | The 128 strain names and pun names; Lil' Puffin' Pond's four are the MVP set |

## Acceptance Criteria

Type tags follow the testing standards: **Logic** needs an automated unit test in `tests/unit/strains/`, **Integration** an integration test or documented playtest, **Visual** a retained screenshot in `production/qa/evidence/`. *Specialist lens: `qa-lead` applied (coverage, boundaries, cross-system, story type); its gaps are listed after the criteria.* Fixtures use a stub Fishing Log that emits `rarity_completed` and `entry_logged` and answers `has_reached` and `is_logged`, and Lil' Puffin' Pond's data (3 Commons, 2 Uncommons, 2 Rares, Silver Trout as the Lost Legend) with one other pond, Lake Winnipe-SMOKE-ee.

**The strain and the tiers (rules 1 to 5; Formula 2)**

- **AC-1** (Logic, rule 1) — **GIVEN** strain data with four strains per pond, one of each tier, **WHEN** it loads, **THEN** it loads. **GIVEN** a pond with no tier-3 strain, then a pond with two tier-2 strains, then a strain naming a pond Fish Database does not have, **THEN** each is refused, naming the pond (or the strain `id`) and the tier.
- **AC-2** (Logic, rule 2) — **GIVEN** Bluegill Dream as a flower and as a concentrate, **WHEN** `tier_of`, `pond_of`, `can_buy` and `tier_for` are asked for each, **THEN** the answers are identical for both forms, and the strain row has no form field.
- **AC-3** (Logic, rules 4 and 5, Formula 2) — **GIVEN** Bluegill Dream in effect, **WHEN** `tier_for` is asked for Lil' Puffin' Pond, **THEN** it is 1; for Lake Winnipe-SMOKE-ee, **THEN** 0. **GIVEN** each of the pond's four strains in turn, **THEN** `tier_for` in its own pond is 1, 2, 3 and 4. **GIVEN** no strain, **THEN** 0 in every pond. **GIVEN** a strain id the data does not have, **THEN** 0 and one warning naming the id.
- **AC-4** (Logic, rule 5) — **GIVEN** Bluegill Dream and Lil' Puffin' Pond, **WHEN** `tier_for` is asked with the Chill state at each of 1 to 4 (Chill, High, Stoned, Zonked) and YAK LOCKED (which Fish Database counts as 4), and a stub lure bias at its cap, **THEN** it returns 1 every time.

**Unlocking and buying (rules 6 to 8; Formula 1)**

- **AC-5** (Logic, rule 6, Formula 1) — **GIVEN** a stub log with Pumpkinseed and Yellow Perch logged, **THEN** Bluegill Dream is Locked. **WHEN** the stub fires `rarity_completed(Lil' Puffin' Pond, common)`, **THEN** it is Unlocked in that same step (also with a stub log that adds the milestone key only after emitting) and exactly one `strain_unlocked(player, Bluegill Dream)` is raised. **WHEN** both Uncommons complete, **THEN** Devil Driftwood is Unlocked and Trout Runtz stays Locked; **WHEN** both Rares complete, **THEN** Trout Runtz is Unlocked.
- **AC-6** (Logic, rule 6, Formula 1, tier 4) — **GIVEN** tiers 1 to 3 unlocked and Silver Trout not logged, **THEN** Silver Smoke is Locked (finishing the pond does not unlock it). **WHEN** `entry_logged(Silver Trout)` arrives, **THEN** Silver Smoke is Unlocked and one `strain_unlocked` is raised.
- **AC-7** (Logic, rules 6 and 7) — **GIVEN** a stub log where the Commons milestone was reached before a save, **WHEN** the game saves and loads, **THEN** Bluegill Dream is Unlocked, no `strain_unlocked` is raised on the load, and the save data holds no key written by this system.
- **AC-8** (Logic, rule 8) — **GIVEN** Reggie Locked, **WHEN** `can_buy` is asked, **THEN** false even with a stub Economy holding unlimited cash; **GIVEN** it Unlocked, **THEN** true for both forms.
- **AC-9** (Logic, Formula 1 boundary, data) — **GIVEN** a fixture pond with exactly one Rare, **WHEN** that Rare is landed, **THEN** its Top Shelf is Unlocked (a rarity of one entry works). **GIVEN** strain data for a pond with no Common entry in Fish Database, or a tier-4 strain whose pond has no Lost Legend, **THEN** the load is refused, naming the pond.
- **AC-10** (Logic, edge case) — **GIVEN** Reggie Unlocked, **WHEN** the data adds a fourth Common to the pond so the live "pond's Commons are all logged" check goes false, **THEN** Reggie stays Unlocked and no event is raised. **GIVEN** Reggie Locked with two of the three Commons logged, **WHEN** a data update removes the unlogged Common and the game loads (the stub log back-fills `rarity:<pond_id>:common` silently), **THEN** Reggie is Unlocked and no `strain_unlocked` is raised. **GIVEN** a new game with an empty log, **THEN** every strain is Locked.

**The catalogue (rules 9 and 10; Formula 3)**

- **AC-11** (Logic, rules 9 and 10) — **GIVEN** a new player with nothing logged, **WHEN** `catalogue` is asked, **THEN** it lists Lil' Puffin' Pond only, with Reggie Teased showing Commons 0 / 3, and Home Grown, Top Shelf and Straight Fire Hidden. **GIVEN** two Commons logged, **THEN** Reggie shows 2 / 3. **GIVEN** Reggie Unlocked, **THEN** Reggie is Unlocked and Home Grown is Teased showing Uncommons 0 / 2.
- **AC-12** (Logic, rule 9) — **GIVEN** an entry logged in Lake Winnipe-SMOKE-ee, **THEN** that pond is listed, with its own Reggie Teased. **GIVEN** tiers 1 to 3 all Unlocked, **THEN** nothing in the pond is Teased and Straight Fire is Hidden; **WHEN** Silver Trout is logged, **THEN** Straight Fire is Unlocked.
- **AC-13** (Logic, rule 9, edge case) — **GIVEN** the Rares logged and the Commons not (the stub fires `rarity_completed` for rares only), **THEN** Top Shelf is Unlocked, Reggie is Teased, Home Grown is Hidden, and nothing errors.
- **AC-14** (Logic, rule 12) — **GIVEN** the four strains, **THEN** `strain_of(Lil' Puffin' Pond, 1)` to `(…, 4)` return Bluegill Dream, Devil Driftwood, Trout Runtz and Silver Smoke. **GIVEN** nothing unlocked, **THEN** `highest_unlocked_tier` is 0; **GIVEN** Reggie, **THEN** 1; **GIVEN** only Top Shelf (out of order), **THEN** 3.

**Co-op, debug and cross-system (rules 11, 13, 14)**

- **AC-15** (Integration, rule 11) — **GIVEN** a stub Bite Timing building a catch request with Bluegill Dream in effect in Lil' Puffin' Pond, **THEN** the request's effective tier is 1; **WHEN** Fish Database rolls it 1,000 times with a fixed seed, **THEN** every result is a Common or an Uncommon, never a Rare, an Epic or a Legendary.
- **AC-16** (Integration, rule 13) — **GIVEN** two players, the host with Reggie Unlocked and the guest without, **THEN** the host's catalogue shows Reggie Unlocked and the guest's shows it Teased. **WHEN** the guest lands the third Common, **THEN** only the guest receives `strain_unlocked` and the host's catalogue is unchanged.
- **AC-17** (Logic, rule 14) — **GIVEN** a development build with `debug_unlock_straight_fire` set, **THEN** every tier-4 strain is Unlocked and tiers 1 to 3 follow the log; **WHEN** Silver Trout is then logged, **THEN** no `strain_unlocked` is raised (rule 7). **GIVEN** a release build with it set, **THEN** the load is refused, naming `debug_unlock_straight_fire`.
- **AC-18** (Logic, performance) — **GIVEN** a player with 32 ponds listed, **WHEN** `catalogue` is built, **THEN** it takes under 1 ms on the Steam Deck, and `tier_for` takes under 0.01 ms (a starting budget, confirmed in the first Godot profile).

**Gaps found by the `qa-lead` lens**
- Rule 10's goal wording belongs to the screen and the writer, so no criterion tests the words, only the rarity, the pond and the two counts (AC-11).
- The unlock banner, the catalogue screen and the sound are the HUD's, the phone's and Audio's; their criteria are theirs. This system's `strain_unlocked` is tested at the event.
- Rule 2's inventory behaviour (stacks per form) and Gear & Item Database's AC-30 (no concentrate, no hit) belong to Inventory & Storage and Chill Meter & Smoking; AC-2 tests only that the form changes nothing here.
- Rule 5 is an absence ("nothing else raises a tier"): AC-4 tests the inputs it could most plausibly leak from; the rule itself is a review item for Bite Timing's and Gear's GDDs.
- Co-op (AC-16) is tested locally with stubs; Multiplayer's GDD must add the networked version.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Which tier Ask Unc wants.** Fishing Log rule 11 says only "their strain tier there". This doc offers `highest_unlocked_tier(player, pond)` (what the player can buy), not the strain in effect (0 when sober). Confirm it is the first, and that the phone passes it. | Fishing Log & Unc; Flip Phone & FishMail | The Fishing Log re-review |
| 2 | **Passing a joint** (systems index D-14). `tier_for` counts whatever strain is in effect, however it reached the player, and an unlock never comes from a passed joint. Does a friend's Top Shelf let a guest hook Epics before they have unlocked it? | Chill Meter & Smoking; Multiplayer; owner | Chill Meter & Smoking design |
| 3 | **Concentrate at The Guy.** It is sold for any unlocked strain (rule 2). Should the screen hide it until the player owns a smoking item that needs it? | Economy; the order screen | Economy design |
| 4 | ~~**Who owns the MVP order screen** (Economy or Home & Dock Menus), since this system only supplies the catalogue.~~ **Answered 2026-11-23:** Deliveries & Drop Box owns the stand-in screen (Inventory & Storage's Interactions); Economy owns the prices. | Deliveries & Drop Box; UX spec | Closed |
| 5 | **Strain numbers.** This doc gives each strain a stable `id` and nothing numeric. Does Chill Meter & Smoking key its base Chill and grams by strain or by tier? | Chill Meter & Smoking | Its design |
| 6 | **Bookkeeping on approval.** Close Fish Database Open Question 4 and fix its "to know when a rarity is fully logged" wording; close Gear & Item Database Open Question 4; remove Save/Load's provisional Strains row; update the brief's slice note (l.289); add the downstream list to systems index row 13. | Claude, with the owner's OK | When this doc is approved |
| 7 | **Does a stale strain id in a save or an item need a visible note,** or is a logged warning enough (Edge Cases)? | Save/Load; Inventory & Storage | Their designs |
