# Cross-GDD Review Report

**Date**: 2026-11-30
**Run by**: `/review-all-gdds full` (Run 3; earlier runs: 2026-11-17 Run 1 FAIL, Run 2 CONCERNS, covering 8 GDDs)
**Settings**: `workflow: standard` · `review_mode: lean` · `automation: guided` · engine Godot 4.7 (4.7.2 installed), GDScript
**GDDs Reviewed**: 23 of 23 system GDDs present
**Not read**: none
**Focus**: full (consistency, design theory, scenario walkthrough)
**Systems Covered**: Player Controller, Interaction (E), Day, Night & Sleep, Settings & Input, Retro Rendering, Shade Sweet Spots, Casting & Tangle, Bite Timing, Reel-in Needle, Chill Meter & Smoking, Hunger, Munchies & Drunk, Strains & Unlock Chain, Fishing Log & Unc, Fish Database & Spawn Tables, Gear & Item Database, Inventory & Storage, Economy, Deliveries & Drop Box, HUD & Catch Banner (the 19 MVP systems); Scene Flow & Loading, Save/Load (Repack), Main Menu & Intro, Audio (4 of 6 Vertical Slice)
**Context read**: `game-concept.md` (pillars, anti-pillars, loop, MVP), `systems-index.md`, `design/registry/entities.yaml`, `gdd-cross-review-2026-11-17.md`

**How this run was made.** The 23 GDDs total about 1.5 MB, more than one context can hold, so the work was split across seven parallel `game-designer` agents. Five ran consistency (Phase 2), each owning a cluster and checking every edge out of it: fishing loop; meters and progression; economy, time and persistence; body, input and rendering; HUD, menu and audio. One ran design theory (Phase 3) and one walked scenarios (Phase 4). Each agent read its own GDD sections by heading range; the skill's "paste the content" contract was not workable at this size. Every Blocking claim was then re-checked by the main session against both quoted sides. One agent Blocking (C5-01) was downgraded to Warning on that check. Each agent's list of edges it did not cover is in "Coverage gaps" at the end. Those gaps narrow what this report can vouch for, but every GDD was read and every phase ran.

**Fixed before this run (2026-11-30, same session, not re-reported):**
- Seven stale MVP status headers and the systems-index status, tracker and Next Steps (gate Concern 2).
- Shade Sweet Spots' Casting/`is_water` references, and its Open Question 5 closed.
- Retro Rendering: AC-12 moved to the 6–14 m wedge at the default 75° vertical FOV, the Formula 4 fog note, Open Question 6 closed and Open Question 2 partly answered.
- Settings & Input now names Inventory & Storage.
- A bookkeeping note on the Fish Database review log.

---

## Consistency Issues

### Blocking (must resolve before architecture begins)

🔴 **C1-01 Gear has no `cast_distance` per-key cap, though Casting's 29.9 m reach depends on it.**
- `gear-item-database.md:178`: "a stat key may carry its own pair in the data to override them. Five keys do: `sweet_spot_bonus` … `bite_wait` … `needle_speed`, `green_zone` and `blue_zone`".
- `casting-tangle.md:132`: `cast_distance_cap` comes from "Gear's per-key `pct_cap` for `cast_distance`".
- `casting-tangle.md:170`: "Gear's global band would let a rod double the reach (46 m); the per-key cap is what stops that."
- Casting's owed edit (`casting-tangle.md:299`) and the registry (`entities.yaml:1228`, "Owed") both still list it.
- Built as written, Gear applies its global +1.0 cap. Any `cast_distance` item over +30% then breaks Retro Rendering's fog constraint (`fog_start_m` 32 ≥ `cast_max_m` + 2) and Shade's reach check.
- → **Gear**: add `cast_distance` `pct_cap` +0.30 (band −0.5 to +0.30) to the per-key overrides ("Six keys do"), add an AC, and clear the registry's "Owed" note.

🔴 **C2-01 Inventory AC-15 says a new record's Cooler and fridge are empty; its own rule 10 and Hunger AC-21 say they are stocked.**
- `inventory-storage.md:369` (AC-15): "GIVEN New Sesh … the stringer, Cooler, dresser and fridge are empty".
- `inventory-storage.md:62` (rule 10): "The same new record's Cooler holds 2 Gas-Station Cheese Puffs, and its fridge gets Hunger's morning top-up".
- `hunger-munchies-drunk.md:509` (AC-21): "GIVEN a new record, THEN the fridge holds 2 of each Common food and the Cooler holds 2 Gas-Station Cheese Puffs".
- The two ACs cannot both pass.
- → **Inventory & Storage**: rewrite AC-15 to match rule 10.

🔴 **C3-01 Guest record removal can run inside the overnight, though Deliveries says it never does.**
- `deliveries-drop-box.md:153`: removal by `guest_record_cap` "happens when another guest first joins, never inside the overnight".
- `save-load.md:103`: eviction "runs when a guest with no record joins, before their new record is created".
- `save-load.md:164`: "If a guest joins during the overnight: … their record is created or restored at once, so it is in the wake-up save".
- So a first join during the handover evicts a record mid-sequence. The removed guest's lines vanish between overnight steps, and Economy's host-credit rule (`economy.md:271`, AC-19) is applied at an undefined step.
- → **Save/Load** or **Deliveries & Drop Box** (owner's choice):
  - either defer eviction and record creation for an overnight joiner until the handover ends, and revise "in the wake-up save";
  - or drop "never inside the overnight" and name the step boundary where eviction may land.

🔴 **C3-04 Day, Night & Sleep AC-13 needs a fish in the Cooler, which Inventory forbids.**
- `day-night-sleep.md:331` (AC-13): "GIVEN one fish in The Drop Box and one each carried, in the Cooler and on the stringer".
- `day-night-sleep.md:214`: "If a fish is in the Cooler … it spoils … Open Question 4".
- `inventory-storage.md:50` (rule 5): a Cooler slot holds "one strain in one form, or one food".
- `inventory-storage.md:66` (rule 11): "Only The Drop Box keeps a fish fresh … closes Day, Night & Sleep Open Question 4".
- AC-13's fixture cannot be built. The spoilage outcome itself agrees, so this is a one-line fix (Inventory's owed edit 2).
- → **Day, Night & Sleep**: reduce AC-13, the edge case and rule 8 step 1 to the stringer and carried fish, and close Open Question 4.

🔴 **C4-01 Settings & Input AC-2 asserts 13 actions; rule 1 now defines 15.**
- `settings-input.md:513` (AC-2): "holds exactly the 13 actions in rule 1 (`ui_up/down/left/right` counted separately)". The Summary (`:12`) says the same.
- Rule 1's table (`:28–41`) now has 15, because `eat` (Hunger) and `strain_next` (Chill) were added.
- AC-2 cannot pass alongside Hunger AC-10 (`eat`) and Chill AC-29 (`strain_next`).
- → **Settings & Input**: change 13 to 15 in the Summary and AC-2.

🔴 **C4-02 Ten references read a "minimum text size" setting that Settings & Input does not define.**
- `hud-catch-banner.md:127`: "UI scale, minimum text size, Subtitles and their size" (also `:97`, `:279`, `:369`, `:391`).
- `casting-tangle.md:366`, `bite-timing.md:389`, `reel-in-needle.md:444`, `economy.md:386` and `deliveries-drop-box.md:262`: "follows … the minimum text size (Settings & Input)".
- `settings-input.md` has zero matches for the phrase. Its rule 8 settings table (`:65–94`) has no such row.
- → **Settings & Input**: define it, either as a setting or as a fixed minimum in Formula 5.
- → **Or** the six consumers drop the reference. Owner's choice.

### Warnings (should resolve, but won't block)

**Interfaces and owed edits that are still open** (resolve before the interface and signal-contract ADRs)

⚠️ **C4-03 No input context for the dock menus** (Inventory Open Question 2).
- `inventory-storage.md:76`, `:302`: "AC-19, AC-20 and AC-21 cannot pass until it exists".
- `settings-input.md:151–158` has six contexts, none for the dock menus, and rule 20 closes only "The Phone or Settings".
- Until it exists, an MVP Tackle Box or Cooler menu sits in Gameplay with `fish`, `move` and `interact` live.
- This blocks building the MVP dock menus, though not the architecture. → **Settings & Input**: add the context row, its transitions and rule 20 step 4.

⚠️ **C5-01 Day, Night & Sleep names no signal for its two warnings, or for sleep and wake** (HUD owed edit 11).
- Rule 3 (`day-night-sleep.md:28`) publishes `time_of_day`, `phase`, `is_night`, `seconds_to_midnight` and `day_number`, and emits `phase_changed`.
- The warnings (rule 4) and the "sleep and wake cues" (`:94`) exist only in prose.
- These consume them as named events: HUD `getting_late_fired` (`hud-catch-banner.md:126`, `:173`), Audio (Hard, `audio.md:131`, `:340`), and Chill's blackout reset (`chill-meter-smoking.md:102`; C2-03).
- → **Day, Night & Sleep**: name `warning_raised(which)` and a wake event (for example `woke_in_bed(player, reason)`), then align HUD, Audio and Chill.

⚠️ **C5-02** Bite Timing's and Casting's HUD rows omit `catch_in_progress`, which the HUD reads for the midnight lines (`hud-catch-banner.md:118–119` vs `bite-timing.md:131`, `:306` and `casting-tangle.md:98`, `:276`). HUD owed edit 12.

⚠️ **C5-03** The HUD takes `catch_cancelled` "from" Reel-in Needle (`hud-catch-banner.md:120`, `:272`). The Needle only receives it from Bite Timing and emits nothing (`reel-in-needle.md:69`). → The **HUD** should close the gauge on `catch_over(line_lost)` or on the Needle going Idle.

⚠️ **C5-04 / C3-03 / S-13** Day, Night & Sleep rule 6 (`:34`) says three systems raise `catch_in_progress` and that Reel-in Needle "is not" designed. The HUD (`:87`) says two sources. Needle owed edit 7 (`reel-in-needle.md:376`) is not made.

⚠️ **C5-05** Fishing Log's HUD rows (`fishing-log-unc.md:106`, `:249`) omit the milestone events the HUD consumes: `rarity_completed`, `pond_completed`, `area_completed`, `title_raised`, `story_unlocked` and `trophy_landed` (`hud-catch-banner.md:122`, `:275`).

⚠️ **C5-06** Day, Night & Sleep sends `seconds_to_midnight` to the HUD (`:95`, `:253`), and the HUD says it does not use it (`hud-catch-banner.md:126`).

⚠️ **C5-07** Scene Flow's two failure messages have no priority on the HUD message line (`hud-catch-banner.md:294`, table `:61–66`).

⚠️ **C5-08 – C5-10** Main Menu owed edits 9–12 are still open:
- Scene Flow rule 8 still allows a skip during the menu fade (`scene-flow-loading.md:171` vs `main-menu-intro.md:55`, AC-31).
- Settings has no Launch → Cutscene / Loading row (`main-menu-intro.md:38`, AC-1).
- Save/Load UI Requirements still says "first launch shows only New Sesh" (vs `main-menu-intro.md:39`).
- The systems index gives Main Menu effort S, where its review found M.

⚠️ **C2-03** Nothing tells Chill when a blackout wake runs (`chill-meter-smoking.md:102` vs `day-night-sleep.md:42`, `:46`). Chill AC-21 and Hunger AC-16 both need it. See C5-01.

⚠️ **C2-04** Strains & Unlock Chain's Chill rows (`strains-unlock-chain.md:118`, `:242`) omit `tier_for(strain, pond)` and `unlocked(player, strain)`, which Chill calls (`chill-meter-smoking.md:151`).

⚠️ **C4-09** Settings & Input has no Hunger row for `eat` (Interactions `:181–198`, Downstream `:446–461`). Hunger claims "its Hunger row" exists (`hunger-munchies-drunk.md:355`).

⚠️ **C1-04 / C4-04** Casting's owed edits to Player Controller are not made:
- Player Controller still says `fish` is live "On foot and Kayak" (`player-controller.md:113`, `:384`); Casting is "Kayak only" (`casting-tangle.md:27`).
- The hold name `casting` is missing (`player-controller.md:58`, `:122`).

⚠️ **C1-03** Bite Timing owed edit 8 is not made. Gear never refuses a negative `hookset_window` flat (`gear-item-database.md:107`, AC-27). Bite's `max()` is the only guard.

⚠️ **C3-10** Save/Load's Upstream table (`save-load.md:177–180`) omits Scene Flow, though rules 6 and 11 rely on its `load_started`, `load_finished` and `transition_finished`. Scene Flow lists Save/Load as Hard both ways (`scene-flow-loading.md:257`, `:274`).

⚠️ **C3-08** The payout's path is described two ways:
- Economy (`:83`, `:295`) and Day, Night & Sleep (`:89`) have per-player payouts flowing between them.
- Deliveries (`:39`, `:90`) calls `price_box` itself, and Day, Night & Sleep gets "Nothing".
- → **Economy** and **Day, Night & Sleep**: route it through Deliveries.

**Rules, ranges and budgets**

⚠️ **C3-06 / C2-09 The player save record is over budget, and no GDD owns the problem.**
- Save/Load allows each record "within 20 KB" (`save-load.md:224`, AC-25).
- Inventory claims 8 KB (`inventory-storage.md:380`).
- Fishing Log gates at 10 KB, but estimates about 22 KB as text (`fishing-log-unc.md:348`).
- Hunger, Chill and the wallet come on top.
- Fishing Log's Open Question 4 and Inventory's Open Question 6 each hand the overrun to Save/Load, which does not carry it.
- → **Save/Load**: add an Open Question tied to the save-format ADR.

⚠️ **C3-07** The Drop Box world section has no size bound. It has "no capacity limit" (`deliveries-drop-box.md:32`), and payouts wait "however many nights pass" (`:147`), with per-fish lines. Save/Load assumes a 100 KB stand-in (`save-load.md:296`).

⚠️ **C5-11** Audio's `quip_delay_s` can reach 1.5 s, and the HUD's shortest catch-banner hold (`minor_banner_hold_s`) has a floor of 1.5 s (`audio.md:273` vs `hud-catch-banner.md:204`, `:210`). No load check spans the two.

⚠️ **C3-13** `cash_max` ($999,999.99) is defined only in prose (`economy.md:254`), with no variable or knob row and no range. The registry (`entities.yaml:1858`) has the value but no range.

⚠️ **C1-02, C1-10** Gear's wording is stale against its per-key bands:
- The lean list says the bite-wait floor is "half the base" (`:266`); Bite says −30% (`bite-timing.md:160`).
- The Output Range (`:180`) says "from half the base to twice the base" without "except per-key overrides".

⚠️ **C4-11** Player Controller Open Question 7 waits on Chill to say whether YAK LOCKED affects movement (`player-controller.md:546`). Chill has no such rule or owed item.

⚠️ **C1-11** Player Controller's capsize edge case (`:341`) says "Casting & Tangle and Reel-in Needle end the cast or catch". The Needle hears only Bite Timing's `catch_cancelled`, so the real path is Casting → Bite Timing → Needle.

**Stale "provisional", "not designed" and "owed" wording** (one item per GDD; each is a short edit)

⚠️ **C-STALE** About 110 status labels read "(Designed …)" or "(Designed)" for GDDs that are now Approved, across 20 GDDs. Beyond those labels, these specific lines are stale:
- **Player Controller**: `:122`, `:375`, `:384`, `:400` ("not designed"); `:408` (`cast_min` is confirmed at 5 m).
- **Interaction**: `:293` (all three "Needs updating" edits are made); `:118`, `:281`, `:294`.
- **Retro Rendering**: `:398` (the bidirectional check says Casting, Scene Flow, Shade, Chill and the HUD have no GDD); `:92`, `:377`.
- **Settings & Input**: `:465` (bidirectional paragraph, "do not exist yet").
- **Bite Timing**: `:81` (`catch_cancelled` "provisional name"); `:337` ("must list this system when written").
- **Reel-in Needle**: `:381`.
- **Economy**: `:14` and `:271` ("Provisional until Deliveries…"); `:310`; `:321`; `:339`.
- **Deliveries**: `:92`, `:172` (`return_catch` "(new, owed)"); `:191`.
- **Save/Load**: `:82`, `:84` (Inventory and Fishing Log rows "Provisional"); its header Last Updated and its 2026-11-17 bidirectional check.
- **Fish Database**: `:129`, `:326`, `:328`, `:385`, `:387`.
- **Gear**: `:138`, `:296`, `:351`.
- **Chill**: `:69`, `:148`, `:473`, `:539`, `:551` (the `strain_next` row is "owed" but exists); `:391`; `:479` (Bite Timing "Not written").
- **Hunger**: `:107`, `:359`, `:368`.
- **Inventory**: `:305`.
- **Strains**: `:111`, `:120`, `:234`, `:245`, `:256`.
- **Fishing Log**: `:258`.
- **Systems index**: `:85` (`can_fish` provisional); `:97` (Deliveries provisional).
- **Registry**: `entities.yaml:1547`, `:1558` and `:1289` ("owed" notes for edits already made).

⚠️ **C2-11** Strains Open Questions 1, 2, 5 and 7 have been answered by Fishing Log rule 11, Chill rule 16, Chill's per-tier and per-form keys, and Inventory's "Unknown item". The edge case at `strains-unlock-chain.md:200` can no longer happen under Chill rule 16.

⚠️ **C2-06** Interaction still shows "Line is out" during a smoking hold (`interaction.md:44`, `:246`). This is Chill owed edit 4 and Open Question 9.

### Info

ℹ️ Small wording issues:
- **C1-13** Reel-in's quick reference lists Day, Night & Sleep as soft (`:14`), but `:359` calls it "Not a dependency".
- **C1-14** Shade `:170` describes a case Casting cannot produce.
- **C1-15** Shade's Cross-References table lacks Casting and Bite Timing rows.
- **C1-16** Chill AC-19 (`:523`) has Bite Timing reporting a tangle.
- **C2-13** Hunger Open Question 1 is stale.
- **C2-14** Inventory `:181` and `:376` still say grams per hit are not designed.
- **C2-15** Economy `:189` cites Chill Formula 5 for the hit cadence; it is Formulas 2–3.
- **C2-16** Rarity ids are uppercase in Fishing Log `:127` and `:325`.
- **C2-17** Chill Formula 3's range says 0.35; it should be 0.40.
- **C3-15** Economy `:321` tells the index to add a circular dependency that is already there.
- **C3-17** The overnight budget (`day-night-sleep.md:279`) leaves out Hunger and Chill.
- **C4-13** Registry `:1957` cites Player Controller "Tuning Knobs".
- **C4-14** Settings' Cross-References table omits most of the GDDs it cites.
- **C5-13** `hook_missed` is written as an event (`hud-catch-banner.md:65`, `audio.md:135`); it is the `catch_over` outcome.
- **C5-14** The systems index dependency map (`:178`) gives the HUD fewer dependencies than row 26.
- **S-17** Audio's paused overlay (`audio.md:120`) does not name a gamepad disconnect.

**Verified consistent across clusters**:
- The signal chain Casting → Bite → Needle → Log, Inventory and HUD (`line_landed`, `bite_started`, `fish_hooked`, `catch_resolved`, `fish_landed`, `catch_ended`, `needle_stop` and its payload).
- `is_water` and `in_shade`.
- `cast_max_m` 29.9, and the fog constraint 32 ≥ 31.9.
- `max_shade_distance_m` 45.
- The YAK LOCK bonus spent once, on a landing only.
- Overnight order: spoil → payout → deliveries → `day_started` (Hunger, top-up) → wake-up save → wake `place`.
- The quit, Repack and back-to-menu flows (Save/Load rules 5–6, Scene Flow rules 9, 12 and 14).
- `cash_changed`, `add_cash`, `spend`, `price_box`, `return_catch`, `add_home` and `top_up_home`.
- `midnight_grace_s`, `quit_wait_cap_s`, `guest_record_cap`, `hit_hold_s` and `food_cap` against the registry.
- Gear's needle and bite per-key limits.
- Audio Formula 7 against Settings.
- `game_time_paused` handling in the HUD, Audio, Chill and Retro Rendering.
- Retro rule 18 against Interaction Formula 3.

---

## Game Design Issues

### Blocking
None. No anti-pillar is violated, and no system serves no pillar.

### Warnings

⚠️ **D-30 The pond's Legendary is a hard skill gate on the main path, and the fastest way to it makes it harder.**
- The Legendary's ungeared green window is 0.096 s (`reel-in-needle.md:181`), with blue at 0.044 s.
- Economy has the next pond's picture wait on it (`economy.md:50`).
- The YAK LOCK bonus, the best way to hook one (`fish-database-spawn-tables.md:262`), also puts the fight on a 1.25× needle (`chill-meter-smoking.md:86`), about 0.080 s.
- The concept ranks Submission first and Challenge fifth (`game-concept.md:63`). A player under about 50% green is on a random walk.
- → **Reel-in Needle** should settle Open Questions 3 (timing assist) and 6 before Alpha. The owner should decide the gate; see D-34.

⚠️ **D-31 Sleeping early is the best play, so most of the 18-minute day does nothing for progression.**
- A strain unlocked today is smoked tomorrow (`strains-unlock-chain.md:66`), and orders arrive overnight (`deliveries-drop-box.md:40`).
- Tier goals are 3, 2 and 2 species (`strains-unlock-chain.md:186`), and the target rarity is 30–56% of bites. So the log goal is met within a few bites.
- After that, the bed (any hour, `day-night-sleep.md:32`) costs only 20 Hunger.
- Shade, the midnight race and the box decision then rarely matter.
- → Accept this (Day, Night & Sleep rule 5 allows it), or give the rest of the day a pull: cash as the real limit, personal-best and trophy goals, or same-evening orders. **Owner**, with Strains, Deliveries and Economy.

⚠️ **D-32 Economy's pace table leaves junk out.**
- "Sober (Commons) | $70" with "junk left out" (`economy.md:193`, `:198`). But junk is 40% of sober casts once the Commons are logged (`fish-database-spawn-tables.md:218–223`).
- A sober day is closer to $45, so Reggie takes about 56% of a day's income, not 36%.
- The $20 first order is a coin flip, not "well inside" (`:200`).
- → **Economy**: redo Formula 4's table and the first-day text with junk included.

⚠️ **D-33 Quick Sell and Appraise rarely make sense at the MVP.**
- The concept names "Quick Sell now vs The Drop Box overnight" as a key dynamic (`game-concept.md:76`).
- At the MVP, Quick Sell is at the dock stand (`deliveries-drop-box.md:18`), steps from the box, and the box pays at least twice as much (`economy.md:284`).
- So Quick Sell is only for day 1 or a broke player, and Appraise informs no decision (`economy.md:368`).
- → Accept this for the MVP and re-check when Quick Sell moves to the phone in the Vertical Slice, or let it free stringer slots on the water.

⚠️ **D-34 The GDDs disagree on what puts the next pond's picture on sale.**
- `economy.md:50`: "the pond's Legendary caught".
- `fishing-log-unc.md:18`: "puts the next pond's picture on sale at nine".
- `game-concept.md:128`: "With all nine of the pond's fish logged".
- Pond & Area Travel, the owner, is not written yet. Economy's "all 36 of an area's species" also counts species, where the log counts entries.
- → **Economy**: align with the concept's nine log entries, unless the owner chooses otherwise.

⚠️ **D-35 The attention budget on the water is 5–6 active systems** (D-15, partly answered).
- Shade position.
- Cast, bite and needle.
- Smoking, YAK LOCK and the bonus re-arm.
- Eating.
- Heading home.
- `strain_next`, when two or more kinds are in the Cooler.
- Eating is instant and night removes shade, but the MVP stringer (Rope, 5 slots, `gear-item-database.md:115`) forces "head home" about every 5 catches.
- → **Owner**: accept this, or raise the starter stringer at the MVP.

⚠️ **D-05 (carried)** The 180 s first warning has no trip-length term (`day-night-sleep.md:30`, Open Question 9; Scene Flow Open Question 6). Deliveries assumes a player can always get home in time (`:20`). This waits on Pond & Area Travel.

⚠️ **D-01 (carried)** "Turn & Burn then Repack" is still a free trip home (`save-load.md:40`), which undercuts the midnight race.

⚠️ **D-17 (carried, now an MVP surplus too)** There is no late-game money sink (`economy.md:442`, Open Question 1). Top Shelf earns about $440 a day against about $87 to restock, and at the MVP the only sinks are weed and Appraise. → Accept for the MVP; add Cosmetics or another sink by Alpha.

### Info
- ℹ️ **D-36** YAK LOCK is the best Legendary hunt: 50% against about 15%, at most 7 a day. This is intended, but see D-30.
- ℹ️ **D-16 (carried, extended)** There is no difficulty rise between ponds. Gear and food prices are flat across areas, so gear gets relatively cheaper as the player travels.
- ℹ️ **D-02 and D-03 (carried)** The beaten smoking items and The Unc Stick's price are deferred to Alpha (Jane).
- ℹ️ **D-21 (carried)** Window views are not re-checked.
- ℹ️ **D-37 Pillar alignment holds, and the fantasy is coherent.**
  - One dominant loop runs log → strain → rarity → pond → area. Cash is secondary, gear supports it, and the title is cosmetic.
  - P1: unlocks come from the log, and a shared joint never passes a tier.
  - P2: spoiled fish still sell at the quick price.
  - P5: each player's log and unlocks are their own.
  - "NOT a simulation" holds: the needle replaces line tension.
- Closed since 2026-11-17 and verified: D-04, D-06, D-09, D-11, D-12, D-13, D-14, D-19, D-20 and item 3g.

---

## Cross-System Scenario Issues

**Scenarios walked**: 4 in full and 1 partly.
1. One full solo MVP catch, from cast to stringer and banner. The drop-off and payout were read only at the midnight edge.
2. A Legendary fight at midnight, through the overnight and the wake.
3. Smoking while the line is Waiting, Biting or Tangled, with Munchies and YAK LOCKED.
4. Co-op join, leave and host quit (partial).
5. Settings opened during the hook-set window or the grace, and a gamepad disconnect during a Toggle cast.

### Blockers
None. (Scenario 4's guest eviction during the overnight is a consistency Blocker, listed as C3-01.)

### Warnings
⚠️ **S-10 Midnight Legendary — Day, Night & Sleep, Casting, Player Controller, Bite Timing: the docs disagree on when the drift-off ends the line.**
- Three places say the drift-off ends it:
  - `casting-tangle.md:234`: "the drift-off happens at once, the line is cancelled with `line_lost`".
  - `bite-timing.md:250`.
  - `day-night-sleep.md:164`.
- Three say only the wake's `place` does:
  - Casting rule 12 (`casting-tangle.md:47`): "the midnight drift-off or blackout `place`".
  - `player-controller.md:125`: "the drift-off only cancels input".
  - `day-night-sleep.md:46`: `place` is "the last act of the handover's Hold".
- Read literally, a line and its `catch_in_progress` survive overnight steps 1–4 and the wake-up save. Bite's midnight freeze (`bite-timing.md:86`) stops holding once step 4 sets the clock to 6.0. If co-op time runs during the Hold (Day, Night & Sleep Open Question 8), a frozen wait could reach FISH ON on a black screen.
- This is the most important scenario finding.
- → **Day, Night & Sleep** rule 8: cancel lines when the handover begins. **Casting** rule 12 and **Player Controller** `:125` should then cite that trigger.

⚠️ **S-11 Settings at a critical moment — Settings & Input, Day, Night & Sleep, Bite Timing: "opening Settings never costs the fish" is not quite true.**
- Settings is reached only through the Phone (`settings-input.md:134`), and the Phone runs game time (`:155`).
- With a 1.5 s hook-set window or a few seconds of grace left, the detour can cost the fish (`bite-timing.md:239`).
- The claims are at `day-night-sleep.md:205` and `reel-in-needle.md:42`.
- → Qualify the claim, or add a direct solo pause from Gameplay. **Owner**.

⚠️ **S-12 Co-op catch during the grace — HUD, Deliveries.**
- A fish landed in the grace gets the live banner "Didn't keep till morning." (`hud-catch-banner.md:92`).
- But a fish dropped in the box during the grace stays fresh (`deliveries-drop-box.md:126`), so the quip predicts spoilage that may not happen.
- → **HUD** rule 15: use the spoilage quip only for a banner held over the night.

⚠️ **S-14 Legendary fight at midnight — Reel-in Needle, Day, Night & Sleep.**
- The Legendary fight runs about 19 s or more at a 70% hit rate (`reel-in-needle.md:305`). Under YAK LOCKED's 1.25× needle it runs longer, against a 20 s grace (`day-night-sleep.md:161`).
- → Keep this as Reel-in Needle Open Question 5, and time YAK LOCKED Legendaries in the playtest.

⚠️ **S-15 Co-op time during Cutscene / Loading — Hunger, Chill, Day, Night & Sleep.**
- Hunger rule 3 (`:38`) says Cutscene / Loading stops time, with no co-op caveat.
- Chill (`:79`) and Day, Night & Sleep (`:26`) defer co-op to Open Question 8.
- → **Hunger**: defer the same way.

⚠️ **S-16 A guest's first join during the overnight — Hunger, Save/Load, Multiplayer.**
- It is undefined whether the new record is created before or after step 4's `day_started`, so whether the guest takes that night's Hunger charge is unknown (`hunger-munchies-drunk.md:72`, `day-night-sleep.md:36`).
- → Multiplayer, when designed, should fix this. Hunger should note it. Related to C3-01.

### Info
- ℹ️ **S-18 to S-20** These were walked end to end and found consistent:
  - the catch chain's data flow;
  - smoking during a wait, Tangled or Biting (a separate `smoking` hold; Munchies never removes a line; `eat` is instant);
  - a gamepad disconnect during a Toggle cast in solo.

---

## GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| gear-item-database.md | C1-01: no `cast_distance` per-key cap | Consistency | Blocking |
| inventory-storage.md | C2-01: AC-15 vs rule 10 and Hunger AC-21 | Consistency | Blocking |
| save-load.md *or* deliveries-drop-box.md | C3-01: guest eviction inside the overnight (owner picks which side changes) | Consistency | Blocking |
| day-night-sleep.md | C3-04: AC-13 fish in the Cooler; also S-10 (when the drift-off ends a line) and C5-01 (no warning or wake signal) | Consistency / Scenario | Blocking |
| settings-input.md | C4-01: action count 13 vs 15; C4-02: no minimum text size (or the six consumers drop it); also C4-03 dock-menu context | Consistency | Blocking |
| hud-catch-banner.md | C5-03, C5-07, S-12 | Consistency / Scenario | Warning |
| economy.md | D-32 pace table, D-34 picture gate, C3-08 payout route, C3-13 `cash_max` | Design / Consistency | Warning |
| player-controller.md | C1-04 owed Casting edits, C1-11, C4-11 | Consistency | Warning |
| reel-in-needle.md | D-30 (Open Questions 3 and 6) | Design | Warning |

The rest of the Warning list is stale wording, spread across almost every GDD (C-STALE).

**Systems index updated (owner approved, 2026-11-30):** Day, Night & Sleep, Settings & Input, Gear & Item Database, Inventory & Storage, Deliveries & Drop Box and Save/Load are set to Needs Revision. Both Deliveries and Save/Load are marked because C3-01 changes one of them; the other goes back to Approved once the owner picks.

---

## Verdict: FAIL

Six blocking consistency issues: C1-01, C2-01, C3-01, C3-04, C4-01 and C4-02. Each is a contradiction or an AC that cannot pass, and five of the six are a one-line or one-row fix. C3-01 needs an owner decision on which side changes. No design-theory or scenario blocker was found. The design holds together: one dominant loop, the pillars served, no anti-pillar violated. The weight of the Warnings is in interface naming (signals for the warnings, wake, dock-menu context, payout routing), save-size budgets, and stale "not designed / owed / provisional" text left behind as 15 GDDs were approved in eight days.

### If FAIL — required actions before re-running
1. **Gear**: add `cast_distance` `pct_cap` +0.30 to the per-key overrides, add an AC, and update the registry note (C1-01).
2. **Inventory & Storage**: make AC-15 match rule 10 (C2-01).
3. **Save/Load or Deliveries & Drop Box**: settle whether guest eviction may run inside the overnight (owner decision), and align both (C3-01).
4. **Day, Night & Sleep**: limit AC-13, the edge case and rule 8 step 1 to the stringer and carried fish, and close Open Question 4 (C3-04).
5. **Settings & Input**: 15 actions in the Summary and AC-2 (C4-01). Define a minimum text size, or remove it from the HUD, Casting, Bite Timing, Reel-in Needle, Economy and Deliveries (C4-02).
6. Then re-run with `/review-all-gdds since-last-review`. Before the interface and signal-contract ADRs, also clear C4-03, C5-01, S-10, C3-06 and C3-08.

---

## Coverage gaps (what this run could not vouch for)

The agents named these edges as not covered. The Not read line is still "none": every GDD was read, but these cross-edges were not walked line by line.

- **Fishing loop**:
  - the HUD and Audio back-rows (only a signal count was taken);
  - Settings Formula 6 and AC-45/50;
  - Hunger rule 7's `can_fish` text;
  - Fishing Log and Inventory rule 3;
  - Strains `tier_for`;
  - Economy's pricing inputs;
  - Fish Database AC-1 to AC-49 beyond searches.
- **Meters and progression**:
  - Deliveries signatures (`add_home`, `add_gear`, `item_received`);
  - Retro and Fish Database owed edits from Chill;
  - the HUD and Audio beyond the HUD's Chill row;
  - systems-index rows 11–13, 16 and 19;
  - registry defaults (2d not run for this cluster);
  - the Economy damper against Chill Open Question 5.
- **Economy, time and persistence**:
  - Scene Flow's ACs, Open Questions, Cross-References and Tuning Knobs;
  - Deliveries' Cross-References and ACs;
  - Day, Night & Sleep against Chill rule 13;
  - Interaction's dock-stand entry;
  - Fishing Log's `item_received`;
  - Main Menu's edges from Save/Load and Scene Flow;
  - systems-index rows 3, 5 and 24;
  - the AC-pair sweep beyond the overnight, quit and payout ACs.
- **Body, input and rendering**:
  - whether Bite Timing, Reel-in Needle, Scene Flow, Main Menu, Audio, Save/Load and Deliveries list these four GDDs back;
  - Day, Night & Sleep rules 4–9 against Retro Formula 3's warning hour;
  - whether the HUD lists Retro Rendering back;
  - the guest join point.
- **HUD, menu and audio**:
  - Save/Load rules 2–15 and Scene Flow rules 3–15 against Main Menu;
  - Settings' context table and rules 17–20;
  - Player Controller's `place`;
  - Retro rule 14 and Formula 3;
  - Day, Night & Sleep Open Question 12's second half;
  - Scene Flow rule 14's message text;
  - Audio's edges to Player Controller, Interaction, Hunger, Economy and Deliveries.
- **Design theory**: the fantasy and Overview reads of Player Controller, Interaction, Settings, Retro Rendering, Casting, the HUD, Scene Flow, Save/Load, Main Menu and Audio (3f for these relies on the 2026-11-17 baseline); the art bible (D-21).
- **Scenarios**: scenario 4 (co-op) only partly; scenario 1's drop-off and payout past the midnight edge; Scene Flow's overnight Hold internals; unlock timing inside the grace.

## Concept-level notes (not edited here; `game-concept.md` belongs to another session)
- `game-concept.md:128` ("all nine of the pond's fish logged") is the picture gate Economy contradicts (D-34). The concept is probably right; Economy changes.
- `game-concept.md:76` names "Quick Sell now vs The Drop Box overnight" as a key dynamic, but the MVP barely exercises it (D-33).
- `game-concept.md:63` ranks Submission first and Challenge fifth, while the Legendary needle is a hard skill gate on the main path (D-30).

---

## Resolution addendum — 2026-11-30 (same session, owner approved)

All six blockers were fixed. Each was then re-verified by searching both sides of the original contradiction. This is a targeted re-check of the six, not a full re-run: `review-scope.sh` lists 15 GDDs changed since this report, all uncommitted.

| ID | Fix | Verified |
|---|---|---|
| C1-01 | Gear Formula 1: "Six keys do", `cast_distance` `pct_cap` +0.30; stat-table row; **AC-37** (Baitcaster + a +20% lure resolves to 29.9 m, never 33.35 m); registry `cast_distance_pct_cap` note no longer "Owed" | Casting Formula 2's `cast_distance_cap` now has its Gear source |
| C2-01 | Inventory AC-15: the Cooler holds 2 Cheese Puffs, the fridge holds Hunger's top-up | Matches Inventory rule 10 and Hunger AC-21; the old "empty" text is gone |
| C3-01 | **Owner decision: Save/Load defers.** Rule 18, Formula 1's note and the Edge Case: an overnight joiner's record and any `guest_record_cap` removal wait until the handover ends, after the wake-up save and before the fade up; **AC-34** added | Deliveries' "never inside the overnight" is now true. This also settles S-16: a new guest's record takes no overnight Hunger charge |
| C3-04 | Day, Night & Sleep AC-13 uses two fish on the stringer; the edge case is stringer only; Open Question 4 closed by Inventory rule 11 | No Cooler-fish text is left |
| C4-01 | Settings & Input: 15 actions in the Summary and AC-2 | Rule 1 lists `move`, `look`, `fish`, `interact`, `smoke`, `eat`, `strain_next`, `phone`, `menu`, 4 × `ui_*`, `ui_accept`, `ui_cancel` = 15 |
| C4-02 | **Owner decision: drop the reference.** HUD (5 places), Casting, Bite Timing, Reel-in Needle, Economy and Deliveries now follow the UI scale (Settings Formula 5); type sizes stay with the UX spec and the art bible | The phrase now appears only in status-line notes recording the drop |

Also: the registry notes from C1-09 and C4-13 were cleared (`sweet_spot_bonus` cap, `bite_wait` floor, `hit_hold_s`). `/consistency-check` 2026-11-30: **PASS**, 0 conflicts. `registry.sh validate`: clean.

**Systems index:**
- Day, Night & Sleep, Settings & Input, Gear & Item Database, Inventory & Storage and Save/Load stay **Needs Revision** until each passes `/design-review`. Each GDD's Status line says so.
- Deliveries & Drop Box went back to Approved, because C3-01 was resolved on the Save/Load side.

**Blocking status after the fixes:** no blocking item from this report is left open in the text. The Warnings are untouched. Before the interface and signal-contract ADRs, clear these first: C4-03, C5-01, S-10, C3-06, C3-08.
