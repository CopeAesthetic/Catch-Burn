# Deliveries & Drop Box

> **Status**: Approved 2026-11-23 (re-review, lean: APPROVED, 0 blocking; 1 recommended and 1 nice-to-have text fix applied the same day: conservation rule 1 counts a stale arrival's refund; owed edit 3's MVP object count; log: `design/gdd/reviews/deliveries-drop-box-review-log.md`). Earlier: designed 2026-11-23 (lean, guided); first `/design-review` 2026-11-23 (lean): NEEDS REVISION, 1 blocking and 6 recommended (plus 3 nice-to-have), all applied the same day (owner decisions: a removed guest's boxed catches are paid to the host; a stale order's refund waits as a refund line). 2026-11-30: status line updated (Technical Setup gate, Concern 2); "minimum text size" reference dropped (owner decision, cross-GDD review C4-02); no rule changed
> **Creative Director Review (CD-GDD-ALIGN)**: skipped, Lean mode (not an approval)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-30
> **Last Verified**: 2026-11-23
> **Implements Pillar**: Pillar 1 (The High Is the Progression: money restocks, never unlocks); Pillar 2 (Chill First, Never Punishing)

## Summary

Deliveries & Drop Box is the shack's mailbox: the player drops the day's catch in The Drop Box and Jimmy buys it while they sleep, orders strains from The Guy, and the next morning opens the box and takes the night's cash and deliveries with one press. Mistakes are cheap: a dropped catch can be taken back and an order cancelled for a full refund. It gives the day loop its close and Economy's prices somewhere to be paid, and at the MVP it owns the stand-in screen on the dock for The Guy and Quick Sell until the Flip Phone replaces it.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Day, Night & Sleep; Economy; Inventory & Storage; Interaction (E); Strains & Unlock Chain; Save/Load` (provisional: Shop (Jane); Pond & Area Travel; Multiplayer)

## Overview

Deliveries & Drop Box is the shack's mailbox and the place where fish, cash and weed change hands overnight. **The Drop Box** takes the catches a player puts in it and has Jimmy buy them while the player sleeps; it also holds every player's pending orders from The Guy (and, from Alpha, Jane) and delivers them the same night. The next morning the player opens the box and takes everything with one press: Jimmy's cash, with a per-fish list of what each catch fetched, and the strains, food and gear that arrived. At the MVP this system also owns the **stand-in screen** on the dock, where the player buys from The Guy and Quick Sells, until the Flip Phone replaces it in the Vertical Slice.

The player meets it twice a day: before bed, deciding what goes in the box and what to order; after waking, opening it to see what the night paid and brought, like checking the mail after a good night's fishing. It gives the day loop its close (drop the catch, order, sleep, collect) and gives the midnight race a destination: the first warning is set so a player can get home to the box in time (Day, Night & Sleep). It serves Pillar 1 by holding only what the player has already earned or paid for: the box delivers, it never unlocks. It serves Pillar 2 by keeping every mistake cheap: a dropped catch can be taken back, an order can be cancelled for a full refund, and nothing in the box ever expires or is taken away. Without it, "sell fish, buy weed" has no home: Economy's prices would have nowhere to be paid and Day, Night & Sleep's overnight would have nothing to hand over.

## Detailed Design

### Core Rules

*`economy-designer`, `systems-designer` and `game-designer` not consulted for this section: Lean mode. Review manually before production.*

Owner decisions of 2026-11-23 are marked: the MVP stand-in screen is a new dock object; the player collects with one press; a dropped catch can be taken back; an order can be cancelled for a full refund. This system owns where things are and when they move; Economy owns every price and the wallet (its rules 1 to 15), and Inventory & Storage owns what a player holds.

**The box**

1. **One Drop Box per save**, in the shack (the greybox shack at the MVP). Its contents are world state, run by the host (the same host authority as Interaction rule 15 and Economy rule 15); every entry in it belongs to one player. Whether each area's shack has its own box is Alpha (Open Questions). The box has no capacity limit and nothing in it expires, spoils or is taken away.
2. **Dropping a catch.** The player opens the box on foot in the shack and picks catches from their stringer, fish and junk alike, with one confirm for the whole selection. For each, in order: Inventory & Storage's `remove_catch(player, slot)`, then the box records the catch (its saved facts, spoiled and appraised flags included), the **dropper** (the player) and a **drop number** `seq` (a per-save counter that rises by 1 with every drop and is never reused). A spoiled fish may be dropped and will pay its quick price (Economy rule 8). A Lost Legend never reaches the stringer, so it never reaches the box (Inventory & Storage rule 3).
3. **Taking a catch back** (owner decision 2026-11-23). Until the overnight starts, a player may take back any catch they dropped, one at a time or as a selection. Inventory & Storage's `return_catch(player, catch)` puts it in a free stringer slot and returns false, changing nothing, if the stringer is full: a take-back never bumps another catch (it is not a landing, so keep-the-best does not apply). A returned catch keeps all its facts and flags and loses its drop number; dropping it again gives it a new one. Only the dropper can take a catch back.
4. **The box keeps fish fresh.** Day, Night & Sleep's step 1 spoils only fish outside the box (its rule 8), so a fish dropped any time before the overnight, the midnight grace seconds included, is fresh when it is priced (its edge case).

**The overnight** (Day, Night & Sleep rule 8; this system is called at steps 2 and 3)

5. **Step 2, payout.** Day, Night & Sleep calls this system, which hands every catch in the box to Economy in `seq` order, each with its dropper. Economy prices them (its rule 8, which also orders a night's duplicate Legendaries highest first), sends `fish_sold` to the Fishing Log, and returns a **payout** for each player it credits: an ordered list of lines (the catch and its price in cents) and their total. This system adds each payout to that player's **waiting payout** (its lines tagged with the day number, in the order Economy returned them) and removes from the box every catch Economy priced (a catch it refused stays; Edge Cases). A waiting payout holds two kinds of line: a **sale line** (a catch and its price, from Economy) and a **refund line** (an order that could not arrive, and its `paid`; Edge Cases). No wallet changes: the cash waits in the box (Economy rule 8). With nothing in the box, nothing happens.
6. **Step 3, delivery.** Every pending order is due at the next overnight, whenever in the day it was placed (brief: "a strain unlocked today is smoked tomorrow"; Strains & Unlock Chain rule 8). Each order becomes an **arrived item** for its player (keeping the line's `paid`), waiting in the box, and `item_received(player, item)` is sent to the Fishing Log for each (Fishing Log rule 10). No order is ever late or in transit across a night. The first strain arrives after the first sleep.
7. **A blackout does not run the overnight** (Hunger, Munchies & Drunk rule 13). The box, its contents, pending orders and everything waiting are untouched.

**Collecting**

8. **Collect all** (owner decision 2026-11-23). The box's prompt reads "Collect" while its owner has a waiting payout or arrived items, and "Open" otherwise. The screen lists the waiting payout, each fish with its price, any refund lines, and the total, and the arrived items. One press takes everything for that player, in this order: first, each arrived item is checked against the data; one whose strain, food, beer or gear the data no longer has (a patch since the overnight) is not delivered, and its `paid` joins the refund total instead (a debug build logs it). Then for each other arrived item `add_home(player, kind, amount)` for a strain, food or beer, or Inventory & Storage's `add_gear(player, id)` for gear; then `add_cash(player, sale total, "payout")` and, if there is any refund, `add_cash(player, refund total, "refund")`; then the waiting payout and arrivals are cleared. None of these calls can fail (the dresser and fridge have no limit, `add_gear` of an owned item changes nothing, `add_cash` holds at `cash_max`), so a collect always completes; it is one host step, so a save holds it all before or all after. Only the owner collects their own.
9. **Nothing waits out.** A waiting payout and arrivals stay until collected, however many nights pass. A second night's payout adds its lines to the first (each line tagged with its day).

**Orders** (The Guy at the MVP; Jane from Alpha)

10. **Placing a strain order.** On The Guy's tab the player picks a strain from Strains & Unlock Chain's `catalogue`, a form and an amount in `gram_step_mg` steps, and this system calls Economy's `order_strain(player, strain, form, mg)`. Economy checks `can_buy`, the step, and charges Formula 4's price with `spend` (its rules 3 and 11); it returns ok with the price paid, or a refusal that changes nothing and names why. On ok, this system adds the order to the player's pending **order line** for that strain and form: one line per player, strain and form, with `mg` and `paid`, so ordering again adds to the line.
11. **Cancelling an order** (owner decision 2026-11-23). Before the overnight starts, a player can cancel any of their pending order lines: this system calls `add_cash(player, paid, "refund")` and removes the line, a full refund of every cent. A line is cancelled whole; to change an amount, cancel and order again.
12. **Jane's orders** (Alpha, provisional). Shop (Jane) places lines of kind gear, food or beer with the same life: placed with a price paid, cancellable, delivered at step 3, collected through rule 8. The shop owns stock and the sale, Economy the price (Formula 5), this system only the line `{kind, id, amount, paid}`.
13. **Orders are per player.** An order arrives for the player who placed it, in their own home stores (the proposal of Inventory & Storage Open Question 7). Another player in the shack cannot see, cancel or collect it.

**The MVP stand-in screen** (owner decisions 2026-11-16 and 2026-11-23)

14. **A new dock object**, the stand, is the fourth dock interactable at the MVP (beside the Tackle Box, the Cooler and the kayak; Interaction's MVP frame). It is usable on foot at the dock only, with the prompt "Call". It opens one screen with two tabs: **Jimmy**, where the player Quick Sells and Appraises (Economy rules 7, 9 and 10), and **The Guy**, where the player orders (rule 10), sees the pending lines and cancels (rule 11). This system draws the screen; every price, charge, payment and refusal is Economy's, and the catalogue is Strains & Unlock Chain's. A Quick Sell of a selection takes one confirm.
15. **From the Vertical Slice** the Flip Phone replaces the stand and its screen (the stand is removed from the dock). The box, its rules and the order lines are unchanged: the phone's Jimmy and The Guy contacts call the same operations.

**Co-op**

16. **Host-run, per player.** The host runs every drop, take-back, order, cancel and collect and tells the guests the result. Box contents, order lines, waiting payouts and arrivals are all keyed by player; a player sees and acts only on their own. Two players may have the box open at once; the host handles one request at a time. If a guest leaves, all of theirs stays in the host's save until they rejoin.

**What this system never does** (Pillar 1): it never decides what may be bought (Strains' `can_buy` does, through Economy), never sets a price, and never changes what is unlocked; an arrival is not a log entry (Fishing Log rule 10 hears it as a story trigger only).

### States and Transitions

This system keeps no state machine of its own: it moves three kinds of record, each with a short life. All three live in the host's save (Save/Load, Interactions).

| Record | Starts | Ends |
|---|---|---|
| **Boxed catch** | Dropped (rule 2) | Sold into a payout (step 2, rule 5) or Returned to the stringer (rule 3) |
| **Order line** | Pending (rule 10 or 12) | Arrived (step 3, rule 6) or Cancelled and refunded (rule 11) |
| **Waiting payout, arrived item** | Waiting (steps 2 and 3) | Collected (rule 8) |

| From | To | Trigger |
|---|---|---|
| Boxed catch | Sold | The overnight's step 2, whatever its freshness (Economy prices it) |
| Boxed catch | Returned | The dropper takes it back with a free stringer slot (rule 3) |
| Pending order | Arrived | The overnight's step 3 (rule 6) |
| Pending order | Cancelled | The owner cancels before the overnight starts (rule 11) |
| Waiting | Collected | The owner presses Collect all (rule 8) |

The box's prompt has two readings, "Collect" and "Open" (rule 8), decided by whether the asking player has anything waiting; Interaction asks the owner `query(player)` (its rule 9). It is not usable during the overnight context.

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns the line between them |
|---|---|---|---|
| Day, Night & Sleep (Approved) | The step 2 and step 3 calls; `day_number` | Nothing; each step returns when its work is done, inside the overnight's budget | Day, Night & Sleep owns when; this system owns what the box does at each step |
| Economy (Approved) | Prices a box: `price_box` returns payouts (lines and totals) and sends `fish_sold`; `order_strain(player, strain, form, mg)` returns the price paid or a refusal; `add_cash`; Quick Sell, Appraise and price display for the stand-in screen | The box's catches in `seq` order with their droppers; refunds via `add_cash` | Economy owns every price, the wallet and who is credited; this system owns where the catch, the order and the cash wait |
| Inventory & Storage (Approved) | `remove_catch(player, slot)`; `return_catch(player, catch)` *(new, owed)*; `add_home(player, kind, amount)`; `add_gear(player, id)`; the stringer's catches for the drop list | The catch to its stringer slot; strains, food and beer home; gear owned | Inventory owns where a player's things are; this system owns the box and the order lines |
| Fishing Log & Unc (Approved) | — | `item_received(player, item)` at step 3 | The Log owns what a story needs; this system owns what arrives |
| Strains & Unlock Chain (Approved) | `catalogue`, `can_buy` (through Economy) for The Guy's tab | — | Strains owns what may be bought |
| Interaction (E) (Approved) | `query(player)`, `use(player)` for the Drop Box and the dock stand | The prompt text ("Open", "Collect", "Call") and usable | Interaction owns the target and the prompt; this system answers it |
| Save/Load (Approved) | — | A **Deliveries** world section: the box's catches, order lines, waiting payouts, arrivals and the `seq` counter, within a 100 KB budget (ADR-0008) | Save/Load owns the envelope; this system owns the section and its size: the first story measures the worst case, and an overrun is this system's to fix (for example by merging waiting payouts per player) |
| Hunger, Munchies & Drunk (Approved) | — | Nothing: a blackout leaves the box alone (rule 7) | Hunger owns the blackout |
| Shop (Jane) *(Alpha, not designed)* | Order lines of kind gear, food, beer, with `paid` | Cancels and refunds; arrivals | The shop owns stock and the sale |
| Pond & Area Travel *(Alpha, not designed)* | Which shack the player is in | The box's contents and orders, wherever the player is (provisional) | Travel owns areas; whether each shack has its own box is Open Question 1 |
| Flip Phone & FishMail, Home & Dock Menus *(not designed)*; HUD & Catch Banner (Designed 2026-11-23) | — | The same operations as the stand-in screen; a "waiting" signal for the box | The screens own how they look |
| Multiplayer *(Alpha, not designed)* | — | Host-run transactions; per-player views | Multiplayer owns replication |

## Formulas

*`systems-designer` and `economy-designer` lenses applied: every quantity worked at 0, minimum and maximum, and the loops and degenerate strategies checked. Their result is that this system defines no numeric rule.*

This system has no rate, curve, threshold or cost of its own, so there is no formula to author. Every number it handles is owned elsewhere: prices, payout and refund amounts are Economy's (its Formulas 1 to 6), the order step is Inventory & Storage's `gram_step_mg`, the day counter and the overnight's timing are Day, Night & Sleep's. What it must hold are five **conservation rules**, each tested in Acceptance Criteria:

1. **No cent is made or lost.** A waiting payout's total is the sum of its lines; the cash a player collects is the sum of their waiting totals plus the `paid` of any arrival refunded at Collect (rule 8); a refund, by cancel, refund line or stale arrival, is exactly the `paid` of the order it replaces. The one exception is Economy's `cash_max`, which holds a wallet at its cap (its edge cases).
2. **No gram is made or lost.** A delivered item is the strain, form and `mg` of the order line, unchanged.
3. **Every dropped catch ends in exactly one place:** a payout line (sold), the dropper's stringer (taken back), or still in the box (a catch Economy refused to price; Edge Cases).
4. **`seq` only rises**: a catch's drop number is greater than every number given before it, so Economy's drop-order pricing is well defined.
5. **No loop pays.** Dropping and taking back, or ordering and cancelling, returns every catch and every cent to where it started and costs nothing; neither can be repeated for gain. Money enters only at a payout (Economy) and leaves only at an order, so the faucets and sinks are all Economy's (its Formulas, Faucets and sinks).

## Edge Cases

*`systems-designer` not consulted for this section: Lean mode (its lens ran for Formulas). Review manually before production.*

**The box**

- **If a drop is confirmed with nothing selected**: nothing happens; the confirm is not offered with an empty selection.
- **If `remove_catch` fails for a selected catch** (a stale list in co-op, or the slot is already empty): that catch is skipped and no record is made; the rest of the selection proceeds, and the screen refreshes.
- **If a take-back is asked with the stringer full**: it is refused, nothing changes, and the screen says "Stringer full" (not an error colour; Pillar 2). For a selection larger than the free slots, catches return in `seq` order until the slots run out; the rest stay in the box and the screen says how many returned.
- **If a player tries to take back another player's catch**: the box does not offer it; a request that arrives anyway is refused by the host.
- **If the overnight starts while the box screen is open**: the screen closes with the context change (Day, Night & Sleep rule 8); an unconfirmed selection is dropped and nothing is half-done. A confirm pressed in the frame the overnight starts is discarded with all input of that frame.
- **If a fish is dropped during the midnight grace**: it counts as in the box at step 2 and is fresh (Day, Night & Sleep's edge case).
- **If the box is empty at step 2**: nothing happens and nothing is credited.
- **If Economy refuses to price a catch** (a rarity outside 0 to 4, its edge case): the catch stays in the box, unsold, with its `seq`; a debug build logs it; its dropper can take it back. It is tried again at the next overnight.
- **If Economy credits a catch to the host because the dropper's record is gone** (a guest removed by `guest_record_cap`, Co-op below; Economy's edge case): the sale line is stored in the host's waiting payout.

**Orders**

- **If an order cannot be paid or is not allowed**: Economy refuses, nothing is recorded, nothing is charged, and the screen says "Not enough cash" or "Locked" in Label Cream (never Warning red). A teased or locked strain is listed but cannot be ordered.
- **If a player orders a strain and form they already have a pending line for**: the line grows (`mg` and `paid` add), so there is one line per player, strain and form (rule 10).
- **If a cancel arrives after the overnight has started** (at any step, before or after step 3 has moved the line to arrived): it is refused ("Already on its way") and the line arrives as usual. The host runs one request at a time, so there is no tie.
- **If an order is placed during the midnight grace**: it is due tonight, like any order (rule 6).
- **If a pending order names a strain or item the data no longer has** (a patch): at step 3 it cannot arrive, so its `paid` is added to the player's waiting payout as one refund line instead (naming the order; paid at Collect with reason "refund", rule 8), and a debug build logs it. An arrival that goes stale between the overnight and the collect is refunded the same way at Collect (rule 8).
- **If a Jane gear line names gear the player already owns by Collect** (Alpha, provisional): `add_gear` changes nothing (Inventory & Storage AC-15), so the cash would be lost; Shop (Jane) must refuse to sell gear that is owned or already in a pending line, and its design must say so.
- **If a refund would take a wallet past `cash_max`**: Economy holds it at the cap (its edge case); the refund still completes.
- **If a player blacks out with orders pending**: nothing changes, the orders stay pending (rule 7).

**Collecting**

- **If there is nothing waiting**: the prompt reads "Open" and the Collect button is not offered.
- **If collecting would take cash past `cash_max`**: the wallet is held at the cap, the items are still delivered, and a debug build logs the cash lost.
- **If the game stops during a collect**: it is one host step and Save/Load writes between steps, so a save holds the wallet, the home stores and the box either all before or all after.
- **If a player never collects**: the payout and arrivals wait, however many nights pass (rule 9); no payout expires.
- **If a delivered strain would overfill the Cooler**: it never goes to the Cooler; deliveries go home, to the dresser, which has no limit (Inventory & Storage rule 13).

**Co-op**

- **If a guest leaves with things waiting**: everything of theirs stays in the host's save and is theirs to collect when they rejoin (Economy's edge case).
- **If a guest's record is removed by `guest_record_cap`** (Save/Load rule 18; it happens when another guest first joins, never inside the overnight) (owner decision 2026-11-23): their order lines, waiting payouts and arrivals are discarded with the record and a debug build logs them; their wallet went with the record, so nothing is owed. **Their boxed catches are not discarded**: they stay in the box with their dropper and `seq`, nobody can take them back, and at the next overnight Economy pays them to the host and sends `fish_sold` to the host (Economy's edge case and AC-19), so the sale lines are stored in the host's waiting payout (above). Provisional until Multiplayer is designed.
- **If two players drop or order in the same frame**: the host handles them one at a time; `seq` follows that order.
- **If two players collect at once**: each collect touches only that player's own wallet, stores and waiting records, so the order does not matter.

**Degenerate strategies checked**

- **Drop and take back, or order and cancel, over and over**: no gain and no cost (Formulas, rule 5); a catch only gets a later `seq`, which Economy's highest-first rule for Legendaries makes harmless.
- **Dropping a fish to dodge spoilage, then taking it back**: a taken-back fish is on the stringer at step 1 and spoils like any other; only what is in the box at that moment is safe.
- **Using the box as storage**: everything in it is sold at the next overnight, so it cannot hold fish over a night.
- **Ordering past what is worth having**: cash is the only limit on an order line, and the arrival goes to the unlimited dresser; a large order is a large bill, not an exploit.

## Dependencies

### What this system needs

| System | Type | What it uses | Without it |
|---|---|---|---|
| Day, Night & Sleep (Approved) | Hard | The step 2 and step 3 calls; `day_number` | The box never pays or delivers |
| Economy (Approved) | Hard | `price_box`, `order_strain`, `add_cash` (refunds and collects), prices for the stand-in screen | Nothing is sold or bought; the box only holds fish |
| Inventory & Storage (Approved) | Hard | `remove_catch`, `return_catch` *(owed)*, `add_home`, `add_gear`; the stringer for the drop list | Nothing can be dropped, taken back or delivered |
| Interaction (E) (Approved) | Hard | The box and the dock stand as interactables: `query`, `use`, the prompt | The player cannot open either |
| Strains & Unlock Chain (Approved) | Hard (The Guy's tab) | `catalogue` for the list; `can_buy` through Economy's `order_strain` | No strain can be ordered |
| Save/Load (Approved) | Hard | A world section for the box, order lines, waiting payouts, arrivals and `seq` | Nothing survives a quit |
| Shop (Jane) *(Alpha, not designed)* | Soft, provisional | Order lines of gear, food and beer | Only The Guy's orders exist |
| Pond & Area Travel *(Alpha, not designed)* | Soft, provisional | Which shack the player is in (Open Question 1) | One box in one shack |
| Multiplayer *(Alpha, not designed)* | Soft, provisional | Host authority and per-player views | Solo only |

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Day, Night & Sleep (Approved) | Hard (its Dependencies) | The box's payout and delivery at steps 2 and 3, and the box as the one place fish are safe |
| Economy (Approved) | Hard | Where a payout waits, who collects it, and the order lines it charges for |
| Inventory & Storage (Approved) | Hard | The box, which holds catches it has let go of; deliveries to the dresser and fridge |
| Fishing Log & Unc (Approved) | Event target, not a dependency | `item_received(player, item)` |
| Strains & Unlock Chain (Approved) | Soft | Where an order lands (its rule 8) |
| Shop (Jane), Flip Phone & FishMail, Home & Dock Menus *(not designed)* | Hard | The same operations as the stand-in screen: order, cancel, collect |
| HUD & Catch Banner (Designed 2026-11-23) | Soft | A "waiting" signal for the box |
| Save/Load (Approved) | Hard (its Interactions, provisional there) | The Deliveries world section |

### Not dependencies

Casting & Tangle, Bite Timing, Reel-in Needle, Shade Sweet Spots, Player Controller (the player only has to be on foot at the object, Interaction's rule), Chill Meter & Smoking, Hunger, Munchies & Drunk (a blackout touches nothing here, rule 7), Fish Database (a catch's facts pass through untouched), Gear & Item Database (through Inventory), Retro Rendering, Settings & Input. No gear, strain or box ever changes what is unlocked (Pillar 1).

### Circular contracts

- **Economy ↔ Deliveries & Drop Box**: this system hands Economy the box and calls `order_strain`; Economy hands back payouts and a price. Neither reads the other's internals; Economy never calls this system, it answers calls. The systems index's Circular Dependencies must list it (Economy's Dependencies already say so).
- **Day, Night & Sleep → Deliveries → Economy → (event) Fishing Log**: Day, Night & Sleep calls this system, which calls Economy, which sends `fish_sold` to the Log; nothing returns up the chain except step completion, so there is no loop.

### Edits owed to Approved GDDs (bidirectional check)

**All made 2026-11-23** (owner request), after those GDDs' approvals (Economy was then In Review, and was approved at its second review the same day); the others have not been re-reviewed. The list is kept as the record:

1. **Inventory & Storage.** Add `return_catch(player, catch)` (false and no change if the stringer is full, no bump) to its interfaces. Rule 13: deliveries are collected from the box, so `add_home` is called at Collect, not at the overnight; gear arrivals use `add_gear`. Its Deliveries row loses "not designed". Open Question 7 (co-op deliveries) is answered: the orderer's own stores (rule 13 here).
2. **Economy** (before its re-review). Rule 11: an order arrives in the box at step 3 and is collected, not delivered straight home with `add_home`; name `order_strain(player, strain, form, mg)` as the call, with `add_cash(player, paid, "refund")` for a cancel. Rule 8: name `price_box` and the `seq` input, and say it returns the recipient, the lines and the total. Its Deliveries rows lose "not designed".
3. **Interaction (E).** Add the dock stand to its interactable table ("Call", dock, Deliveries & Drop Box); the MVP frame sentence (rule 7) gains it as the sixth MVP object (the fourth on the dock); the Drop Box prompt reads "Open" or "Collect". Its Deliveries row loses "not designed".
4. **Day, Night & Sleep.** Rule 8 steps 2 and 3 name the calls into this system; its Deliveries rows lose "not designed".
5. **Save/Load.** One **Deliveries** world section (catches, order lines, waiting payouts, arrivals, `seq`), all keyed by player; its Inventory row's "a world section for The Drop Box" is Deliveries'. Open Question 1 is answered for the box and orders.
6. **Fishing Log & Unc.** The `item_received` row loses "provisional": sent at step 3 for each arrival (rule 6).
7. **Strains & Unlock Chain.** Its Deliveries row loses "not designed".
8. **Systems index.** Row 22 is Designed; Circular Dependencies adds Economy ↔ Deliveries.

Shop (Jane), Flip Phone & FishMail, Home & Dock Menus, HUD & Catch Banner, Pond & Area Travel and Multiplayer must list this system, with the interfaces above, when they are written.

## Visual/Audio Requirements

Optional for an Economy system; kept short. *`art-director` and `audio-director` not consulted: Lean mode.* The brief for them:

| Event | Visual | Audio |
|---|---|---|
| Something is waiting in the box (after waking) | A lit lamp or a raised flag on the Drop Box, readable from the bed; the prompt reads "Collect" | A soft one-note chime on waking, once |
| Dropping catches | The catches slide in and the lid shuts; the stringer empties | A wooden thunk, one per confirm, not per fish |
| Taking a catch back | The catch returns to the stringer list | A lighter thunk |
| Collect all | The payout list ticks through each fish, the cash counts up, the arrivals drop into the box's tray | A bigger "cha-ching" than a Quick Sell (Economy's table) and a rustle for the arrivals |
| Placing an order | The line appears in the pending list; the cash counts down | A phone tap and a short "text received" blip |
| Cancelling an order | The line leaves the list; the cash counts up | A softer register sound |
| A refusal ("Not enough cash", "Stringer full", "Locked") | The line in Label Cream, never Warning red (Pillar 2) | A soft "nope" (Economy's) |

The MVP stand on the dock is a greybox placeholder (a phone on a bait bucket, or a signpost with a phone), replaced by the Flip Phone in the Vertical Slice. No colour carries meaning alone: "waiting" is a lamp and a word, a spoiled fish a word or icon as well as a tint (Economy).

## Game Feel

**Targets**, judged in play, not tests:

- **The close of the day takes seconds.** Dropping a whole stringer is one confirm; ordering a strain is a few presses; collecting is one press. A player who knows what they want gets from the dock to bed in well under a minute.
- **The morning is a small reward.** Waking, seeing the lamp, opening the box and watching the night's fish tick through into cash should feel like checking the mail after a good night, about five seconds from wake-up to the cash counting up.
- **A mistake is never a loss.** A misdropped trophy comes back, a wrong order is refunded, and nothing waiting ever goes away (Pillar 2).
- **The box is the one safe place.** The player should feel the midnight race has an end, a door they can get to before the first warning (Day, Night & Sleep's 180 s).

**Playtest questions** (these go to the owner at the Godot prototype):

1. Is one "Collect all" press right, or does the player want to open each fish (a small reveal)?
2. Does anyone use take-back and cancel, or are they dead weight? Does either make the player careless?
3. Do players understand that an order arrives tonight, never tomorrow night, and that a fish must be in the box before they sleep?
4. Does having to walk from the dock stand to the shack's box make the evening routine feel long?

Feel targets are not acceptance criteria; the screens' timings go to the UX specs.

## UI Requirements

This system draws two MVP screens and publishes the data the later ones reuse. Prices, cash and refusals come from Economy; the catalogue from Strains & Unlock Chain.

| Screen | Opened from | Content |
|---|---|---|
| **The Drop Box** | The box in the shack ("Open" or "Collect") | **Drop** list: the stringer's catches (name, rarity, weight, spoiled mark, appraised mark), multi-select, one confirm; the box's own catches with a take-back; **Collect** view: each night's payout (fish, price; any refund line, marked as a refund), the total, the arrived items, one Collect all |
| **The stand, Jimmy tab** | The dock stand ("Call") | Economy's sell list (quick prices, appraisal, spoiled marks) and its one-confirm Quick Sell; cash |
| **The stand, The Guy tab** | The dock stand | The catalogue (locked and teased strains shown, not orderable), form, amount in `gram_step_mg` steps, price, total, Place order; the pending lines with Cancel |

- **Time keeps running while a screen is open** (Day, Night & Sleep rule 2; the brief for the phone), so a player in the box at midnight still drifts off; the screen closes with the overnight (Edge Cases). Which input context the screens use is Open Question 2.
- **Nothing is carried by colour alone**; refusals are in Label Cream, never red; prices and counts follow the UI scale (Settings & Input Formula 5).
- The screens are keyboard, mouse and gamepad operable (Settings & Input's `ui_*` actions); a long list scrolls without losing the selection.

> **📌 UX Flag — Deliveries & Drop Box**: This system has UI requirements. In Pre-Production, run `/ux-design` for the Drop Box screen and the dock stand's two tabs before writing epics.

## Cross-References

| Source | Section | What this doc takes from it | Where used |
|---|---|---|---|
| Game brief (`design/game-brief.md`) | The Drop Box; The Guy and Jane; Bed; the day loop; MVP frame | Drop fish in to sell overnight, collect cash with deliveries after sleeping; orders arrive after sleep; cash, the box and home stores survive a blackout; the MVP shack has the bed and the box only | Rules 2, 6 to 8, 10; Overview |
| Game concept (`design/gdd/game-concept.md`) | Pillars 1 and 2; MVP scope item 6 | Money never opens anything; being wrong is a detour; a stand-in order screen at the dock | Overview; rules 10, 11, 14 |
| Economy (`design/gdd/economy.md`) | Rules 3, 8, 11, 13, 15; Formulas 1 to 6; Edge Cases | The box is priced at step 2 in `seq` order with the dropper credited; a payout is lines and a total; orders are charged when placed; the wallet and `add_cash` | Rules 5, 8, 10, 11; Edge Cases |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rules 2, 6, 8; its edge cases; AC-12, AC-13, AC-22 | The overnight's steps 1 to 3, the midnight grace, the 3.3 s budget, time running in menus | Rules 4 to 7; AC-4, AC-20; UI |
| Inventory & Storage (`design/gdd/inventory-storage.md`) | Rules 3, 11, 13; Interactions; Open Question 7 | `remove_catch`, `add_home`, the dresser and fridge, only the box keeps a fish fresh, orderer's own stores | Rules 2, 3, 8, 13 |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`) | Rule 10; Interactions | `item_received(player, item)` when a strain arrives, the first one counts | Rule 6 |
| Strains & Unlock Chain (`design/gdd/strains-unlock-chain.md`) | Rule 8; `catalogue`, `can_buy` | An order arrives after the next sleep; money restocks, never unlocks | Rules 6, 10 |
| Interaction (E) (`design/gdd/interaction.md`) | Rules 9, 15; the MVP frame and interactable table | The owner answers `query` and `use`; shared objects are host-answered; the MVP object list | Rules 8, 14, 16; AC-17 |
| Save/Load (`design/gdd/save-load.md`) | Rules 9, 18; Interactions; Open Question 1 | A world section for the box; `guest_record_cap` | Interactions; Edge Cases; AC-18, AC-19 |
| Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`) | Rule 13 | A blackout leaves the box, cash and home stores alone | Rule 7; AC-8 |
| Cross-GDD review (`design/gdd/gdd-cross-review-2026-11-17.md`) | D-05, D-13 | The first warning covers the walk to the box; the dropper is paid | Overview; rule 5 |

## Acceptance Criteria

The `qa-lead` lens was applied: every core rule and conservation rule has a criterion, each edge case that could ship broken has its own, and cross-system criteria use fakes until the neighbour exists. Logic and Integration criteria are automated (`tests/unit/deliveries/`, `tests/integration/deliveries/`) with the Economy starting values; the UI criterion needs retained screenshots (`production/qa/evidence/`). Section D was not authored: this system defines no numeric rule, and the conservation rules (Formulas) are covered by AC-21. All amounts are cents, compared exactly.

- **AC-1** (Logic, rule 2) — **GIVEN** player P with a Common, a junk item and a Pumpkinseed on the stringer, **WHEN** P drops the Common and the junk in one confirm, **THEN** `remove_catch` was called twice, the stringer holds only the Pumpkinseed, the box holds two catches with dropper P and `seq` 1 and 2 in that order, and a later drop by Q is `seq` 3. **GIVEN** `remove_catch` fails for one selected catch, **THEN** no record is made for it and the others are recorded.
- **AC-2** (Logic, rule 3) — **GIVEN** P dropped a fresh appraised fish (`seq` 4) and the stringer has a free slot, **WHEN** P takes it back, **THEN** `return_catch` is called, the stringer holds it with the same facts and its appraised flag, and the box is empty. **GIVEN** a full stringer, **THEN** the take-back is refused, the box is unchanged and the screen says "Stringer full". **GIVEN** Q asks to take back P's catch, **THEN** it is refused.
- **AC-3** (Logic, rule 3) — **GIVEN** three catches of P in the box (`seq` 1, 2, 3) and two free stringer slots, **WHEN** P takes back the whole selection, **THEN** `seq` 1 and 2 return, `seq` 3 stays in the box, and the screen says two returned.
- **AC-4** (Integration, rule 4, Day, Night & Sleep) — **GIVEN** a fresh fish in the box and one on the stringer, **WHEN** the overnight's step 1 runs, **THEN** the stringer fish is spoiled and the boxed one is still fresh when step 2 hands it to Economy; and a fish dropped during the midnight grace is fresh at step 2.
- **AC-5** (Integration, rule 5, Economy) — **GIVEN** a box holding, in `seq` order, a fresh Common (wf 0) and a spoiled Rare dropped by A, and a fresh trophy Rare (wf 0.97) dropped by B, **WHEN** step 2 runs, **THEN** A's waiting payout has lines 200 and 600 (total 800), B's has one line 3,564, the box holds no catches, no wallet has changed, each line carries the day number, and each player's lines are in the order Economy returned them. **GIVEN** Economy returns a payout for the host because the dropper's record is gone, **THEN** it is stored under the host.
- **AC-6** (Logic, rule 5, Edge Cases) — **GIVEN** a boxed catch with a rarity of 7 and another valid catch, **WHEN** step 2 runs, **THEN** the valid one is paid, the bad one stays in the box with its `seq`, and its dropper can take it back. **GIVEN** an empty box, **THEN** step 2 changes nothing.
- **AC-7** (Integration, rule 6) — **GIVEN** P placed a 2,000 mg Reggie flower order at 06:30 and Q a 500 mg Reggie concentrate order during the midnight grace, **WHEN** step 3 runs, **THEN** each has an arrived item with the strain, form and `mg` of the line, no pending lines remain, and `item_received` was sent once for P's and once for Q's.
- **AC-8** (Integration, rule 7) — **GIVEN** a box with catches, a pending order line, a waiting payout and an arrived item, **WHEN** a blackout runs, **THEN** every one is unchanged.
- **AC-9** (Integration, rule 8) — **GIVEN** P has waiting payouts of 300 (day 3) and 500 (day 4), arrived 2,000 mg Reggie flower and 500 mg Reggie concentrate, and cash 100, **WHEN** P collects, **THEN** cash is 900, the dresser holds both strains (`add_home` called twice), P's waiting records are empty and Q's are unchanged. **GIVEN** nothing waiting, **THEN** the prompt reads "Open" and Collect is not offered; **GIVEN** something waiting, the prompt reads "Collect".
- **AC-10** (Logic, rule 8 and Edge Cases) — **GIVEN** P has a waiting sale total of 300, a refund line of 1,000 and two arrivals, the second naming a strain the data no longer has (`paid` 500), and cash 0, **WHEN** P collects, **THEN** the first arrival is delivered, the second is not, `add_cash` was called with 300 and reason "payout" and with 1,500 and reason "refund", cash is 1,800, and P's waiting records are empty. **GIVEN** a wallet at `cash_max` − 100 and a waiting total of 500, **THEN** cash is `cash_max`, the items are delivered and the waiting records are cleared.
- **AC-11** (Logic, rule 9) — **GIVEN** P did not collect on two mornings, **THEN** the second payout's lines are added to the first, each tagged with its day, and nothing has expired.
- **AC-12** (Integration, rule 10, Economy and Strains & Unlock Chain) — **GIVEN** a fake Economy that accepts, **WHEN** P orders 1,000 mg Reggie flower (price paid 1,000) and then 500 mg more (paid 500), **THEN** P has one line with `mg` 1,500 and `paid` 1,500. **GIVEN** Economy refuses (not enough cash, or `can_buy` false), **THEN** no line is recorded and nothing is charged.
- **AC-13** (Logic, rule 11) — **GIVEN** a line with `paid` 1,500 and cash 0, **WHEN** P cancels it before the overnight, **THEN** cash is 1,500 with reason "refund" and the line is gone. **GIVEN** the cancel arrives after the overnight has started, once during step 1 and once after step 3, **THEN** each is refused ("Already on its way"), no cash changes, and the line arrives at step 3.
- **AC-14** (Integration, rules 12 and 13) — **GIVEN** a fake Shop that places a gear line and a food line for P (provisional until Shop (Jane) is designed), **WHEN** the overnight and P's collect run, **THEN** the gear goes to `add_gear`, the food to `add_home`, and Q sees neither.
- **AC-15** (Integration, rule 16) — **GIVEN** players P and Q each with a waiting payout, an arrival and an order line, **WHEN** P's view is requested, **THEN** only P's are listed; **WHEN** P asks to cancel Q's line, **THEN** the host refuses; **WHEN** both collect in the same frame, **THEN** each wallet and each store changes only by that player's own totals.
- **AC-16** (Integration, rule 14, Economy) — **GIVEN** the stand's Jimmy tab with three catches selected, **WHEN** the player confirms once, **THEN** Economy's Quick Sell ran for each (Economy AC-7's totals) and exactly one confirm was needed.
- **AC-17** (Integration, Interaction) — **GIVEN** the MVP home and dock scenes, **THEN** the Drop Box is an interactable with "Open" or "Collect" and the stand is one with "Call", usable on foot only and not during the overnight context.
- **AC-18** (Integration, Save/Load) — **GIVEN** a box with catches, two order lines, a waiting payout, an arrival and `seq` 7, **WHEN** saved and loaded, **THEN** all are identical, and the next drop gets `seq` 8.
- **AC-19** (Logic, Edge Cases) — **GIVEN** a pending order that names a strain the data no longer has, **WHEN** step 3 runs, **THEN** its `paid` is added to the owner's waiting payout as one refund line and nothing arrives. **GIVEN** a guest G with a boxed catch, an order line, a waiting payout and an arrival, **WHEN** G's record is removed by `guest_record_cap`, **THEN** G's order line, waiting payout and arrival are discarded and logged in a debug build, the boxed catch stays in the box with its `seq`, and at the next step 2 its sale line is stored in the host's waiting payout (Economy AC-19).
- **AC-20** (Check, Day, Night & Sleep) — **GIVEN** 200 boxed catches and 50 order lines with fake neighbours that answer at once, **WHEN** steps 2 and 3 run, **THEN** this system's share is no more than 250 ms, inside the overnight's 3.3 s budget (Day, Night & Sleep AC-22). The 250 ms is a starting value to tune.
- **AC-21** (Logic, Formulas) — **GIVEN** a scripted day of drops, take-backs, orders, cancels, one overnight and collects, **THEN** after every call: for each player, wallet plus waiting cash plus the `paid` of pending lines and of arrived items is unchanged by drops, take-backs, orders, cancels and step 3, rises at step 2 by exactly that player's payout total, falls at a collect by exactly the `paid` of the items delivered, and otherwise falls only by cash held back at `cash_max`; each dropped catch is in exactly one place, delivered `mg` equals ordered `mg`, and `seq` has risen strictly.
- **AC-22** (UI, rules 2, 3, 8, 14) — **GIVEN** the MVP scenes, **THEN** retained screenshots show: the drop list with a selection; the box with a waiting payout (each fish, its price, the total) and arrived items; "Stringer full"; the dock stand's Jimmy tab with quick prices; The Guy's tab with the catalogue, a pending line and "Not enough cash"; a refund. *Waits on the UX specs for the box and the stand.*

**Gaps found by the `qa-lead` lens:** rule 15 (the Flip Phone replacing the stand) has no criterion until the Vertical Slice; Shop (Jane), Pond & Area Travel and Multiplayer behaviour (per-area boxes, a guest rejoining) is tested only with fakes; whether the morning routine feels like checking the mail, and whether Collect all is one press too few or too many, are playtest questions (Game Feel), not criteria; there is no project performance budget, so AC-20's 250 ms is a stated starting value.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **One box per save, or one per shack?** Each area has its own shack (brief). Rule 1 makes one logical box per save, shown in every shack, so fish dropped in one area and orders placed there are paid and delivered wherever the player is. Is that right, or does each shack keep its own box and a player must be home to collect? | Owner; Pond & Area Travel | Alpha |
| 2 | **Which input context do the box and stand screens use?** Treated as time-keeps-running menus (like the phone). Settings & Input and Home & Dock Menus must say whether they sit in Gameplay or Phone. | Settings & Input; Home & Dock Menus | Vertical Slice |
| 3 | **Jane's lead time.** Jane's orders use the same overnight (rule 12). Does a heavy item (a kayak) take longer, or arrive the same night? | Owner; Shop (Jane) | Alpha |
| 4 | **A "waiting" signal outside the shack.** The lamp is in the shack; should the HUD or phone show "something is waiting" from anywhere? | HUD & Catch Banner; Flip Phone & FishMail | Vertical Slice |
| 5 | **What the stand is and where it stands.** A phone on a bait bucket, a signpost, a burner phone on the dock rail: art and level layout. | Art director; level design | MVP greybox |
| 6 | **Should a very old waiting payout ever expire?** Rule 9 says never. If playtest shows uncollected payouts piling up with nothing to buy, is a gentle reminder enough? | Owner | First Godot playtest |
| 7 | ~~**A guest whose record is removed** loses everything waiting (Edge Cases). Is a one-night grace, or paying it to the host, kinder?~~ **Answered 2026-11-23 (design review):** their boxed catches stay and are paid to the host at the next overnight (Economy's edge case); orders, waiting payouts and arrivals go with the record. Multiplayer may revisit a grace. | Owner; Multiplayer | Closed |
