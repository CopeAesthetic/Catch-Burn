# Lost Legends

> **Status**: Approved — third `/design-review` 2026-12-20 (lean, fresh context): APPROVED, 0 blocking; its 5 recommended and 3 nice-to-have items applied after approval, not re-reviewed. Second review 2026-12-20: NEEDS REVISION, 1 blocking (the "they're awake" text against Flip Phone rule 21) and 6 recommended, all applied 2026-12-20 (owner decision: the riddles ride on Unc's `area_completed` text). First review 2026-12-18: NEEDS REVISION, 2 blockers and 6 recommended, applied the same day. Designed 2026-12-18 (guided, lean). (`design/gdd/reviews/lost-legends-review-log.md`).
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode.
> **Author**: owner + Claude (design-system, guided, lean)
> **Last Updated**: 2026-12-20
> **Last Verified**: 2026-12-20
> **Implements Pillar**: Pillar 1 (The High Is the Progression), Pillar 3 (Real Fish, Real Places, Pun Names), Pillar 2 (Chill First, Never Punishing)

## Summary

Lost Legends is each area's victory lap: once a player has logged an area's 36 ordinary fish, its four mythic fish wake up, and each one is hooked by smoking the next pond's Top Shelf at its pond, fought on the hardest needle, then photographed and released to unlock that pond's Straight Fire strain. It owns only the per-player Lost Legend due flag (when it is raised, spent and lapses) and Unc's hint, and gates nothing else. Read it for anything about how a Lost Legend opens, is hooked, or can be caught again.

> **Quick reference** — Layer: `Feature` · Priority: `Alpha` · Key deps: `Fishing Log & Unc; Strains & Unlock Chain; Chill Meter & Smoking; Bite Timing; Fish Database & Spawn Tables; Pond & Area Travel (provisional)`

## Overview

Lost Legends is each area's victory lap: four mythic fish, one per pond, that stay hidden until the player has logged that area's other 36 fish. Each is a real extinct, vanished or folklore fish of that exact water. In the North East they are the Silver Trout, the Sunapee Trout, the Connecticut River's native Atlantic salmon, and Champ. To hook one, the player fishes its pond while high on the **Top Shelf of the next pond in the area**, and the fourth pond wraps around to the first. Any hit of that key strain at that pond raises the pond's **Lost Legend due** flag for that player, and the next fish to bite is the Legend. It fights on the Reel-in Needle with the hardest numbers in the game. Losing it costs nothing: the flag stays up and the next bite is the Legend again. Once landed it is photographed and released, never kept or sold. The photo goes into Unc's log, and that log entry unlocks the pond's **Straight Fire** strain. A Legend can be hooked again at any time to chase a heavier photo. This system owns only the route: when the flag is raised, lowered and spent, for each player. It gates nothing. No pond, area, sale or ordinary fish's odds depend on it (brief, decided 2026-11-16). Without it a finished area ends on a shrug, and Straight Fire, the top of the strain ladder, has no way in.

## Detailed Design

### Core Rules

1. **One Lost Legend per pond.** Each pond's Lost Legend is its one rarity-5 entry in Fish Database & Spawn Tables (`lost_legend(pond)`; Fish Database rule 1). This system adds no fish data. It owns the route to each Legend, for each player.
2. **A Legend opens with its area** (owner decision 2026-11-16). A pond's Legend is **open** for a player when Fishing Log's `has_reached("area:<area_id>")` is true for them, meaning every non-Lost-Legend entry in the area is logged (36 in a full area). Once open, it never closes: the key is never removed (Fishing Log rule 6). The live moment is Fishing Log's `area_completed(area)`; on a load, `has_reached` is read silently and nothing is announced.
3. **The key strain** (brief, Progression). Each pond's key is the **Top Shelf of the next pond in its area**, wrapping from the last pond to the first (Formula 1): `key_strain(p) = strain_of(key_pond(p), 3)` (Strains & Unlock Chain rule 12). The area's pond order is Pond & Area Travel's pond order, 1 to 4 with pond 1 the home pond (its rule 1; *provisional* until that GDD is approved, and until it exists, the order the area's ponds are listed in the data). An area with fewer ponds wraps the same way (owner decision 2026-12-18), so in the one-pond Vertical Slice data Lil' Puffin' Pond is its own key and Trout Runtz opens Silver Trout. In the North East: Silver Trout ← Ice Cream Cast, Sunapee Trout ← Garlic Cane Pole, Native Connecticut River Atlantic Salmon ← Chem-Dogfish, Champ ← Trout Runtz.
4. **A hit of the key strain raises the flag** (owner decision 2026-12-18: any hit, no Chill threshold). When Chill Meter & Smoking reports a hit for a player, this system raises that player's **Lost Legend due** flag for pond `p` and emits `lost_legend_raised(player, p)` if all of these hold (Formula 2):
   - the player's current pond is `p`;
   - `p`'s Legend is open for them (rule 2);
   - after the hit, their strain in effect is `key_strain(p)`;
   - the flag is down.

   A hit reaches this system in one of two ways (owner decision 2026-12-18, design review):
   - the player's own hit: Chill's `smoked(player, strain, …)` (Chill rule 3, step 4);
   - any change of their strain in effect to a strain: Chill's **`strain_in_effect_changed(player, strain)`**, raised whenever the strain in effect changes, for any cause. It covers a shared hit, which Chill applies under its rule 16 through a call and announces with no other event. This event is *owed by Chill* (edit 6).

   Being high on the key strain is not enough by itself: the hit must be taken at that pond. One hit raises at most one flag. An own hit that changes the strain raises both events; the second one finds the flag up and does nothing.
5. **The next fish is the Legend.** Bite Timing reads `lost_legend_due(player)` into every catch request (Bite Timing rule 7), and Fish Database gives that cast to the pond's Legend, ahead of the YAK LOCK bonus (Fish Database rule 1 of the answer order). The wait, shade and hook-set work as for any bite. This system never touches a cast.
6. **The flag is spent only when the fish is landed.**
   - When Bite Timing reports `lost_legend_spent(player)`, the flag goes down silently. Bite Timing sends it only for a landed fish (Bite Timing rule 11).
   - A missed hook-set, a fish lost on the needle, or a lost line (`hook_missed`, `lost`, `line_lost`) leaves the flag up, so the next bite is the Legend again (Pillar 2).
   - A spent report for a flag that is already down does nothing (Bite Timing Open Question 7).
7. **The flag lapses when the route breaks.** It is lowered, with `lost_legend_lapsed(player, reason)`, when:
   - the player's strain in effect changes to another strain (`strain_changed`: Chill's `strain_in_effect_changed`, from their own hit or a shared one; a change to none is left to `sobered` and `reset`, which give their own reason);
   - the meter reaches 0 (`sobered`);
   - the player's pond changes (`pond_changed`: Pond & Area Travel's `pond_changed(old, new)`, *provisional*);
   - a reset happens (`reset`: Day, Night & Sleep's `day_started` or Chill's `woke_in_bed`; Chill rule 13).

   If two reasons arrive for the same lowering (an overnight wake on a pond level raises both `pond_changed` and `reset`), the first to arrive gives the reason and the second finds the flag already down; on a pond level that is always `pond_changed`, since Travel raises it in the overnight's Hold, before `day_started` (Travel rule 14). Neither shows a HUD line. Time alone never lowers it. More hits of the key strain keep it up and raise nothing new.
8. **It fights on the standard needle** (owner decision 2026-12-18). A Legend fights with Reel-in Needle's rarity-5 numbers: 10 pulls, the fastest needle and the smallest zones, never a trophy (Reel-in Needle Formulas 1 and 2). There is no Legend-only mechanic. This answers Reel-in Needle Open Question 4.
9. **The reward belongs to the systems that already own it** (brief: Straight Fire plus a trophy photo). On landing:
   - Fishing Log logs the entry (`entry_logged` the first time) and shows its photo on Unc's screen (Fishing Log rules 3 and 12);
   - Strains & Unlock Chain unlocks the pond's Straight Fire from that `entry_logged` (Strains rule 7);
   - the HUD shows the pink LOST LEGEND banner with "Photographed and released" (HUD & Catch Banner);
   - Inventory never puts it on the stringer (Inventory rule 3), and Economy never sells it (Economy rule 4).

   This system adds no reward of its own. Cosmetics gives each Legend a framed photo (`photo:<entry>`) and each area's Legends a set piece (`legends:<area>`), read from Fishing Log's `entry_logged` (Cosmetics rule 4; provisional until Cosmetics is approved).
10. **It can be caught again, any time** (owner decision 2026-12-18). After the photo, the route works exactly as before. Each new key-strain hit at the pond raises the flag again, and Fishing Log counts the catch and records a heavier personal best (its edge cases). Nothing else fires again: no `entry_logged`, no Straight Fire unlock.
11. **Unc points the way** (owner decisions 2026-12-18 and 2026-12-20; *provisional* until Flip Phone & FishMail is approved).
    - Unc's **"they're awake"** riddles ride on the phone's Unc text for a live `area_completed(area)` (Flip Phone & FishMail rule 21, which owns the mapping of events to texts; owner decision 2026-12-20: one text, not two). This system publishes **`legend_riddle_ids(area)`**: one string id per pond, in pond order, one short riddle per Legend pointing at its key strain. The lines are the writer's. Fishing Log never emits `area_completed` on a load (it catches milestones up silently), so the riddles are never sent on a load. Each id is `legend_riddle:<lost_legend(p)>`, its text in Unc's content file with the tips. A load refuses content that lacks a riddle for a listed Lost Legend, naming the entry.
    - **Ask Unc** at a pond whose Legend is open and not yet logged can name the key strain plainly (owner decision 2026-12-18, design review): the request makes Fishing Log's `legend_route` tip fit, and Fishing Log Formula 3 chooses among fitting tips and quotes (about 70% when it is the only fitting tip, never the same line twice running). This system publishes **`legend_route(player, pond)`**: the key strain's id when `pond`'s Legend is open and not logged for that player, otherwise none. The Flip Phone puts it in the Ask Unc request beside the player's current pond, because the phone assembles that request and Fishing Log reads no other system for it (Fishing Log rule 11). Fishing Log owns a new tip condition, `legend_route`: the request carries a key strain. Its lines have a slot for the strain's name, and the lines are the writer's. Owed to Fishing Log (rule 11, Formula 3) and the Flip Phone.
    - Straight Fire is still never teased at The Guy (Strains rule 9).
12. **Each player has their own route** (Pillar 5). The flag, whether a Legend is open, and the logged photo are all per player.
    - In co-op the host holds every player's flag as plain state (ADR-0002, ADR-0015).
    - A guest's Legends open from their own record in the session's save (Save/Load rule 12).
    - A shared joint of the key strain raises the receiver's flag only if Chill makes it their strain in effect, which needs the strain to be unlocked for them (Chill rule 16), and so raises `strain_in_effect_changed`. A shared joint of another unlocked strain lapses the receiver's flag the same way (rule 7).
    - All of this is provisional until Multiplayer is designed.
13. **Nothing is saved.** "Open" is derived from the log. The flag always lapses on a reset, and a load places the player Sober in the shack (Chill rule 13; Save/Load rule 7). So this system registers no Save/Load section.
14. **Debug** (owner decision 2026-12-18).
    - From Alpha, Strains' `debug_unlock_straight_fire` is no longer needed for play (this system is not built in the Vertical Slice, where the toggle is still the way to Silver Smoke). It stays a dev-only test aid, unchanged, and release builds already refuse it (Strains rule 14).
    - This system adds a dev-only **`debug_lost_legend_due`**: a command that raises the flag for the player at their current pond, whatever is open or in effect. A debug-raised flag lapses only on `pond_changed`, `reset` or being spent, not on `strain_changed` or `sobered`, so QA can reach every Legend fight without logging 36 fish.
    - The command exists only in development builds: a release build does not register it, so it cannot be run there (owner decision 2026-12-18, design review). Unlike Strains' toggle it is not a setting, so there is nothing for a load to refuse.

### States and Transitions

**Per player, per pond: the Legend**

| State | Meaning | Enters when | Leaves when |
|---|---|---|---|
| **Hidden** | The area is not complete | Start | `area_completed` (or `has_reached` on load) → Open |
| **Open** | Can be hooked; not yet photographed | The area is complete | First landing (`entry_logged`) → Photographed |
| **Photographed** | Logged; Straight Fire unlocked | First landing | Never (repeats stay here) |

A Legend landed through the debug command before its area is complete goes from Hidden straight to Photographed (Fishing Log edge case: a Lost Legend landed before its area is complete).

**Per player: the flag**

| State | Enters when | Leaves when |
|---|---|---|
| **Down** | Start; spent; lapsed | A qualifying key-strain hit (rule 4) → Due(p); the debug command → Due(p, debug) |
| **Due(p)** | Rule 4 | `lost_legend_spent` → Down (silent); a lapse reason (rule 7) → Down, with `lost_legend_lapsed`; the debug command → Due(p, debug) |
| **Due(p, debug)** | The debug command (rule 14) | `lost_legend_spent` → Down (silent); `pond_changed` or `reset` → Down, with `lost_legend_lapsed` |

A player has at most one flag, always for their current pond.

### Interactions with Other Systems

| System | In (to this system) | Out (from this system) | Owner of the interface |
|---|---|---|---|
| Fishing Log & Unc | `area_completed`, `has_reached("area:…")`, `is_logged(lost_legend(p))` | The `legend_route` tip condition for Ask Unc (owed), fed by this system's `legend_route(player, pond)` through the phone's request | Fishing Log owns the record and the tips |
| Strains & Unlock Chain | `strain_of(pond, 3)` | — (Strains hears `entry_logged` itself) | Strains owns Straight Fire's unlock |
| Chill Meter & Smoking | Own hits (`smoked`), `strain_in_effect_changed` (owed: any cause, shared hits under its rule 16 included), `strain_in_effect`, `sobered`, `woke_in_bed` | — | Chill owns the meter and the strain in effect |
| Bite Timing | `lost_legend_spent(player)`, landed only | `lost_legend_due(player)` | Bite Timing builds the request |
| Fish Database & Spawn Tables | `lost_legend(pond)`; each pond's area | — (the flag reaches it through Bite Timing) | Fish Database owns entries and the answer order |
| Pond & Area Travel *(provisional)* | `current_pond` (world state, one per session; the whole home level counts as the home pond); pond order within the area; `pond_changed(old, new)` | — | Travel owns where the player is and the pond order |
| Day, Night & Sleep | `day_started` | — | Day, Night & Sleep |
| Flip Phone & FishMail *(provisional)* | — | `legend_riddle_ids(area)` for the phone's `area_completed` Unc text; `legend_route(player, pond)` for the Ask Unc request | The phone owns delivery and assembles the Ask Unc request |
| Reel-in Needle, HUD & Catch Banner, Inventory & Storage, Economy | — (they act on the catch result, not on this system) | — | Each owns its part of rule 9 |
| Multiplayer *(provisional)* | Shared hits, through Chill | Per-player flag as host state | Multiplayer |

## Formulas

*`systems-designer` lens applied in this conversation (lean mode runs it for Formulas). This system defines no rate, curve or price; its numbers are an index rule and a condition. No feedback loop: Legends gate nothing and pay nothing (Straight Fire's boosted odds and sale value are Strains', Fish Database's and Economy's).*

### Formula 1: Key pond

The key_pond formula is defined as:

`key_pond(p) = ponds(a)[(i(p) + 1) mod n(a)]`, where `a = area(p)`, and `key_strain(p) = strain_of(key_pond(p), 3)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p | pond id | any listed pond | data file (Fish Database) | The pond whose Legend is being hooked |
| a | area id | the area list | data file (Fish Database rule 10) | `p`'s area |
| ponds(a) | ordered list of pond ids | 1–4 ponds | Pond & Area Travel's pond order, 1 to 4 (its rule 1; *provisional; the data's list order until that GDD exists*) | The area's ponds, in order |
| i(p) | int | 0 to n(a) − 1 | calculated | `p`'s position in `ponds(a)` |
| n(a) | int | 1–4 (4 in the full game) | calculated | The number of ponds listed in the area |

**Output Range:** always a pond in the same area. When `n(a) = 1` the pond is its own key (owner decision 2026-12-18); `n(a) = 0` cannot occur, because `p` is in its own area.
**Load check:** an area order that lists a pond twice or leaves one out refuses the data, naming the pond. Pond & Area Travel's data owns the order, so the check belongs to its load checks (owed, edit 10); until that system exists, this system runs the same check on the data's list at load. A key pond with no tier-3 strain is already refused by Strains & Unlock Chain's load check.
**Example:** North East, `n = 4`. Lake Champ-BLAZE is `i = 3`; `(3 + 1) mod 4 = 0`, which is Lil' Puffin' Pond, so Champ's key is Trout Runtz. In the one-pond slice data, Lil' Puffin' Pond is `i = 0` and `(0 + 1) mod 1 = 0`, so Silver Trout's key is Trout Runtz.

### Formula 2: Raising the flag

The raise formula is defined as:

`raise(player, p) = hit ∧ pond(player) = p ∧ has_reached(player, "area:" + area(p)) ∧ strain_in_effect(player) = key_strain(p) ∧ ¬due(player)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| hit | event | — | Chill Meter: an own hit's `smoked`, or `strain_in_effect_changed` to a strain (which covers a shared hit under its rule 16) | A hit has just set the player's strain in effect |
| pond(player) | pond id | any listed pond | calculated (Pond & Area Travel, *provisional*) | The player's current pond |
| has_reached | boolean | true / false | calculated (Fishing Log) | The area's key is in the player's milestone set |
| strain_in_effect | strain id or none | — | calculated (Chill Meter, after the hit) | The strain the player is under |
| due | boolean | true / false | calculated (this system) | The player's flag is already up |

**Output Range:** true raises the flag and emits `lost_legend_raised(player, p)`; false does nothing. Bite Timing's query is `lost_legend_due(player) = due(player)`. The debug command (rule 14) sets `due` without this test. When one own hit raises both events, the second finds `due` true and raises nothing.
**Example:** a player at Lil' Puffin' Pond with the North East complete hits Ice Cream Cast: the flag goes up. The same hit at Lake Winnipe-SMOKE-ee does nothing (there Ice Cream Cast is the pond's own Top Shelf, not its key). A hit of Trout Runtz at Lil' Puffin' Pond does nothing (in the full North East, the pond's own strain is not its key).

**Cost note (estimate, for playtest; not a formula).** One raise costs one hit of the key Top Shelf: 100 mg with the starting One Hitter (×0.5 of the 200 mg flower base, Chill Meter Formula 2), about $3.50 at Economy's $35 a gram ($7 at the base), plus the hit's Hunger or Munchies cost. From Sober a Top Shelf hit gives about +26 meter (Chill AC-4), roughly 52 s at the 0.5 points a second drain (Chill AC-10). A Legend fight on clean greens is 9 stops, about 10 s (Reel-in Needle Formula 2). Reel-in Needle's 17 stops and about 19 s at a 70% hit rate are a Legendary's (8 pulls); a Legend needs 10 pulls on smaller zones, so the same player takes longer and may run past the 20 s Midnight Grace (Game Feel playtest question 2). So one hit usually covers the bite and one fight attempt, two for a quick player, before the flag lapses at Sober; more hits of the key strain keep it up without raising anything new (rule 7).

## Edge Cases

- **If the key strain is hit while the YAK LOCK bonus is up**: in the full game the key strain is from another pond (tier 0), so the strain in effect falls below tier 3 and Chill lapses the bonus (Chill rule 11). Both flags can be up together only when a pond is its own key (one-pond slice data); then the Legend takes the cast and the bonus stays raised for the next fish (Fish Database edge cases; Bite Timing AC-26).
- **If the player goes YAK LOCKED on the key strain**: allowed, because a strain from another pond can still YAK LOCK (Chill rule 14). The flag stays up. The needle runs 1.25× faster, so a Legend fought YAK LOCKED is the hardest fight in the game (`speed_0` 2.13 with no gear; Reel-in Needle Formula 1). That is the player's choice, and nothing prevents it.
- **If the Legend is landed and the player stays on the key strain**: the flag is spent. Because the key strain is from another pond, later casts fish at tier 0 (Commons or junk; Strains rule 4). Another hit of the key strain raises the flag again (rule 10).
- **If the area completes while the player is already high on the key strain at that pond**: nothing happens until their next hit of the key strain (rule 4). This is rare, because the 36th fish is usually caught under the pond's own strain.
- **If the player has no grams of the key strain**: it is always unlocked for them, because a complete area means every pond's Rares are logged, which unlocks every Top Shelf in the area (Strains rule 6). They buy it from The Guy and it arrives overnight in The Drop Box, so the first attempt can come the next day.
- **If the flag lapses after the line lands but before FISH ON**: the request is built at FISH ON and reads the flag as down, so the bite is an ordinary fish (Bite Timing rule 7).
- **If the flag lapses while the Legend is hooked, and the fish is then landed**: Bite Timing still sends `lost_legend_spent`, and this system ignores it (rule 6). Fishing Log logs the Legend as normal (Bite Timing edge cases).
- **If the hook-set is missed, the fish escapes, or the line tangles or is lost**: the flag stays up and the next bite is the Legend (rule 6; Bite Timing rule 11).
- **If the Legend is landed in the Midnight Grace**: it is logged and the flag spent as normal; the overnight's reset then finds the flag already down. Its banner is held to the wake (HUD & Catch Banner edge cases).
- **If the player drifts off at midnight, blacks out or sleeps**: the reset lapses the flag (`reset`). A capsize does not move the player off the pond: the flag stays up and only the line is lost.
- **If two co-op players at one pond both have flags**: each one's next bite is the Legend on their own line, so the same Legend can be on two lines at once. Each player logs their own (Pillar 5).
- **If a guest whose area is not complete receives a shared hit of a key strain**: their Legend is not open, so no flag is raised (Formula 2).
- **If a co-op friend passes a joint of another strain that the receiver has unlocked**: it becomes their strain in effect, Chill raises `strain_in_effect_changed`, and the receiver's flag lapses with `strain_changed` (rule 7). A shared hit of a strain the receiver has not unlocked changes nothing, so the flag stays up (Chill rule 16).
- **If a shared hit of the key strain arrives while it is already the receiver's strain in effect and their flag is down** (after a landing): the strain does not change, so no event arrives and nothing is raised. The receiver's own hit raises the flag.
- **If the key strain is smoked as concentrate**: it is the same strain (Strains rule 2), so it raises the flag exactly as flower does.
- **If the debug command is used at a pond whose Legend is already logged**: the flag is raised and the catch counts as a repeat (rule 10).
- **If `debug_lost_legend_due` is run in a release build**: the command is not registered there, so nothing happens (rule 14).
- **If a data update adds a pond to an area that is already complete**: the area's key is never removed (Fishing Log rule 6), so the new pond's Legend is open at once, and Formula 1's keys follow the new order. Accepted, because a Legend gates nothing.
- **If a save from the one-pond slice data is loaded with the full North East**: its `area:north_east` key stays (Fishing Log rule 6), so all four North East Legends are open with 9 fish logged, and because the live `area_completed` never comes, Unc's "they're awake" message is never sent for that area. Accepted (owner decision 2026-12-18, design review): pre-Alpha saves are not expected to carry into Alpha, and each key still needs the next pond's Top Shelf, which needs that pond's Rares logged.
- **If an area's pond order is broken (a pond missing or listed twice)**: the data is refused, naming the pond (Formula 1's load check: Pond & Area Travel's, or this system's until Travel exists).
- **If there is no Flip Phone**: at the MVP (no phone) Unc's `area_completed` text, and so the riddles, are not shown; nothing else depends on them. They are never sent on a load (rule 11).
- **If the player hits the key strain at home (the shack or the dock)**: the whole home level counts as the home pond (Pond & Area Travel rule 14, *provisional*), so the hit counts as Lil' Puffin' Pond. The flag goes up there and stays up while they paddle out.

## Dependencies

### What this system needs

| System | Type | What it needs | Without it |
|---|---|---|---|
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`, Approved) | Hard | `area_completed`, `has_reached("area:<area_id>")`, `is_logged(lost_legend(p))`; Ask Unc for the `legend_route` tip | Nothing ever opens |
| Strains & Unlock Chain (`design/gdd/strains-unlock-chain.md`, Approved) | Hard | `strain_of(pond, 3)` | There is no key strain |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`, Approved) | Hard | Own hits (`smoked`), `strain_in_effect_changed` (owed: any cause, shared hits under its rule 16 included), `strain_in_effect`, `sobered`, `woke_in_bed` | Nothing raises or lapses the flag |
| Bite Timing (`design/gdd/bite-timing.md`, Approved) | Hard | `lost_legend_spent(player)`, sent only for a landed fish | The flag never comes down |
| Fish Database & Spawn Tables (`design/gdd/fish-database-spawn-tables.md`, Approved) | Hard | `lost_legend(pond)`; each pond's area | There is no Legend to point at |
| Pond & Area Travel (`design/gdd/pond-area-travel.md`, In Review) | Hard, provisional | `current_pond` (the whole home level counting as the home pond); the area's pond order, 1 to 4; `pond_changed(old, new)`; the order's load check | No key and no pond-change lapse; until it exists, the data's list order and the single loaded pond stand in |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Hard | `day_started` | The flag would survive a night |
| Flip Phone & FishMail (`design/gdd/flip-phone-fishmail.md`, In Review) | Soft, provisional | Carries the riddles (`legend_riddle_ids`) in Unc's `area_completed` text; puts `legend_route(player, current_pond)` in the Ask Unc request | The riddles go unsent and Ask Unc cannot be asked; both arrive with the phone |
| Multiplayer (`design/gdd/multiplayer.md`, In Design) | Soft, provisional | Shared hits through Chill; the host holds each player's flag | Solo only |

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Bite Timing | Soft (its Dependencies row already says so) | `lost_legend_due(player)`; always false without this system |
| Fish Database & Spawn Tables | Indirect | The flag reaches it inside Bite Timing's catch request |
| HUD & Catch Banner | Soft (**new**) | `lost_legend_raised` shows one message line; `lost_legend_lapsed` shows a hint line (Visual/Audio, UI Requirements) |
| Audio | Soft (**new**) | `lost_legend_raised` plays a sting |
| Flip Phone & FishMail | Soft (**new**, provisional) | `legend_riddle_ids(area)` for Unc's `area_completed` text (its rule 21); `legend_route(player, pond)` for the Ask Unc request (its rule 10), which Fishing Log's `legend_route` tip reads |

### Circular contract

**Bite Timing ↔ Lost Legends.** Each reads only the other's flag or report, and nothing else (as Bite Timing's Dependencies already state).

### Not dependencies

- Reel-in Needle, Inventory & Storage, Economy and the HUD's catch banner act on the catch result, not on this system (rule 9).
- Cosmetics reads a Legend's `entry_logged` from Fishing Log, not from here.

### Edits owed to other GDDs (bidirectional check; not made by this session)

1. **Fishing Log & Unc.** The Lost Legends rows (Interactions, Dependencies) lose "not designed". Add the `legend_route` Ask Unc tip condition to rule 11 and Formula 3: true when the Ask Unc request carries a key strain (this system's `legend_route(player, pond)`, put in the request by the phone), with a slot in its lines for that strain's name. Fishing Log still reads no other system for Ask Unc.
2. **Strains & Unlock Chain.** The Lost Legends rows lose "not designed". Rule 14: from Alpha, play no longer needs `debug_unlock_straight_fire`; it stays a dev-only test aid. Its "whose route needs Pond 2's Top Shelf" becomes "whose route needs the next pond's Top Shelf (Pond 2's in the full North East; its own Trout Runtz in one-pond data, Lost Legends rule 3)".
3. **Bite Timing.** The Lost Legends rows drop "not designed" and "provisional". Close Open Question 7 (a spent report for a lowered flag does nothing; confirmed by rule 6).
4. **Reel-in Needle.** Close Open Question 4 (same needle, rarity-5 numbers; rule 8). The edge case "provisional until Lost Legends is designed" becomes confirmed; the Lost Legends rows lose "not designed".
5. **Fish Database & Spawn Tables.** Close Open Question 5 (a Legend can be caught again any time; rule 10). The Tuning Knobs row "Lost Legend due flag … Not written" points to this GDD.
6. **Chill Meter & Smoking.** Add a new event, `strain_in_effect_changed(player, strain)`, raised whenever a player's strain in effect changes, for any cause: an own hit (rule 3), a shared hit under rule 16, or a change to none at `sobered` or a reset (rule 13). Today a shared hit raises no event. List Lost Legends as a listener of it, `smoked`, `sobered` and `woke_in_bed`.
7. **Day, Night & Sleep.** Add Lost Legends as a listener of `day_started`.
8. **HUD & Catch Banner.** Add the raise and lapse message lines (UI Requirements).
9. **Audio.** Add the raise sting cue (Visual/Audio Requirements).
10. **Pond & Area Travel** *(sibling session)*. Its draft already publishes `current_pond` (world state, one per session, the whole home level counting as the home pond), each area's pond order (rule 1) and `pond_changed(old, new)`. Add a load check that refuses an area order listing a pond twice or leaving one out, naming the pond (Formula 1). (Travel already lists Lost Legends as a Hard dependent; its 2026-12-20 revision adds the load check to its rule 1 and AC-1.)
11. **Flip Phone & FishMail**. Rule 10's Ask Unc request gains a seventh field, `legend_route(player, current_pond)` (none while Lost Legends does not exist), and AC-17's expected tuple gains it; rule 21's `area_completed` Unc text carries the area's riddles from `legend_riddle_ids(area)` (owner decision 2026-12-20: one text); list Lost Legends as a Soft dependent. *(Taken in its 2026-12-20 revision.)*
12. ✅ *Done in the Multiplayer draft (its Lost Legends row: "Legend flags are host-held plain state").* **Multiplayer**. Each player's flag is host-held plain state; shared hits reach this system through Chill.
13. **Game brief.** The Lost Legends paragraph in Progression (line 184 at review time) still opens with "hidden until all 288 non-Lost-Legend fish", ahead of its own [DECIDED] note that an area's 36 open them; the opening should say 36 per area. The slice note that Silver Trout and Silver Smoke sit behind a debug toggle is stale from Alpha on (rule 14; Strains rule 14 already flags it).
14. **Systems index, row 15.** Add Chill Meter & Smoking and Day, Night & Sleep (Hard) and Flip Phone & FishMail (Soft); status (set by the 2026-12-20 index sync, now Approved); its Alpha tracker line records the 2026-12-20 reviews; the Dependency Map's Feature-layer line for Lost Legends gains Chill Meter & Smoking.

## Tuning Knobs

None. This system defines no tunable number: the key is an index rule and the raise is a condition (Formulas). The fight's numbers are Reel-in Needle's rarity-5 entries, a hit's cost and strength are Chill Meter & Smoking's and Economy's, and the riddle and HUD lines are content (the writer's).

## Visual/Audio Requirements

*`art-director` lens not run (lean mode; a Progression system). Review the visuals by hand before production.*

- **Pink means Lost Legend, and nothing else** (art bible, Semantic colours, `#FF7AD9`). Every Legend cue uses it; nothing else in this system does.
- **The flag being up shows on the water** (*proposed*; Open Question 6). While a player's flag is up, their bobber carries a faint pink glint. It is local to that player, so a friend sees nothing on their own screen. One cheap material tint, not a particle effect (art bible, Budget Charm).
- **The flag is raised**: a short, low sting (a far-off loon call with reverb, for example), quiet enough not to startle a chill session, played with the HUD line.
- **A Legend bites**: the ordinary FISH ON cue plus a pink-tinted stinger layer.
- **The photo**: on landing, a 0.15 s white camera-flash overlay and a shutter click, then the HUD's pink LOST LEGEND banner (HUD & Catch Banner owns it), then a release splash. Time keeps running and the camera does not move.
- **Unc's message**: the phone's ordinary buzz (Flip Phone & FishMail).
- Audio owns the cue names and the mix (ADR-0014).

📌 **Asset Spec** — after the art bible is approved, run `/asset-spec system:lost-legends` for the bobber glint, the camera-flash overlay and the cues.

## Game Feel

- **A victory lap, not a wall.** The fight is the hardest in the game, but failing costs nothing: the flag stays up and the next bite is the Legend again (Pillar 2).
- **Feel targets:** from completing the area to the first Legend bite takes no more than one in-game night (the key strain is ordered, delivered overnight and hit the next morning). One hit of the key strain usually covers the bite and one or two fight attempts (Formula 2's cost note).
- **Playtest questions:**
  1. Does a 10-pull fight at speed 1.7 feel like a fitting finale, or a chore, for a middling player?
  2. Does a Legend fight run into the 20 s Midnight Grace (Reel-in Needle playtest question 5)?
  3. Do players solve Unc's riddles without opening Ask Unc?

## UI Requirements

- **HUD message line** (HUD & Catch Banner's one priority line): on `lost_legend_raised`, a *results* line in the writer's voice (placeholder: "Something old just woke up down there…"); on `lost_legend_lapsed`, a *hints* line (placeholder: "…and it's gone back to sleep."). No line is shown for `reset` (the overnight covers it) or for `pond_changed` (the trip covers it).
- **Unc's screen**: the Legend row and its photo are Fishing Log rule 12's, laid out by the Flip Phone's UX spec.
- **Unc's "they're awake" riddles**: part of Unc's `area_completed` text, one riddle per pond, laid out by the Flip Phone's UX spec.
- This system owns no screen of its own.

📌 **UX Flag — Lost Legends**: the two HUD lines belong in the HUD's UX spec and Unc's message in the Flip Phone's. Stories that show them should cite `design/ux/` specs, not this GDD.

## Cross-References

| Document | Section | What this GDD uses | Where here |
|---|---|---|---|
| Flip Phone & FishMail (`design/gdd/flip-phone-fishmail.md`) | Rules 10, 21 | The Ask Unc request's `legend_route` field; Unc's `area_completed` text carrying the riddles | Rule 11 |
| Cosmetics (`design/gdd/cosmetics.md`) | Rule 4 | A photo per Legend, a set piece per area | Rule 9 |
| Multiplayer (`design/gdd/multiplayer.md`) | Lost Legends row | Flags are host-held plain state; shared hits through Chill | Rule 12 |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | `day_started` | The reset lapse | Rule 7 |
| Game brief (`design/game-brief.md`) | Progression (Lost Legends, Straight Fire); Build order (slice adjustments) | The route, the reward, gating nothing, opening at 36, the slice toggle | Overview; rules 2–4, 9, 14 |
| Content draft (`design/catch-n-burn/content-areas-fish-strains.md`) | Area 1 | The four North East Legends, their ponds and Top Shelves | Rule 3; AC-1 |
| Fishing Log & Unc | Rules 3, 6, 11, 12; edge cases | `area_completed`, `has_reached`, repeat landings, Ask Unc, the photo row | Rules 2, 9–11 |
| Strains & Unlock Chain | Rules 4, 6, 7, 9, 12, 14 | `strain_of`; a foreign strain is tier 0; the Straight Fire unlock; never Teased; the debug toggle | Rules 3, 9, 11, 14 |
| Chill Meter & Smoking | Rules 3, 11, 13, 14, 16 | Hits, the strain in effect, resets, YAK LOCK, shared hits | Rules 4, 7, 12, 13; Edge Cases |
| Bite Timing | Rules 7, 11; edge cases; Open Question 7 | `lost_legend_due`, the spent report, the no-op | Rules 5, 6 |
| Fish Database & Spawn Tables | Data rules 1, 10; answer order rule 1; edge cases; Open Question 5 | The Legend entry, areas, the flag before YAK LOCK, repeats | Rules 1, 5, 10 |
| Reel-in Needle | Formulas 1, 2; Open Question 4 | Rarity-5 fight numbers | Rule 8; AC-8 |
| HUD & Catch Banner | The rarity strip; edge cases | The pink banner, "Photographed and released", the message line | Rule 9; UI Requirements |
| Inventory & Storage; Economy | Rule 3; rule 4 | Never on the stringer; never sold | Rule 9 |
| Art bible (`design/art/art-bible.md`) | Semantic colours | Pink means Lost Legend | Visual/Audio |
| ADR-0002, ADR-0015 | Plain per-player state; host authority | The per-player flag | Rule 12 |
| Pond & Area Travel (`design/gdd/pond-area-travel.md`, draft) | Rules 1, 14; edge cases | Pond order 1 to 4; `current_pond` per session, the home level counting as the home pond; `pond_changed` | Rules 3, 7; Formula 1; Edge Cases |
| Alpha milestone (`production/milestones/alpha.md`) | Success Criteria | All 40 fish and 16 strains by the real rules, no debug toggle | Rule 14; AC-17 |

## Acceptance Criteria

*Specialist lens: `qa-lead` applied in this conversation (lean mode runs it for Acceptance Criteria); its gaps are listed after the criteria.* Story types: **Logic** needs an automated unit test in `tests/unit/lost_legends/`; **Integration** needs an integration test or a documented playtest; **UI** needs a retained screenshot in `production/qa/evidence/`. Fixtures: the North East data with its 4 ponds in Pond & Area Travel's order Lil' Puffin' Pond, Lake Winnipe-SMOKE-ee, The Connecti-KUSH River, Lake Champ-BLAZE, and a one-pond slice fixture (Lil' Puffin' Pond alone); stubs for Fishing Log (`has_reached`, `area_completed`, `is_logged`), Chill Meter (own hits as `smoked` with the resulting `strain_in_effect`, `strain_in_effect_changed`, `sobered`, `woke_in_bed`) and Pond & Area Travel (current pond, order, `pond_changed`); a fake Bite Timing; events recorded by a test listener.

- **AC-1** (Logic, Formula 1) — **GIVEN** the North East fixture, **THEN** `key_strain` is Ice Cream Cast for Silver Trout, Garlic Cane Pole for Sunapee Trout, Chem-Dogfish for the Native Connecticut River Atlantic Salmon and Trout Runtz for Champ (the wrap from `i = 3`). **GIVEN** the one-pond fixture, **THEN** Silver Trout's key is Trout Runtz.
- **AC-2** (Logic, Formula 1 load check) — **GIVEN** an area order that lists a pond twice, or leaves out one of the area's ponds, **WHEN** it loads, **THEN** the load is refused, naming the pond. (AC-2 moves to Pond & Area Travel's AC-1 once its load check is built.)
- **AC-3** (Logic, rule 2, Formula 2) — **GIVEN** a player at Lil' Puffin' Pond with `has_reached("area:north_east")` false, **WHEN** they hit Ice Cream Cast, **THEN** no flag is raised and no event is emitted. **GIVEN** it true, **WHEN** the same hit is taken, **THEN** `lost_legend_due` is true and exactly one `lost_legend_raised(player, lil_puffin)` is emitted.
- **AC-4** (Logic, Formula 2) — **GIVEN** the North East complete, **WHEN** Ice Cream Cast is hit at Lake Winnipe-SMOKE-ee, or Trout Runtz at Lil' Puffin' Pond, **THEN** no flag is raised. **GIVEN** the flag up at Lil' Puffin' Pond, **WHEN** Ice Cream Cast is hit 3 more times, **THEN** no further `lost_legend_raised` is emitted.
- **AC-5** (Integration, rule 5) — **GIVEN** the flag up at Lil' Puffin' Pond and the real Fish Database, **WHEN** FISH ON happens, **THEN** the catch request carries Lost Legend due true and the catch result is Silver Trout, with its spent field naming the Lost Legend flag; `lost_legend_spent` is not sent until the fish is landed.
- **AC-6** (Logic, rule 6) — **GIVEN** the flag up, **WHEN** `lost_legend_spent` arrives, **THEN** the flag is down and no `lost_legend_lapsed` is emitted; **WHEN** a second `lost_legend_spent` arrives with the flag down, **THEN** nothing changes and no error is raised. **GIVEN** the flag up and fake catch outcomes `hook_missed`, `lost` and `line_lost`, **THEN** the flag is still up after each.
- **AC-7** (Logic, rule 7) — **GIVEN** the flag up, each of these lowers it and emits exactly one `lost_legend_lapsed` with the reason shown: `strain_in_effect_changed` to Bluegill Dream (from an own hit or a shared one) → `strain_changed`; `sobered` → `sobered`; `pond_changed` → `pond_changed`; `day_started` → `reset`; `woke_in_bed` → `reset`. **WHEN** `strain_in_effect_changed` to none arrives and then `sobered`, **THEN** exactly one `lost_legend_lapsed` is emitted, with `sobered`. **GIVEN** the flag up and the meter held above 0, **WHEN** 600 s of game time pass, **THEN** the flag is still up.
- **AC-8** (Integration, rule 8) — **GIVEN** a Silver Trout hooked with no gear and not YAK LOCKED, **THEN** the Needle fight has 10 pulls needed, `speed_0` 1.7, green 0.095 and blue 0.035, and no trophy pulls even when test data sets the trophy flag.
- **AC-9** (Integration, rules 9 and 10) — **GIVEN** an empty Silver Trout row and the real Fishing Log, Strains & Unlock Chain and Inventory & Storage, **WHEN** Silver Trout is landed, **THEN** `entry_logged` is emitted, Strains raises `strain_unlocked(Silver Smoke)` once, and the stringer is unchanged. **WHEN** Ice Cream Cast is hit again at Lil' Puffin' Pond and a second Silver Trout is landed, **THEN** the flag was raised again, `caught` is 2, and no `entry_logged` or `strain_unlocked` is emitted.
- **AC-10** (Logic, rule 11) — **GIVEN** the North East fixture, **THEN** `legend_riddle_ids(north_east)` returns the 4 ponds' riddle ids in pond order; **GIVEN** the one-pond fixture, **THEN** it returns 1 id. **GIVEN** content missing Champ's riddle, **THEN** the load is refused naming it. (One text, never on a load, is tested in Flip Phone & FishMail's ACs.) **GIVEN** a player whose North East is complete and whose Silver Trout is unlogged, **THEN** `legend_route(player, lil_puffin)` is Ice Cream Cast; **GIVEN** Silver Trout logged, or the area not complete, **THEN** it is none. (The `legend_route` tip condition itself is tested in Fishing Log.)
- **AC-11** (Logic, rule 12) — **GIVEN** players A and B at Lil' Puffin' Pond with the North East complete for both, **WHEN** A hits Ice Cream Cast, **THEN** only A's flag is up. **GIVEN** guest C whose North East is not complete, **WHEN** the Chill stub raises `strain_in_effect_changed(C, Ice Cream Cast)` for a shared hit (Ice Cream Cast unlocked for C in the fixture), **THEN** C has no flag. **GIVEN** B's flag up, **WHEN** A passes B a shared hit of Bluegill Dream that B has unlocked (Chill raises `strain_in_effect_changed`), **THEN** B's flag lapses with `strain_changed`.
- **AC-12** (Logic, rule 13) — **THEN** this system registers no Save/Load section. **GIVEN** the flag up, **WHEN** a fresh instance is built from the same Fishing Log state (as a load does), **THEN** `lost_legend_due` is false and no event is emitted.
- **AC-13** (Logic, rule 14) — **GIVEN** a development build and a player at Lake Champ-BLAZE with nothing logged and no strain in effect, **WHEN** `debug_lost_legend_due` is run, **THEN** the flag is up; **WHEN** a hit of another strain or `sobered` follows, **THEN** it stays up; **WHEN** `pond_changed` follows, **THEN** it lapses. **GIVEN** the command registry built with an injected `is_release = true`, **THEN** `debug_lost_legend_due` is not registered and invoking it by name changes no flag.
- **AC-14** (Integration, edge cases) — **GIVEN** the flag up and Silver Trout hooked, **WHEN** the player hits Bluegill Dream mid-fight (the flag lapses) and then lands the fish, **THEN** Silver Trout is logged and the late `lost_legend_spent` changes nothing.
- **AC-15** (Integration, edge cases) — **GIVEN** the one-pond fixture with the YAK LOCK bonus and the Lost Legend flag both up, **WHEN** a fish is landed, **THEN** it is Silver Trout and `yak_bonus_due` is still true afterwards.
- **AC-16** (UI, UI Requirements) — **GIVEN** the flag is raised, **THEN** the HUD shows the raise message line; **GIVEN** it lapses with `strain_changed` or `sobered`, **THEN** the HUD shows the hint line; **GIVEN** it lapses with `reset` or `pond_changed`, **THEN** no line is shown. Screenshots of the two lines are retained.
- **AC-17** (Integration, documented playtest; the Alpha success criterion) — **GIVEN** a release build of the full North East and a save with 35 of the area's 36 non-Legend fish logged, **WHEN** the player lands the 36th, buys Ice Cream Cast, hits it at Lil' Puffin' Pond and lands the Legend, **THEN** Unc's message arrives, Silver Trout bites and is photographed, and Silver Smoke shows as Unlocked at The Guy, with no debug toggle used anywhere.
- **AC-18** (Logic, rule 4, Formula 2) — **GIVEN** the North East complete and a player at Lil' Puffin' Pond, **WHEN** they hit Ice Cream Cast as concentrate, **THEN** the flag is raised as for flower. **GIVEN** the flag down, **WHEN** one own hit of Ice Cream Cast raises both `strain_in_effect_changed` and `smoked`, in either order, **THEN** exactly one `lost_legend_raised` is emitted.

**Gaps found by the `qa-lead` lens:** whether players solve the riddles is a playtest question, not a criterion (Open Questions); Pond & Area Travel, Flip Phone & FishMail and Multiplayer are tested with fakes until their GDDs exist; Formula 2 is boolean, so it has no numeric boundary beyond AC-3 and AC-4; performance is one boolean per player checked on events, with no frame cost, so no budget is set.

## Open Questions

| # | Question | Owner | By |
|---|---|---|---|
| 1 | The riddle text for each Legend, and whether players solve it (Game Feel playtest question 3) | Writer; owner | Alpha content pass |
| 2 | Where each area's pond order comes from. **Answered provisionally** by the Pond & Area Travel draft (rule 1: each area's ponds ordered 1 to 4, pond 1 the home pond); confirm when that GDD is approved | Pond & Area Travel GDD | When that GDD is approved |
| 3 | Do the shack and dock count as Lil' Puffin' Pond for a key-strain hit? **Answered provisionally: yes** (Travel draft rule 14: the whole home level counts as the home pond); confirm when that GDD is approved | Pond & Area Travel GDD | When that GDD is approved |
| 4 | How Unc's "they're awake" riddles look inside the `area_completed` text. **Delivery answered** 2026-12-20: they ride on that text (rule 11). | Flip Phone & FishMail UX spec | Before the phone's UX spec |
| 5 | Co-op: host-held flags, shared joints, two lines on one Legend | Multiplayer GDD | When that GDD is approved |
| 6 | Is the pink bobber glint wanted, or are the HUD line and the sting enough? | Owner; art-director | Before the Alpha art pass |
| 7 | Does a Legend give a cosmetic? **Answered provisionally** by Cosmetics rule 4 (a photo per Legend, a set piece per area, Alpha slice); confirm when Cosmetics is approved. | Cosmetics GDD | When Cosmetics is approved |
| 8 | Are rarity-5 needle numbers right for a victory lap (Game Feel playtest question 1)? | Owner; playtest | Alpha playtest |
