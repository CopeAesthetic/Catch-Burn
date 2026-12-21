# Full-game build plan (autonomous run)

Started 2026-12-20 on the owner's instruction: "use all GDDs to create the full game. Work until
you run out of usage and then once usage resets auto continue until all aspects are built."

Rules for this run (read by every auto-continue turn):

- Work the first unchecked item, top to bottom. Tick it (`[x]`) only when it runs in the game and
  the gdUnit4 suite passes. Note any departure from the GDD on the item's line.
- Godot 4.7.2, GDScript, code in `src/<system>/`, data in `data/`, tests in `tests/unit|integration/`.
  Composition root is `src/main/main.gd` (ADR-0002): new modules are built there, never as autoloads.
- After adding `class_name` scripts: `Godot --headless --path . --import` once.
- Tests: `commands.test` in `project.yaml`. Baseline 2026-12-20: 106 cases, 0 failures.
- **No commits** (CLAUDE.md: no commits without user instruction). No questions to the owner
  mid-run: take the GDD's stated default, and log the question under Owner Questions below.
- Read GDDs by section (Grep `^#`, then Read with offset/limit); whole reads of docs > 40 KB are refused.
- Placeholder art/audio is fine (greybox meshes, synthesized sounds); content data must be complete.

## Phase A — Vertical Slice completeness

- [x] A1 Save/Load to disk: slots, atomic write, autosave on sleep (save-load.md, ADR-0012) — `src/save_load/save_load.gd`. Departures: slot summaries read on the main thread (writes are threaded); guest-record cap/eviction waits for B6
- [x] A2 Main Menu & Intro (main-menu-intro.md) — `src/main_menu_intro/`. Departures: diorama is the live home area at the pinned hour (not a separate scene); Start/Repack fade with the menu's own cover, not Scene Flow kinds; Turn & Burn rebuilds the main scene; Settings is a title item as well as the icon
- [x] A3 Settings screen (settings-input.md) — `src/settings_input/settings_screen.gd`, `user://settings.json`. Departures: keyboard rebinding only (gamepad rebinding later); swap sticks / vibration stored but not yet read
- [x] A4 Audio (audio.md, ADR-0014) — `src/audio/`, `data/audio/cues.json` (45 cues, beds, spots, 8 area music slots + intro), all synthesized by `AudioSynth` on a worker thread. Departures: announcer is a synthesized "broadcast" blip (no voice recordings); no 3D positional sounds yet; shack interior uses the outdoor bed
- [x] A5 Home & Dock Menus (home-dock-menus.md) — `src/home_dock_menus/` (screens + `PackPlan`, Formula 1). Tackle Box on the dock, dresser and Map in the shack. Capture `tests/integration/home_menus/home_menus_capture.gd` (31 checks; screenshots production/qa/evidence/home-menus-2026-12-20/). Departures: MenuScreen, not ADR-0011 ScreenBase/Theme; Stash moves are one list (Home → / Cooler ←) instead of two panes; Step/All on Enter/Right; no per-food bar preview widget (text preview instead); Give waits for B6; the Map is look-only until B3 registers a provider
- [x] A6 Flip Phone & FishMail (flip-phone-fishmail.md) — `src/flip_phone/flip_phone.gd`: Tab opens Home; Speed Dial (The Guy order/cancel, Jimmy Quick Sell selection + Appraise, Unc log + Ask Unc; Joe/Jane/Jordan voicemail until `register_contact_page`); Texts (inbox cap, peeks, junk nudge, unlock/milestone/wake texts); Menu (Turn & Burn, Settings, Weather Report); FishMail at the shack Computer; dock payphone removed. Economy Formula 3 (Appraise). Capture `tests/integration/flip_phone/flip_phone_capture.gd` (24 checks). Departures: Esc still opens the pause menu (not the phone's Menu page); no Waiting/request_id state (solo commands are synchronous; outcomes show through message_posted); flower only (no concentrate form); keypad drawn as a list; no flip animation; stories/titles not emitted yet by the log (C2)
- [x] A7 Hunger: Drunk and beer (hunger-munchies-drunk.md) — `drink`, Formula 5, blackout (loses stringer + Cooler only, wake in bed via DayNightSleep.wake_in_bed, no new day), drunk saved and reset overnight, HUD pips, Chill resets on blackout. Departure: beer only reaches the fridge through the shop (B1); the capture adds it directly

## Phase B — Alpha

- [x] B1 Shop (Jane) (shop-jane.md) — `src/shop_jane/shop_jane.gd`, Jane's page on the phone (three tabs, amount stepper), stock by logged rarity + Unc Stick/regional rules, one-of-each, ladder swap, max_line_qty, cancel, next-overnight delivery and Collect all (Deliveries `add_item_line`). Unc Stick price_override 250,000. Capture `tests/integration/shop_jane/shop_jane_capture.gd` (25 checks). Departures: no `stock_opened` EventHub signal (ADR-0003 edit owed); Jane texts directly; area ownership is North East only until B3 calls `set_area_owned`
- [x] B2 Gear (gear-item-database.md) — catalogue, per-key caps, lure bias, ladders, Tackle Box (A5); the concentrate form (kind id "<strain>@c": StrainCatalogue.kind_id/strain_of, Inventory conc_cap_mg 2,000, Economy conc_mult ×3, Chill grams_base_mg_concentrate 80 and usable kinds by form, The Guy's Form toggle); chill_drain resolved (Blunt Wrap/Full Leaf); the paddle hold and the Puff-Go (Player Controller register_paddle_hold). Unit tests tests/unit/strains/strain_form_test.gd (4); capture tests/integration/gear_flags/gear_flags_capture.gd (16 checks: AC-29/30/31). Departures: tip_resistance waits for co-op tipping (B6); Heady Bong glow is not drawn yet (C1); retired-item handling (AC-32) not built
- [x] B3 Pond & Area Travel (pond-area-travel.md) — `src/pond_area_travel/pond_area_travel.gd` (owned ponds/areas, current area/pond, world save section "travel", Formulas 1-2, buy picture/ticket, Go, Head home, Fly, the overnight on a pond level, Repack to the saved area), `src/areas/pond_level/pond_level.gd` (home and put-in levels built from data/content/travel.json; Lil' Puffin' Pond is now a PondLevel), SceneFlow.swap_level, FishingLog.has_reached + area_completed, EventHub pond_changed/pond_bought/area_bought, the Map provider and Joe's page. Data: tools/content/build_travel.py. Tests: tests/unit/travel (6), tests/unit/fishing_log (3); capture tests/integration/travel/travel_capture.gd (23 checks). Departures: no Held trip state (a trip with a line out is refused, "Reel in first"); no pond pictures yet (text Map); flight cutscene is the plain cover; no on-demand per-area music synth (pond_changed re-picks the slot); co-op party travel waits for B6; ADR-0003 table edit owed for the three new signals; ADR-0007 amendment owed (level swap)
- [x] B4 Content (fish-database-spawn-tables.md, strains-unlock-chain.md) — fish/strains/gear.json from tools/content/build_content.py; all 32 pond levels generated by PondLevel from travel.json (8 regional palettes and tree styles)
- [x] B5 Lost Legends (lost-legends.md) — `src/lost_legends/lost_legends.gd`: Formula 1 key pond (wraps), Formula 2 raise on a key hit at the pond once the area is logged, due() read by Bite Timing (Legend bite ahead of the YAK bonus), spent on landing, lapses (strain_changed, sobered, pond_changed, reset), debug_lost_legend_due (debug builds only), legend_route for Ask Unc, riddles on Unc's area text (data/content/legend_riddles.json from tools/content/build_riddles.py; a missing riddle refuses the load). Straight Fire unlocks from the Legend's entry_logged (Strains rule 7; can_buy to tier 4). HUD banner reads LOST LEGEND. EventHub lost_legend_raised/lapsed. Tests: tests/unit/travel/lost_legends_route_test.gd (4); capture tests/integration/lost_legends/lost_legends_capture.gd (16 checks). Departures: no strain_in_effect_changed from Chill (own hits only; shared hits arrive with B6); riddle lines are generated placeholders for the writer
- [ ] B6 Multiplayer co-op (multiplayer.md, ADR-0015)

## Phase C — Full Vision

- [ ] C1 Cosmetics (cosmetics.md)
- [ ] C2 Acceptance-criteria sweep, GDD by GDD; fix gaps
- [ ] C3 Full play-through capture with screenshots in production/qa/evidence/

## Owner Questions (logged, defaults taken)

(none yet)

## Run log

- 2026-12-20: plan written; baseline 106/106 tests pass.
- 2026-12-20: A1-A3 built. 125/125 tests. New capture `tests/integration/vslice/vslice_capture.gd` (16 checks, screenshots in production/qa/evidence/vslice-2026-12-20/); prealpha capture now boots with `skip_menu` and passes 13/13. Tests use SaveLoad.default_root so real saves are never touched.
- 2026-12-20: content generator + full gear catalogue (45 items, 17 foods, beer); GearDB per-key limits, mask rule, lure bias in Fish DB Formula 2; Inventory owned list, equip/unequip, ladders = best owned, beer, home<->Cooler moves; Economy Formulas 5-6. 146 unit tests pass; prealpha 0 failures.
- 2026-12-20: A5 + A7 built. Scene Flow now restores Dock Menu / Phone contexts as Gameplay after a transition (a forced exit). Home pond fish got species tags. 161 unit tests; prealpha, vslice and home-menus captures all 0 failures.
- 2026-12-20: A6 built. 167 unit tests; prealpha, vslice, home-menus and flip-phone captures all 0 failures.
- 2026-12-20: B1 built. Economy.format_cents now "$1,234.56" (Economy UI table; the old test pinned "$1200.00" and was corrected). 167 unit tests; all five captures 0 failures.
- 2026-12-20: B2 built. 171 unit tests; six captures 0 failures.
- 2026-12-20: B3 + B4 built. 180 unit tests; seven captures 0 failures. Pond-complete message no longer says "coming in the Alpha".
- 2026-12-20: B5 built. 184 unit tests; eight captures 0 failures. Next: B6 Multiplayer co-op.
