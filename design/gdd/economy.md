# Economy

> **Status**: Approved 2026-11-23 (second `/design-review`, lean: APPROVED, 0 blocking, 4 recommended open; log: `design/gdd/reviews/economy-review-log.md`). Earlier: designed 2026-11-23 (lean, guided); first `/design-review` 2026-11-23 (lean): NEEDS REVISION, 2 blocking and 9 recommended; the 2 blocking and 8 recommended applied the same day (Appraise's missing decision hinge left to the playtest). 2026-11-30: status line updated (Technical Setup gate, Concern 2); "minimum text size" reference dropped (owner decision, cross-GDD review C4-02); no rule changed
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode (not an approval)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-30
> **Last Verified**: 2026-11-23
> **Implements Pillar**: Pillar 1 (The High Is the Progression: money restocks and travels, never unlocks); Pillar 2 (Chill First, Never Punishing: being broke is never a dead end)

## Summary

Economy is each player's wallet and every price in the game: a catch is worth its rarity's base price, raised for weight and for a trophy, and paid in full by The Drop Box overnight or at half its rarity's base price (for its area, and lower for a repeat Legendary) by Quick Sell at once; strains, gear, food, pond pictures and tickets are priced by tier, rarity and area. It makes "sell fish → buy weed" a real decision (race midnight to the box, or Quick Sell now) without ever letting money open a fish, a pond or an area (Pillar 1), and being broke is always a detour, never a dead end (Pillar 2).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Fish Database & Spawn Tables; Inventory & Storage; Fishing Log & Unc; Day, Night & Sleep; Strains & Unlock Chain; Gear & Item Database` (provisional: Deliveries & Drop Box)

## Overview

Economy is the game's money: each player's cash, what every catch sells for, and what everything the player buys costs. It prices a catch from what the Fish Database rolled (its rarity, how far up its weight range it came, and whether it is a trophy), and it sells catches two ways. **The Drop Box** pays the full price, overnight, when Jimmy collects (Day, Night & Sleep's handover). **Quick Sell** pays a lower price at once, for a player who is broke or does not want to end the day. A fish left outside The Drop Box at the overnight spoils and is worth only the Quick Sell price. On the buying side it prices The Guy's strains by tier and form, Jane's gear and food by kind and rarity, the Map's pond pictures and Joe's area tickets, and it takes the money; what may be bought is decided elsewhere (Strains & Unlock Chain's `can_buy`, Gear & Item Database's catalogue).

The player meets it at every sale and every order: deciding whether to race midnight to the box or Quick Sell now, checking whether the day's catch covers the next gram of Top Shelf, saving for the next pond's picture. It serves Pillar 1 by staying on its side of the line: **money restocks strains, buys gear and pays for travel, and never opens a fish, a rarity, a pond or an area** (game concept, design test). It serves Pillar 2 by making being broke a detour, never a dead end: a sober player can always catch Commons and Quick Sell them. Without it the loop's second step ("sell fish") would have nothing to say, and the brief's Drop Box versus Quick Sell choice would not exist.

## Detailed Design

### Core Rules

> **Owner change 2026-12-22 (rebalance for the 12-minute day; not re-reviewed).** `day_length_s` went from 1080 to 720, so a day is about **20 catches**, not 30 (the same unmeasured 36 s a catch). Two tables rise by 1.5 so a day's income and the weed share of it stay where Formula 4 put them:
> - `base_price` 200 / 500 / 1,200 / 3,000 / 8,000 → **300 / 750 / 1,800 / 4,500 / 12,000**. Quick prices follow (a Common is $1.50).
> - `gram_price` 1,000 / 1,800 / 3,500 / 6,000 → **1,500 / 2,700 / 5,250 / 9,000**. Without this, weed would cost a third less of a day's income.
> - A day still earns about $70 / $115 / $210 / $440 (sober, Reggie, Home Grown, Top Shelf). The next tier's weed is 42 to 51% of that at the free-food pace (2.0 g a day; was about 32 to 39%) and 57 to 69% smoking all day (2.8 g; as before).
> - Gear, food, beer, pictures, tickets and Appraise fees are unchanged: they were priced in days of income, which has not moved.
>
> Worked examples and Acceptance Criteria below still use the old tables. Pinned by `tests/unit/economy/day_pace_test.gd`.


*`economy-designer`, `systems-designer` and `game-designer` not consulted for this section — Lean mode. Review manually before production.*

Owner decisions of 2026-11-23 are marked in the rules: a catch is priced by rarity, weight and trophy, with no per-species table; Quick Sell pays 50% of the rarity's base price; Appraise reveals the full price; repeat Legendary sales pay less (cross-GDD review D-11); one wallet per player, and the player who drops a catch in The Drop Box is paid for it (D-13). Every number is in Formulas, untuned.

**Cash**

1. **Each player has one wallet.** Cash is a whole number of cents, never below 0 and never above `cash_max`. A new player record starts at 0 (brief: the starting kit has $0), whether it is New Sesh or a guest's first join. The wallet is saved in the player's own section (Save/Load rule 9). Progression is per save (brief): a guest's wallet in a host's session lives in the host's save, and the guest's own save is untouched.
2. **All money moves through two calls.** `add_cash(player, cents, reason)` adds, holding the total at `cash_max`. `spend(player, cents, reason)` succeeds only if the player has at least that much: it takes the whole amount and returns true, or changes nothing and returns false. There is no debt, no partial payment and no credit. Every change emits `cash_changed(player, cash, delta, reason)` for the HUD and the phone.
3. **Money never opens anything** (Pillar 1). Before any purchase this system asks the owner whether it is allowed: Strains & Unlock Chain's `can_buy` for a strain, the shop's stock for gear and food, Pond & Area Travel for a pond picture or a ticket. It prices and charges; it never decides what may be bought.

**Selling**

4. **What can be sold.** Fish and junk on the player's stringer, and nothing else. A Lost Legend never reaches the stringer (Inventory & Storage rule 3), so it is never sold. Gear, strains, food and beer are never bought back.
5. **Every catch has two prices** (Formulas 1 and 2). The **full price** is what The Drop Box pays for a fresh fish: the rarity's base price, raised for weight and for a trophy. The **quick price** is Jimmy's instant offer: `quick_sell_pct` (50%) of the rarity's **base** price for the fish's area (`base_price × area_mult`) and, for a repeat Legendary, times rule 6's multiplier, whatever the weight or trophy (owner decisions 2026-11-23; basing it on the base price, not the full price, is what leaves Appraise something to reveal). A spoiled fish is worth only its quick price, wherever it is sold (brief). **Junk** pays its own value (Formula 1), fresh or not, box or Quick Sell, because junk never spoils (Inventory & Storage rule 4) and pennies are not worth a trip.
6. **Repeat Legendaries pay less** (owner decision 2026-11-23; cross-GDD review D-11). A Legendary's full price **and its quick price** fall with each earlier sale of the same entry by the same player, read from that player's Fishing Log `sold` count at the moment of the sale, down to a floor (Formula 2). The same multiplier applies to both, so a Quick Sold or spoiled repeat Legendary is damped too; an undamped quick price would be a fixed $40 farm, the one D-11 exists to stop. The first sale of each pond's Legendary is always full price. No other rarity is touched, so the duplicate Commons a sober player lives on always pay the same.
7. **Quick Sell pays at once.** On the sell screen (at the MVP, the stand-in screen at the dock; from the Vertical Slice, Jimmy on the Flip Phone) the player picks catches from their stringer. For each, in order: Inventory & Storage's `remove_catch`, then `add_cash` with its quick price, then `fish_sold(player, entry)` for a fish (not for junk) to the Fishing Log.
8. **The Drop Box pays overnight, to whoever dropped the catch** (owner decision 2026-11-23; D-13). Deliveries & Drop Box owns the box and records, for each catch, the player who put it there. At the overnight's step 2 (Day, Night & Sleep rule 8; spoilage has already run at step 1, so a fish dropped before the overnight is fresh), this system's `price_box` call takes every catch in the box with its dropper and its drop number `seq` (Deliveries & Drop Box) and prices them in `seq` order, except that Legendaries of one entry go highest first (by the price each would get as a first sale: a fresh one's full price, a spoiled one's quick price; ties in drop order), so a trophy never takes the damped price because a plainer fish of its entry was dropped before it. A fresh fish is priced at its full price, a spoiled fish (one already spoiled when it was dropped) at its quick price, junk at its value. Each fish emits `fish_sold(dropper, entry)` before the next catch is priced, so two Legendaries of one entry in the same night count as a first and a repeat. It returns to Deliveries & Drop Box, for each player it credits (the dropper, or the host if the dropper's record is gone), a **payout**: the priced catches as an ordered list of lines (the catch and its price in cents) and their total. Deliveries & Drop Box keeps the payout for the collect screen (UI Requirements: each fish sold, its price, the total). The cash waits in the box until that player collects it, and Deliveries & Drop Box then calls `add_cash` (brief: "collect the cash with your deliveries after you sleep").
9. **Prices show before a sale.** The sell screen always shows each catch's quick price. A spoiled fish and junk show their only price.
10. **Appraise reveals the full price** (owner decision 2026-11-23). For a fee (Formula 3) the player appraises one fresh fish on their stringer: `spend` takes the fee, the catch is marked **appraised** (a saved flag on the catch, Inventory & Storage), and from then on the sell screen shows its full price ("Drop Box: $X") as well. The full price shown is computed when shown, so a Legendary appraised before a sale shows the lower repeat price afterwards. The fee is a flat amount by rarity, so it reveals nothing the player cannot already see. Junk and spoiled fish cannot be appraised (there is nothing more to learn); a player who cannot pay the fee is refused, and nothing changes.

**Buying**

11. **Strains from The Guy.** An order names an unlocked strain (`can_buy` true), a form (flower or concentrate; Strains & Unlock Chain rule 2) and an amount in Inventory & Storage's `gram_step_mg` steps. Its price is Formula 4, charged in full with `spend` when the order is placed; if `spend` fails, no order is placed. Economy's `order_strain(player, strain, form, mg)` does the `can_buy` check, the step check and the charge, and returns the price paid or a refusal; Deliveries & Drop Box holds the order, delivers it into the box at the overnight's step 3, and the player's Collect all then calls `add_home`. A cancelled order is refunded in full with `add_cash(player, paid, "refund")`.
12. **Gear, food and beer from Jane** (Shop (Jane), Alpha). Each item has a price from Formula 5: a price per kind and rarity, which an item's own price may override in the data. A ladder's steps must cost more as they rise (data check). The Unc Stick, which is better at everything (cross-GDD review D-03), is priced as the last rod. What is in stock and what a player already owns is the shop's.
13. **Pond pictures and area tickets.** The next pond's picture on the Map and Joe's ticket to a new area each have a price from Formula 6, by how far into the game the pond or area is. Whether a player may buy one (the pond's Legendary caught; all 36 of an area's species logged) is Pond & Area Travel's.
14. **Prices are fixed.** No price changes with the time of day, the day number, the Chill state, the weather or what other players do. There is no market, no interest, no rent, no tax and no daily cost (Pillar 2: nothing drains the wallet while the player is away). Fish prices rise only by area (Formula 1's `area_mult`), so a later area's catch is worth more.

**Co-op**

15. **Each player pays for their own purchases from their own wallet**, and nothing moves cash between players at the MVP. The host runs every transaction and tells the guests the result (the same host authority as the Fish Database's rolls). Whether players can give each other cash is an open question.

### States and Transitions

This system keeps one value per player, the wallet, and no state machine of its own. A catch moves through the states below; Inventory & Storage and Deliveries & Drop Box own where it is, and this system only reads its state to price it.

| Catch state | Sell screen shows | Quick Sell pays | The Drop Box pays at the overnight |
|---|---|---|---|
| Fresh fish, not appraised | Quick price | Quick price | Full price |
| Fresh fish, appraised | Quick price and full price | Quick price | Full price |
| Spoiled fish | Quick price | Quick price | Quick price |
| Junk | Its value | Its value | Its value |
| Sold | — (gone) | — | — |

| From | To | Trigger |
|---|---|---|
| Fresh, not appraised | Fresh, appraised | Appraise, fee paid (rule 10) |
| Fresh (either) | Spoiled | The overnight's step 1, outside The Drop Box (Inventory & Storage rule 11) |
| On the stringer | Sold | Quick Sell (rule 7) |
| In The Drop Box | Sold | The overnight's step 2 (rule 8) |

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns the line between them |
|---|---|---|---|
| Fish Database & Spawn Tables (Approved) | A catch's rarity, weight fraction and trophy flag, its pond (for the area), and junk value bands in cents (read from the catch, never asked) | — | Fish Database owns what was caught; this system owns every dollar figure (its Interactions row) |
| Inventory & Storage (Approved) | Each catch's facts, including spoiled and the new appraised flag | `remove_catch` for Quick Sell; the appraised flag set on a catch | Inventory owns where a catch is and its flags; this system owns its price |
| Fishing Log & Unc (Approved) | A player's `sold` count for an entry (for the repeat Legendary price) | `fish_sold(player, entry)` for every fish sold, Quick Sell or overnight | The Log owns the counts; this system owns who is credited (rule 8) |
| Day, Night & Sleep (Approved) | — (the overnight's step 2 reaches this system only through Deliveries & Drop Box's `price_box` call; ADR-0003, cross-GDD review C3-08) | — | Day, Night & Sleep owns when; this system owns how much |
| Deliveries & Drop Box (Designed 2026-11-23) | The box's contents with each catch's dropper; collecting cash from the box; placed orders | Per-player payouts (a price line per catch and the total); order prices (charged) | Deliveries owns the box, orders and the stand-in screen (Inventory & Storage's Interactions); this system owns prices and the wallet |
| Strains & Unlock Chain (Approved) | `catalogue`, `can_buy(player, strain)`, each strain's tier | — | Strains owns what may be bought; this system owns the price (its rule 8) |
| Gear & Item Database (Approved) | Each item's kind, rarity and ladder step | — | Gear owns items; this system owns every item price (its Interactions row) |
| Hunger, Munchies & Drunk (Approved) | Each food's and the beer's size (its food ladder), to price them | — | Hunger owns what food does; this system owns what it costs |
| Shop (Jane) *(Alpha, not designed)* | A purchase request | The item's price; `spend` | The shop owns stock and the screen |
| Pond & Area Travel *(Alpha, not designed)* | Whether a picture or ticket may be bought; how far into the game it is | Its price; `spend` | Travel owns eligibility; provisional |
| Save/Load (Approved) | — | Each player's cash, in their player section | This system owns cash |
| HUD & Catch Banner (Designed 2026-11-23); Flip Phone & FishMail, Home & Dock Menus *(not designed)* | — | `cash_changed`; prices for the screens | The screens own how they look |
| Multiplayer *(Alpha, not designed)* | — | Host-run transactions | Multiplayer owns replication |

## Formulas

*`systems-designer` and `economy-designer` lenses applied in this session (every variable worked at its minimum, maximum and 0; costs checked against the loop's pace). Starting values are owner-approved proposals (2026-11-23), untuned: no source (brief, content file, browser sketch) gives a price.*

**Money is whole cents.** Every price is computed in cents and stored as an integer. A full price rounds to the nearest cent (half up); a quick price rounds down. Per-rarity lists in the data file have five entries, Common (0) to Legendary (4); a Lost Legend is never sold (rule 4).

**Arithmetic is fixed so a price is the same on every machine.** Evaluate each formula left to right as written, in 64-bit floats, with `repeat_mult` built by repeated multiplication, and round as `round(x) = floor(x + 0.5 + 1e-9)` and `floor(x) = floor(x + 1e-9)`. The epsilon keeps a product that is a whole or half cent in exact arithmetic (0.5 × 8,000 × 0.6 = 2,400; 500 × 1.001 = 500.5) from landing a cent low.

**The pace the prices are set against** (an estimate, to be checked in the Godot prototype): an 18-minute day (`day_length_s` 1,080) gives about **30 catches** (a 20 to 30 s cycle of cast, wait, hook-set and fight, plus trips to the box), and holding Stoned with the One Hitter takes about **2.5 g of flower a day** (100 mg a hit, about one hit every 26 s for the 56% of a day that Hunger's MVP food ceiling allows).

### Formula 1: Full price of a catch

The full_price formula is defined as:

`full_price = round(base_price[r] × area_mult[a] × (1 + weight_bonus × wf) × (trophy ? trophy_mult : 1) × repeat_mult)`
`junk_value = floor((junk_lo + junk_hi) ÷ 2)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| base_price[r] | int (cents) | 10–100,000 each, rising with rarity; start 200 / 500 / 1,200 / 3,000 / 8,000 | data file | Price of a fish of rarity `r` at the bottom of its weight range, with no trophy, in the first area. About ×2.5 a rarity |
| area_mult[a] | float | 1.0–5.0 each, never falling with area; start 1.0 + 0.25 × area index (1.0 to 2.75) | data file | How much more an area's catch is worth. `a` is the area of the pond the fish came from: its position in the Fish Database's area list, from 0 (the Fish Database owns which area a pond is in) |
| wf | float | 0 to under 1 | the catch (Fish Database Formula 4) | How far up its weight range the fish came. Averages 0.38 at the starting skew |
| weight_bonus | float | 0–2.0 (start 0.5) | data file | The most a top-weight fish adds: +50% |
| trophy | bool | true / false | the catch's trophy flag | About 1 fish in 32; never a Lost Legend |
| trophy_mult | float | 1.0–5.0 (start 2.0) | data file | A trophy's multiplier |
| repeat_mult | float | Formula 2 | calculated | 1 except for a repeat Legendary |
| junk_lo, junk_hi | int (cents) | per junk item | Fish Database data (the junk value band) | Junk pays the middle of its band, the same box or Quick Sell |

**Output Range:** at the starting values, a fish's full price runs from **$2.00** (a Common at the bottom of its range, first area) to **$660.00** (a trophy Legendary at the top of its range in the eighth area: 8,000 × 2.75 × 1.5 × 2). In the first area: Common $2.00–$3.00, $6.00 as a trophy; Legendary $80–$120, $240 as a trophy. The average fish of a rarity is worth 1.19× its base. A trophy fish is already at least 1.475× for weight, so a trophy pays about 2.95×.

**Examples:**
- A Common, wf 0.33, no trophy, first area: 200 × 1.165 = **$2.33**.
- A trophy Rare, wf 0.97, first area: 1,200 × 1.485 × 2 = **$35.64**.
- A Legendary sold for the third time by the same player (repeat_mult 0.4), wf 0.38: 8,000 × 1.19 × 0.4 = **$38.08**.
- Junk with a 5–25 cent band: **$0.15**.

**Boundaries checked:** `weight_bonus` 0 makes weight worth nothing, so Appraise reveals only the trophy premium (legal). `trophy_mult` 1 makes a trophy worth only its weight (legal). `area_mult` below 1 would make a later area pay less, so its floor is 1.0 and the data check refuses a value that falls from one area to the next. A `base_price` that falls with rarity would make a rarer fish worth less; the data check refuses it. Nothing here can reach 0 or go negative: every factor is at least its floor and `base_price` is at least 10 cents.

### Formula 2: Quick price and the repeat Legendary

The quick_price formula is defined as:

`quick_price = floor(quick_sell_pct × base_price[r] × area_mult[a] × repeat_mult)`
`repeat_mult = (r = Legendary) ? max(leg_repeat_floor, leg_repeat_decay ^ k) : 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| quick_sell_pct | float | 0.1–0.9 (start 0.5) | data file | Jimmy's instant offer, as a share of the base price (owner decision 2026-11-23) |
| k | int | 0 or more | Fishing Log & Unc: the selling player's `sold` for this entry, before this sale | Earlier sales of this Legendary by this player |
| leg_repeat_decay | float | 0.3–1.0 (start 0.6) | data file | Each repeat sale's multiplier (owner decision 2026-11-23: damper, Legendary only) |
| leg_repeat_floor | float | 0.1–1.0 (start 0.4) | data file | The lowest a repeat Legendary falls to: 0.4 × $80 = $32, about an Epic ($30) |

**Output Range:** a quick price runs from **$1.00** (any Common, first area) to **$110.00** (a first-sale Legendary in the eighth area). Because it ignores weight and trophy, Quick Sell pays about **42%** of an average fish's full price and about **17%** of a trophy's. A spoiled fish pays its quick price. Repeat Legendaries: full price ×1, ×0.6, then ×0.4 from the third sale on ($80, $48, $32 at the base, first area).

**Example:** a trophy Legendary, first sale, first area: full price 8,000 × 1.485 × 2 = $237.60; quick price 0.5 × 8,000 = **$40.00**. A Common of any weight: **$1.00**.

**Boundaries checked:** `quick_sell_pct` 0 would make a spoiled fish worthless and Quick Sell pointless, against Pillar 2, so its floor is 0.1. At 1.0 the quick price of a bottom-weight fish would equal its full price, and the Drop Box would be worth nothing for it, so the cap is 0.9; below that, the box always pays more for a fresh fish (its full price is at least the base, the quick price at most 90% of it). `leg_repeat_decay` 1.0 turns the damper off (legal for tests). `k` has no upper limit and `repeat_mult` never falls below `leg_repeat_floor`.

### Formula 3: Appraise fee

The appraise_fee formula is defined as:

`appraise_fee = appraise_fee_table[r]`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| appraise_fee_table[r] | int (cents) | 0–10,000 each, never falling with rarity, and below the lowest quick price a fish of that rarity can fall to in the first area (a Legendary's with `leg_repeat_floor` applied: 1,600 at the start); start 25 / 50 / 100 / 200 / 500 | data file | The fee to appraise one fresh fish of rarity `r` |

**Output Range:** $0.25 (Common) to $5.00 (Legendary), the same in every area. The fee depends on rarity alone, which the player already sees, so paying it reveals nothing before the result (rule 10). It is under the lowest quick price a fish of its rarity can fetch, so appraising a fish never costs more than it could sell for at once.

**Example:** appraising the trophy Legendary above costs $5.00 and shows "Drop Box: $237.60" beside "Quick Sell: $40.00".

**Boundaries checked:** a fee of 0 makes appraising free, which turns the full price into information the player always has (legal; the screen then simply shows both). A fee at or above that lowest quick price would make appraising a fish cost more than selling it; the data check refuses it (it compares against the repeat floor, so `leg_repeat_floor` 0.1 with a $5 Legendary fee fails the load rather than a player's wallet).

### Formula 4: Strain price

The strain_price formula is defined as:

`strain_price = round(gram_price[tier] × (concentrate ? conc_mult : 1) × area_mult[a] × mg ÷ 1000)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| gram_price[tier] | int (cents per gram) | 100–100,000 each, rising with tier; start 1,000 / 1,800 / 3,500 / 6,000 | data file | Flower per gram: Reggie, Home Grown, Top Shelf, Straight Fire |
| conc_mult | float | 1.0–6.0 (start 3.0) | data file | Concentrate's price per gram as a multiple of flower's |
| a | int | area index | the strain's pond (Strains & Unlock Chain) | Strains cost more in later areas, as fish pay more |
| mg | int | a multiple of `gram_step_mg` (500 at the start) | the order | The amount ordered |

**Output Range:** the smallest order (500 mg of Reggie flower, first area) is **$5.00**. Per gram, from **$10** (Reggie flower, first area) to **$495** (Straight Fire concentrate, eighth area: 60 × 3 × 2.75).

**Examples:** 2 g of Reggie flower, first area: **$20.00**. 1 g of Top Shelf concentrate, first area: **$105.00**.

**Why these levels** (`economy-designer` lens, costs): the price of a day of the next tier's flower is about 30 to 40% of a day's full-price income on the tier the player is on at the MVP's 2.5 g a day, and 55 to 67% at 4 g a day (about 40 hits at one every 26 s, which shop food makes possible from Alpha; Chill Meter & Smoking Formula 5), so buying up is always a real choice and never a wall:

| Player is on | Full-price income a day (about) | Next tier's day of flower at 2.5 g | Share | At 4 g | Share |
|---|---|---|---|---|---|
| Sober (Commons) | $70 | Reggie, $25 | 36% | $40 | 57% |
| Reggie | $115 | Home Grown, $45 | 39% | $72 | 63% |
| Home Grown | $210 | Top Shelf, $87.50 | 42% | $140 | 67% |
| Top Shelf | $440 | Straight Fire, $150 | 34% | $240 | 55% |

Income uses Formula 1's averages and the Fish Database's odds at Chill 1 (tier 1: 40% Uncommon; tier 2: 30% Rare; tier 3: 16% Epic, 10% Legendary, a repeat Legendary at about $38), with junk left out. Chill 1 is a floor: at Stoned the boosted rarities bite more often and income runs about 10 to 20% higher, which lowers every share. Better smoking items take more grams a hit (Gear Formula 2), so a geared player spends more on weed; that is the cost of the faster climb. Concentrate at ×3 roughly matches flower's chill per dollar (Chill Meter & Smoking: 2.5 to 3.75 times the chill per milligram), so neither form is the bargain.

**First day:** a new player has $0 (brief). The first order of Reggie must be paid before sleeping, and The Drop Box pays only after it, so the first 2 g ($20) come from Quick Sell: twenty Commons at $1.00 each, well inside a sober day's catch. No Drop Box payout is ever needed to place the first order.

### Formula 5: Item price

The item_price formula is defined as:

`item_price = price_override[item] if set, else round(rarity_price[r] × kind_mult[kind])`
`food_price = round(food_cents_per_point × (hunger + munchies) ÷ 2)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| rarity_price[r] | int (cents) | 100–1,000,000 each, rising with rarity; start 2,000 / 6,000 / 15,000 / 40,000 / 100,000 | data file | Base price of an item of rarity `r` (Gear & Item Database rarity) |
| kind_mult[kind] | float | 0.1–5.0 each; start rod 1.0, line 0.5, lure 0.3, smoking item 0.8, gas mask 1.0, cooler 1.2, stringer 1.0, kayak 2.0 | data file | How a kind's prices sit against each other |
| price_override[item] | int (cents) | 1–10,000,000 | data file, per item | An item's own price, for items the table cannot place (The Unc Stick; cross-GDD review D-03) |
| food_cents_per_point | int (cents) | 1–100 (start 10) | data file | Food's price per point of the average of its Hunger and Munchies amounts |
| hunger, munchies | int | 0–100 | Gear & Item Database data (Hunger, Munchies & Drunk's food ladder) | What the food restores |
| beer_price | int (cents) | 50–2,000 (start 200) | data file | A beer |

**Output Range:** gear from **$6.00** (a Common lure) to **$2,000** (a Legendary kayak) by the table; food up to **$10.00** (a food restoring 100 of both bars), $1.00 for every 10 points of the average below that; a beer **$2.00**. A ladder's steps must cost more as they rise; the data check refuses a step that costs no more than the one below it. The Unc Stick carries its own price, set as the last rod (Open Questions).

**Examples:** an Uncommon rod $60; a Rare line $75; Frozen Burrito (Hunger 45, Munchies 70) **$5.75** and Instant Ramen (45 / 45) **$4.50**; Cold Pizza (70 / 70) **$7.00** and Pizza Rolls (70 / 45) **$5.75**. Pricing by both amounts puts each of the two dominated foods (Hunger, Munchies & Drunk Open Question 3) below the food that beats it.

**Costs check:** gear is bought once (Gear & Item Database), so it is the sink between weed purchases, not a recurring one. The dominant purchase per ladder is its top step, and The Unc Stick is the dominant rod; both are left to late prices. At the starting values a Rare rod ($150) is a little over a day of Reggie income and a Legendary rod ($1,000) a little over two days of Top Shelf income. Item prices do not rise with area, so gear gets easier to afford as the player travels.

### Formula 6: Pond picture and area ticket

The travel_price formula is defined as:

`picture_price = picture_base × area_mult[a]`
`ticket_price = ticket_base × area_mult[a_next]`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| picture_base | int (cents) | 1,000–1,000,000 (start 25,000) | data file | The next pond's picture on the Map, first area |
| ticket_base | int (cents) | 1,000–10,000,000 (start 100,000) | data file | Joe's ticket, priced by the area it flies to |
| a, a_next | int | area index | Fish Database (the picture's pond's area); Pond & Area Travel (the area a ticket opens) | The area the picture's pond is in; the area the ticket opens |

**Output Range:** a picture is **$250** in the first area and $687.50 in the eighth; a ticket is **$1,250** to the second area and $2,750 to the eighth. A picture is a little over half a day of Top Shelf income in its area, and a ticket about three days, so after logging a pond's Legendary the next pond is a short save, and a new area is a goal.

**Example:** the Map picture of the second North East pond: **$250.00**.

**Faucets and sinks:** money comes in from fish and junk only (Drop Box and Quick Sell). It goes out to weed (recurring, the main sink), food and beer (recurring, from Alpha), gear (once per item), pond pictures (24 in the game: three in each area, the first pond of an area coming with its ticket), tickets (7) and Appraise fees (small). After the last ticket, only weed and food spend money (cross-GDD review D-17; Open Questions).

**Feedback loops:** two, both intended. Better gear lands more fish, which buys more gear; the Reel-in Needle's per-key limits cap how much gear helps. A higher tier earns more, which buys the next tier's weed; it is gated by the Fishing Log (Pillar 1), never by money alone. The YAK LOCK Legendary farm (D-11) is damped twice: Chill Meter & Smoking's re-arm (at most about 7 bonuses a day) and Formula 2's repeat price.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode (its lens ran for Formulas). Review manually before production.*

**Cash**

- **If a purchase costs more than the player has**: `spend` returns false and nothing changes; the screen says "Not enough cash". An order is never split or partly paid.
- **If a sale would take cash above `cash_max`**: the cash is held at `cash_max`, the sale still completes (the catch is gone and `fish_sold` is sent), and a debug build logs it. At the starting values that is $999,999.99, far past anything the game pays.
- **If a player has $0, no weed and no fish**: they fish sober, which always lets Commons bite (Fish Database), and Quick Sell them at $1.00 each; the fridge's morning top-up feeds them (Hunger, Munchies & Drunk rule 15). No state is stuck (Pillar 2).
- **If the player blacks out (10 beers)**: the fish they carry are lost unsold (Hunger, Munchies & Drunk), and their cash, The Drop Box and the weed at home are untouched (brief). Nothing here runs.

**Selling**

- **If two Legendaries of the same entry are sold together** (one Quick Sell batch, or one night's payout): they are priced one at a time (highest first in a night's payout, rule 8), and each fish's `fish_sold` reaches the Fishing Log before the next is priced, so the second is a repeat (rules 7 and 8).
- **If a fresh fish is put in The Drop Box during the midnight grace**: it is fresh at step 1 (only fish outside the box spoil) and pays its full price at step 2.
- **If a fish spoils and is then put in The Drop Box**: it pays its quick price at the next overnight (rule 8; Inventory & Storage's edge case).
- **If an appraised fish spoils**: the flag stays on the catch but the screen shows only its quick price, its only price now.
- **If a catch to be sold is a Lost Legend or carries a rarity outside 0 to 4**: the sale is refused, the catch stays where it is, and a debug build logs it. A Lost Legend never reaches the stringer (Inventory & Storage rule 3), so only bad data gets here.
- **If a catch's pond entry or junk id is missing from the data** (a save from an older build): a fish is priced from its saved rarity, weight fraction and trophy flag, at the first area's prices if its pond cannot be found; junk with a missing id pays $0.00 and is removed. A debug build logs both (Inventory & Storage's edge case).
- **If a catch's area index is past the end of `area_mult`** (a stale save from a build with more areas; the data check refuses a shipped table shorter than the area list): the last entry is used.

**Co-op**

- **If a guest drops fish in The Drop Box and leaves before the overnight**: the payout is still credited to the guest's player record in the host's save, and waits in the box until they join again and collect it (rule 8; Deliveries & Drop Box keeps it).
- **If a dropper's player record no longer exists at the overnight** (removed by Save/Load's `guest_record_cap`, its rule 18): that catch is paid to the host, and `fish_sold` goes to the host. Provisional until Deliveries & Drop Box and Multiplayer are designed.
- **If two players buy in the same frame**: each `spend` touches only its own wallet, so the order of the two does not matter (rule 15).

**Prices and data**

- **If the data's prices change between saves** (a patch): nothing is out of date, because only cash is saved and every price is worked out at the moment of sale or purchase.
- **If loaded data has a `base_price` or `gram_price` that does not rise with rarity or tier, an `area_mult` that falls, a ladder step that costs no more than the one below, an `area_mult` with fewer entries than the Fish Database's area list, an Appraise fee at or above the lowest first-area quick price of its rarity, or a knob outside its range**: the load fails and names the knob (AC-18).

**Degenerate strategies checked**

- **Buying to sell back**: impossible; nothing bought is ever bought back (rule 4).
- **Farming a pond's Legendary for money**: damped by Formula 2 (from the third sale a Legendary pays about an Epic) and by Chill Meter & Smoking's YAK LOCK re-arm (cross-GDD review D-11).
- **Appraising to learn prices cheaply**: an appraisal costs less than the fish's quick price, and the formula itself is learnable; appraising is a convenience, never the only way to judge a catch.
- **Quick Selling everything**: legal, and always slower. A fresh fish pays more in the box: at least twice as much at the starting values, because its full price is at least the base and its quick price is half the base.
- **Never buying weed**: legal. A sober player earns about $70 a day and keeps it; there is nothing to spend it on until the log unlocks a strain (Pillar 1).

## Dependencies

### What this system needs

| System | Type | What it uses | Without it |
|---|---|---|---|
| Fish Database & Spawn Tables (Approved) | Hard | A catch's rarity, weight fraction, trophy flag, pond and the pond's area (the area index is its position in the area list); junk value bands | Nothing can be priced |
| Inventory & Storage (Approved) | Hard | Each catch's facts and its spoiled and appraised flags; `remove_catch` for Quick Sell | Nothing can be sold |
| Day, Night & Sleep (Approved) | Hard | The overnight's step 2, through Deliveries & Drop Box (ADR-0003, C3-08) | The Drop Box never pays |
| Fishing Log & Unc (Approved) | Hard | A player's `sold` count for an entry, read at the moment of a Legendary sale | Every Legendary sells at full price (no damper) |
| Strains & Unlock Chain (Approved) | Hard | `catalogue`, `can_buy`, each strain's tier and pond | No strain can be bought |
| Gear & Item Database (Approved) | Hard | Each item's kind, rarity and ladder step; each food's Hunger and Munchies amounts | No item can be priced |
| Deliveries & Drop Box (Designed 2026-11-23) | Hard | The box's contents with each catch's dropper and drop number; holding orders and payout cash | Only Quick Sell works; no order can be placed |
| Pond & Area Travel *(Alpha, not designed)* | Soft, provisional | Whether a picture or ticket may be bought; which area a ticket opens | No picture or ticket is sold |
| Multiplayer *(Alpha, not designed)* | Soft, provisional | Host authority | Solo only |

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Deliveries & Drop Box (Designed 2026-11-23) | Hard | Per-player payouts (a price line per catch and the total); order prices; `spend` and `add_cash` |
| Shop (Jane) *(Alpha, not designed)* | Hard | Item, food and beer prices; `spend` |
| Pond & Area Travel *(Alpha, not designed)* | Hard | Picture and ticket prices; `spend` |
| Save/Load (Approved) | Hard (its Interactions, provisional there) | Each player's cash, in their player section |
| Fishing Log & Unc (Approved) | Event source, not a dependency (its Dependencies) | `fish_sold(player, entry)` |
| HUD & Catch Banner (Designed 2026-11-23); Flip Phone & FishMail, Home & Dock Menus *(not designed)* | Soft | `cash_changed`; prices to show |
| Chill Meter & Smoking, Hunger, Munchies & Drunk (Approved) | Soft (their Dependencies) | Nothing at run time: the repeat Legendary damper (Chill) and food prices (Hunger) answer their open questions |

### Not dependencies

Casting & Tangle, Bite Timing, Reel-in Needle, Shade Sweet Spots, Player Controller, Interaction (E), Retro Rendering, Settings & Input: no money crosses. Chill Meter & Smoking: money never touches the Chill state, and the Chill state never touches a price (rule 14).

### Circular contracts

- **Economy ↔ Deliveries & Drop Box**: Deliveries holds the box and the orders and calls this system to price and charge; this system reads the box's contents at the overnight's step 2 and hands back payouts (a price line per catch and the total). Neither reads the other's internals. Add to the systems index's Circular Dependencies when Deliveries is designed.
- **Economy → Fishing Log & Unc → (event) Economy**: this system reads the Log's `sold` count, and the Log hears this system's `fish_sold`. The Log never calls this system, so the loop stays an event, as the Log's Dependencies already say.

### Edits owed to Approved GDDs (bidirectional check)

**All ten made 2026-11-23** (owner request), after those GDDs' approvals; they have not been re-reviewed. The list below is kept as the record.

1. **Inventory & Storage.** Rule 2: a catch also saves an **appraised** flag (false when landed). Its Economy rows lose "not designed". Open Question 1 (sale value as the keep rank) can now use Formula 1's full price; it stays the owner's call.
2. **Fishing Log & Unc.** Its Economy row loses "provisional": `fish_sold(player, entry)` is confirmed, credited to the player who dropped the catch (rule 8). Open Question 6 is closed. The Log must offer a read of a player's `sold` count for an entry (Formula 2).
3. **Day, Night & Sleep.** Rule 8 step 2 and its Economy rows: the payout's cash waits in The Drop Box until each player collects it (Deliveries & Drop Box), and each catch is credited to its dropper.
4. **Save/Load.** Its Economy row: one wallet per player, whole cents, in the player section (no longer provisional). Open Question 1 is answered for cash (per player); The Drop Box and orders stay with Deliveries & Drop Box.
5. **Strains & Unlock Chain.** Its Economy rows lose "not designed". Open Question 4 (who owns the MVP order screen): Deliveries & Drop Box, per Inventory & Storage's Interactions row; this system owns the prices. Open Question 3 (hide concentrate) stays with the UX spec.
6. **Gear & Item Database.** Open Question 11 (item prices) is answered by Formula 5, except The Unc Stick's own price (Open Questions here). The Pricing cross-reference row is now written.
7. **Fish Database & Spawn Tables.** Open Question 10 (re-catching the Legendary for money) is closed by the repeat price (Formula 2). The "fish prices, Appraise, trophy bonus, junk payout" cross-reference row is now written.
8. **Chill Meter & Smoking.** Open Question 5: the repeat-price damper exists (Formula 2). Open Question 6: concentrate is priced at ×3 flower per gram (Formula 4). The Economy rows lose "not designed".
9. **Hunger, Munchies & Drunk.** Open Question 3: food is priced by the average of its two amounts (Formula 5), which puts each dominated food below the one that beats it.
10. **Systems index.** Row 20 gains Inventory & Storage, Fishing Log & Unc and Deliveries & Drop Box (provisional). Cross-GDD review D-11 is answered (with Chill Meter's re-arm) and D-13 is answered (per-player wallets, dropper paid); D-17 stays open (Open Questions).

Deliveries & Drop Box, Shop (Jane), Pond & Area Travel, HUD & Catch Banner, Flip Phone & FishMail, Home & Dock Menus and Multiplayer must list this system, with the interfaces above, when they are written.

## Visual/Audio Requirements

Optional for an Economy system; kept short. *`art-director` and `audio-director` not consulted — Lean mode.* The brief for them:

| Event | Visual | Audio |
|---|---|---|
| A Quick Sell | The cash total counts up; the sold catches leave the list | A short register "cha-ching" |
| An appraisal | The full price appears beside the quick price on the catch's row | A pencil scribble or a low whistle for a big number |
| Overnight payout collected | The box shows "Jimmy paid $X" with a per-fish list; the cash counts up | A bigger "cha-ching" than a Quick Sell |
| A purchase | The cash counts down | A softer register sound |
| Not enough cash | "Not enough cash" in Label Cream, never Warning red (Pillar 2: being broke is not an error) | A soft "nope" |

Money is shown with a dollar sign and cents ($12.50), in the art bible's UI type. No price is ever shown in red.

## Game Feel

**Targets**, judged in play, not tests:

- **Selling is quick.** A Quick Sell of a full stringer takes one confirm, not one per fish.
- **The box is worth the trip.** A day's catch boxed should pay visibly more than the same catch Quick Sold: about 2.4 times at the starting values (Formula 2's 42%).
- **Money is rarely the wall.** The Fishing Log is the gate (Pillar 1). A player who sells their catch should afford the next tier's weed within the day they unlock it (Formula 4: 30 to 40% of a day's income at the MVP, up to two-thirds with shop food), and the next pond's picture within a day of logging its Legendary.
- **A trophy is a jackpot.** A trophy should feel like a windfall: about two and a half times its rarity's average catch (2.95 times its base price, against 1.19 for an average fish).
- **The first day works.** A new player can buy their first Reggie from that day's Quick Sold Commons (Formula 4, First day).

**Playtest questions** (these go to the owner at the Godot prototype):

1. Is about 30 catches a day right, and does it make the income table in Formula 4 hold?
2. Does anyone use Appraise? If not, is it worth its screen space?
3. Does the 50% Quick Sell feel like a fair price for not making the trip, or like a punishment?
4. Does money ever pile up with nothing to buy (cross-GDD review D-17)?

## UI Requirements

This system publishes cash and prices and draws nothing itself. The screens are owned elsewhere: at the MVP, the stand-in screen at the dock (Deliveries & Drop Box, brief); from the Vertical Slice, Jimmy, The Guy, Jane and Joe on the Flip Phone.

| Element | Shown when | Content |
|---|---|---|
| Cash | The sell, order and shop screens; the phone's home screen | The player's cash, `$1,234.56` |
| Sell list | The sell screen | Each stringer catch: name, rarity, weight, quick price, and the full price if appraised; spoiled marked |
| Appraise | The sell screen, on a fresh fish not yet appraised | The fee, `Appraise $0.25` |
| Order | The Guy's screen | Strain, form, amount in `gram_step_mg` steps, price, total |
| Payout | When collecting from The Drop Box | Each fish sold, its price, the total |
| Refusal | When a purchase or appraisal cannot be paid | "Not enough cash" |

- **Nothing is carried by colour alone**: a spoiled fish is marked with a word or icon as well as a tint.
- **Prices follow the UI scale option** (Settings & Input Formula 5).

> **📌 UX Flag — Economy**: This system has UI requirements. In Pre-Production, run `/ux-design` for the sell, order and payout screens before writing epics.

## Cross-References

| Source | Section | What this doc takes from it | Where used |
|---|---|---|---|
| Game brief (`design/game-brief.md`) | The phone (The Guy, Jimmy, Joe, Jane); The Drop Box; the day loop; starting kit | Quick Sell is lower and instant; the Drop Box pays overnight; spoiled fish get the Quick Sell price; Appraise for a fee; $0 at the start; cash, the box and home weed survive a blackout. **Two brief lines are superseded by owner decisions of 2026-11-23** (the brief is not edited here): Quick Sell is 50% of the base price (brief: about 60%, to tune), and Appraise only reveals the full price, which the box pays whether or not a fish was appraised (brief: unappraised fish sell at a flat rarity price) | Rules 1, 5–10; Edge Cases |
| Game concept (`design/gdd/game-concept.md`) | Pillars 1 and 2; the design test | Money buys travel and gear, never access; being broke is soft | Overview; rules 3, 14 |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`) | Data model; Formula 4 (weight, trophy); Interactions; OQ10 | Rarity, weight fraction, trophy flag, junk value bands; about 1 trophy in 32; Lost Legends are never trophies | Formulas 1–2 |
| Inventory & Storage (`design/gdd/inventory-storage.md`) | Rules 2, 3, 4, 11; Interactions; Formula 3 | Saved catch facts, junk never spoils, spoilage at step 1, `remove_catch`, `gram_step_mg` | Rules 4–10; Formula 4 |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | Rule 4; OQ6 | `fish_sold(player, entry)` and the `sold` count | Rules 6–8; Formula 2 |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rule 8 (the overnight handover); `day_length_s` | Payout at step 2, after spoilage, before deliveries; an 18-minute day | Rule 8; Formulas (pace) |
| Strains & Unlock Chain (`design/gdd/strains-unlock-chain.md`) | Rules 2, 8; Interactions | `can_buy`, `catalogue`, two forms per strain, tiers 1–4 | Rules 3, 11; Formula 4 |
| Gear & Item Database (`design/gdd/gear-item-database.md`) | Item data model; costs check; OQ11 | Kind, rarity, ladder steps; The Unc Stick is better at everything | Rule 12; Formula 5 |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`) | Formulas 2 and 5; OQ5, OQ6 | 100 mg a hit with the One Hitter, a hit about every 26 s to hold Stoned; at most about 7 YAK LOCK bonuses a day; concentrate's chill per mg | Formulas 2, 4 |
| Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`) | Food ladder; rule 15; OQ3, OQ11 | Food amounts, the morning top-up, about 56% of a day Stoned at the MVP | Formulas 4, 5; Edge Cases |
| Save/Load (`design/gdd/save-load.md`) | Rules 9, 18; Interactions; OQ1 | Per-player sections; `guest_record_cap` | Rule 1; Edge Cases |
| Cross-GDD review (`design/gdd/gdd-cross-review-2026-11-17.md`) | D-02, D-03, D-11, D-13, D-17 | Beaten-outright items as a price ladder, The Unc Stick priced late, the Legendary farm, co-op cash, no late sink | Rules 6, 8, 12; Formulas 2, 5, 6; Open Questions |

## Acceptance Criteria

The `qa-lead` lens was applied: every core rule and formula has a criterion, formula criteria test a boundary as well as a typical value, and cross-system criteria use fakes until the neighbour exists. Logic and Config criteria are automated (`tests/unit/economy/`) with test data holding the starting values; Integration criteria are automated with fakes or the real neighbour; the UI criterion needs a retained screenshot (`production/qa/evidence/`). All amounts are in cents and compared exactly.

- **AC-1** (Logic, rule 1) — **GIVEN** a new player record, **THEN** cash is 0. **GIVEN** a fixed sequence of `add_cash` and `spend` calls that tries to go below 0 (a `spend` of more than the cash) and above `cash_max` (an `add_cash` past it), **THEN** after every call cash is between 0 and `cash_max`.
- **AC-2** (Logic, rule 2) — **GIVEN** cash 1,000, **WHEN** `spend(p, 1500)`, **THEN** it returns false, cash is 1,000 and no `cash_changed` is emitted; **WHEN** `spend(p, 1000)`, **THEN** true, cash 0 and exactly one `cash_changed(p, 0, −1000, reason)`. **GIVEN** cash `cash_max` − 100, **WHEN** `add_cash(p, 500)`, **THEN** cash is `cash_max`.
- **AC-3** (Integration, rule 3, Strains & Unlock Chain) — **GIVEN** a fake Strains whose `can_buy` is false and cash 100,000, **WHEN** a Reggie order is placed, **THEN** it is refused and cash is unchanged; **GIVEN** `can_buy` true, **THEN** the order is placed and charged.
- **AC-4** (Logic, rule 4 and Edge Cases) — **GIVEN** a stringer catch with rarity 5 or 7 from test data, **WHEN** it is Quick Sold, **THEN** the sale is refused, the catch stays and no cash or `fish_sold` changes.
- **AC-5** (Logic, Formula 1) — In the first area: **GIVEN** a Common with wf 0, **THEN** full price 200; wf 0.33, 233; a trophy Rare with wf 0.97, 3,564; a Legendary with wf 0.99999 and a trophy in area index 7, 66,000. **GIVEN** junk with a band of 5 to 25, **THEN** 15. **GIVEN** an area index of 9 (past the table), **THEN** the last `area_mult` (2.75) is used. **GIVEN** an Uncommon with wf 0.002, **THEN** full price 501 (500.5 rounds up; Formulas, Arithmetic).
- **AC-6** (Logic, Formula 2) — **GIVEN** a Common of any wf, **THEN** quick price 100; a first-sale trophy Legendary, 4,000. **GIVEN** a Legendary with wf 0 and `sold` counts k = 0, 1, 2 and 5, **THEN** full prices are 8,000, 4,800, 3,200 and 3,200, and quick prices 4,000, 2,400, 1,600 and 1,600. **GIVEN** an Epic with k = 5, **THEN** full price 3,000 (no damper). **GIVEN** a Legendary with k = 1 in the first area, **THEN** the quick price is exactly 2,400, not 2,399 (Formulas, Arithmetic).
- **AC-7** (Integration, rule 7, Inventory & Storage and Fishing Log & Unc) — **GIVEN** cash 0, a stringer holding a Common (wf 0), two Legendaries of entry L (the player's `sold` for L is 1) and junk with a 5–25 band, **WHEN** all four are Quick Sold in that order, **THEN** cash is 100 + 2,400 + 1,600 + 15 = 4,115, `remove_catch` was called four times, `fish_sold` was sent three times (not for the junk) and the Log's `sold` for L is 3.
- **AC-8** (Integration, rule 8, Day, Night & Sleep) — **GIVEN** a fake Deliveries box holding, in drop order, a fresh Common (wf 0) and a spoiled Rare dropped by player A and a fresh trophy Rare (wf 0.97) dropped by player B, **WHEN** the overnight's step 2 runs, **THEN** the payouts handed back are A 800 (lines 200 and 600, in drop order) and B 3,564 (one line), `fish_sold(A, …)` is sent twice and `fish_sold(B, …)` once, all before step 3 starts, and neither wallet has changed; **WHEN** A then collects, **THEN** A's cash rises by 800.
- **AC-9** (Logic, rules 9 and 10) — **GIVEN** a fresh trophy Legendary not appraised and cash 1,000, **THEN** the sell screen data offers its quick price (4,000) and no full price; **WHEN** it is appraised, **THEN** cash is 500, the catch's appraised flag is true and the full price is offered too. **GIVEN** cash 400, **THEN** the appraisal is refused and nothing changes. **GIVEN** junk or a spoiled fish, **THEN** Appraise is not offered.
- **AC-10** (Logic, rule 10) — **GIVEN** an appraised Legendary of entry L showing full price 8,000 at k = 0, **WHEN** another fish of entry L is sold by the same player, **THEN** the appraised fish's full price shows 4,800.
- **AC-11** (Logic, Formula 3) — **GIVEN** the starting data, **THEN** the fees are 25, 50, 100, 200 and 500 for Common to Legendary, the same in area index 0 and 7.
- **AC-12** (Logic, rule 11, Formula 4) — **GIVEN** the first area, **THEN** 2,000 mg of Reggie flower costs 2,000 and 1,000 mg of Top Shelf concentrate costs 10,500; in area index 7, 1,000 mg of Straight Fire concentrate costs 49,500. **GIVEN** an order of 700 mg (not a multiple of `gram_step_mg` 500), **THEN** it is refused. **GIVEN** cash 1,999 and a 2,000 order, **THEN** no order is placed and cash is unchanged.
- **AC-13** (Logic, rule 12, Formula 5) — **GIVEN** the starting data, **THEN** an Uncommon rod costs 6,000, a Rare line 7,500, an item with `price_override` 500,000 costs 500,000, Frozen Burrito 575, Instant Ramen 450 and a beer 200.
- **AC-14** (Logic, rule 13, Formula 6) — **GIVEN** a fake Travel that allows the purchase, **THEN** the picture of a first-area pond costs 25,000, a ticket to area index 1 costs 125,000 and a picture in area index 7 costs 68,750; **GIVEN** Travel refuses, **THEN** nothing is charged.
- **AC-15** (Logic, rule 14) — **GIVEN** the same catch, **WHEN** it is priced at 06:00 and at 23:30, on day 1 and day 40, Sober and under YAK LOCKED, **THEN** every full and quick price is identical.
- **AC-16** (Integration, rule 15) — **GIVEN** players A and B with 1,000 each, **WHEN** both spend 800 in the same frame, **THEN** each has 200; **WHEN** A spends 300, **THEN** A's `spend` returns false and B's cash is unchanged.
- **AC-17** (Integration, Save/Load) — **GIVEN** a host with 12,345 and a guest with 67 in the host's save, **WHEN** it is saved and loaded, **THEN** both wallets are exactly 12,345 and 67.
- **AC-18** (Config, Edge Cases) — **WHEN** data loads, **THEN** it fails, naming the knob, in each of these cases, each its own test on a fixture with that one fault: (a) a knob outside its range (e.g. `quick_sell_pct` 0.95); (b) a `base_price` or `rarity_price` that does not rise with rarity; (c) a `gram_price` that does not rise with tier; (d) an `area_mult` that falls from one area to the next, or is below 1.0; (e) a ladder step that costs no more than the one below it; (f) an Appraise fee at or above the lowest first-area quick price of its rarity (a Legendary's with `leg_repeat_floor` applied); (g) an `area_mult` with fewer entries than the Fish Database's area list. **GIVEN** the shipped data, **THEN** it loads.
- **AC-19** (Logic, Edge Cases) — **GIVEN** a catch whose pond entry id is missing from the data, with saved rarity Rare, wf 0.5 and no trophy, **THEN** its full price is 1,500 (first area). **GIVEN** junk whose id is missing, **THEN** it sells for 0 and is removed. **GIVEN** a Drop Box catch whose dropper's record no longer exists, **THEN** its payout goes to the host and `fish_sold` names the host.
- **AC-20** (Integration, Pillar 2, first day) — **GIVEN** a new player with 0 cash and Reggie unlocked, **WHEN** 20 Commons are Quick Sold and 2,000 mg of Reggie flower is ordered, **THEN** the order is placed and cash is 0.
- **AC-21** (UI) — **GIVEN** the MVP stand-in sell screen, **THEN** retained screenshots show a stringer with a quick price on every catch, an appraised fish with both prices, a spoiled fish with only its quick price, and the "Not enough cash" refusal. *Waits on the stand-in screen (Deliveries & Drop Box) and its UX spec.*
- **AC-22** (Integration, rule 8) — **GIVEN** a fake Deliveries box holding, in drop order, a plain Legendary of entry L (wf 0, no trophy) and then a trophy Legendary of entry L (wf 0.99), both dropped by player A, whose `sold` for L is 0, in the first area, **WHEN** the overnight's step 2 runs, **THEN** the trophy is priced first at 23,920 (8,000 × 1.495 × 2) and the plain one second at 4,800 (8,000 × 0.6), A's payout lists those two lines in that order with total 28,720, and `fish_sold(A, L)` is sent twice.
- **AC-23** (Logic, Edge Cases) — **GIVEN** a player at `cash_max` and a Common on the stringer, **WHEN** it is Quick Sold, **THEN** cash stays `cash_max`, `remove_catch` was called once and `fish_sold` was sent once.
- **AC-24** (Logic, Edge Cases, rule 10) — **GIVEN** a fresh appraised fish, **WHEN** it is marked spoiled, **THEN** the sell screen data offers only its quick price, Appraise is not offered, and its appraised flag is still true.

**Gaps found by the `qa-lead` lens:** the pace the prices are set against (about 30 catches and 2.5 g a day) and whether money ever feels tight or loose are playtest questions, not criteria (Game Feel); co-op crediting of a guest who has left is tested only with fakes until Multiplayer exists; there is no project performance budget, and nothing here runs per frame.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **A late-game money sink** (cross-GDD review D-17). After the last ticket only weed and food spend money. Cosmetics (Full Vision) is the obvious sink; is anything needed before it? | Owner; Cosmetics GDD | Alpha, when the last area is playable |
| 2 | **The Unc Stick's price** (cross-GDD review D-03; Gear Open Question 11). It is better at everything, so its `price_override` must make it the last rod; or it could come from a Fishing Log milestone instead (D-03 option b). | Owner; Shop (Jane) | Alpha, with the rod ladder |
| 3 | **Smoking items beaten outright** (D-02): price them as a ladder (Formula 5 makes rarity the price), or give each a niche or cut them. | Owner; Gear & Item Database | Alpha, with Jane's stock |
| 4 | **Giving cash in co-op.** Rule 15 has no transfer between players. Should friends be able to hand each other cash? | Owner; Multiplayer GDD | When Multiplayer is designed |
| 5 | **The pace behind the prices.** Every price is set against about 30 catches and 2.5 g a day (Formulas). The first Godot playtest measures both (Game Feel, playtest question 1). | Owner | First Godot playtest |
| 6 | **Sale value as the stringer's keep rank** (Inventory & Storage Open Question 1). Formula 1 now gives a full price for every catch; should keep-the-best use it? | Owner; Inventory & Storage | Before Inventory is implemented |
