# Chill Meter & Smoking

> **Status**: Approved 2026-11-22 (second `/design-review`, lean, 0 blocking, 7 recommended open). Designed 2026-11-22 (lean, guided). First `/design-review` 2026-11-22 (lean): NEEDS REVISION, 4 blocking and 6 recommended; the 4 blocking items and 4 of the recommended items were applied the same day and verified at the second review. Open recommended items: the current-pond owner (Pond & Area Travel), shared-hit checks (rule 16), a named blackout-wake signal, the Formula 3 drain range (0.40, not 0.35), the owed edits to Approved GDDs, AC gaps (AC-30 measured contrast, shared hit in YAK LOCKED, `strain_next` states) and registering `chill_drain_base`, `full_hold_s` and `chill_base_pct`. Log: `design/gdd/reviews/chill-meter-smoking-review-log.md`.
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: Owner + Claude Code (lean mode, standard tier; Player Fantasy and Tuning Knobs added by owner choice)
> **Last Updated**: 2026-11-22
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 1 (The High Is the Progression); Pillar 2 (Chill First, Never Punishing); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Chill Meter & Smoking is F to smoke: each hit uses weed from the Cooler, fills a 0 to 100 meter that drains over time, and reads as Sober, Chill, High, Stoned or Zonked, with one extra hit at a full meter tipping the player into 60 seconds of YAK LOCKED. It publishes the Chill state that lifts the odds of rarities the strain has already opened, the strain in effect that sets the tier, the vibrance and blur the world is drawn with, and the Top Shelf YAK LOCK bonus, which must be re-armed by coming down. It is the progression gate and the comedy at once (Pillar 1), held in check by grams and Hunger so that smoking is a decision.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Strains & Unlock Chain; Inventory & Storage; Gear & Item Database; Retro Rendering; Settings & Input` (soft: Player Controller, Day, Night & Sleep)

## Overview

Chill Meter & Smoking is the rule behind the `smoke` action (F by default) and the meter it fills. While fishing on the water, the player presses `smoke` to take a hit of the strain they have chosen from the Cooler, using the smoking item in the Tackle Box. Each hit uses up a measured amount of weed, raises a 0 to 100 Chill Meter by an amount set by the strain's tier and the gear, and the meter then drains back to Sober over time. The meter reads as five states, Sober, Chill, High, Stoned and Zonked, and one more hit at a full meter tips the player into YAK LOCKED, a short, funny overload that blurs the screen, makes fishing harder and, on a Top Shelf strain, earns a bonus cast. The system publishes three things for others to use: the Chill state, which Fish Database & Spawn Tables turns into better odds on the rarities the strain has already opened; the strain in effect, which Strains & Unlock Chain turns into a tier; and how vibrant the world should look, which Retro Rendering draws.

It is the progression gate and the comedy at once (systems index). Strains decide *which* fish can bite and the Chill state decides *how likely* the rarer ones are, so this is where Pillar 1 becomes something the player does with a button rather than a number in a table. It is also the loop's one self-inflicted pressure: every hit costs grams from a capped stack and makes the player hungrier (Hunger, Munchies & Drunk), so smoking is a decision rather than a button to hold down. The player meets it as a hand on the screen, a bar in the HUD that fills in four bands, and a world that gets greener and louder the higher they go. Gear changes how fast it fills and how much weed it eats; it never changes what the strain opens (Gear & Item Database, Pillar 1). Every number in this document is a starting value, untuned: the sketch's feel was proven on one pond, and the balance between Chill and Munchies is the concept's own stated design risk.

> Framing and fantasy choices taken as recommended under guided mode: both the rule layer and the player effect are described, no ADR exists to cite, and a Player Fantasy section follows.

## Player Fantasy

*Direct: the player presses the button themselves and feels every step of the result.*

You sit in the kayak on a flat pond, a fish you have never seen is somewhere under the shade, and you know what to do: you take a hit. The world answers at once. The greens get greener, the water warms, the bar in the corner creeps up a notch, and you can see that the next fish down the list is now a little likelier. You are not buying that fish and you are not getting better at the needle; you are getting higher, and that is the progression (Pillar 1). The fantasy is the small, lazy power of choosing how far to go: one hit for a gentle lift, a few for Stoned, and the quiet thrill of sitting at a full bar and wondering whether to take one more.

The one more hit is the joke and the reward. YAK LOCKED turns the screen to soft-focus saturated mush, shouts its own name at you, and still pays off if you picked the right strain: a loud, silly, slightly dangerous minute where the next cast might be the best fish of your session. It is never a punishment (Pillar 2: every failure is soft and a bit funny); the worst it does is make the needle harder for a while, and the player chose it with a grin. Around it sits the ordinary rhythm of a day: you smoke because the log asks you to, you feel the Munchies come on because you did, and you eat a gas-station snack and go again. A friend in the next kayak can watch you go YAK LOCKED, and you can do the same to them (Pillar 5), but nobody needs a friend to enjoy it.

*Pillar anchors:* Pillar 1, "Which fish you can hook comes from the strain, never from money or gear." Pillar 2, "Every failure is soft and a bit funny; nothing ends the save."

> `creative-director` not consulted — Lean mode. Review manually before production.

## Detailed Design

*Specialist lens: `game-designer`, `systems-designer` and `art-director` (the Character systems row of the routing table) were not consulted. Lean mode. Review manually before production.*

Four design decisions were made by the owner on 2026-11-22 and are marked in the rules: a new `strain_next` action picks the strain, every smoking item except the Puff-Go holds the paddle for a short hit, the YAK LOCK bonus must be re-armed by coming down, and there is no cough stun. Every number named below is a starting value, untuned, with its range in Formulas and Tuning Knobs.

### Core Rules

> **Owner change 2026-12-22 (not re-reviewed):** no Chill number changed for the 12-minute day: the meter is paced against casts and bites, not the day. A day now holds at most 4 YAK LOCK bonuses (720 s ÷ 161 s; was 7) and about 28 hits holding Stoned.


**What a hit is**

1. **One press is one hit.** `smoke` pressed (Settings & Input) asks for one hit, for the player who pressed it. Holding does nothing. A press inside `hit_gap_s` of that player's last hit is ignored (check 7). A press that was already down when Gameplay began does not count (Settings & Input edge cases). Everything below is per player; in co-op each player has their own meter, strain, Cooler and Tackle Box.

2. **A hit is refused unless every check passes.** The checks run in this order and the first failure decides the answer:

   | # | Check | If it fails |
   |---|---|---|
   | 1 | The input context is Gameplay | Dropped by Settings & Input; this system never sees it |
   | 2 | Player Controller's state is On foot, Kayak or In Bed | Ignored, no feedback: Boarding, Disembarking and Capsized (cross-GDD review D-20; Player Controller's published state) |
   | 3 | Not YAK LOCKED (rule 10) | `smoke_refused(player, yak_locked)`; no weed used |
   | 4 | Hunger, Munchies & Drunk answers `can_smoke(player)` (rule 12) | `smoke_refused(player, munchies)` |
   | 5 | A smoking item is equipped in the Tackle Box's smoking slot (Gear & Item Database) | `smoke_refused(player, no_item)`; the Gas Mask alone does nothing |
   | 6 | The chosen kind (rule 4) exists and the Cooler holds some of it | `smoke_refused(player, no_weed)`. That covers an item that needs concentrate when the Cooler holds no concentrate of any strain, and a Cooler with no usable kind at all. Concentrate of *any* strain counts, not only the strain in effect's (rule 4) |
   | 7 | At least `hit_gap_s` of game time has passed since this player's last hit | Ignored, no feedback and nothing used: a second press inside the gap is not a second hit (owner decision 2026-11-22, design review) |

   A refusal uses no weed and changes no state (Pillar 2). `smoke_refused` is for the HUD and Audio; this system never speaks the line itself. **Smoking is allowed On foot and In Bed as well as in the Kayak state** (Player Controller: `smoke` is ignored only while Boarding, Disembarking or Capsized, and allowed In Bed; owner decision 2026-11-17, cross-GDD review D-20), so a player may light up at the dock or in the shack and the Chill visuals show there.

3. **A hit does five things at once, in this order.**
   1. `take_mg(player, strain, form, grams_per_hit_mg)` takes the weed (Formula 2). If the stack holds less than a full hit, the hit still happens at full strength and takes what is left (the last hit from a stack is never "a milligram short", Pillar 2); a stack that holds nothing is a refusal under check 6, not a hit.
   2. The **strain in effect** becomes the strain just smoked. The last strain smoked takes over and the meter carries on from where it is (brief, decided).
   3. The meter rises by `chill_gain` (Formula 1), clamped to 100. If the full window (rule 9) is running, the hit is the **extra hit** and rule 9 runs instead of a rise.
   4. `smoked(player, strain, chill_gain, mg_taken)` is raised for Hunger, Munchies & Drunk, the HUD and Audio (rule 12). A hit that finds the meter already full raises it with `chill_gain` as the gain the hit would have given, so a heavy hit costs the same hunger however full the meter was.
   5. The **hit hold** starts (rule 6).

4. **The chosen kind, and `strain_next`** (owner decision 2026-11-22). A **kind** is one strain in one form, as Inventory & Storage defines it. Each player keeps a **chosen kind**, the stack their next `smoke` will hit. The new action **`strain_next`** (Settings & Input: Q on keyboard, D-pad right on the gamepad; owed row) steps the chosen kind to the next *usable* kind in the Cooler, in slot order, each kind once however many slots it fills, and wraps around. A kind is **usable** when its form matches the equipped item: concentrate for an item flagged *needs concentrate*, flower for every other item. The choice is shown by the HUD whenever it changes and while the meter is above Sober. When the chosen kind runs out, is unusable after an equip change, or the Cooler changes, the chosen kind becomes the strain in effect in the form the equipped item uses, if the Cooler holds it, otherwise the first usable kind in slot order, otherwise none. A `strain_next` press with fewer than two usable kinds does nothing and raises nothing.

5. **Gear changes the numbers, never what the strain opens.** The meter's rise per hit (`chill_per_hit`), the weed a hit takes (`grams_per_hit`) and the meter's drain (`chill_drain`) are each resolved through Gear & Item Database's `resolve(stat_key, base, loadout)` with this system's base (Formulas 1 to 3) and the player's current loadout, **every hit and every frame**, so an equip change takes effect at once and nothing is remembered. The Gas Mask's factors count only while a smoking item is equipped (Gear Formula 1). Nothing here reads gear for the tier: the strain's own tier is the only input to what bites (Strains & Unlock Chain rule 5, Pillar 1).

6. **The hit hold** (owner decision 2026-11-22, answering cross-GDD review C-02). Taking a hit takes a hand, so **every smoking item except one flagged *usable while paddling* (the Puff-Go) holds the paddle for `hit_hold_s`** through Player Controller's named paddle hold (its rule 13; the hold is named `smoking`, and a hold is keyed by who holds it, so it never clashes with Casting & Tangle's `casting`). While it is up the kayak ignores thrust and coasts to a stop, and turning and `look` stay live. The Puff-Go takes no hold: it is the only item that can be smoked while paddling away. The hold is released `hit_hold_s` of game time after the player's **last** hit (a second hit, allowed once `hit_gap_s` has passed, restarts it: it is one hold, keyed `smoking`), or at once if Player Controller leaves the Kayak state (a capsize or a `place`). It does nothing On foot or In Bed. *Usable while paddling* therefore means "takes no hold", not "needs the Kayak state"; this replaces the reading in Gear & Item Database (owed edit).

**The meter**

7. **The meter** is a number from 0 to 100, kept as a float for each player. It reads as a **state** by its band (Formula 4): Sober, Chill, High, Stoned or Zonked; YAK LOCKED is a state of its own, not a band. The strain in effect, and so the Chill state it feeds to the odds, exists only while the meter is above 0.

8. **The meter drains, and stops draining only for four reasons.** It falls at `chill_drain` percentage points per second of game time (Formula 3), the same game time the day clock runs on (Day, Night & Sleep rule 2). There is no pause for being On foot, In Bed or in the phone (Settings & Input: the Phone context keeps game time running), or in a dock menu (Inventory & Storage rule 15, owner decision 2026-11-22: dock menus keep time running; provisional until Settings & Input has a context for them). It does **not** fall while the **full window** runs (rule 9), while the player is YAK LOCKED (rule 10), while `game_time_paused` is true (the solo Settings pause; Settings & Input rule 17), or in the Cutscene / Loading context, where Scene Flow stops time in every kind of transition in solo (Scene Flow & Loading rule 7; Day, Night & Sleep rule 2; co-op is Day, Night & Sleep Open Question 8), so a loading screen never takes a high away (Pillar 2). When it reaches 0 the player is **Sober**: the strain in effect is cleared, the bonus lapses (rule 11) and `sobered(player)` is raised.

9. **Full meter: a window, then the extra hit.** When a hit brings the meter to 100, a **full window** of `full_hold_s` game seconds starts: the meter stays at 100 and does not drain. A hit taken **while the window is running** is the **extra hit** and puts the player in **YAK LOCKED** (rule 10). The window, not the meter's value, decides: a meter at 100 with no window (the moment YAK LOCKED ends) takes an ordinary hit, which starts a new window. If the window ends first, the meter starts to drain from 100 and the extra hit is no longer possible until a hit fills it again (brief: "reach 100%, then smoke once more to go YAK LOCKED", decided).

10. **YAK LOCKED** (brief, decided: 60 seconds, a blur, a tougher needle). The extra hit starts it: `yak_left_s` becomes `yak_s` (60 by the brief; the sketch tested 18, see Open Questions). While it runs:
    - the meter is held at 100 and the Chill state counts as 4 for the odds (Fish Database), the strain in effect unchanged;
    - `yak_blur` is on and the vibrance target is the YAK value (Retro Rendering rule 7);
    - `yak_locked(player)` is true, for Reel-in Needle to make fishing harder (a 1.25× faster needle for a fight that starts under YAK LOCKED, Reel-in Needle rule 11) and for the HUD's "YAK LOCKED" text;
    - **no hit can be taken** (check 3): the weed is not wasted on a player who cannot feel it.

    It ends when `yak_left_s` reaches 0 (game time; it stops with the solo pause). The player is then at 100 with **no** full window and the meter drains from 100 through Zonked. A second YAK LOCKED straight after needs a fresh fill (one hit to start a new window) and another extra hit; it blurs and toughens the needle again but pays no bonus until the bonus re-arms (rule 11). `yak_ended(player)` is raised. YAK LOCKED never costs a fish, weed, money or a save; it only makes the needle harder and the picture mush (Pillar 2).

11. **The YAK LOCK bonus** (owner decision 2026-11-22, answering Gear & Item Database Open Question 15 and cross-GDD review D-11). The bonus is a flag, **`yak_bonus_due(player)`**, that Fish Database & Spawn Tables spends on a cast (Fish Database, "How a cast becomes a catch", step 2).
    - **Raised** when YAK LOCKED starts, **if** the strain in effect's tier is 3 or 4 (asked of Strains & Unlock Chain's `tier_for(strain, pond)` for the player's current pond; Fish Database pays at tier 3 or 4 and ignores the flag below) **and** the bonus is **armed**. `bonus_raised(player)` is raised.
    - **Armed** is true at the start of every day and after every reset (rule 13). **Every** YAK LOCKED **disarms** it, whether it raised the flag or not (a YAK LOCKED under a tier below 3 uses up the arming too, so one YAK LOCKED spends one arming). It **re-arms** when the meter has fallen **below `yak_rearm_pct`** (50 by default, Stoned's lower edge) since. A YAK LOCKED that starts while the bonus is not armed still blurs the screen and toughens the needle, raises no flag, and raises `bonus_withheld(player)` once, for the HUD (a soft hint, never a refusal).
    - **Spent** when Bite Timing reports `yak_bonus_spent(player)`, at which point it is lowered. Bite Timing sends it **only when the fish is landed** and the catch result's spent flag is the YAK LOCK bonus (Bite Timing rule 11; owner decision 2026-11-22): a missed hook-set, a fish lost on the needle or a lost line keeps the flag raised, and the next bite rolls it fresh. A report for a flag that is already lowered (it lapsed while the bonus fish was on the needle) does nothing. **Bite Timing, not this system, decides when to ask.** A tangle never reaches here (Casting & Tangle rule 14), and a bonus flag Fish Database reports as not spent (a Lost Legend took the cast, or the tier was below 3) stays raised.
    - **Lapses**, with `bonus_lapsed(player, reason)`, when: the meter reaches 0 (Sober); the strain in effect changes to one whose tier is below 3 (a lower strain, or one from another pond); the player leaves the pond; or a reset happens (rule 13). It does **not** lapse with time alone while the player is high, and it does not lapse when the player takes more hits of the same or a better strain.
    - Because the flag is read when Bite Timing assembles the catch request at the bite, a line already waiting when the flag is raised gets the bonus at its bite. "The next cast" means the next fish chosen, and it is used up only when that fish is landed.

    The pace this allows is one bonus per descent from 100 to `yak_rearm_pct` plus the 60 s of YAK LOCKED itself (Formula 5); Economy still owns a damper on repeat Legendary prices (cross-GDD review D-11, Economy's side).

12. **The contract with Hunger, Munchies & Drunk** (Approved 2026-11-22). This system raises `smoked(player, strain, chill_gain, mg_taken)` after every hit, and asks `can_smoke(player)` before one. What a hit costs in Hunger or adds to Munchies, and what it does at Munchies 100, belongs to Hunger (systems index: "Chill announces 'smoked' with the hit's size; Hunger exposes 'can act'"). Hunger defines `can_smoke` as false exactly while Munchies is maxed (its rule 7), and a hit costs Hunger or Munchies in proportion to `chill_gain`, capped at 50 (its rule 8 and Formula 1); `mg_taken` is not used. Neither system reads the other's internals. A hit already taken is never undone by Munchies; Munchies filling while the player is high changes nothing about the meter (Pillar 2).

13. **Resets.** The meter returns to 0, the strain in effect is cleared, YAK LOCKED and the full window end, the bonus is lowered and armed, and the `smoking` hold is released when **Day, Night & Sleep's `day_started`** is raised (the overnight's step 4, by bed or by midnight) and when **the wake-in-bed routine** runs for a blackout (Hunger, Munchies & Drunk's 10-beer blackout; Day, Night & Sleep rule 9), announced as `woke_in_bed(player, blackout)` (ADR-0003, cross-GDD review C2-03). A sleeping player is therefore always Sober on waking. **This system saves nothing** (it registers no Save/Load section): the wake-up save is written after the reset, and a Turn & Burn mid-day save reloads Sober in the shack, which is where a load places the player (Save/Load rule 7). The chosen kind is re-derived from the Cooler (rule 4).

**Tier, odds and the screen**

14. **What this system hands the odds.** It publishes, per player, `chill_state(player)` (0 Sober, 1 Chill, 2 High, 3 Stoned, 4 Zonked; YAK LOCKED counts as 4), `strain_in_effect(player)` (a strain id, or none), `yak_bonus_due(player)` and `yak_locked(player)`. Bite Timing puts the state, the strain's tier (from Strains & Unlock Chain's `tier_for`) and the flag in its catch request (Fish Database). **This system does not compute a tier** and never raises one: a strain from another pond, or no strain, is tier 0 and fully sober whatever the meter reads (Strains & Unlock Chain rule 4; closes Fish Database Open Question 4). A foreign strain still fills the meter, shows the vibrance and can YAK LOCK; it opens no rarity and raises no bonus.

15. **What this system hands the picture.** It publishes, for the **local player only**, `vibrance` (0 to 1.0: 0 / 0.15 / 0.30 / 0.45 / 0.60 / 1.0 for Sober, Chill, High, Stoned, Zonked and YAK LOCKED; the brief's +15, 30, 45, 60 and 100%) and `yak_blur` (on or off). Retro Rendering eases the picture toward them and owns how they are drawn (its rule 7 and Formula 6); the Gas Mask's ×2 multiplies how fast the meter fills, never the vibrance (Retro Rendering Edge Cases). **The YAK LOCKED blur is allowed to soften the shade edges** (answers cross-GDD review D-09): Retro Rendering keeps the 3:1 interior gap, and the softening is part of "fishing gets harder", so the blur is not changed to protect the shade. Other players see a friend's state through `chill_state(player)` and `yak_locked(player)` (rule 17).

**Co-op**

16. **Each player's meter is their own, and a joint passes a strain, never a tier** (answers cross-GDD review D-14; provisional until Multiplayer exists). A shared hit (Rolling Papers are flagged shareable in Gear & Item Database) reaches the receiver as `apply_shared_hit(player, strain, chill_gain, source)`, which Multiplayer calls. It raises the receiver's meter by `chill_gain` and makes that strain the strain in effect, exactly as rule 3 steps 2 and 3, and may trigger the receiver's YAK LOCKED under the same rules, but it uses none of the receiver's weed and takes no hit hold. The **tier is never carried**, and an **unearned strain is never carried either**. `tier_for` is a plain lookup that does not check unlocks (Strains & Unlock Chain rule 11), so this system does: if Strains' `unlocked(player, strain)` (its Formula 1, read from the session's Fishing Log; progress is the host's save, Save/Load rule 12) is false for the receiver, the shared hit still raises the meter and the vibrance shows, but it makes **no** strain the strain in effect and leaves any strain already in effect as it was. The receiver then fishes at the tier of what they have earned, so a shared hit can never open a rarity the session has not unlocked (Pillar 1). Who gives the hit, how the weed is paid and what a refusal looks like are Multiplayer's.

17. **A meter is a small plain state** (the same rule as Player Controller rule 21): the meter value, the strain in effect, `yak_left_s`, the full window's time left, the bonus flag and whether it is armed. That is all another peer needs to show a friend's state; the visuals are the local player's own, applied the same frame without waiting on the network.

### States and Transitions

The meter is a float, so each band is half-open and every value falls in exactly one: Sober is exactly 0, Chill is above 0 and below 25, High 25 up to below 50, Stoned 50 up to below 75, Zonked 75 up to and including 100. (The brief's "1–24%" is a whole-number reading of these.)

| State | Meter | Chill state for odds | Entered from | Meaning |
|---|---|---|---|---|
| **Sober** | 0 | 0 (no strain, tier 0) | The meter drains to 0; a reset (rule 13) | No strain in effect |
| **Chill** | above 0, below 25 | 1 | A hit from Sober; drain from High | Strain in effect, vibrance 0.15 |
| **High** | 25 to below 50 | 2 | Hits from Chill; drain from Stoned | Vibrance 0.30 |
| **Stoned** | 50 to below 75 | 3 | Hits from High; drain from Zonked | Vibrance 0.45 |
| **Zonked** | 75 to 100 | 4 | Hits from Stoned; the end of YAK LOCKED | Vibrance 0.60. At exactly 100 the full window may be running |
| **YAK LOCKED** | held at 100 | 4 | The extra hit at 100 | Vibrance 1.0, blur on, needle tougher, no hits for `yak_s` |

| From | To | Trigger |
|---|---|---|
| Sober, Chill, High, Stoned | the state of the new meter value | A hit that raises the meter (rule 3); a shared hit (rule 16) |
| Zonked below 100 | Zonked at 100 with a full window | A hit that reaches 100; the window starts (rule 9) |
| Zonked at 100 (window running) | YAK LOCKED | An extra hit before the window ends |
| Zonked at 100 (window ended) | Zonked below 100 | The meter drains |
| Chill, High, Stoned, Zonked | the state of the lower value | Drain (rule 8) |
| Chill (the last band above 0) | Sober | The meter reaches 0 (rule 8) |
| YAK LOCKED | Zonked at 100, no window | `yak_left_s` reaches 0 (rule 10); a hit now starts a new window, it is not an extra hit |
| Any state | Sober | A reset (rule 13): `day_started`, or the blackout's wake-in-bed |

The meter never goes up on its own and never down while it is held (the full window, YAK LOCKED or the solo pause). A hit during YAK LOCKED is a refusal, not a transition. YAK LOCKED never ends in Sober directly: the player always comes down through Zonked unless a reset takes them straight to Sober.

### Interactions with Other Systems

Data flows are named in the sentence form of Formulas where they carry numbers; ownership of every interface is stated.

| System | This system reads | This system provides | Owner of the interface |
|---|---|---|---|
| **Settings & Input** (Approved) | `smoke` pressed; **`strain_next` pressed (new action, owed row)**; the current input context; `game_time_paused` | — | Settings & Input owns the actions and contexts; this system decides what a press does (its Interactions row: "Chill Meter decides whether it is allowed") |
| **Inventory & Storage** (Approved) | `take_mg(player, strain, form, mg)`; what the Cooler holds (kinds and amounts); `loadout(player)` (smoking item, mask) | — | Inventory owns stacks and the loadout; this system decides whether a hit happens and its size. The hit check in Inventory Formula 3 is this system's to pass (Formula 2 here) |
| **Gear & Item Database** (Approved) | `resolve` for `chill_per_hit`, `grams_per_hit`, `chill_drain`; the item's *needs concentrate* and *usable while paddling* flags | — | Gear owns the item list and the stacking rule; this system owns each strain's base values |
| **Strains & Unlock Chain** (Approved) | A strain's `id`, `pond` and `tier`; `tier_for(strain, pond)` for the bonus check; `unlocked(player, strain)` for a shared hit (rule 16) | — | Strains owns the strain and its tier; this system never raises a tier |
| **Retro Rendering** (Approved) | — | `vibrance` and `yak_blur` for the local player | This system owns how much per state; Retro Rendering owns how it is drawn and eased |
| **Player Controller** (Approved) | The published state (On foot, Kayak, In Bed, and the three it ignores) | A named paddle hold, `smoking` (rule 6) | Player Controller owns the state and the hold mechanism |
| **Day, Night & Sleep** (Approved) | `day_started`; the wake-in-bed routine | — | DNS owns the clock; this system owns its own reset (rule 13) |
| **Hunger, Munchies & Drunk** (Approved) | `can_smoke(player)` | `smoked(player, strain, chill_gain, mg_taken)` | Hunger owns the meters and what a hit costs (rule 12) |
| **Bite Timing** (Designed) | `yak_bonus_spent(player)`, sent only for a landed fish (its rule 11) | `chill_state`, `strain_in_effect`, `yak_bonus_due` for the catch request | Bite Timing assembles the request; this system never touches a cast |
| **Fish Database & Spawn Tables** (Approved) | — | Nothing directly: its inputs arrive through Bite Timing | A contract, not a dependency: it spends the flag and uses the state (its Interactions row) |
| **Reel-in Needle** (Designed 2026-11-23) | — | `yak_locked(player)`, read once when a fight starts | The Needle owns how much tougher it gets (1.25× speed, its rule 11) |
| **Casting & Tangle** (Designed) | — | Nothing: a tangle never uses the bonus up (its rule 14) | None. A contract this system keeps by only lowering the flag on Bite Timing's report |
| **HUD & Catch Banner** (Designed 2026-11-23) | — | The meter, the state, the chosen kind, `smoked`, `smoke_refused`, `strain_next` changes, `yak_locked`, `bonus_raised`, `bonus_withheld`, `bonus_lapsed` | The HUD draws them |
| **Audio** (Designed 2026-11-24) | — | The same events, for hit, state-change, YAK LOCKED and sober cues | Audio owns the mix |
| **Economy** (Approved 2026-11-23) | — | Nothing directly | Economy owns a damper on repeat Legendary prices; this system's re-arm is the other half of the YAK LOCK answer (D-11) |
| **Multiplayer** (Alpha, not designed) | — | The plain state (rule 17), `chill_state`, `yak_locked`, `apply_shared_hit` | Multiplayer owns who shares and how the weed is paid; provisional |

## Formulas

*Specialist lens: `systems-designer` checks applied in this session (boundaries worked at minimum, maximum and 0; feedback loops named). Not an independent review.*

All `data file` values live in the chill config resource, not in code. Every one is a starting value, untuned: the per-hit, drain and window values are the browser sketch's (`prototypes/catch-n-burn/config.js`), YAK LOCKED's length is the brief's decision (owner confirmed 60 s on 2026-11-22 over the sketch's 18 s), and the gram bases are new, chosen to pass Inventory & Storage's hit check. **A value outside its range refuses to load, naming the value** (the same rule as Fish Database rule 8), because three of them break a rule at their extremes (see each Output Range).

### Formula 1: Chill gained per hit

The chill_gain formula is defined as:

`chill_gain = resolve(chill_per_hit, chill_base_pct[tier(s)], loadout(player))`
`meter ← min(100, meter + chill_gain)` (rule 3; skipped for the extra hit at 100, rule 9)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| s | strain id | any strain in the Cooler | calculated (the chosen kind, rule 4) | The strain smoked |
| tier(s) | int | 1–4 | Strains & Unlock Chain (the strain's own tier) | The strain's own tier, whichever pond the player is on. A foreign strain hits as hard as its tier; it only opens nothing (rule 14) |
| chill_base_pct | float[4] | each 2–60; strictly rising by tier | data file, defaults 13 / 19 / 26 / 35 | Meter points one hit of each tier gives with a ×1.0 item (Reggie, Home Grown, Top Shelf, Straight Fire; the sketch's values) |
| loadout(player) | loadout | — | Inventory & Storage `loadout` | The equipped smoking item and mask |
| resolve | call | — | Gear & Item Database Formula 1 | `chill_per_hit` is a factor stat: base × the item's factor × the Gas Mask's ×2 if a smoking item is equipped |
| chill_gain | float | 0.5–480 with legal data (60 × 4 × 2); 13–210 with shipped data | calculated | Meter points the hit is worth, before the meter's cap. Raised in `smoked` unclamped (rule 3 step 4) |

**Output Range:** with the shipped items, from 13 (Reggie, One Hitter) to 210 (Straight Fire, Dab Rig or Puff-Go with the Gas Mask, ×6). Gear factors are never below 0.25 (Gear rule 3), so a hit always gains something: the legal floor is 2 × 0.25 = 0.5 (0.25 × 0.25 is impossible, because the mask's factor is fixed at ×2 by `gas_mask_factor`). The meter itself never passes 100; a gain above 100 just fills it.

**Example:** Top Shelf (26) with the One Hitter (×1.0): 26 a hit, so Sober → Chill → High → Stoned → Zonked in hits of 26, 52, 78: **three hits to Zonked**. The same strain with the Beaker Bong (×2.0): 52, then 100 (clamped from 104): two hits to a full meter, a third is the extra hit. Straight Fire with the Dab Rig and Gas Mask: 35 × 3.0 × 2 = 210, so **one hit fills the meter and the next is YAK LOCKED** (the content file: "easy to YAK LOCK").

| Hits from Sober to Zonked (75), One Hitter | Reggie | Home Grown | Top Shelf | Straight Fire |
|---|---|---|---|---|
| ×1.0 | 6 | 4 | 3 | 3 |
| Beaker Bong ×2.0 | 3 | 2 | 2 | 2 |
| Dab Rig + Gas Mask ×6.0 | 1 | 1 | 1 | 1 |

**Feedback loop:** a stronger item reaches Zonked sooner, Zonked lifts the rarer fish (Fish Database Formula 1), better fish buy stronger items. Intended (Pillar 1, Gear Formula 1 loop check). It is damped by grams per hit (Formula 2), by `smoked` costing Hunger (rule 12), by YAK LOCKED making fishing harder and blocking hits for 60 s, and by the bonus re-arm (Formula 5). It cannot open a rarity.

### Formula 2: Weed taken per hit

The grams_per_hit_mg formula is defined as:

`grams_per_hit_mg = max(1, round(resolve(grams_per_hit, grams_base_mg[form], loadout(player))))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| form | enum | flower, concentrate | calculated (the chosen kind) | Flower for an item without *needs concentrate*, concentrate for one with it (rule 4) |
| grams_base_mg | int[2] | flower 50–700; concentrate 20–100 | data file, defaults flower 200, concentrate 80 (stored as `grams_base_mg_flower` and `grams_base_mg_concentrate`) | Milligrams one hit of a ×1.0 item takes. One value per form for every strain: tier changes the chill, not the grams; price is Economy's |
| resolve | call | — | Gear & Item Database Formula 1 | `grams_per_hit` is a factor stat: base × item factor × Gas Mask ×2 |
| grams_per_hit_mg | int | ≥ 1 | calculated | Whole milligrams passed to `take_mg` (Inventory & Storage keeps whole milligrams) |

**Output Range:** flower from 100 mg (One Hitter, ×0.5) to 600 mg (Blunt Wrap or Full Leaf with the Gas Mask, ×3); concentrate 80 mg (×1.0) to 160 mg (with the Gas Mask). The upper ranges of `grams_base_mg` are set by Inventory & Storage's hit check, which this formula must pass for every strain in each form:

`hits_per_stack = stack_cap(form) ÷ grams_per_hit_mg(reference loadout) ≥ min_hits_per_stack` (Inventory Formula 3)

- **Flower**, reference loadout the One Hitter (×0.5): 7,000 ÷ 100 = **70 hits ≥ 20, passes**. The limit is a base of 700 mg.
- **Concentrate**, reference loadout the Nectar Collector (×1.0): 2,000 ÷ 80 = **25 hits ≥ 20, passes**, with room; the limit is a base of 100 mg (exactly 20 hits), deliberately not used so a lowered cap does not fail at once.

This closes Inventory & Storage's "provisional until Chill Meter & Smoking sets grams per hit" on `flower_cap_mg` and `conc_cap_mg` (both values stand).

**Example:** the starting kit, Reggie flower: 200 × 0.5 = **100 mg a hit**, the sketch's 0.1 g. A day spent holding the meter around Stoned with that kit is about one hit every 26 s (Formula 3), roughly 40 hits or 4 g in an 18-minute day, so the starting 7 g stack lasts nearly two days before Hunger limits anything. A Blunt Wrap with the Gas Mask takes 600 mg a hit, so a full 7 g stack is 11 hits: the heavy-gear cost the Gear doc describes.

**Chill per gram** (Formula 1 over Formula 2, flower, per 100 mg of a tier's base): One Hitter, Glass Pipe and Beaker Bong ×2.0 per unit of grams factor; Heady Bong ×2.5; Bubbler ×1.75; Rolling Papers ×1.25; Full Leaf ×1.17; Blunt Wrap ×1.0. Per milligram, concentrate gives 2.5 to 3.75 times the chill of flower (2.5× for the Nectar Collector against a flower item of the same chill factor, since its base is 80 mg against 200 mg; 3.75× for the Dab Rig or Puff-Go, at ×3.0, against the One Hitter). These are inputs for Economy's pricing (cross-GDD review D-02), not a rule here.

### Formula 3: The meter step

The meter_step formula is defined as, for each game-time step `dt` while game time runs (`game_time_paused` is false and the context is not Cutscene / Loading, where time never runs in solo: Scene Flow & Loading rule 7; co-op is Day, Night & Sleep Open Question 8), consuming `dt` in this order:

1. If YAK LOCKED: `yak_left_s ← yak_left_s − dt`; the meter is 100. If `yak_left_s ≤ 0`: YAK LOCKED ends, `window_left_s ← 0`, and the time left over (`−yak_left_s`) goes on to step 3.
2. Else if the full window runs: `window_left_s ← window_left_s − dt`; the meter is 100. If `window_left_s ≤ 0`, the time left over goes on to step 3.
3. Else, if the meter is above 0: `meter ← max(0, meter − drain × t)`, where `t` is the time this step still has and

`drain = resolve(chill_drain, chill_drain_base, loadout(player))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| dt | float | ≥ 0 s | calculated (game time) | Game time since the last step. Zero while paused |
| chill_drain_base | float | 0.1–3.0 points/s | data file, default 0.5 | Meter points lost per second with no gear (the sketch's value) |
| resolve | call | — | Gear & Item Database Formula 1 | `chill_drain` is a percent stat: base × (1 + summed percents), held between `pct_floor` (−0.5) and `pct_cap` (+1.0) |
| drain | float | 0.05–6.0 points/s with legal data | calculated | Points lost per second now |
| full_hold_s | float | 1–20 s | data file, default 5 | The full window: how long a full meter waits for the extra hit (the sketch's value) |
| yak_s | float | 15–90 s | data file, default 60 | How long YAK LOCKED lasts (brief, decided; owner confirmed 2026-11-22) |
| window_left_s, yak_left_s | float | 0 to their knob | calculated | Time left in the window and in YAK LOCKED |

**Output Range:** the meter stays within 0–100. With the shipped items drain is 0.35 to 0.5 points/s (Blunt Wrap −10%, Full Leaf −20%, both equipped is impossible since they share the smoking slot, so −20% at most: 0.40). A full meter with no gear empties in 200 s; with the Full Leaf, 250 s. **At the extremes:** `full_hold_s` 0 would make the extra hit impossible (the meter starts draining the moment it fills), so YAK LOCKED could never happen: refused below 1 s. `chill_drain_base` 0 would make every high permanent: refused below 0.1. The order of steps means a long frame (a hitch, or the end of a cutscene) can never skip YAK LOCKED or the window: each consumes its own time first.

**Example:** Top Shelf with the One Hitter, three hits to 78 (Zonked). With no more hits the player is Zonked for (78 − 75) ÷ 0.5 = 6 s, Stoned for 50 s, High for 50 s, Chill for 50 s: **156 s, about two and a half minutes, from three hits to Sober**. To hold Stoned or better the player takes about one hit every 52 s of Top Shelf (26 ÷ 0.5), or every 26 s of Reggie.

### Formula 4: State and vibrance

The chill_state formula is defined as:

`state = YAK if YAK LOCKED; else Sober if meter ≤ 0; else Chill if meter < 25; else High if meter < 50; else Stoned if meter < 75; else Zonked`
`chill_state = 0, 1, 2, 3, 4, 4` for Sober, Chill, High, Stoned, Zonked, YAK
`vibrance = vibrance_by_state[state]`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| meter | float | 0–100 | calculated (Formula 3) | The meter now |
| band edges | float | 25, 50, 75 | constant | The brief's bands (decided), each value in exactly one state |
| vibrance_by_state | float[6] | each 0–2.0, never falling as the state rises | data file, defaults 0, 0.15, 0.30, 0.45, 0.60, 1.0 | The vibrance target per state (brief: +15/30/45/60/100%). Retro Rendering clamps to 0–2.0 and eases toward it (its Formula 6) |
| chill_state | int | 0–4 | calculated | Fish Database's `chill_state` input (registered under `rarity_chance`; 1–4 there, where 0 never reaches it because Sober is tier 0) |

**Output Range:** `chill_state` 0–4, `vibrance` 0–1.0 with the defaults. The band edges are constants: they are the brief's, and Fish Database's `state_bonus` is tuned per state, so moving an edge is a design change, not a tuning pass.

**Example:** meter 49.9 → High, `chill_state` 2, vibrance 0.30. One Reggie hit (13) → 62.9, Stoned, 3, 0.45. Retro Rendering eases from 0.30 to 0.45 in 0.15 ÷ 0.3 = 0.5 s (its `vibrance_ramp`).

### Formula 5: YAK LOCK bonus pace

The yak_bonus_interval formula is defined as:

`yak_bonus_interval_min = yak_s + (100 − yak_rearm_pct) ÷ drain_max + t_refill`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| yak_s | float | 15–90 s | data file (Formula 3) | YAK LOCKED's length; the meter is held at 100 throughout |
| yak_rearm_pct | float | 5–95 | data file, default 50 | The meter must fall below this after a YAK LOCKED before the next one can pay (rule 11; owner decision 2026-11-22) |
| drain_max | float | points/s | calculated (Formula 3 with the fastest legal drain) | The fastest the meter can fall; 0.5 with the shipped items, which only slow it |
| t_refill | float | ≥ 0 s | calculated | Time to climb back to 100 and take the extra hit; about `hit_gap_s` (0.6 s) at the fastest gear: one hit fills the meter and the extra hit follows a gap later |
| yak_bonus_interval_min | float | s | calculated | The shortest time between two paid bonuses |

**Output Range:** with the defaults and the shipped items, 60 + 50 ÷ 0.5 + 0.6 ≈ **161 s**. Across one 1,080 s day (`day_length_s`) that is **at most 7 bonuses**, paid only at tier 3 or 4 and each still to be landed under a YAK LOCKED needle. A Full Leaf player (drain 0.40) waits 60 + 125 + 0.6 ≈ 186 s (at most 6). **At the extremes:** `yak_rearm_pct` 0 could never be passed (the meter is never below 0), so only one bonus a day would pay; 100 is passed the instant YAK LOCKED ends, so the rule would only stop chaining. Both are refused (range 5–95). Lowering it slows the farm: 25 gives 60 + 150 + 0.6 ≈ 211 s (at most 6 a day).

**Example:** Top Shelf, Dab Rig and Gas Mask (×6, 156 a hit), 09:00. Two hits: YAK LOCKED, bonus raised. The player casts and lands a Legendary at 09:01 (bonus spent). YAK LOCKED ends at 60 s; the meter drains from 100 and passes 49.99 at 160 s, re-arming. A hit at 160 s fills the meter and the extra hit a gap later, at 160.6 s, is the second bonus. Economy decides what the second Legendary of the day is worth (cross-GDD review D-11).

## Edge Cases

*`systems-designer` Section E step not run — Lean mode. Review manually before production.*

**The meter and its timers**

- **If a hit brings the meter to exactly 100, or past it**: the meter is 100 and the full window starts (rule 9). The gain above 100 is lost, but `smoked` still reports the whole `chill_gain`.
- **If a hit lands while the meter is at 100 and no window runs** (the frame YAK LOCKED ends): it is an ordinary hit. It takes weed, keeps the meter at 100 and starts a new window. It is not an extra hit (rule 9).
- **If the full window ends and a `smoke` press arrives in the same step**: the step's timers run first (Formula 3), so the window is already over, and the hit is ordinary. A press is never an extra hit after its window has ended.
- **If a long frame (a hitch) delivers a large `dt`**: Formula 3 spends it in order (YAK LOCKED, then the window, then drain). A hitch can shorten a high but never skips YAK LOCKED or the window.
- **If `game_time_paused` is true** (solo Settings): the meter, the window, YAK LOCKED and the hit hold all stop. `smoke` cannot arrive (Settings is its own context).
- **If the Cutscene / Loading context is on** (the boarding push-off once Scene Flow exists, a load): the meter, the window, YAK LOCKED and the hit hold stop exactly as under `game_time_paused`; in solo, Scene Flow never runs time in a transition (Scene Flow & Loading rule 7; co-op is Day, Night & Sleep Open Question 8). A loading screen never drains a high.
- **If the meter drains to 0 while the bonus is raised**: the bonus lapses, `sobered` and `bonus_lapsed(player, sober)` are both raised, in that order.

**Hits and refusals**

- **If `smoke` is pressed during YAK LOCKED**: refused with `yak_locked`, no weed used, nothing changes (rule 2, check 3).
- **If `smoke` is pressed while Munchies is maxed**: refused with `munchies` and no weed used. A hit already taken is never undone (rule 12).
- **If the Gas Mask is equipped with no smoking item**: refused with `no_item`. The mask does nothing and nothing is used up (Gear Edge Cases).
- **If the equipped item needs concentrate and the Cooler has flower only**: no kind is usable, so `smoke` is refused with `no_weed` and `strain_next` does nothing. The HUD shows no chosen kind (rule 4).
- **If the last hit empties the chosen stack**: the hit happens at full strength (rule 3 step 1), and the chosen kind moves on as rule 4 says. The next `smoke` hits the new kind, which may be a different strain. That strain then takes over as the strain in effect.
- **If a stack names a strain id that no longer exists in the data**: it is not usable. `strain_next` skips it and it is never smoked. Strains & Unlock Chain's load checks own refusing bad data. This system only never crashes on it.
- **If `smoke` is pressed in the same step as `strain_next`**: `strain_next` is applied first, so the hit uses the newly chosen kind.
- **If `smoke` is pressed again inside `hit_gap_s` of the last hit** (a mash, or an early press during the hit hold): it is ignored with no feedback, no weed used, and the `smoking` hold is not restarted (rule 2, check 7). After the gap a second hit is an ordinary hit and restarts the hold (rule 6). The Puff-Go has no hold but has the same gap.
- **If the player changes the equipped item at the dock while high**: the meter keeps its value. The next hit and the next frame's drain use the new loadout (rule 5). The chosen kind is re-derived if its form no longer matches (rule 4).

**The hit hold and the line**

- **If a hit is taken while a line is out**: both holds are up (`casting` and `smoking`). The kayak stays still until both are released. Each is released by its own owner.
- **If a hit is taken while charging a cast, during a bite or during the needle**: it is allowed. `smoke` and `fish` are different actions. The hit's meter change applies at once. It does not change the fish already chosen at the bite. A YAK LOCKED that starts mid-needle does not toughen that fight, only the next one, so a catch never gets harder under the player's hands (Reel-in Needle rule 11 reads `yak_locked` once, at the hook-set).
- **If the kayak capsizes during the hit hold**: the hold is released at once (rule 6). The hit has already happened.
- **If "Get out" is asked for during the 1.2 s hit hold**: Interaction greys it out while any paddle hold is up (its rule 5). Its greyed-out text says "Line is out", which is wrong for a hit. This is an owed wording change (Dependencies).

**The bonus**

- **If the bonus is raised and a Lost Legend is due**: the Lost Legend takes the cast (Fish Database edge cases), the flag is reported not spent, and it stays raised for the next fish.
- **If the bonus is raised under Top Shelf and the player switches to Straight Fire**: it stays raised (the tier is still 3 or more). Switching to Reggie or Home Grown, or to any strain from another pond, lapses it with `bonus_lapsed(player, tier)`.
- **If the bonus is raised and the line tangles**: nothing happens to the bonus. Casting & Tangle never touches it (its rule 14). Only Bite Timing's spent report lowers it.
- **If YAK LOCKED starts with the bonus not armed**: no flag is raised and `bonus_withheld` is raised once. The blur and tougher needle still apply (rule 11).
- **If YAK LOCKED starts under a foreign strain, Reggie or Home Grown**: no flag is raised. The arming is still used up, so the next tier 3 YAK LOCKED needs the meter to come down below `yak_rearm_pct` first. This keeps the rule simple: one YAK LOCKED spends one arming.

**Days, ponds and saves**

- **If midnight arrives while YAK LOCKED**: the midnight grace (Day, Night & Sleep rule 6) still waits for any catch in progress. The meter keeps its timers through it. Then the overnight's `day_started` resets everything (rule 13).
- **If the player uses the bed while high**: the overnight resets the meter. Smoking In Bed is allowed (rule 2), so a co-op player waiting in bed may smoke. It is reset with everyone at the overnight.
- **If the player leaves the pond while high** (the Map's travel, Pond & Area Travel): the meter carries on. The strain in effect becomes foreign on the new pond (tier 0, rule 14) and the bonus lapses with `bonus_lapsed(player, left_pond)`.
- **If the 10-beer blackout happens while high**: the wake-in-bed routine resets the meter (rule 13). The blackout also empties the Cooler (Inventory rule 12), so the chosen kind becomes none.
- **If the player saves and quits mid-high (Turn & Burn)**: nothing of the meter is saved. The load starts Sober in the shack, with the bonus armed (rule 13).
- **Degenerate: a Turn & Burn and Repack to re-arm the bonus early.** It works. A load starts armed. The trip (menu, load, walk to the dock, push-off, two hits) is probably close to the 161 s natural re-arm (Formula 5), and the fish still has to be landed. Accepted for now as a solo-only, low-value exploit. See Open Questions.

**Co-op**

- **If a shared hit reaches a player who is YAK LOCKED or in a refused state**: it is refused for the receiver exactly as their own hit would be. What happens to the giver's weed is Multiplayer's (rule 16).
- **If a shared hit of a tier 3 strain brings the receiver to YAK LOCKED**: the receiver's own bonus is raised if theirs is armed. The receiver's strain in effect is only set if the strain is unlocked for them (rule 16), so a guest can never get a bonus or a rarity the session has not unlocked: an unearned strain gives them no strain in effect and so no bonus.
- **If two players are high at once**: each sees their own vibrance and blur only (Retro Rendering: one YAK blur state per local player). They see each other's state only through the HUD or world markers Multiplayer and the HUD decide on.

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Settings & Input (`design/gdd/settings-input.md`, Approved) | Hard | `smoke` and the new `strain_next` pressed; the current input context; `game_time_paused` | No hit can be asked for |
| Inventory & Storage (`design/gdd/inventory-storage.md`, Approved) | Hard | `take_mg(player, strain, form, mg)`; what the Cooler holds (kinds, amounts, slot order); `loadout(player)` | Nothing to smoke, no item to smoke it with |
| Gear & Item Database (`design/gdd/gear-item-database.md`, Approved) | Hard | `resolve` for `chill_per_hit`, `grams_per_hit`, `chill_drain`; the *needs concentrate* and *usable while paddling* flags | No hit size, no drain |
| Strains & Unlock Chain (`design/gdd/strains-unlock-chain.md`, Approved) | Hard | A strain's `id`, `pond`, `tier`; `tier_for(strain, pond)` (the bonus check, rule 11); `unlocked(player, strain)` (a shared hit, rule 16) | No base chill per hit, no bonus, no unlock guard on a shared hit |
| Player Controller (`design/gdd/player-controller.md`, Approved) | Soft | The published state; the named paddle hold (`smoking`) | Every state is treated as allowed, and no hold is taken |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Soft | `day_started`; the wake-in-bed routine | The meter never resets except by draining |
| Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`, Approved) | Soft | `can_smoke(player)` | Always true (rule 12) |
| Bite Timing (Designed) | Soft | `yak_bonus_spent(player)`, sent only for a landed fish (its rule 11) | The bonus is lowered only by lapsing (rule 11) |

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Bite Timing (Designed) | Hard | `chill_state`, `strain_in_effect`, `yak_bonus_due`, read at FISH ON for every catch request |
| Hunger, Munchies & Drunk (Approved) | Hard | `smoked(player, strain, chill_gain, mg_taken)` |
| Retro Rendering (Approved) | Hard (its side) | `vibrance` and `yak_blur` for the local player; Retro Rendering lists this system as a Hard dependent of its drawing |
| HUD & Catch Banner (Designed 2026-11-23) | Hard | The meter, the state, the chosen kind, every event in rule 3, 10, 11 and `smoke_refused` |
| Reel-in Needle (Designed 2026-11-23) | Soft | `yak_locked(player)`, read once when a fight starts, to make the needle 1.25× faster |
| Audio (Vertical Slice, Designed 2026-11-24) | Soft | The same events, for its cues |
| Economy (Approved 2026-11-23) | Soft | Formula 5's pace, to size its damper on repeat Legendary prices (cross-GDD review D-11; Economy Formula 2) |
| Multiplayer *(Alpha, not designed)* | Soft | The plain state (rule 17), `apply_shared_hit` (rule 16) |
| Fish Database & Spawn Tables (Approved) | Contract | Spends the bonus flag and reads the Chill state, both through Bite Timing; neither lists the other as a dependency (Fish Database's Dependencies) |
| Casting & Tangle (Designed) | Contract | This system never lowers the bonus except on Bite Timing's report (its rule 14) |

**Not a dependency:** Save/Load (this system registers no section, rule 13), Fishing Log & Unc (unlocks reach this system only through Strains' `tier_for`), Shade Sweet Spots, Interaction (E) (it reads the paddle holds' count from Player Controller, not from here; see the owed wording below).

**Bidirectional check:**
- **Already listed correctly:** Settings & Input (Hard, `smoke` pressed), Inventory & Storage (Hard, `take_mg`, the Cooler, the loadout), Gear & Item Database (Hard, its three keys and the flags), Strains & Unlock Chain (Hard, a strain's id, pond, tier), Retro Rendering (Hard, `vibrance` and `yak_blur`), Player Controller (its published state), Day, Night & Sleep (`day_started`, the wake routine) and Fish Database (contract only) each list this system. The systems index row 11 lists all seven upstream systems.
- **Systems index row 11** gains Hunger, Munchies & Drunk (soft, `can_smoke`) and Bite Timing (soft, the spent report). Both are the two-line contracts the index describes for the Chill ↔ Hunger cycle. Neither reads the other's internals.
- **Owed edits to Approved GDDs** (for their owners. These were not edited here. Each is a consequence of an owner decision on 2026-11-22):
  1. **Settings & Input**: add the `strain_next` row to rule 1's table (Button; "Choose the next strain in the Cooler"; Q; D-pad right), live in the Gameplay context, and add it to the Gameplay row of the contexts table. Q and D-pad right are unbound in Gameplay today.
  2. **Gear & Item Database**: *usable while paddling* now means "takes no hit hold" (rule 6), not "needs the Kayak state". Reword the Formula 2 table note, the Edge Cases line on smoking while paddling, and the flag tag. **Rewrite AC-31**: in the Kayak state every item can hit, the Puff-Go with no paddle hold and every other item with a `smoking` hold of `hit_hold_s`. Remove "reduces cough stun" from the Scientific Bong. Close Open Question 5 (no cough stun, owner decision 2026-11-22) and Open Question 15 (the re-arm rule, rule 11 and Formula 5). Reword its Edge Cases line on concentrate ("the Cooler holds concentrate of the strain in effect") to "any usable kind in the Cooler" (rule 4).
  3. **Player Controller**: rule 13 names `smoking` among the paddle holds. The published-state paragraph's "the Puff-Go's *usable while paddling* means the Kayak state" becomes "means it takes no `smoking` hold".
  4. **Interaction (E)**: the greyed-out "Get out" text reads "Line is out" for any paddle hold. During a 1.2 s hit it should read something that fits, or nothing (its rule 5).
  5. **Inventory & Storage**: `flower_cap_mg` and `conc_cap_mg` are no longer provisional on this system. The hit check passes, 70 hits and 25 hits (Formula 2). Its Interactions row for this system can drop "(not designed)".
  6. **Save/Load**: remove this system from its provisional per-player sections row (line 84) and from the "register a world or player section" row (line 188). It saves nothing (rule 13).
  7. **Retro Rendering**: cross-GDD review D-09 is answered (the YAK LOCKED blur may soften shade edges, rule 15). Its `v_target` values are confirmed, so the "provisional: Chill is not designed" notes in its Interactions table and Formula 6 can go.
  8. **Fish Database & Spawn Tables**: its "Whether and when the flag lapses is the Chill Meter's rule" points to rule 11. Its Cross-References row "Chill states; when the bonus is earned … Not written" becomes this doc.
- **Bite Timing** lists this system (Hard; designed 2026-11-23). **Reel-in Needle** lists this system (Soft; designed 2026-11-23). **Not designed yet:** Economy and Multiplayer must each list this system when they are written, with the interfaces above. Audio does (`design/gdd/audio.md`, Designed 2026-11-24).

## Tuning Knobs

Every value is a starting value, to tune in the first Godot playtest (the concept's design risk: "The Chill and Munchies balance is tuned on guessed numbers"). A value outside its safe range refuses to load (Formulas).

| Knob | Default | Safe range | Too high | Too low | Interacts with | Source |
|---|---|---|---|---|---|---|
| `chill_base_pct` (per tier) | 13 / 19 / 26 / 35 | each 2–60, strictly rising by tier | Few hits reach Zonked, the states blur together, and Hunger's per-hit cost stops mattering | Smoking feels like a chore and Zonked is out of reach on the starting kit | `chill_drain_base` (together they set the hit cadence, Formula 3 example); Hunger's per-hit cost | Formula 1; the sketch |
| `chill_drain_base` | 0.5 points/s | 0.1–3.0 | Highs end before a cast lands, and the player hits constantly, which drains Hunger | A few hits last the whole day, so smoking stops being a decision; the bonus re-arm slows (Formula 5) | `chill_base_pct`; `yak_rearm_pct` (re-arm time is (100 − rearm) ÷ drain); Gear's `chill_drain` percents | Formula 3; the sketch |
| `full_hold_s` | 5 s | 1–20 | YAK LOCKED becomes a casual click, not a choice | Below 1 s the extra hit is nearly impossible to land; at 0 it is impossible (refused) | `hit_hold_s` does not block a hit, so the two never fight | Formula 3; the sketch |
| `yak_s` | 60 s | 15–90 | A long stretch of a hard needle and a mushy screen, which crosses into punishing (Pillar 2) | The comedy beat is over before the friend in the next kayak sees it | `yak_rearm_pct` and the bonus pace (Formula 5); Reel-in Needle's YAK difficulty | Brief (decided); owner confirmed 2026-11-22 over the sketch's 18 s |
| `yak_rearm_pct` | 50 | 5–95 | The bonus re-arms almost at once, so it can be farmed (D-11) | Re-arming needs an almost sober meter, so the bonus is about once a day | `chill_drain_base`, `yak_s` (Formula 5) | Rule 11; owner decision 2026-11-22 |
| `grams_base_mg` flower | 200 mg | 50–700 | A full stack fails Inventory's hit check above 700 (refused there) | Weed is nearly free and grams stop being a cost | Inventory's `flower_cap_mg`, `min_hits_per_stack`; Economy's strain prices | Formula 2 |
| `grams_base_mg` concentrate | 80 mg | 20–100 | Above 100 the hit check fails | Concentrate is free next to flower | Inventory's `conc_cap_mg`, `min_hits_per_stack` | Formula 2 |
| `hit_hold_s` | 1.2 s | 0.3–3.0 | Every hit is a nag that stops the kayak | The Puff-Go's one edge (no hold) disappears | Player Controller's `line_out_response_mult` (how fast the kayak stops under a hold) | Rule 6; owner decision 2026-11-22 |
| `hit_gap_s` | 0.6 s | 0.2–2.0 | A press feels ignored, and the 5 s full window offers too few chances | Below 0.2 s F can be mashed: the meter fills in a few frames, the window stops being a choice and Formula 5 loses its floor | `hit_hold_s` (a hit after the gap restarts the hold); `full_hold_s`; Hunger's per-hit cost | Rule 2 check 7; owner decision 2026-11-22 (design review) |
| `vibrance_by_state` | 0, 0.15, 0.30, 0.45, 0.60, 1.0 | each 0–2.0, never falling as the state rises | Colours clip, which Retro Rendering's gamut limit catches; the world stops reading as the art bible | The high is invisible and Pillar 1 loses its picture | Retro Rendering's `vibrance_ramp` (how fast it shows) | Formula 4; the brief |

**Owned elsewhere, not duplicated here:** each smoking item's `chill_per_hit` and `grams_per_hit` factors and `gas_mask_factor` (Gear & Item Database Formula 2), `pct_floor` and `pct_cap` (Gear Formula 1), `flower_cap_mg`, `conc_cap_mg` and `min_hits_per_stack` (Inventory & Storage Formula 3), `state_bonus` and `yak_legendary_share` (Fish Database), `vibrance_ramp` and the blur's knobs (Retro Rendering Formula 6), `day_length_s` (Day, Night & Sleep), and Hunger's per-hit costs (Hunger, Munchies & Drunk). The band edges 25, 50 and 75 are constants, not knobs (Formula 4).

## Visual/Audio Requirements

*`art-director` view applied in this session from the art bible, sections 1–4 (lean mode, not an independent review). `audio-director` not consulted — Lean mode.*

**Art bible principles that govern this system:** Principle 2, *Muted Until Moved* (the sober world is the quiet morning that lets +15% to +100% feel like a reward, and YAK LOCKED is the spectacle); the Mood table's "Water, Chill to Zonked" and "YAK LOCKED" rows (identical light, colour and blur only; "glorious overcommitment; the punchline"); the Vibrance rule (world only, saturation only, luminance kept); "the HUD is the sober anchor"; Principle 1, *Budget Charm, Built to Show*, for the items in hand.

| Event | Visual | Audio |
|---|---|---|
| A hit | The equipped item rises into the bottom of view for the hit hold and lowers (one chunky model per item, Gear Visual/Audio), with a small Ember glow on the bowl or tip (the lighter's Ember point, Retro Rendering rule 3). A few low-poly smoke puffs drift up out of view. The Puff-Go shows a short pale vapour, not smoke | Flick, inhale and a long comic exhale, one variant per item family (papers, pipe, bong bubble, rig sizzle, e-rig click). Heavy hits add a small cough, as a sound only (there is no cough stun) |
| The meter crosses a band | Retro Rendering eases the world's vibrance to the new state's value (rule 15). Nothing else in the world changes | A soft rising chime per band up, none on the way down |
| The full window | The world is unchanged. The HUD meter pulses for `full_hold_s` (UI Requirements) | A low heartbeat-like bass pulse, ending when the window does |
| YAK LOCKED starts | The world blurs in over 1.0 s and the vibrance goes to +100% (Retro Rendering Formula 6), behind a crisp HUD (Mood table: "smeared world behind a crisp HUD") | A swelling "whoa" sting, then the pond ambience goes underwater-muffled for the 60 s |
| YAK LOCKED ends | The blur ramps out over 2.0 s (Retro Rendering) | The muffle lifts |
| Sober | The vibrance eases back to the sober palette | A small deflating exhale |
| A refusal | Nothing in the world (Mood table: Munchies maxed changes nothing in the world) | A soft "nope" click, the same family as Casting's `cast_refused` |
| The bonus raised | Nothing in the world | A cash-register "ding", distinct from the catch fanfare |

**Constraints:** smoke and vapour are a few flat-shaded, dithered sprites or quads, drawn in the world pass so they take vibrance and blur. No real-world brand shapes on any item (anti-pillar, brief). **No world change ever signals rarity or the bonus.** That is UI only (Vibrance rule 4). A friend's high is shown by their item and smoke on their avatar, which every peer sees. A peer's vibrance and blur are never applied to anyone else's screen (Retro Rendering: one per local player).

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:chill-meter-smoking` to produce per-asset visual descriptions, dimensions, and generation prompts from this section.

## Game Feel

The press should feel instant and lazy at once: the meter answers in the same frame, the world follows a moment later, and nothing is in a hurry.

| Moment | Target | Why |
|---|---|---|
| `smoke` press to the meter moving and the hit sound starting | Same frame (≤ 1 frame at 60 fps) | The button must feel like it worked even though the world eases |
| Press to the visible colour shift | Starts the same frame; reaches a band's value in 0.5 s (Retro Rendering `vibrance_ramp` 0.3/s over a 0.15 step) | The high "comes on", it does not snap (Retro Rendering rule 7) |
| Hit hold | 1.2 s, the kayak coasting to a stop under Player Controller's line-out response | Taking a hit is a little ritual, never a stall |
| The full window | 5 s, with a visible pulse | Long enough to decide, short enough to feel like a dare |
| YAK LOCKED onset | Blur in over 1.0 s while vibrance climbs 0.6 → 1.0 in 1.33 s (Retro Rendering's example) | A swell, so the punchline lands as a moment |
| `strain_next` | The HUD label changes the same frame, with no world reaction | A choice of what to smoke is a menu-weight action, not a gameplay beat |
| A second press inside `hit_gap_s` | Ignored silently: no sound, no meter movement | A mash must not read as a bug; the first hit's animation just plays out |

**Feel risks to watch in playtest:** the hit hold nagging a player who smokes while paddling to shade (the Puff-Go is the fix the game sells, by design); the 60 s YAK LOCKED dragging (the sketch used 18 s); the full window being missed because the meter pulse is too quiet.

## UI Requirements

This system has no screen of its own. It needs the HUD and Catch Banner to show:

- **The Chill Meter bar** in Chill lime `#9FE870`, with fixed ticks at 25, 50 and 75 (the band edges), the state word beside it (SOBER, CHILL, HIGH, STONED, ZONKED, YAK LOCKED), and a leaf icon. It sits in a fixed position, so it is readable without colour (art bible colourblind backups).
- **YAK LOCKED**: the bar in lime-and-white stripes with a lock icon (art bible semantic colours: never pink, which means Lost Legend), the "YAK LOCKED" text, and the seconds left.
- **The full window**: the full bar pulses for `full_hold_s`, with a prompt using the current `smoke` glyph ("F: one more?" or the gamepad glyph, from Settings & Input's active device).
- **The chosen kind**: the strain's pun name, a flower or concentrate icon, and the grams left in the Cooler of that kind. It is shown when it changes and while the meter is above Sober. It shows the `strain_next` glyph when there are two or more usable kinds.
- **The bonus**: a small icon while `yak_bonus_due` is true. A one-line hint on `bonus_withheld` ("Come down a bit first"). A one-line note on `bonus_lapsed`.
- **Refusal lines**, one per `smoke_refused` reason, short and in the game's voice, never scolding: `no_item` ("Nothing to smoke with. Tackle Box, at the dock"), `no_weed` ("Cooler's dry"), `munchies` (Hunger's own maxed line), `yak_locked` ("You're good, bud").
- All text in string tables for localisation, with room for longer translations of the state words.

> **📌 UX Flag — Chill Meter & Smoking**: This system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design` to create a UX spec for each screen or HUD element this system contributes to **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| This document references | Mechanic, value or rule | Where it is defined | Status |
|---|---|---|---|
| State bands, vibrance per state, YAK LOCKED 60 s, last strain takes over, extra hit at 100%, gas mask ×2 | Brief decisions | `design/game-brief.md`, Smoking & the Chill Meter | Decided |
| `chill_state` 1–4, YAK counts as 4; the bonus flag spent at tier 3 or 4 | Catch request inputs; Formula 5 bonus split | `design/gdd/fish-database-spawn-tables.md` | Approved |
| A strain's tier; foreign strain is tier 0; `tier_for` | Rules 1–5 | `design/gdd/strains-unlock-chain.md` | Approved |
| `take_mg`, stack caps, the hit check, `loadout` | Rules 5–9, Formula 3 | `design/gdd/inventory-storage.md` | Approved |
| `resolve`, smoking item factors, flags, `pct_floor` / `pct_cap` | Formulas 1–2, Edge Cases | `design/gdd/gear-item-database.md` | Approved; owed edits (Dependencies) |
| `vibrance`, `yak_blur`, ramp and blur times, the 3:1 shade gap | Rule 7, Formulas 5–6 | `design/gdd/retro-rendering.md` | Approved; owed edit (D-09 answered) |
| `smoke` action; contexts; `game_time_paused` | Rules 1, 6, 17 | `design/gdd/settings-input.md` | Approved; owed `strain_next` row |
| Published state; named paddle holds; `place` | Rules 13, 17, 21 and published state | `design/gdd/player-controller.md` | Approved; owed hold name |
| `day_started`; wake-in-bed; midnight grace | Rules 6, 8, 9 | `design/gdd/day-night-sleep.md` | Approved |
| Mid-day save reloads in the shack | Rule 7 | `design/gdd/save-load.md` | Approved; owed row removal |
| A tangle never uses the bonus | Rule 14 | `design/gdd/casting-tangle.md` | Designed |
| `can_smoke`, Hunger's per-hit cost | Rules 7 and 8, Formula 1 | Hunger, Munchies & Drunk | Approved |
| The catch request, the spent report | — | Bite Timing | Not written |
| YAK LOCKED needle difficulty | Rule 11; Formula 1 (`yak_speed_mult` 1.25) | Reel-in Needle | Written 2026-11-23 (Reel-in Needle Approved 2026-11-23) |
| D-09, D-11, D-14, D-20, C-02 | Cross-GDD findings | `design/gdd/gdd-cross-review-2026-11-17.md`; systems index constraints table | Answered here (rules 2, 6, 11, 15, 16) |
| Sketch values | Per hit, drain, window, grams | `prototypes/catch-n-burn/config.js` | Reference |

## Acceptance Criteria

Checked against the QA lens in this session: every core rule and every formula has a criterion, formula criteria test a boundary as well as a typical value, each THEN is a number, a state or a signal, and AC-26 to AC-30 check interactions with other systems. Unless a criterion says otherwise, the fixture is: Lil' Puffin' Pond; the starting kit (One Hitter equipped, no mask, Rental Kayak); a Cooler holding 7,000 mg of the pond's Reggie flower (Bluegill Dream); the defaults in Tuning Knobs; no gear `chill_drain` modifier; Hunger answering `can_smoke` true; fakes for Bite Timing and Hunger where named. Times are game time, with float comparisons to 0.01.

**Hits and refusals**

- **AC-1** (Logic, rules 1 and 3, Formulas 1 and 2) — **GIVEN** the fixture, Sober, in the Kayak state, **WHEN** `smoke` is pressed once, **THEN** the Cooler holds 6,900 mg, the meter is 13.0, the state is Chill, `strain_in_effect` is Bluegill Dream, exactly one `smoked(player, Bluegill Dream, 13.0, 100)` is raised, and the hold `smoking` is up. **WHEN** `smoke` is held down for 3 s, **THEN** still only one hit has happened.
- **AC-2** (Logic, rule 2) — **GIVEN** the fixture, **WHEN** `smoke` is pressed in each case below, **THEN** no weed is taken, the meter is unchanged, and the signal is as listed: Player Controller state Boarding, Disembarking or Capsized → no signal; YAK LOCKED → `smoke_refused(yak_locked)`; `can_smoke` false → `smoke_refused(munchies)`; smoking slot empty with the Gas Mask equipped → `smoke_refused(no_item)`; Cooler holding no strain → `smoke_refused(no_weed)`. **GIVEN** On foot, and separately In Bed, **THEN** the hit happens as in AC-1 except that no hold is taken.
- **AC-3** (Logic, rule 3 step 1, edge case) — **GIVEN** the Cooler's only Reggie stack holds 40 mg, **WHEN** `smoke` is pressed, **THEN** the meter rises by 13.0, `smoked` reports `mg_taken` 40, and the stack is gone. **WHEN** `smoke` is pressed again with no other usable kind, **THEN** `smoke_refused(no_weed)` and nothing changes.
- **AC-4** (Logic, rule 3 step 2) — **GIVEN** meter 40 under Reggie, and Trout Runtz (Top Shelf) flower in the Cooler and chosen, **WHEN** `smoke` is pressed, **THEN** the meter is 66.0 and `strain_in_effect` is Trout Runtz (the last smoked takes over; the meter carries on).

**Choosing a kind**

- **AC-5** (Logic, rule 4) — **GIVEN** Cooler slots in order: Reggie flower, a food, Trout Runtz flower, Reggie flower, Trout Runtz concentrate, and the One Hitter, **WHEN** `strain_next` is pressed three times from Reggie, **THEN** the chosen kind is Trout Runtz flower, Reggie flower, Trout Runtz flower: each kind once, and the concentrate is skipped. **GIVEN** the Dab Rig instead, **THEN** the only usable kind is Trout Runtz concentrate, and a `strain_next` press changes nothing and raises nothing.
- **AC-6** (Logic, rule 4, edge case) — **GIVEN** the chosen kind is Trout Runtz flower holding 100 mg, the strain in effect is Reggie, and Reggie flower is also in the Cooler, **WHEN** one hit empties Trout Runtz, **THEN** the chosen kind is Reggie flower. **GIVEN** the same press arrives in one step together with `strain_next`, **THEN** the hit uses the kind chosen after `strain_next`.

**Gear and the hit hold**

- **AC-7** (Logic, rule 5, Formulas 1 and 2) — **GIVEN** Trout Runtz with each loadout below, **WHEN** one hit is taken from Sober, **THEN** the meter and `mg_taken` are: One Hitter 26.0 and 100; Beaker Bong 52.0 and 200; Blunt Wrap with Gas Mask 78.0 and 600. **GIVEN** Trout Runtz concentrate, **THEN** they are: Nectar Collector 52.0 and 80; Dab Rig with Gas Mask 100 (from `chill_gain` 156.0, reported unclamped) and 160.
- **AC-8** (Logic, rule 6) — **GIVEN** the Kayak state with `move` thrust held and speed 4.5 m/s, **WHEN** a hit is taken with the One Hitter, **THEN** the hold `smoking` is up for 1.2 s and thrust is ignored for that time, and `look` still turns the view. **GIVEN** the Puff-Go with Trout Runtz concentrate, **THEN** no hold is taken and thrust keeps applying. **GIVEN** On foot, **THEN** no hold is taken. **GIVEN** a capsize 0.5 s into the hold, **THEN** the hold is released at once.
- **AC-9** (Logic, rule 6, edge case) — **GIVEN** a line Waiting (hold `casting` up), **WHEN** a One Hitter hit is taken and 1.2 s pass, **THEN** `smoking` is released and `casting` is still up.

**The meter and its timers**

- **AC-10** (Logic, rules 7 and 8, Formula 3) — **GIVEN** meter 78 under Trout Runtz and no further hits, **WHEN** game time runs, **THEN** the state is Zonked until 6.0 s, Stoned until 56.0 s, High until 106.0 s, Chill until 156.0 s, and at 156.0 s the meter is 0, the state Sober, `strain_in_effect` none, and `sobered` is raised once. **GIVEN** the Full Leaf equipped and meter 100 with no window, **THEN** Sober comes at 250.0 s.
- **AC-11** (Logic, rule 8) — **GIVEN** a solo game and meter 50, **WHEN** 30 s pass with `game_time_paused` true, **THEN** the meter is still 50. **WHEN** 30 s pass in the Phone context, **THEN** it is 35.0. **WHEN** a further 30 s pass in the Cutscene / Loading context (where Scene Flow never runs time in solo; co-op is Day, Night & Sleep Open Question 8), **THEN** it is still 35.0.
- **AC-12** (Logic, rule 9, Formula 3) — **GIVEN** meter 90 under Trout Runtz, **WHEN** a hit brings it to 100, **THEN** it stays at 100.0 for 5.0 s and is 99.5 at 6.0 s. **WHEN** a hit is taken 4.9 s after filling, **THEN** the player is YAK LOCKED. **WHEN** instead it is taken at 5.1 s, **THEN** it is an ordinary hit, the meter returns to 100, and a new 5.0 s window starts.
- **AC-13** (Logic, rule 10, Formula 3) — **GIVEN** YAK LOCKED just started, **THEN** `yak_locked` is true, `yak_blur` is on, `vibrance` is 1.0, `chill_state` is 4, and the meter is 100. **WHEN** `smoke` is pressed at 30 s, **THEN** `smoke_refused(yak_locked)` is raised and the Cooler is unchanged. **WHEN** 60.0 s have passed, **THEN** `yak_ended` is raised, the state is Zonked, the meter is 100 with no window, and it is 99.5 at 61.0 s.
- **AC-14** (Logic, Formula 3, edge case) — **GIVEN** YAK LOCKED with 1.0 s left, **WHEN** one step of `dt` 3.0 s arrives, **THEN** YAK LOCKED has ended and the meter is 99.0. **GIVEN** a full window with 2.0 s left, **WHEN** a step of 5.0 s arrives, **THEN** the meter is 98.5.
- **AC-15** (Logic, Formula 3, boundary) — **GIVEN** a config with `full_hold_s` 0, or `chill_drain_base` 0, or `yak_rearm_pct` 0 or 100, or `grams_base_mg` flower 701, **WHEN** it loads, **THEN** it is refused, naming the value.

**State and vibrance**

- **AC-16** (Logic, Formula 4) — **GIVEN** the meter at 0, 0.01, 24.99, 25, 49.99, 50, 74.99, 75 and 100, **THEN** `chill_state` is 0, 1, 1, 2, 2, 3, 3, 4, 4 and `vibrance` is 0, 0.15, 0.15, 0.30, 0.30, 0.45, 0.45, 0.60, 0.60. **GIVEN** YAK LOCKED, **THEN** they are 4 and 1.0.

**The YAK LOCK bonus**

- **AC-17** (Logic, rule 11) — **GIVEN** Trout Runtz at Lil' Puffin' Pond and the bonus armed, **WHEN** YAK LOCKED starts, **THEN** `yak_bonus_due` is true and `bonus_raised` is raised once. **GIVEN** Silver Smoke (tier 4), **THEN** the same. **GIVEN** Bluegill Dream or Devil Driftwood (tier 1 or 2), **THEN** no flag is raised and the bonus is no longer armed.
- **AC-18** (Logic, rule 11, Formula 5) — **GIVEN** Trout Runtz with the Dab Rig and Gas Mask, the bonus raised at t = 0 s and then spent, **WHEN** the player fills the meter and takes the extra hit at t = 150 s (the meter has not been below 50), **THEN** YAK LOCKED starts, no flag is raised, and `bonus_withheld` is raised once. **WHEN** instead they wait until the meter drops below 50 (t > 160.0 s) and then fill it and take the extra hit, **THEN** the flag is raised.
- **AC-19** (Logic, rule 11) — **GIVEN** the bonus raised, **WHEN** a fake Bite Timing reports a catch that spent it, **THEN** `yak_bonus_due` is false. **WHEN** it reports the bonus not spent (a Lost Legend took the cast), **THEN** it stays true. **WHEN** it reports only a tangle (`line_tangled`, no catch), **THEN** it stays true.
- **AC-20** (Logic, rule 11, edge cases) — **GIVEN** the bonus raised under Trout Runtz, **WHEN** each of the following happens, **THEN** `yak_bonus_due` becomes false with that reason: the meter reaches 0 → `sober`; a Reggie hit → `tier`; leaving the pond → `left_pond`; `day_started` → `reset`. **WHEN** instead a Silver Smoke hit is taken, **THEN** it stays true.

**Resets, saves and co-op**

- **AC-21** (Logic, rule 13) — **GIVEN** YAK LOCKED with the bonus raised and the hold `smoking` up, **WHEN** `day_started` is raised, **THEN** the meter is 0, the state is Sober, `yak_locked` is false, `yak_blur` is off, the flag is false and the bonus is armed, and the hold is released. **GIVEN** the blackout's wake-in-bed routine instead, **THEN** the same.
- **AC-22** (Integration, rule 13, with Save/Load) — **GIVEN** meter 70 under Trout Runtz, **WHEN** the player uses Turn & Burn and loads the save with Repack, **THEN** the meter is 0 and the bonus is armed, and the save file holds no section for this system.
- **AC-23** (Logic, rules 16 and 17) — **GIVEN** two players, **WHEN** player 1 takes three Trout Runtz hits, **THEN** player 2's meter, state, vibrance and Cooler are unchanged. **WHEN** `apply_shared_hit(player 2, Trout Runtz, 26.0, player 1)` is called, **THEN** player 2's meter rises by 26.0, their strain in effect is Trout Runtz, their Cooler is unchanged, and no hold is taken for player 2. **GIVEN** Trout Runtz is not unlocked for player 2 (the session's log), **WHEN** the same call is made, **THEN** player 2's meter still rises by 26.0 but their strain in effect is none, `tier_for` gives 0, and a YAK LOCKED they reach raises no bonus flag.
- **AC-24** (Logic, rule 17) — **GIVEN** any meter state, **WHEN** it is serialised for another peer, **THEN** it holds only the meter value, the strain id, `yak_left_s`, the window time left, the bonus flag and whether it is armed, and a peer rebuilding from it publishes the same `chill_state` and `yak_locked`.

**Cross-system and Pillar 1**

- **AC-25** (Integration, rule 14, with Strains & Unlock Chain) — **GIVEN** the Top Shelf strain of Lake Winnipe-SMOKE-ee smoked at Lil' Puffin' Pond to 78, **THEN** `chill_state` is 4 and `vibrance` 0.60, and Strains' `tier_for` gives tier 0 for the catch request. **WHEN** YAK LOCKED starts, **THEN** no bonus flag is raised.
- **AC-26** (Integration, rules 11 and 14, with Bite Timing and Fish Database, seeded) — **GIVEN** Reggie at Zonked with the Dab Rig and Gas Mask, **WHEN** YAK LOCKED starts and 1,000 catches are requested through Bite Timing, **THEN** every one is Common or Uncommon and none reports the YAK LOCK bonus spent (Pillar 1: gear and YAK LOCKED never open a rarity).
- **AC-27** (Integration, rule 12, with Hunger, Munchies & Drunk; its AC-24 is the matching check) — **GIVEN** Munchies maxed, **WHEN** `smoke` is pressed, **THEN** no hit happens. **GIVEN** Munchies fills while the meter is at 60, **THEN** the meter keeps draining at 0.5 points/s and is not reset.
- **AC-28** (Integration, rule 15, with Retro Rendering) — **GIVEN** Sober, **WHEN** a Reggie hit is taken, **THEN** Retro Rendering's `v_target` becomes 0.15 the same frame, and its shown vibrance reaches 0.15 after 0.5 s.
- **AC-29** (Integration, rule 2 and new action, with Settings & Input; waits on its owed row) — **GIVEN** the default bindings, **WHEN** Q, or D-pad right on a gamepad, is pressed in the Gameplay context, **THEN** `strain_next` is delivered. **WHEN** it is pressed in the Phone context, **THEN** nothing is delivered.
- **AC-30** (UI, retained screenshot, needs HUD and Retro Rendering) — **GIVEN** YAK LOCKED on the pond at noon, **WHEN** a screenshot is taken 2 s in, **THEN** the world is blurred and saturated, the HUD and "YAK LOCKED" text are crisp, and the shade is still visibly darker than lit water. Retain in `production/qa/evidence/`.
- **AC-31** (Performance) — **GIVEN** four players' meters running, **WHEN** profiled on the Steam Deck, **THEN** this system's per-frame update takes under 0.05 ms in total.

**Added at the first design review (2026-11-22)**

- **AC-32** (Logic, rule 2 check 7, rule 6, Formula 5) — **GIVEN** the fixture in the Kayak state, **WHEN** `smoke` is pressed at 0.0 s and again at 0.3 s, **THEN** one hit has happened (Cooler 6,900 mg, meter 13.0) and the second press raised no signal and used nothing. **WHEN** it is pressed again at 0.7 s, **THEN** a second hit happens (meter 26.0, Cooler 6,800 mg) and the `smoking` hold is released at 1.9 s, not 1.2 s. **GIVEN** the Puff-Go with Trout Runtz concentrate, **WHEN** two presses arrive 0.3 s apart, **THEN** one hit happens. **GIVEN** a config with `hit_gap_s` 0.1 or 2.1, **WHEN** it loads, **THEN** it is refused, naming the value.
- **AC-33** (Logic, rule 4, edge cases) — **GIVEN** meter 40, the Dab Rig equipped and Trout Runtz concentrate chosen, with Trout Runtz flower also in the Cooler, **WHEN** the One Hitter is equipped at the dock, **THEN** the meter is still 40 and the chosen kind is Trout Runtz flower. **GIVEN** a Cooler stack naming a strain id absent from the data, **THEN** `strain_next` skips it, it is never smoked and no error is raised.
- **AC-34** (Logic, rule 9, edge case) — **GIVEN** a full window with 0.01 s left, **WHEN** one step of 0.02 s arrives together with a `smoke` press, **THEN** the window has already ended and the hit is ordinary: the meter is back at 100.0, a new 5.0 s window starts, and the player is not YAK LOCKED.

**Playtest questions (not pass/fail):** does three hits to Zonked on Top Shelf feel like the right effort; does the 5 s window make the extra hit a choice rather than an accident; is 60 s of YAK LOCKED funny or a slog (the sketch tested 18 s); does `strain_next` stay out of the way; is 1.2 s of hit hold noticeable without being a nag.

**Gaps found by the QA lens, left open:** AC-29 cannot pass until the Settings & Input `strain_next` row exists. The size of "a tougher needle" in YAK LOCKED has no criterion here because Reel-in Needle owns it (its AC-11). AC-31's 0.05 ms budget is an estimate with no project performance budget to source it from.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **YAK LOCKED's length.** 60 s is the brief's decision (owner confirmed 2026-11-22); the sketch the owner played used 18 s. Check whether 60 s of a harder needle is funny or a slog. | Owner | First Godot playtest |
| 2 | **Turn & Burn re-arms the bonus.** A load starts Sober and armed (rule 13), so quitting and reloading can beat the 161 s re-arm. Accept it (solo only, costs a load and the trip out), or save `armed` and the time since the last YAK LOCKED in a small player section. | Owner, with Save/Load | Before Alpha (Multiplayer makes saves shared) |
| 3 | ~~**How much tougher is the needle in YAK LOCKED, and does a YAK LOCKED that starts mid-catch affect that catch?**~~ **Closed 2026-11-23 (owner, Reel-in Needle rule 11):** the needle is 1.25× faster for a fight that starts under YAK LOCKED, read once at the start; one that starts mid-fight does not touch that fight. | Reel-in Needle doc | Closed |
| 4 | ~~**Does Hunger's cost per hit scale with `chill_gain` or `mg_taken`, or is it flat?**~~ **Closed 2026-11-22 (owner, Hunger, Munchies & Drunk rule 8)**: it scales with `chill_gain` (0.7 Hunger or 1.0 Munchies per point), capped at 50 a hit. Original question: A flat cost would make the Dab Rig and Gas Mask (×6 chill) cheap in Hunger per point of Chill, weakening the anti-spam balance the Gear loop check counts on. | Hunger, Munchies & Drunk doc | Next design (15th) |
| 5 | **Up to 7 YAK LOCK bonuses a day** with the defaults (Formula 5). Is the re-arm enough, or does Economy's repeat-price damper also need to bite? **Answered 2026-11-23:** both apply; a repeat Legendary pays ×0.6 a sale, down to ×0.4 (Economy Formula 2). | Economy doc, with the owner | Closed (playtest still checks the pace) |
| 6 | **Concentrate gives 2.5 to 3.75 times the chill per milligram of flower, and the Glass Pipe matches the One Hitter's chill per gram with a bigger hit** (Formula 2 table). Price them so the ladder still has a place for each (cross-GDD review D-02). **Partly answered 2026-11-23:** concentrate costs ×3 flower per gram (Economy Formula 4), roughly even on chill per dollar; the smoking-item ladder stays open (Economy Open Question 3). | Economy doc | Alpha, with Jane's stock |
| 7 | ~~**Gamepad layout.**~~ **Closed 2026-11-22 (owner, Hunger, Munchies & Drunk rule 9)**: the D-pad is right = `strain_next`, left = `eat`. Multiplayer's emote takes a free slot when it is written. | Settings & Input owner | Done |
| 8 | **What a friend sees of another player's high** beyond the item and smoke on their avatar (a nameplate state, the "YAK LOCKED" text over their head). | HUD & Catch Banner, Multiplayer docs | Alpha |
| 9 | **Interaction's greyed-out "Line is out" text** during a hit hold (owed edit 4). Pick hold-specific text or none. | Interaction (E) owner | Next Interaction revision |
