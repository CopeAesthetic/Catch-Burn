# Gear & Item Database

> **Status**: **Approved 2026-12-01** (fourth review, lean, 0 blocking: the C1-01 fix confirmed). Before that: Needs Revision 2026-11-30 (`/review-all-gdds` Run 3, blocker C1-01, fixed the same day; see `design/gdd/gdd-cross-review-2026-11-30.md`). Before that: Approved 2026-11-16 (third review, lean); recommended items and Open Question 1 settled after approval
> **Author**: owner + design-system skill
> **Last Updated**: 2026-11-30 (`cast_distance` per-key `pct_cap` +0.30 recorded in Formula 1 and the stat table, AC-37 added; cross-GDD review C1-01). Before that 2026-11-17 (kayak ladder numbers from the Player Controller doc; Open Question 3 closed)
> **Last Verified**: 2026-11-16
> **Implements Pillar**: Pillar 1 (The High Is the Progression); Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm)
> **Creative Director Review (CD-GDD-ALIGN)**: SKIPPED 2026-11-16 — lean mode
> **Independent review**: 2026-11-16, lean, NEEDS REVISION (4 blocking, 7 recommended). Revised the same day. **Re-review 2026-11-16, lean, NEEDS REVISION** (2 blockers, since fixed: the lure bias reaches the Fish Database through Bite Timing's catch request, with AC-24 rewritten; the tag list is closed by Fish Database rule 9, so data rule 4 can run and Open Question 12 is closed). Recommended items folded in afterward (owner request): YAK LOCK bonus in the Pillar 1 note, loop check and lean list (Open Question 15, AC-23 with no flag raised); load order (AC-34); AC-16 waits on Open Question 1; co-op test (AC-33); lure bias type; factor product bounds; Player Fantasy and Tuning Knobs sections; systems-index dependency rows. **Third review 2026-11-16, lean, APPROVED** (0 blocking, 5 recommended; run in the same session as the revisions, so not independent). Fixed after approval: the Fish Database is a contract, not a dependent; `flat_max` safe ranges (rule 10, AC-27); the resolve call's shape (AC-34, AC-36); a lure-data fixture, a float tolerance and a starting-kit negative test (AC-35). Then Open Question 1 closed (stringer ladder and Rope Stringer starter confirmed by the owner). Still open: meter-key units, AC-1 numbers, performance budget, integration ACs; the post-approval edits have not been re-reviewed.

## Summary

The catalogue of every rod, line, lure, smoking item, mask, cooler, stringer, kayak, food and beer, and the single rule for how gear changes the numbers other systems own: flats add, percents add (held between half and double), smoking factors multiply. It makes upgrading feel like getting better at fishing while Pillar 1 holds: no item opens a fish, a rarity or a place.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `Fish Database & Spawn Tables (soft)`

## Overview

The Gear & Item Database is the catalogue of everything the player can own or eat that is not a fish, a strain or a cosmetic: rods, lines, lures, smoking items, the gas mask, coolers, stringers, kayaks, food and beer. It also defines the **stat keys** gear may change (cast distance, bite wait, needle speed and the rest) and the one rule for how several items' changes combine. Each gameplay system owns its own base values; this system owns what gear does to them (systems index, "Gear & Item Database ↔ the systems gear modifies").

The player meets it in the Smoke & Tackle menu, on item cards in the shop, and as the difference a new rod makes on the water. It is where Pillar 1's line is held for gear: an item can make a fish easier to land, faster to bite, or a little likelier within a rarity the strain has already opened, and never anything more. Prices are Economy's; what the player owns and has equipped is Inventory's.

## Player Fantasy

*Drawn from the Summary, Game Feel and Pillars 1 and 4; no new design decision.*

The player should feel they are getting better at fishing, not buying fish. A new rod throws further and makes the needle kinder; a lure leans the bite toward the fish they are after; a bigger bong makes the session hit harder and funnier, with the cost showing in grams. Every item is a tool, never a key: nothing in Jane's shop opens a fish, a rarity or a place (Pillar 1). Gear is cheap-looking and loved, chunky and readable at a glance, and it is never taken away (Pillar 2, Pillar 4).

## Detailed Design

### Core Rules

*`economy-designer`, `systems-designer` and `game-designer` not consulted — Lean mode. Review manually before production.*

**Item kinds**

| Kind | Where it lives | How it is used | Starter (brief, starting kit) |
|---|---|---|---|
| Rod | Tackle Box, rod slot | Equipped; one at a time; the slot is never empty | Grandpa's Cane Pole |
| Line | Tackle Box, line slot | Equipped; may be empty | none |
| Lure | Tackle Box, lure slot | Equipped; may be empty | none |
| Smoking item | Tackle Box, smoking slot | Equipped; may be empty, but smoking needs one (brief) | One Hitter |
| Mask | Tackle Box, mask slot | Equipped; may be empty; only the Gas Mask for now | none |
| Cooler | Ladder | The best one owned is used automatically | Lunchbox |
| Stringer | Ladder | The best one owned is used automatically | Rope Stringer (owner decision 2026-11-16) |
| Kayak | Ladder | The best one owned is used automatically | Rental Kayak |
| Food | Fridge or Cooler | Eaten; used up | none |
| Beer | Fridge only | Drunk; used up | none |

Strains (and their concentrate versions) belong to Strains & Unlock Chain. Cosmetic skins belong to Cosmetics and change no stat.

**What an item record holds**

An id that is never reused; a name and a short name; its kind; its rarity (Common to Legendary); its ladder step, for ladder kinds; a region, for regional foods; a list of **modifiers**; for a lure, a species **tag** and a **bias** (a decimal number from 1 to `lure_bias_cap`); a few **flags** (for example *usable while paddling*, *needs concentrate*, *shareable in co-op*); and its art reference. It holds no price.

**Rarity is a label, never a gate.** An item's rarity sets its colour on cards and is a hint for Economy's pricing and the shop's stock. Owning or equipping any item never opens a fish, a rarity, a pond or an area (Pillar 1).

**Modifiers and stat keys**

A modifier is a stat key, a kind and an amount. There are three kinds:

- **flat** — added to the base (a rod's hook-set window +0.2 s);
- **percent** — a share of the base (a lure's bite wait −15%);
- **factor** — a multiplier, used only by smoking items and the mask (the Gas Mask ×2).

The stat keys are this system's list, and a modifier naming any other key fails the data check. Each key names the system that owns its base value:

| Stat key | Kinds allowed | Base owned by | What it changes |
|---|---|---|---|
| `cast_distance` | percent | Casting & Tangle | How far a full charge throws. Carries its own `pct_cap` +0.30 (Casting & Tangle Formula 2; owner decision 2026-11-22) |
| `tangle_escape` | percent | Casting & Tangle | How fast mashing frees a tangle |
| `bite_wait` | percent | Bite Timing | The average wait before FISH ON (5 s open, 2 s shade). Carries its own `pct_floor` −0.3: gear shortens a wait by at most 30% (Bite Timing Formula 1; owner decision 2026-11-22) |
| `sweet_spot_bonus` | percent | Bite Timing | How much shade shortens the wait. The percent applies to the 3 s that shade saves (5 s open − 2 s shade): +20% makes the gap 3.6 s, so the shade wait becomes 1.4 s (owner decision 2026-11-16). Carries its own `pct_cap` +0.5, so the gap (at most 4.5 s) stays below the 5 s open wait (Bite Timing Formula 1; owner decision 2026-11-22) |
| `hookset_window` | flat | Bite Timing | The 1.5 s window to press `fish` on FISH ON |
| `needle_speed` | percent | Reel-in Needle | How fast the needle sweeps (negative is slower, easier). Carries its own `pct_floor` −0.25: gear slows the needle by at most a quarter (Reel-in Needle Formula 1; owner decision 2026-11-23) |
| `green_zone` | percent | Reel-in Needle | Width of the green (+1) zone. Carries its own `pct_cap` +0.25 (Reel-in Needle Formula 1; owner decision 2026-11-23) |
| `blue_zone` | percent | Reel-in Needle | Width of the blue (+3) zone. Carries its own `pct_cap` +0.25 (Reel-in Needle Formula 1; owner decision 2026-11-23) |
| `line_forgiveness` | flat | Reel-in Needle | Misses absorbed before a miss costs −1 |
| `chill_per_hit` | factor | Chill Meter & Smoking | Meter gained per hit of a strain |
| `grams_per_hit` | factor | Chill Meter & Smoking | Weed used per hit |
| `chill_drain` | percent | Chill Meter & Smoking | How fast the meter drains (negative lasts longer) |
| `paddle_speed` | flat | Player Controller | Kayak speed, added to the Controller's base (the Rental Kayak adds 0) |
| `tip_resistance` | flat | Player Controller | How hard the kayak is to tip in co-op, added to the Controller's base (the Rental Kayak adds 0) |
| `stash_slots` | flat | Inventory & Storage | Cooler capacity |
| `stringer_slots` | flat | Inventory & Storage | Fish carried on the water |
| `munchies` | flat | Hunger, Munchies & Drunk | Munchies the food removes when eaten, stored as a **positive** amount (1–100) that Hunger subtracts (Hunger, Munchies & Drunk Formula 3) |
| `hunger` | flat | Hunger, Munchies & Drunk | Change to Hunger when eaten |
| `drunk` | flat | Hunger, Munchies & Drunk | Change to the Drunk meter (beer +10 points). Munchies, Hunger and Drunk each run 0–100 points (owner decision 2026-11-16) |

**Flat keys have a ceiling.** A flat key that several equipped items can stack (`hookset_window`, `line_forgiveness`) carries a `flat_max` in the data: the most its summed flats may add (Formula 1; owner decision 2026-11-16). The ladder keys are bounded by their top step. `munchies`, `hunger` and `drunk` are per-item amounts applied once when the item is eaten, never summed across items, so they carry none.

No stat key reads or changes which rarities or entries are open, and none touches an input of Fish Database Formula 1 except through the Chill state. Smoking items set how fast the Chill meter fills and how long it lasts (`chill_per_hit`, `chill_drain`), and the Chill state is an input to that formula. So gear does shift odds inside rarities a strain has already opened, by way of the Chill Meter only (owner decision 2026-11-16: intended): through the Chill state, and through the YAK LOCK bonus the Chill Meter raises, which the Fish Database pays as an Epic or Legendary only at tier 3 or 4, where both are already open (Fish Database, "How a cast becomes a catch", step 2). At any given Chill state and strain tier, with no flag raised, gear changes nothing, which AC-23 and AC-26 test. Adding a stat key is a Pillar 1 change for the owner, not a data edit.

**The lure's bias** is not a stat key. A lure carries one species tag from the Fish Database's closed tag list (its rule 9) and a bias from 1 to `lure_bias_cap` (3, owned by the Fish Database). Bite Timing reads it from the loadout and passes it in its catch request; the Fish Database uses it only when it picks an entry within an open rarity, and never calls this system (Fish Database, "How a cast becomes a catch").

**Rules the data must obey**, checked when it loads; anything that breaks one is reported by name and the game does not start with it (the same rule as the Fish Database):

1. Every id is unique.
2. Every modifier uses a listed stat key and a kind that key allows.
3. A factor is between 0.25 and 4.
4. A lure's tag is on the Fish Database's closed tag list (its rule 9), and its bias is between 1 and `lure_bias_cap`.
5. Each ladder has exactly one starter, and each step's ladder values are higher than the step below on every stat it changes (a ladder is strictly better step by step).
6. Every starting-kit item exists and is the right kind.
7. No item, modifier or amount is written in code.
8. The stacking knobs are in range: `pct_floor` from −0.9 to 0, `pct_cap` from 0 to 3, and any per-key override pair of them in the same ranges (Formula 1).
9. Every percent modifier is between −0.5 and +1.0.
10. Each stackable flat key (`hookset_window`, `line_forgiveness`) has a `flat_max` inside its safe range (`hookset_window` 0.1–1.0 s, `line_forgiveness` 1–4; owner decision 2026-11-16), and no single item's flat on it is above that `flat_max`.
11. Each food's `munchies` and `hunger` amounts are between 1 and 100, and the beer's `drunk` amount is between 1 and 100 (a negative `munchies` fails). The data holds at least one Common-rarity food, and every Common food joins Hunger's morning fridge top-up (Hunger, Munchies & Drunk rules 15 and 18). Food amounts follow Hunger's ladder: tiny 10, small 25, medium 45, large 70, huge 90, full 100 (its Formula 3).

**Equipping and owning (decided 2026-11-16)**

- Tackle Box slots hold one item each. The rod slot can be swapped but never emptied; the others can be emptied.
- Ladders need no equipping: the highest step owned is in use. Buying a step replaces the one below in effect.
- **Gear never wears out and is never lost.** A blackout or a drift-off touches fish and Cooler contents only (brief), never gear.
- **MVP:** the player has the starting kit only. A debug toggle equips any item, so the stat contract can be tested before Jane's shop (Alpha).

**How a gameplay system gets a value**

When Bite Timing needs the bite wait, or the Needle its speed, it asks this system for the stat with its own base value and the player's current loadout (equipped Tackle Box items plus the best of each ladder, from Inventory). This system answers with the resolved value from Formula 1. It keeps nothing between asks. In co-op each player's loadout is resolved for that player only.

The call is `resolve(stat_key, base, loadout) → value`. The caller fetches the loadout from Inventory and passes it in with its own base; this system reads nothing but its own data and the arguments. A call made before this database is Ready, or naming a stat key not on the list, is refused with an error naming the state or the key; it never returns a value. Food and beer do not go through this call: Hunger, Munchies & Drunk reads each item's `munchies`, `hunger` and `drunk` amounts straight from its record when it is eaten.

### States and Transitions

The system holds no player state. Which items are owned and equipped is Inventory's state. The database itself has four states, as the Fish Database's does:

| State | Meaning | Leaves when |
|---|---|---|
| Unloaded | Data not read yet | The Fish Database is Ready → Checking |
| Checking | Data tested against the data rules | All pass → Ready; any fails → Failed |
| Ready | Values can be asked for | Never, for the life of the session |
| Failed | A rule broke; the item, ladder or key is named | Only by fixing the data and restarting |

**Load order.** This database starts Checking only once the Fish Database is Ready, because data rule 4 checks every lure against the Fish Database's closed tag list and `lure_bias_cap`. If the Fish Database fails, the game does not start, so this check never runs against a missing list. That is why the Fish Database is a soft dependency: only rule 4 needs it, and every other rule and every stat resolve run without it.

### Interactions with Other Systems

Of these systems the Fish Database and Player Controller have design docs (Player Controller owns the kayak base values, `paddle_max_base` and `tip_resistance_base`); every other row is this system's side of a contract the other doc must confirm.

| System | Comes in | Goes out | Who owns the line between them |
|---|---|---|---|
| Inventory & Storage | The loadout (equipped items, owned ladder steps), which each caller fetches from Inventory and passes in | Item records, slot rules, the starting kit, ladder order, `stash_slots`, `stringer_slots` | Inventory owns ownership and capacity rules; this system owns what each item is |
| Casting & Tangle | A base value and a loadout | Resolved `cast_distance`, `tangle_escape` | Casting owns the base |
| Bite Timing | A base value and a loadout | Resolved `bite_wait`, `sweet_spot_bonus`, `hookset_window`; the equipped lure's tag and bias, for the catch request | Bite Timing owns the base and assembles the catch request |
| Reel-in Needle | A base value and a loadout | Resolved `needle_speed`, `green_zone`, `blue_zone`, `line_forgiveness` | The Needle owns the base and every per-rarity number |
| Chill Meter & Smoking | A base value and a loadout | Resolved `chill_per_hit`, `grams_per_hit`, `chill_drain`; the smoking item's flags | Chill Meter owns each strain's base chill and grams |
| Hunger, Munchies & Drunk | — | Each food's and beer's `munchies`, `hunger`, `drunk` amounts | Hunger owns the meters and what eating does at 0 or full |
| Fish Database & Spawn Tables | The closed tag list (its rule 9); `lure_bias_cap` | The equipped lure's tag and bias, carried in Bite Timing's catch request (the Fish Database never calls this system) | The Fish Database owns the cap and what the bias may touch |
| Player Controller | A base value and a loadout | Resolved `paddle_speed`, `tip_resistance` | The Controller owns the base |
| Economy | — | Each item's kind and rarity | Economy owns every price |
| Shop (Jane) | — | The catalogue | The shop owns what is stocked and when |
| Cosmetics | — | Which items can wear a skin | Cosmetics owns skins; a skin changes no stat |
| Save/Load (Repack) | — | Stable item ids | Save/Load stores ids only |

## Formulas

Starting values are proposals approved by the owner on 2026-11-16 as a place to start tuning, not balance. Where the content file gives a number (Spincast Combo +10% cast distance), it is used as written.

### 1. Resolving a stat

The stat_value formula is defined as:

`stat_value = max(0, base + min(Σflat, flat_max)) × clamp(1 + Σpercent, 1 + pct_floor, 1 + pct_cap) × Πfactor`

The sums and the product run over every modifier on that stat key in the player's loadout: the equipped Tackle Box items and the best owned step of each ladder. Only the best owned step of a ladder counts; steps are never summed. The Gas Mask's factors count only while a smoking item is equipped. Food and beer are not part of the loadout: each is applied once, when eaten. `flat_max` applies only to the stackable flat keys (`hookset_window`, `line_forgiveness`); elsewhere it is unlimited. With no modifiers, the sums are 0 and the product is 1, so the value is the base.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `base` | float | ≥ 0 | data file of the owning system | The value with no gear, owned by the system that asks (for example Bite Timing's 5 s wait). |
| `flat` | float | any; each item's amount | data file | Flat modifiers, added to the base (a rod's hook-set +0.2 s). |
| `flat_max` | float | per stackable flat key: `hookset_window` 0.1–1.0 s (start +0.5 s), `line_forgiveness` 1–4 (start +2); the ranges are owner-approved, the starts are untuned proposals (data rule 10) | data file | The most the summed flats on that key may add. Stops flats from erasing the hook-set test or the needle's miss penalty. |
| `percent` | float | −0.5 to +1.0 per modifier (data rule 9) | data file | Percent modifiers as fractions (−0.15 is −15%). Summed, not multiplied (owner decision 2026-11-16). |
| `pct_floor` | float | −0.9 to 0 (start −0.5) | data file | The lowest the summed percent may reach. |
| `pct_cap` | float | 0 to 3 (start +1.0) | data file | The highest the summed percent may reach. |
| `factor` | float | 0.25 to 4 | data file | Multipliers, from the smoking item and the mask only. |

`pct_floor` and `pct_cap` are global, and a stat key may carry its own pair in the data to override them. Six keys do: `cast_distance` (`pct_cap` +0.30; floor stays the global −0.5), set by Casting & Tangle so the longest cast stays at 29.9 m, inside Retro Rendering's fog (Casting Formulas 2 and 4, Retro Rendering Formula 4; owner decision 2026-11-22; recorded here 2026-11-30, cross-GDD review C1-01); `sweet_spot_bonus` (`pct_cap` +0.5) and `bite_wait` (`pct_floor` −0.3), both set by Bite Timing (its Formula 1; owner decision 2026-11-22); and `needle_speed` (`pct_floor` −0.25), `green_zone` and `blue_zone` (`pct_cap` +0.25 each), set by Reel-in Needle so gear is worth under two rarity steps on the needle (its Formula 1; owner decision 2026-11-23; answers cross-GDD review D-04).

**Output Range:** for percent-stacked stats, from half the base to twice the base before factors, at the starting floor and cap (owner decision 2026-11-16: no gear combination more than halves or doubles a stat). For the stackable flat stats, from the base up to the base plus `flat_max`. Never below 0. With the shipped smoking data, factors reach at most ×6 (Dab Rig 3.0 × Gas Mask 2).

**Examples:**
- Bite wait, open water, Spincast Combo (no `bite_wait` modifier) and a lure at −15%: 5 × (1 − 0.15) = 4.25 s.
- Hook-set window with the Ultralight Spinner (+0.2 s flat): (1.5 + 0.2) × 1 = 1.7 s.
- Hook-set window with three +0.2 s items and `flat_max` +0.5: 1.5 + min(0.6, 0.5) = 2.0 s.
- Chill per hit, Gas Mask equipped and the smoking slot empty: no smoking item, so the mask's factor is not applied and the value is the base.
- Needle speed with three items at −30%, −25% and −20% (sum −75%): clamped to the per-key floor of −25%, so the needle runs at three quarters of its base speed (the global floor of −50% is overridden for this key, Reel-in Needle Formula 1).
- Chill per hit, Dab Rig and Gas Mask: strain base × 3.0 × 2 = 6 times the strain's base, against the One Hitter's 1.0.

**Boundaries checked:**
- A summed percent of −100% or less would make a stat 0 or negative (an instant bite, a frozen needle). The floor of −50% prevents it, and `pct_floor` cannot be set below −0.9.
- A negative flat larger than the base would go below 0. The `max(0, …)` holds it at 0.
- A factor of 0 would turn smoking off without saying so. Factors are at least 0.25.
- Only two slots carry factors (the smoking item and the mask), so with legal data the product of factors on one stat is between 0.0625 (0.25 × 0.25) and 16 (4 × 4). With the shipped data it is between 0.5 (One Hitter grams) and 6 (Dab Rig chill with the Gas Mask).
- Flats stacking without limit: enough `line_forgiveness` removes the needle's −1 on a miss, and enough `hookset_window` removes the reaction test. `flat_max` holds each.
- `base` at 0 stays 0 under any percent or factor, though flats still add (the ladder keys rely on this). A system that wants percent gear to matter must not use a base of 0.

**Loop check:** a stronger smoking item fills the meter faster, which reaches better rarity odds sooner (Fish Database Formula 1), which earns more money for better smoking items. That is the intended loop (Pillar 1). It is damped by grams per hit (more weed bought), by smoking draining Hunger faster, and by YAK LOCKED making fishing harder. A stronger smoking item also reaches YAK LOCKED sooner, and at tier 3 or 4 a raised YAK LOCK bonus is paid as a guaranteed Epic or Legendary (Fish Database, step 2): a reward inside rarities the strain has already opened. How often that bonus can be earned, and whether it lapses, is the Chill Meter's rule (Open Question 15). Gear cannot open a rarity, so the loop speeds progress up but cannot skip it.

**Costs check:** gear is bought once and kept, so each ladder's top step is the dominant purchase for that ladder, a one-time sink Economy must price. Rods trade one stat for another (the Baitcaster: further casts, faster needle; settled 2026-11-23 at the Reel-in Needle re-review) except The Unc Stick, which is better at everything; that is acceptable only if its price is late-game (Economy, and Open Questions).

### 2. Smoking item starting values

Not a new formula: the `chill_per_hit` and `grams_per_hit` factors that Formula 1 multiplies the strain's base by. The content file rates them in words; the owner approved this scale on 2026-11-16 as a starting point.

| Word in the content file | `chill_per_hit` factor | | Word | `grams_per_hit` factor |
|---|---|---|---|---|
| low | 1.0 | | very low | 0.5 |
| low-med | 1.25 | | low | 0.75 |
| med | 1.5 | | med | 1.0 |
| med-high | 1.75 | | high | 1.5 |
| high | 2.0 | | | |
| very high | 2.5 | | | |
| max | 3.0 | | | |

| Item | Chill | Grams | Other (proposed) |
|---|---|---|---|
| One Hitter (starter) | 1.0 | 0.5 | — |
| Rolling Papers | 1.25 | 1.0 | shareable in co-op |
| Glass Pipe | 1.5 | 0.75 | — |
| Blunt Wrap | 1.5 | 1.5 | `chill_drain` −10% ("long-lasting session") |
| Full Leaf | 1.75 | 1.5 | `chill_drain` −20% ("slow burn") |
| Bubbler | 1.75 | 1.0 | — |
| Beaker Bong | 2.0 | 1.0 | — |
| Scientific Bong | 2.0 | 1.0 | — (no cough stun: Open Question 5 closed) |
| Heady Bong | 2.5 | 1.0 | cosmetic glow |
| Nectar Collector | 2.0 | 1.0 of concentrate | needs concentrate |
| Mini Rig | 2.5 | 1.0 of concentrate | needs concentrate |
| Dab Rig | 3.0 | 1.0 of concentrate | needs concentrate |
| Puff-Go | 3.0 | 1.0 of concentrate | needs concentrate; usable while paddling (takes no paddle hold when smoked in Player Controller's Kayak state) |
| Gas Mask (mask slot) | ×2 | ×2 | doubles whatever item is equipped (brief) |

### 3. Ladder values

Not a new formula: each ladder step carries one flat modifier, and only the best owned step contributes (steps are never summed; owner decision 2026-11-16). `stash_slots` and `stringer_slots` have a base of 0 in Formula 1, so the step's amount is the total. A kayak step adds to the Player Controller's base; the Rental Kayak adds 0, so the Controller's base is how the Rental performs.

| Ladder | Steps and values | State |
|---|---|---|
| Cooler `stash_slots` | Lunchbox 4 → Hard-Side 6 → Marine 9 → "Big Chill" 12 | Content file |
| Stringer `stringer_slots` | Rope 5 → Chain 8 → Wire Fish Basket 12 → Floating Livewell 18 | Owner-confirmed 2026-11-16 |
| Kayak `paddle_speed` (m/s), `tip_resistance` (m/s of push), flat; units and bases in the Player Controller doc (base 4.5 m/s and 5.0) | Rental +0 / +0 → Sit-on-Top +0.75 / +1.5 → Pedal +1.5 / +3.0 (top speed 4.5 → 5.25 → 6.0 m/s; tip threshold 5.0 → 6.5 → 8.0) | Owner-confirmed 2026-11-17 (Player Controller Formulas 4 and 6; `tip_resistance` provisional until Multiplayer) |

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

- **If the player tries to empty the rod slot**: it cannot be emptied, only swapped for another owned rod. Casting always has a rod.
- **If the smoking slot is empty**: the player cannot smoke (brief: smoking needs a smoking item equipped). The mask, if equipped, does nothing.
- **If a mask is equipped with no smoking item**: no effect, nothing is used up, and the mask's factors are not applied when a stat is resolved (Formula 1).
- **If two or more items change the same stat**: their modifiers combine by Formula 1: flats add, percents add, factors multiply.
- **If the summed percent passes the floor or the cap**: it is held at the limit. This is a clamp at run time, not a data error, because each item on its own is legal.
- **If summed flats on a stackable flat key pass `flat_max`**: they are held at `flat_max`, the same kind of run-time clamp. A single item whose flat is already above `flat_max` is a data error (rule 10).
- **If a stat is asked for with no modifiers in the loadout**: the base is returned unchanged.
- **If the data names an unknown stat key, a kind the key does not allow, a factor outside 0.25–4, or a lure tag the Fish Database does not list**: the data check fails at load and names the item.
- **If a lure's bias is above `lure_bias_cap`**: the data check fails at load. (The Fish Database also clamps at run time, so a bad value never reaches a roll.)
- **If the player is given a lower ladder step than one they own** (debug, or a future gift): they own it, but the best step stays in use.
- **If a bigger stringer is bought while fish are on the stringer**: capacity only grows, so nothing is dropped. Ladders never step down, so capacity never shrinks.
- **If the player blacks out or drifts off**: gear is untouched. Fish and Cooler contents follow the brief's rules (Inventory and Day, Night & Sleep).
- **If a smoking item needs concentrate and the Cooler holds no concentrate**: the player cannot smoke with it. Concentrate is a form of each strain (Strains & Unlock Chain rule 2, 2026-11-22), so the check is whether the Cooler holds any usable kind (concentrate of any strain) for the equipped item; which kind is smoked is Chill Meter & Smoking's (its rule 4, the chosen kind and `strain_next`).
- **If the player tries to smoke while paddling**: every smoking item can be smoked in Player Controller's Kayak state; only an item flagged *usable while paddling* (the Puff-Go) takes **no paddle hold** while it does, and every other item holds the paddle for `hit_hold_s` per hit (owner decision 2026-11-22, Chill Meter & Smoking rule 6, answering cross-GDD review C-02; it replaces the 2026-11-17 reading that other items cannot be smoked while paddling). When smoking is allowed and the hold belong to Chill Meter & Smoking; this system supplies the flag.
- **If an item is removed from the game after release**: its id is marked retired and never reused. A save holding a retired id keeps it as an inert item. How the save shows it is Save/Load's.
- **In co-op**: each player's stats resolve from their own loadout. One player's gear never changes another's numbers. Sharing a smoke ("puff puff pass") is Multiplayer's rule; this system only flags which items are shareable.

**Things a player could lean on, and why each is bounded**

- **Stacking every bite-wait modifier.** Held at half the base wait by the floor.
- **Dab Rig + Gas Mask for instant YAK LOCK.** Intended per the content file ("easy to YAK LOCK"). It costs double concentrate per hit and drains Hunger faster, and YAK LOCKED makes fishing harder. The reward side is the YAK LOCK bonus, a guaranteed Epic or Legendary at tier 3 or 4. It never opens a rarity; how often it can be earned is bounded by the Chill Meter's rule, not here (Open Question 15).
- **Buying the top rod and never choosing.** The Unc Stick is better at everything by design; its price has to make it a late reward (Economy).

## Dependencies

**This system depends on:**

| System | Hard or soft | What it needs |
|---|---|---|
| Fish Database & Spawn Tables | Soft | The closed species tag list (its rule 9), to check lure tags, and `lure_bias_cap`. Approved 2026-11-16; its doc lists this system as a soft dependent. |

**Systems that depend on this one:**

| System | Hard or soft | What it needs from here |
|---|---|---|
| Inventory & Storage | Hard | Item records, slots, ladders, the starting kit, `stash_slots`, `stringer_slots` |
| Casting & Tangle | Hard | `cast_distance`, `tangle_escape` |
| Bite Timing | Hard | `bite_wait`, `sweet_spot_bonus`, `hookset_window`; the equipped lure's tag and bias, for the catch request |
| Reel-in Needle | Hard | `needle_speed`, `green_zone`, `blue_zone`, `line_forgiveness` |
| Chill Meter & Smoking | Hard | `chill_per_hit`, `grams_per_hit`, `chill_drain`, smoking item flags |
| Hunger, Munchies & Drunk | Hard | Food and beer amounts |
| Fish Database & Spawn Tables | Contract only | Nothing read from here: the equipped lure's tag and bias reach it in Bite Timing's catch request, so it should not list this system as a dependency (its doc depends on nothing) |
| Economy | Hard | Item kind and rarity, to price items |
| Shop (Jane) | Hard | The catalogue |
| Player Controller | Soft | `paddle_speed`, `tip_resistance` |
| Cosmetics | Soft | Which items can wear a skin |
| Save/Load (Repack) | Soft | Stable item ids |
| Multiplayer | Soft | The shareable flag; per-player resolution |

**One-directional for now.** Apart from the Fish Database, none of these has a design doc. Each must list this system among its dependencies when it is written and confirm the stat keys it owns.

**Systems index:** row 18 lists the Fish Database as a soft dependency. Casting, Needle, Chill Meter, Inventory, Economy and Shop list this system, and since the 2026-11-16 re-review so do Player Controller (1, soft), Bite Timing (9), Hunger, Munchies & Drunk (12), Cosmetics (23, soft) and Save/Load (24, soft). Multiplayer (30) depends on every gameplay system.

## Tuning Knobs

Every value below lives in the data file; none is written in code (data rule 7). Values outside the safe range fail the load check.

| Knob | Start | Safe range | What it changes | Source |
|---|---|---|---|---|
| `pct_floor` | −0.5 | −0.9 to 0 (rule 8) | How far summed percent gear can lower a stat (−0.5: never below half the base) | Formula 1; owner decision 2026-11-16 |
| `pct_cap` | +1.0 | 0 to 3 (rule 8) | How far summed percent gear can raise a stat (+1.0: never above double) | Formula 1; owner decision 2026-11-16 |
| Per-key `pct_floor` / `pct_cap` override | six keys: `cast_distance` cap +0.30, `sweet_spot_bonus` cap +0.5, `bite_wait` floor −0.3, `needle_speed` floor −0.25, `green_zone` and `blue_zone` cap +0.25 each | same ranges (rule 8) | A tighter or looser band for one stat key; each is set by the system that owns the base | Formula 1 (the paragraph under its variables) |
| `flat_max` for `hookset_window` | +0.5 s | 0.1 to 1.0 s, so the window never passes 2.5 s; no single item's flat above it (rule 10) | How much gear can widen the hook-set window; too high removes the reaction test | Formula 1; proposal (Open Question 13) |
| `flat_max` for `line_forgiveness` | +2 | 1 to 4; no single item's flat above it (rule 10) | How many misses gear can absorb; too high removes the needle's miss penalty | Formula 1; proposal (Open Question 13) |
| Each item's percent amounts | per item | −0.5 to +1.0 each (rule 9) | That item's effect on cast, bite, needle and drain | Content file; Open Question 2 |
| Each smoking item's factors | Formula 2 table | 0.25 to 4 (rule 3) | Chill gained and grams used per hit | Formula 2; owner-approved scale 2026-11-16 |
| Gas Mask factor (`gas_mask_factor`) | ×2 | 0.25 to 4 (rule 3) | Doubles the equipped smoking item's chill and grams | Brief, Smoking section |
| Ladder step values | Formula 3 table | strictly rising step by step (rule 5) | Cooler and stringer capacity; kayak speed and tip resistance | Formula 3; stringer and cooler confirmed, kayak confirmed (owner 2026-11-17, Player Controller) |
| Each lure's bias | per lure | 1 to `lure_bias_cap` (rule 4) | How much likelier the lure's tagged fish are within an open rarity | `lure_bias_cap` is the Fish Database's (start 3, range 1–4) |

## Visual/Audio Requirements

Optional for an Economy system; kept short. *`art-director` not consulted — Lean mode.*

- **One model per item** that appears in the world (rods, lures on the line, smoking items in hand, coolers, stringers, kayaks), built to the art bible, Section 3: chunky, one memorable feature, readable small (Principle 1, Budget Charm, Built to Show).
- **Food and beer** need an icon each, and a model only if they are held in first person (to be decided by the HUD and Hunger docs).
- **Gear rarity colours** follow the fish ladder in the UI only (content file; art bible, Section 4). Gold stays Legendary only.
- **The Heady Bong's glow** is cosmetic and changes no stat.

## Game Feel

Optional for an Economy system. Gear has no input of its own; the targets are how upgrades should read in play, judged by playtest, not tests:

- A new rod, line or lure should be noticeable within a few catches of equipping it. A +10% change is the smallest step the starting data uses.
- Upgrading should feel like getting better at fishing, never like unlocking fish (Pillar 1).
- The Dab Rig with the Gas Mask should feel like a big, funny jump in the Chill Meter, with the cost visible in grams.

## UI Requirements

This system has no screen. It must supply what the Smoke & Tackle menu, the Stash menu, item cards and the shop need:

- Name, short name, kind, slot or ladder, and rarity (as a word and a colour).
- Each modifier as a readable line ("+10% cast distance", "+0.2 s hook-set window", "×2 chill per hit"), built from the stat key and amount, never typed by hand.
- For a lure, its target tag as a word ("bass", "trout").
- Flags as short tags ("Needs concentrate", "No paddle stop", "Shareable"). The *usable while paddling* tag says the item takes no paddle hold (Chill Meter & Smoking rule 6); every item can be smoked while paddling.

> **📌 UX Flag — Gear & Item Database**: this system has UI requirements. In Pre-Production, run `/ux-design` for the Smoke & Tackle menu and the item card before writing epics.

## Cross-References

| This document says | It relies on | Where | State |
|---|---|---|---|
| A lure carries a tag and a bias up to `lure_bias_cap` | The closed tag list, the cap, what bias may touch, the catch request | `design/gdd/fish-database-spawn-tables.md`, rule 9, "How a cast becomes a catch", Formula 2 | Approved 2026-11-16 |
| No stat key touches rarity odds | Rarity odds | `design/gdd/fish-database-spawn-tables.md`, Formula 1 | Approved 2026-11-16 |
| Each stat key's base value | Base values | Written: Player Controller (`design/gdd/player-controller.md`), Casting & Tangle (`design/gdd/casting-tangle.md`), Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`), Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`), Inventory & Storage (`design/gdd/inventory-storage.md`), Bite Timing (`design/gdd/bite-timing.md`, Formulas 1 and 3), Reel-in Needle (`design/gdd/reel-in-needle.md`, Formula 1; `line_forgiveness` base 0) | Approved for the written six (Bite Timing approved 2026-11-23); Reel-in Needle Designed 2026-11-23, not yet reviewed |
| Item prices | Pricing (Formula 5) | Economy | Written 2026-11-23 (Approved 2026-11-23) |
| What is owned and equipped; capacity rules | Ownership | `design/gdd/inventory-storage.md` | Approved |
| Starting kit; five Tackle Box slots; gas mask ×2; no lost gear in a blackout | Owner decisions | `design/game-brief.md`, Home and Smoking sections | Approved |
| Item list, rarities, stat words, ladder values | Content | `design/catch-n-burn/content-areas-fish-strains.md`, Shop catalogue | Draft v0.2 |
| Gear makes fish easier, never available | Pillar 1 | `design/gdd/game-concept.md`, Game Pillars | Approved 2026-11-16 |
| Item models and rarity colours | Shape language, colour | `design/art/art-bible.md`, Sections 3 and 4 | Written |

## Acceptance Criteria

Checked against the QA lens: every core rule and formula has a criterion, each THEN is measurable, the formula is tested at its floor, cap and zero, and at least one criterion crosses into another system. Formula 2 and the ladder table are data, covered through Formula 1 and the load checks.

**Data rules** — automated

Tests that load lure data use a fixture Fish Database (tag list `bass`, `panfish`, `trout`; `lure_bias_cap` 3), because the real tag list is content work (Fish Database Open Question 2). Formula results are compared with a tolerance of 0.0001, not exact float equality.

- **AC-1** — **GIVEN** the shipped data, **WHEN** the database loads, **THEN** it reaches Ready and every item named in the content file's shop catalogue is present with the kind and rarity listed there.
- **AC-2** — **GIVEN** test data with two items sharing an id, **WHEN** it loads, **THEN** the state is Failed and the report names the id.
- **AC-3** — **GIVEN** test data with a modifier on an unknown stat key, or a percent modifier on `hookset_window`, **WHEN** it loads, **THEN** the state is Failed and the report names the item and the key.
- **AC-4** — **GIVEN** test data with a factor of 0.1 or of 5, **WHEN** it loads, **THEN** the state is Failed and the report names the item.
- **AC-5** — **GIVEN** the fixture Fish Database and test data with a lure tagged `not_a_tag` (not on the fixture list), or with a bias of 3.5 (above the fixture's `lure_bias_cap` 3), **WHEN** it loads, **THEN** the state is Failed and the report names the lure.
- **AC-6** — **GIVEN** test data in which the Hard-Side Cooler has 4 stash slots (not above the Lunchbox), or a ladder has two starters, **WHEN** it loads, **THEN** the state is Failed and the report names the ladder.
- **AC-7** — **GIVEN** test data with `pct_floor` −1.0 or `pct_cap` 4, **WHEN** it loads, **THEN** the state is Failed and the report names the knob.
- **AC-8** — **GIVEN** the shipped data with one item renamed in the data file only, **WHEN** that item's record is read, **THEN** it carries the new name. (Proves nothing is written in code.)

**Formula 1, resolving a stat** — automated, unit

- **AC-9** — **GIVEN** `bite_wait` base 5 and a loadout with one −15% `bite_wait` modifier, **WHEN** the stat is resolved, **THEN** the value is 4.25.
- **AC-10** — **GIVEN** `hookset_window` base 1.5 and a +0.2 flat modifier, **WHEN** it is resolved, **THEN** the value is 1.7.
- **AC-11** — **GIVEN** a +10% and a +15% modifier on one stat with base 1, **WHEN** it is resolved, **THEN** the value is 1.25 (added, not 1.265 multiplied).
- **AC-12** — **GIVEN** base 1 and percents of −30%, −25% and −20%, **WHEN** resolved, **THEN** the value is 0.5 (the floor); and **GIVEN** +60% and +60%, **THEN** 2.0 (the cap).
- **AC-13** — **GIVEN** base 1.5 and a flat modifier of −3, **WHEN** resolved, **THEN** the value is 0.
- **AC-14** — **GIVEN** an empty loadout, **WHEN** every stat key is resolved with base 7, **THEN** each value is exactly 7.
- **AC-15** — **GIVEN** base 1 and the Dab Rig with the Gas Mask, **WHEN** `chill_per_hit` and `grams_per_hit` are resolved, **THEN** they are 6.0 and 2.0; and with the One Hitter alone, 1.0 and 0.5.

**Slots, ladders and ownership**

- **AC-16** — automated — **GIVEN** a new game, **WHEN** the starting loadout is read, **THEN** it holds Grandpa's Cane Pole and the One Hitter equipped, the line, lure and mask slots empty, and the Lunchbox (4 stash slots), Rope Stringer (5) and Rental Kayak in use.
- **AC-17** — automated — **GIVEN** a player owning the Lunchbox and the Marine Cooler, **WHEN** `stash_slots` is resolved, **THEN** it is 9; and after the Hard-Side Cooler is also given, still 9.
- **AC-18** — integration, needs Inventory — **GIVEN** the rod slot holds a rod, **WHEN** the player tries to empty it, **THEN** the request is refused and the same rod stays equipped.
- **AC-19** — integration, needs Chill Meter & Smoking — **GIVEN** the smoking slot is empty and the Cooler holds weed, **WHEN** the player presses F on the water, **THEN** no hit happens and no weed is used.
- **AC-20** — integration, needs Hunger and Inventory — **GIVEN** a player with non-starter gear owned and equipped, **WHEN** they drink a 10th beer and black out, **THEN** owned and equipped gear is identical before and after.
- **AC-21** — automated — **GIVEN** two loadouts, one with the Baitcaster and one with Grandpa's Cane Pole, **WHEN** `needle_speed` is resolved for each with the same base, **THEN** the Baitcaster's is 10% higher (a faster needle, the price of further casts) and the Cane Pole's equals the base.
- **AC-22** — automated — **GIVEN** the debug toggle is on, **WHEN** the Graphite Pro Rod is equipped through it, **THEN** `green_zone` resolves to 1.2 × base.

**Across systems**

- **AC-23** — automated, integration with the Fish Database, seeded — **GIVEN** tier 3 at Lil' Puffin' Pond, an empty logged set, and no flag raised (no YAK LOCK bonus, no Lost Legend due), **WHEN** 100,000 catches are requested once with no gear and once with each rod, each lure, each smoking item and the Gas Mask in turn, at Chill state 1 and again at Chill state 4, **THEN** Legendary and Epic stay inside the Fish Database's bands for that state every time (state 1: 9.5–10.5% and 15.4–16.6%; state 4: 14.9–15.9% and 24.0–25.2%). (Pillar 1: at a given Chill state, gear never changes rarity odds; smoking items change them only by changing the state.)
- **AC-24** — automated — **GIVEN** a `trout` lure with bias 3 equipped, **WHEN** Bite Timing asks for the equipped lure's tag and bias, **THEN** it receives tag `trout` and bias 3; and **GIVEN** the lure slot is empty, **THEN** it receives none.
- **AC-25** — UI, retained screenshot, needs the Smoke & Tackle menu — **GIVEN** the Spincast Combo, **WHEN** its card is shown, **THEN** it reads "+10% cast distance", generated from the data.
- **AC-26** — automated, integration with the Fish Database, seeded — **GIVEN** tier 1, **WHEN** 10,000 catches are requested once with each lure and each smoking item equipped in turn, **THEN** every catch is Common or Uncommon. (Pillar 1: no item opens a rarity.)

**Flat ceiling, percent range, mask and flags** (added after the 2026-11-16 design review)

- **AC-27** — automated — **GIVEN** `hookset_window` base 1.5, three +0.2 flat modifiers and `flat_max` 0.5, **WHEN** resolved, **THEN** the value is 2.0; and **GIVEN** test data with one item at +0.6 on `hookset_window` (above `flat_max`), or a stackable flat key with no `flat_max`, **WHEN** it loads, **THEN** the state is Failed and the report names the item or key; and **GIVEN** test data with `flat_max` 0 or 1.2 on `hookset_window`, or 5 on `line_forgiveness`, **WHEN** it loads, **THEN** the state is Failed and the report names the key.
- **AC-28** — automated — **GIVEN** test data with a percent modifier of −0.6 or +1.1, or a per-key `pct_floor` of −1.0, **WHEN** it loads, **THEN** the state is Failed and the report names the item or key.
- **AC-29** — automated — **GIVEN** the Gas Mask equipped and the smoking slot empty, **WHEN** `chill_per_hit` is resolved with base 1, **THEN** the value is 1.0; and with the One Hitter also equipped, 2.0.
- **AC-30** — integration, needs Chill Meter & Smoking and Strains — **GIVEN** the Dab Rig equipped and no concentrate in the Cooler, **WHEN** the player presses F on the water, **THEN** no hit happens and nothing is used up.
- **AC-31** — integration, needs Chill Meter & Smoking and Player Controller — **GIVEN** the player is in Player Controller's Kayak state, **WHEN** they press `smoke` with the Puff-Go equipped, **THEN** a hit happens and the paddle is not held; and **WHEN** they press `smoke` with any other smoking item, **THEN** a hit happens and the paddle is held for `hit_hold_s`.
- **AC-32** — automated — **GIVEN** a save holding an item id the data has marked retired, **WHEN** the save loads, **THEN** the game starts, the item is held as an inert item, and no stat changes.

**Co-op, load order and the resolve call** (added after the 2026-11-16 re-review and third review)

- **AC-33** — automated — **GIVEN** two players' loadouts, player A with the Baitcaster and player B with Grandpa's Cane Pole, **WHEN** `needle_speed` is resolved for each with the same base, **THEN** A's is 10% higher and B's equals the base; and **WHEN** A also equips a −15% `bite_wait` lure, **THEN** B's `bite_wait` is unchanged.
- **AC-34** — automated — **GIVEN** the fixture Fish Database held in Unloaded, **WHEN** this database is told to load, **THEN** it stays Unloaded and checks nothing, and a `resolve` call is refused with an error naming the state; and **WHEN** the fixture reaches Ready, **THEN** this database moves to Checking.
- **AC-35** — automated — **GIVEN** test data whose starting kit names an item id that does not exist, or puts the Lunchbox in the rod slot, **WHEN** it loads, **THEN** the state is Failed and the report names the starting-kit entry. (Data rule 6; AC-16 is its positive case.)
- **AC-36** — automated — **GIVEN** the database is Ready, **WHEN** `resolve` is called with the stat key `luck`, **THEN** the call is refused with an error naming the key and no value is returned.
- **AC-37** — automated (added 2026-11-30, cross-GDD review C1-01) — **GIVEN** test data with the Baitcaster (+25% `cast_distance`) and a test lure with +20% `cast_distance`, **WHEN** `cast_distance` is resolved with base 23 m, **THEN** it is 29.9 m (1.30 × base, the per-key cap), never 33.35 m (1.45 ×); **AND GIVEN** the Baitcaster alone, **THEN** it is 28.75 m.

**Not acceptance criteria: playtest questions**

Is a +10% step noticeable within a few catches; does the Dab Rig with the Gas Mask feel funny rather than broken; does buying gear feel like getting better at fishing rather than unlocking fish.

**Gaps found by the QA check**

- **No performance criterion yet**: the budget is now set (60 fps on min-spec hardware (platform decision 2026-12-14, P2)). A stat resolve is a few additions, so a criterion like the Fish Database's AC-49 can be added when a build exists on that hardware.
- **AC-1 cannot pass yet**: lines, most lures, The Unc Stick, kayaks and foods have words, not numbers (Open Questions 2–4 and 6).
- **AC-18 to AC-20, AC-25, AC-30 and AC-31 wait on other systems.**

## Open Questions

| # | Question | Who settles it | By when |
|---|---|---|---|
| 1 | ~~**Stringer slots 5 → 8 → 12 → 18, and the Rope Stringer as a starter.**~~ **Closed 2026-11-16**: the owner confirmed both; the brief's starting kit now lists the Rope Stringer. | Owner | Done |
| 2 | **Numbers for lines, lures and The Unc Stick.** The content file gives words ("line strength", "species bias", "all rod stats"). Lures also need their tags; only Topwater = bass is named. | Owner and content work | Starter items before the MVP; the rest before Jane (Alpha) |
| 3 | ~~**Kayak numbers** for `paddle_speed` and `tip_resistance`.~~ **Closed 2026-11-17**: the owner chose Sit-on-Top +0.75 m/s / +1.5 and Pedal +1.5 m/s / +3.0 with the Player Controller doc, which owns the bases (4.5 m/s, 5.0). | Owner, with the Player Controller doc | Done |
| 4 | **Resolved 2026-11-22** (Strains & Unlock Chain rule 2; owner): concentrate is a form of each strain, not a separate item; a stack is a strain `id` plus a form. ~~**Concentrate**: is it a separate item, or a version of each strain? Four smoking items need it.~~ | Strains & Unlock Chain doc | Done |
| 5 | ~~**Cough stun**~~ **Closed 2026-11-22 (owner, Chill Meter & Smoking)**: there is no cough stun, so the Scientific Bong's line is dropped. It now matches the Beaker Bong's numbers; giving it a distinct trait is content work. | Owner, in the Chill Meter doc | Closed |
| 6 | ~~**Food amounts**~~ **Closed 2026-11-22 (owner, Hunger, Munchies & Drunk Formula 3)**: the ladder is tiny 10, small 25, medium 45, large 70, huge 90, full 100, one ladder for both columns; each shipped food's amounts are in that GDD's food table. Data rule 11 checks them. | Hunger, Munchies & Drunk doc | Done |
| 7 | **Regional legendary snacks**: sold only in their region, or everywhere once that region is open? | Shop and Economy docs | Alpha |
| 8 | ~~**JSON or Godot resource files?** Shared with the Fish Database.~~ **Closed 2026-12-14 (owner, ADR-0004)**: JSON, `res://data/content/gear.json`; knobs in `res://data/tuning/gear_db.json`. | Architecture decision | Done |
| 9 | **Feasibility is unchecked**: `docs/engine-reference/godot/modules/` has no scripting reference. | Technical director | Technical Setup |
| 10 | ~~**No performance budget.**~~ **Closed 2026-11-16**: 60 fps on Steam Deck (16.67 ms), in `project.yaml`. | Owner | Done |
| 11 | **Item prices**, including The Unc Stick's late-game price. **Answered 2026-11-23** by Economy Formula 5 (rarity × kind, with a per-item override), except The Unc Stick's own price (Economy Open Question 2). | Economy doc | Unc Stick at Alpha |
| 12 | ~~**A closed species-tag list.**~~ **Closed 2026-11-16**: Fish Database rule 9 defines one closed tag list, which data rule 4 and AC-5 check lure tags against. Writing the full list is content work (Fish Database Open Question 2; lure tags, Open Question 2 here). | Fish Database & Spawn Tables doc | Done |
| 13 | **`flat_max` values** for `hookset_window` and `line_forgiveness`. The owner chose a per-key ceiling and its safe range (0.1–1.0 s and 1–4, 2026-11-16); the starting +0.5 s and +2 are proposals. **Closed 2026-11-23:** Bite Timing adopts `hookset_window` +0.5 s (its Formula 3, a 1.5–2.0 s window); Reel-in Needle adopts `line_forgiveness` +2 (its Formula 1; owner decision 2026-11-23). | Owner, with the Reel-in Needle doc | Closed |
| 14 | ~~**Units of the meter keys** and the base behind `sweet_spot_bonus`.~~ **Closed 2026-11-16 (owner)**: each meter runs 0–100 points, and `sweet_spot_bonus` applies to the 3 s gap. The Hunger and Bite Timing docs must adopt both. | Owner | Done |
| 15 | ~~**Can fast smoking gear farm the YAK LOCK bonus?**~~ **Closed 2026-11-22 (owner, Chill Meter & Smoking rule 11 and Formula 5)**: after a YAK LOCKED the meter must fall below `yak_rearm_pct` (50) before the next bonus can be paid, so even the Dab Rig with the Gas Mask earns at most one every ~161 s, at most 7 in a 1,080 s day. Economy owns any price damper for repeat Legendaries. | Chill Meter & Smoking doc | Closed |
