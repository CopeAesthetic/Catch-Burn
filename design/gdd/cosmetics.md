# Cosmetics

> **Status**: Approved — third `/design-review` 2026-12-20 (lean, fresh context): APPROVED, 0 blocking; its 2 recommended and 5 nice-to-have items applied after approval, not re-reviewed (host decor sent to guests; a landing's `cosmetic_earned` held with its events). Second review 2026-12-20: NEEDS REVISION, 1 blocking (a guest's mount weight had no delivery), 5 recommended, 6 nice-to-have; all applied the same day. First review 2026-12-18 (lean, fresh session: NEEDS REVISION, 1 blocking, 7 recommended, 6 nice-to-have; `design/gdd/reviews/cosmetics-review-log.md`): every finding applied 2026-12-20; owner decisions 2026-12-20: a mount's plaque shows the trophy weight stored in the wardrobe (B-1), and a new look rides on the banner of the event that earned it (R-3). Re-review owed in a fresh session. Designed 2026-12-18 — every section approved by the owner. Creative Director Review (CD-GDD-ALIGN): skipped — Lean mode. Specialist steps for Sections C and E skipped — Lean mode; Formulas (systems-designer lens) and Acceptance Criteria (qa-lead lens) applied.
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-12-20
> **Last Verified**: 2026-12-18
> **Implements Pillar**: Pillar 5 (Better With Friends, Whole Alone); Pillar 4 (Budget Charm)

## Summary

Cosmetics are the looks a player earns by fishing: a six-piece regional set per area (hat, jacket, kayak, rod and smoke-gear skins, and a shack set piece), a wall mount for every pond entry landed as a trophy, and a framed photo for every Lost Legend. They change nothing but looks, are never sold, and live in a per-player wardrobe outside the save slots, chosen at the dresser and shown to friends in co-op. Read it for anything about what a milestone rewards, what players wear, or how the shack is decorated.

> **Quick reference** — Layer: `Polish` · Priority: `Full Vision (alpha stretch goal)` · Key deps: `Fishing Log & Unc, Fish Database & Spawn Tables, Home & Dock Menus`

## Overview

Cosmetics are the looks a player earns by fishing: clothes for their fisherman, skins for their kayak, rod and smoking gear, and decorations for the shack. Each one is a reward for a milestone the Fishing Log already announces (finishing a pond or an area, landing a trophy or a Lost Legend; Unc raising your title is its own reward, rule 6), and none is ever sold (owner decisions 2026-11-16 and 2026-12-18). A cosmetic changes how something looks and nothing else: no stat, no odds, no price and no unlock (Gear & Item Database: "a skin changes no stat"). The player meets the system at the dresser in the shack, where they choose what to wear and what to show, and on the water, where friends see each other's kayaks and outfits in co-op. Earned cosmetics go into the player's **wardrobe**, which belongs to the player and not to a save slot, so a guest shows up on a friend's pond in their own look. The system defines how a reward is earned, kept, chosen and shown. It owns no milestone (Fishing Log & Unc), no item (Gear & Item Database) and no menu layout (Home & Dock Menus). Without it, finishing a pond opens the next place but leaves nothing to show for it, and in co-op every fisherman looks the same.

**Alpha slice:** the North East's rewards only: its six-piece regional set (one piece for each of its four ponds, one for the area and one for its four Lost Legends), plus trophy mounts and Lost Legend photos for its fish, which reuse existing art. This gives the alpha loop a payoff to show (alpha stretch goal; owner decision 2026-12-18). The rest of the catalogue arrives with later areas.

## Player Fantasy

You fished a whole pond out, and now your rod wears it. Cosmetics are the quiet proof of a fisherman's history: a kayak skin from the area you finished, a wall of plaques from the trophies you landed, the four Lost Legends framed above the bed. Nothing is bought and nothing makes you better, so every piece says "I did that". In co-op, a friend paddles up in the jacket from a pond you haven't finished yet, and that is the whole pitch (Pillar 5). Game Feel below sets the size of the beat: a NEW and a line, never a fanfare.

## Detailed Design

### Core Rules

**What a cosmetic is**

1. **Looks only.** A cosmetic changes how something looks and nothing else. No gameplay system reads it: it is never part of the loadout, has no stat key, and changes no odds, price, unlock or physics. Owning or wearing one opens nothing (Pillar 1: the high is the progression).
2. **Three groups: five slots and the decor spots.**
   - **Worn** (the player's look): `hat` and `jacket`.
   - **Skins** (on the player's gear): `kayak`, `rod` and `smoke`. A skin changes the colour and pattern of whatever item is in that gear slot (any kayak, any rod, any smoking item), never its shape, so a Fiberglass rod still reads apart from the Unc Stick. The gas mask, lures, lines, coolers and stringers take no skin.
   - **Decor** (the shack): fixed display spots: `mount_spots` trophy-wall spots, `photo_spots` photo-wall spots and one `set_piece` spot. Spot counts are data, set to what the shack art holds.
3. **Stock is always there.** Every slot and spot has a **Stock** choice: the item's own look, the default clothes, or an empty spot. It is never earned or lost, and a player can always go back to it.

**How cosmetics are earned** (all from Fishing Log & Unc; never bought, owner decisions 2026-11-16 and 2026-12-18)

4. **Every cosmetic has one reward key**, and the key says what earns it:

   | Reward | Key | Earned when | Per game |
   |---|---|---|---|
   | Regional set piece | `pond:<pond>` | That pond's `pond_completed` | 32 (one per pond) |
   | Regional set piece | `area:<area>` | That area's `area_completed` | 8 |
   | Regional set piece | `legends:<area>` | The area's last Lost Legend is logged (a Lost Legend's `entry_logged`, after which every Lost Legend entry of that area is logged; one per pond, so 4 today) | 8 |
   | Trophy mount | `mount:<entry>` | The first `trophy_landed` for that pond entry | up to 288 (a Lost Legend is never a trophy) |
   | Lost Legend photo | `photo:<entry>` | That Lost Legend's `entry_logged` | 32 |

   Keys use the Fish Database's ids, as the Fishing Log's milestone keys do.
5. **A regional set** is six pieces per area, one in each of `hat`, `jacket`, `kayak`, `rod`, `smoke` and `set_piece`, themed on the area (pun names, real places, no real brands; Pillar 3). Which milestone gives which piece is set in each area's data: one piece for each of the area's ponds, one for the area and one for its Lost Legends. Six pieces fit because an area has four ponds (`ponds_per_area`, Fish Database), so the set's milestone count must equal `ponds_per_area` + 2 = 6. A set missing a slot, using one twice, or naming a pond outside its area fails the load check, naming the area (project convention: refuse, don't clamp). North East default: Pond 1 → rod skin, Pond 2 → hat, Pond 3 → smoke skin, Pond 4 → jacket, the area → kayak skin, the Lost Legends → set piece. The rod comes first because the player sees it on every cast, and the kayak comes with the area as the biggest show-off piece. A **mount** reuses the fish's own model on a plaque that shows its short name, pond and the **trophy weight stored with it in the wardrobe** (rule 8), written as HUD & Catch Banner Formula 1's `weight_text`, never a value read from the loaded save. A **photo** reuses the Lost Legend photo the log already keeps. Neither needs new art beyond one plaque and one frame.
6. **Title steps give nothing.** Unc's title stays its own reward (Fishing Log rule 9).
7. **Earned once, kept forever.** A reward is earned the first time its key is met for that player. It is never removed, never repeated, and never taken back by a blackout, a data update or anything else (Pillar 2).

**The wardrobe** (owner decision 2026-12-18: the wardrobe travels)

8. **Each player has one wardrobe, outside the save slots.** It belongs to the player on that machine and Steam account, not to a save. It holds the reward keys earned, which are marked seen or unseen, the choice in each slot and spot, and for each `mount:` key its **trophy weight**: the heaviest trophy of that entry its owner has landed. The weight is set when the mount is earned (the weight in that `trophy_landed`), rises whenever its owner lands a heavier trophy of that entry in any save or any friend's session (each `trophy_landed` for that player and entry), and never falls (owner decision 2026-12-20). Every save on that machine, and every friend's session the player joins, uses the same wardrobe, so a mount and its weight go wherever the wardrobe goes, even into a save that has never caught that fish. Where and how it is stored is implementation (→ an ADR, beside ADR-0005's settings file); it holds only keys, seen marks, slot choices and mount weights.
9. **Earned in a friend's session counts.** When a guest meets a reward key on a friend's pond (in their own record in the host's save, Fishing Log rule 8), the host tells that guest's game, which adds it to the guest's wardrobe. This is the one thing a guest takes home from a friend's session. That's safe because rule 1 makes it carry no advantage. *(Provisional for Multiplayer: the host sends `cosmetic_earned(player, key, weight_lb)`, with `weight_lb` set for a `mount:` key. For every `trophy_landed` of a guest it also sends `cosmetic_weight(player, entry, weight_lb)`, and the guest's game raises that mount's stored weight if it holds the key and the weight is heavier (rule 8). Only the guest's game knows what its wardrobe holds.)*
10. **Back-fill on load.** When a save is loaded, every key that the **local player's own record** in it already meets (the host's or the solo player's; never a guest record the save also holds) is added to the local wardrobe, marked seen, with no banner. When the host restores a guest's record, the host sends that guest's game every key the guest's record meets as a back-fill (*provisional for Multiplayer: `cosmetic_backfill(player, keys)`, which carries each mount's weight*); the guest's game, which alone holds the guest's wardrobe, adds the keys it lacks, marked seen, with no banner, and raises any held mount's stored weight that is lower than the back-filled one. A back-filled `mount:` key takes the record's `best_lb` as its trophy weight, or raises a stored weight that is lower, and never lowers a higher one (rule 8). The log can answer each key: `has_reached` for `pond:` and `area:`, logged Lost Legend entries for `legends:` and `photo:`, and a row's `best_trophy` for `mount:` (a trophy is always among the heaviest of its kind, so a best that is not a trophy means none was ever landed; Fish Database rule 7). So a lost or new wardrobe rebuilds from any save that earned it, and a save from before this system pays out on its first load.

**Choosing and showing**

11. **The Wardrobe is a tab of the dresser screen.** A player on foot in the shack uses the dresser (E), which opens the dresser screen; the **Wardrobe** is one of its tabs (Home & Dock Menus rule 20, which owns the screen, its tabs and which tab it opens on). In the Wardrobe the player picks a choice for each slot from what they have earned, plus Stock. A change applies at once and is sent to the other players. The look cannot be changed anywhere else (owner decision 2026-12-18).
12. **Decor is the host's.** The shack shows the decor chosen in the **host's** wardrobe (in solo, the player's). In co-op a guest may use the dresser to change their own worn look and skins, but the Decor section is read-only for them. A mount or photo can fill only one spot at a time, and a spot holds one. Every plaque in the shack shows the weight stored in the **host's** wardrobe (in solo, the player's), since the decor is theirs (rule 5).
13. **Who sees what.**
    - **Yourself (first person, no body drawn; Player Controller):** your rod and smoke skins in hand, and your kayak skin on the hull you can see. Your hat and jacket show only in the Wardrobe's preview.
    - **Friends in co-op:** every other player's hat, jacket, kayak, rod and smoke skin. *(Provisional for Multiplayer: each player's 5 worn and skin choices are sent on join and on change.)*
    - **The shack:** the host's decor, for everyone. *(Provisional for Multiplayer: the host sends its decor, each spot's key and, for each mount shown, its stored weight, to a joiner on join and to everyone on change.)*
14. **A new reward rides on the banner that earned it** (owner decision 2026-12-20). A new look gets no banner of its own. On `cosmetic_earned(player, key)` the HUD adds "New look: [name]" to the banner that announces the event that earned it:
    - `pond:` and `area:`: the `pond_completed` or `area_completed` milestone banner ("Area complete! New look: [kayak skin]").
    - `mount:`, `photo:` and `legends:`: the catch banner of the landing that earned it, beside its TROPHY or NEW tag ("New look: [short name] mount"). A catch banner is never dropped (HUD & Catch Banner rule 12).
    Several looks earned by one event are listed together on its banner. A milestone banner that carries a new look ranks with unlock banners in HUD rule 12's queue, so a full queue drops a plain milestone banner first (owed to HUD). Unseen rewards carry a NEW mark in the Wardrobe until viewed, so a look whose banner is still dropped is never missed. Back-filled rewards (rule 10) are added seen, with no banner.
    A `cosmetic_earned` raised by a landing is held with that landing's events and applied before they are queued and ranked (HUD rule 12). On a guest's game, the host sends a landing's `cosmetic_earned` in the same message as that landing's events (provisional for Multiplayer). A `cosmetic_earned` that arrives after its event's banner was queued (on any game) adds no line and no banner; the look keeps its NEW mark. The local signal is `cosmetic_earned(player, key)`; the network message to a guest adds `weight_lb` for a `mount:` key (rule 9).

### States and Transitions

| Entity | States | Transitions | Trigger |
|---|---|---|---|
| A reward, per player | **Locked** → **Earned (unseen)** → **Earned (seen)** | Locked → Earned (unseen); Locked → Earned (seen); Earned (unseen) → Earned (seen) | The key is met in play (rule 4); back-fill (rule 10); viewed in the Wardrobe |
| A slot or spot, per player | **Stock** ⇄ **Chosen** | Either way, or one choice to another | The player picks it at the dresser (rule 11) |
| The wardrobe | **New** → **In use** | New → In use | The first reward earned or the first choice made. A missing wardrobe starts New, with every slot on Stock |

There's no other state. Nothing is equipped on the water, nothing is consumed, and nothing ever goes back to Locked.

### Interactions with Other Systems

| System | Comes in | Goes out | Who owns the line |
|---|---|---|---|
| Fishing Log & Unc (Approved) | `pond_completed`, `area_completed`, `trophy_landed` (with its `weight_lb`, for the mount weight), a Lost Legend's `entry_logged`; for back-fill, `has_reached`, logged state, `best_trophy` and `best_lb` | Nothing | The log owns milestones; this system owns which one gives what |
| Fish Database & Spawn Tables (Approved) | Entry facts: pond, area, Lost Legend flag, short name, the fish's model for a mount | Nothing | Fish Database owns entries |
| Gear & Item Database (Approved) | Which gear slot an item fills (rod, kayak, smoking item) | Which slots take a skin: rod, kayak, smoking item | Gear owns items; a skin changes no stat |
| Inventory & Storage (Approved) | Nothing | Nothing. Cosmetics are not in the save's dresser container; the dresser object is only where the Wardrobe opens | Inventory owns containers; this system owns the wardrobe |
| Save/Load (Repack) (Approved) | The loaded player record (for back-fill) | **No save section**: the wardrobe is outside the slots | Save/Load owns saves; this system owns the wardrobe file |
| HUD & Catch Banner (Designed) | — | `cosmetic_earned(player, key)`, shown on the banner of the earning event (rule 14) | HUD owns the banner |
| Home & Dock Menus *(Approved)* | The player opening the dresser screen | The Wardrobe tab's contents: earned rewards, NEW marks, current choices, which tabs are read-only | Menus own the layout |
| Multiplayer *(In Review, provisional)* | A guest's wardrobe choices on join and on change | A guest's earned key (`cosmetic_earned`, with a mount's weight), heavier trophies (`cosmetic_weight`) and restore back-fill (`cosmetic_backfill`, with mount weights), sent to that guest's game | Multiplayer owns transport and replication |
| Player Controller / rendering | — | The local player's kayak, rod and smoke skin ids; other players' 5 look ids | Rendering owns how a skin is drawn (→ ADR: palette or texture swap) |

## Formulas

Cosmetics prices nothing and feeds nothing back into play, so it has **no feedback loop** and no faucet or sink to balance: rewards only accumulate (rule 7). The two formulas below size the work and set expectations. The only knobs this system owns are the shack's spot counts.

### Formula 1: Catalogue size (the art budget)

The catalogue_size formula is defined as:

`catalogue_size = areas × set_size + areas × ponds_per_area × trophy_entries_per_pond + areas × ponds_per_area`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| areas | int | 1–8 | data file (Fish Database pond records) | Areas in the loaded data |
| set_size | int | 6 | constant | One piece per `hat`, `jacket`, `kayak`, `rod`, `smoke`, `set_piece` (rule 5) |
| ponds_per_area | int | 4 | data file (Fish Database) | Ponds in each area (brief) |
| trophy_entries_per_pond | int | 9 | data file (Fish Database) | Entries that can be a trophy: every one but the Lost Legend (Fish Database rule 7) |

**Output Range:** 46 at one area (the alpha) to 368 for the full game. Of those, only `areas × set_size` are new art (6 at alpha, 48 at full). Mounts and photos reuse the fish models and the log's photos (rule 5), plus one shared plaque and one shared frame, so alpha's new art is **8 assets** (6 set pieces + 2 shared) and the full game's 50.
**Example:** full game: 8 × 6 + 8 × 4 × 9 + 8 × 4 = 48 + 288 + 32 = **368** rewards, **48** hand-made. Alpha (North East): 6 + 36 + 4 = **46**, **6** hand-made.

### Formula 2: Chance of a mount

The mount_chance formula is defined as:

`mount_chance(n) = 1 − (1 − t)^n`, where `t = 1 − (1 − trophy_band)^(1 / weight_skew)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 0 and up | calculated (the log's `caught`) | Times the player has landed this entry |
| trophy_band | float | 0.01–0.20 (start 0.05) | data file (Fish Database, registered) | Top share of the weight range that counts as a trophy |
| weight_skew | float | 1–3 (start 1.6) | data file (Fish Database) | Pulls catches toward the small end |
| t | float | 0.0033–0.20 | calculated | Chance one landing is a trophy (registry: about 3.2% at starting values) |

**Output Range:** 0 at n = 0, rising toward 1. Boundaries: at band 0.01 with skew 3, t = 0.33% and mounts are near-impossible. At band 0.20 with skew 1, t = 20% and most entries mount within 10 catches. Nothing breaks at either end. This system owns neither knob, so retuning the Fish Database's trophy rate changes the mount rate too.
**Example:** at t = 3.2%, a Common landed 10 times has a 28% chance of having given a mount, and 48% after 20. A Legendary landed once or twice has 3–6%. So the trophy wall fills mostly with Commons, and a full wall is a long-tail collection for the victory lap, which fits the "quietly hooked" log.

### Shack display spots (data, not a formula)

| Knob | Default | Safe range | Why this default | Too low / too high |
|---|---|---|---|---|
| `mount_spots` | 6 | 1–12 | A cabin wall holds about that many plaques (the brief's mounted brook trout and deer head) | 1: earning more mounts than you can show feels pointless. 12+: clutter that breaks "colour, never clutter" (art bible) |
| `photo_spots` | 4 | 1–8 | One area's four Lost Legends side by side | As above |

The `set_piece` spot is always 1. A value outside its range fails the load check by name (project convention: refuse, don't clamp).

## Tuning Knobs

| Knob | Default | Safe range | Where defined |
|---|---|---|---|
| `mount_spots` | 6 | 1–12 | Formulas, Shack display spots |
| `photo_spots` | 4 | 1–8 | Formulas, Shack display spots |

`set_piece` spots are always 1. The mount rate depends on Fish Database's `trophy_band` and `weight_skew` (Formula 2), which this system reads but does not own. Each area's set mapping (which milestone gives which piece, rule 5) is content data, not a knob.

## Edge Cases

**Earning**

- **If one landing meets several keys** (the last Common of Pond 4 that is also a trophy: `pond:`, `area:` and `mount:`): every reward is earned in that frame and each raises its own `cosmetic_earned`. Each look rides on its own event's banner (rule 14): the mount on the catch banner, the jacket on `pond_completed`, the kayak skin on `area_completed`. No extra banner is queued, and the two milestone banners that carry a look outrank the landing's plain ones (`rarity_completed`, `title_raised`), which are dropped first when the queue is full. If a carrying banner is still dropped, the reward is earned and keeps its NEW mark.
- **If a key is met that the wardrobe already holds** (Pond 1 finished again in a second save, since the wardrobe travels): nothing happens. No banner, no NEW mark (owner decision 2026-12-18). The milestone's own banners from other systems still play.
- **If a Lost Legend is logged before its area is complete** (the debug toggle): its `photo:` is earned, and `legends:<area>` is earned once every Lost Legend of that area is logged. Cosmetics follows the log and never second-guesses it.
- **If a blackout, spoilage, the midnight drift-off or a sale happens:** nothing here changes. Cosmetics are not in any container (rule 7).

**The wardrobe**

- **If the wardrobe is missing or can't be read:** it starts New (every slot on Stock), an unreadable file is kept aside under another name with one warning logged, and the next load's back-fill (rule 10) restores every key that save's records meet. Only seen marks and slot choices can be lost. Every key can be rebuilt from the log.
- **If the game closes between earning a key and writing the wardrobe:** the next load back-fills it. Nothing is lost while any save still holds the record that met it.
- **If two Steam accounts play on one machine:** each has its own wardrobe.
- **If a data update adds an area or entries:** the new keys start Locked and are earned normally. **If one retires a cosmetic or a whole entry:** its key stays in the wardrobe, inert and hidden, and a slot that had it chosen shows Stock.

**Co-op**

- **If a guest meets a key and leaves (or drops) before the host's message arrives:** the key is met in their record in the host's save, so the restore back-fill (rule 10) grants it, silent and seen, the next time they join that save.
- **If a back-fill or `cosmetic_earned` names a key the guest's wardrobe already holds:** the guest's game ignores it (no banner, no NEW mark); only the guest's game knows what its wardrobe holds, so the host never decides whether a key is new.
- **If a guest sends a look id the host's data doesn't know** (a different game version, or an edited wardrobe file): the host shows Stock for that slot and logs one warning. An edited wardrobe gives looks only, never an advantage (rule 1), so nothing else is checked.
- **If two players use the dresser at once:** each opens their own Wardrobe; the dresser is not exclusive. *(Provisional for Interaction and Home & Dock Menus.)* **If the host changes decor while a guest is in the shack:** it updates for everyone at once.
- **If the host ends the session while a guest has the Wardrobe open:** the menu closes with the session, and choices already made are kept (they are in the guest's own wardrobe).

**Showing**

- **If a mount, photo or set piece is earned and a matching spot is empty:** it fills the first empty spot of that kind in the earner's own decor automatically, so the wall fills itself as they fish. It never replaces a chosen one (owner decision 2026-12-18). A back-filled reward (rule 10) fills empty spots the same way. **If one back-fill adds more than one mount or photo**, they are placed in a fixed order until the empty spots run out: mounts by rarity, rarest first, then by Fish Database id; photos by Fish Database id. So a rebuilt wall is always the same wall.
- **If a mount or photo is chosen for a second spot:** it moves, leaving the first spot on Stock (rule 12).
- **If the wardrobe's owner lands a heavier trophy of a mounted entry** (in any save, or as a guest): the stored weight rises (rule 8) and the plaque shows it the next time the shack loads. A heavier catch of that entry is always a trophy too (Fish Database rule 7: a trophy is the top of the weight range).
- **If the loaded save has never caught a mounted entry** (a new save after New Sesh, or a different slot): the mount stays on the wall with its stored weight. The mount belongs to the wardrobe, not to the save (rule 8; owner decision 2026-12-20).
- **If a data update widens an entry's weight range** so a heavier non-trophy becomes a record's best: that record's `best_trophy` reads false, so a *rebuilt* wardrobe misses that mount until a new trophy is landed. A wardrobe that already holds the key keeps it (rule 7). Only a lost wardrobe plus such an update can cause this.
- **If the smoking slot is empty:** the smoke skin stays chosen and shows on the next item equipped. **If the item is the Heady Bong:** the skin recolours it, and its glow (Gear & Item Database: "cosmetic glow") stays.

## Dependencies

| System | Direction | Hard/Soft | Interface |
|---|---|---|---|
| Fishing Log & Unc (Approved) | Cosmetics depends on it | **Hard** | Events `pond_completed`, `area_completed`, `trophy_landed`, a Lost Legend's `entry_logged`; queries `has_reached`, logged state, `best_trophy`, `best_lb` (rules 4, 10) |
| Fish Database & Spawn Tables (Approved) | Cosmetics depends on it | **Hard** | Entry ids, pond and area, Lost Legend flag, short name, the fish model a mount reuses; `trophy_band` and `weight_skew` set the mount rate (Formula 2) |
| Home & Dock Menus *(Approved)* | Each depends on the other | **Hard** | The dresser screen's Wardrobe tab (its rule 20); Cosmetics supplies the tab's contents and the read-only decor rule for guests (rules 11, 12) |
| Gear & Item Database (Approved) | Cosmetics depends on it | Soft | Which gear slot an item fills; skins go on rods, kayaks and smoking items only, and change no stat |
| Save/Load (Repack) (Approved) | Cosmetics depends on it | Soft | Reads loaded player records for back-fill. Registers **no save section**: the wardrobe sits outside the slots |
| Multiplayer *(In Review, provisional)* | Each depends on the other | Soft (solo works without it) | Sends each player's 5 look ids on join and on change; sends a guest's earned keys (`cosmetic_earned`, with a mount's weight), heavier trophies (`cosmetic_weight`) and restore back-fill (`cosmetic_backfill`, with mount weights) to that guest's game, a landing's keys in the same message as its events (rules 9, 10, 13, 14) |
| Inventory & Storage (Approved) | — | Soft (naming only) | The dresser is where the Wardrobe opens; cosmetics are **not** in its dresser container. Replaces the systems index's "Hard: the dresser as their store" |
| HUD & Catch Banner (Designed) | It depends on Cosmetics | Soft | `cosmetic_earned` adds "New look: [name]" to the banner of its earning event (rule 14) |
| Retro Rendering / Player Controller (Approved) | Cosmetics depends on them | Soft | Rendering draws a skin as a colour and pattern swap (→ ADR). The controller shows the local hull |
| Interaction (Approved) | Cosmetics depends on it | Soft | The dresser as an E interactable that more than one player can use at once |

**Owed elsewhere** (each owner makes its own edit; dependencies must be listed in both docs):
- **Fishing Log & Unc:** its Cosmetics rows (Interactions, Dependencies) drop `personal_best_set` and `title_raised`, which Cosmetics does not use, and add the back-fill queries (`has_reached`, logged state, `best_trophy`, `best_lb`).
- **Inventory & Storage:** the dresser's "cosmetics later" becomes "the Wardrobe opens here; cosmetics are stored outside the save", and its Cosmetics dependency becomes soft.
- **HUD & Catch Banner:** rule 12 adds the new-look line: on `cosmetic_earned`, "New look: [name]" is appended to the banner of the earning event (the `pond_completed` or `area_completed` milestone banner, or the landing's catch banner), and a milestone banner that carries one ranks with unlock banners in the queue and, for eviction, counts as an unlock banner, never as a milestone banner; a `cosmetic_earned` raised by a landing is held with that landing's events and applied before they are queued and ranked; the catch banner that starts showing at once on an idle band does not count against `banner_queue_max` (Cosmetics rule 14).
- **Save/Load (Repack):** notes that the wardrobe sits outside the save slots and is the one thing a guest takes home from a friend's session (beside rule 15).
- **Fish Database & Spawn Tables, Gear & Item Database:** list Cosmetics as a dependent.
- **Interaction:** list Cosmetics as a dependent, and its Interactables row gives the dresser's owner as Home & Dock Menus (not "Inventory & Storage, through Home & Dock Menus").
- **Player Controller and Retro Rendering:** list Cosmetics as a soft dependent (the local hull, rod and smoke skins; drawing a skin as a colour and pattern swap).
- **Multiplayer:** carries `cosmetic_earned` (with a mount's weight), `cosmetic_weight` and `cosmetic_backfill` (rules 9, 10), the host's decor with its mount weights on join and on change (rule 13), a landing's `cosmetic_earned` in the same message as that landing's events (rule 14), and answers its Open Question 1 with the owner decision of 2026-12-18: the wardrobe is the one deliberate exception to "guest progress does not cross saves".
- **Game brief (`design/game-brief.md`):** Systems item 5 ("Dresser … unlimited storage for weed and for cosmetics") and Multiplayer ("Progression is session/save specific") must carry the exception: cosmetics sit outside the saves, in the wardrobe, and are the one thing a guest takes home (owner decision 2026-12-18).
- **Home & Dock Menus:** rule 20's "the decor tab" becomes "the Wardrobe tab's Decor section"; its Open Question 7 (the tab's layout) is owned by Home & Dock Menus with ux-designer, Cosmetics supplying the contents only.
- **Pond & Area Travel:** its Open Question 6 is answered: a purchase gives no cosmetic (rule 4: every reward comes from a Fishing Log milestone).
- **Economy:** Open Question 1 is answered: Cosmetics is not a money sink (earned only, owner decision 2026-12-18).
- **Systems index row 23:** dependencies become Fishing Log & Unc; Fish Database; Home & Dock Menus; Gear, Save/Load, Multiplayer, Inventory (soft).

## Visual/Audio Requirements

`art-director` not consulted — Lean mode (visual feedback is not central to a Progression system). Review manually before production.

- **Principle 1 (Budget Charm):** every set piece is one chunky shape with one memorable feature, on 64–256 px nearest-neighbour textures. A skin changes colour and pattern only, never the mesh (rule 2), so one skin is one texture or palette, not a model per item.
- **Principle 2 (Muted Until Moved):** skins may be bolder than the sober world, since that is the point of showing off, but a player's kayak and outfit are *supporting* shapes, so none may out-contrast a hero shape (shade wedges, the gauge, FISH ON, the banner; art bible, Hero versus supporting shapes). The Chill vibrance climb applies to skins like the rest of the world.
- **Principle 3 (Read the Water First):** no skin takes a UI semantic colour (the rarity colours, FISH ON's red-to-green, Chill lime, Munchies orange) as its main colour. No hat or set piece adds a diagonal to the kayak silhouette: the rod stays the only diagonal on the horizon, so friends can be found through fog (art bible, Cast silhouettes).
- **Mounts and photos:** the fish's own model on one shared plaque, and the log's photo in one shared frame. That is 2 new assets in total.
- **Audio:** a new look adds no sound of its own; it plays with the banner it rides on (rule 14). The Wardrobe uses the retro UI sounds; choosing a piece plays one short cloth or click cue (Audio owns the cues).

> 📌 **Asset Spec**: after the art bible's Section 5 (Character Design Direction) is written, run `/asset-spec system:cosmetics` to produce per-asset descriptions for the regional sets, the plaque and the frame.

## Game Feel

- **Earning is a small beat:** one line, then a NEW mark, never a fanfare, matching the log's "a NEW and a weight, not a fanfare" (Fishing Log & Unc, Player Fantasy). The bigger beat for finishing a pond belongs to the Fishing Log and to Pond & Area Travel.
- **Choosing is instant:** the preview updates on the same frame the choice is made, with no confirm step. Backing out of the Wardrobe keeps every choice made.

## UI Requirements

- **Wardrobe tab** of the dresser screen (rule 11; the screen and the tab's layout are owned by Home & Dock Menus, its Open Question 7): three sections, **Worn** (hat, jacket), **Skins** (kayak, rod, smoke) and **Decor** (set piece, mount spots, photo spots). They are sections of one tab, not tabs inside a tab.
- Each slot lists Stock first, then earned pieces with NEW marks (rule 14). Locked set pieces show as a silhouette with their hint ("Finish Lil' Puffin' Pond"). The `legends:` piece shows "???" until its area is complete, matching the log's hidden Lost Legend rows (Fishing Log & Unc rule 12). Locked mounts and photos are not listed: up to 288 locked rows would be noise.
- A preview turntable shows the fisherman (hat, jacket) or the item. It is the only place a player sees their own clothes (rule 13).
- For a guest in a friend's shack, the Decor section is read-only with the line "It's [host]'s shack." (rule 12).

> **📌 UX Flag — Cosmetics**: this system has UI requirements. In Pre-Production, run `/ux-design` for the Wardrobe screen (`design/ux/wardrobe.md`), coordinated with Home & Dock Menus, **before** writing epics. Stories that touch the Wardrobe should cite the UX spec, not this GDD.

## Cross-References

| Document | Section | What this GDD uses |
|---|---|---|
| `design/game-brief.md` | Look and references; Progression; Multiplayer | PS1–PS2 look; pond, area and Lost Legend structure; co-op rules |
| `design/gdd/systems-index.md` | Row 23 and its Cosmetics entry; High-Risk Systems | The four kinds, earned not bought (owner decision 2026-11-16); the art-scope risk |
| `production/milestones/alpha.md` | Stretch Goals | The alpha slice |
| `design/art/art-bible.md` | Principles 1–3; Shape Language | The rules in Visual/Audio Requirements |
| `design/gdd/fishing-log-unc.md` | Rules 6, 8, 9, 12 | Milestone events and keys, `has_reached`, one log per player in co-op, the title, hidden Lost Legend rows |
| `design/gdd/fish-database-spawn-tables.md` | Rule 7; Formula 4 (Weight and trophies) | The trophy definition; `trophy_band`, `weight_skew` (Formula 2) |
| `design/gdd/gear-item-database.md` | Interactions (Cosmetics row); smoking items (Heady Bong) | "A skin changes no stat"; the cosmetic glow |
| `design/gdd/inventory-storage.md` | Containers table | The dresser |
| `design/gdd/save-load.md` | Rules 12–15 | Guest records in the host's save; a guest's own saves untouched |
| `design/gdd/hud-catch-banner.md` | Rule 12 | The milestone banner and its queue |
| `design/gdd/player-controller.md` | Visual/Audio Requirements | First person, no body drawn |
| `docs/architecture/adr-0005-input-actions-contexts-and-settings-file.md`, `adr-0008-save-section-registry-and-state-ownership.md` | Settings file; section byte budgets | The wardrobe sits beside the settings file, outside the save and its budget |

## Acceptance Criteria

Story types: **Logic** needs an automated unit test (`tests/unit/cosmetics/`); **Integration** needs an integration test or a documented playtest; **Visual** needs a retained screenshot in `production/qa/evidence/`; **Check** is a measured gate. ACs marked *provisional* depend on Multiplayer or Home & Dock Menus, which were in design when this was written.

- **AC-1** (Logic, rule 1) — **GIVEN** two players with the same loadout, one with a piece chosen in every slot and one all Stock, **WHEN** each resolves every stat key (Gear & Item Database Formula 1) and runs a catch request with the same seed, **THEN** every value and the catch result are identical, and no cosmetic id appears in either loadout.
- **AC-2** (Logic, rules 2, 3) — **GIVEN** a New wardrobe, **WHEN** it is read, **THEN** `hat`, `jacket`, `kayak`, `rod`, `smoke`, `set_piece` and every mount and photo spot are Stock; **GIVEN** a slot with a chosen piece, **WHEN** Stock is picked, **THEN** the slot is Stock.
- **AC-3** (Logic, rule 4) — **GIVEN** fixture data and an empty wardrobe, **WHEN** `pond_completed(P)`, `area_completed(A)`, the first `trophy_landed` for entry E and a Lost Legend's `entry_logged(L)` arrive, **THEN** `pond:P`, `area:A`, `mount:E` and `photo:L` are each earned with one `cosmetic_earned`; a second `trophy_landed` for E raises nothing; `legends:A` is not earned while any of A's Lost Legend entries is unlogged and is earned when the last one is logged (fixture with 4).
- **AC-4** (Logic, rule 5) — **GIVEN** an area's set data with a slot missing, a slot used twice, or a pond outside the area, **WHEN** the data loads, **THEN** the load check refuses it, naming the area.
- **AC-5** (Logic, rule 6) — **GIVEN** any wardrobe, **WHEN** `title_raised` arrives, **THEN** nothing is earned.
- **AC-6** (Logic, rule 7) — **GIVEN** a wardrobe holding `pond:P`, **WHEN** a blackout, an overnight and a save and load happen, **THEN** `pond:P` is still held.
- **AC-7** (Integration, rule 8) — **GIVEN** `pond:P` earned and a rod skin chosen while playing slot 1, **WHEN** New Sesh starts slot 2, **THEN** `pond:P` is held and the rod skin still shows.
- **AC-8** (Integration, rule 9, *provisional*: Multiplayer) — **GIVEN** a guest in a host's session, **WHEN** the guest's log raises `pond_completed(P)`, **THEN** the guest's wardrobe holds `pond:P`, and the guest's three save slots are byte-identical to before the session.
- **AC-9** (Logic, rule 10) — **GIVEN** an empty wardrobe and a save whose local player record has `has_reached(pond:P)` and `has_reached(area:A)`, row E with `best_trophy` true and `best_lb` 1.38, row F with `best_trophy` false, and every Lost Legend of area A logged (L among them), and whose guest record G has `has_reached(pond:Q)`, **WHEN** it loads, **THEN** `pond:P`, `area:A`, `legends:A`, `mount:E` (weight 1.38) and `photo:L` are held and marked seen, `mount:F` and `pond:Q` are not, and no `cosmetic_earned` is raised.
- **AC-9b** (Integration, rule 10, *provisional*: Multiplayer) — **GIVEN** a guest whose record in the host's save meets `pond:P`, and a guest wardrobe without it, **WHEN** the host restores that record on join, **THEN** the guest's wardrobe holds `pond:P` marked seen, no banner shows on either game, and a second restore changes nothing.
- **AC-9c** (Logic, rules 5, 8, 10) — **GIVEN** a wardrobe holding `mount:E` at 1.2 lb, **WHEN** `trophy_landed(local, E, 1.3)` arrives from any save, **THEN** the stored weight is 1.3; **WHEN** `trophy_landed(local, E, 1.25)` arrives, **THEN** it stays 1.3; **WHEN** `trophy_landed(guest_G, E, 1.5)` arrives on the host, **THEN** the host's stored weight is unchanged; **GIVEN** a save that has never caught E, **WHEN** the shack loads with E mounted, **THEN** the plaque reads "1.3 lb". **GIVEN** a stored weight of 1.3, **WHEN** a save whose local record has E with `best_trophy` true and `best_lb` 1.35 loads, **THEN** it is 1.35; with `best_lb` 1.25 it stays 1.3.
- **AC-9d** (Integration, rules 8, 9, *provisional*: Multiplayer) — **GIVEN** a guest wardrobe holding `mount:E` at 1.2 lb, **WHEN** the guest lands a 1.3 lb trophy E in the host's session, **THEN** the guest's stored weight is 1.3 and the host's wardrobe is unchanged; **GIVEN** a guest's first trophy F at 0.9 lb there, **THEN** the guest's wardrobe holds `mount:F` at 0.9.
- **AC-10** (Integration, rule 11) — **GIVEN** a player on foot in the shack, **WHEN** they press E at the dresser, **THEN** the dresser screen opens with a Wardrobe tab; **GIVEN** a player on the dock, on the water or in the flip phone, **THEN** no route opens the Wardrobe.
- **AC-11** (Integration, rule 12, *provisional*: Multiplayer) — **GIVEN** a host with mount M in spot 1 and a guest with mount N earned, **WHEN** both are in the host's shack, **THEN** spot 1 shows M with the host's stored weight for both, and the guest's Decor section accepts no change; **WHEN** the host moves M to spot 2, **THEN** the guest's shack shows it there within one update.
- **AC-12** (Visual, rule 13) — **GIVEN** a player with rod, smoke and kayak skins chosen, **THEN** a retained first-person screenshot shows each skin; **GIVEN** two players in co-op, **THEN** a retained screenshot from player B shows player A's hat, jacket, kayak, rod and smoke skin.
- **AC-13** (Integration, rule 14) — **GIVEN** `pond_completed(P)` earning piece X, **THEN** the `pond_completed` banner reads "New look: X" and no separate banner is queued; **GIVEN** a trophy landing earning `mount:E`, **THEN** its catch banner carries "New look: [E] mount"; and X shows NEW in the Wardrobe until it is viewed once.
- **AC-13b** (Integration, rule 14) — **GIVEN** `banner_queue_max` 3 and an idle lower band, with `mount:E` already held, **WHEN** one landing of E completes Pond 4 and the area, is a trophy, and raises its events in the order `rarity_completed`, `strain_unlocked`, `pond_completed` (jacket), `area_completed` (kayak), `title_raised`, **THEN** the catch, strain, pond ("New look: [jacket]") and area ("New look: [kayak skin]") banners show in that order, and `rarity_completed` and `title_raised` are dropped.
- **AC-14** (Logic, Formula 1) — **GIVEN** the full content data, **WHEN** rewards are counted, **THEN** there are 368, of which 48 are set pieces; **GIVEN** one-area data, **THEN** 46 and 6.
- **AC-15** (Logic, Formula 2's mechanism) — **GIVEN** entry E and a seeded sequence whose first trophy is the 7th landing, **WHEN** the landings run, **THEN** `mount:E` is earned on the 7th and not before. (The trophy rate itself is the Fish Database's, verified by its own ACs; Cosmetics does not compute Formula 2.)
- **AC-16** (Logic, spot knobs) — **GIVEN** `mount_spots` of 0 or 13, or `photo_spots` of 0 or 9, **WHEN** the data loads, **THEN** it is refused, naming the knob; values of 1 and 12, and 1 and 8, load.
- **AC-17** (Logic, edge: several keys) — **GIVEN** a landing that completes Pond 4 and its area and is a trophy, **THEN** 3 rewards are earned and 3 `cosmetic_earned` are raised in the order `mount:E`, `pond:P4`, `area:A` (Fishing Log's event order).
- **AC-18** (Logic, edge: repeat) — **GIVEN** a wardrobe holding `pond:P`, **WHEN** `pond_completed(P)` arrives from another save, **THEN** no event is raised and no NEW mark is set.
- **AC-19** (Integration, edge: lost wardrobe) — **GIVEN** an unreadable wardrobe file, **WHEN** the game starts and a save holding `has_reached(pond:P)` loads, **THEN** the bad file is kept under another name, one warning is logged, every slot starts Stock, and `pond:P` is held.
- **AC-20** (Integration, edge: unknown id, *provisional*: Multiplayer) — **GIVEN** a guest who sends an unknown hat id, **THEN** the host shows Stock for that hat and logs one warning.
- **AC-21** (Logic, edge: auto-place and retire) — **GIVEN** 2 of 6 mount spots empty, **WHEN** a mount is earned, **THEN** it fills the first empty spot; with all 6 full, no spot changes; **GIVEN** a back-fill adding 8 mounts to 6 empty spots, **THEN** the 6 rarest (ties by Fish Database id) are placed, and the same input always gives the same wall; **GIVEN** a chosen piece that a data update retires, **THEN** its slot shows Stock and its key is kept.
- **AC-21b** (Logic, rule 12) — **GIVEN** mount M in spot 1, **WHEN** M is chosen for spot 3, **THEN** spot 3 shows M and spot 1 shows Stock.
- **AC-21c** (Logic, rule 8) — **GIVEN** two stubbed account ids on one machine, **WHEN** account 1 earns `pond:P`, **THEN** account 2's wardrobe does not hold it.
- **AC-21d** (UI, UI Requirements) — **GIVEN** area A not complete, **THEN** the Wardrobe lists the `legends:A` piece as "???"; **WHEN** `area_completed(A)` arrives, **THEN** it shows its silhouette and hint (retained screenshot of both).
- **AC-22** (Check, performance) — **GIVEN** full-game data and a record that meets every key, **WHEN** back-fill runs on min-spec hardware (platform decision 2026-12-14), **THEN** it takes at most 5 ms, and the wardrobe file with all 368 keys and every slot chosen is at most 16 KB (proposed: about 25 bytes a key × 368 ≈ 9 KB, plus 288 mount weights at about 8 bytes ≈ 2.3 KB, so about 11–12 KB, with headroom; no save budget applies because the wardrobe is outside the save).

## Open Questions

| # | Question | Owner | By |
|---|---|---|---|
| 1 | How the wardrobe is stored, whether Steam Cloud syncs it, and what it does with no Steam account id (dev builds, Steam not running) (→ ADR, beside ADR-0005's settings file) | technical-director | Before Cosmetics stories |
| 2 | How a skin is drawn on any rod, kayak or smoking item: a palette-swap shader or a shared UV layout (→ ADR) | technical-artist | Before Cosmetics stories |
| 3 | A default per-player look in co-op so friends tell each other apart with no cosmetics (art bible Section 5, deferred) | art-director; Multiplayer | Alpha co-op phase |
| 4 | Regional shacks: do they all show the same decor choices, and with the same spot counts? (Assumed yes.) | Pond & Area Travel; level-designer | When the 2nd area's shack is built |
| 5 | Names and themes of the 8 regional sets | writer; art-director | Per area |
| 6 | Should anything show your own clothes in play (a shack mirror)? | Owner | Full Vision |
