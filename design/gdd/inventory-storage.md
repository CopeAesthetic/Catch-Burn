# Inventory & Storage

> **Status**: **Approved 2026-12-01** (fifth review, lean, 0 blocking: the W-1 change to rule 11 and AC-27 confirmed against Save/Load rule 14, Day, Night & Sleep rule 8 and Hunger rule 14). Before that: Approved 2026-12-01 (fourth review, lean, 0 blocking: the C2-01 fix confirmed). Before that: Needs Revision 2026-11-30 (`/review-all-gdds` Run 3, blocker C2-01, fixed the same day; see `design/gdd/gdd-cross-review-2026-11-30.md`). Before that: Approved (third `/design-review` 2026-11-22, lean: APPROVED, 0 blockers, 7 recommended items open; earlier reviews the same day: NEEDS REVISION with 2 blocking and 8 recommended, then 1 blocking and 7 recommended, all revised. See `design/gdd/reviews/inventory-storage-review-log.md`)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-12-01 (fifth design review: in-session scope and the returning guest's catch-up carried into rule 1, the Interactions and Dependencies tables, Edge Cases, Cross-References and Open Question 12; AC-27's guest record gains a junk). Earlier 2026-12-01 (W-1: an absent guest's stringer spoils once on restore, rule 11, AC-27). Earlier 2026-12-01 (design review: owed edits 2 and 3 marked made, Open Questions 4 and 5 closed, stale grams-per-hit notes in Formula 3 and AC-22). Before that 2026-11-30 (AC-15 matches rule 10; cross-GDD review C2-01)
> **Last Verified**: 2026-11-22
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Inventory & Storage is where everything a player owns sits: the stringer of fish on the water, the Cooler of weed and snacks, the Tackle Box loadout and the gear they own, and the unlimited dresser and fridge at home. It decides what fits (a full stringer keeps the best fish; each Cooler slot holds one capped stack), carries out spoilage and the blackout, and gives every other system the player's loadout. It is why a bigger Cooler or stringer matters, and why the player paddles home.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Gear & Item Database; Fish Database & Spawn Tables; Day, Night & Sleep; Interaction (E); Reel-in Needle (soft: Strains & Unlock Chain, Settings & Input, Save/Load)`

## Overview

Inventory & Storage covers everything a player holds and where it is kept. Each player has six containers: the **stringer** (fish and junk, carried on the water and on foot), the **Cooler** (the strains and food taken out on the water), the **Tackle Box** (five equipped slots), the **gear owned** (every rod, lure, smoking item and ladder step, kept for good), and two home stores with no limit, the **dresser** (weed, and cosmetics later) and the **fridge** (food and beer). This system decides what fits where. It carries out every move between containers, answers the Tackle Box and the Cooler on the dock, marks fish spoiled at the overnight, empties the stringer and the Cooler at a blackout, and gives every other system the player's loadout. The player meets it as the Smoke & Tackle and Stash menus, as the stringer filling up on the water, and as the reason to paddle home. It defines no item (Gear & Item Database, Fish Database & Spawn Tables, Strains & Unlock Chain), no price (Economy) and no box (Deliveries & Drop Box). Without it, a catch has nowhere to go, smoking has nothing to burn, and a bigger Cooler or stringer means nothing.

## Detailed Design

### Core Rules

*`economy-designer`, `systems-designer` and `game-designer` not consulted for this section — Lean mode. Review manually before production.*

**The containers** (one set per player)

| Container | Holds | Capacity | Changed where |
|---|---|---|---|
| Stringer | Catch results (fish and junk), one per slot | `stringer_slots` from the loadout (Rope 5 → Chain 8 → Wire Fish Basket 12 → Floating Livewell 18; Gear Formula 3) | Filled by landing a catch (rule 3). Emptied at The Drop Box, by Quick Sell, by keep-the-best, or by a blackout (rule 12) |
| Cooler | Stacks: one strain-and-form, or one food, per slot | `stash_slots` from the loadout (Lunchbox 4 → Hard-Side 6 → Marine 9 → "Big Chill" 12; Gear Formula 3); each stack up to its kind's cap (Formula 3) | Loaded and unloaded only in the Stash menu, on the dock (rule 6). On the water it is only used up (rule 7) |
| Tackle Box | Rod, line, lure, smoking item, mask | 5 slots, one item each (Gear & Item Database, "Equipping and owning") | Only in the Smoke & Tackle menu, on the dock (rule 8) |
| Gear owned | Every gear item the player owns, ladder steps included | No limit | Starting kit, purchase (Shop), debug toggle. Never removed (rule 10) |
| Dresser | Strain stacks (cosmetics later, Cosmetics) | No limit (brief) | Deliveries add to it (rule 13); Stash moves stacks between it and the Cooler |
| Fridge | Food and beer | No limit (brief) | Deliveries add to it (rule 13); Stash moves food. Beer never leaves it (Gear: beer is fridge only) |

**Ownership and saving**

1. **Everything here is per player.** In co-op each player's six containers sit in their own player record (Save/Load rule 9), and none of it is world state. The Drop Box and what is in it belong to Deliveries & Drop Box. Each player's Tackle Box and Cooler are answered on that player's own machine (Interaction rule 15). *Provisional, for Multiplayer to settle (Open Question 12):* the host applies landings, keep-the-best, spoilage, the blackout and `take_mg` / `take_food` to the containers of every player in the session, and a returning guest's catch-up when their record is restored (rule 11), as it does for the Fishing Log, and a guest's Stash and equip changes are made on their own machine and sent to the host before the wake-up save.

2. **Only plain values are saved** (Save/Load rule 9; Gear: stable ids only). A catch is saved as its pond-entry or junk id, its rarity, weight, weight fraction (0 to 1), trophy flag, spoiled flag, appraised flag (false when landed; Economy rule 10) and the day it was landed. **The stringer is saved as an ordered list, oldest landing first** (rule 3), so "earliest landed" survives a save and a load. A stack is saved compactly, as a strain `id`, a form (flower or concentrate) and its amount in whole milligrams (about 12 to 15 bytes), or as a food id and a count. The dresser holds one stack per strain and form, so at most 256 of them (128 strains in two forms; Strains & Unlock Chain rule 1). The compact format is what keeps the worst case inside AC-26. Gear is saved as the ids owned and the id in each Tackle Box slot.

**The stringer**

3. **Landing a catch.** When Reel-in Needle announces a fish landed, with the Fish Database's catch result, the Fishing Log logs it whatever happens next (Fishing Log & Unc: logged when landed). This system then puts the catch in a free stringer slot. If the stringer is full, **keep-the-best** decides (owner decision 2026-11-22; Formula 2): if the new catch outranks the lowest-ranked catch on the stringer, that one is let go and the new one is kept; otherwise the new one is let go. Nothing is asked of the player and no menu opens on the water. **The stringer is an ordered list, oldest landing first.** A kept catch is appended at the end; a bumped catch is removed from the list, so list order is always landing order and "the earliest landed among equals" is the one nearest the front. This system emits events so the HUD can say what happened: a catch that fits, or that outranks the lowest, emits `catch_kept(player, catch)`; a catch that is not kept emits `catch_let_go(player, catch, reason)` with `stringer_full`; **a bump emits two events, in this order: `catch_let_go(player, lo, bumped)`, then `catch_kept(player, new)`**, which is what lets the HUD say "Let the Pumpkinseed go: kept your Rare". **A Lost Legend never goes on the stringer**: it is photographed and released (Fish Database, "How a cast becomes a catch", step 7), so it takes no slot and keep-the-best never sees it.

4. **Junk** takes a stringer slot like a fish, ranks below every fish in keep-the-best, and never spoils (Day, Night & Sleep rule 8 touches fish only).

**The Cooler**

5. **Stacks.** One Cooler slot holds one kind, up to that kind's stack cap (owner decision 2026-11-22: one kind, capped stack; Formula 3). A kind is one strain in one form, or one food. Flower and concentrate of the same strain are two kinds (Strains & Unlock Chain rule 2). One kind may fill several slots. Adding a kind fills its stacks that are not full before it takes an empty slot, the fullest non-full stack first (so a kind never holds more than one part-full stack after an add). Beer never goes in the Cooler.

6. **The Stash menu** (at the Cooler, on the dock only) moves amounts between home and the Cooler, either way: grams in steps of `gram_step_mg` (Formula 3), food by count. Strains come from and go back to the dresser; food comes from and goes back to the fridge. A move that does not fit moves as much as fits and says so. **No remainder is ever stranded**: a stack can hold any whole milligram (smoking takes odd amounts), so besides the step the menu offers "All", and a step larger than what the source holds moves what it holds (Formula 4's `min`). Nothing in the Cooler can be changed from the water; it can only be used up there.

7. **Using things up.** Chill Meter & Smoking takes weed with `take_mg(player, strain, form, mg)`, where `mg` is a whole number of milligrams (Formula 3's `grams_per_hit_mg`). Hunger, Munchies & Drunk takes food with `take_food(player, food, source)`, one at a time, naming the source: the Cooler on the water, the Cooler or the fridge at home; beer goes the same way, as `take_food(player, beer, fridge)`. Hunger also asks `first_food(player)`, the first food kind in the Cooler's slot order (or none), to know what its `eat` action eats, and calls `top_up_home(player, food, floor)` each morning, which adds only what is missing to bring that food in the fridge up to `floor` and returns the amount added; it never removes anything (Hunger, Munchies & Drunk rules 10 and 15). This system removes as much as it holds, up to the amount asked, and returns what it removed. A stack that reaches 0 frees its slot. **Whether the player may smoke or eat is never this system's call**: Chill Meter and Hunger decide, and decide what a short amount means.

**The Tackle Box and gear owned**

8. **Equipping.** Only owned items can be equipped, each in the slot of its kind and in one slot at a time. The rod slot can be swapped but never emptied; the others can be emptied (Gear & Item Database). A change takes effect at once.

9. **The loadout.** `loadout(player)` returns the five Tackle Box slots and the best owned step of each ladder (Cooler, stringer, kayak). Callers pass it to Gear's `resolve(stat_key, base, loadout)`. This system finds its own two capacities the same way: `resolve(stringer_slots, 0, loadout)` and `resolve(stash_slots, 0, loadout)` (Gear Formula 3: base 0, so the step's amount is the total).

10. **Owning.** The starting kit (Grandpa's Cane Pole, the One Hitter, the Lunchbox, the Rope Stringer, the Rental Kayak; brief) is granted at New Sesh and at a guest's first join (Save/Load rule 13), with the cane pole and the One Hitter equipped. The same new record's Cooler holds 2 Gas-Station Cheese Puffs, and its fridge gets Hunger's morning top-up (Hunger, Munchies & Drunk rules 15 and 16). Gear is never removed, never worn out and never lost (Gear & Item Database). Owning an item twice changes nothing.

**The overnight and the blackout**

11. **Spoilage.** At the overnight's step 1 (Day, Night & Sleep rule 8), every fish on each player's stringer is marked spoiled. Junk, the Cooler, the dresser and the fridge are untouched. **Only The Drop Box keeps a fish fresh**: no Cooler or stringer step does (owner decision 2026-11-22; closes Day, Night & Sleep Open Question 4). A spoiled fish keeps its slot and sells at the Quick Sell price (brief; Economy). Step 1 touches **players in the session only**: an absent guest's stringer is frozen, and spoils once when their record is restored after a day has passed (`day_number` past the record's `left_day`; Save/Load rule 14; owner decision 2026-12-01, cross-GDD review W-1).

12. **Blackout.** `blackout_clear(player)` empties the stringer and the Cooler. The dresser, the fridge, gear owned and the Tackle Box are untouched (brief: the player loses only the fish they carry and what is in the Cooler). Hunger, Munchies & Drunk calls it.

**Home and the dock**

13. **Deliveries reach home, and the box lets catches go and come back.** Deliveries & Drop Box adds delivered strains to the dresser and food and beer to the fridge with `add_home(player, kind, amount)`, and gear to gear owned with `add_gear(player, id)`, when the player collects from the box (its rule 8), not at the overnight. A catch put in The Drop Box leaves with `remove_catch`; `return_catch(player, catch)` puts one back in a free stringer slot, and returns false and changes nothing if the stringer is full (a take-back is not a landing, so keep-the-best never bumps another catch). At MVP the greybox shack has no dresser or fridge object (brief, MVP frame), but both stores still exist as data, and the Stash menu reads them directly.

14. **The dock objects at MVP.** This system answers `query` and `use` for the Tackle Box and the Cooler itself (Interaction rule 7), until Home & Dock Menus arrives at the Vertical Slice. `query` is always usable with no `text`; `use` opens Smoke & Tackle or Stash for that player. From the Vertical Slice on, Home & Dock Menus owns the screens and this system owns what they hold.

15. **Dock menus keep time running** (owner decision 2026-11-22), as the phone does: the clock runs, the character stands idle, and nothing pauses, solo or co-op (Pillar 5). They run in Settings & Input's **Dock Menu** context: `ui_*` and `menu` live, `phone` not live, game time runs (added 2026-12-14 with ADR-0005, owner decision; cross-GDD review C4-03).

### States and Transitions

The containers have no states: each is just what it holds. The one state is per player, the dock menu:

| State | Meaning | → Next |
|---|---|---|
| **Closed** | No dock menu open | → Smoke & Tackle on `use` of the Tackle Box; → Stash on `use` of the Cooler |
| **Smoke & Tackle** | Equipping (rule 8) | → Closed on `menu` / `ui_cancel` at its first page, or on a forced exit (Settings & Input rule 20: the overnight or a scene load) |
| **Stash** | Moving stacks (rule 6) | → Closed as for Smoke & Tackle |

A forced exit closes the menu and keeps every move already made: a move is done the moment it is chosen, never on closing.

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Gear & Item Database | Item records, slot rules, ladders, the starting kit; resolved `stringer_slots` and `stash_slots` | `loadout(player)` (the caller passes it to `resolve`) | Gear owns what each item is; this system owns what is owned and equipped, and capacity rules |
| Fish Database & Spawn Tables | The catch result (fish or junk, entry, rarity, weight, weight fraction, trophy) | — | The Fish Database owns the catch; this system holds it |
| Reel-in Needle (Designed 2026-11-23) | `fish_landed(player, catch_result)` | `catch_kept` / `catch_let_go` | The Needle announces the landing (its rule 8) |
| Fishing Log & Unc | — (it hears the same "fish landed" event) | — | The log logs every landed fish, kept or let go |
| Strains & Unlock Chain | A strain's `id` and form as a stack's identity | — | Strains own the strain; this system owns the stack |
| Chill Meter & Smoking (Approved) | `take_mg(player, strain, form, mg)` | Milligrams removed; what the Cooler holds | Chill Meter decides whether a hit happens |
| Hunger, Munchies & Drunk (Approved) | `take_food(player, food, source)`; `blackout_clear(player)`; `first_food(player)`; `top_up_home(player, food, floor)` | Food removed; the first food kind; the amount added | Hunger decides whether eating happens, and calls the blackout |
| Day, Night & Sleep | Overnight step 1 trigger | Spoiled flag on every stringer fish of each player in the session, done before step 2 starts | Day, Night & Sleep owns when; this system owns which fish |
| Deliveries & Drop Box (Designed 2026-11-23) | `add_home(player, kind, amount)` and `add_gear(player, id)` when the player collects; `remove_catch(player, slot)` when a catch is put in The Drop Box; `return_catch(player, catch)` when it is taken back | The stringer's contents | Deliveries owns the box and its stand-in order screen |
| Economy (Approved 2026-11-23) | Quick Sell: `remove_catch`; Appraise sets a catch's appraised flag | Each catch's facts, for its price | Economy owns every price (its rules 5–10) |
| Interaction (E) | `query` / `use` on the Tackle Box and the Cooler (MVP) | `usable` (always true), the menu opened | Interaction owns the prompt; this system answers it at MVP |
| Home & Dock Menus *(VS, not designed)* | Menu requests | Container contents and moves | It owns the screens from the Vertical Slice on |
| Settings & Input | `ui_*`, `menu`; forced exits (its rule 20) | A dock-menu context request (provisional, rule 15) | Settings & Input owns contexts |
| Player Controller | — | The kayak step, inside the loadout | Player Controller owns the kayak base values |
| Save/Load (Repack) | On load: each player section; on a returning guest's restore after a day has passed, the catch-up (rule 11: their stringer fish marked spoiled; Save/Load rule 14) | Player sections only: stringer, Cooler, Tackle Box, gear owned, dresser, fridge | Save/Load owns the envelope; this system owns the sections |
| Shop (Jane) *(Alpha, not designed)* | Purchases: `add_gear(player, id)` | What is owned (so the shop does not sell it twice) | The shop owns stock and the sale |
| Cosmetics *(Full Vision, not designed)* | — | The dresser holds cosmetics later | Cosmetics owns them |
| HUD & Catch Banner (Designed 2026-11-23) | — | `catch_kept`, `catch_let_go`; stringer count and capacity | The HUD draws them |
| Multiplayer *(Alpha, not designed)* | — | Per-player containers, answered locally | Multiplayer carries them |

## Formulas

*`systems-designer` lens applied in this session (every variable worked at its minimum, maximum and 0); `economy-designer` not consulted — Lean mode. Starting values are owner-approved proposals (2026-11-22), not balance.*

**Units.** Grams are held as whole milligrams (an integer), so the smoking factors (×0.5 to ×3 on a strain's base with the shipped gear: the One Hitter's 0.5 up to a 1.5 item with the Gas Mask's ×2; Gear Formula 1 and its table) never leave floating-point crumbs. `take_mg` takes and returns whole milligrams, so nothing is rounded. Food is a count.

### Formula 1: Capacity

The capacity formula is defined as:

`capacity(c) = resolve(key_c, 0, loadout(player))`, where `key_c` is `stringer_slots` for the stringer and `stash_slots` for the Cooler

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `key_c` | stat key | `stringer_slots` or `stash_slots` | constant | Gear's ladder key for the container |
| `0` | int | 0 | constant | The base: a ladder key's base is 0, so the best step's flat is the whole capacity (Gear Formula 3) |
| `loadout(player)` | loadout | — | calculated (rule 9) | The player's best owned step of each ladder |
| `capacity(c)` | int | stringer 5–18; Cooler 4–12 with the shipped ladders | calculated | Slots in that container |

**Output Range:** stringer 5 (Rope) to 18 (Floating Livewell); Cooler 4 (Lunchbox) to 12 ("Big Chill"). Never 0: every ladder has a starter (Gear data rule 5), and this system adds a load check that each starter step's flat is at least 1. Capacity never shrinks, because ladders never step down (Gear Edge Cases).
**Example:** a player who owns the Rope and Chain Stringers: best step Chain, `resolve(stringer_slots, 0, loadout)` = 0 + 8 = 8 slots.

### Formula 2: Keep rank

The keep_rank formula is defined as:

`keep_rank(c) = (fresh(c), rarity_index(c), trophy(c), weight_fraction(c))`, compared left to right (the first unequal term decides)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `fresh(c)` | int | 0–2 | calculated | 2 for a fresh fish, 1 for a spoiled fish, 0 for junk |
| `rarity_index(c)` | int | 0–4 | catch result (Fish Database) | Common 0, Uncommon 1, Rare 2, Epic 3, Legendary 4; junk 0 |
| `trophy(c)` | int | 0–1 | catch result | 1 if the catch is a trophy |
| `weight_fraction(c)` | float | 0–1 | catch result | How far up its entry's weight range the catch sits; junk 0 |

**The full-stringer decision** (rule 3): let `lo` be the catch with the lowest `keep_rank` on the stringer, the earliest landed among equals. If `keep_rank(new) > keep_rank(lo)`, `lo` is let go (reason `bumped`) and the new catch takes its slot. Otherwise the new catch is let go (reason `stringer_full`). A tie keeps what the player already has, so equal catches never churn. "Lowest" means lowest `keep_rank`; the order of landing only breaks a tie between catches whose ranks are exactly equal, and is the stringer's list order (rule 3).

**Output Range:** a total order on every catch the stringer can hold. The lowest possible rank is junk (0, 0, 0, 0) and the highest a fresh Legendary trophy at the top of its range (2, 4, 1, 1.0). Lost Legends never reach it (rule 3). The order spoiled-first, then rarity, trophy, weight is the owner's (2026-11-22).
**Examples:**
- A full Rope Stringer of five fresh Commons; a fresh Rare lands. `lo` is the Common with the lowest weight fraction (say 0.12). (2, 2, 0, …) > (2, 0, 0, 0.12), so that Common is let go and the Rare kept.
- The same stringer, next morning, all five spoiled: four Commons and a Legendary. A fresh Pumpkinseed lands. Every spoiled fish ranks below the fresh one, and `lo` is the lowest-ranked spoiled fish: a spoiled Common (the lowest weight fraction), not the Legendary, because (1, 0, 0, …) < (1, 4, 0, …). So that Common is let go. Only when every fish on the stringer is a spoiled Legendary of equal rank does the earliest landed one go. The player can avoid losing any by dropping spoiled fish in The Drop Box before heading out.
- A full stringer of fresh fish; an old boot comes up. (0, 0, 0, 0) is below every fish, so the boot is let go.

*Provisional:* the rank stands in for what a catch will sell for. When Economy defines sale values, it may replace this order (Open Questions).

### Formula 3: Stack caps and the hit check

The stack_cap formula is defined as:

`stack_cap(kind) = flower_cap_mg` for a strain's flower, `conc_cap_mg` for a strain's concentrate, `food_cap` for a food

and every strain must pass this load check, in each form (grams per hit from Chill Meter & Smoking Formula 2):

`hits_per_stack = stack_cap(form) ÷ grams_per_hit_mg(strain, form, reference loadout(form)) ≥ min_hits_per_stack`

The **reference loadout** is the lightest way to use that form with nothing extra equipped. For **flower** it is the starting kit (the One Hitter, no mask). For **concentrate** it is the item flagged "needs concentrate" with the lowest grams factor, with no mask (the Nectar Collector at ×1.0 with the shipped gear), because the starting kit has no item that can smoke concentrate (Gear's table).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `flower_cap_mg` | int | 1,000–28,000 mg (start 7,000: a quarter ounce) | data file | Most flower of one strain in one Cooler slot |
| `conc_cap_mg` | int | 250–14,000 mg (start 2,000) | data file | Most concentrate of one strain in one Cooler slot |
| `food_cap` | int | 1–20 (start 5) | data file | Most of one food in one Cooler slot |
| `gram_step_mg` | int | 100 mg up to the smaller of the two gram caps (start 500) | data file (registry) | The step a Stash move uses for grams |
| `reference loadout(form)` | loadout | — | calculated (see above) | The loadout the hit check assumes for a form |
| `grams_per_hit_mg` | int | > 0 | calculated (Chill Meter's base × Gear Formula 1) | Milligrams one hit takes (Chill Meter & Smoking Formula 2: 100 mg flower with the One Hitter, 80 mg concentrate with the Nectar Collector, at its defaults) |
| `min_hits_per_stack` | int | 5–100 (start 20) | data file | Fewest hits one full stack must give with the reference loadout |
| `hits_per_stack` | float | ≥ `min_hits_per_stack` | calculated | Hits a full stack gives with the reference loadout |

**Output Range:** a cap per kind inside its range. A cap of 0 would make the Cooler hold nothing, so every cap is at least its minimum. A `gram_step_mg` larger than the smallest gram cap would make some moves impossible, so it may not exceed it. A failing hit check stops the load and names the strain and the form, as Gear's data rules do. Chill Meter & Smoking now supplies grams per hit, so the check runs at load (2026-11-22: flower 7,000 ÷ 100 = 70 hits, concentrate 2,000 ÷ 80 = 25 hits, both pass) and the caps are no longer provisional.
**What it asks of Chill Meter & Smoking:** with `conc_cap_mg` 2,000 and `min_hits_per_stack` 20, a strain's concentrate may take at most 100 mg a hit with the Nectar Collector (a concentrate base of 100 mg at ×1.0), and its flower at most 350 mg a hit with the One Hitter (a flower base of 700 mg at ×0.5). If Chill Meter wants heavier hits, `conc_cap_mg` or `min_hits_per_stack` moves, not the check.
**Why these starts:** one starter stack should last about a day's smoking (20 hits or more), so a new player never feels capped. Heavy gear burns grams faster: the Blunt Wrap or Full Leaf with the Gas Mask takes ×3 a strain's base, six times the One Hitter's ×0.5, and the Dab Rig with the Gas Mask takes ×2 (Gear Formula 1 and its table). A heavy smoker empties a stack in a fraction of a day, and a bigger Cooler is worth buying for them. Five food items per slot covers a day's munchies without a full slot of one snack.
**Examples:**
- Flower: if Chill Meter sets a strain's base at 0.5 g a hit, the One Hitter (×0.5 grams) takes 250 mg, so 7,000 ÷ 250 = 28 hits ≥ 20: passes.
- Concentrate: if the concentrate base is 100 mg a hit, the Nectar Collector (×1.0) takes 100 mg, so 2,000 ÷ 100 = 20 hits ≥ 20: passes, exactly on the line. At 150 mg it is 13.3 hits: fails. The Dab Rig with the Gas Mask (×1.0 × 2) would take 200 mg, so a full stack is 10 hits in play; that is the heavy-gear cost, not a failure of the check.

### Formula 4: Room for a move

The room formula is defined as:

`room(kind) = Σ over the kind's stacks in the Cooler of max(0, stack_cap(kind) − amount) + free_slots × stack_cap(kind)`

`moved = min(asked, held_at_source, room(kind))` when moving into the Cooler; `moved = min(asked, held_at_source)` when moving home (home has no limit)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `amount` | int | ≥ 1; above `stack_cap(kind)` only after a cap was lowered (Edge Cases) | calculated | What one existing stack of the kind holds (mg or count) |
| `free_slots` | int | 0 to `capacity(Cooler)` | calculated | Cooler slots holding nothing: `max(0, capacity(Cooler) − stacks held)`, so a Cooler holding more stacks than slots has 0 (Edge Cases, AC-24) |
| `asked` | int | ≥ 1 step | Stash menu | What the player chose to move (a multiple of `gram_step_mg`, a count, or "All", which asks for `held_at_source`) |
| `held_at_source` | int | ≥ 0 | calculated | What the source holds of that kind |
| `moved` | int | 0 to `asked` | calculated | What actually moves |

**Output Range:** 0 to `asked`. `room` is never negative: a stack already above its cap contributes 0, not a negative number, so it neither lends room nor takes any. `moved` is 0 only when the Cooler has no room for the kind or the source is empty; the menu then says so and nothing changes. A partial move fills existing stacks first, then empty slots (rule 5).
**Example:** a Lunchbox (4 slots) holding 5 g of Reggie flower, 3 Gummy Worms, and two empty slots. Room for Reggie flower = (7 − 5) + 2 × 7 = 16 g. Asking for 20 g from a dresser holding 30 g moves 16 g; the Cooler is then three Reggie slots (7, 7, 7 g) and the food slot. Over a lowered cap: the same Lunchbox with one Reggie stack of 8 g (the cap was 10 g and is now 7 g), 3 Gummy Worms and two empty slots has room (max(0, 7 − 8) = 0) + 2 × 7 = 14 g, not 13 g.

**Feedback loop:** a bigger stringer carries more fish per trip, which earns more cash, which buys a bigger stringer. Intended (the store-and-upgrade loop the brief keeps), and bounded by the top step (18) and, more tightly, by the length of the day (Day, Night & Sleep) and the trips home it takes.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**Landing and the stringer**

- **If a fish is landed in the midnight grace**: it goes through rule 3 like any catch, then spoils at the overnight's step 1 (Day, Night & Sleep rule 6 and AC-10).
- **If a fish is landed and the overnight starts on the same frame**: the landing is finished first (the grace waits for the catch to end, Day, Night & Sleep rule 6), so the fish is on the stringer when step 1 runs, and spoils.
- **If the stringer is full and the new catch ties with the lowest one** (Formula 2): the new catch is let go (`stringer_full`). Equal catches never churn.
- **If the stringer is full of junk and a fish lands**: the earliest landed junk is let go (`bumped`), since junk ranks below every fish.
- **If a co-op friend lands a fish**: it goes on their stringer only. A catch always belongs to the player whose line landed it (rule 1).
- **If a Lost Legend is landed**: it is logged and photographed, and never goes on the stringer (rule 3), even with a free slot.
- **If the stringer holds more catches than its capacity** (a ladder value lowered in the data, or a hand-edited save): nothing is removed. The stringer counts as full, and keep-the-best runs against its lowest catch, until it is below capacity.

**Taking and moving**

- **If `take_mg` asks for more than the Cooler holds of that strain and form**: it removes and returns what there is, which may be 0. Chill Meter & Smoking decides what a short or empty hit means (rule 7).
- **If one strain and form fills several slots**: `take_mg` takes from the smallest stack first, so a slot frees up as soon as it can.
- **If `take_mg` asks for 0 or less, or names a kind that is not a strain**: it is refused with an error naming the request, and nothing changes.
- **If `take_food` names a source that holds none of that food**: it returns 0. Hunger, Munchies & Drunk names the source: the Cooler on the water; the Cooler or the fridge at home.
- **If the Cooler has no room for a move into it** (Formula 4, `room` = 0): nothing moves and the Stash menu says "No room in the Cooler".
- **If a move into the Cooler fits only in part**: it moves `room` and the rest stays home (Formula 4). The menu shows what moved.
- **If the player tries to move beer into the Cooler**: refused; beer is fridge only (Gear).

**Equipping and data**

- **If the player tries to equip an item they do not own**: refused. **If they try to empty the rod slot**: refused; the rod can only be swapped (Gear & Item Database).
- **If a smoking item is unequipped while the Chill Meter is running**: allowed (the menu is on the dock). What it means for the meter is Chill Meter & Smoking's.
- **If a save holds a retired gear id**: it loads as an inert item (Gear & Item Database; Save/Load rule 11). If it was equipped, its slot counts as empty, except the rod slot, which falls back to Grandpa's Cane Pole (the starter, always owned).
- **If a save holds a strain or food id the data no longer has** (Strains & Unlock Chain Open Question 7): the stack is kept, shown as "Unknown item", and one warning is logged. It cannot be smoked or eaten, still takes its slot, and can be moved home. This system's answer to that question is a visible note.
- **If a save holds a catch whose pond entry or junk id the data no longer has**: the catch is kept with its saved rarity, weight fraction and flags, so keep-the-best still ranks it. What it sells for is Economy's.
- **If a stack holds more than its kind's cap** (the cap was lowered): it keeps its amount, but nothing more is added to it. It adds 0 to Formula 4's `room`, never a negative number (AC-10).
- **If the Cooler holds more stacks than its capacity** (a ladder value lowered in the data, or a hand-edited save): nothing is removed. `free_slots` is 0, so a kind with a part-full stack can still fill that stack, a kind with none moves 0 ("No room in the Cooler"), and using stacks up frees slots as usual (AC-24).

**The overnight, the blackout and the menus**

- **If a dock menu is open when the overnight or a scene load starts**: it closes, and every move already made is kept (Settings & Input rule 20; States and Transitions).
- **If a blackout happens**: the stringer (spoiled fish included) and the Cooler are emptied. Nothing else changes (rule 12).
- **If a spoiled fish goes into The Drop Box**: it leaves the stringer and is paid at the Quick Sell price (Day, Night & Sleep AC-13; Economy).
- **If the player sleeps with nothing on the stringer**: step 1 marks nothing, and the overnight goes on.

**Co-op**

- **If a guest leaves mid-session**: their containers are copied into their record as they are, without a catch in progress, and written at the host's next save (Save/Load rule 16).
- **If a guest joins for the first time**: they get the starting kit and empty containers, except the 2 Cheese Puffs in the Cooler and the topped-up fridge (rule 10; Save/Load rule 13).
- **If a guest returns after one or more overnights away**: their record was frozen while they were away (rule 11), so their stringer fish are still fresh in the save. When the record is restored (Save/Load rule 14), before they can land, drop or sell anything, every fish on their stringer is marked spoiled once, however many days passed; junk and the Cooler are untouched. A guest who returns the same day catches nothing up.
- **If two players use the Cooler on the same frame**: each opens their own Stash; the containers are per player, so nothing conflicts.

**Things a player could lean on, and why each is bounded**

- **Hiding fish from spoilage**: there is nowhere to hide them. The stringer is the only fish container, and only The Drop Box protects (rule 11). Leaving the session does not hide them either: an absent guest's fish spoil when their record is restored (rule 11; Save/Load rule 14).
- **A blackout to clear the stringer**: it only loses things, never gains them.
- **Keep-the-best as an exploit**: it can only ever raise the stringer's worth; the player's best catches are never lost to a full stringer.

## Dependencies

**This system depends on:**

| System | Hard or soft | What it needs | If it is missing |
|---|---|---|---|
| Gear & Item Database | Hard | Item records, slot rules, ladders, the starting kit, `resolve` for `stringer_slots` and `stash_slots` | No item exists to hold |
| Fish Database & Spawn Tables | Hard | The catch result a stringer slot holds | No catch to hold |
| Day, Night & Sleep | Hard | The overnight's step 1 trigger (rule 11) | Fish never spoil |
| Interaction (E) | Hard at MVP | `query` / `use` routed to this system for the Tackle Box and the Cooler (its rule 7) | The dock menus cannot be opened |
| Reel-in Needle (Designed 2026-11-23) | Hard | `fish_landed(player, catch_result)` (its rule 8) | Nothing reaches the stringer |
| Strains & Unlock Chain | Soft | A strain's `id` and form as a stack's identity (its rule 2) | Stacks have no strain to name |
| Settings & Input | Soft | A dock-menu context that behaves as the Phone context does (rule 15; provisional, not in its table yet) | The menus have no context to open in |
| Save/Load (Repack) | Soft | Player sections (its rule 9); the catch-up on a returning guest's restore (its rule 14) | Nothing persists between sessions |

**Systems that depend on this one:**

| System | Hard or soft | What it needs from here |
|---|---|---|
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`, Approved) | Hard | `take_mg`; what the Cooler holds; the loadout (smoking item, mask); the hit check in Formula 3 is its to pass |
| Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`, Approved) | Hard | `take_food`; `blackout_clear`; `first_food`; `top_up_home` |
| Deliveries & Drop Box (Designed 2026-11-23) | Hard | `add_home`, `add_gear`; `remove_catch` and `return_catch` at The Drop Box; the stringer's contents |
| Economy (Approved 2026-11-23) | Hard | Each catch's facts (rarity, weight, weight fraction, trophy, spoiled, appraised) to price it; `remove_catch` for Quick Sell |
| Shop (Jane) *(Alpha, not designed)* | Hard | `add_gear`; what is owned |
| Home & Dock Menus *(VS, not designed)* | Hard | Every container's contents and moves |
| Cosmetics *(Full Vision, not designed)* | Hard | The dresser as their store |
| Save/Load (Repack) | Hard | This system's player sections (its Interactions row: "Inventory decides which are world and which are player state": all player state) |
| Player Controller | Soft | The kayak step in the loadout (its Dependencies, added at cross-GDD review C-09) |
| HUD & Catch Banner (Designed 2026-11-23) | Soft | `catch_kept`, `catch_let_go`; stringer count and capacity (the "head home" cue, cross-GDD review D-15) |
| Multiplayer *(Alpha, not designed)* | Soft | Per-player containers, answered locally |

**Bidirectional check.**
- Gear & Item Database, Fish Database & Spawn Tables, Day, Night & Sleep, Interaction (E), Strains & Unlock Chain, Player Controller and Save/Load each already list this system.
- **Systems index row 19** listed Gear, Fish Database, Day, Night & Sleep and Interaction. Reel-in Needle, Strains & Unlock Chain (soft), Settings & Input (soft) and Save/Load (soft) are added at this design (2026-11-22).
- **Owed edits to Approved GDDs (for their owners, not edited here; design review 2026-11-22):**
  1. **Settings & Input**: add a dock-menu context row that behaves as the Phone context does (`ui_*` and `menu` live, game time runs, character idle; rule 15; Open Question 2), and say whether `phone` is live there (it closes the Phone context). **AC-19, AC-20 and AC-21 cannot pass until it exists**, and the dock menus cannot be built without it.
  2. ~~**Day, Night & Sleep**: AC-13 and its spoilage edge case give a fish "in the Cooler" and "carried" apart from the stringer; simplify to the stringer (Open Question 4).~~ **Made 2026-11-30** (cross-GDD review C3-04): its AC-13 and edge case are stringer only.
  3. ~~**Save/Load**: its Interactions row says "a world section for The Drop Box"; that section is Deliveries', not this system's (Open Question 5).~~ **Made**: its Inventory row now says The Drop Box is Deliveries & Drop Box's world section.
- **Reel-in Needle** lists this system (designed 2026-11-23). **Not designed yet:** Chill Meter & Smoking, Economy, Shop (Jane), Home & Dock Menus, Cosmetics and Multiplayer must each list this system when they are written.

## Visual/Audio Requirements

Optional for an Economy system; kept short. *`art-director` and `audio-director` not consulted — Lean mode.*

- **The stringer shows.** Catches hang from the kayak's stringer, one per kept catch up to its capacity, built from the fish parts kit (art bible, Section 3) at low detail; junk hangs too (a boot on a stringer is the joke). Each stringer step looks different (rope, chain, wire basket, livewell), from Gear's one model per item.
- **The Cooler and Tackle Box** on the dock use Gear's models; the Cooler model follows the best owned step.
- **Sounds** (Audio owns the mix): a small clip-on when a catch is kept, a splash when one is let go, retro UI clicks for a Stash move and an equip, and a soft refusal blip for "No room in the Cooler" (as Interaction's `use_refused`, never a harsh buzzer).

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:inventory-storage` to produce per-asset visual descriptions, dimensions, and generation prompts from this section.

## Game Feel

Optional for an Economy system. Targets, judged by playtest, not tests:

- **Quick at the dock.** A dock menu opens on the frame `use` lands. Every move and every equip is one press, with no confirmation dialog, because nothing here can lose the player anything (Pillar 2; Interaction rule 10).
- **A full stringer never stings.** The let-go message reads as keeping the better fish, not losing one: "Let the Pumpkinseed go: kept your Rare" (wording the writer's). A player should never feel they must count slots while fishing.
- **The trip home is the cue, not a chore.** A filling stringer and the clock together tell the player when to head home (the HUD's combined cue, cross-GDD review D-15).

## UI Requirements

This system has no screen of its own after the Vertical Slice (Home & Dock Menus owns them); at MVP it owns two plain menus. They must supply:

- **Smoke & Tackle:** the five Tackle Box slots, each with the owned items that fit it, using Gear's item card lines (name, rarity colour, modifier lines, flags). The rod slot has no "empty" choice.
- **Stash:** a Home pane (dresser strains by strain and form; fridge food) and a Cooler pane showing slots used against capacity ("3/4"), each stack's amount (grams to two decimals, so a 250 mg remainder shows as 0.25 g; food by count), moves in `gram_step_mg` or by count with an "All" choice beside the step (rule 6), and "No room in the Cooler" when `room` is 0.
- **HUD (HUD & Catch Banner):** the stringer's count against capacity ("4/5"), and the `catch_kept` / `catch_let_go` events for a short line under the catch banner.
- **"Unknown item"** for a stack whose id the data no longer has (Edge Cases).

> **📌 UX Flag — Inventory & Storage**: this system has UI requirements. In Pre-Production, run `/ux-design` for Smoke & Tackle and Stash (and the stringer line on the HUD) before writing epics. Stories that reference this UI should cite `design/ux/[screen].md`, not this GDD.

## Cross-References

| This document references | Where | What is used | Kind |
|---|---|---|---|
| Gear & Item Database | Item kinds, "Equipping and owning", Formula 1 (`resolve`), Formula 3 (ladders), Edge Cases | Tackle Box slots and the rod rule; ladder steps 4/6/9/12 and 5/8/12/18; `stash_slots`, `stringer_slots` with base 0; beer fridge-only; retired ids; gear never lost | Rule, values |
| Fish Database & Spawn Tables | "How a cast becomes a catch", steps 6–7 and the catch result | The catch result's fields; weight fraction; trophy; a Lost Legend is photographed and released | Data shape, rule |
| Day, Night & Sleep | Rules 6 and 8, AC-10, AC-12, AC-13, Open Question 4 | Spoilage at step 1; the midnight grace; only The Drop Box protects (closes OQ4) | Rule |
| Interaction (E) | Rules 7, 10 and 15 | Inventory answers the Tackle Box and Cooler at MVP; one-press use; personal objects answered locally | Contract |
| Strains & Unlock Chain | Rule 2, Open Question 7 | A stack is a strain `id` plus a form; the answer to OQ7 (a visible "Unknown item") | Data shape |
| Save/Load (Repack) | Rules 9, 11, 13, 14, 16; Interactions row | Player sections, stable ids, inert retired items, a guest's first join, a returning guest's frozen record and catch-up, and leaving | Contract |
| Settings & Input | Rule 20, States and Transitions | Forced exits close the dock menus; a dock-menu context (provisional) | Contract |
| Player Controller | Dependencies (cross-GDD review C-09) | The kayak step in the loadout | Contract |
| Fishing Log & Unc | Detailed Design (logged when landed) | Every landed fish is logged whether or not it is kept | Rule |
| Systems index | "Constraints from the Cross-GDD Review" (D-15) | The HUD's combined "head home" cue reads the stringer count | Constraint |

## Acceptance Criteria

*`qa-lead` lens applied in this session (coverage, testability, boundaries, cross-system). Logic criteria need an automated unit test in `tests/unit/inventory_storage/`; Integration criteria need an integration test with fakes, or a documented playtest; UI criteria need a retained screenshot in `production/qa/evidence/`.*

- **AC-1** (Logic, rule 1) — **GIVEN** two players A and B, each with an empty Rope Stringer, **WHEN** a fish is landed on A's line, **THEN** A's stringer holds 1 catch and B's stringer, Cooler, Tackle Box, gear owned, dresser and fridge are unchanged.
- **AC-2** (Logic, rule 2) — **GIVEN** a player with 3 catches (one spoiled, one trophy, one junk), 2 Cooler stacks (a flower of 5,000 mg and 3 of a food), a non-starter rod equipped and 1 strain in the dresser, **WHEN** the player section is saved and loaded, **THEN** every value is equal to before, the stringer's catches are in the same landing order, Cooler amounts are whole milligrams, and the saved section holds only ids, numbers, booleans and strings (no object or scene reference).
- **AC-3** (Logic, rule 3) — **GIVEN** a stringer with 2 of 5 slots free, **WHEN** a fish is landed, **THEN** it takes a slot, `catch_kept` is emitted exactly once, and no `catch_let_go` is emitted.
- **AC-4** (Logic, Formula 2) — **GIVEN** a full Rope Stringer of five fresh, non-trophy Commons with weight fractions 0.12, 0.30, 0.50, 0.70, 0.90, **WHEN** a fresh Rare is landed, **THEN** the 0.12 Common is removed, the Rare is last in the stringer's list, and the stringer still holds 5. Exactly two events are emitted, in this order: `catch_let_go(…, bumped)` for the 0.12 Common, then `catch_kept` for the Rare.
- **AC-5** (Logic, Formula 2 boundary) — **GIVEN** a full stringer of five fresh, non-trophy Commons each at weight fraction 0.50, **WHEN** a fresh, non-trophy Common at 0.50 is landed, **THEN** the new catch is let go with reason `stringer_full` and the stringer is unchanged.
- **AC-6** (Logic, Formula 2) — **GIVEN** a full stringer of five spoiled Legendaries of equal rank (same trophy flag and weight fraction), **WHEN** a fresh Common is landed, **THEN** the earliest landed one (the front of the list) is let go (`bumped`) and the fresh Common kept. **GIVEN** a full stringer of four spoiled Commons and a spoiled Legendary that is the earliest landed, **WHEN** a fresh Common is landed, **THEN** the spoiled Common with the lowest weight fraction is let go (not the Legendary), and the Legendary is still on the stringer.
- **AC-7** (Logic, rule 4) — **GIVEN** a full stringer of fresh fish, **WHEN** junk is landed, **THEN** the junk is let go (`stringer_full`). **GIVEN** a full stringer of junk, **WHEN** a fish is landed, **THEN** the earliest landed junk is let go (`bumped`). **GIVEN** junk on the stringer, **WHEN** spoilage runs (rule 11), **THEN** the junk is not marked spoiled.
- **AC-8** (Integration, rule 3) — **GIVEN** a stringer with free slots and a Fishing Log fake, **WHEN** a Lost Legend is landed, **THEN** the stringer is unchanged, no `catch_kept` is emitted, and the fake records the landing. *Waits on Reel-in Needle and Lost Legends (fakes until then).*
- **AC-9** (Logic, rule 5, Formula 3) — **GIVEN** an empty Lunchbox and the starting caps, **WHEN** 20,000 mg of one strain's flower is added, **THEN** the Cooler holds three stacks of 7,000, 7,000 and 6,000 mg. **WHEN** 1,000 mg of the same strain's concentrate is added, **THEN** it takes the fourth slot as a separate stack. **WHEN** beer is moved toward the Cooler, **THEN** it is refused and nothing changes.
- **AC-10** (Logic, Formula 4) — **GIVEN** a Lunchbox with 5,000 mg of Reggie flower in one slot, 3 Gummy Worms in another and two empty slots, and a dresser with 30,000 mg of Reggie flower, **WHEN** 20,000 mg is moved into the Cooler, **THEN** 16,000 mg moves, the dresser keeps 14,000 mg and the Cooler holds Reggie flower stacks of 7,000, 7,000 and 7,000 mg. **GIVEN** a Cooler with no room for the kind, **WHEN** any amount is moved in, **THEN** 0 moves, the menu shows "No room in the Cooler", and both sides are unchanged. **GIVEN** a Lunchbox with one Reggie flower stack of 8,000 mg (over a lowered cap of 7,000), 3 Gummy Worms, two empty slots, and a dresser with 30,000 mg of Reggie flower, **WHEN** 30,000 mg is moved in, **THEN** `room` is 14,000 and 14,000 mg moves (never a negative amount), the 8,000 mg stack is unchanged, and the two new stacks hold 7,000 mg each.
- **AC-11** (Logic, rule 7) — **GIVEN** two stacks of one strain and form, 7,000 mg and 1,250 mg, **WHEN** `take_mg` asks for 1,500 mg, **THEN** it returns 1,500, the 1,250 mg stack is gone and its slot free, and the other holds 6,750 mg. **GIVEN** none of that kind held, **THEN** it returns 0. **WHEN** it asks for 0 or a negative amount, **THEN** it is refused with an error and nothing changes.
- **AC-12** (Logic, rule 7) — **GIVEN** a fridge with no Honey Bun, **WHEN** `take_food(player, Honey Bun, fridge)`, **THEN** it returns 0. **GIVEN** a Cooler with 2 Honey Buns, **WHEN** `take_food(player, Honey Bun, Cooler)`, **THEN** it returns 1 and 1 remains.
- **AC-13** (Logic, rule 8) — **GIVEN** a player who does not own the Glass Pipe, **WHEN** it is equipped, **THEN** it is refused. **WHEN** the rod slot is emptied, **THEN** it is refused and the rod stays. **GIVEN** an owned lure in the lure slot, **WHEN** it is chosen again from the owned list, **THEN** it is in exactly one slot.
- **AC-14** (Logic, Formula 1, rule 9) — **GIVEN** a player owning the Rope and Chain Stringers and the Lunchbox, **WHEN** capacities are asked, **THEN** the stringer is 8 and the Cooler 4, and `loadout` holds the Chain Stringer, not the Rope. **GIVEN** the starting kit only, **THEN** 5 and 4. **GIVEN** data whose starter stringer step has a flat of 0, **THEN** the data check fails at load, naming the ladder.
- **AC-15** (Logic, rule 10) — **GIVEN** New Sesh, **THEN** the five starting-kit items are owned, Grandpa's Cane Pole and the One Hitter are equipped, the line, lure and mask slots are empty, the stringer and dresser are empty, the Cooler holds exactly 2 Gas-Station Cheese Puffs (rule 10), and the fridge holds Hunger's morning top-up of 2 of each Common food (Hunger, Munchies & Drunk AC-21; corrected 2026-11-30, cross-GDD review C2-01). **WHEN** `add_gear` adds an owned item, **THEN** gear owned is unchanged.
- **AC-16** (Integration, rule 11) — **GIVEN** one fresh fish and one junk on the stringer, a strain stack and a food in the Cooler, and Day, Night & Sleep's overnight with fakes for payout and deliveries that log their calls, **WHEN** the overnight runs, **THEN** the fish is spoiled, the junk and the Cooler are unchanged, and the log shows spoilage finished before payout began. *Pairs with Day, Night & Sleep AC-12 and AC-13.*
- **AC-17** (Logic, rule 12) — **GIVEN** 3 catches on the stringer, 2 Cooler stacks, strains in the dresser, food and beer in the fridge and a full Tackle Box, **WHEN** `blackout_clear` runs, **THEN** the stringer and the Cooler are empty and everything else is unchanged.
- **AC-18** (Logic, rule 13) — **WHEN** `add_home` adds a strain's flower, a food and a beer, **THEN** the strain is in the dresser and the food and beer in the fridge. **GIVEN** the MVP greybox shack (no dresser object), **WHEN** Stash opens, **THEN** it lists the dresser's strains.
- **AC-19** (Integration, rule 14) — **GIVEN** the MVP dock and a player On foot targeting the Cooler, **WHEN** Interaction asks `query`, **THEN** the answer is usable with no `text`. **WHEN** `interact` is pressed, **THEN** Stash opens for that player only; in co-op no other player's menu state changes. The same for the Tackle Box and Smoke & Tackle.
- **AC-20** (Integration, rule 15) — **GIVEN** a solo game with Stash open, **WHEN** 60 s of real time passes, **THEN** `time_of_day` has advanced as it would in Gameplay (60 in-game minutes at the default day length) and `game_time_paused` is false. *The Dock Menu context exists since 2026-12-14 (ADR-0005).*
- **AC-21** (Integration, States) — **GIVEN** Stash open and 7,000 mg just moved into the Cooler, **WHEN** the overnight starts, **THEN** the menu is Closed and the Cooler still holds the 7,000 mg.
- **AC-22** (Logic, Formula 3) — **GIVEN** a Chill Meter fake giving 250 mg per hit with the reference loadout for flower (the One Hitter) and `flower_cap_mg` 7,000, **THEN** the load check passes (28 hits). **GIVEN** 400 mg per hit (17.5 hits < 20), **THEN** it fails, naming the strain and the form. **GIVEN** a fake giving 100 mg per hit for concentrate with the reference loadout for concentrate (the lightest "needs concentrate" item, no mask) and `conc_cap_mg` 2,000, **THEN** it passes (20 hits, on the line); **GIVEN** 150 mg (13.3 hits), **THEN** it fails, naming the strain and the form. **GIVEN** gear data in which no item needs concentrate, **THEN** the concentrate check is skipped with one warning. **GIVEN** a cap of 0 or `gram_step_mg` above the smallest gram cap, **THEN** the data check fails, naming the knob. *With Chill Meter & Smoking's defaults (100 mg flower, 80 mg concentrate) the real data passes at 70 and 25 hits.*
- **AC-23** (Logic, Edge Cases) — **GIVEN** a save with a retired rod id in the rod slot, **WHEN** it loads, **THEN** the rod slot holds Grandpa's Cane Pole. **GIVEN** a save with a stack whose strain id is unknown, **WHEN** it loads, **THEN** the stack shows as "Unknown item", exactly one warning is logged, `take_mg` on it returns 0, and it can be moved home.
- **AC-24** (Logic, Edge Cases, Formula 4) — **GIVEN** a save with 10 catches and a stringer capacity of 8, **WHEN** it loads, **THEN** all 10 are kept. **WHEN** a fish is landed, **THEN** keep-the-best runs against the lowest of the 10. **GIVEN** a save with 6 Cooler stacks (one a part-full Reggie flower stack) and a Cooler capacity of 4, **WHEN** it loads, **THEN** all 6 are kept and `free_slots` is 0; **WHEN** more Reggie flower is moved in, **THEN** it fills only the part-full stack; **WHEN** a kind with no stack is moved in, **THEN** 0 moves and the menu shows "No room in the Cooler".
- **AC-25** (UI, rules 6, 8, 14) — **GIVEN** the MVP dock, **WHEN** Smoke & Tackle and Stash are each opened with the starting kit and one delivered strain, **THEN** a screenshot of each is retained in `production/qa/evidence/`, showing the five Tackle Box slots, the Cooler's slots with capacity, and home contents.
- **AC-26** (Check, Save/Load rule 10) — **GIVEN** the worst-case player section (18 catches, 12 full Cooler stacks, all 256 dresser stacks (128 strains in both forms), every food and beer in the fridge, every gear item owned), **THEN** the section as written is 8 KB or less. *Provisional until Save/Load's format decision (its Open Question 4). The estimate is about 7 KB in the compact stack format of rule 2: 18 catches at about 100 bytes (1.8 KB), 268 strain stacks at about 15 bytes (4.0 KB), food and beer (0.3 KB), about 80 gear ids at about 12 bytes (1.0 KB). At the 50 bytes per stack first assumed, the worst case would be 15 to 17 KB, so the format must stay compact; if Save/Load's format cannot reach about 15 bytes a stack, this allowance moves and Save/Load re-budgets (Open Question 6).*
- **AC-27** (Logic, rule 11; added 2026-12-01, cross-GDD review W-1) — **GIVEN** a host in the session with 1 fresh fish on the stringer and an absent guest record with 2 fresh fish and 1 junk, **WHEN** spoilage runs at the overnight's step 1, **THEN** the host's fish is spoiled and the guest's catches are unchanged. **WHEN** that guest's record is restored with a catch-up (Save/Load rule 14), **THEN** both fish are spoiled and the junk is not.

## Open Questions

| # | Question | Who settles it | By when |
|---|---|---|---|
| 1 | **Sale value as the keep rank.** Formula 2 ranks spoiled-first, then rarity, trophy, weight. Should Economy's sale value (with Quick Sell for spoiled fish) replace it, so the stringer always keeps what sells best? | Owner; Economy Formula 1 now gives every catch a full price (Economy Open Question 6) | Before Inventory is implemented |
| 2 | ~~**A dock-menu context.** Settings & Input's context table has no row for Smoke & Tackle and Stash.~~ **Closed 2026-12-14 (owner, ADR-0005)**: the Dock Menu context, `ui_*` and `menu` live, `phone` not live, game time runs. | Settings & Input owner | Done |
| 3 | **Real stack caps.** *`food_cap` closed 2026-11-22: Hunger, Munchies & Drunk keeps 5 (a full stack of Cheese Puffs is 125 Munchies of relief) and it is no longer provisional.* `flower_cap_mg` and `conc_cap_mg` **closed 2026-11-22: Chill Meter & Smoking sets grams per hit (flower 100 mg with the One Hitter, concentrate 80 mg with the Nectar Collector), the hit check passes at 70 and 25 hits, and both caps are no longer provisional.** The check asks Chill Meter for at most 350 mg per flower hit with the One Hitter and 100 mg per concentrate hit with the Nectar Collector (a 100 mg concentrate base). **The check bounds only the lightest loadout**: heavy gear (the Blunt Wrap or Full Leaf with the Gas Mask, ×3 grams, 6 times the One Hitter) would take a 7,000 mg flower stack in about 3 hits at the example 700 mg base. Chill Meter states the heaviest shipped loadout at 600 mg a flower hit (Full Leaf or Blunt Wrap with the Gas Mask), about 11 hits from a full 7,000 mg stack: the intended cost of heavy gear (Chill Meter & Smoking Formula 2). | Chill Meter & Smoking; Hunger, Munchies & Drunk | Closed 2026-11-22 |
| 4 | ~~**Day, Night & Sleep wording.** Its AC-13 and spoilage edge case name a fish "in the Cooler" and "carried" apart from the stringer; with rule 11 neither can happen. Simplify to the stringer.~~ **Closed 2026-11-30** (cross-GDD review C3-04): both are stringer only. | Day, Night & Sleep owner | Closed |
| 5 | ~~**Save/Load's Inventory row** lists "a world section for The Drop Box"; the box is Deliveries & Drop Box's, and every Inventory section is player state.~~ **Closed**: the row now names The Drop Box as Deliveries & Drop Box's world section. | Save/Load owner | Closed |
| 6 | ~~**Player record size.**~~ **Closed 2026-12-16 by ADR-0008:** 8 KB is this section's budget inside the 20 KB record (the Fishing Log takes 10 KB in a compact shape, the rest 2 KB); a CI fill test checks AC-26's worst case. *Original question:* AC-26 allows this section 8 KB in the compact stack format (worst case about 7 KB: 256 dresser stacks, 12 Cooler stacks, 18 catches, gear). At the 50 bytes per stack first assumed it would be 15 to 17 KB, so the format must stay compact. With the Fishing Log (its Open Question 4, about 22 KB) a record still exceeds Save/Load's 20 KB budget, so the overrun is the Log's and Save/Load's to settle. | Save/Load (its Open Question 4, the format decision) | Technical Setup |
| 7 | ~~**Co-op deliveries.** Whose dresser or fridge an order lands in when two players share a shack.~~ **Answered 2026-11-23 (Deliveries & Drop Box rule 13):** an order arrives for the player who placed it, in their own stores (`add_home(player, …)`). | Deliveries & Drop Box; Multiplayer | Closed |
| 8 | **Letting a fish go by hand** on the water, so a player can make room before a full stringer decides. Not at MVP. | Owner, after the first Godot playtest | First playtest |
| 9 | **Handing items to a friend** in co-op (a snack, some weed). Related to cross-GDD review D-14 (passing a joint). | Multiplayer, with Chill Meter & Smoking | When Multiplayer is designed |
| 10 | **Feasibility is unchecked:** `docs/engine-reference/godot/modules/` has no scripting reference (Gear Open Question 9). `NOT SOURCEABLE` for this system's engine side. | Technical director | Technical Setup |
| 11 | **The head-home threshold.** At what stringer fill (and clock time) the HUD's combined cue appears (cross-GDD review D-15). **Answered 2026-11-23** (HUD & Catch Banner rule 14 and Formula 2, owner decision): "Head home" fires once a day when the stringer fills on the water, and once at "Getting late" if it holds anything. | HUD & Catch Banner | Closed |
| 12 | **Where the rules run in co-op.** Proposed (rule 1): the host applies landings, keep-the-best, spoilage, the blackout and `take_mg` / `take_food` to the containers of every player in the session, and a returning guest's catch-up on restore (rule 11), as it does for the Fishing Log; Stash and equip changes are made on the player's own machine and sent to the host before the wake-up save. | Multiplayer; Save/Load | When Multiplayer is designed (Alpha) |
