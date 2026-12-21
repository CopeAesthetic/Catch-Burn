# Home & Dock Menus

> **Status**: Approved — `/design-review` 2026-12-19 re-review (lean, fresh session): APPROVED, 0 blocking; reconfirmed 2026-12-20 (lean, document unchanged), and all seven of its recommendations applied the same day (owner decisions 2026-12-20: a blackout's wake is not a new day for the usual; a co-op Map Go records each moved player's usual) (Hunger rule 3's owed edit, the co-op fridge's host calls, the Pack report's empty list, the index's design-order line). First review 2026-12-18: NEEDS REVISION (2 blocking, 10 recommended), revised 2026-12-19. Interfaces to Pond & Area Travel, Cosmetics and Multiplayer stay provisional (`design/gdd/reviews/home-dock-menus-review-log.md`)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-12-19
> **Last Verified**: 2026-12-18
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Home & Dock Menus draws the six screens a player opens with E at home: Smoke & Tackle (the Tackle Box), Stash (the Cooler, with a one-press Pack of "the usual"), The Drop Box, the fridge, the dresser and the shack Map. It owns no item, price or rule. It shows what Inventory & Storage, Deliveries & Drop Box, Hunger, Munchies & Drunk and Pond & Area Travel hold, and passes the player's choices to them one press at a time while the clock keeps running. It exists so the evening drop and the morning pack take seconds, and so the Vertical Slice's shack has its fridge, dresser and Map.

> **Quick reference** — Layer: `Presentation` · Priority: `Vertical Slice` · Key deps: `Inventory & Storage; Deliveries & Drop Box; Interaction (E); Settings & Input; Hunger, Munchies & Drunk (provisional: Pond & Area Travel; Cosmetics; Multiplayer)`

## Overview

Home & Dock Menus is the set of screens a player opens with **E** at the shack and on the dock:

- **Smoke & Tackle** at the Tackle Box: equip the rod, line, lure, smoking item and mask.
- **Stash** at the Cooler: move weed from the dresser and food from the fridge into the Cooler and back, with a one-press **Pack**.
- **The Drop Box**: drop catches to sell overnight, take them back, and collect the night's cash and deliveries.
- **The fridge**: eat, and drink beer.
- **The dresser**: the weed kept at home, and cosmetics later.
- **The Map**: the area's four ponds. It is look-only in the Vertical Slice; travel arrives at Alpha.

It draws them all in one chunky early-2000s look, in one input context, with the clock still running. It owns no item, price, rule or container:

- Inventory & Storage owns what a player holds and every move between containers.
- Deliveries & Drop Box owns the box and its orders.
- Hunger, Munchies & Drunk owns eating and drinking.
- Pond & Area Travel owns what the Map unlocks and where it goes.
- Economy owns every price.

This system shows their state and passes the player's choices on to them.

The player meets it twice a day. In the evening they drop the catch, eat, maybe crack a beer and go to bed. In the morning they collect, pack the Cooler, check the Tackle Box and push off. Each visit should take seconds, never minutes. It serves Pillar 2: every choice is one press, nearly all can be undone in the same screen (eating, drinking, Collect all, a gift and a Map Buy are the deliberate exceptions), and nothing here loses the player anything without a deliberate press. It serves Pillar 4 with chunky, readable plates instead of a modern inventory grid. It serves Pillar 5 because every screen is the player's own, so a friend in a menu never blocks anyone.

From the Vertical Slice on, it replaces the plain MVP menus that Inventory & Storage and Deliveries & Drop Box draw. It does not replace the dock stand: the Flip Phone retires that. The Computer (FishMail) belongs to Flip Phone & FishMail, and the bed has no screen (Day, Night & Sleep). Without this system the slice would have no fridge, dresser or Map at home, and a Drop Box that can only drop the whole stringer.

## Detailed Design

*`game-designer`, `ux-designer`, `ui-programmer`, `art-director` and `technical-artist` not consulted for this section — Lean mode. Review manually before production.*

Owner decisions of 2026-12-18 are marked "owner decision". The defaults marked "default" were proposed in this session and approved with the section by the owner on 2026-12-18.

### Core Rules

**Opening and closing**

1. **The objects.** Every area's shack and dock has the same set (brief: "the same interactables"), and the screens are the same in every area.

   | Object | Where | Screen | Who answers `query` / `use` |
   |---|---|---|---|
   | Tackle Box | Dock | Smoke & Tackle | This system, from the Vertical Slice (Inventory & Storage at the MVP, its rule 14) |
   | Cooler | Dock | Stash | This system, from the Vertical Slice (Inventory & Storage at the MVP) |
   | The Drop Box | Shack | The Drop Box | Deliveries & Drop Box answers "Open" or "Collect" (its rule 8); its `use` asks this system to open the screen |
   | Fridge | Shack | Fridge | This system |
   | Dresser | Shack | Dresser | This system |
   | Map | Shack | The Map | Vertical Slice: this system, as a look-only stand-in. From Alpha: Pond & Area Travel answers, and its `use` asks this system to open the screen |

   Where this system answers, `query` is always usable with no `text`, so the prompt shows the row's verb (Interaction rules 6 and 7). Interaction already limits these objects to the Gameplay context and the On foot state (its rules 3 and 5). **This system draws all six screens** (owner decision): the owners keep their rules and operations, and the screens only call them.

2. **One screen per player at a time.** Opening a screen enters Settings & Input's **Dock Menu** context, shows the screen and focuses its first item (ADR-0011 `ScreenBase`). While it is open the character stands idle, and the clock and every meter keep running (Inventory & Storage rule 15). **The HUD stays drawn underneath** (default), so "Getting late" and the meters stay readable while time runs.

3. **Closing.** `menu` or `ui_cancel` goes back one page, and closes the screen from its first page (Settings & Input rule 19). Every first page also has a **Close** item for the mouse. Closing returns to Gameplay, and Interaction's `use_lockout_s` stops the screen reopening by accident. A **forced exit** closes the screen: the overnight, a scene load, or a blackout's wake (Settings & Input rule 20; the blackout's wake joins its list through owed edit 4). Every action already done is kept, and an unconfirmed selection is dropped.

4. **Everything happens on the press.** Each choice is sent to its owner at once, and the screen redraws from the owner's answer. Nothing waits until the screen closes, and there is no confirmation dialog, except one confirm for a multi-select (a drop, a take-back) and any confirm an owner requires (Pond & Area Travel's Buy, rule 22). Every move has its inverse in the same screen: equip and unequip, Cooler in and out, drop and take back. The only one-way actions are eating, drinking, Collect all, a Give (rule 24) and a Map Buy (rule 22), and each is a single, deliberate press (Interaction rule 10; Pillar 2).

5. **The screen keeps no copy of its own.** It reads its owners' state when it opens and redraws on their change signals (`stash_changed`, `catch_kept` / `catch_let_go`, `cash_changed`, the box's waiting change, `drank`, the loadout). A co-op host's answer, or a friend's action, shows without reopening.

6. **Refusals.** An owner's refusal ("No room in the Cooler", "Stringer full", "Not enough cash") shows on the screen's message line in Label Cream, with a soft blip. The screen stays open, nothing changes, and nothing is ever red or shaking.

7. **Header.** Every screen shows its title and the cash. Smoke & Tackle, Stash and The Drop Box also show the stringer count ("4/5"), as the pre-alpha header does.

**Smoke & Tackle (the Tackle Box)**

8. **Front page.** The five slots in order: rod, line, lure, smoking item, mask. Each shows the equipped item's card (Gear & Item Database's card lines: name, rarity colour and word, modifier lines, flags) or "None". Below them, read-only, are the three ladders (Cooler, stringer, kayak) with the best owned step, marked "always your best" (Inventory & Storage rule 9).

9. **A slot's list.** Choosing a slot lists every owned item of that kind, with the equipped one marked and a "None" choice (not for the rod). Choosing an item equips it at once (Inventory & Storage rule 8) and returns to the front page. In the Vertical Slice only the starting kit is owned (Jane arrives at Alpha), but the list is built to scroll through the full catalogue.

10. **Flags are shown, never enforced here.** A flag such as "needs concentrate" is printed on the card; whether a hit happens is Chill Meter & Smoking's call.

**Stash (the Cooler)**

11. **Two panes.** **Home** lists the dresser's strains by strain and form (grams to two decimals) and the fridge's food by count; beer is not listed (it is fridge only). **Cooler** shows the slots used against capacity ("3/4") and each stack. The player picks a kind in either pane, then **Step** (`gram_step_mg` for grams, 1 for food) or **All**; the pane it was picked in sets the direction. Each choice is one Inventory & Storage move (its rule 6, Formula 4), and a partial fit says what moved.

12. **Pack** (owner decision). One press at the top of Stash fills the Cooler from home toward **the usual** (Formula 1). It reports one line, built as Formula 1's **Pack report** says ("Packed 7 g Reggie, 3 Cheese Puffs. No room for Home Grown.", "Already packed", "No room in the Cooler" or "Nothing at home to pack"). Each kind is one Inventory & Storage move, so its room rules apply unchanged.

13. **The usual.** At the **day's first push-off** (owner decision 2026-12-19), this system records what the player's Cooler holds, as an ordered list of kind and amount in slot order, unless the Cooler is empty. A push-off is Player Controller entering Boarding at the berth, or, from Alpha, the departure of a Map Go trip (Pond & Area Travel rule 8, provisional), for every player it moves, each recording their own usual from their own Cooler if it is their day's first push-off (owner decision 2026-12-20). "The day's first" means the first push-off with a non-empty Cooler since the last `day_started` or the game was loaded (a blackout's wake does not start a new day; owner decision 2026-12-20); later push-offs that day leave the usual alone, so coming home mid-day to drop fish never shrinks tomorrow's Pack. **The usual is not saved** (default): after a Repack or a load, Pack uses the fallback (Formula 1) until the next first push-off.

**The Drop Box**

14. **Three tabs**: **Collect** (shown only while something is waiting), **Drop** and **In the box**. The screen opens on Collect when something is waiting, otherwise on Drop.

15. **Collect.** Deliveries & Drop Box's waiting payout, night by night: each catch's name, rarity and price, and refund lines marked "Refund"; then the total and the arrived items, and one **Collect all** (Deliveries rule 8). After a collect the tab goes away and focus moves to Drop.

16. **Drop.** The stringer's catches in landing order, each with its name, rarity, weight, spoiled and appraised marks, and its prices as Economy shows them on a sell screen (owner decision 2026-12-19): the **quick price** for every catch, plus "**Drop Box: $X**" for a fresh, appraised fish (Economy rules 9 and 10; the same as Jimmy on the Flip Phone). An unappraised fish's full price is never shown here, because Appraise is how it is revealed. The player toggles catches (or **Select all**), then confirms once with **Drop (N)** (Deliveries rule 2). A footer says Quick Sell is on the phone.

17. **In the box.** This player's own boxed catches, with **Take back** for one or for a selection; "Stringer full" refuses it (Deliveries rule 3). Below, **read-only** (default): this player's pending orders, "Arriving tonight"; cancelling stays on the phone. No player sees another player's catches or orders (Deliveries rule 16).

**Fridge**

18. **Eat and drink only** (owner decision). The fridge lists its food (name, count, Gear's effect line), the Cooler's food marked "Cooler", and the beer by count, with Hunger or Munchies and Drunk shown as on the HUD. Each food line shows its Hunger and Munchies amounts; the focused food previews the bar after eating, and the beer line shows Drunk's pip count (Hunger, Munchies & Drunk UI Requirements, through its reads; owed edit 6). **Eat** calls Hunger, Munchies & Drunk's `eat(player, food, source)` with no `eat_gap_s` (its rule 11); **Drink** calls `drink(player)` (its rule 12). Each is one press. A drink from this screen is accepted in the Dock Menu context: Hunger, Munchies & Drunk rule 12's gate becomes "the Gameplay or Dock Menu context is live and no overnight handover has begun" (owed edit 6; owner decision 2026-12-19). Nothing moves into the Cooler from here: loading the Cooler stays a dock job (Inventory & Storage rule 6).

19. **The last beer.** While one more beer would black the player out (Hunger, Munchies & Drunk rule 13), the Drink line carries a warning quip (the writer's words) and still asks for no confirm (default): the blackout is the comic setback Pillar 2 chooses. The blackout's wake is a forced exit, so the fridge closes.

**Dresser**

20. **Weed at home, and later the Wardrobe.** In the Vertical Slice, a read-only list of the weed at home by strain, tier, form and grams, highest tier first, with the footer "Pack it at the Cooler on the dock". When Cosmetics ships (Full Vision, with an alpha stretch slice), the dresser gains a **Wardrobe** tab. Cosmetics supplies its contents (earned rewards, NEW marks, current choices) and the rule that the decor tab is read-only for a guest (Cosmetics rules 11 and 12, provisional). Cosmetics are not in Inventory & Storage's dresser container: the dresser object is only where the Wardrobe opens.

**The Map**

21. **The four ponds.** The area's four ponds as pictures in the area's order, each in one of Pond & Area Travel's states (its rule 7, provisional): **Here** ("You're here", no button), **Pinned** (owned: picture, pun name, **Go**), **For sale** (picture, price tag, **Buy**; the price dimmed when the player cannot afford it) or **Locked** (an empty pin hole, the pun name and Travel's condition line). In the Vertical Slice it is **look-only** (owner decision): Lil' Puffin' Pond is Here, and the other three are Locked, shown with their names only (no condition line, since no Travel system supplies one yet) and no button.

22. **From Alpha** (provisional; Pond & Area Travel owns every rule). **Buy** asks Travel to buy that pond's picture, with the price and any refusal from Travel and Economy. **Go** asks Travel to travel there, which starts Scene Flow & Loading's push-off and load (a forced exit). Buy has one confirm step and Go has none (Pond & Area Travel, provisional). A Buy spends cash and is one of rule 4's one-way actions. The screen adds no rule of its own.

**Co-op**

23. **Every screen is per player.** Smoke & Tackle, Stash, the fridge and the dresser are answered on the player's own machine (opening the screen: `query` / `use`). A guest's Eat and Drink at the fridge are sent to the host, which runs `take_food`, `eat`, `drink` and any blackout (Multiplayer rule 16), and the screen redraws from the host's answer (rule 5). The Drop Box and the Map are answered by the host (Interaction rule 15). Two players may have the same object's screen open at once. A host result redraws the screen (rule 5), and nothing one player does locks another (Pillar 5).

24. **Give, in Stash** (Alpha, co-op only; owner decisions 2026-12-18 and 2026-12-19; provisional on Multiplayer rule 19). Beside each Cooler stack, Stash offers **Give** to each friend in the session: food one item a press, weed `give_weed_mg` a press, or what is left if less. Multiplayer checks each press against `give_range_m`, so a friend on the dock or in a kayak at the berth can receive; one beyond it is refused with "[name]'s too far". The gift goes straight into the friend's Cooler, and Multiplayer's refusals ("[name]'s too far", "[name]'s Cooler is full", "[name] hasn't earned that one") show on the message line (rule 6). Stash opens only on the dock, so the giver is always on the dock: on the water, sharing is the joint pass (Multiplayer rule 18). Solo, Give is not shown.

**Replacing the pre-alpha screens**

The pre-alpha build (`src/deliveries_drop_box/dock_screen.gd`, `src/hud_catch_banner/menu_screen.gd`; screenshots `10_dock_payphone` and `11_drop_box` in `production/qa/evidence/prealpha-2026-12-16/`) has rough versions of two of these screens. What to keep and what to change:

| Keep | Change |
|---|---|
| The plate look: a dark panel and a cream title. Not the gold border or gold title: gold stays Legendary (art bible §4), so the plate becomes a dark Plate with a thick outline and a Label Cream title (Visual/Audio Requirements) | `MenuScreen` becomes a `ScreenBase` (ADR-0011): dual focus, and colours and sizes come from the project Theme, not code |
| The header line "Cash · Stringer" | The highlight's "> " text prefix becomes the Theme's focus stylebox |
| A vertical list moved by `ui_*` with mouse hover; disabled items stay listed | Dropping the whole stringer becomes a per-catch multi-select with each catch's quick price, and its Drop Box price once appraised |
| Close as the last item; a redraw on `cash_changed` | Collect gets its own page with each fish's line (the pre-alpha folds it into the body text); take-back and In the box are added |
| The Dock Menu context and `UILayers.SCREENS` | The Cooler's one-press "pack everything" becomes Stash's two panes and Pack (Formula 1); the fridge's "eat one" becomes the Fridge screen |
| — | The Dock Payphone stays Deliveries & Drop Box's until the Flip Phone retires it; it is not this system's |

### States and Transitions

One state per player, local to their machine:

| State | Entered by | → Next |
|---|---|---|
| **Closed** | Start; a close; a forced exit | → Open(screen) on `use` of its object |
| **Open(screen, page)** | `use`; within a screen, choosing a slot or a tab | → the previous page on `menu` / `ui_cancel`; → Closed from the first page or on Close; → Closed on a forced exit, keeping everything already done |

Pages: Smoke & Tackle has two (the slots, then a slot's list); The Drop Box has its tabs; Stash, the fridge, the dresser and the Map have one each.

### Interactions with Other Systems

| System | Comes in | Goes out | Owner of the interface |
|---|---|---|---|
| Inventory & Storage (Approved) | Containers, capacities, the loadout; `stash_changed`, `catch_kept` / `catch_let_go` | Equip; Stash moves (step, All, and Pack's moves) | Inventory owns contents and every move |
| Deliveries & Drop Box (Approved) | Its `use` on the box; boxed catches, waiting payouts, arrivals, order lines; the waiting signal | Drop, take back, Collect all | Deliveries owns the box |
| Hunger, Munchies & Drunk (Approved) | The meters; each food's amounts and the meter after eating it; whether one more beer blacks out; `drank` | `eat(player, food, source)`, `drink(player)` | Hunger owns the effect |
| Economy (Approved) | Cash and `cash_changed`; each catch's sell-screen prices: the quick price, and the full price for a fresh appraised fish (a read, owed) | — | Economy owns every price |
| Gear & Item Database (Approved) | Item card lines, slot kinds, flags | — | Gear owns items |
| Strains & Unlock Chain, Fish Database & Spawn Tables (Approved) | Display names, tiers, rarities | — | Those systems |
| Interaction (E) (Approved) | `use` | `query` answers for the Tackle Box, Cooler, fridge and dresser, and the Map in the Vertical Slice | Interaction owns the prompt |
| Settings & Input (Approved) | `ui_*`, `menu`; forced exits | A Dock Menu context request | Settings & Input owns contexts |
| Player Controller (Approved) | Entering Boarding at the berth (the push-off; the usual is recorded at the day's first) | — | Player Controller owns the state |
| Pond & Area Travel *(Alpha, being designed)* | Pond states (Here, Pinned, For sale, Locked), pictures and prices; its `use` on the Map | Buy and Go requests | Travel owns the rules |
| Cosmetics *(Full Vision, being designed)* | The Wardrobe's contents and the guest read-only decor rule | The player opening the dresser | Cosmetics owns the wardrobe; this system the layout |
| HUD & Catch Banner (Approved) | — | Stays drawn under the Dock Menu (owed) | The HUD |
| Audio (Approved) | — | UI click, move, refusal and Collect events | Audio owns the sounds |
| Multiplayer *(Alpha, being designed)* | Host answers for the box and the Map; the session's friends; Give's range check and refusals | Per-player requests; Give (rule 24) | Multiplayer owns replication and the gift rule |

## Formulas

*`systems-designer` lens applied in this session (boundaries at minimum, maximum and 0; feedback loops). This system defines one numeric rule, Pack; every capacity, cap and step it uses is Inventory & Storage's.*

### Formula 1: Pack

The pack formula is defined as:

`moved(k) = min( max(0, target(k) − cooler(k)), home(k), room(k) )`, for each kind `k` in `pack_list`, in order

Each `k` is one Inventory & Storage move (its Formula 4), so `room(k)` is that formula's room, recomputed after the kinds before `k` have moved.

`pack_list` is **the usual** (rule 13) if it holds anything, otherwise **the fallback**:

- **The usual:** each kind's total over its Cooler stacks at the day's first push-off (rule 13), in the order of the slot where the kind first appears. `target(k)` is that total. It is exactly what the player took out that morning (owner decisions 2026-12-18 and 2026-12-19), and Stash prints it beside the button ("Pack the usual: 7 g Reggie, 4 Cheese Puffs") so a thin usual can be seen and fixed with a manual move.
- **The fallback:** a strain, then a food, alternating until both lists run out. Strains are each strain-and-form at home, highest tier first, then catalogue order. Foods are each food at home, most held first, then catalogue order. Each fallback kind has `target(k) = stack_cap(k)`, one full stack. Alternating keeps a fallback Pack from filling every slot with weed and leaving no room for food (a boundary found at this design).

**Variables:**

| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `k` | kind | a strain-and-form, or a food (never beer) | calculated | One entry of `pack_list` |
| `target(k)` | int (mg, or a count for food) | 1 to the Cooler's total room for `k` | calculated (the usual, or `stack_cap(k)` in the fallback) | How much of `k` Pack aims to have in the Cooler |
| `cooler(k)` | int | ≥ 0 | Inventory & Storage | What the Cooler holds of `k` now, over all its stacks |
| `home(k)` | int | ≥ 0 | Inventory & Storage | What the dresser (strains) or the fridge (food) holds of `k` |
| `room(k)` | int | ≥ 0 | Inventory & Storage Formula 4 | Room for `k` in the Cooler at this step |
| `stack_cap(k)` | int | flower 7,000 mg; concentrate 2,000 mg; food 5 (Inventory & Storage Formula 3 starting values) | Inventory & Storage data | One full stack of `k` |
| `moved(k)` | int | 0 to `target(k)` | calculated | What this step moves into the Cooler |

**Output Range:** each `moved(k)` is 0 to `target(k)`. Pack only ever adds to the Cooler. A kind already at or above its target moves 0 (the `max(0, …)`), so Pack never sends anything home and never touches a kind that is not in `pack_list`. A kind with `home(k)` = 0 or `room(k)` = 0 moves 0, and the kinds after it still run: Pack never stops at the first refusal. `target(k)` is never 0, because a kind with nothing in it is not recorded in the usual. Pack asks for `moved(k)` exactly, which for grams need not be a multiple of `gram_step_mg` (5,750 mg in the example below); Inventory & Storage Formula 4's `asked` widens to allow any whole milligram for Pack (owed edit 1).

**Pack report.** Let `want(k) = max(0, target(k) − cooler(k))`. A kind is **short** when `moved(k) < want(k)`: **room-short** when `room(k) < min(want(k), home(k))`, otherwise **home-short**. The one line is chosen in this order, and the first that applies wins:

1. `pack_list` is non-empty and every `want(k)` is 0 → "Already packed".
2. `home(k)` is 0 for every kind in `pack_list` (or `pack_list` is empty) → "Nothing at home to pack".
3. Nothing moved and every kind with a want is room-short → "No room in the Cooler".
4. Otherwise, in this order: "Packed [amount kind, …]." for the kinds that moved; "No room for [kind, …]." for room-short kinds; "No [kind] at home." for home-short kinds with `home(k)` 0; "Not enough [kind] at home." for home-short kinds with some at home. Grams print to two decimals without trailing zeros ("5.75 g").

**Example (the usual):** a Lunchbox (4 slots). At push-off the Cooler held Reggie flower 7,000 mg, Home Grown flower 3,000 mg and 4 Cheese Puffs. Back at the dock it holds Reggie 1,250 mg and 1 Cheese Puff; the dresser has Reggie 20,000 mg and no Home Grown, and the fridge has 6 Cheese Puffs.

- Reggie: want 7,000 − 1,250 = 5,750; home 20,000; room (7,000 − 1,250) + 2 × 7,000 = 19,750; moves **5,750**.
- Home Grown: home 0; moves **0**.
- Cheese Puffs: want 3; home 6; room (5 − 1) + 2 × 5 = 14; moves **3**.

The screen says "Packed 5.75 g Reggie, 3 Cheese Puffs. No Home Grown at home."

**Example (the fallback, after a Repack):** an empty Lunchbox. The dresser holds Reggie 4,000 mg and Home Grown 2,000 mg; the fridge holds 2 each of Sunflower Seeds, Cheese Puffs and Gummy Worms. The order is Home Grown (moves 2,000), the first food in catalogue order (2), Reggie (4,000), the second food (2). All four slots are full, and the third food finds no room.

**Feedback loop:** none. Pack shortens the trip; it changes no amount, price or capacity.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**Opening, closing and time**

- **If the overnight, a scene load or a blackout's wake starts while a screen is open**: the screen closes (Settings & Input rule 20, with the blackout's wake added by owed edit 4). Every action already done is kept, an unconfirmed selection is dropped, and a press in that frame is discarded with all input of the frame (Deliveries & Drop Box Edge Cases).
- **If midnight comes while a Drop selection is still unconfirmed**: it is dropped, and those fish stay on the stringer and spoil (Day, Night & Sleep rule 8). This is why the HUD stays drawn and "Getting late" shows over the menu (rule 2).
- **If the solo game pauses with a screen open** (the window loses focus, or the gamepad disconnects; Settings & Input Edge Cases): the screen stays open and usable; the clock and the meters freeze with game time, the screen's own motion keeps running, and it resumes where it was.
- **If `phone` is pressed in a screen**: nothing happens; `phone` is not live in the Dock Menu context. `menu` goes back or closes (rule 3).
- **If the owner refuses a `use`** (a stale co-op answer): the screen does not open, and Interaction shows the dimmed prompt (Interaction Edge Cases).

**Smoke & Tackle**

- **If a slot's kind has no owned item** (in the Vertical Slice: line, lure and mask): the list shows only "None" and the line "Nothing yet" (from Alpha, "Jane sells these").
- **If a save holds a retired gear id in a slot**: the slot shows what Inventory & Storage loaded. A retired rod falls back to Grandpa's Cane Pole; any other slot reads "None". The retired item is listed as "Unknown item" and cannot be equipped (Inventory & Storage Edge Cases).
- **If the smoking item is changed or emptied while the Chill Meter is running**: allowed. What it means for the next hit is Chill Meter & Smoking's (Inventory & Storage Edge Cases).

**Stash and Pack**

- **If the Cooler holds more stacks than its capacity** (a save from a bigger Cooler): the count reads "6/4" in Label Cream; moves in only fill part-full stacks, and Pack follows the same room rule (Inventory & Storage Formula 4, AC-24).
- **If a stack's id is no longer in the data**: it shows as "Unknown item", can be moved home, and Pack skips it (`home(k)` is 0 for an unknown kind) without reporting it.
- **If Pack is pressed twice**: the second press moves nothing and says "Already packed" (Formula 1 only adds up to the target).
- **If the player pushes off with an empty Cooler**: the usual is not replaced; the previous one stays (rule 13).
- **If a blackout empties the Cooler**: the usual survives. The next Pack refills to it from home, which a blackout never touches (Inventory & Storage rule 12).
- **If the usual names a kind with nothing left at home**: it moves 0 and is reported ("No Home Grown at home"); the other kinds still pack (Formula 1).

**The Drop Box**

- **If the stringer is empty**: Drop says "Nothing on the stringer", and Drop (N) is not offered.
- **If a selected catch is gone when the drop runs** (a stale co-op list): Deliveries & Drop Box skips it, drops the rest, and the screen redraws (Deliveries Edge Cases).
- **If a take-back selection is larger than the free stringer slots**: catches return in `seq` order until the slots run out, and the screen says how many returned (Deliveries & Drop Box AC-3).
- **If two similar fish show different prices**: the marks explain it. Every catch shows its quick price; a fresh appraised fish also shows "Drop Box: $X"; an appraised fish that has spoiled shows only its quick price, its only price now (Economy rules 9 and 10, and its edge case). On the payout night a repeat Legendary can be paid less than its "Drop Box" figure (Economy rule 8). The screen shows Economy's figures and computes nothing.
- **If the player comes home mid-day and pushes off again**: the usual stays the morning's (rule 13), so the next Pack refills to the morning load.
- **If the box is opened during the midnight grace**: a drop is allowed, and the fish is fresh at the payout (Deliveries & Drop Box rule 4).

**Fridge**

- **If the fridge and the Cooler hold no food**: the list reads "Fridge is empty. It restocks in the morning" (Hunger, Munchies & Drunk rule 15).
- **If Hunger, Munchies & Drunk refuses an eat or a drink**: its reason shows on the message line (rule 6).
- **If Drink is pressed twice quickly**: each press is a drink. `ui_accept` never repeats (Settings & Input rule 1), so a held key is one press. The last-beer quip shows before the press that would black the player out (rule 19).
- **If the player eats Cooler food from the fridge screen**: the Cooler stack goes down, and the usual is unchanged.

**Dresser**

- **If there is no weed at home**: "Nothing at home. The Guy delivers to The Drop Box."

**The Map**

- **If Pond & Area Travel is not built** (the Vertical Slice): this system shows the area data's four ponds, with Lil' Puffin' Pond as Here and the other three Locked; nothing can be chosen (rule 21).
- **If the area data lists fewer than four ponds**: it shows the ones it has and logs one warning.
- **If a travel load fails** (from Alpha): Scene Flow & Loading fades back up (its rule 14). The player is in Gameplay at the shack, and the Map is closed.
- **In co-op, a guest at the Map** can look and buy, and sees Go dimmed with "[host] picks the pond" (Pond & Area Travel, provisional; Multiplayer: guests look, not go). The screen shows whatever Travel answers for that player.

**Co-op**

- **If two players open The Drop Box together**: each sees only their own catches, payout and orders, and the host runs one request at a time (Deliveries & Drop Box rule 16).
- **If the host leaves while a guest has a screen open**: the guest's session ends with a scene load, which is a forced exit.

## Dependencies

### What this system needs

| System | Kind | What for |
|---|---|---|
| Inventory & Storage (Approved) | **Hard** | Every container, capacity and move (rules 8 to 13; Formula 1 runs its Formula 4) |
| Deliveries & Drop Box (Approved) | **Hard** | The box's drop, take-back, collect, waiting payout, arrivals and order lines (rules 14 to 17) |
| Interaction (E) (Approved) | **Hard** | `use` on every object, and the prompt (rule 1) |
| Settings & Input (Approved) | **Hard** | The Dock Menu context, `ui_*`, `menu` and forced exits (rules 2 and 3) |
| Hunger, Munchies & Drunk (Approved) | **Hard** | `eat`, `drink` accepted in the Dock Menu context, the meters, each food's amounts and after-eating preview, and the last-beer check (rules 18 and 19) |
| Economy (Approved) | Soft | Cash, and each catch's sell-screen prices (rules 7 and 16) |
| Gear & Item Database (Approved) | Soft | Item card lines and slot kinds (rules 8 to 10) |
| Strains & Unlock Chain; Fish Database & Spawn Tables (Approved) | Soft | Names, tiers and rarities to display |
| Player Controller (Approved) | Soft | The push-off (entering Boarding at the berth), which records the usual (rule 13) |
| HUD & Catch Banner (Approved) | Soft | Stays drawn under the screens (rule 2) |
| Audio (Approved) | Soft | Plays the screens' UI events |
| Day, Night & Sleep; Scene Flow & Loading (Approved) | Soft | Their overnight, loads and wake reach these screens only as Settings & Input's forced exits; the clock runs while a screen is open (rule 2, owed edit 13) |
| Pond & Area Travel *(Alpha, being designed)* | **Provisional**: soft in the Vertical Slice (a look-only Map from the area data), hard from Alpha | Pond states, pictures and prices, buy and travel, the Map's `query` and `use` (rules 21 and 22) |
| Cosmetics *(Full Vision, being designed)* | Provisional, soft | The dresser's Wardrobe tab (rule 20) |
| Multiplayer *(Alpha, being designed)* | Provisional, soft | Host answers for the box and the Map; per-player screens (rule 23); Give in Stash (rule 24) |

### What needs this system

- **Inventory & Storage**: its Smoke & Tackle and Stash screens from the Vertical Slice on (its rule 14).
- **Deliveries & Drop Box**: The Drop Box screen from the Vertical Slice on.
- **Hunger, Munchies & Drunk**: the fridge screen, which is eating at home and the only way to drink (its rules 11 and 12).
- **Pond & Area Travel**: the Map screen.
- **Cosmetics**: the dresser, where its Wardrobe opens.
- **Multiplayer**: Stash's Give (rule 24).

### Not dependencies

Flip Phone & FishMail (the screens only point to it for Quick Sell and cancelling orders; the Computer is its own object); Main Menu & Intro; Save/Load (Repack) (this system saves nothing: the usual is not saved, rule 13).

### Edits owed to other documents (bidirectional check)

None of these is made in this session.

1. **Inventory & Storage**: the Interactions row for Home & Dock Menus reads "Designed"; the dock-menu States table and UI Requirements point here from the Vertical Slice; Pack is a series of its Stash moves (rule 6, Formula 4), and Formula 4's `asked` widens from "a multiple of `gram_step_mg`, a count, or 'All'" to also allow any whole milligram for Pack (Formula 1).
2. **Deliveries & Drop Box**: UI Requirements say The Drop Box screen is drawn by Home & Dock Menus from the Vertical Slice; its Open Question 2 is answered (the Dock Menu context); the box screen also shows pending orders, read-only.
3. **Interaction (E)**: rule 7's Map row: Home & Dock Menus answers it as a look-only stand-in in the Vertical Slice, Pond & Area Travel from Alpha. The MVP-frame note changes from "the Map with Pond & Area Travel (Alpha)" to the Map arriving look-only in the Vertical Slice. The Interactions row reads "Designed".
4. **Settings & Input**: the Dock Menu context's "Gameplay → Dock Menu" row widens from "Inventory & Storage opens Smoke & Tackle or Stash" to "Home & Dock Menus opens any of its six screens (and Deliveries & Drop Box's stand at the MVP)". Rule 20 adds **a blackout's wake** (Day, Night & Sleep rule 9) to the forced exits, with a Dock Menu → Cutscene / Loading row for it.
5. **HUD & Catch Banner**: rule 5 adds the Dock Menu context to where the HUD is drawn.
6. **Hunger, Munchies & Drunk**: the Interactions and Dependencies rows read "Designed"; the edge case "If the Cooler is full and the fridge screen cannot move food" is rewritten, since the fridge screen never moves food (owner decision 2026-12-18). **Rule 12's gate** becomes "a `drink` is accepted only while the Gameplay or Dock Menu context is live and no overnight handover has begun" (owner decision 2026-12-19; Day, Night & Sleep rule 8's same-frame drop still holds, because the context changes before input is read). Its interface gains the reads the fridge screen needs: each food's Hunger and Munchies amounts, the meter after eating a given food (Formula 3), and whether one more beer blacks the player out. **Rule 3's** "the Gameplay and Phone contexts" becomes "the Gameplay, Phone and Dock Menu contexts" (or refers only to Day, Night & Sleep rule 2, which owed edit 13 widens).
7. **Economy**: the Interactions row reads "Designed", and it names the sell-screen read these screens use: each catch's quick price, and its full price only for a fresh appraised fish (its display table for rules 9 and 10).
8. **Player Controller; Gear & Item Database**: each gains a row naming this system as a reader (the push-off; the item card lines).
9. **ADR-0005 and ADR-0011** (through `/propagate-design-change`): the Dock Menu context's entry list; ADR-0011 point 10 moves the dock menus from Inventory & Storage to Home & Dock Menus; ADR-0011 point 4 shows the HUD in the Dock Menu context.
10. **GDDs being designed now**: Pond & Area Travel publishes the four pond states (Here, Pinned, For sale, Locked), pictures and prices, answers the Map from Alpha, and decides what a guest may do there (its draft: look and buy, not Go). Cosmetics fills the dresser's Wardrobe tab. Multiplayer carries the host answers, and its rule 19's Give is a dock action in Stash only (rule 24), so its "from their Cooler screen" means the giver is on the dock; its range check and "[name]'s too far" refusal apply as written (owner decision 2026-12-19). Flip Phone & FishMail is where Quick Sell and cancelling orders live, which these screens point to.
11. **Audio**: its Interactions table gains a row for these screens' UI events (open and close per object, move, accept, back, equip, Stash move, Pack, fridge eat and drink, refusal); Drop and Collect keep Deliveries & Drop Box's cues.
12. **Game brief**: "The shack Map is in the slice with only Lil' Puffin' Pond pinned and the other three shown locked" changes from [PROPOSED] to [DECIDED] (owner decision 2026-12-18, rule 21).
13. **Day, Night & Sleep**: rule 2's "the clock advances only in the Gameplay and Phone contexts" and its states table add the Dock Menu context, matching Settings & Input's Dock Menu row and Inventory & Storage rule 15 (a conflict older than this GDD; rule 2 and AC-2 here rely on it).
14. **Systems index** (`design/gdd/systems-index.md`) row 28: Status, the path `design/gdd/home-dock-menus.md`, and Depends On made to match "What this system needs": Inventory & Storage; Deliveries & Drop Box; Interaction (E); Settings & Input; Hunger, Munchies & Drunk (Pond & Area Travel moves to provisional, soft); the Presentation-layer design-order line ("Home & Dock Menus — depends on: …") gets the same list.

## Tuning Knobs

This system owns no balance value: every amount, price, cap and range it shows belongs to its owners, and their knobs are tuned in their GDDs.

| Knob | Starting value | Safe range | What it affects | Too low | Too high | Source |
|---|---|---|---|---|---|---|
| `menu_anim_max_s` | 0.15 s | 0 to 0.3 s | The longest open, close, slide or flip animation on these screens | 0: screens snap, with less charm | Above 0.3 s: menus feel slow, and the evening drop stops feeling instant | Game Feel ("Instant") |

The fallback's order (strain then food, highest tier first, most-held food first) and its one-stack target are design rules, not knobs: changing them is a design change to Formula 1.

## Visual/Audio Requirements

*`art-director` and `audio-director` not consulted — Lean mode. The art bible (§3 UI shape grammar, §4 UI palette, semantic colours and colourblind backups) and the Audio GDD were read in this session. Review manually before production.*

- **One plate grammar for every screen.** A Plate `#14171A` panel with a thick dark outline, rectangular and rigid (art bible §3, "UI shape grammar: stands apart"), a Label Cream `#E4DCB8` title and a Quiet Grey `#B8C0C8` secondary line. **No gold** frame or title: gold stays Legendary (art bible §4). The panel sits centred over the world, which stays visible, and fits the 853 × 480 logical frame or scrolls (ADR-0011 point 2); only the Map may fill the frame.
- **One chunky motif per screen** (Principle 1: one memorable feature): Smoke & Tackle, tackle-tray dividers; Stash, a cooler-lid stripe; The Drop Box, a mailbox flag that is up when something waits; Fridge, the beer-sign glow; Dresser, a drawer front; Map, a cork board of pinned photos (Locked is an empty pin hole, For sale a price tag, Here a "You're here" sticker).
- **Meaning is never carried by colour alone.** Rarity is its colour plus the printed rarity word and 1 to 5 pips (art bible colourblind backups); spoiled is the word plus an icon; appraised is a tag icon; a refusal is Label Cream; Warning red appears only where the fridge mirrors the HUD's Maxed bar.
- **Motion is short and small.** Pack and moves slide the stack between the panes; Collect ticks the payout lines in while the cash counts up (Deliveries & Drop Box's Visual/Audio table); an equipped item's card flips in. Nothing animates a container's size, so a screen never reflows under the cursor. No animation runs longer than `menu_anim_max_s` (Tuning Knobs).
- **Sounds** (Audio owns the mix; all flat and centred, Audio rule 8): an open and close per object (tackle-box latch, cooler lid, mailbox creak, fridge door, drawer, paper rustle); retro UI clicks for move, accept and back; an equip clunk; a Stash move click; Pack as a rustle and a lid thunk; a can crack and sip, and a crunch, at the fridge; the soft "nope" for a refusal, never a buzzer. Drop and Collect use Deliveries & Drop Box's thunk and "cha-ching".

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:home-dock-menus` to produce per-asset visual descriptions, dimensions, and generation prompts from this section.

## Game Feel

Targets, judged by playtest, not tests:

- **Instant.** A screen opens on the frame `use` lands and closes in one press. No open or close animation runs longer than 0.15 s, and a press during one is never lost.
- **Focus lands on the likely next press.** The Drop Box: Collect all when something waits, otherwise Select all on Drop. Stash: Pack. Smoke & Tackle: the rod slot. Fridge: the first food. Map: Here.
- **Routine targets** (presses after the screen opens): the evening drop 2 (Select all, Drop); the morning collect 1; the morning pack 1. From waking to pushing off, walking included, under 30 s of real time.
- **Nothing stings.** Refusals are quiet and in cream, take-backs are always there, and the last-beer quip is a joke, not a warning box (Pillar 2).

**Playtest questions** (to the owner at the Vertical Slice playtest):

1. Do players trust Pack, or re-check the Cooler by hand?
2. Does seeing the quick price on Drop (and an appraised fish's Drop Box price) change what they drop or Quick Sell?
3. Is the HUD under a menu reassuring, or busy?
4. Does a look-only Map in the slice tease the next ponds, or confuse?

## UI Requirements

| Screen | Pages | Content (rules) | First focus |
|---|---|---|---|
| Smoke & Tackle | Slots → a slot's list | Five slot cards, three read-only ladders; owned items and "None" (8 to 10) | The rod slot |
| Stash | One, two panes | Home and Cooler panes, "3/4", Step, All, "Pack the usual: …", Give from Alpha (11 to 13, 24) | Pack |
| The Drop Box | Collect, Drop, In the box | The payout by night with refunds and total; catches with marks, the quick price and an appraised fish's Drop Box price, multi-select; own boxed catches with take-back; read-only orders (14 to 17) | Collect all, or Select all |
| Fridge | One | Fridge food, Cooler food, beer; each food's amounts and the focused food's after-eating preview; Hunger or Munchies and Drunk as on the HUD with Drunk's pips; the last-beer quip (18, 19) | The first food |
| Dresser | One (the Wardrobe tab later) | Weed at home, highest tier first (20) | Close (later: the Wardrobe tab) |
| The Map | One | Four pond cards in Pond & Area Travel's states (21, 22) | Here |

- Every screen is a `ScreenBase` on `UILayers.SCREENS`, takes its look from the project Theme, puts every string through `tr()`, gives each focusable control an accessible name from its visible label (ADR-0011 points 3, 6 and 9), and is fully usable with the keyboard alone, the gamepad alone or the mouse alone (AC-25).
- Text and prices follow the UI scale (Settings & Input Formula 5). Grams show to two decimals; cash in Economy's `$1,234.56` format.

> **📌 UX Flag — Home & Dock Menus**: This system has UI requirements. In Pre-Production, run `/ux-design` for these six screens (one spec with a shared plate pattern, or one per screen) **before** writing epics. Stories that reference this UI should cite `design/ux/[screen].md`, not this GDD. The spec replaces the UX flags in Inventory & Storage (Smoke & Tackle, Stash) and Deliveries & Drop Box (The Drop Box) for the Vertical Slice.

## Cross-References

| Source | Section | What this GDD uses | Where used |
|---|---|---|---|
| Game brief (`design/game-brief.md`) | Home; Build order (slice adjustments) | The interactables in every shack and dock; the starting kit; the Map in the slice | Overview; rules 1, 21 |
| Game concept (`design/gdd/game-concept.md`) | Pillars 2, 4, 5 | Soft failure, chunky charm, per-player screens | Overview; rules 4, 6, 23 |
| Inventory & Storage | Rules 6, 8, 9, 12 to 15; Formulas 3 and 4; Edge Cases; AC-21, AC-24 | Containers, Stash moves, room, stack caps, `gram_step_mg`, the dock-menu hand-over, forced exits | Rules 8 to 13; Formula 1; Edge Cases |
| Deliveries & Drop Box | Rules 2 to 4, 8, 11, 15, 16; Edge Cases; Visual/Audio; Open Question 2 | Drop, take-back, Collect all, per-player views; the cues; the input context (answered) | Rules 14 to 17; Edge Cases |
| Interaction (E) | Rules 2, 6, 7, 9, 10, 12, 15 | Objects, `query` / `use`, one press, the lockout, host-answered objects | Rules 1, 3, 4, 23 |
| Settings & Input | Rules 1, 19, 20; the Dock Menu context; Formula 5 | Back and close, forced exits, no `ui_accept` repeat, UI scale | Rules 2, 3; Edge Cases |
| Hunger, Munchies & Drunk | Rules 11 to 13, 15 | `eat`, `drink`, the blackout, the morning top-up | Rules 18, 19; Edge Cases |
| Economy | Rules 7 to 10 | Box and quick prices; the cash format | Rule 16; Edge Cases |
| Gear & Item Database | Item card lines; slots; flags | Smoke & Tackle's cards | Rules 8 to 10 |
| Player Controller | States (Boarding) | The push-off that records the usual | Rule 13 |
| HUD & Catch Banner | Rule 5 | Where the HUD is drawn (owed edit) | Rule 2 |
| Audio | Rule 8 | UI sounds flat and centred | Visual/Audio |
| Pond & Area Travel *(draft, in design)* | Rule 7; co-op rules; its contracts note | Here / Pinned / For sale / Locked, Go and Buy, guests look and buy | Rules 21, 22; Edge Cases |
| Cosmetics *(draft, in design)* | Rules 11, 12 | The Wardrobe at the dresser; guest read-only decor | Rule 20 |
| Multiplayer *(draft, in design)* | Rules 18, 19 | The joint pass; Give | Rule 24 |
| Flip Phone & FishMail *(draft, in design)* | Jimmy, The Guy | Quick Sell and cancelling orders live on the phone | Rules 16, 17 |
| ADR-0005; ADR-0011 | The Dock Menu context; `UILayers`, `UiFrame`, `ScreenBase`, Theme, accessibility hook | Screen contract and layout frame | Rules 2, 3; UI Requirements |
| Art bible (`design/art/art-bible.md`) | §3 UI shape grammar; §4 UI palette, semantic colours, colourblind backups | The plate, no gold, meaning never by colour alone | Visual/Audio |
| Pre-alpha evidence (`production/qa/evidence/prealpha-2026-12-16/`) | `10_dock_payphone`, `11_drop_box`; `dock_screen.gd`, `menu_screen.gd` | What to keep and change | "Replacing the pre-alpha screens" |

## Acceptance Criteria

*`qa-lead` lens applied in this session (coverage of every rule and the formula, testability, boundaries, cross-system). Logic criteria need an automated unit test in `tests/unit/home_dock_menus/`; Integration criteria need an integration test with fakes for the owner systems in `tests/integration/home_dock_menus/`; UI criteria need retained screenshots in `production/qa/evidence/`.*

- **AC-1** (Integration, rule 1) — **GIVEN** the Vertical Slice home and dock scenes and a player On foot, **WHEN** they target the Tackle Box, the Cooler, the fridge, the dresser and the Map, **THEN** each prompt is Ready with the verbs "Smoke & Tackle", "Stash", "Open", "Open" and "Open", and `interact` opens Smoke & Tackle, Stash, Fridge, Dresser and The Map respectively. **WHEN** The Drop Box is used, **THEN** Deliveries & Drop Box's `use` opens The Drop Box screen.
- **AC-2** (Integration, rule 2) — **GIVEN** a solo game with any screen open, **WHEN** 60 s of real time passes, **THEN** the input context is Dock Menu, `time_of_day` has advanced 60 in-game minutes at the default day length, `game_time_paused` is false, the player has not moved, and the HUD layer is visible.
- **AC-3** (Integration, rule 3) — **GIVEN** Smoke & Tackle on a slot's list, **WHEN** `ui_cancel` is pressed, **THEN** the front page shows; **WHEN** it is pressed again, **THEN** the screen is Closed and the context is Gameplay; **WHEN** `interact` is pressed within `use_lockout_s`, **THEN** the screen does not reopen.
- **AC-4** (Integration, rule 3, Edge Cases) — **GIVEN** Stash open with 7,000 mg just moved into the Cooler, **WHEN** the overnight starts, **THEN** the screen is Closed and the Cooler still holds the 7,000 mg. **GIVEN** Drop with 2 catches selected and not confirmed, **WHEN** the overnight starts, **THEN** the screen is Closed, both catches are still on the stringer and the box holds neither.
- **AC-5** (Integration, rule 4) — **GIVEN** fake owners that log their calls, **WHEN** an item is equipped, **THEN** the equip call is logged on that press, once, before any close, and no dialog opens. **WHEN** 3 catches are selected and Drop (3) is pressed, **THEN** exactly one confirm is needed and one drop request carries the 3 catches in landing order.
- **AC-6** (Integration, rule 5) — **GIVEN** Stash open, **WHEN** a fake Inventory adds a stack and emits `stash_changed`, **THEN** the Cooler pane shows the new stack by the next frame, without reopening.
- **AC-7** (Integration, rule 6) — **GIVEN** a fake Inventory that refuses a move with "No room in the Cooler", **WHEN** the move is chosen, **THEN** the message line shows that text in the theme's Label Cream, one refusal UI event is sent, the screen stays open, and no container changes.
- **AC-8** (Integration, rules 8 and 9) — **GIVEN** the starting kit plus one owned lure, **WHEN** the lure slot is opened, **THEN** it lists the lure and "None"; choosing the lure equips it at once and returns to the front page; the rod's list has no "None"; and the front page shows the Lunchbox, the Rope Stringer and the Rental Kayak as read-only ladders.
- **AC-9** (Integration, rule 10) — **GIVEN** an owned smoking item flagged "needs concentrate" and a Cooler holding only flower, **WHEN** it is equipped, **THEN** the equip is accepted and its card shows the flag.
- **AC-10** (Integration, rule 11) — **GIVEN** a dresser with 30,000 mg of Reggie flower, an empty Lunchbox and `gram_step_mg` 500, **WHEN** Reggie is picked in Home and Step is pressed, **THEN** one Inventory move asks for 500 mg. **WHEN** All is pressed instead, **THEN** the move asks for 30,000 mg, 28,000 mg moves, and the line says what moved and that the rest did not fit. **GIVEN** beer in the fridge, **THEN** the Home pane does not list it.
- **AC-11** (Logic, Formula 1, the usual) — **GIVEN** Formula 1's example (a Lunchbox; usual Reggie flower 7,000 mg, Home Grown flower 3,000 mg, 4 Cheese Puffs; Cooler Reggie 1,250 mg and 1 Cheese Puff; dresser Reggie 20,000 mg; fridge 6 Cheese Puffs), **WHEN** Pack is pressed, **THEN** Reggie moves 5,750, Home Grown 0 and Cheese Puffs 3; the Cooler holds Reggie 7,000 mg and 4 Cheese Puffs; and the report names the missing Home Grown.
- **AC-12** (Logic, Formula 1 boundaries) — **GIVEN** every usual kind already at or above its target, **WHEN** Pack is pressed, **THEN** 0 moves and the screen says "Already packed"; pressed twice in a row, the second press also moves 0. **GIVEN** the Cooler holds 9,000 mg of a kind whose target is 7,000, **THEN** it stays at 9,000. **GIVEN** the first usual kind has `room` 0 and the second has room, **THEN** the second still moves. **GIVEN** nothing at home, **THEN** 0 moves and the screen says "Nothing at home to pack". **GIVEN** an empty usual and nothing at home, **THEN** 0 moves and "Nothing at home to pack" (not "Already packed"). **GIVEN** a full Cooler (every `room` 0) and a usual kind with a want and stock at home, **THEN** 0 moves and the screen says "No room in the Cooler". **GIVEN** a usual of A (met) and B (want 3, none at home) with A still at home, **THEN** the screen says "No B at home.", not "Already packed" or "Nothing at home to pack". **GIVEN** a usual kind wanting 5,750 mg with 20,000 at home and room for only 3,000, **THEN** 3,000 moves and the line reads "Packed 3 g [kind]. No room for [kind]." **GIVEN** a want of 5,750 mg with 2,000 at home and room, **THEN** 2,000 moves and the line ends "Not enough [kind] at home."
- **AC-13** (Logic, Formula 1, the fallback) — **GIVEN** an empty usual and Formula 1's fallback example, **WHEN** Pack is pressed, **THEN** the moves run in the order Home Grown 2,000 mg, the first food 2, Reggie 4,000 mg, the second food 2; the third food moves 0; and every slot is full.
- **AC-14** (Logic, rule 13) — **GIVEN** a Cooler holding Reggie flower 7,000 mg and 4 Cheese Puffs, **WHEN** Player Controller enters Boarding at the berth, **THEN** the usual is [Reggie flower 7,000, Cheese Puffs 4] in slot order. **GIVEN** an empty Cooler at the push-off, **THEN** the usual is unchanged. **GIVEN** a usual recorded at the day's first push-off, **WHEN** the player returns and pushes off again that day with Reggie 1,250 mg, **THEN** the usual is unchanged; **WHEN** the player sleeps and pushes off next morning, **THEN** the usual is recorded afresh. **GIVEN** (Alpha) a fake Travel departing on a Map Go trip as the day's first push-off, **THEN** the usual is recorded. **GIVEN** a blackout clears the Cooler, **THEN** the usual is unchanged. **GIVEN** a usual recorded this morning, a mid-day blackout, and a push-off afterwards with Reggie 1,250 mg, **THEN** the usual is unchanged. **GIVEN** (Alpha, co-op) a host Map Go that is guest Q's first push-off of the day, **THEN** Q's usual is recorded from Q's Cooler. **GIVEN** a Repack, **THEN** the usual is empty.
- **AC-15** (Integration, rules 14 and 15) — **GIVEN** a fake Deliveries with a waiting payout of two nights and one arrival, **WHEN** the box opens, **THEN** it opens on Collect with each line by night, the total and the arrival; **WHEN** Collect all is pressed, **THEN** one collect request is sent, the Collect tab goes away and focus is on Drop. **GIVEN** nothing waiting, **THEN** the box opens on Drop with no Collect tab.
- **AC-16** (Integration, rule 16) — **GIVEN** three catches (fresh unappraised, fresh appraised, appraised then spoiled) and a fake Economy that returns a quick price for each and a full price for the fresh appraised one, **THEN** the unappraised line shows only its quick price, the appraised line shows its quick price and "Drop Box: $X", the spoiled line shows only its quick price, and every line shows its marks; no line shows a full price for an unappraised fish. **GIVEN** an empty stringer, **THEN** Drop shows "Nothing on the stringer" and offers no Drop (N).
- **AC-17** (Integration, rule 17) — **GIVEN** players P and Q each with boxed catches and a pending order, **WHEN** P opens In the box, **THEN** only P's catches and order are listed, and the order has no cancel control. **GIVEN** a full stringer, **WHEN** P takes a catch back, **THEN** "Stringer full" shows and nothing moves.
- **AC-18** (Integration, rule 18) — **GIVEN** fridge and Cooler food and a fake Hunger, **WHEN** a fridge food and a Cooler food are eaten, **THEN** `eat` is called once with source fridge and once with source Cooler, with no gap enforced between them (two eats 0.1 s apart both reach `eat`); **WHEN** Drink is pressed with the Dock Menu context live, **THEN** `drink` is called once and a Hunger built to rule 12's widened gate accepts it; **GIVEN** a focused food, **THEN** its line shows its amounts and the bar's after-eating preview from Hunger's read; and the screen has no control that moves anything into the Cooler.
- **AC-19** (Integration, rule 19) — **GIVEN** a fake Hunger that says one more beer blacks out, **THEN** the Drink line shows the quip; **WHEN** Drink is pressed, **THEN** `drink` is called with no confirm, and when the blackout's wake starts the fridge is Closed. **GIVEN** two beers from the blackout, **THEN** there is no quip.
- **AC-20** (Integration, rule 20) — **GIVEN** a dresser with Reggie, Home Grown and Top Shelf flower, **THEN** they are listed Top Shelf, Home Grown, Reggie, with grams. **GIVEN** an empty dresser, **THEN** it reads "Nothing at home. The Guy delivers to The Drop Box."
- **AC-21** (Integration, rule 21, Vertical Slice) — **GIVEN** the Vertical Slice Map with no Travel system, **THEN** Lil' Puffin' Pond reads "You're here", the other three show Locked with their names and no condition line, and the screen has no Go or Buy control.
- **AC-22** (Integration, rule 22, Alpha, Travel fake) — **WHEN** Buy is pressed on a For sale pond, **THEN** one buy request is sent; **WHEN** Go is pressed on a Pinned pond, **THEN** one travel request is sent; **GIVEN** the fake refuses, **THEN** its reason shows on the message line; **GIVEN** a guest, **THEN** Go reads "[host] picks the pond", dimmed.
- **AC-23** (Integration, rule 23) — **GIVEN** players P and Q with Stash open at the same time, **WHEN** P moves a stack, **THEN** only P's Cooler changes and Q's screen is unchanged.
- **AC-24** (Integration, rule 24, Alpha) — **GIVEN** co-op with Q in the session, **THEN** P's Stash shows Give to Q beside each stack wherever Q is; **WHEN** P gives Cheese Puffs with Q within `give_range_m` (on the dock, or in a kayak at the berth), **THEN** one give request moves one item; **WHEN** Q is beyond `give_range_m`, **THEN** a fake Multiplayer's "[Q]'s too far" shows on the message line and nothing moves. **GIVEN** solo, **THEN** Give is not shown. **GIVEN** any other Multiplayer refusal, **THEN** its reason shows on the message line.
- **AC-25** (Integration, Settings & Input) — **GIVEN** each of the six screens, **WHEN** it is driven by injected keyboard-only, gamepad-only and mouse-only input, **THEN** every control can be reached and used, and the screen can be closed, under each device alone.
- **AC-26** (UI, all screens) — **GIVEN** the Vertical Slice scenes, **THEN** retained screenshots in `production/qa/evidence/` show each of the six screens at 1280×720 with UI scale 100% and 150% (each fits its frame or scrolls), a keyboard-focus state and a mouse-hover state; The Drop Box with each of its three tabs and a refusal; and Stash with "Pack the usual" showing.
- **AC-27** (UI, rule 7) — **GIVEN** a player with $1,234.56 and 4 catches on a 5-slot stringer, **THEN** every screen's header shows its title and "$1,234.56", and Smoke & Tackle, Stash and The Drop Box also show "4/5"; **WHEN** cash changes while a screen is open, **THEN** the header redraws on `cash_changed`.
- **AC-28** (UI, Game Feel) — **GIVEN** each screen opened from Gameplay, **THEN** first focus is: Stash, Pack; Smoke & Tackle, the rod slot; Fridge, the first food; Map, Here; Dresser, Close (The Drop Box is AC-15).
- **AC-29** (Integration, rule 17) — **GIVEN** 4 own catches in the box and 2 free stringer slots, **WHEN** all 4 are taken back, **THEN** the 2 with the lowest `seq` return, 2 stay in the box, and the screen says how many returned.

**Gaps found by the `qa-lead` lens:** the Game Feel targets (each visit takes seconds) are playtest questions, not criteria; rules 20 (the Wardrobe), 22 and 24 are tested with fakes only until Cosmetics, Pond & Area Travel and Multiplayer are built; AC-2's "HUD visible" depends on the owed HUD & Catch Banner rule 5 edit; there is no performance budget, and these screens are light, so none is proposed.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Should the usual be saved**, so Pack works right after a Repack? Not saved for now (rule 13). | Owner | First Vertical Slice playtest |
| 2 | **Wording**: the last-beer quip and the screens' empty-state lines. | Writer | Vertical Slice |
| 3 | **Giving on the water.** Give is dock-only (rule 24). If Multiplayer wants kayak-to-kayak giving, it needs another surface. | Multiplayer | Alpha |
| 4 | **The Vertical Slice Map's data** before Pond & Area Travel exists: which file lists the area's four ponds, names and pictures (the area data, provisional). | Pond & Area Travel; technical-director | Vertical Slice |
| 5 | **Each screen's motif and the plate outline colour.** Art bible §7 (UI/HUD direction) is not written yet. | Art director | Before the UX spec |
| 6 | **Collect all**: one press, or a per-fish reveal (Deliveries & Drop Box playtest question 1)? | Owner | First Vertical Slice playtest |
| 7 | **The Wardrobe tab's layout** inside the dresser screen. | Cosmetics; ux-designer | When Cosmetics is scheduled |
