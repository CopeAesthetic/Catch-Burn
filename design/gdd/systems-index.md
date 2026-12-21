# Systems Index: Catch n' Burn

> **Status**: Active — the enumeration was approved by the owner on 2026-11-16 (Next Steps); 30 of 30 GDDs written, 30 reviewed, 30 Approved (the last six, Pond & Area Travel, Lost Legends, Cosmetics, Flip Phone & FishMail, Home & Dock Menus and Multiplayer, approved at `/design-review` 2026-12-20, lean, fresh context; post-approval fixes not re-reviewed; Flip Phone's Confirm question decided by the owner the same day: Fly and Send home confirm).
> **Created**: 2026-11-16
> **Last Updated**: 2026-12-20 (approval pass: rows 14, 15, 23, 25, 28 and 30 set to Approved with their review logs; Depends On for rows 15, 23, 25, 28 and 30 brought into line with each GDD's owed index edit; tracker updated); 2026-12-20 (index sync: the seven GDDs written 2026-12-18 and 2026-12-19 (Pond & Area Travel, Lost Legends, Shop (Jane), Cosmetics, Flip Phone & FishMail, Home & Dock Menus, Multiplayer) entered in the enumeration with each file's own status, and the tracker counts updated); before that 2026-12-01 (`/design-review`, lean: Gear & Item Database, Inventory & Storage, Day, Night & Sleep, Settings & Input and Save/Load re-approved, 0 blocking each, so all 23 GDDs are Approved; reviews in `design/gdd/reviews/`); before that 2026-11-30 (`/review-all-gdds` Run 3, FAIL: 6 blocking consistency issues; Day, Night & Sleep, Settings & Input, Gear & Item Database, Inventory & Storage and Save/Load set to Needs Revision, see `design/gdd/gdd-cross-review-2026-11-30.md`; all six blockers fixed the same day with owner approval (C3-01 resolved in Save/Load, so Deliveries & Drop Box stays Approved), the five await re-review; before that, stale references fixed after `/gate-check technical-setup` 2026-11-30, Concern 2: this status line, the tracker count and Next Steps; the engine prototype for the retro look and the 3:1 shade gap concluded PROCEED, `prototypes/retro-shade-concept/REPORT.md`); before that 2026-11-25 (Audio second design review, lean: APPROVED, 0 blocking and 3 recommended (applied after approval, not re-reviewed), status Approved; before that Audio first design review, lean: NEEDS REVISION, 2 blocking (cover cues could not escape a bus-level cover duck; AC-1 bus count) and 9 recommended, all revised the same session after owner decisions (internal SFX world / SFX cover buses under Sound effects), status In Review, re-review pending; before that Audio Designed, lean, guided; before that Scene Flow & Loading sixth design review, lean: APPROVED, 0 blocking and 7 recommended; fifth design review, lean: NEEDS REVISION, 2 blocking (the `load_min_s` pair check that could never fire; Save/Load's Edge Case and AC-8 still running a Travel's quit at the load's end) and 8 recommended, the blockers and 6 recommended revised the same session after three owner decisions (the backup promotion runs after a Repack's fade up; this system owns back to the menu's Hold; the Travel quit against `quit_wait_cap_s` is Open Question 12), owed edits 18-20 made to Save/Load and the registry, status In Review, re-review pending; before that Scene Flow & Loading fourth design review, lean: NEEDS REVISION, 2 blocking and 12 recommended, all revised the same session, status In Review; before that Scene Flow & Loading third design review, lean: NEEDS REVISION, 1 blocking (a quit during Repack's load: Scene Flow and Save/Load rule 6 queued it, Save/Load rule 5 said exit at once) and 15 recommended, all revised the same session after three owner decisions (owed edits 12-15 made to Save/Load, Settings & Input, Day, Night & Sleep and the registry), status In Review, re-review pending; before that Scene Flow & Loading second design review, lean: NEEDS REVISION, 3 blocking and 11 recommended, the 3 blocking revised the same session, status In Review, re-review pending, owed edit 11 made to Save/Load; before that Scene Flow & Loading Designed, lean, guided; before that HUD & Catch Banner eighth design review, lean: APPROVED, 0 blocking and 8 recommended, status Approved; before that HUD & Catch Banner sixth design review, lean: NEEDS REVISION, 1 blocking (a tangle at midnight held the overnight with no midnight line defined) and 5 recommended, all revised the same day; stays In Review, re-review pending, owed edit 11 to Day, Night & Sleep not yet made; before that HUD & Catch Banner fifth design review, lean: NEEDS REVISION, 1 blocking (the open-water shade hint, Bite Timing's call left unmade) and 2 recommended, all revised the same day; stays In Review, re-review pending; before that HUD & Catch Banner Designed, lean, guided; before that Deliveries & Drop Box Approved at its re-review, lean, 0 blocking, 1 recommended and 1 nice-to-have text fix applied; /consistency-check PASS; before that Deliveries & Drop Box first design review, lean: NEEDS REVISION, 1 blocking (guest-eviction wording vs Economy) and 6 recommended, all applied the same day; In Review, re-review pending; before that Economy Approved at its second design review, lean, 0 blocking, 4 recommended (the first review was NEEDS REVISION, 2 blocking, both fixed); before that Deliveries & Drop Box Designed, lean, guided; before that Economy Designed, lean, guided, then first reviewed and revised, In Review; before that Reel-in Needle Approved at the third design review, 2026-11-23, lean, 0 blocking (the first two reviews were NEEDS REVISION, 3 and 1 blocking, all fixed); before that Reel-in Needle Designed, lean, guided; before that Bite Timing Approved at the third design review, 2026-11-23, lean, 0 blocking (the first two reviews were NEEDS REVISION, 2 blocking each, all fixed); before that Bite Timing Designed; 2026-11-22 Chill Meter & Smoking Approved at its second design review; 2026-11-17 `/review-all-gdds` FAIL: Player Controller, Day, Night & Sleep and Retro Rendering set to Needs Revision, see `design/gdd/gdd-cross-review-2026-11-17.md`)
> **Source Concept**: design/gdd/game-concept.md (written from design/game-brief.md, which remains the detailed record)

Review gates: TD-SYSTEM-BOUNDARY, PR-SCOPE and CD-SYSTEMS were skipped (lean review mode). They are not approvals.

---

## Overview

Catch n' Burn is a first-person fishing collect-a-thon whose core loop is catch fish → sell fish → buy weed → smoke weed → unlock rarer fish → unlock better weed → repeat, across 8 regions and 32 ponds. The mechanical scope is 30 systems. A small fishing core (cast, bite, needle) sits on two data foundations (fish and gear), and is gated by a consumable progression layer (strains and the Chill Meter) that a second meter (Hunger and Munchies) holds in check. Around that sit a day-based economy that pays out overnight, a flip phone that is the whole menu system, and late-arriving co-op.

This index was written before the game's five pillars were defined (they are now in `design/gdd/game-concept.md`), so its priority reasoning cites the brief's pitch and its "what they feel" line (chill, a bit silly, quietly hooked on filling the log). Nothing in it conflicts with the pillars.

**Core**

- **Player Controller.** Walking in the shack and on the dock, paddling the kayak, and first-person look. Everything the player does starts here, so it is designed early even though it is simple.
- **Interaction (E).** Prompts and "use" for every interactable: bed, fridge, dresser, computer, Drop Box, Map, Tackle Box, Cooler, kayak.
- **Day, Night & Sleep.** The clock from sunrise to midnight, the midnight drift-off, the bed, and what happens overnight: Jimmy's payout, deliveries, and fish spoiling. It was split from shade because these rules grew.
- **Settings & Input** *(inferred)*. Named input actions for keys, mouse and gamepad, plus the Audio, Graphics, Controls and Accessibility tabs. The brief's menus name them; a gamepad layout ships at MVP (owner decision 2026-11-16, for the 60 fps Steam Deck target); accessibility options live here and in the HUD. Designed 2026-11-16: `design/gdd/settings-input.md`.
- **Scene Flow & Loading** *(inferred)*. Menu → shack → pond → other ponds and areas, with the kayak push-off cutscene and area loading screens. Each pond is its own level.
- **Retro Rendering** *(inferred)*. Low internal resolution, vertex wobble, ordered dithering, fog, the CRT option, and the vibrance and blur pass the Chill Meter drives. The art bible fixes the look; this system owns making it work in Godot. Designed 2026-11-17: `design/gdd/retro-rendering.md`. It also owns the sun's path, which Shade Sweet Spots reads, and the 3:1 shade-gap guarantee.

**Gameplay**

- **Shade Sweet Spots.** Tree shadows that move with the sun and mark where bites come fast. It is the game's one spatial decision, so it must stay readable (art bible Principle 3).
- **Casting & Tangle.** Hold-to-charge cast and the mash-to-free tangle on the bank.
- **Bite Timing.** The wait (about 5 s open, 2 s in shade, with jitter), FISH ON, the 1.5 s hook-set, and which fish bites.
- **Reel-in Needle.** The gauge: green +1, blue +3, miss −1, below 0 escapes. This is where the loop's skill lives; the owner played it in the sketch and said it "felt great".
- **Chill Meter & Smoking.** F to smoke, the five states, YAK LOCKED, and what each state does to odds and to the screen. It is the progression gate and the comedy at once.
- **Hunger, Munchies & Drunk.** The two-phase bar that limits smoking, eating, and beer with its blackout. Without it smoking is a button to spam.

**Progression**

- **Strains & Unlock Chain.** The four tiers per pond and what unlocks each.
- **Pond & Area Travel.** The shack Map's pictures, Joe's tickets, and the rule that every non-Lost-Legend species must be caught to buy the next pond.
- **Lost Legends.** The victory-lap fish, how they are hooked, and Straight Fire. An area's four open when that area's 36 other fish are caught (owner decision 2026-11-16).
- **Fishing Log & Unc.** The log of every species, Ask Unc, and Unc's stories. This is the "quietly hooked on filling the log" payoff. **It owns the record of which species have been caught** (changed 2026-11-16 after `/design-review`): strains, pond and area unlocks, and Lost Legends all read that one record. The record is MVP; the phone screen and Unc's stories arrive with the Flip Phone in the Vertical Slice.

**Economy**

- **Fish Database & Spawn Tables.** All 320 fish, junk catches, weights, and what bites where under which tier.
- **Gear & Item Database** *(inferred)*. Rods, lines, lures, smoking items, food, coolers, stringers and kayaks, and the stats each one changes. The catalogue exists in the content file, but nothing defined how gear modifies the cast, bite and needle.
- **Inventory & Storage.** Stringer, Cooler and Tackle Box slots on the water; fridge and dresser at home.
- **Economy.** Fish prices, Appraise, Quick Sell, spoilage, strain prices, tickets and pictures. The player must understand what a fish is worth before the Drop Box versus Quick Sell choice means anything.
- **Shop (Jane).** Yo Puff Delivery's three tabs.
- **Deliveries & Drop Box.** Orders, overnight delivery, and selling fish through the box. In the MVP it also owns a stand-in order screen at the dock for buying from The Guy and for Quick Sell (owner decision 2026-11-16), until the Flip Phone replaces it.
- **Cosmetics** *(inferred)*. What the dresser stores: four kinds, all earned by fishing, never bought (owner decision 2026-11-16): clothes for your fisherman, kayak and rod skins, shack decorations, and smoking gear skins. They come from milestones such as finishing a pond or an area, landing a trophy, or a Lost Legend. Because they are earned, not bought, this system depends on the Fishing Log's milestones, not on Jane's shop.

**Persistence**

- **Save/Load (Repack).** Saving, continuing, and what a save holds, including the rule that progress belongs to the host's save in co-op.

**UI**

- **Flip Phone & FishMail.** The phone, its six contacts, texts, and the computer skin.
- **HUD & Catch Banner**. Meters, FISH ON, the gauge, cash, prompts, and the "TV broadcast" banner with its voiced lines.
- **Main Menu & Intro** *(inferred)*. The title at a pinned dusk over a small diorama; New Sesh, Repack (with Delete), Help (the Weather Report's controls and tips), Credits, Quit and a provisional Join a friend; the skippable still-card placeholder intro. Designed 2026-11-24, Approved at the fifth design review 2026-11-24: `design/gdd/main-menu-intro.md` (UX flag: title, slot lists, dialogs, Help, Credits).
- **Home & Dock Menus** *(inferred)*. "Smoke & Tackle", "Stash", and the Drop Box, Map, fridge and dresser screens.

**Audio**

- **Audio.** Ambient ponds per region, retro UI sounds, flip-phone ringtones, voiced banner lines.

**Network**

- **Multiplayer.** Session code, host-authoritative drop-in co-op for 2–4, proximity voice, passing a joint, emotes, kayak bump and tip, and Steam start-up.

---

## Systems Enumeration

| # | System Name | Category | Priority | Status | Design Doc | Depends On |
|---|-------------|----------|----------|--------|------------|------------|
| 1 | Player Controller | Core | MVP | Approved | design/gdd/player-controller.md | Settings & Input; Gear & Item Database (soft); Inventory & Storage (soft); Scene Flow & Loading (soft); Multiplayer (soft) |
| 2 | Interaction (E) | Core | MVP | Approved | design/gdd/interaction.md | Player Controller; Settings & Input; Day, Night & Sleep (soft); Retro Rendering (soft) |
| 3 | Day, Night & Sleep | Core | MVP | Approved | design/gdd/day-night-sleep.md | — (soft: Settings & Input; Scene Flow & Loading; Multiplayer; Player Controller; Casting & Tangle; Bite Timing; Reel-in Needle) |
| 4 | Settings & Input (inferred) | Core | MVP | Approved | design/gdd/settings-input.md | — (soft: Multiplayer; Scene Flow & Loading) |
| 5 | Scene Flow & Loading (inferred) | Core | Vertical Slice | Approved | design/gdd/scene-flow-loading.md | Save/Load (Repack); Settings & Input; Player Controller (soft: Day, Night & Sleep; Retro Rendering) |
| 6 | Retro Rendering (inferred) | Core | MVP | Approved | design/gdd/retro-rendering.md | — (soft: Settings & Input; Day, Night & Sleep; Casting & Tangle; Player Controller; Scene Flow & Loading) |
| 7 | Shade Sweet Spots | Gameplay | MVP | Approved | design/gdd/shade-sweet-spots.md | Day, Night & Sleep; Retro Rendering; Casting & Tangle (soft) |
| 8 | Casting & Tangle | Gameplay | MVP | Approved | design/gdd/casting-tangle.md | Player Controller; Gear & Item Database; Settings & Input; Shade Sweet Spots (the water test; no data cycle); Bite Timing (soft: two calls back into this system); Hunger, Munchies & Drunk (soft, provisional `can_fish`) |
| 9 | Bite Timing | Gameplay | MVP | Approved | design/gdd/bite-timing.md | Casting & Tangle; Shade Sweet Spots; Fish Database & Spawn Tables; Strains & Unlock Chain; Chill Meter & Smoking; Gear & Item Database; Settings & Input; Fishing Log & Unc; Day, Night & Sleep (soft); Reel-in Needle (soft: `catch_resolved`); Lost Legends (soft, provisional `lost_legend_due`); Pond & Area Travel (soft, provisional) |
| 10 | Reel-in Needle | Gameplay | MVP | Approved | design/gdd/reel-in-needle.md | Bite Timing; Fish Database & Spawn Tables; Gear & Item Database; Settings & Input; Chill Meter & Smoking (soft: `yak_locked`) |
| 11 | Chill Meter & Smoking | Gameplay | MVP | Approved | design/gdd/chill-meter-smoking.md | Strains & Unlock Chain; Inventory & Storage; Gear & Item Database; Retro Rendering; Settings & Input; Player Controller (soft); Day, Night & Sleep (soft); Hunger, Munchies & Drunk (soft, provisional `can_smoke`); Bite Timing (soft: the YAK LOCK bonus spent report) |
| 12 | Hunger, Munchies & Drunk | Gameplay | MVP | Approved | design/gdd/hunger-munchies-drunk.md | Chill Meter & Smoking; Inventory & Storage; Gear & Item Database; Settings & Input (soft); Day, Night & Sleep (soft); Player Controller (soft: the state that gates `eat`) |
| 13 | Strains & Unlock Chain | Progression | MVP | Approved | design/gdd/strains-unlock-chain.md | Fish Database & Spawn Tables; Fishing Log & Unc |
| 14 | Pond & Area Travel | Progression | Alpha | Approved | design/gdd/pond-area-travel.md | Fishing Log & Unc; Economy; Scene Flow & Loading; Fish Database & Spawn Tables (soft); Interaction (E) (soft: the Map) |
| 15 | Lost Legends | Progression | Alpha | Approved | design/gdd/lost-legends.md | Strains & Unlock Chain; Fishing Log & Unc; Pond & Area Travel; Bite Timing; Fish Database & Spawn Tables; Chill Meter & Smoking; Day, Night & Sleep; Flip Phone & FishMail (soft) |
| 16 | Fishing Log & Unc | Progression | MVP | Approved | design/gdd/fishing-log-unc.md | Fish Database & Spawn Tables; Save/Load (Repack); Day, Night & Sleep (soft) |
| 17 | Fish Database & Spawn Tables | Economy | MVP | Approved | design/gdd/fish-database-spawn-tables.md | — |
| 18 | Gear & Item Database (inferred) | Economy | MVP | Approved | design/gdd/gear-item-database.md | Fish Database & Spawn Tables (soft) |
| 19 | Inventory & Storage | Economy | MVP | Approved | design/gdd/inventory-storage.md | Gear & Item Database; Fish Database & Spawn Tables; Day, Night & Sleep; Interaction (E) (hard at MVP); Reel-in Needle; Strains & Unlock Chain (soft); Settings & Input (soft); Save/Load (Repack) (soft) |
| 20 | Economy | Economy | MVP | Approved | design/gdd/economy.md | Fish Database & Spawn Tables; Gear & Item Database; Strains & Unlock Chain; Day, Night & Sleep; Inventory & Storage; Fishing Log & Unc (the `sold` count); Deliveries & Drop Box (provisional: the box and orders); Pond & Area Travel (soft, provisional) |
| 21 | Shop (Jane) | Economy | Alpha | Approved | design/gdd/shop-jane.md | Economy; Gear & Item Database; Inventory & Storage; Deliveries & Drop Box |
| 22 | Deliveries & Drop Box | Economy | MVP | Approved | design/gdd/deliveries-drop-box.md | Day, Night & Sleep; Economy; Inventory & Storage; Interaction (E); Strains & Unlock Chain; Save/Load (Repack) (provisional: Shop (Jane); Pond & Area Travel; Multiplayer) |
| 23 | Cosmetics (inferred) | Progression | Full Vision | Approved | design/gdd/cosmetics.md | Fishing Log & Unc; Fish Database & Spawn Tables; Home & Dock Menus; Gear & Item Database (soft); Save/Load (soft); Multiplayer (soft); Inventory & Storage (soft) |
| 24 | Save/Load (Repack) | Persistence | Vertical Slice | Approved | design/gdd/save-load.md | Gear & Item Database (soft); Settings & Input (soft); Player Controller (soft); Day, Night & Sleep |
| 25 | Flip Phone & FishMail | UI | Vertical Slice | Approved | design/gdd/flip-phone-fishmail.md | Economy; Shop (Jane); Deliveries & Drop Box; Fishing Log & Unc; Pond & Area Travel; Multiplayer; Settings & Input; Strains & Unlock Chain; Inventory & Storage; Save/Load; Interaction (E) (soft: the Computer); Day, Night & Sleep (soft: the phone's time and day); Main Menu & Intro (soft: the shared help data the Weather Report reads); Lost Legends (soft); Chill Meter & Smoking (soft); Reel-in Needle (soft); HUD & Catch Banner (soft) |
| 26 | HUD & Catch Banner | UI | MVP | Approved | design/gdd/hud-catch-banner.md | Chill Meter & Smoking; Hunger, Munchies & Drunk; Casting & Tangle; Bite Timing; Reel-in Needle; Economy; Fish Database & Spawn Tables (soft); Settings & Input (soft); Day, Night & Sleep (soft: the warnings and who is in bed); Inventory & Storage (soft: stringer, head-home cue); Fishing Log & Unc (soft: NEW / PB / TROPHY, milestones); Strains & Unlock Chain (soft: unlock banner); Player Controller (soft); Retro Rendering (soft: UI layer) |
| 27 | Main Menu & Intro (inferred) | UI | Vertical Slice | Approved | design/gdd/main-menu-intro.md | Save/Load (Repack); Settings & Input; Scene Flow & Loading; Day, Night & Sleep; Player Controller; Retro Rendering (soft) |
| 28 | Home & Dock Menus (inferred) | UI | Vertical Slice | Approved | design/gdd/home-dock-menus.md | Inventory & Storage; Deliveries & Drop Box; Interaction (E); Settings & Input; Hunger, Munchies & Drunk; Pond & Area Travel (soft, provisional) |
| 29 | Audio | Audio | Vertical Slice | Approved | design/gdd/audio.md | Scene Flow & Loading; Day, Night & Sleep; Settings & Input (soft) |
| 30 | Multiplayer | Network | Alpha | Approved | design/gdd/multiplayer.md | Save/Load; Scene Flow & Loading; Day, Night & Sleep; Player Controller; Bite Timing; Main Menu & Intro; Flip Phone & FishMail; every other gameplay system (soft: see the GDD's Dependencies) |

---

## Categories

| Category | Description | Systems here |
|----------|-------------|--------------|
| **Core** | Foundation systems everything depends on | Player Controller, Interaction, Day/Night & Sleep, Settings & Input, Scene Flow, Retro Rendering |
| **Gameplay** | The systems that make the game fun | Shade, Casting, Bite Timing, Needle, Chill Meter, Hunger |
| **Progression** | How the player grows over time | Strains, Travel, Lost Legends, Fishing Log |
| **Economy** | Resource creation and consumption | Fish Database, Gear Database, Inventory, Economy, Shop, Deliveries, Cosmetics |
| **Persistence** | Save state and continuity | Save/Load |
| **UI** | Player-facing information displays | Flip Phone, HUD, Main Menu, Home & Dock Menus |
| **Audio** | Sound and music systems | Audio |
| **Network** | Co-op and platform (custom category) | Multiplayer |

Narrative and Meta are not used: the intro sits with Main Menu & Intro, and accessibility sits with Settings & Input and the HUD.

---

## Priority Tiers

| Tier | Definition | Target Milestone | Design Urgency |
|------|------------|------------------|----------------|
| **MVP** | Required for the core loop to function. Without these, you can't test "is this fun?" | The loop from the browser sketch, rebuilt in Godot | Design FIRST |
| **Vertical Slice** | Required for one complete, polished area. Demonstrates the full experience. | Home + Lil' Puffin' Pond (kickoff §9) | Design SECOND |
| **Alpha** | All features present in rough form. Complete mechanical scope, placeholder content OK. | Full North East, then co-op | Design THIRD |
| **Full Vision** | Polish, edge cases, nice-to-haves, and content-complete features. | Beta / 1.0 | Design as needed |

Counts: 19 MVP · 6 Vertical Slice · 4 Alpha · 1 Full Vision.

---

## Dependency Map

### Foundation Layer (no hard dependencies outside this layer)

1. Fish Database & Spawn Tables — every catch, price, log entry and unlock reads it.
2. Gear & Item Database — defines the stat-modifier contract that cast, bite, needle and meters read.
3. Settings & Input — every control goes through its named actions. Its GDD (2026-11-16) names the hard dependents: Player Controller, Interaction, Casting & Tangle, Bite Timing, Reel-in Needle, Chill Meter & Smoking, Flip Phone & FishMail, Main Menu & Intro; soft: HUD, Retro Rendering, Audio, and every system on game time (the solo pause).
4. Day, Night & Sleep — the clock that shade, payouts, deliveries and spoilage hang on.
5. Retro Rendering — the frame every visual system is drawn through.
6. Save/Load (Repack) — defines what a save is, including whose save co-op progress belongs to. (Hard: Day, Night & Sleep, in this layer. Soft: stores Gear & Item Database ids; Settings & Input's quit path and pause; Player Controller's `place` on a load.)

### Core Layer (depends on foundation)

1. Player Controller — depends on: Settings & Input; Gear (soft); Scene Flow & Loading (soft: the push-off and climb-out); Multiplayer (soft: pushes)
2. Interaction (E) — depends on: Player Controller
3. Scene Flow & Loading — depends on: Save/Load
4. Shade Sweet Spots — depends on: Day, Night & Sleep; Retro Rendering
5. Fishing Log & Unc — depends on: Fish Database; Save/Load; Day, Night & Sleep (soft) (it hears "fish landed" as an event, so it does not depend on the needle)
6. Inventory & Storage — depends on: Gear & Item Database; Fish Database

### Feature Layer (depends on core)

1. Strains & Unlock Chain — depends on: Fish Database; Fishing Log & Unc
1. Casting & Tangle — depends on: Player Controller; Gear & Item Database; Settings & Input; Shade Sweet Spots (the water test); soft: Bite Timing, Hunger, Munchies & Drunk
2. Chill Meter & Smoking — depends on: Strains; Inventory; Gear; Retro Rendering
3. Hunger, Munchies & Drunk — depends on: Chill Meter; Inventory; Gear
4. Bite Timing — depends on: Casting; Shade; Fish Database; Strains; Chill Meter; Gear
5. Reel-in Needle — depends on: Bite Timing; Fish Database; Gear
6. Economy — depends on: Fish Database; Gear; Strains
7. Deliveries & Drop Box — depends on: Day, Night & Sleep; Economy; Inventory; Interaction
9. Shop (Jane) — depends on: Economy; Gear; Inventory; Deliveries
10. Pond & Area Travel — depends on: Fishing Log; Economy; Scene Flow; Fish Database (soft)
11. Lost Legends — depends on: Strains; Fishing Log; Pond & Area Travel; Bite Timing; Fish Database
12. Multiplayer — depends on: Player Controller; Save/Load; every gameplay system

### Presentation Layer (depends on features)

1. HUD & Catch Banner — depends on: Chill Meter; Hunger; Casting; Bite Timing; Needle; Economy; Fish Database (soft)
2. Flip Phone & FishMail — depends on: Economy; Shop; Deliveries; Fishing Log; Travel; Multiplayer
3. Home & Dock Menus — depends on: Inventory; Deliveries; Travel; Interaction
4. Main Menu & Intro — depends on: Save/Load; Settings & Input; Scene Flow
5. Audio — depends on: Scene Flow; Day, Night & Sleep

### Polish Layer (depends on everything)

1. Cosmetics — depends on: Inventory; Fishing Log & Unc; Gear (soft)

**Bottlenecks.** Fish Database (eleven systems lean on it; its doc, written 2026-11-16, added Lost Legends, Pond & Area Travel, Chill Meter & Smoking, Gear & Item Database and the HUD as direct or soft dependents beyond the six this index first listed) and Gear & Item Database (eleven, plus Multiplayer; its doc, re-reviewed 2026-11-16, added Player Controller, Bite Timing, Hunger, Cosmetics and Save/Load). Multiplayer has the opposite shape: it is designed late, but it constrains how every system holds state from the first line of code ("no singleton state that can't be replicated").

**Leaf systems.** Cosmetics, Lost Legends, Audio, Main Menu & Intro: nothing depends on them, so they can be designed late.

---

## Recommended Design Order

| Order | System | Priority | Layer | Agent(s) | Est. Effort |
|-------|--------|----------|-------|----------|-------------|
| 1 | Fish Database & Spawn Tables | MVP | Foundation | systems-designer, economy-designer | M |
| 2 | Gear & Item Database | MVP | Foundation | systems-designer, economy-designer | M |
| 3 | Settings & Input | MVP | Foundation | ux-designer, godot-specialist | S |
| 4 | Day, Night & Sleep | MVP | Foundation | game-designer | L |
| 5 | Retro Rendering | MVP | Foundation | technical-artist, godot-shader-specialist | M |
| 6 | Save/Load (Repack) | Vertical Slice | Foundation | lead-programmer, game-designer | M |
| 7 | Player Controller | MVP | Core | game-designer | S |
| 8 | Interaction (E) | MVP | Core | game-designer, ux-designer | S |
| 9 | Fishing Log & Unc | MVP | Core | game-designer, writer | S |
| 10 | Strains & Unlock Chain | MVP | Feature | game-designer | S |
| 11 | Shade Sweet Spots | MVP | Core | game-designer, technical-artist | M |
| 12 | Inventory & Storage | MVP | Core | systems-designer | M |
| 13 | Casting & Tangle | MVP | Feature | game-designer | S |
| 14 | Chill Meter & Smoking | MVP | Feature | game-designer, systems-designer | M |
| 15 | Hunger, Munchies & Drunk | MVP | Feature | systems-designer | S |
| 16 | Bite Timing | MVP | Feature | game-designer, systems-designer | S |
| 17 | Reel-in Needle | MVP | Feature | game-designer | M |
| 18 | Economy | MVP | Feature | economy-designer | L |
| 19 | Deliveries & Drop Box | MVP | Feature | game-designer, economy-designer | S |
| 20 | HUD & Catch Banner | MVP | Presentation | ux-designer, art-director | M |
| 21 | Scene Flow & Loading | Vertical Slice | Core | game-designer, godot-specialist | S |
| 22 | Flip Phone & FishMail | Vertical Slice | Presentation | ux-designer | L |
| 23 | Home & Dock Menus | Vertical Slice | Presentation | ux-designer | M |
| 24 | Main Menu & Intro | Vertical Slice | Presentation | ux-designer, narrative-director | S |
| 25 | Audio | Vertical Slice | Presentation | audio-director, sound-designer | M |
| 26 | Pond & Area Travel | Alpha | Feature | game-designer | S |
| 27 | Shop (Jane) | Alpha | Feature | economy-designer, ux-designer | S |
| 28 | Lost Legends | Alpha | Feature | game-designer | S |
| 29 | Multiplayer | Alpha | Feature | network-programmer, technical-director | L |
| 30 | Cosmetics | Full Vision | Polish | game-designer | S |

Effort: S = 1 session, M = 2–3 sessions, L = 4+ sessions. These are estimates, not measurements.

Chill Meter & Smoking (14) and Hunger, Munchies & Drunk (15) are designed back to back because of the cycle below.

**Save/Load is designed 6th although it is a Vertical Slice system** (changed 2026-11-16 after the producer's gate finding). Its design doc decides who owns a save, and it must carry a short "co-op state rules" section: what the host holds, what replicates, and what a guest keeps. Inventory (12th) and Economy (18th) store state, so those rules have to exist before their docs fix a shape for it. Building Save/Load still waits for the Vertical Slice; only the design moves up.

---

## Circular Dependencies

- **Chill Meter & Smoking ↔ Hunger, Munchies & Drunk.** Smoking speeds up Hunger and Munchies, and maxed Munchies blocks smoking and fishing. Resolution: a two-line contract. Chill Meter announces "smoked" with the hit's size; Hunger exposes "can act". Neither reads the other's internals, and the two GDDs are written back to back.
- **Player Controller ↔ Interaction (E) (soft one way; added 2026-11-17, Interaction design review C-05).** Interaction reads Player Controller's `aim_ray`, state, `at_berth` and paddle holds (hard); Player Controller needs Interaction's prompt to board the kayak and get out. Resolution: a relay. The boarding and getting-out callbacks, and the `query` for "Get out", stay Player Controller's; Interaction only relays `use`. Neither reads the other's internals.
- **Avoided: Strains → Fishing Log → Reel-in Needle → Bite Timing → Strains.** Strains read the caught-species record, and bites read the strain tier. The loop is cut by having the needle announce "fish landed" as an event that the Fishing Log hears; the log depends only on the Fish Database.
- **Day, Night & Sleep ↔ Bite Timing (soft both ways; added 2026-11-17, cross-GDD review C-10).** Day, Night & Sleep reads only Bite Timing's per-player `catch_in_progress` flag (for the midnight grace); Bite Timing reads only `is_night`. Neither reads the other's internals, and either works without the other (no grace; no night waits).
- **Gear & Item Database ↔ the systems gear modifies** (Casting, Bite Timing, Needle, Chill Meter, Hunger, Inventory). Gear changes their numbers, and they define the numbers. Resolution: the Gear database owns the list of stat keys and how modifiers stack; each gameplay system owns its base values. This is why Gear is designed second.
- **Casting & Tangle ↔ Bite Timing (soft in this direction; added 2026-11-22, Casting & Tangle design).** Bite Timing depends on Casting for the landing point; Casting takes two calls back from it, `bite_started` and `catch_ended`. Neither reads the other's internals: Casting holds only the line's state, Bite Timing only the wait and the bite.
- **Bite Timing ↔ Reel-in Needle (soft in this direction; added 2026-11-23, Bite Timing design).** The Needle depends on Bite Timing for the hooked catch (`fish_hooked`); Bite Timing takes one call back, `catch_resolved(player, landed | lost)`, to end the catch and send the landed-only flag reports. Neither reads the other's internals.
- **Economy ↔ Deliveries & Drop Box (added 2026-11-23, Deliveries & Drop Box design).** Deliveries holds the box and the order lines and calls Economy to price a box (`price_box`) and charge an order (`order_strain`); Economy answers with payouts and prices and never calls Deliveries. Neither reads the other's internals.
- **Casting & Tangle ↔ Shade Sweet Spots (no data cycle; added 2026-11-22).** Casting calls Shade's `is_water(point)`; Shade reads Casting's `cast_max_m`, a constant (29.9 m). Neither reads the other's state.

---

## High-Risk Systems

| System | Risk Type | Risk Description | Mitigation |
|--------|-----------|-----------------|------------|
| Multiplayer | Technical / Scope | Host-authoritative co-op through GodotSteam touches every system. Retrofitting it onto single-player state is the classic failure. A local build cannot show how it feels with latency. GodotSteam on Godot 4.7 is not covered by `docs/engine-reference/godot/`. | The co-op state rules are written in the Save/Load GDD (6th). Check GodotSteam against Godot 4.7 before the Multiplayer GDD. Test with real peers. |
| Fish Database & Spawn Tables | Scope | 320 fish need data and recognisable art. A solo developer cannot hand-draw 320 unique models. | The art bible's parts-kit rule for fish. Build North East's 40 first and measure the cost per fish. |
| Shade Sweet Spots | Technical / Design | Shade must read at low resolution through fog and dither, and must be the same for every player in co-op. | Compute shade from sun and tree positions, not from the renderer. Check the art bible's 3:1 shade gap in engine. |
| Retro Rendering | Technical | The sketch's look was built in three.js. Vertex wobble, dithering and the vibrance pass are unproven in Godot 4.7 Forward+. | An engine prototype (`/prototype --path engine`) for the look and the shade gap before art production. |
| Economy | Design | Prices must stay meaningful across 32 ponds, 128 strains and two ways to sell, with spoilage. | Model it with `/balance-check` once the Fish and Gear databases exist. The sketch's numbers are guesses. |
| Save/Load (Repack) | Technical / Design | Co-op progress belongs to the host's save and a guest's save is untouched. That rule shapes the save format. | Its GDD is 6th in the design order, ahead of every system that stores state, and includes the co-op state rules. |
| Cosmetics | Scope | Four kinds of earned cosmetic is a lot of art for one developer, and clothes only show in co-op. | Stay at Full Vision; start with kayak and rod skins, which the player always sees. |

---

## Constraints from the Cross-GDD Review (2026-11-17)

`/review-all-gdds` (`design/gdd/gdd-cross-review-2026-11-17.md`) found risks that systems not yet designed must answer (owner decision 2026-11-17: record them here so `/design-system` picks them up). Each GDD below must state its answer.

| GDD | Must answer | Finding |
|---|---|---|
| Economy | Price the smoking items in ladder order so items beaten outright still have a place, or cut them; price The Unc Stick late or make it a Fishing Log milestone reward | D-02, D-03 |
| Economy (with Chill Meter & Smoking) | Stop a YAK LOCK Legendary farm on a finished pond (lower prices for repeat catches, or a limit on the bonus). **Answered 2026-11-23**: Economy Formula 2 (a repeat Legendary pays ×0.6 a sale down to ×0.4) with Chill Meter's re-arm | D-11 |
| Economy | A late-game money sink, or accept the surplus | D-17 |
| Economy, Deliveries & Drop Box, Multiplayer | In co-op, whose cash the Drop Box payout is (the box is a world section, cash a player section). **Answered 2026-11-23** (Economy rule 8): one wallet per player; the player who dropped a catch is paid for it | D-13 |
| Reel-in Needle | A rarity spread wider than the full gear band (halve/double plus flats), or narrower per-key gear limits; whether difficulty rises between ponds or areas | D-04 (answered 2026-11-23: per-key limits, its Formula 1), D-16 (open: its Open Question 1) |
| Shade Sweet Spots | Whether open water carries any upside, or shade is simply always better | D-06 |
| Chill Meter & Smoking | How often the YAK LOCK bonus can be earned (Gear OQ15); whether the YAK LOCKED blur may soften shade; `smoke` ignored while Boarding, Disembarking or Capsized and allowed In Bed; the Puff-Go means Player Controller's Kayak state | D-11, D-09, D-20, C-02 (answered 2026-11-22 in `chill-meter-smoking.md`: re-arm below 50, rule 11; the blur may soften shade, rule 15; `smoke` ignored while Boarding, Disembarking or Capsized and allowed On foot and In Bed, rule 2; *usable while paddling* now means the Puff-Go takes no paddle hold, rule 6, which revises the Kayak-state reading) |
| Chill Meter & Smoking, Multiplayer | Whether passing a joint passes the giver's strain tier | D-14 (answered 2026-11-22 for Chill Meter: a joint passes a strain and its chill, never a tier, rule 16; Multiplayer owns the mechanism) |
| Hunger, Munchies & Drunk | An early sleep must not be a free full reset (Day, Night & Sleep OQ3); whether drinking (and so a blackout) is possible In Bed | D-12, SB (answered 2026-11-22 in `hunger-munchies-drunk.md`: the night costs Hunger or adds Munchies and never refills, Formula 4; no drinking and so no blackout In Bed, rule 12) |
| Casting & Tangle | Ignore `fish` outside Player Controller's On foot and Kayak states | C-15, D-20 (answered 2026-11-22: `fish` is ignored in every state but Kayak, owner decision; In Bed, Boarding, Disembarking and Capsized never start a cast) |
| HUD & Catch Banner | The "Sam's in bed" line for players still up; a combined "head home" cue (clock and stringer); never celebrate a fish landed in the midnight grace as sellable. **Answered 2026-11-23** (`hud-catch-banner.md` rules 13 to 15): bed lines both ways; "Head home" when the stringer fills on the water and at "Getting late" with anything on it; a grace catch's banner is held to the wake with "Didn't keep till morning." | D-19, D-15, S2 |
| Deliveries & Drop Box; level design | The 180 s first warning covers the longest trip home on each pond, or a drop-off on the dock | D-05 |
| Fishing Log & Unc | Optional: a "top fisherman" title, so the core fantasy has a measure | 3g |
| Art bible | Windows show only sky colour; a static pond picture per window is an option | D-21 |

## Progress Tracker

| Metric | Count |
|--------|-------|
| Total systems identified | 30 |
| Design docs started | 30 |
| Design docs reviewed | 30 (all) |
| Design docs approved | 30 (Pond & Area Travel, Lost Legends, Cosmetics, Flip Phone & FishMail, Home & Dock Menus and Multiplayer approved 2026-12-20; Shop (Jane) Approved 2026-12-19 at its re-review; before that, all 23 passed their own `/design-review`; `/review-all-gdds` 2026-11-30 Run 3 set 5 to Needs Revision for its blocking items, each fixed the same day; all 5 re-approved at `/design-review` 2026-12-01, lean: Gear & Item Database, Inventory & Storage, Day, Night & Sleep, Settings & Input, Save/Load; see `design/gdd/gdd-cross-review-2026-11-30.md`) |
| MVP systems designed | 19/19 (HUD & Catch Banner: Designed 2026-11-23, lean, guided; first review 2026-11-23 NEEDS REVISION, revised the same day, In Review (CD-GDD-ALIGN skipped, lean); owner decisions: the two meters always on, cash and stringer on change; a 4 s catch banner with NEW / PB / TROPHY tags and a text quip at the MVP (voice in the Vertical Slice); one priority message line (warnings > refusals > results > hints); "Head home" at a full stringer on the water and at "Getting late"; a midnight-grace line and the grace catch's banner held to the wake; the latest missed warning shown once on getting up; weight in lb, oz under a pound; Interaction owns the prompt, this system the layout; Deliveries & Drop Box: Designed 2026-11-23, lean, guided; first review 2026-11-23 (lean) NEEDS REVISION, 1 blocking (guest-eviction wording vs Economy) and 6 recommended, all applied the same day; re-review 2026-11-23 (lean) APPROVED, 0 blockers, 1 recommended and 1 nice-to-have text fix applied the same day; log: design/gdd/reviews/deliveries-drop-box-review-log.md (CD-GDD-ALIGN skipped, lean); owner decisions: the MVP order and Quick Sell screen is a new dock stand, the player collects with one Collect all press, a player can take their own dropped catches back and cancel an order for a full refund before the overnight, one box per save, orders and payouts per player; Economy: first design review 2026-11-23 NEEDS REVISION (2 blocking, applied the same day); Approved at the second review, 2026-11-23, lean, 0 blockers, 4 recommended; log: design/gdd/reviews/economy-review-log.md; Economy: Designed 2026-11-23, lean, guided, (CD-GDD-ALIGN skipped, lean); owner decisions: a catch is priced by rarity base × weight (up to +50%) × trophy (×2), no per-species table; The Drop Box pays the full price overnight to the player who dropped the catch (D-13), Quick Sell pays 50% of the rarity base at once (also the spoiled price), so Appraise (a flat fee by rarity) reveals the weight and trophy premium; repeat Legendary sales pay ×0.6 a sale down to ×0.4 (D-11); one wallet per player in whole cents; starting prices Common $2 to Legendary $80, flower $10 / $18 / $35 / $60 a gram, concentrate ×3, pictures $250, tickets $1,000 base, +25% per area; 10 owed edits to Approved GDDs made the same day, not re-reviewed. Reel-in Needle: Designed 2026-11-23, lean, guided; first review NEEDS REVISION (3 blocking) and second review NEEDS REVISION (1 blocking), all fixed the same day; Approved at the third review, 2026-11-23, lean, 0 blockers, 6 recommended items open (a fight-length estimate that ignores the ramp, the HUD's final gauge after a deciding stop, `stop_pause_s` as whole steps, stale "provisional" and "gear modifies pulls" wording in Bite Timing, the concept and the brief, AC precision, the owed edits to Approved GDDs not re-reviewed); log: design/gdd/reviews/reel-in-needle-review-log.md (CD-GDD-ALIGN skipped, lean); owner decisions: junk plays a short easy fight (2 pulls, 0.8× speed), YAK LOCKED makes the needle 1.25× faster for a fight that starts under it (closes Chill OQ3), a trophy adds 2 pulls, no difficulty ramp between ponds at MVP (D-16 open), per-key Gear limits `needle_speed` floor −0.25 and `green_zone`/`blue_zone` cap +0.25 (answers D-04), swept stop scoring, speed-up capped at 2×, `line_forgiveness` `flat_max` +2 (closes Gear OQ13); 8 owed edits to Approved GDDs made the same day (Gear, Chill, Bite Timing, Fishing Log, Inventory, Fish Database, Day, Night & Sleep, this index), not re-reviewed. Bite Timing: Designed 2026-11-23, lean, guided; Approved at the third review, 2026-11-23, lean, 0 blockers, 5 recommended items open (who runs the cross-file `bite_shade_base` range check and its load order, four AC gaps, the refused-request transition, no wait draw for an ignored landing, Gear's negative-flat load check still owed); log: design/gdd/reviews/bite-timing-review-log.md; first review 2026-11-23 (lean) NEEDS REVISION, 2 blocking (the 0.6 s floor is touched by any mean under 1.2 s, not 0.9 s; Formula 3 claims the window is never below base while allowing any flat) and 3 recommended; owner decisions: bonus flags spent only when landed, no new bites while the clock is held at midnight (answers Day, Night & Sleep OQ12), jitter capped at half the mean, per-key Gear caps `sweet_spot_bonus` +0.5 and `bite_wait` -0.3 (Gear edit owed). Hunger, Munchies & Drunk: Designed 2026-11-22, lean, guided; first review 2026-11-22 (lean) NEEDS REVISION, 2 blocking (the midnight-versus-blackout collision had no mechanism: a `drink` is now dropped once the handover begins; the food `munchies` sign contradicted Gear's "negative lowers it": positive amounts, Gear edit owed) and 5 recommended, the blockers and 4 recommended applied the same day; Approved at the second review, 2026-11-22, lean, 0 blockers, 3 recommended items, 2 applied after approval, not re-reviewed (the overnight can take Munchies to Maxed and raises no event, like a load; a stale "mid-blackout" edge case dropped), the 3rd made the same day (the 9 owed edits to Approved GDDs: Settings & Input `eat` row, Inventory `first_food` / `top_up_home` / 2 Cheese Puffs, Gear's positive `munchies` and data rule 11, Chill, Casting, Day-Night `wake_in_bed`, Player Controller, Save/Load, Retro Rendering, plus the brief's starting kit; applied after those GDDs' approvals, not re-reviewed) (CD-GDD-ALIGN skipped, lean); log: design/gdd/reviews/hunger-munchies-drunk-review-log.md; owner decisions added at the review: the 2-each fridge top-up is stated as the MVP's ceiling on smoking time (Open Question 11), a new record's Cooler holds 2 Cheese Puffs (closes Open Question 1); owner decisions: a hit costs 0.7 Hunger or 1.0 Munchies per point of `chill_gain`, capped at 50 (answers Chill Meter OQ4); the overnight is the sketch's (Hunger -20 with a floor of 12, or Munchies +12), so sleep never refills (answers Day, Night & Sleep OQ3); every Common food in the fridge is topped up to 2 each morning, the MVP's only food source; Drunk clears each day and does nothing before the 10th-beer blackout; a new `eat` action (R / D-pad left) eats the first Cooler food, instantly, with a 0.5 s gap; food sizes 10 / 25 / 45 / 70 / 90 / 100 (closes Gear OQ6); saves `phase`, `hunger`, `munchies`, `drunk`; proposed, not asked of the owner: the blackout wakes in bed at the same time of day with no overnight steps, the overflow of a hit past 0 is discarded at the flip, no drinking In Bed; at MVP the shack has no fridge object, so no beer can be reached until the Vertical Slice; 9 owed edits to Approved GDDs listed in its Dependencies (Settings & Input `eat` row, Inventory `first_food` and `top_up_home`, Gear, Chill Meter, Casting & Tangle, Day, Night & Sleep `wake_in_bed`, Player Controller, Save/Load, Retro Rendering); 11 open questions (Open Question 1 closed); Chill Meter & Smoking: Designed 2026-11-22, lean, guided; first review 2026-11-22 (lean) NEEDS REVISION, 4 blocking (a stale concentrate clause in the hit check, a shared-hit unlock guard that no document owned, a drain rule that ignored Cutscene / Loading, no hit cadence) and 6 recommended, the blockers and 4 recommended applied the same day (new knob `hit_gap_s` 0.6 s); Approved at the second review, 2026-11-22, lean, 0 blockers, 7 recommended items open (current pond has no owner: Pond & Area Travel, shared-hit checks in rule 16, a named blackout-wake signal, Formula 3 drain range 0.40 not 0.35, the 8 owed edits to Approved GDDs, AC gaps, three unregistered knobs); log: design/gdd/reviews/chill-meter-smoking-review-log.md; owner decisions: a new `strain_next` action (Q / D-pad right) picks the Cooler strain, every item but the Puff-Go holds the paddle for a 1.2 s hit (answers C-02), the YAK LOCK bonus re-arms only after the meter falls below 50 (answers D-11 and Gear OQ15; at most 7 a day), no cough stun (closes Gear OQ5), YAK LOCKED 60 s confirmed over the sketch's 18 s; also answers D-09 (blur may soften shade), D-14 (a joint passes a strain, never a tier) and D-20; saves nothing; grams 200 mg flower / 80 mg concentrate pass Inventory's hit check; 8 owed edits to Approved GDDs listed in its Dependencies; Casting & Tangle: Designed 2026-11-22, lean; Approved at the first review, 2026-11-22, lean, 0 blockers, 11 recommended items open (rule 7 vs Formula 5 mechanism and its Formula 3 cross-reference, the Formula 3 and AC-8 ray fixture, AC-27 vs AC-28, `line_recover_s` floor, tangle bar ticks, bobber height, measurable AC-31 and AC-32, Player Fantasy and Tuning Knobs, the six owed edits, Dependencies labels and the Baitcaster source, a dock hint; log: design/gdd/reviews/casting-tangle-review-log.md); owner decisions: base cast 23 m with gear capped at +30% so the geared maximum is 29.9 m (`cast_max_m`), a tangle frees after 15 counted presses with no loss over time, casting from the kayak only; Retro Rendering, Shade Sweet Spots, Day, Night & Sleep, Player Controller and Gear & Item Database are owed small edits, listed in the GDD's Dependencies; Inventory & Storage: Designed 2026-11-22, lean; first review 2026-11-22 (lean) NEEDS REVISION, 2 blocking (AC-6 and a Formula 2 example contradicted the formula; Formula 4 room went negative for an over-cap stack) and 8 recommended, all applied the same day; second review 2026-11-22 (lean) NEEDS REVISION, 1 blocking (AC-26 worst-case save size ignored 256 dresser stacks: 15 to 17 KB, not 2 to 4 KB; owner chose a compact stack format and an 8 KB limit) and 7 recommended, all applied the same day; Approved at the third review, 2026-11-22, lean, 0 blockers, 7 recommended items open (move-home and take_food stack order, beer through take_food, remove_catch index semantics, Settings & Input and Strains dependency labels, AC-26 gear-id estimate, placeholder food names; log: design/gdd/reviews/inventory-storage-review-log.md); owner decisions: a full stringer keeps the best (spoiled first, then rarity, trophy, weight), a Cooler slot holds one kind in a capped stack (7 g flower, 2 g concentrate, 5 food, provisional until Chill Meter and Hunger), only The Drop Box keeps fish fresh (closes Day, Night & Sleep OQ4), dock menus keep time running like the phone, everything is per player; UX flag for Smoke & Tackle and Stash; Shade Sweet Spots: Designed 2026-11-22, lean; first review 2026-11-22 (lean) NEEDS REVISION, 3 blocking and 8 recommended applied; second review NEEDS REVISION, 1 blocking (noon feasibility on a sketch-sized pond; water casters made standard) applied; Approved at the third review, 2026-11-22, lean, 0 blockers, 4 recommended items open (AC-10 fixture source, thin noon margin, AC-7 time notation, effort row M vs L); owner decisions: computed from placed shade casters along Retro Rendering's sun, tested once when the line lands, open water has no upside (D-06); Strains & Unlock Chain: Designed 2026-11-22, lean; Approved at the first review, 2026-11-22, lean, 0 blockers, 6 recommended items, 4 applied after approval, not re-reviewed (the milestone event is the unlock, `strain_unlocked` only on Locked to Unlocked, the silent load back-fill in Edge Cases and AC-10, AC-4 names the Chill states), plus nits and a Tuning Knobs table; not applied by owner's choice: closing OQ1 (Ask Unc's `highest_unlocked_tier`) and OQ6 (bookkeeping already done); owner decisions: concentrate is a form of each strain, a strain from another pond is fully sober (closes Fish Database OQ4 and Gear OQ4), unlocks are derived from the log so nothing is saved, The Guy teases the next locked strain as "???" with its goal; Fishing Log & Unc: Approved at the third review, 2026-11-22, lean, 0 blockers, 6 recommended items, 5 applied after approval, not re-reviewed (the Strains contract, Ask Unc reads `highest_unlocked_tier` and milestones back-fill silently on every load (owner decisions), `title_raised` only when the shown step rises, a strain story triggers on either form); Day, Night & Sleep now lists this system (designed 2026-11-22, lean; first design review 2026-11-22 NEEDS REVISION, 3 blockers (Lost Legends open per area not at 288, milestones remembered in the save, AC-11 fixture) and 9 recommended items, all applied the same day; second design review 2026-11-22 NEEDS REVISION, 1 blocker (a repeat Lost Legend's personal best: emitted if heavier, owner decision) and 7 recommended items, the 6 inside the GDD applied the same day (title steps keep their configured index, load-time catch-up for the title and stories, `is_night` in the phone's request)); owner decisions: logged only when landed, row keeps caught/sold/best/first day, Unc's title ladder, story strain counts on arrival, Ask Unc mostly fitting tips, ??? rows show rarity; Interaction (E): Designed 2026-11-17, lean; first design review 2026-11-17 NEEDS REVISION, 6 blockers, fixed the same day; second review 2026-11-22 NEEDS REVISION, 4 blockers (the bed's verb mechanism, a stale "Get out" answer, stale Retro Rendering tint statements, AC-15 vs the MVP frame), fixed the same day; Approved at the third review, 2026-11-22, lean, 0 blockers, 9 recommended items applied after approval, not re-reviewed (Formula 3 levels in linear light, the cast's mask, the bed never dimmed, Inventory & Storage Hard at MVP, UI scale, AC-26); owner decisions: sphere cast along the view, a player's own kayak only, no prompt until a shared object's owner answers, reach 2.0 m, glyph + verb + name prompt with an object tint, the owner of each object answers usable and text; Player Controller: Designed 2026-11-17, lean; first design review 2026-11-17 NEEDS REVISION, 1 blocker (the stuck rule), fixed the same day; Approved at the second review, 2026-11-17, lean, 0 blockers, 8 recommended items open; set to Needs Revision by `/review-all-gdds` 2026-11-17 (S4, In Bed); re-approved at the third review, 2026-11-22, lean, 0 blockers, 7 recommended items applied (co-op wake point per player slot by owner decision), 5 earlier recommended items still open; owner decisions: free look in the kayak with A/D turning, strafe on foot, co-op tip and bump defined provisionally, kayak steps Sit-on-Top +0.75 m/s / +1.5 and Pedal +1.5 m/s / +3.0; counts corrected 2026-11-17 to include Day, Night & Sleep; Day, Night & Sleep: Designed 2026-11-17, lean; first design review 2026-11-17 NEEDS REVISION, 4 blockers (Formula 2 and AC-4 numbers, the grace's missing catch interface, no Paused path in the grace, the overnight cap), fixed the same day; Approved at the second review, 2026-11-17, lean, 0 blockers, 11 recommended items open (none of the first review's ten was applied); set to Needs Revision by `/review-all-gdds` 2026-11-17 (S4, SB, D-19, C-07 edits); re-approved at the third review, 2026-11-22, lean, 0 blockers, 17 recommended items, 14 applied the same day (5 as Open Questions 8–12), estimate S to L; Retro Rendering: Designed 2026-11-17, lean; first design review 2026-11-17 NEEDS REVISION, 1 blocker (CRT darkening counted in the wrong colour space), fixed the same day with all 9 recommended items; Approved at the second review, 2026-11-17, lean, 0 blockers; its 3 recommended items (dither margin on the load check, AC-12 capture times, rule 15 gap match) applied after approval, not re-reviewed; set to Needs Revision by `/review-all-gdds` 2026-11-17 (C-01, fixed with Interior zones); re-approved at the third review, 2026-11-22, lean, 0 blockers; its 4 recommended items (lights belong to one profile, hiding surface blocks Interaction's cast, AC-32 frame log, per-object tint rule 18 and AC-33 answering Interaction OQ1) applied after approval, not re-reviewed; Settings & Input: Designed 2026-11-16, lean; five design reviews, all NEEDS REVISION (the fifth, 2026-11-17, found 1 blocker, the unconfirmed display mode being saved; fixed the same day with six recommended items); Approved at the sixth review, 2026-11-17, lean, 0 blockers, 8 recommended items open (log: design/gdd/reviews/settings-input-review-log.md); Fish Database: Approved at the fourth review, 2026-11-16, lean, 0 blockers; index rows, brief wording and Tuning Knobs done after approval; later the same day, owner decisions added a missing-rarity Chill term, the YAK split knob, rule 11 and AC-45 to AC-49, not re-reviewed; Gear & Item Database: Approved at the third review, 2026-11-16, lean, 0 blockers; recommended items 1–4 and Open Question 1 settled after approval) |
| Vertical Slice systems designed | 6/6 (Flip Phone & FishMail: Designed 2026-12-18, lean, guided; two reviews NEEDS REVISION, all items applied, re-review owed; Home & Dock Menus: Designed 2026-12-18, review NEEDS REVISION, revised 2026-12-19, re-review owed in a fresh session; before them, 4/6: Audio: Designed 2026-11-24, lean, guided; first review 2026-11-25 NEEDS REVISION, 2 blocking and 9 recommended revised the same session; Approved at the second review, 2026-11-25, lean, 0 blocking, 3 recommended applied after approval, not re-reviewed (AC-25 and AC-33 name the internal SFX buses, the quip ends when the Cutscene / Loading context starts, the game-time pause follows `game_time_paused` only); log: design/gdd/reviews/audio-review-log.md (CD-GDD-ALIGN skipped, lean); owner decisions: every area has a soundtrack slot on a new Music bus, holding a placeholder track until the real one is swapped in (owed Music slider in Settings & Input, default 60), and the voiced quips are a TV fishing-show announcer; answers Scene Flow & Loading Open Question 10 (cover duck on Ambient, Music and Sound effects; the overnight's bed is Audio's) and Audio's half of Day, Night & Sleep Open Question 10; registry +2 constants (cover_duck_db, quip_delay_s); 8 owed edits made the same day, not re-reviewed; Main Menu & Intro: Designed 2026-11-24, lean, guided (CD-GDD-ALIGN skipped, lean); design reviews 2026-11-24 (five, lean): the first four each NEEDS REVISION with 1 blocking, all revised the same day (the fourth: 1 blocking, 8 recommended; the content tool bakes `words` and CI only verifies); the fifth APPROVED, 0 blocking and 5 recommended (log: design/gdd/reviews/main-menu-intro-review-log.md); owner decisions: the intro is skippable (closes Scene Flow Open Question 7) and is still cards with captions, the menu adds Help, Credits, Quit and a provisional Join a friend (brief's First minute updated), the backdrop is a small 3D diorama pinned to `night_start_hour` (the Sunset key); 7 owed edits made the same day, not re-reviewed (Scene Flow, Save/Load, Retro Rendering, Player Controller, Settings & Input, Day, Night & Sleep, this index); registry +2 formulas (intro_length, menu_pinned_hour); Scene Flow & Loading: Designed 2026-11-23, lean, guided; Approved at the sixth design review 2026-11-24, lean, 0 blocking (CD-GDD-ALIGN skipped, lean); log: design/gdd/reviews/scene-flow-loading-review-log.md; /consistency-check 2026-11-24: 7 conflicts and 5 wording gaps, the clear ones fixed with the owner's approval (Scene Flow owed edit 21, not re-reviewed), the quit around an aborted overnight still open; owner decisions: one transition contract with six Vertical Slice kinds (Start, Repack, push-off, climb-out, back to the menu, overnight) and provisional Travel kinds, the push-off, climb-out and intro skippable by holding `interact` for 0.6 s (no new action), game time stops for the whole transition (answers Day, Night & Sleep rule 2 and Chill rule 8), starting lengths push-off 4.0 s, climb-out 2.5 s, fades 0.4 s, loading screen at least 1.5 s; proposed, not asked of the owner: Start's first save is the last act of its Hold (owed edit to Save/Load rule 6), the old scene is freed only after the new one is placed, a 60 s watchdog; 8 owed edits to Approved GDDs (Settings & Input, Player Controller, Day, Night & Sleep, Save/Load, Retro Rendering, Chill Meter & Smoking, HUD & Catch Banner, this index) made the same day, not re-reviewed; 11 open questions, 1 closed by the Save/Load edit, the Godot loading mechanism NOT SOURCEABLE; Save/Load (Repack): Designed 2026-11-17, lean; first design review 2026-11-17 NEEDS REVISION, 3 blockers (wake-up save timing, shack vs pond, Settings quit path), fixed the same day with the recommended items; Approved at the second review, 2026-11-17, lean, 0 blockers, its 8 recommended items applied the same day with owner decisions; third review 2026-11-17, lean: Approved, 0 blockers, all 8 verified, 4 recommended items open; owner decisions: 3 slots, saves at wake-up and Turn & Burn (window close counts), guest records by Steam ID in the host's save) |
| Alpha systems designed | 4/4 (Pond & Area Travel, Lost Legends, Multiplayer: Approved 2026-12-20; Shop (Jane): Approved 2026-12-19) |
| Full Vision systems designed | 1/1 (Cosmetics: Approved 2026-12-20; its wardrobe take-home decided with Multiplayer Open Question 1) |

---

## Next Steps

- [x] Review and approve this systems enumeration (owner, 2026-11-16)
- [ ] Review the concept (`/design-review design/gdd/game-concept.md`) before the first system doc
- [x] Design MVP-tier systems first (use `/design-system [system-name]`) — all 19 Approved by 2026-11-23
- [x] Prove the retro look and the 3:1 shade gap in Godot (`/prototype --path engine`) before or alongside the Retro Rendering (5th) and Shade Sweet Spots (11th) docs, and before any art production — engine prototype 2026-11-30, PROCEED (`prototypes/retro-shade-concept/REPORT.md`); Steam Deck frame time (Retro Rendering AC-31) and the tint cost on the Deck not assessed yet
- [x] MVP target date set: 2027-02-14, at about 20 hours a week (owner, 2026-11-16)
- [ ] Test GodotSteam on Godot 4.7 and add it to `docs/engine-reference/godot/` before the Multiplayer doc (29th)
- [ ] Re-review the revised concept in a fresh session (`/design-review design/gdd/game-concept.md`) before the first system doc
- [x] Run `/design-review` on each completed GDD — every one of the first 23 written GDDs has an APPROVED review (the concept is tracked separately above)
- [x] Finish the seven GDDs written 2026-12-18/19: all approved by 2026-12-20 (`/design-review`, lean, fresh context each round). Open: the owed edits each GDD lists for its siblings.
- [x] Run `/gate-check technical-setup` when MVP systems are designed — 2026-11-30, CONCERNS, 0 blockers (`production/gate-checks/gate-technical-setup-2026-11-30.md`)
- [ ] Validate the highest-risk systems with `/vertical-slice` before committing to Production
