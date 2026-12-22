# Design element audit, 2026-12-21

Owner request: "check and see if all design elements are created, tested and approved; if any come
back not created or tested or approved, do what is needed to create, test and approve them."

**Approved** has two meanings here, and only one of them is in my hands. Every GDD and ADR was
already approved by the owner. A story is approved through `/story-done` with the owner's
sign-off, and visual work needs a lead sign-off. This audit prepares the evidence and does not
sign anything off.

## Before this pass

- Four open PRs (#4 to #7) were merged into `setup/studio-template` first (owner's choice). Their overlapping sweep-report entries and evidence screenshots were combined.
- **GDDs:** all 30 systems were created and **Approved** (design/gdd/systems-index.md).
- **ADRs:** ADR-0001 to ADR-0015 were all **Accepted**.
- **Code:** all 30 systems were built (production/build-plan-full-game.md, every item ticked).
- **Epics:** 25 epics existed. **7 built systems had none:** Pond & Area Travel, Lost Legends, Shop (Jane), Flip Phone & FishMail, Home & Dock Menus, Multiplayer and Cosmetics.
- **Stories:** 351 stories existed, and **not one was Done** (341 Ready, 10 Blocked), even though the code they describe is built.
- **Unit tests:** 327, all passing. **Three systems had no unit suite:** Retro Rendering, Deliveries & Drop Box and Shop (Jane).

## What this pass did

**Created**
- Retroactive epics for the seven systems without one (production/epics/*/EPIC.md, 44 stories). Each story names the slice that was built and its evidence. It stays "Built, awaiting /story-done" until it has been checked against the GDD and signed off. The epics index was updated.
- GodotSteam 4.24 was installed, and the reference doc ADR-0015 asked for was written (docs/engine-reference/godotsteam/VERSION.md).
- `SteamPlatform` and `NetTransport` (ADR-0015 point 2) were built, and Main and NetSession were wired to them.
- `tools/ci/run_captures.sh` runs every capture in one command.

**Tested (bugs found and fixed; each regression test was seen failing on the old code first)**
- **Retro Rendering Formula 1:** at 3440×1440 (21:9) the grid had 644 columns instead of 646 (thin side bars on ultrawides). Rounding was wrong (1926×1080 gave 480, not 482). Windows narrower than 4:3 were stretched to non-square pixels instead of getting bars. Tests: `retro_grid_test.gd` (5); this was Retro Rendering's first unit suite.
- **Inventory Formula 4:** moving a strain home took only the first Cooler stack, so "All" over 7 + 7 + 3 g moved 7 g and stranded 10 g. Tests: `inventory_move_test.gd` (4).
- **Deliveries & Drop Box**, four GDD gaps:
  - a repeat order made a second line (AC-12);
  - payout lines carried no day (AC-5, AC-11);
  - the box prompt never read "Collect" (AC-9);
  - Collect used the reason `drop_box` instead of `payout` (AC-10).

  Tests: `tests/integration/deliveries/deliveries_capture.gd` boots the real game and checks 13 ACs plus AC-21's money ledger. It was seen with 12 failures on the old code.
- **Hunger** Formulas 2 and 4 are now pure functions, tested against the GDD's worked examples (6 tests).
- **Steam:** 8 unit tests with a fake singleton (no Steam client needed).

**Spike (ADR-0015), checked on Godot 4.7.2 macOS**
- Item 1: the extension loads.
- Item 2, half: init fails in 1 ms without the client, with no hang.
- Item 3, class half: `SteamMultiplayerPeer` exists with lobby host and join methods.
- Item 6: 4.24 has no Deck query, so detection uses the `SteamDeck` environment variable.

## After this pass

| System | GDD | Built | Unit tests | Captures | Epic |
|---|---|---|---|---|---|
| Player Controller | Approved | yes | 13 | prealpha, edge_walker, travel | yes |
| Interaction (E) | Approved | yes | 9 | prealpha, home_menus | yes |
| Day, Night & Sleep | Approved | yes | 4 | prealpha, home_menus, fullgame | yes |
| Settings & Input | Approved | yes | 7 | vslice | yes |
| Scene Flow & Loading | Approved | yes | 4 | prealpha, travel | yes |
| Retro Rendering | Approved | yes | 5 (new) | all (visual) | yes |
| Shade Sweet Spots | Approved | yes | 10 | prealpha | yes |
| Casting & Tangle | Approved | yes | 7 | prealpha, fullgame | yes |
| Bite Timing | Approved | yes | 6 | prealpha, fullgame | yes |
| Reel-in Needle | Approved | yes | 10 | prealpha, fullgame | yes |
| Chill Meter & Smoking | Approved | yes | 5 | prealpha, fullgame | yes |
| Hunger, Munchies & Drunk | Approved | yes | 14 (6 new) | home_menus | yes |
| Strains & Unlock Chain | Approved | yes | 12 | flip_phone, lost_legends | yes |
| Pond & Area Travel | Approved | yes | 10 | travel, fullgame | yes (new, retroactive) |
| Lost Legends | Approved | yes | 10 | lost_legends | yes (new, retroactive) |
| Fishing Log & Unc | Approved | yes | 20 | prealpha, flip_phone | yes |
| Fish Database & Spawn Tables | Approved | yes | 9 | prealpha | yes |
| Gear & Item Database | Approved | yes | 11 | gear_flags | yes |
| Inventory & Storage | Approved | yes | 8 (4 new) | home_menus | yes |
| Economy | Approved | yes | 14 | flip_phone, fullgame | yes |
| Shop (Jane) | Approved | yes | **0** | shop_jane | yes (new, retroactive) |
| Deliveries & Drop Box | Approved | yes | 0 (logic in the new deliveries capture) | deliveries (new), home_menus | yes |
| Cosmetics | Approved | yes | 21 | cosmetics | yes (new, retroactive) |
| Save/Load (Repack) | Approved | yes | 7 | vslice, fullgame | yes |
| Flip Phone & FishMail | Approved | yes | 6 | flip_phone | yes (new, retroactive) |
| HUD & Catch Banner | Approved | yes | 7 | prealpha, cosmetics | yes |
| Main Menu & Intro | Approved | yes | 6 | vslice, fullgame | yes |
| Home & Dock Menus | Approved | yes | 9 | home_menus | yes (new, retroactive) |
| Audio | Approved | yes | 9 | (no audio check) | yes |
| Multiplayer | Approved | yes | 18 (8 new) | coop | yes (new, retroactive) |

Totals: **350 unit tests** with 0 failures, and **13 captures** (the twelve existing plus the new Deliveries one). See the final capture run below.

## Still not done (needs the owner, or is the next task)

1. **Story sign-off.** No story is Done. Closing a story is `/story-done` with your approval, and visual stories need a lead sign-off. With 395 stories, the practical route is one epic at a time.
2. **Steam spike items that need you:**
   - a signed-in Steam client on this Mac (item 2);
   - two Steam accounts for lobbies, auth and relay timing (items 3 RPCs, 4, 5, 7);
   - a Windows machine and a signed macOS export (item 1);
   - Steam's overlay quit (item 8).

   Until the spike passes, co-op still connects over ENet in debug builds, and release builds read "No signal.".
3. **The co-op bed count** (Day/Night Formula 4): in co-op, one player sleeping starts the night for everyone. This is the next co-op story.
4. **Shop (Jane)** still has no unit suite; its logic runs only through its capture.
5. **Other open ACs** are listed per GDD in production/qa/ac-sweep-2026-12-21.md: HUD layout and visual checks, Casting's Toggle and Hold modes, Strains' debug unlock, Shade's AC-10 scene check, Fishing Log AC-24, performance ACs on min-spec hardware, and placeholder writing for the writer.
6. **Owed ADR edits** (already logged): ADR-0003's table (the travel signals, `stock_opened`); ADR-0007 (level swap); and ADR-0015 point 3's departure (each machine simulates its own player), which is your decision.
7. **Steam follow-ups:**
   - the save profile folder and the wardrobe should follow the Steam ID (ADR-0012 point 3, Cosmetics departure), with the one-time `offline` import;
   - a store app id to replace 480.

## Final run (2026-12-21, branch chore/design-audit, uncommitted)

- Unit suite (`commands.test`): **350 test cases, 0 errors, 0 failures, 0 orphans**.
- `tools/ci/run_captures.sh`: all **13 captures exit 0**: coop, cosmetics, deliveries (new), edge_walker, flip_phone, fullgame, gear_flags, home_menus, lost_legends, prealpha, shop_jane, travel and vslice. Their evidence screenshots in `production/qa/evidence/` were refreshed by this run.
