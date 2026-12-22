# Shop (Jane)

> **Status**: Approved 2026-12-19. (2026-12-20: UI Requirements' amount picker no longer names the phone keypad, after the Flip Phone keypad decision; wording only, owner-approved, not re-reviewed.) Re-review (lean, independent session): APPROVED, all 16 first-review findings resolved; its 5 recommended and 3 nice-to-have fixes applied with the owner's approval, the two co-op calls logged as Open Questions 8 and 9, then decided 2026-12-20 at the owner's request to complete every recommendation (rule 14: new-stock texts reach players in the session; Edge Cases: food gifts allowed on purpose); third lean review 2026-12-20: APPROVED. First review 2026-12-18: NEEDS REVISION (3 blocking, 10 recommended), revised the same day with the owner's decisions (arrived gear is "In the box"; a ladder swap charges the difference; prices kept on net income, pace to playtest). Designed 2026-12-18 (lean, guided; every section approved by the owner)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode (not an approval)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-12-20 (Open Questions 8 and 9 decided; Approved)
> **Last Verified**: 2026-12-18
> **Implements Pillar**: Pillar 1 (The High Is the Progression: gear is a tool, never a key); Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm)

## Summary

Shop (Jane) is Yo Puff Delivery on the Flip Phone and the Computer's FishMail: it sells fishing gear, smoking gear, food and beer in three tabs, at Economy's prices, and delivers every order to The Drop Box the next morning. Stock follows the Fishing Log (Commons and beer from day one, each higher rarity of every item the first time the player logs a fish of that rarity, and The Unc Stick once an area is finished). It is the Alpha's store-and-upgrade loop and the way up every Cooler, stringer and kayak ladder; gear is bought once, makes fishing easier and never opens a fish (Pillar 1), and being broke only means waiting a day (Pillar 2).

> **Quick reference** — Layer: `Feature` · Priority: `Alpha` · Key deps: `Economy; Gear & Item Database; Inventory & Storage; Deliveries & Drop Box; Fishing Log & Unc` (provisional: Pond & Area Travel; Flip Phone & FishMail; Multiplayer)

## Overview

Shop (Jane) is Yo Puff Delivery: the one place to buy anything that is not a strain. It sells fishing gear (rods, lines, lures, The Unc Stick, and the Cooler, stringer and kayak upgrades), smoking gear (pipes, bongs, rigs, the Gas Mask), food for the Munchies, and beer for the Drunk meter. The player reaches Jane as a contact on the Flip Phone, or on the shack Computer's FishMail, and browses three tabs: **Fishing Items**, **Smoking Items** and **Food Items**. Each tab lists what is in stock, and each card shows the item's rarity colour, what it does and its price.

**When things stock.** Commons and beer are always on the shelf. Every higher-rarity item, gear and food alike, comes into stock the first time the player logs a fish of that rarity: the first Uncommon fish brings the Uncommon rods, pipes and snacks, and so on up to Legendary. Getting higher is what fills Jane's shelves.

**Buying.** Jane never sets a price: Economy's Formula 5 does, and the cost is charged when the order is placed. Jane never delivers on the spot either. Each purchase becomes an order line that arrives in The Drop Box overnight, as The Guy's weed does, and can be cancelled for a full refund until then. Gear is bought once and kept for good, so Jane refuses anything the player already owns, has on order or has waiting in the box. Food and beer go to the fridge, which has no limit.

**What the player feels.** Upgrading is getting better at fishing, a kinder needle and a longer cast, never buying a fish (Pillar 1). Being broke only means waiting a day (Pillar 2).

**Why it exists.** Without Jane, the Cooler, stringer and kayak ladders have no way up, and the Munchies have no food beyond the free morning ration, which caps smoking at about 56% of a day (Hunger, Munchies & Drunk rule 15). Beer and its blackout never happen, and the Alpha is missing the brief's store-and-upgrade loop.

The vertical slice had no shop, which is why a New Sesh starts with a One Hitter. It stays in the starting kit (owner decision 2026-12-18), and Jane lists it as Owned.

## Detailed Design

### Core Rules

> **Owner change 2026-12-22 (not re-reviewed):** weed costs 1.5 times what this document's net-income paces assume, and a day uses about 2.0 to 2.8 g, not 2.5 to 4 g (Economy, change of the same date). Item prices are unchanged.


*`economy-designer`, `systems-designer` and `game-designer` not consulted for this section — Lean mode. Review manually before production.*

Owner decisions of 2026-12-18 are marked: stock follows the rarities the player has logged; every order arrives the next morning; The Unc Stick needs a completed area; regional snacks sell everywhere once their area is owned; the One Hitter stays in the starting kit (Overview); gear waiting in the box counts as the player's; a ladder swap charges the difference (owner decisions after the first design review).

**Reaching Jane**

1. **Jane is a Flip Phone contact** (Speed Dial 4, "Jane (Yo Puff Delivery)"), and the same contact appears on the shack Computer's FishMail. Both open the same shop screen and call the same operations. The screen works anywhere the phone does, on the water or on foot, and the world keeps running while it is open (brief; Settings & Input's Phone context). *Provisional until Flip Phone & FishMail is designed:* the phone owns the frame, input and navigation; this system owns what is listed, each card's state, and buy and cancel. Before the Alpha, Jane is not on the phone.

**Stock**

2. **What Jane sells.** Every Gear & Item Database item of kind rod, line, lure, cooler, stringer or kayak, on the **Fishing Items** tab; of kind smoking item or mask, on **Smoking Items**; of kind food or beer, on **Food Items**. Jane never sells strains (The Guy's), cosmetics (earned, never bought: brief) or junk.
3. **Stock follows the log** (owner decision 2026-12-18). An item is in stock for a player when its rarity is open for that player. This covers every item with a rarity, food and smoking items included. **Common** is always open. **Uncommon, Rare, Epic and Legendary** each open the first time that player's Fishing Log has a logged entry of that rarity in any pond. **Beer** has no rarity and is always in stock. Once open, a rarity never closes, because a logged entry stays logged (Fishing Log rule 5).
4. **Two items need more** (owner decisions 2026-12-18). **The Unc Stick** stocks only when Legendary is open *and* the player has completed any area: all of the area's non-Lost-Legend entries logged (36 in the shipped data; Fishing Log's `area:<id>` milestone, rule 7: counts come from the data). A **regional legendary snack** stocks only when Legendary is open *and* its region's area is owned in the save (Pond & Area Travel rule 3, owned areas, provisional); from then on Jane sells it in every area. The Lobster Roll's area, the North East, is owned from New Sesh.
5. **The shelf is fixed.** Nothing rotates, sells out, restocks or changes with the time of day. Stock is worked out per player whenever the screen asks.
6. **Locked items are listed, not hidden.** A locked item shows greyed, with its condition: "Stocks when you log your first Rare fish"; for The Unc Stick, "Stocks when you finish an area"; for a regional snack, "Stocks when [area] opens" (an area is owned when any player in the save buys its ticket, Pond & Area Travel rule 3) (or the rarity line, if Legendary is not open yet). The same pattern as The Guy's locked strains (Deliveries & Drop Box, Edge Cases).

**Buying**

7. **A purchase** is one host step, in this order: check the item is in stock (rules 3–4); check rule 8 or rule 9; get the price from Economy (Formula 5); check the cash (the player's cash, plus the `paid` of a lower ladder step the swap below will cancel, must be at least the price); if there is such a lower line, Deliveries & Drop Box cancels it (its rule 11, which refunds its `paid`); Economy's `spend`; hand Deliveries & Drop Box an order line `{kind, id, amount, paid}`. If any check fails, nothing changes and the screen says why ("Not enough cash", "Already yours", "On order", "In the box", "You've got better"). Because the cash is checked before the cancel, the cancel and the `spend` cannot fail once begun, and Deliveries & Drop Box never refuses a valid line (it has no line limit for gear, and rule 9's cap is checked here first), so the hand-off cannot fail either. Money is never taken without a line, and a line is never added without the money.
8. **Gear is one of each.** Jane refuses an item the player owns (Inventory & Storage, gear owned), has on order, or has **in the box**: arrived at an overnight but not yet collected (Deliveries & Drop Box rules 6 and 9; owner decision after the first design review). This closes Deliveries & Drop Box's edge case in which the money would be lost at Collect. **Ladders** (Cooler, stringer, kayak) may skip steps: a player can buy the Marine Cooler straight from the Lunchbox. A step at or below the best step owned, in the box or on order is refused, because it would never be used (Gear: only the best owned step counts). **The ladder swap** (owner decision after the first design review): buying a higher step while a lower step of the same ladder is on order cancels that lower line through Deliveries & Drop Box, and its refund counts toward the price, so the player pays only the difference (rule 7). A lower step already in the box is not cancelled or refunded (nothing is bought back, Economy rule 4); the confirm says so. Buying never equips anything: Tackle Box items are equipped at the dock (Smoke & Tackle) after they are collected.
9. **Food and beer come in amounts.** An order picks a whole number from 1 upward. Ordering the same item again adds to that player's line for it, the same way strain lines grow (Deliveries & Drop Box rule 10). A line holds at most `max_line_qty`; an order that would pass it is refused. The fridge has no limit, so nothing else caps food or beer.
10. **Cancel** any whole line from the shop's "On order" list before the overnight starts, for a full refund (Deliveries & Drop Box rule 11). A line cannot be partly cancelled: cancel it and order again.
11. **Delivery is always the next overnight** (owner decision 2026-12-18; closes Deliveries & Drop Box Open Question 3). Every line, kayaks included, arrives at the overnight's step 3 and is collected with Collect all: gear through `add_gear`, food and beer to the fridge through `add_home`.
12. **No deals.** No buy-back, no discount, no sale, no delivery fee, no tip (Economy rules 4 and 14). The price on a card is the price charged.

**Co-op**

13. **Everything is per player.** Each player's stock reads their own log, purchases come from their own wallet, and orders arrive for the buyer only (Deliveries & Drop Box rule 13). The host runs every purchase and cancel, one request at a time. Jane never buys for a friend; handing a friend snacks or weed is Multiplayer's give (its rule 19, provisional: snacks and weed only, never cash or gear).

**Telling the player**

14. **New stock is announced.** When a player's stock grows, this system emits `stock_opened(player, items)`, once per cause, on the event that caused it: `entry_logged` for the first logged entry of a rarity (Fishing Log), `area_completed` for The Unc Stick (Fishing Log), and `area_bought(area, player)` for a regional snack (Pond & Area Travel rule 6, provisional). An open shop screen refreshes on the same events. A load emits nothing. **In co-op** (decided 2026-12-20, closes Open Question 8): owned areas are world state, so one `area_bought` can grow the stock of several players; every player **in the session** whose stock grew gets their own `stock_opened`, whoever bought the ticket. A player not in the session gets nothing then or later (the shop keeps no state to queue it, and a load emits nothing); their card is simply In stock when they next look. *Provisional:* Flip Phone & FishMail turns it into a text from Jane ("new stuff just dropped 💨 -Jane").

### States and Transitions

Per player and item. The shop keeps no state of its own: every state below is worked out from the Fishing Log, Pond & Area Travel, Inventory & Storage and the pending lines in Deliveries & Drop Box.

| State | Card shows | Buy offered |
|---|---|---|
| Locked | Greyed, with its stock condition | No |
| In stock | Price | Yes |
| On order (gear) | "On order — arrives tomorrow" | No (cancel offered) |
| In the box (gear) | "In the box — collect it" | No |
| Owned (gear) | "Owned" | No |
| Outgrown (ladder step) | "You've got better" | No |
| On order (food or beer) | Price and "N on order" | Yes, up to `max_line_qty` |

| From | To | Trigger |
|---|---|---|
| Locked | In stock | The rarity opens, or the extra condition is met (rules 3–4) |
| In stock | On order | Purchase (rule 7) |
| On order | In stock | Cancel (rule 10) |
| On order (gear) | In the box | The overnight's step 3 (Deliveries & Drop Box rule 6) |
| In the box | Owned | Collect all (Deliveries & Drop Box rule 8) |
| In stock or On order (ladder) | Outgrown | A higher step is owned, in the box or on order (a lower line on order is cancelled by the swap, rule 8) |

**When states overlap**, a card shows the first that applies, in this order: Owned, In the box, On order, Outgrown, Locked, In stock. So an item owned through the starting kit or the debug toggle shows Owned even where its rarity is Locked, and a ladder step below one already owned shows Outgrown, not Locked.

### Interactions with Other Systems

| System | Comes in | Goes out | Owner of the line |
|---|---|---|---|
| Economy (Approved) | `item_price`; the `spend` result | Price requests; `spend(player, paid, "jane")` | Economy owns prices and the wallet; the shop owns stock |
| Gear & Item Database (Approved) | The catalogue: kind, rarity, ladder step, region, stat words | — | Gear owns what each item is |
| Inventory & Storage (Approved) | Gear owned; the best ladder step owned | — (it receives `add_gear` and `add_home` from Deliveries at Collect) | Inventory owns what is owned |
| Deliveries & Drop Box (Designed) | Pending lines; arrived, uncollected items; the cancel result | New order lines `{kind, id, amount, paid}`; cancels (including the ladder swap's) | Deliveries owns lines, delivery and refunds |
| Fishing Log & Unc (Approved) | Logged count per rarity per pond; `has_reached("area:<id>")`; `entry_logged` and `area_completed` events | — | The Log reports; the shop decides stock |
| Pond & Area Travel *(provisional, in design)* | Whether an area is owned in the save (its rule 3); `area_bought(area, player)` | — | Travel owns area unlocks |
| Flip Phone & FishMail *(provisional, in design)* | Screen requests | Tab lists, card states, buy and cancel results; `stock_opened` | The phone owns the screen frame and input |
| Multiplayer *(provisional, in design)* | — | Host-run purchases; per-player views | Multiplayer owns replication |

## Formulas

*`systems-designer` and `economy-designer` lenses applied in this session; every variable was worked at its minimum, its maximum and 0. Every item's price is Economy's (Formula 5, registry `item_price`); this section adds only the shop's own maths. Starting values are owner-approved proposals (2026-12-18), untuned.*

### Formula 1: In stock

The in_stock formula is defined as:

`in_stock(p, item) = rarity_open(p, item.rarity) AND extra_ok(p, item)`
`rarity_open(p, r) = (r = Common) OR (Σ over ponds of logged_count(p, pond, r) ≥ 1)`

`extra_ok(p, item)` is `any_area_complete(p)` for The Unc Stick, `area_owned(item.region)` for a regional snack, and true for everything else. Beer has no rarity: `in_stock` is always true for it.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| r | int | 0–4 (Common–Legendary) | Gear & Item Database data | The item's rarity |
| logged_count(p, pond, r) | int | 0 to the number of entries of rarity r in the pond | Fishing Log & Unc query (its rule 6) | Entries of rarity r the player has logged in that pond |
| any_area_complete(p) | bool | — | Fishing Log & Unc, `has_reached("area:<id>")` for any area | All of some area's non-Lost-Legend entries logged (36 in the shipped data) |
| area_owned(region) | bool | — | Pond & Area Travel rule 3 *(provisional)* | The snack's area is owned in the save (world state) |

**Output Range:** true or false. With an empty log only Commons and beer are in stock; with every rarity logged and an area complete, everything is in stock except the regional snacks of areas not yet owned.
**Example:** a player on Reggie lands their first Black Crappie (Uncommon). `logged_count(p, Lil' Puffin' Pond, Uncommon)` becomes 1, so Uncommon opens: every Uncommon item is In stock and `stock_opened` fires once (rule 14).

### Formula 2: An order line's total

The line_paid formula is defined as:

`line_paid = Σ over the orders on the line of (unit_price × amount)`, with the line's total `amount` ≤ `max_line_qty`

`unit_price` is Economy Formula 5 (`item_price`, `food_price` or `beer_price`) at the moment of each order; an order that would take the line past `max_line_qty` is refused (rule 9).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| unit_price | int (cents) | 1–10,000,000 | Economy Formula 5 | One of the item |
| amount | int | 1 for gear; 1 to `max_line_qty` for food and beer | the order | How many |
| max_line_qty | int | 1–999 (start 99) | data file (shop config) | The most one food or beer line can hold |

**Output Range:** a gear line is $6 (a Common lure) to $2,500 (The Unc Stick). A food line is up to 99 × $10 = **$990**, a beer line up to 99 × $2 = **$198**; at the knob's maximum of 999, $9,990, far under `cash_max`. All values are whole cents, so nothing is rounded. An amount of 0 is refused.
**Why 99:** two digits on the phone's LCD, and more than ten days of eating (about 6 to 10 foods a day, Hunger, Munchies & Drunk's Worked day), so it is never felt as a limit.
**Example:** 6 Honey Buns (Munchies 70, Hunger 25: $4.75 each) is $28.50. Ordering 4 more before the overnight makes the line 10 for $47.50.

### Formula 3: The Unc Stick's price

A proposal for Economy's data, not a new formula: it closes Economy Open Question 2 once Economy adopts it.

The unc_stick_price formula is defined as:

`unc_stick_price = price_override[unc_stick] = 250,000` cents (**$2,500**, provisional)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| price_override[unc_stick] | int (cents) | above the dearest other rod; at most 10,000,000 | Economy data (Formula 5) | The Unc Stick's own price |

**Output Range:** one value. At or below the dearest other rod it would undercut rods it beats at everything, so Economy's data check should refuse that (owed to Economy).
**Example / why $2,500:** 6 times the Graphite Pro ($400), the dearest rod below it (the catalogue has no other Legendary rod): about 7 to 9 days of North East Top Shelf net income (Costs check), on top of an area already finished, so it arrives as the last rod. Kept at $2,500 by the owner after the first design review, with the pace a playtest question.

### Costs check (North East, Formula 5 prices)

Revised after the first design review (2026-12-18): days are counted on **net** income, what is left after the player's own tier's weed and food, not on gross income. Gross income per day is Economy Formula 4's table (sober $70, Reggie $115, Home Grown $210, Top Shelf $440). Two paces bracket it: **2.5 g a day** (the MVP pace; the free morning ration covers the food) and **4 g a day** (the Alpha pace shop food makes possible; about $30 of food a day). Own tier's flower at Formula 4's first-area prices: Reggie $10, Home Grown $18, Top Shelf $35 a gram. Net a day: Reggie about $90 / $45, Home Grown about $165 / $108, Top Shelf about $352 / $270 (2.5 g / 4 g). A Top Shelf player in the North East smokes Top Shelf: the next tier, Straight Fire, only comes after a Lost Legend. Item rarities are the content file's, with the provisional ones in Open Questions 1.

| Stock opens at | That rarity's items, all of them | Net days to buy all (2.5 g / 4 g) | Dearest single item | Its net days (2.5 g / 4 g) |
|---|---|---|---|---|
| Common (day 1, sober, $70 net) | about $58 | under 1 | Spincast Combo $20 | 0.3 |
| Uncommon (first Uncommon, on Reggie) | about $516 | 5.7 / 11.5 | Sit-on-Top Kayak $120 | 1.3 / 2.7 |
| Rare (on Home Grown) | about $1,005 | 6.1 / 9.3 | Marine Cooler $180 | 1.1 / 1.7 |
| Epic (on Top Shelf) | about $3,480 | 9.9 / 12.9 | Pedal Kayak $800 | 2.3 / 3.0 |
| Legendary (on Top Shelf) | about $3,700 | 10.5 / 13.7 | Gas Mask $1,000 | 2.8 / 3.7 |
| The Unc Stick (area complete) | $2,500 | 7.1 / 9.3 | — | 7.1 / 9.3 |

**Reading it.** Apart from The Unc Stick, no single item costs more than about four days of net income at the moment it stocks, so none is a wall (Pillar 2). **The Unc Stick is the deliberate exception**: about 7 to 9 net days, the "you finished the area" rod (owner decision after the first design review: keep $2,500 and check the pace in playtest, Open Questions 3). Buying everything takes about **40 to 58 net days**, so gear is the North East's main one-time sink after weed, and no player needs all of it. Gear prices do not rise with area (Economy Formula 5), so this sink thins in later areas (Economy Open Question 1, D-17).

**Feedback loop** (intended): logging a new rarity opens stock, better gear lands fish faster, and faster fishing earns more money. It is damped by the log gate (gear can never run ahead of the rarities the player has smoked their way to; Pillar 1) and by the Reel-in Needle's per-key gear limits.

**Dominant purchases:** each ladder's top step, and The Unc Stick among rods; both stock late by rule 3 and Formula 3. Three smoking items are beaten outright at the same or a higher price (D-02): the Scientific Bong by the Beaker Bong, the Bubbler by the Beaker Bong, the Nectar Collector by the Mini Rig. Gear & Item Database owns their numbers; the proposed niches are in Open Questions 1.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode (its lens ran for Formulas). Review manually before production.*

**Buying**

- **If the player has less cash than the price**: `spend` fails and nothing changes; the screen says "Not enough cash" in Label Cream, never Warning red.
- **If cash equals the price exactly**: the purchase goes through and cash is 0.
- **If a ladder swap's refund would take cash past `cash_max`**: the refund is credited with `add_cash`, which stops at `cash_max`, and the clipped part is lost, the exception Economy already accepts for refunds (Deliveries & Drop Box Formula 1). It needs a wallet within one refund of $999,999.99.
- **If the player buys a ladder step while a lower step of the same ladder is on order**: the cash test counts the lower line's `paid` (rule 7), so the player needs only the difference. In the same host step Deliveries & Drop Box cancels the lower line (its rule 11 refunds the `paid`), then `spend` takes the full price, and the screen says so ("Swapped your Hard-Side for the Marine. Paid $108 more."). With $120 and the Hard-Side ($72) on order, the Marine ($180) goes through and leaves $12. If the test fails, nothing changes and the Hard-Side stays on order (owner decisions 2026-12-18).
- **If the player buys a ladder step while a lower step is in the box, uncollected**: allowed; the lower step is not cancelled or refunded (nothing is bought back), it arrives on Collect and is Outgrown at once. The confirm says "Your Hard-Side is already in the box and won't be refunded."
- **If gear the player bought has arrived but is not collected**: it is In the box; Jane refuses it again ("In the box"), however many nights pass before Collect (Deliveries & Drop Box rule 9).
- **If a food or beer order would take its line past `max_line_qty`**: the amount picker cannot go above the room left on the line; a request that arrives anyway (stale in co-op) is refused whole, never filled in part.
- **If the player orders the same food twice in a day**: both orders add to one line (rule 9).
- **If the player buys while the overnight is starting**: the phone closes with the context change (Settings & Input rule 20) and a confirm in that frame is dropped with all of that frame's input. An order placed during the midnight grace is due tonight, like any order (Deliveries & Drop Box).
- **If a cancel arrives after the overnight has started**: it is refused ("Already on its way") and the line arrives as usual (Deliveries & Drop Box).

**Stock**

- **If stock opens while the shop screen is open**: the screen refreshes and the cards change to In stock.
- **If the player logs a Lost Legend**: its rarity is not an item rarity, so it opens nothing (Formula 1: `r` is 0 to 4).
- **If an item is owned through the starting kit or the debug toggle**: its card shows Owned and it cannot be bought.
- **If a patch changes an item's rarity**: owned gear stays owned; stock is worked out from the new rarity the next time the screen asks.
- **If a patch changes a price after an order was placed**: the line keeps its `paid`, and a cancel refunds `paid`, not the new price.
- **If a patch removes an item that is on order**: Deliveries & Drop Box refunds the line's `paid` at the overnight's step 3, or at Collect (its Edge Cases).

**Blackout and the overnight**

- **If the player blacks out with orders pending**: nothing changes (Deliveries & Drop Box rule 7).
- **If the player blacks out after collecting**: food and beer in the fridge, and all gear, are untouched; only food moved into the Cooler is lost (Inventory & Storage rule 12).

**Co-op**

- **If a guest joins a friend's session**: their stock reads their own record in the host's save, so a new guest has Commons and beer only, whatever their own save holds (progression is per save; brief).
- **Regional snacks in co-op** follow the host's save, because owned areas are world state (Pond & Area Travel, provisional). When any player buys an area's ticket, each player in the session with Legendary open gets one `stock_opened` for its snack; a player who is away gets none (rule 14).
- **If a friend gives food that this player's Jane cannot stock yet** (Multiplayer rule 19, provisional; decided 2026-12-20, closes Open Question 9): allowed, on purpose. Food is never a key (Pillar 1 gates fish and strains, not snacks), the gift comes out of the giver's own Cooler (food the giver had to stock and buy themselves), and the receiver's stock is unchanged: a gifted Lobster Roll does not open Legendary on their Jane.
- **If two players buy the same item in the same frame**: the host runs them one at a time, and each touches only its own wallet and lines.
- **If a guest leaves with lines on order**: they stay in the host's save, arrive at the overnight and wait for the guest to rejoin and collect.
- **If a guest's record is removed by `guest_record_cap`**: their lines go with the record and nothing is owed (Deliveries & Drop Box, Co-op).

**Degenerate strategies checked**

- **Buy and cancel, over and over**: no gain and no cost.
- **Buy to sell back**: impossible; nothing is bought back (Economy rule 4).
- **Join a friend's session to open stock early**: stock reads the record in that save only, so nothing crosses saves.
- **Grind Commons for top gear while sober**: stopped by rule 3; higher gear needs a logged rarity.

## Dependencies

### What this system needs

| System | Type | What it uses | Without it |
|---|---|---|---|
| Economy (Approved) | Hard | `item_price`, `food_price`, `beer_price` (Formula 5); `spend`; The Unc Stick's `price_override` (Formula 3 here) | Nothing can be priced or paid |
| Gear & Item Database (Approved) | Hard | The catalogue: kind, rarity, ladder step, region, stat words | Nothing to sell |
| Inventory & Storage (Approved) | Hard | Gear owned; the best ladder step owned | Gear could be sold twice |
| Deliveries & Drop Box (Designed 2026-11-23) | Hard | Order lines `{kind, id, amount, paid}`; arrived, uncollected items; cancel and refund; overnight delivery and Collect | Nothing can arrive |
| Fishing Log & Unc (Approved) | Hard | Logged count per rarity per pond; `has_reached("area:<id>")`; `entry_logged` and `area_completed`, to refresh stock | Only Commons and beer ever stock |
| Pond & Area Travel *(in design 2026-12-18)* | Soft, provisional | Whether an area is owned in the save (its rule 3, owned areas, world state; `area_owned` here); `area_bought(area, player)` to refresh stock | Only the North East's Lobster Roll can stock |
| Multiplayer *(in design 2026-12-18)* | Soft, provisional | Host authority; per-player views | Solo only |

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Flip Phone & FishMail *(in design 2026-12-18)* | Hard | Tab lists, card states, buy, cancel, the amount picker's room left, `stock_opened` |
| Multiplayer *(in design 2026-12-18)* | Soft | Host-run purchases |

### Not dependencies

Save/Load (the shop saves nothing: stock is worked out from the log, and the lines are Deliveries & Drop Box's); Hunger, Munchies & Drunk (food values reach the shop through Gear, and eating is Hunger's); Settings & Input (reached through the phone's context); Home & Dock Menus (it lists owned gear from Inventory, not from the shop); Cosmetics (never sold).

### Edits owed to other documents (bidirectional check)

None made in this session (the session's brief allows only this file). Each is owed when its document is next edited:

1. **Systems index**, row 21: status Designed, this path; dependencies add Fishing Log & Unc, and Pond & Area Travel and Multiplayer (soft, provisional). The same on the Dependency Map's Feature line 9.
2. **Economy**: its Shop rows lose "not designed". Open Question 2 is answered by Formula 3 here ($2,500, provisional). Add a data check refusing an Unc Stick price at or below the dearest other rod.
3. **Gear & Item Database**: Open Question 2, adopt (or edit) the provisional line, lure and Unc Stick numbers in Open Questions 1 here. Open Question 7 is closed by rule 4. D-02 niches for the Scientific Bong, the Bubbler and the Nectar Collector (Open Questions 1). `data/content/gear.json` has `graphite_pro_rod` as rare ($150) where the content file says Epic ($400), and it lacks the content file's Blue +15%; the Costs check and Formula 3 assume the content file.
4. **Inventory & Storage**: its Shop row reads "Purchases: `add_gear(player, id)`". Correct it: the shop reads gear owned and the best ladder step; `add_gear` comes from Deliveries & Drop Box at Collect.
5. **Deliveries & Drop Box**: rule 12 is no longer provisional; Open Question 3 is closed (the next overnight, rule 11 here); the owned-gear edge case is closed by rule 8 here; the shop also calls its cancel (rule 11) for the ladder swap, and the refund is Deliveries' (rule 7 here); the shop reads a player's arrived, uncollected items to refuse gear already in the box (rule 8 here); AC-14 can use the real shop.
6. **Fishing Log & Unc**: list the shop as a reader of the per-rarity counts and `has_reached("area:…")`. Optional: a `has_logged_rarity(player, r)` query.
7. **Flip Phone & FishMail**: add a text row, `stock_opened` → Jane, Alpha. Jane's page shows the seven card states, In the box included, with their precedence (States and Transitions) and an amount picker for food and beer. Its Shop row loses "not designed".
8. **Pond & Area Travel**: list the shop as a reader of owned areas (its rule 3) and a listener to `area_bought` (its rule 6), for regional snacks.
9. **Multiplayer**: list the shop (host-run purchases, per-player stock). Its rule 19 (give snacks and weed, never cash or gear) is what rule 13 here points to for helping a friend; say there that a food gift carries no rarity check on purpose (Edge Cases, Co-op here), and that `stock_opened` reaches only players in the session (rule 14 here).
10. **Hunger, Munchies & Drunk**: its Shop rows lose "not designed"; Open Question 11 (the MVP food ceiling) is lifted at Alpha by Jane's food.

## Visual/Audio Requirements

*`art-director` not consulted — Lean mode (Economy is not a category whose visual feedback the player reads to play). Review manually before production.*

- Jane's page is drawn on the Flip Phone's LCD (or the FishMail desk skin); this system supplies the content and the phone owns the frame.
- **Item card:** a chunky, flat-shaded icon (Gear's art reference; art bible Principle 1, *Budget Charm*); the name; a rarity stripe in its rarity colour, with the colourblind backup of 1 to 5 pips and the printed rarity word (art bible); the stat words; the price in Label Cream on Plate.
- **States:** Locked is a Quiet Grey silhouette with its condition in plain text; Owned is an "OWNED" stamp; On order is a "tomorrow" tag; In the box is a small Drop Box tag ("collect it"); Outgrown is a dimmed card reading "You've got better". Refusals are always Label Cream, never Warning red (Pillar 2).
- **Yo Puff Delivery's mark:** a cartoon puff cloud on a scooter. Generic, no real brand (the brief's Avoid list).
- **Sound** (Phone & UI bus; owed to Audio's cue list): a buy is a lo-fi cash-register "cha-ching" with a short puff; a refusal is a soft, comic "nope" boop below FISH ON's peak (Audio rule 18); a cancel is the buy cue reversed. The new-stock text uses the phone's own text buzz.

## Game Feel

- **One confirm to buy** (Flip Phone & FishMail rule 12); the card changes state in the same frame the host answers. In co-op a guest's card shows a brief pending tick until the host replies.
- **The shop never interrupts**: no pop-ups, no "deal of the day", no upsell (the brief's Avoid list: "store menus that break flow"). It speaks only through the one new-stock text (rule 14).
- **The intended moment:** ordering a Honey Bun from the kayak while waiting on a bite. The world keeps running, and it is in the box in the morning.
- **Playtest questions:** does stock-by-log feel like Jane rewarding you, or like a wall? Is about 40 to 58 net days to buy everything, and 7 to 9 for The Unc Stick, too slow for the North East (Formulas, Costs check)?

## UI Requirements

- **Three tabs:** Fishing Items, Smoking Items, Food Items. Inside each tab, items are grouped by kind (Rods, Lines, Lures, Coolers, Stringers, Kayaks · Smoking items, Mask · Food, Beer), in rarity order, cheapest first.
- **A card** holds the icon, name, rarity (stripe, pips and word), stat words, price and state. For a Tackle Box item it also shows a **comparison with what is equipped** ("vs Spincast: cast +15%"), worked out with Gear's `resolve` and changing nothing.
- **Amount picker** for food and beer: 1 to the room left on the line (rule 9), with `ui_left` / `ui_right` (the phone's keypad does not type amounts; Flip Phone & FishMail rule 4, owner decision 2026-12-20); the line total updates live.
- **On order list** below the tabs: each line with its amount, `paid` and Cancel, and the total on order.
- **Cash** is the phone's home-screen figure, also shown at the top of Jane's page.

> **📌 UX Flag — Shop (Jane)**: this system has UI requirements. Jane's page belongs in Flip Phone & FishMail's UX spec: run `/ux-design` for it before writing epics. Stories that reference this UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| Document | Section | What is used | Status |
|---|---|---|---|
| `design/game-brief.md` | Menus (Jane); Home (Cooler, Stringer, Fridge); Build order (slice adjustments) | Three tabs; items scale by rarity; bigger coolers and stringers from Jane; beer and the 10-beer blackout; the One Hitter starter | Decided; One Hitter kept 2026-12-18 |
| `design/catch-n-burn/content-areas-fish-strains.md` | Shop catalogue | Item list, rarities, stat words, ladders, regional snacks | Draft v0.2 |
| `design/gdd/economy.md` | Rules 3, 4, 12, 14; Formulas 4 and 5 | Prices, `spend`, no buy-back or deals, the income table | Approved |
| `design/gdd/gear-item-database.md` | Item kinds; Equipping and owning; Formula 3; Open Questions 2 and 7 | Catalogue, rarity as a label, ladders, the best step counts | Approved |
| `design/gdd/inventory-storage.md` | Rules 8–10, 12, 13 | Gear owned and never lost; the fridge has no limit; blackout scope | Approved |
| `design/gdd/deliveries-drop-box.md` | Rules 6, 8, 10–13; Edge Cases; Open Question 3 | Order lines, cancel, overnight delivery, Collect | Designed |
| `design/gdd/fishing-log-unc.md` | Rules 5 and 6 | Logged counts, `has_reached("area:…")`, events | Approved |
| `design/gdd/hunger-munchies-drunk.md` | Rules 12 and 15; Formula 3 | Beer to the fridge; the morning ration; the food ladder | Approved |
| `design/gdd/settings-input.md` | Rule 20; Phone context | Forced exit at the overnight; the world keeps running | Approved |
| `design/gdd/flip-phone-fishmail.md` | Rules 7, 12, 21 | Jane on Speed Dial 4; Jane's page; texts | In design (provisional) |
| `design/gdd/pond-area-travel.md` | Rules 3 and 6 | Owned areas and `area_bought`, for regional snack stock | In design (provisional) |
| `design/gdd/multiplayer.md` | Guests order from Jane; rule 19 (giving) | Host-run, own cash; snacks and weed can be given, never cash or gear | In design (provisional) |
| `design/art/art-bible.md` | UI colours; colourblind backups | Label Cream, Quiet Grey, Plate; rarity pips and word | Approved |
| `design/gdd/audio.md` | Rule 18; Phone & UI bus | The soft refusal cue | Approved |

## Acceptance Criteria

The `qa-lead` lens was applied: every core rule (1 to 14) and formula (1 to 3) has a criterion, formula criteria test a boundary as well as a typical value, and cross-system criteria use fakes until the neighbour exists. Logic and Integration criteria need an automated gdUnit4 test; UI and Visual criteria need a screenshot retained in `production/qa/evidence/`. Prices are Economy Formula 5's starting data.

- **AC-1** (UI, rule 1) — **GIVEN** an Alpha build, **WHEN** the phone opens and Speed Dial 4 is picked, **THEN** Jane's page opens with three tabs; **WHEN** the shack Computer's FishMail opens Jane, **THEN** it lists the same cards; **WHILE** either is open, `time_of_day` keeps advancing.
- **AC-2** (Logic, rule 2) — **GIVEN** the shipped catalogue, **THEN** every rod, line, lure, cooler, stringer and kayak is on Fishing Items, every smoking item and the mask on Smoking Items, every food and the beer on Food Items, and no strain, cosmetic or junk is on any tab.
- **AC-3** (Logic, rule 3, Formula 1) — **GIVEN** a fake Fishing Log with nothing logged, **THEN** only Common items and beer are In stock and every other item is Locked. **WHEN** one Uncommon entry is logged in any pond (one that is not the current pond included), **THEN** every Uncommon item is In stock and Rare stays Locked. **WHEN** only a Lost Legend is logged, **THEN** nothing new stocks.
- **AC-4** (Logic, rule 4, Formula 1) — **GIVEN** Legendary open and no area complete, **THEN** The Unc Stick is Locked; **WHEN** `has_reached("area:north_east")` is true, **THEN** it is In stock. **GIVEN** Legendary open and a fake Pond & Area Travel with only the North East owned, **THEN** the Lobster Roll is In stock and the Philly Cheesesteak Locked; **WHEN** the Mid Atlantic becomes owned, **THEN** the Cheesesteak is In stock while the player is still in the North East.
- **AC-5** (Logic, rule 5) — **GIVEN** a fixed log, **WHEN** stock is asked at 06:00, at 23:59, after a `day_started` and after 50 food purchases, **THEN** the in-stock set is identical each time.
- **AC-6** (UI, rule 6) — **GIVEN** Rare locked, **THEN** a Rare card is greyed and reads "Stocks when you log your first Rare fish" (screenshot).
- **AC-7** (Logic, rule 7) — **GIVEN** an Uncommon rod in stock (6,000 cents) and cash 5,999, **WHEN** it is bought, **THEN** it is refused ("Not enough cash"), cash is 5,999, no line is added and no `cash_changed` is emitted. **GIVEN** cash 6,000, **THEN** it succeeds, cash is 0 and one line `{gear, id, 1, 6000}` exists.
- **AC-8** (Logic, rule 8) — **GIVEN** the Spincast Combo owned, **WHEN** it is bought, **THEN** it is refused ("Already yours"). **GIVEN** a Crankbait on order, **THEN** a second is refused ("On order"). **GIVEN** only the Lunchbox owned, **WHEN** the Marine Cooler is bought, **THEN** it succeeds (a step skipped), and a Lunchbox or Hard-Side purchase is then refused as Outgrown. A bought rod is not equipped.
- **AC-9** (Logic, rules 7 and 8, ladder swap) — **GIVEN** the Hard-Side Cooler on order with `paid` 7,200 and cash 12,000, **WHEN** the Marine Cooler (18,000) is bought, **THEN** Deliveries & Drop Box's cancel ran for the Hard-Side line (refunding 7,200), the Marine line exists with `paid` 18,000, and cash is 1,200. **GIVEN** cash 10,000 instead (10,000 + 7,200 < 18,000), **THEN** it is refused, the Hard-Side is still on order and cash is 10,000.
- **AC-10** (Logic, rule 9, Formula 2) — **GIVEN** Uncommon open (Honey Bun is Uncommon), **WHEN** 6 Honey Buns are ordered, **THEN** the line is 6 for 2,850; **WHEN** 4 more, **THEN** 10 for 4,750. **GIVEN** a line at 95 and `max_line_qty` 99, **WHEN** 5 are ordered, **THEN** it is refused and the line stays 95; **WHEN** 4, **THEN** 99. **WHEN** 0 are ordered, **THEN** it is refused.
- **AC-11** (Logic, rule 10) — **GIVEN** a pending beer line of 3 for 600, **WHEN** it is cancelled before the overnight, **THEN** 600 is refunded and the line is gone. **GIVEN** the overnight has started (a fake), **WHEN** it is cancelled, **THEN** the cancel is refused and the line arrives.
- **AC-12** (Integration, rule 11, with Deliveries & Drop Box and Inventory & Storage) — **GIVEN** Uncommon open for P (the Sit-on-Top is Uncommon) and P orders the Sit-on-Top Kayak and 3 beers, **WHEN** the next overnight and P's Collect all run, **THEN** the kayak is in P's gear owned and P's resolved `paddle_speed` is the Sit-on-Top's, the 3 beers are in P's fridge, the Cooler is unchanged, and player Q receives nothing.
- **AC-13** (Logic, rule 12) — **GIVEN** the shipped catalogue, **THEN** for every item the card price equals Economy Formula 5's price (The Unc Stick's `price_override` included), at three times of day and on two day numbers. The Unc Stick's part waits on Economy adopting its `price_override` (owed edit 2).
- **AC-14** (Integration, rule 13, with a fake Multiplayer) — **GIVEN** host H with every rarity logged and a new guest G in H's save, **THEN** G sees only Commons and beer; **WHEN** G buys Rolling Papers, **THEN** 1,600 leaves G's wallet, H's wallet is unchanged and the line is G's.
- **AC-15** (Logic, rule 14) — **WHEN** the first Uncommon entry is logged, **THEN** `stock_opened(p, items)` is emitted once, listing the Uncommon items; **WHEN** a second Uncommon is logged, **THEN** nothing is emitted; **WHEN** `area_completed` fires, **THEN** one `stock_opened` lists The Unc Stick; **GIVEN** Legendary open, **WHEN** a fake Pond & Area Travel raises `area_bought(mid_atlantic, p)`, **THEN** one `stock_opened` lists the Philly Cheesesteak; **GIVEN** host H and guest G in the session, both with Legendary open, and a third player A in the save but not in the session, **WHEN** `area_bought(mid_atlantic, G)` is raised, **THEN** H and G each get one `stock_opened` listing the Cheesesteak and A gets none, then or at A's next join; **WHEN** a save loads, **THEN** nothing is emitted.
- **AC-16** (Config, Formula 3) — **GIVEN** the shipped data, **THEN** The Unc Stick costs 250,000 and more than every other rod. **GIVEN** test data with The Unc Stick at 100,000, **THEN** the load is refused, naming the key. Blocked until Economy adds the data check (owed edit 2).
- **AC-17** (Logic, Edge Cases: patches) — **GIVEN** a line with `paid` 6,000, **WHEN** the item's price changes to 8,000, **THEN** the line still shows 6,000 and a cancel refunds 6,000.
- **AC-18** (Integration, Edge Cases: blackout, with Hunger, Munchies & Drunk) — **GIVEN** 5 Honey Buns in the fridge, 2 in the Cooler, the Graphite Pro owned and a pending order, **WHEN** the tenth beer blacks the player out, **THEN** the fridge holds 5, the Cooler 0, the rod is still owned and the order is still pending.
- **AC-19** (Logic, Edge Cases: the overnight) — **GIVEN** a fake Day, Night & Sleep, **WHEN** a buy confirm arrives in the frame the overnight handover begins, **THEN** it is dropped: no `spend`, no line.
- **AC-20** (UI, UI Requirements) — screenshots of one card in each state (Locked, In stock, On order, In the box, Owned, Outgrown, food "N on order"), the amount picker, the On order list, and a Tackle Box card's "vs equipped" line.
- **AC-21** (Logic, performance) — **GIVEN** the full 8-area catalogue and a log with every entry logged, **WHEN** stock is worked out for one player, **THEN** it takes at most 2 ms on min spec (a starting value: the project has no budget for this).
- **AC-22** (Logic, rule 8, in the box) — **GIVEN** P bought a Crankbait and the overnight's step 3 ran (a fake Deliveries & Drop Box with it as an arrived item), **THEN** its card is In the box and a purchase is refused ("In the box"); **AFTER** three more overnights with no Collect, **THEN** it is still refused; **WHEN** P collects, **THEN** it is Owned. **GIVEN** the Marine Cooler in the box, **THEN** the Hard-Side is Outgrown; **GIVEN** Epic open, **WHEN** the "Big Chill" (Epic) is bought, **THEN** it succeeds and no refund is made for the Marine.
- **AC-23** (Logic, rule 8, Outgrown by an order) — **GIVEN** only the Lunchbox owned and the Marine Cooler on order, **THEN** the Hard-Side is Outgrown and its purchase is refused ("You've got better").
- **AC-24** (Logic, States and Transitions, precedence) — **GIVEN** a Legendary rod granted by the debug toggle while Legendary is Locked, **THEN** its card is Owned; **GIVEN** the Pedal Kayak owned while Epic is Locked (debug), **THEN** the Sit-on-Top shows Outgrown, not Locked.
- **AC-25** (UI, rule 6) — **GIVEN** Legendary open and no area complete, **THEN** The Unc Stick's card reads "Stocks when you finish an area"; **GIVEN** Legendary open and the Mid Atlantic not owned, **THEN** the Philly Cheesesteak's reads "Stocks when the Mid Atlantic opens" (screenshot).

**Gaps found by the `qa-lead` lens:** the Game Feel questions are playtest questions, not criteria; co-op (AC-14) and regional snacks (AC-4, AC-15, AC-25) use fakes until Multiplayer and Pond & Area Travel are designed; the screen layout waits for the Flip Phone's UX spec; AC-21's 2 ms is a stated starting value.

## Open Questions

### 1. PROVISIONAL gear numbers (Gear & Item Database Open Question 2 and D-02)

Approved by the owner on 2026-12-18 as a **provisional proposal**, not final values. Gear & Item Database owns these numbers and adopts or edits them (owed edit 3); story gear-014 can then be unblocked. Every value sits inside a limit Gear already sets.

**Lines** (line slot; `line_forgiveness` is a flat count of spare misses, `flat_max` +2; `tangle_escape` is a percent)

| Line | Rarity | `line_forgiveness` | `tangle_escape` |
|---|---|---|---|
| Mono | Common | +0 | +10% |
| Fluoro | Uncommon | +1 | +15% |
| Braid | Rare | +1 | +30% |
| Super Braid | Epic | +2 | +50% |

**Lures** (lure slot; rarities and tags proposed; `bite_wait` per-key floor −30%, `sweet_spot_bonus` cap +50%, bias 1 to 3)

| Lure | Rarity | `bite_wait` | `sweet_spot_bonus` | Tag | Bias |
|---|---|---|---|---|---|
| Worm & Bobber | Common | −5% | — | catfish | 1.5 |
| Inline Spinner | Common | −5% | — | trout | 1.5 |
| Crankbait | Uncommon | −10% | — | bass | 1.75 |
| Soft Plastic | Uncommon | −5% | +15% | bass | 1.75 |
| Spoon | Rare | −15% | — | pike | 2.0 |
| Jig | Rare | −10% | +20% | panfish | 2.0 |
| Topwater Frog | Epic | −15% | +25% | bass | 2.5 (content file: Topwater = bass) |
| Swimbait | Epic | −20% | — | pike | 2.5 |
| Fly | Legendary | −25% | +30% | trout | 3.0 |

**The Unc Stick** (Legendary rod): `cast_distance` +25%, `hookset_window` +0.2 s, `green_zone` +20%, `blue_zone` +25%, `needle_speed` −10%. At least as good as every other rod on every key it carries. Its `blue_zone` reaches that key's +25% cap on its own, so no other item adds blue zone on top of it: intended for the last rod.

**Kayak rarities** (the content file gives only "Common → Epic"): Sit-on-Top **Uncommon** ($120), Pedal **Epic** ($800).

**D-02 niches** for the three smoking items beaten outright (Gear Formula 2 values):

| Item | Now (chill / grams) | Proposed | Niche |
|---|---|---|---|
| Bubbler (Rare) | 1.75 / 1.0, beaten by the Beaker Bong at the same price | 1.75 / **0.75** | The thrifty bong |
| Scientific Bong (Epic) | 2.0 / 1.0, the same as the cheaper Beaker Bong | **2.25** / 1.0 | The step between the Beaker and the Heady |
| Nectar Collector (Epic) | 2.0 / 1.0 concentrate, beaten by the Mini Rig at the same price | 2.0 / **0.75** concentrate | The thrifty dab |

### Other open questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 2 | ~~**Buying for a friend in co-op.**~~ **Answered (provisional) by Multiplayer rule 19** (owner decision 2026-12-18): snacks and weed can be given from the Cooler, never cash or gear; Jane's orders stay the buyer's own (rule 13). Closes when Multiplayer is approved. | Owner; Multiplayer | When Multiplayer is approved |
| 3 | **Pace of the gear sink.** On net income, all North East gear takes about 40 to 58 days to buy and The Unc Stick about 7 to 9 (Costs check, revised after the first design review). The owner kept the prices for now (2026-12-18). Too slow, or about right? | Owner | First Alpha playtest |
| 4 | **Does stock-by-log feel like a reward or a wall?** (Game Feel) | Owner | First Alpha playtest |
| 5 | **The late-game sink** (Economy Open Question 1, D-17). Gear prices do not rise with area, so Jane stops being a sink after the North East. Accept it, or should later regional items carry area pricing? | Owner; Economy | Before the second area is built |
| 6 | **Concentrate-only items** (Nectar Collector, Mini Rig, Dab Rig, Puff-Go). Proposal: their cards say "Needs concentrate (from The Guy)", so no one buys a rig with nothing to put in it. | UX spec (Flip Phone & FishMail) | Alpha |
| 7 | **Jane's voice.** Her lines (new-stock texts, voicemail, "Your stuff's in the box") and her character. | Writer | Alpha |
| 8 | ~~**Who hears about new regional stock in co-op.**~~ **Answered 2026-12-20:** every player in the session whose stock grew; nobody away from it (rule 14, AC-15). Owned areas are world state, so when any player buys an area's ticket, its snack stocks for every player in the save with Legendary open. Does `stock_opened` (and Jane's text) go to each of them, or only to players in the session? (Re-review, Recommended 3.) | Owner; Multiplayer; Pond & Area Travel | When Multiplayer is approved |
| 9 | ~~**Food gifts get past rarity gating.**~~ **Answered 2026-12-20:** allowed on purpose; it does not change the receiver's stock (Edge Cases, Co-op; owed edit 9). Multiplayer rule 19 checks strain unlocks but not food rarity, so a friend can hand over a Lobster Roll that their own Jane cannot stock yet. Probably fine (food is never a key, Pillar 1), but it should be said on purpose here or in Multiplayer. (Re-review, Recommended 5.) | Owner; Multiplayer | When Multiplayer is approved |
