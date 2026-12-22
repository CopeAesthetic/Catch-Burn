# Pond & Area Travel

> **Status**: Approved — third `/design-review` 2026-12-20 (lean, fresh context): APPROVED, 0 blocking; its 9 recommended and 2 nice-to-have items applied after approval (and Flip Phone's owed item 17 taken the same day: the `dropped` outcome and the readable trip state, wording only) with the owner's decisions (2026-12-20: while a trip is held no waiting line reaches FISH ON; a failed overnight load keeps the day), not re-reviewed. Second review 2026-12-20: NEEDS REVISION, 2 blocking (a blackout treated as an overnight; Scene Flow rule 15 misread), 11 recommended; all applied the same day with the owner's decision (a co-op trip blocked by a fish on is held and stops new casts). First review 2026-12-18: NEEDS REVISION; the blocking item and 7 recommended revisions applied the same day (owner-approved). Log: `design/gdd/reviews/pond-area-travel-review-log.md`.
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — lean mode.
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-12-20
> **Last Verified**: 2026-12-20
> **Implements Pillar**: Pillar 1 (The High Is the Progression: money pays for travel, the log opens it); Pillar 2 (Chill First, Never Punishing: no trip costs the catch, the day or the save); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Pond & Area Travel is how a player reaches the rest of the game. When a pond's nine fish are logged, the shack Map puts the next pond's picture on sale, and from then on it sends the player to any pond they own. When an area's 36 fish are logged, Joe on the Flip Phone sells the ticket to the next area, and after that he flies the party to any area they own. This system owns what is open, what is for sale and where the party is. Scene Flow & Loading covers each trip, and Economy sets each price.

> **Quick reference** — Layer: `Feature` · Priority: `Alpha` · Key deps: `Fishing Log & Unc; Economy; Scene Flow & Loading; Player Controller; Save/Load; Day, Night & Sleep` (soft: `Fish Database & Spawn Tables; Interaction (E); Multiplayer`; provisional: `Flip Phone & FishMail`)

## Overview

Pond & Area Travel keeps two lists in the host's save: the **ponds the party owns** and the **areas the party owns**. It also tracks **where the party is**: the current area and the current pond (the home pond when the party is in the shack or on the dock). It decides when something goes on sale. A pond's picture is for sale once the buyer has logged all nine non-Lost-Legend fish of the pond before it, which Fishing Log & Unc reports as `pond_completed`. An area's ticket is for sale once the buyer has logged all 36 of the area before it (`area_completed`). Economy prices the purchase and takes the money. When a trip is chosen, this system sends Scene Flow & Loading a Travel request naming the destination and where to arrive. Scene Flow covers the move (ADR-0007, ADR-0013), and this system places the party once the new level is ready. Every system that asks "which pond is the player on?" asks this one: Bite Timing, Chill Meter & Smoking, Audio, Save/Load, and Unc's list of reachable ponds.

The player sees it in three places. In the shack, the **Map** on the wall shows the area's four ponds as pictures. Owned ponds are pinned, and the next pond's picture carries a price once it is earned. Choosing a pinned pond plays the push-off and a loading card, and the player arrives in the kayak at that pond's **put-in dock**. To go home, the player paddles back to the put-in and presses E (**Head home**): a climb-out and a loading card bring them to the home dock on foot, with their catch, a short walk from The Drop Box. On the **Flip Phone**, Joe sells the next area's ticket and flies the party to any owned area's shack. Money pays for the trip but never opens anything: the Fishing Log decides what is for sale, and cash only buys what the log has earned (Pillar 1). No trip ever costs the catch, the day or the save (Pillar 2). In co-op the party travels together on the host's choice, and any player who has earned a picture or ticket can buy it for everyone (provisional until the Multiplayer GDD).

## Detailed Design

### Core Rules

> **Owner change 2026-12-22 (after playtest; not re-reviewed). It replaces every "put-in" and "Head home" rule below, in Edge Cases, UI and the Acceptance Criteria.**
> - **One shared shack (rules 1, 2, 9).** Every pond level has the same shack and dock at the same place, with the Cooler, Tackle Box, Drop Box, bed, Map and Computer. There are no put-in docks, and pond to pond no longer goes through home.
> - **Go (rule 8)** is made on foot at the Map. The screen fades while the pond outside changes (transition kind `pond_change`); the player stays where they stood and is told "[pond] is right outside the door." The area is still picked with Joe on the phone (rule 13).
> - **The shack door (rule 10, was Head home).** The door is always shut. E ("Go outside" / "Go inside") fades out, places the player on its other side, and fades in (kind `door`). Each player uses it for themselves; it is not a party trip.
> - **Overnight and Repack (rules 12, 14, 15)** keep the current pond: everyone wakes in the shack with the same pond outside. An unowned or unknown saved pond falls back to the area's home pond.
> - **Co-op (rule 16):** when the host presses Go, every guest is brought into the shack, on foot, even from the water.
> - Checked by `tests/unit/travel/shared_shack_test.gd` and `tests/integration/travel/travel_capture.gd`.


Decisions made for this section (owner, 2026-12-18): the trip home is by the put-in dock; pond to pond goes through home; the party travels together in co-op; the buyer's log and cash open a pond or area for the host's save; a trip has no fare; buying never starts a trip. The `game-designer`, `economy-designer` and `systems-designer` lenses were not consulted (lean mode): review this section manually before production.

**Places**

1. **Areas and ponds are data.** Each area has an index in the brief's difficulty order (North East 0, Mid Atlantic 1, … US Islands 7) and four ponds, ordered 1 to 4. Pond 1 is the area's **home pond**. Fish Database & Spawn Tables owns each pond's area and its entries. This system's data file owns the rest:
   - each area's **home level**: its shack, dock and home pond, one continuous space (brief);
   - each pond's order, its **pond level** (pond 1's is the home level), its Map picture and its **put-in** entry. An area whose pond order lists a pond twice or leaves one out is refused, naming the pond (Lost Legends relies on the order for its key-pond wrap).

   A **level** is one loaded scene. ADR-0007 calls it an "area scene", and an amendment is owed (Open Questions).
2. **Every non-home pond level has a put-in dock** and no shack. It has a launch point, one berth per player slot and a **Head home** interactable at the berth. It has no Tackle Box, Cooler, bed or Drop Box, so the home dock stays the one place to change gear and sell.

**What the party owns**

3. **Owned ponds and owned areas are world state in the host's save.** A new game owns the North East and Lil' Puffin' Pond. Buying an area's ticket owns the area **and its home pond** (Economy: "the first pond of an area coming with its ticket"). Buying a picture owns that pond. Nothing is ever un-owned.
4. **Picture on sale.** Pond *k* (2 to 4) of an owned area is for sale to a player when all three hold:
   - pond *k* is not owned;
   - pond *k* − 1 is owned;
   - that player's log `has_reached("pond:<pond k−1>")`, meaning all nine non-Lost-Legend fish there are logged (Fishing Log rule 6).

   So only one picture per area is ever for sale, the next in order. This follows the brief, the concept and the Fishing Log ("all 9"). **Economy rule 13's "the pond's Legendary caught" is superseded** (cross-GDD review D-34; owed change).
5. **Ticket on sale.** Area *i* + 1 is for sale to a player when it is not owned, area *i* is owned, and that player's log `has_reached("area:<area i>")`, meaning all 36 fish are logged. If the data has no area *i* + 1, no ticket is shown.
6. **Buying.** A Buy press first asks one confirm ("Buy [pond] for $[price]?", or "Buy the ticket to [area] for $[price]?"), because spending cannot be undone (Game Feel). Backing out changes nothing. On confirm, this system checks rule 4 or 5 for the buying player, asks Economy for `picture_price` or `ticket_price` (Formula 6), and asks Economy to `spend` it from that player's wallet.
   - If the check fails or the spend is refused, nothing changes and the refusal shows: "Not enough cash: $250.00", or "Log all 9 at [pond] first".
   - On success the pond or area is owned at once, and `pond_bought(pond, player)` or `area_bought(area, player)` is raised.
   - **Buying never starts a trip.**

   Money only buys what the log has earned; nothing else opens a pond or an area (Pillar 1).

**The Map (ponds)**

7. **The Map** hangs in every area's shack (Interaction: verb "Open"). It is usable on foot in the shack, and opens the **Map screen** for the area the party is in. The screen shows the area's four ponds in order. Each pond is in one of four states:
   - **Here**: the home pond. It reads "You're here" and has no button.
   - **Pinned**: owned. Shows the pond's picture and pun name with a "Go" button.
   - **For sale**: shows the picture with a price tag and a "Buy" button. The price is dimmed when the player can't afford it.
   - **Locked**: an empty pin hole with the pun name and "Log all 9 at [previous pond]".
8. **Go (a pond trip).** Choosing Go on a pinned pond sends Scene Flow & Loading a Travel request:
   - target: the pond's level; entry: its put-in;
   - cover: the push-off cutscene, then the loading card for that pond (Scene Flow rule 4).

   When the level is ready, this system places the player in the kayak at the put-in's launch point. The current pond and area are updated at placement, never at the request.

   The kayak takes whatever the Cooler, Stringer and Tackle Box hold, just as a home push-off does. The trip takes no game time (Scene Flow rule 7) and costs nothing.
9. **Pond to pond goes through home.** A pond level has no Map, so reaching pond 3 from pond 2 means heading home first (owner decision 2026-12-18). Every trip passes The Drop Box.

**Head home**

10. **Head home.** On a pond level, when Player Controller's `at_berth` is true for the player's put-in berth (Formula 8: within `berth_radius_m` and slower than `berth_max_speed_mps`, the same test as the home dock's "Get out"), Interaction shows "Head home" (E) in place of "Get out". Pressing it sends a Travel request:
    - target: the area's home level; entry: the home dock;
    - cover: the climb-out cutscene, then the loading card for home.

    The player is placed on foot at the dock's disembark point, with the kayak at its berth. The stringer, Cooler and everything carried come along untouched. The current pond becomes the home pond. Like "Get out", Head home is Refused (dimmed) while any paddle hold is up (Interaction rule 5), so a stray E with a line out never ends the cast.
11. **The trip home must fit inside "Last call".** Paddling is the only part of the trip that costs game time. So every pond level is built so the farthest reachable water is within a short paddle of its put-in (Formula 1, a level-design constraint). A player who turns for home at "Last call" makes it to The Drop Box (Pillar 2; answers Day, Night & Sleep OQ9 and Scene Flow OQ6). In co-op a trip waits only for fish already on, never for new casts (Edge Cases, a held trip).
12. **Midnight away from home.** If the overnight starts while the party is on a pond level (the midnight drift-off), every player wakes in their bed in the current area's shack, as at home (Day, Night & Sleep rule 6). The overnight therefore loads the home level behind its cover; a failed load keeps the day and goes to the main menu (owed item 2). **This is an owed change to Scene Flow & Loading**, whose overnight loads nothing today. Fish outside The Drop Box spoil as they do anywhere.

**Joe (areas)**

13. **Joe on the Flip Phone** lists every area in the data, each in one state: **current**, **owned** ("Fly"), **for sale** (the next area's ticket with its price and "Buy", when rule 5 allows) or **locked** (with its goal text, "Log all 36 in [area]"). Choosing **Fly** on an owned area other than the current one is allowed only while the player is On foot (Player Controller), which is only ever on a home level (shack, porch, path or dock), never on the water or at a put-in. It sends a Travel request:
    - target: that area's home level; entry: its shack's arrival point;
    - cover: a flight cutscene (Visual/Audio), then the area's loading card.

    The player arrives on foot in that area's shack. The current area changes, and the current pond becomes its home pond. Flying back to an earlier area works the same way.

**Where the party is**

14. **Current area and current pond.** These are world state, one pair per session, because the party is always together (rule 16). The whole home level counts as the home pond: the shack, the dock and the water. Bite Timing, Chill Meter & Smoking, Audio, Lost Legends and the Flip Phone read them. The pair changes only in one of three ways, so a fish never bites "between" ponds:
    - **a trip** (Go, Head home, Fly) sets it at placement (rule 8);
    - **the overnight** on a pond level (rule 12): when Day, Night & Sleep reports the overnight start, this system sets the current pond to the home pond and raises `pond_changed` in the overnight's Hold, before Day, Night & Sleep's steps, so the wake-up save records the home pond;
    - **a load** (Repack, rule 15) sets the current area from the save and the current pond to that area's home pond.

    A trip raises `pond_changed(old, new)` once, at placement; the overnight raises it once, in its Hold before Day, Night & Sleep's steps; neither raises it when the pond is unchanged. A load sets the pair and raises nothing, because no pond was left in play. *(Design review 2026-12-18, blocking item 1.)*
15. **Saving.** This system registers one world section with the owned ponds, the owned areas, the current area and the current pond. It takes over the `area` section that Scene Flow holds until this system exists (ADR-0008). A Repack puts the party in the saved area's shack with the current pond set to the home pond (Save/Load rule 7). The saved pond is kept only for the slot summary (Save/Load AC-6).

**Co-op** *(provisional, Multiplayer GDD)*

16. **The party travels together** (owner decision 2026-12-18).
    - Only the host can press Go, Head home or Fly, and each trip moves every player. Each player gets their own cover and is placed at their own slot's launch point, berth or arrival point.
    - A guest who uses the Map or the Head home prompt can still look and buy. In place of Go, the guest sees "[host] picks the pond", dimmed. A guest at their put-in berth sees "Head home" dimmed with the same line (wording provisional, Interaction rule 7).
    - **Buying uses the buyer's log and the buyer's cash, and opens the pond or area for everyone in the host's save** (owner decision 2026-12-18).
    - The host answers every Map, Head home and Joe request (Interaction rule 15).

### States and Transitions

**A pond, as one player sees it on the Map** (worked out fresh every time the Map opens, never stored):

| State | When |
|---|---|
| Here | It is the party's current pond (only the home pond, since the Map is only in the shack) |
| Pinned | Owned, not the current pond |
| For sale | Rule 4 holds for this player |
| Locked | Not owned and rule 4 fails |

**A trip, one per session:**

| From | To | When |
|---|---|---|
| Idle | Travelling | Go, Head home or Fly is accepted and Scene Flow accepts the Travel request |
| Idle | Held | Go, Head home or Fly while any player has a catch in progress (Edge Cases, a held trip) |
| Held | Travelling | The first frame no one has a catch in progress and Scene Flow accepts (never during the midnight grace; Edge Cases) |
| Held | Idle | The host presses the same control again, an overnight starts, or the host no longer meets the control's condition (Head home: `at_berth`; Fly: On foot) |
| Travelling | Placing | Scene Flow reports the destination level ready (`on_area_ready`, ADR-0013) |
| Placing | Idle | Every player is placed. The current area and pond update, and the system releases to Scene Flow |
| Travelling / Placing | Idle | The load fails, or an entry point is missing (Scene Flow rule 14). The party stays at the origin and the current pond is unchanged |

While Held, any other Go, Head home or Fly is refused. While Travelling or Placing, every Go, Head home, Fly and Buy is refused. Ownership never has a "pending" state: a purchase completes or does nothing.

### Interactions with Other Systems

| System | In (to this system) | Out (from this system) | Owner of the interface |
|---|---|---|---|
| Fishing Log & Unc | `has_reached("pond:…")`, `has_reached("area:…")` per player; `pond_completed`, `area_completed` (to refresh an open Map) | Reachable ponds (owned ponds in owned areas) for Unc's screen; whether the next picture is bought | Fishing Log owns the record; Travel owns what goes on sale |
| Economy | `picture_price`, `ticket_price` (Formula 6); `spend` result | The area index for the price; the spend request | Economy owns prices and wallets; Travel owns eligibility |
| Scene Flow & Loading | Request accepted/refused; `on_area_ready`; `transition_finished`; failure | Travel request (target level, entry, cover); placement; release | Scene Flow owns the cover; Travel owns the where |
| Fish Database & Spawn Tables | Each pond's area | — | Fish Database |
| Interaction (E) | `use` on the Map and on Head home | `usable` and `text` for both | Travel |
| Player Controller | — | Where to place each player (launch point, disembark point, arrival point) | Player Controller owns `place` |
| Save/Load | Load and save calls | The world `travel` section | Save/Load owns the envelope |
| Day, Night & Sleep | Overnight start (reason) | Whether the party is on a pond level, so the overnight loads home (rule 12) | Day, Night & Sleep owns the overnight |
| Bite Timing; Chill Meter & Smoking; Lost Legends | — | `current_pond`, `current_area`; `pond_changed(old, new)`; each area's pond order (Lost Legends' key-pond wrap) | Travel |
| Audio | — | The destination area of a trip (its soundtrack slot) and the pond, for ambience | Audio owns playback |
| Flip Phone & FishMail *(provisional)* | Joe's Buy and Fly presses | Joe's list: owned areas, the ticket for sale, its price; Fly's outcome, sent when the press is accepted (`departing`, `held`, `dropped` for a press that cancels a held Fly, or refused with a reason); the trip state (Idle, or Held with its control and target) for Joe to read on open | The phone owns the screen; Travel owns its content |
| HUD & Catch Banner | — | Refusal and failure messages on the message line | HUD owns the line |
| Home & Dock Menus *(provisional)* | The Map screen's Buy and Go presses | Each pond's Map state, picture, name and price; Go's outcome (departing, held, `dropped` for a press that cancels a held Go, or refused with a reason; a held Go reports departing on the frame its request reaches Scene Flow), which Home & Dock Menus rule 13 uses as a push-off | Home & Dock Menus draws the screen; Travel owns its content and rules |
| Deliveries & Drop Box | — | Which shack the party is in | Travel accepts Deliveries rule 1: one box per save, shown in every shack |
| Multiplayer *(provisional)* | Who is host; join and leave | Party travel; the host answers every request | Multiplayer |

## Formulas

Travel adds no prices: Economy Formula 6 owns them. It defines when something is for sale (Formula 2) and turns rule 11's "Last call" promise into a size limit for level design (Formula 1). The `systems-designer` lens was applied (Section D checks); findings are at the end of this section.

### Formula 1: how far from the put-in a pond can reach

The reach_max formula is defined as:

`reach_max_m = (trip_home_budget_s − dock_to_box_s) × v_min`, and every pond level must satisfy `reach_m ≤ reach_max_m`

**Variables:**
| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| trip_home_budget_s | float | 20–110 (start 50) | data file | Real seconds from turning for home to standing at The Drop Box. Kept below `warn2_lead_s`, so "Last call" always leaves time |
| dock_to_box_s | float | 0–30 | calculated per home level: walk path in m ÷ walk speed 2.5 m/s (Player Controller) | The walk from the home dock's disembark point to The Drop Box |
| v_min | float | 2.5–8.0 (4.5) | Player Controller `paddle_max_base` (the Rental, the slowest kayak) | Worst-case paddle speed |
| reach_m | float | ≥ 0 | measured per level and recorded in its data | The longest paddle path from any reachable water to the put-in berth (to the home dock, for a home pond) |

**Output Range:** 0 to 880 m at the extremes ((110 − 0) × 8.0). At the defaults: (50 − 6) × 4.5 = **198 m**.
- Travel takes no game time (Scene Flow rule 7), so the cover adds nothing. That holds in solo. In co-op it holds only if the world clock stops for a party trip: the Multiplayer draft stops it only on frames when every player is in a transition, which a party trip with no catch in progress meets (Edge Cases: a trip is held while anyone has a fish on, and no one can start a new cast). *(Provisional, Multiplayer.)*
- Acceleration costs about 1 s, which the 10 s left before midnight absorbs (60 s "Last call" − 50 s budget).
- If `trip_home_budget_s` ≤ `dock_to_box_s`, the result is 0 or negative, so no pond is valid. The load check refuses that (below).

**Load check** (owner decision 2026-12-18): the config is refused when `warn2_lead_s` < `trip_home_budget_s` + `last_call_margin_s` (5 s, Tuning Knobs), or when `trip_home_budget_s` ≤ any home level's `dock_to_box_s`, naming the rule broken. The area check refuses a level whose recorded `reach_m` exceeds `reach_max_m`. The first is an owed one-line change to Day, Night & Sleep's load check, which owns `warn2_lead_s`.

**Example:** the North East home dock to The Drop Box is about 15 m, so `dock_to_box_s` = 6 s and `reach_max_m` = 198 m. Lake Champ-BLAZE can look as big as the art wants. Its paddleable water, inside the kayak boundary, has to be within a 198 m paddle of the put-in.

### Formula 2: what is for sale

The for_sale formula is defined as:

`picture_for_sale(x, a, k) = owned_area(a) ∧ ¬owned(pond(a,k)) ∧ owned(pond(a,k−1)) ∧ has_reached(x, "pond:" + pond(a,k−1))`, for k ∈ {2, 3, 4}

`ticket_for_sale(x, i) = exists(i+1) ∧ owned_area(i) ∧ ¬owned_area(i+1) ∧ has_reached(x, "area:" + area(i))`

**Variables:**
| Variable | Type | Range | Source | Description |
|---|---|---|---|---|
| x | int | player slot | Session | The player who would buy |
| a, i | int | 0–7 | this system's data | Area index |
| k | int | 2–4 | this system's data | Pond order in its area (1 is the home pond, owned with the area) |
| owned, owned_area | bool | — | this system's save section | Whether the party owns the pond or area |
| has_reached | bool | — | Fishing Log & Unc (rule 6) | The milestone key is in player x's milestone set: 9 entries for a pond, 36 for an area (registry `non_legend_entries_per_pond`) |
| exists(i+1) | bool | — | data | The data has an area after i |

**Output Range:** true or false. At most one picture per area and one ticket overall are for sale at a time, because each needs its predecessor owned and itself not owned.
- `has_reached` never goes false, even when an update adds entries (Fishing Log Edge Cases), so nothing ever drops back off sale.
- At area 7, `exists(8)` is false, so no ticket shows.

**Example:** a guest has logged all 9 at Lil' Puffin' Pond and the host has logged 6. The party owns pond 1 only. `picture_for_sale(guest, 0, 2)` is true and `picture_for_sale(host, 0, 2)` is false. The guest buys Lake Winnipe-SMOKE-ee for $250 (Economy Formula 6) and it is pinned for both.

### Prices (Economy Formula 6, referenced, not redefined)

`picture_price = picture_base × area_mult[a]` and `ticket_price = ticket_base × area_mult[a_next]`. For this system, `a` is the area index of the picture's pond and `a_next` is `i + 1`.
- A North East picture costs $250, so the three pictures total $750.
- The Mid Atlantic ticket costs $1,250 (`ticket_base` × `area_mult`[1] 1.25, the +25%).
- Across the game there are 24 pictures and 7 tickets.

Economy says a picture is a little over half a day of Top Shelf income, and a ticket about three days.

### Boundary findings (systems-designer lens)

- Formula 1 depended on Day, Night & Sleep's `warn2_lead_s` (30–120 s). Below 55 s (the 50 s budget plus the 5 s margin), "Last call" would not cover a level built to the limit. The load check above closes this (owner decision 2026-12-18).
- Formula 2: no inputs break it. There are no feedback loops: owning more ponds does not raise income, because later areas raise prices and fish values by the same `area_mult`.
- Anything that slows paddling (a capsize, a hit's paddle hold, a co-op bump) eats into Formula 1's 10 s margin: see Edge Cases.

## Edge Cases

**Buying**
- **If two players press Buy on the same picture or ticket at once** (co-op): the host handles them in arrival order. The first buys it. The second is refused with "Already on the Map" (or "Already got that ticket") and is not charged.
- **If the buyer cannot afford it**: the price shows dimmed. A press is refused with Economy's "Not enough cash: $[price]", and nothing changes.
- **If a Buy, Go, Head home or Fly arrives while a trip is underway** (Travelling or Placing): it is refused, nothing changes, and no message shows (the screen is covered).
- **If `pond_completed` fires while a player has the Map open**: that pond's state updates on the open screen. A Locked picture turns For sale without reopening the Map.
- **If a data update adds fish to a pond the player already completed**: the picture stays for sale or owned, because `has_reached` never goes false (Formula 2). Nothing already bought is taken back.
- **If a data update adds or reorders ponds**: ownership is kept by pond id. A pond that is owned stays owned even if the one before it is not, and rule 4 only decides what is *for sale*. Owned ids that are no longer in the data load inert (ADR-0004) and come back if the data returns.

**Trips**
- **If the host starts a trip (Go, Head home or Fly) while any player has a catch in progress** (from the bite until the fish is landed or lost, a tangle included): the trip is **held**, not refused (owner decision 2026-12-20). The host sees "[name] has a fish on. Heading out after." While the trip is held, no player can start a new cast ("[host]'s heading out"), and it starts on the first frame no one has a fish on. A held trip is dropped if the host cancels it (pressing the same control again) or an overnight starts. During the midnight grace, a held trip never starts: when the last catch ends, the overnight starts and drops it (rule 12 takes the party home). **While a trip is held, no waiting line reaches FISH ON** (owner decision 2026-12-20, as Bite Timing rule 14 does after midnight): lines already out stay in the water and can bite again once the hold ends or is dropped, so the hold is bounded by the catches already in progress. A trip never costs anyone a fish, and a guest who keeps casting cannot keep the party out past "Last call", so rule 11 holds in co-op too (Pillars 2 and 5).
- **If a guest is far across the pond when the host heads home**: the guest travels too, with their stringer and Cooler, and is placed at their own slot's berth at the home dock.
- **If the destination level fails to load, or has no put-in or arrival point** (Scene Flow rule 14, AC-36): the party stays at the origin with the current pond unchanged, and the HUD line shows "Couldn't load [pond or area]. Your save is untouched." Nothing is charged, because trips have no fare, and a purchase made earlier stays made.
- **If a pond picture or loading-card picture is missing**: the Map shows the pond's pun name on the Plate, as Scene Flow does for the card. A missing picture never blocks Go.
- **If Go is pressed for the home pond**: it cannot be, since the home pond shows "You're here" with no button.
- **If Fly is chosen on the water, in the kayak on the home pond, or at a put-in**: Joe shows "Head home first" (on a pond level) or "Get out first" (in the kayak on home water). Nothing is sent.
- **If the player arrives at a put-in**: they are placed in the kayak at the launch point, facing out, in the end state of a push-off. Player Controller's `place` puts a player on foot with the kayak at its berth, so **a kayak placement is an owed change to Player Controller** (rule 17).
- **If a quit request arrives during a trip**: it is queued and runs when the trip returns to Idle, saving the arrived level's area (Scene Flow rule 9, Save/Load rule 6). Whether a long load outlasts `quit_wait_cap_s` stays open (Open Questions).

**Midnight and the trip home**
- **If midnight comes while the party is on a pond level**: the midnight grace runs as normal (Day, Night & Sleep rule 6). Then every player drifts off and wakes in their bed in the current area's shack, and the overnight loads the home level behind its cover (rule 12). Fish outside The Drop Box spoil.
- **If the overnight falls due during a trip** (a same-frame race in solo, since time stops in Cover, Scene Flow rule 7; in co-op a party Travel stops the clock, Multiplayer rule 11): a Travel is not a kind the overnight cancels (Scene Flow rule 15 cancels only push-off and climb-out cutscenes). The overnight is refused and asks again on `transition_finished` (Day, Night & Sleep rule 9). The trip finishes, then the overnight runs; if the party is now on a pond level, it loads home (rule 12).
- **A blackout cannot happen on a pond level**: beer is drunk only at the fridge, in the shack (Hunger, Munchies & Drunk rule 12). A blackout is not an overnight and places only the player who blacked out (its rule 13), so this system is not involved.
- **If a player capsizes or stops to smoke on the way home**: a capsize costs `capsize_duration_s` and a hit `hit_hold_s` (Player Controller, Chill Meter & Smoking). Formula 1's 10 s margin covers about one of each. A player who loses more than that may drift off before reaching the box, and the cost is soft: fish outside the box spoil and sell at the Quick Sell price (Pillar 2).
- **If the player is high when they travel**: the Chill Meter carries on. Arriving at the new pond raises `pond_changed(old, new)`, and Chill Meter & Smoking lapses the YAK LOCK bonus with `left_pond` (its edge case). A strain from the old pond counts as foreign on the new one.

**Saves and sessions**
- **If a game is saved on a pond level**: a Repack puts the party in that area's shack, with the current pond set to the home pond (rule 15). The slot summary still names the saved pond.
- **If a save names a pond or area that the data no longer has**: Save/Load AC-28 applies. A missing pond means the area's shack; a missing area means the North East shack. One warning is logged.
- **If a guest joins while the party is on a pond level**: the guest arrives at that level's join point. **Pond levels need a `join_point`**, like ADR-0007's area scenes (owed; provisional, Multiplayer).
- **If the host leaves while the party is on a pond level**: the session ends for everyone as Multiplayer defines. Nothing in this system's save section changes.
- **If a guest buys a picture or ticket**: the guest pays from their own wallet in the host's save (Economy rule 1). The guest's own saves are untouched (brief), and the pond or area belongs to the host's save.

## Dependencies

**This system depends on (upstream)**

| System | Hard / Soft | What it needs | Lists Travel back? |
|---|---|---|---|
| Fishing Log & Unc (Approved) | Hard | `has_reached("pond:…")` / `("area:…")` per player; `pond_completed`, `area_completed` | Yes (its Dependencies row) |
| Economy (Approved) | Hard | `picture_price`, `ticket_price` (Formula 6); `spend` | Yes, but rule 13's gate is wrong (owed) |
| Scene Flow & Loading (Approved) | Hard | The Travel kind: cover, load, `on_area_ready`, `transition_finished`, failure | Yes, as provisional (owed updates) |
| Player Controller (Approved) | Hard | `place` on foot; a **kayak placement** at a launch point | No (owed) |
| Save/Load (Approved) | Hard | A world section registration | Yes |
| Day, Night & Sleep (Approved) | Hard | When the overnight starts (rule 12); `warn2_lead_s` for the load check | Only via its OQ9 (owed) |
| Fish Database & Spawn Tables (Approved) | Soft | Each pond's area; 9 per pond, 36 per area | Yes |
| Interaction (E) (Approved) | Soft | The Map and Head home as interactables | Yes for the Map; Head home missing (owed) |
| Flip Phone & FishMail *(In Review, provisional)* | Hard for areas | Joe's screen hosts the ticket and Fly | Provisional |
| Multiplayer *(In Design, provisional)* | Soft | Who is host; join and leave; the host answering requests | Provisional |

**Systems that depend on this one (downstream)**

| System | Hard / Soft | What it reads |
|---|---|---|
| Lost Legends *(In Review)* | Hard | `current_pond`, `current_area`; `pond_changed` (its lapse); each area's pond order (the Map's order, for its key-pond wrap) |
| Bite Timing (Approved) | Soft | `current_pond` (replaces "the scene's pond id", its OQ6) |
| Chill Meter & Smoking (Approved) | Soft | `current_pond`; `pond_changed` (the bonus lapse) |
| Audio (Approved) | Soft | The trip's destination area (soundtrack slot); the pond, for ambience |
| Deliveries & Drop Box (Approved) | Soft | Which shack the party is in (one box per save, its rule 1) |
| HUD & Catch Banner (Approved) | Soft | Refusal and failure lines |
| Main Menu & Intro (Approved) | Soft | The saved area, for its OQ1 (which diorama) |
| Fishing Log & Unc (Approved) | Soft | Reachable ponds and whether the next picture is bought, both arriving via the phone (its rules 11 and 12) |
| Flip Phone & FishMail *(In Review)*; Home & Dock Menus *(Approved)* | Hard / Hard | Joe's list (areas with state); the Map screen's data: each pond's state, picture, name and price, plus the Buy and Go requests and their refusals (Home & Dock Menus draws the screen, provisional) |

**Changes owed to other docs** (not made here)
1. **Economy** — rule 13 and its Dependencies rows: change the gate from "the Legendary caught" to all 9 of the previous pond (`has_reached`), and from "36 species" to 36 entries (cross-GDD review D-34).
2. **Scene Flow & Loading** — Travel is no longer provisional:
   - pond trips use the push-off cutscene, Head home uses the climb-out, and Fly uses a flight cutscene;
   - the loading card names the pond for a pond trip;
   - the overnight loads the home level when the party is on a pond level (rule 12); the home level finishes loading before Day, Night & Sleep's wake-up save and `wake_in_bed`. If that load fails (owner decision 2026-12-20: the day is kept, Pillar 2), the overnight's steps and the wake-up save still run, the save naming the home pond, and the game goes to the main menu with "Couldn't load [area]. Your save is untouched."; loading the save again lands the party in the shack;
   - rule 15: a Travel is not cancellable by the overnight; the forced overnight waits for `transition_finished`;
   - Open Questions 5 and 6 are answered.
3. **Player Controller** — a kayak placement at a launch point (the end state of a push-off) beside `place`; list Travel as a dependent.
4. **Day, Night & Sleep** — the load check gains `warn2_lead_s ≥ trip_home_budget_s + last_call_margin_s`; Open Question 9 is answered by Formula 1; wake-in-bed reads Travel's current area; list Travel.
5. **Interaction (E)** — a "Head home" row (pond levels, owner Travel) beside the Map.
6. **Save/Load** — Open Question 1 is answered for unlocks: owned ponds and areas are world state; AC-6 and AC-28 can be unblocked.
7. **Bite Timing** — Open Question 6 is closed. **Chill Meter & Smoking** — `left_pond` comes from `pond_changed`. **Audio** — Travel is no longer "not designed". **Deliveries & Drop Box** — Open Question 1 is answered (one box; rule 1 stands).
8. **ADR-0007** (amendment, not a GDD) — the "area scene" vocabulary versus pond levels. A pond level has no bed or wake points, so the area check must allow it; it needs a put-in, a `join_point` and berths. A shack needs arrival points for Fly.
9. ✅ *Done 2026-12-19 (Multiplayer rule 13).* **Multiplayer** (from the design review, 2026-12-18; owner kept Travel's side of both) — its Travel rules: any player who has earned a picture or ticket buys it with their own log and cash (not host-only from the host's wallet); a host's trip is refused while anyone has a fish on, so `travel_grace_s` and Formula 5 go (**revised 2026-12-20, owner decision: the trip is held, not refused; while held no player can start a cast, and it starts when no one has a fish on; done 2026-12-20 in Multiplayer rule 13, its owed edit 16**); the guest's dimmed line reads "[host] picks the pond" (Home & Dock Menus uses the same).
10. ✅ *Done 2026-12-19 (Flip Phone renamed the guest item "Bounce" and uses "owned").* **Flip Phone & FishMail** — a guest's Turn & Burn item is labelled "Head home", the same words as this system's put-in prompt; one of the two needs another label. Joe's "unlocked" state is this GDD's "owned".
11. ✅ *Done 2026-12-20 (Lost Legends rules 7 and 14).* **Lost Legends** — the leave-pond lapse reads `pond_changed(old, new)` (its draft names it `left_pond`); the pond order is this system's data, and its load check refuses a pond listed twice or left out (rule 1, AC-1; Lost Legends' owed edit 10).
12. **Registry** — `warn1_lead_s`'s note ("should cover the worst-case return trip") is superseded: rule 11 puts the trip home inside "Last call" (`warn2_lead_s`). Register `trip_home_budget_s`, `last_call_margin_s` and Formula 1 (`reach_max_m`), and add `pond-area-travel.md` to `travel_price`'s `referenced_by`.
13. **Casting & Tangle** (owner decision 2026-12-20) — `fish` is refused while the host's trip is held (Edge Cases, a held trip), with "[host]'s heading out"; list Travel as a soft dependency for that gate. **HUD & Catch Banner** — the two new lines, "[name] has a fish on. Heading out after." and "[host]'s heading out".
14. ✅ *Done 2026-12-20.* **Flip Phone & FishMail** rule 11: Fly is allowed On foot anywhere on a home level (shack, porch, path or dock; rule 13), and Fly's applied outcome carries `held` or `departing` (its owed item 17 asks this system to send it at acceptance).
15. **Bite Timing** (owner decision 2026-12-20) — while Travel's trip is held, no waiting line reaches FISH ON, as its rule 14 does after midnight; lines can bite again once the hold ends or is dropped. List Travel as a soft dependency for that gate.

## Tuning Knobs

| Knob | Default | Safe range | What it changes | Too low | Too high |
|---|---|---|---|---|---|
| `trip_home_budget_s` | 50 s | 20–110 | How far a pond can reach from its put-in (Formula 1): 198 m at the defaults | Ponds become small puddles around the put-in | "Last call" stops covering the trip home; the load check refuses it against `warn2_lead_s` |
| `last_call_margin_s` | 5 s | 3–20 | The minimum slack the load check demands between "Last call" and the trip home (`warn2_lead_s` ≥ budget + margin) | Kayak acceleration and one hit eat the margin; a player who turns for home at "Last call" can miss the box | Forces a smaller budget or a longer "Last call" |

Measured, not tuned: `dock_to_box_s` (walk path ÷ `walk_speed`, per home level) and `reach_m` (per pond level), both checked by the area check. Prices are Economy's knobs (`picture_base`, `ticket_base`, `area_mult`); paddle speed is Player Controller's (`paddle_max_base`).

## Visual/Audio Requirements

The `art-director` and `audio-director` lenses were not consulted (lean mode): review manually before production.

- **The Map:** a folded paper road map of the area, pinned to a corkboard on the shack wall. The four ponds are chunky instant-photo pictures (Pillar 4: one memorable feature, no fine detail).
  - Owned ponds carry a red pushpin.
  - The pond for sale sits behind a hand-written price tag in Label Cream `#E4DCB8`.
  - A locked pond is an empty pin hole with a pencil outline of the pond.
- **Buying:** the pin is pushed in with a "thock" and a cash-register "cha-ching". It is the only celebratory beat; the trip itself is a separate choice (rule 6).
- **The put-in dock:** a small, chunky wooden put-in on each pond, with one regional feature you can read from the launch point (a few real-place details per pond, Pillar 3). Arrival faces the player toward the pond's best view.
- **The loading card:** Scene Flow's card with the pond's pun name and its Map picture at dusk.
- **The flight cutscene** (placeholder in Alpha): a little prop-plane silhouette crosses the paper map along a dotted line, from the old area to the new one. It is about 4 s and skippable like the push-off. Audio: a propeller drone under the loading bed.
- **Audio:** a paper rustle when the Map opens; each area's soundtrack slot follows the arrival area (Audio rule 12); each pond has its own ambience beds (Audio Open Question 6 decides whether they are shared per area).
- **AC-22** (Visual) — **GIVEN** each North East pond level and the flight cutscene, **THEN** a screenshot of the arrival view from the put-in and one of the flight cutscene are retained in `production/qa/evidence/`.

📌 **Asset Spec** — after the art bible is approved, run `/asset-spec system:pond-area-travel` for the Map, the put-in docks and the flight cutscene.

## Game Feel

- **Go is one press**, with no confirm, because a trip costs nothing and can be undone by Head home. **Buy has one confirm step** ("Buy Lake Winnipe-SMOKE-ee for $250?"), because spending cannot be undone (owner decision 2026-12-18).
- The Map opens with no load and no animation longer than the paper rustle; it should feel like looking at a wall.
- **The trip home should feel like paddling in at sunset, not a commute.** The target is 50 s or less from the farthest water (Formula 1). Playtest question: does paddling back to the put-in feel like a chore? If so, the fallback is a phone "Head home" after "Getting late" (the option rejected on 2026-12-18), not a bigger budget.
- The first view of a new pond is the reward for the purchase, so level design frames it.

## UI Requirements

The `ux-designer` lens was not consulted (lean mode): review manually before production.

- **Map screen** (drawn by Home & Dock Menus from this system's data, provisional; Home & Dock Menus shows it look-only at the Vertical Slice): four pond cards in order, plus the player's cash. It works with mouse, keys and gamepad focus, Back closes it, and it follows the UI scale setting. **States are told apart by shape and text, not colour alone** (pin, price tag, pin hole; colourblind backups per the art bible §4). The locked hint reads "Log all 9 at [previous pond]". A guest sees "[host] picks the pond" in place of Go.
- **Joe** (the Flip Phone owns the frame): owned areas, each with "Fly" or "You're here", and below them the next ticket with its price and "Buy" when it is for sale.
- **Prompts:** "Open" on the Map and "Head home" at the put-in berth, both through Interaction (E).
- **HUD lines:** "Not enough cash: $[price]", "Log all 9 at [pond] first", "Already on the Map", "[name] has a fish on. Heading out after.", "[host]'s heading out", "Couldn't load [place]. Your save is untouched." HUD & Catch Banner owns where they rank.

> **📌 UX Flag — Pond & Area Travel**: this system has UI requirements. In Pre-Production, run `/ux-design` for the Map screen (and Joe's screen with the Flip Phone) before writing epics. Stories that reference this UI should cite `design/ux/[screen].md`, not this GDD.

## Cross-References

| Document | What is referenced | Used for |
|---|---|---|
| Game brief (`design/game-brief.md`) | Home (the Map), Progression (unlock chain steps 4–5), Menus (Joe), Multiplayer | Rules 3–7, 13, 16 |
| Game concept (`design/gdd/game-concept.md`) | Pillars 1–5; the Session-level and Long-term loops | Rule 6; Formula 1; Visual/Audio |
| Content file (`design/catch-n-burn/content-areas-fish-strains.md`) | Area 1 ponds; Area 2 Pond 2-1 | Names, order, AC-2 and AC-13 |
| Fishing Log & Unc | Rule 6 (milestones, `has_reached`), rules 11–12 | Formula 2; rules 4–5 |
| Economy | Rules 1, 3, 13; Formula 6 | Prices, `spend`, D-34 |
| Scene Flow & Loading | Rules 4, 7, 9, 10, 13–16; Open Questions 5, 6, 12 | Rules 8, 10, 12, 13 |
| Save/Load | Rules 6, 7; AC-6, AC-28; Open Question 1 | Rule 15; Edge Cases |
| Day, Night & Sleep | Rules 4, 6, 9; Open Question 9 | Rules 11–12; Formula 1 |
| Player Controller | Rules 17, 19–20; `paddle_max_base` | Formula 1; placement |
| Chill Meter & Smoking | Rule 6; the leaving-the-pond edge case | Edge Cases |
| Interaction (E) | Rules 7, 15 | The Map, Head home |
| Deliveries & Drop Box | Rule 1; Open Question 1 | One box per save |
| Audio | Rule 12; Open Question 6 | Visual/Audio |
| ADR-0004, ADR-0007, ADR-0008, ADR-0013, ADR-0015 | Data policy; area scenes; save sections; background loading; net authority | Rules 1, 8, 15, 16 |

## Acceptance Criteria

The `qa-lead` lens was applied (coverage, testability, boundaries, cross-system checks, story type). Every core rule and both formulas have at least one criterion.

- **AC-1** (Logic, rule 1) — **GIVEN** travel data in which a pond names an area Fish Database does not have, or an area has no home level, **WHEN** the data loads, **THEN** the load is refused with a message naming the id (ADR-0004, policy `refuse`). **GIVEN** an area order listing a pond twice or leaving one out, **THEN** the load is refused naming that pond.
- **AC-2** (Logic, rule 3) — **GIVEN** a new game, **THEN** the owned areas are {North East} and the owned ponds are {Lil' Puffin' Pond}. **GIVEN** the Mid Atlantic ticket is bought, **THEN** the Mid Atlantic and Lake Hop-a-BONG are both owned.
- **AC-3** (Logic, rule 4, Formula 2) — **GIVEN** only pond 1 owned and 8 of its 9 non-Lost-Legend entries logged, **THEN** pond 2 is Locked. **WHEN** the 9th is landed, **THEN** pond 2 is For sale, and pond 3 is Locked even if a fixture has all 9 of pond 2 logged. **GIVEN** any area, **THEN** pond 1 is never For sale.
- **AC-4** (Logic, rule 5, Formula 2) — **GIVEN** the North East owned and `has_reached("area:north_east")` false, **THEN** Joe shows no ticket. **WHEN** it becomes true, **THEN** the Mid Atlantic ticket is for sale at 125,000 cents. **GIVEN** data with one area only, or area 7 complete, **THEN** no ticket is shown.
- **AC-5** (Logic, rule 6) — **GIVEN** pond 2 For sale, **WHEN** Buy is pressed and the confirm is backed out of, **THEN** nothing changes and `spend` is never called. **GIVEN** pond 2 For sale and the buyer holding 30,000 cents, **WHEN** Buy and confirm, **THEN** pond 2 is owned, the buyer holds 5,000, `pond_bought` is raised once, and the current pond is unchanged. **GIVEN** 24,999 cents, **THEN** it is refused, nothing changes and no event is raised. **GIVEN** pond 2 Locked, **THEN** it is refused and Economy's `spend` is never called.
- **AC-6** (UI, rule 7) — **GIVEN** a fixture with one pond in each state (Here, Pinned, For sale affordable and unaffordable, Locked), **WHEN** the Map opens, **THEN** each shows as rule 7 says, and a screenshot is retained in `production/qa/evidence/`.
- **AC-7** (Integration, rule 8) — **GIVEN** pond 2 owned and the player in the shack, **WHEN** Go, **THEN** Scene Flow receives a Travel request with the pond 2 level and the `put_in` entry. During Hold `current_pond` still reads pond 1. After Reveal the player is in the Kayak state at the put-in's launch point and `current_pond` reads pond 2.
- **AC-8** (Logic, rules 2 and 9) — **GIVEN** each pond level, **WHEN** the area check runs, **THEN** it has a launch point, a berth per slot, a Head home interactable and a `join_point`, and no Map, Tackle Box, Cooler, bed or Drop Box.
- **AC-9** (Integration, rule 10) — **GIVEN** the player in the kayak on a pond level with 3 fish on the stringer, **WHEN** `at_berth` is true for the put-in berth, **THEN** the prompt reads "Head home". **WHEN** pressed, **THEN** after Reveal the player is on foot at the home dock's disembark point with the kayak at its berth, 3 fish on the stringer and `current_pond` = the home pond.
- **AC-10** (Logic, Formula 1) — **GIVEN** the defaults (budget 50, `dock_to_box_s` 6, `v_min` 4.5), **THEN** `reach_max_m` = 198. **GIVEN** a level with `reach_m` 199, **THEN** the area check refuses it; with 198 it passes. **GIVEN** `warn2_lead_s` 54, a budget of 50 and `last_call_margin_s` 5, **THEN** the config is refused; with 55 it is accepted. **GIVEN** `dock_to_box_s` ≥ the budget, **THEN** the config is refused.
- **AC-11** (Playtest, rule 11) — **GIVEN** each North East pond level, the Rental kayak and the "Last call" banner showing, **WHEN** a tester starts from the water farthest from the put-in and heads straight home, **THEN** their fish are in The Drop Box before midnight. The time is recorded, and should be under 50 s.
- **AC-12** (Integration, rule 12) — **GIVEN** the party on pond 3 at 23:59 with no catch in progress, **WHEN** midnight comes, **THEN** every player wakes in bed in the home shack on day + 1, `current_pond` is the home pond, `pond_changed(pond_3, home pond)` is raised exactly once, the wake-up save's slot summary names the home pond, and fish that were outside The Drop Box are spoiled. **GIVEN** a save made on pond 2, **WHEN** Repacked, **THEN** `current_pond` is the home pond and no `pond_changed` is raised.
- **AC-13** (Integration, rule 13) — **GIVEN** the North East and Mid Atlantic owned and the player on foot in the North East shack, **WHEN** Fly to the Mid Atlantic, **THEN** the player is placed at the Mid Atlantic shack's arrival point, `current_area` is the Mid Atlantic, `current_pond` is Lake Hop-a-BONG, and Audio is given the Mid Atlantic as the destination. **GIVEN** the player in the kayak, **THEN** Fly shows "Get out first" and no request is sent.
- **AC-14** (Logic, rule 14) — **GIVEN** a trip from pond 1 to pond 2, **THEN** `pond_changed(pond_1, pond_2)` is raised exactly once, at placement, and Bite Timing's next catch request names pond 2. **GIVEN** the trip fails, **THEN** no `pond_changed` is raised.
- **AC-15** (Logic, rule 15) — **GIVEN** owned ponds {1, 2}, the North East owned and `current_pond` pond 2, **WHEN** saved and Repacked, **THEN** the owned sets are equal, the party is in the North East shack, `current_pond` is pond 1, and the slot summary names pond 2.
- **AC-16** (Integration, rule 16, provisional) — **GIVEN** a host and a guest in the shack, **WHEN** the guest presses Go, **THEN** nothing is sent and "[host] picks the pond" shows dimmed. **WHEN** the host presses Go, **THEN** both are placed at their own slots' launch points. **GIVEN** a guest with the 9 logged and 30,000 cents, **WHEN** the guest buys, **THEN** the guest's wallet loses 25,000, the pond is owned in the host's save, and the guest's own save files are unchanged.
- **AC-17** (Logic, edge case) — **GIVEN** two Buy requests for the same picture in one frame, **THEN** exactly one charge is made and the second request gets "Already on the Map".
- **AC-18** (Logic, edge case) — **GIVEN** any player with a catch in progress, **WHEN** the host presses Go, Head home or Fly, **THEN** the trip is held with "[name] has a fish on. Heading out after." and no request reaches Scene Flow; **WHEN** another player then presses `fish`, **THEN** no cast starts and they see "[host]'s heading out"; **WHEN** the last catch in progress lands or is lost, **THEN** the trip's request reaches Scene Flow on that frame; **WHEN** the host presses the control again while held, **THEN** the held trip is dropped and casting is allowed again. **GIVEN** a held trip, **WHEN** an overnight starts, **THEN** it is dropped and no Travel request is sent. **GIVEN** the midnight grace with a held trip, **WHEN** the last catch ends, **THEN** the overnight starts and no Travel request is sent. **GIVEN** a held Go, **THEN** Home & Dock Menus gets `held`, then `departing` when it starts. **GIVEN** a held trip and another player's line waiting, **WHEN** that line's bite timer elapses, **THEN** no FISH ON is raised until the hold ends.
- **AC-19** (Logic, edge case) — **GIVEN** a fake loader that fails a Go, **THEN** the party stays at the origin, `current_pond` is unchanged, and "Couldn't load [pond]. Your save is untouched." shows on the HUD line.
- **AC-20** (Logic, edge case) — **GIVEN** a save owning a pond id that the data no longer has, **THEN** it loads inert with one warning. **GIVEN** a completed pond 1 that gains a new entry in a data update, **THEN** pond 2 stays For sale.
- **AC-21** (Logic, States and Transitions) — **GIVEN** a trip in Travelling or Placing, **WHEN** Go, Head home, Fly or Buy arrives, **THEN** it is refused and nothing changes.
- **AC-23** (Logic, rule 13, Formula 2) — **GIVEN** data with three areas, the party in the North East, the North East owned, `has_reached("area:north_east")` true and the Mid Atlantic not owned, **WHEN** Joe's list is read, **THEN** the North East is **current**, the Mid Atlantic is **for sale** at 125,000 cents and the third area is **locked** with "Log all 36 in Mid Atlantic". **WHEN** the Mid Atlantic ticket is bought, **THEN** it is **owned** with "Fly" and the third area stays locked.
- **AC-24** (Integration, rules 13 and 16, provisional) — **GIVEN** a host and a guest on foot in the shack with the Mid Atlantic owned, **WHEN** the guest chooses Fly, **THEN** nothing is sent and "[host] picks the pond" shows dimmed in its place. **WHEN** the host chooses Fly, **THEN** both are placed at their own slots' arrival points in the Mid Atlantic shack.

**Gaps found by the `qa-lead` lens:**
- Whether paddling back to the put-in feels like a chore is a playtest question (Game Feel), not a criterion.
- AC-16 can only use fakes until the Multiplayer GDD exists.
- The flight cutscene's look is covered by a screenshot criterion in Visual/Audio Requirements.

## Open Questions

| # | Question | Owner | By |
|---|---|---|---|
| 1 | **ADR-0007 amendment:** the "area scene" vocabulary versus pond levels; the area check for a level with no shack; put-in, `join_point` and shack arrival markers | technical-director | Before the first Travel story |
| 2 | **A quit during a Travel vs `quit_wait_cap_s`** (Scene Flow Open Question 12). Recommendation: count the wait from `load_finished`, not the request | game-designer with Save/Load | Before the first Travel story |
| 3 | **Map screen ownership** (provisionally answered 2026-12-18 from the Home & Dock Menus session's notes): Home & Dock Menus draws it; this system publishes each pond's state (their "Open" = this GDD's "Pinned"), answers the Map's query and use, and accepts Buy and Go. Confirm when both GDDs are reviewed | Home & Dock Menus GDD | When both are reviewed |
| 4 | **Joe's screen**, and that Joe appears on the phone at Alpha | Flip Phone & FishMail GDD | Alpha |
| 5 | **Co-op travel is provisional:** host-only trips, the guest's dimmed Go, the join point on pond levels | Multiplayer GDD | Alpha Phase 3 |
| 6 | Should a purchase give a cosmetic, or a text from Unc? (`pond_bought`, `area_bought` exist) | Cosmetics; Flip Phone & FishMail | Full Vision |
| 7 | **The Pond 2-1 stretch** needs a Mid Atlantic home level (a regional shack and dock), not just a pond | Owner / producer | Alpha planning |
| 8 | Is paddling back to the put-in a chore? (Game Feel fallback) | Playtest | First Alpha playtest |
| 9 | A pun caption on the loading card (Scene Flow Open Question 9) | writer with art-director | Art pass |
