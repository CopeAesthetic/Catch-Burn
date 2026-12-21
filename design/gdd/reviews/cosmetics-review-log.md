# Cosmetics — Design Review Log

## Review — 2026-12-18 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode: single-session analysis, no specialist agents, no creative-director synthesis)
Blocking items: 1 | Recommended: 7
Summary: The design is sound: looks only, earned only, a wardrobe outside the save slots with a back-fill from the log, and every number checks out against the Fish Database and the registry. One rule a programmer would have to guess at blocks: what a trophy plaque shows when the wardrobe has moved to a save where that fish was never caught. The recommended items are back-fill details, the "New look" line that the HUD queue will usually drop on the biggest landings, an Overview sentence that contradicts rule 6, and records that do not yet agree (the game brief, the Home & Dock Menus dresser screen).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design, rule 5 / Edge Cases (Showing): a mount's plaque weight has no defined source once the wardrobe travels to a save where that entry is not logged
- [RECOMMENDED] Overview: lists "Unc raising your title" as a reward source; rule 6 and AC-5 say title steps give nothing
- [RECOMMENDED] Detailed Design, rule 10 / Edge Cases (Showing): back-fill does not say whose record, has no silent message for a guest's restore, and has no order for auto-placing many mounts at once
- [RECOMMENDED] Detailed Design, rule 14 / Edge Cases (Earning): the "New look" line is the lowest-rank banner and is usually dropped on a pond- or area-completing landing, the kayak skin included
- [RECOMMENDED] Dependencies (Owed elsewhere): the game brief contradicts rules 8 and 9 and is not listed; Player Controller, Retro Rendering and Interaction's dresser row are not listed either
- [RECOMMENDED] Detailed Design, rule 11 / UI Requirements / AC-10: the dresser opens one screen with a Wardrobe tab (Home & Dock Menus rule 20), not the Wardrobe itself
- [RECOMMENDED] Acceptance Criteria: AC-12 omits the friend's smoke skin; no AC for moving a mount between spots, two Steam accounts, or `area:`/`legends:` back-fill
- [RECOMMENDED] Detailed Design, rules 4 and 5: "the 4th Lost Legend" and "one piece for each of its four ponds" hard-code a count that Formula 1 treats as data
Reviewed-Content-Hash: design/gdd/cosmetics.md 16f1f9e0d19b2b16a684820cc37a80301a4ed67d
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8
Reviewed-Content-Hash: design/gdd/systems-index.md 3283bbd0ae24add432a494aa1a5ca0fd05465360
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/gear-item-database.md acb3cf4f36edb607264e83e57c14a97d2e123def
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/retro-rendering.md c5963e5c8543b45c1d311ebf607d9841762cdb32
Reviewed-Content-Hash: design/gdd/home-dock-menus.md 36dc367e52218b3c0c4a905372cb4e5b260d62bf
Reviewed-Content-Hash: design/gdd/multiplayer.md b547fac394c867734524e61eb886a62ae9f6fb3b
Reviewed-Content-Hash: design/gdd/shop-jane.md ef4ba4a60baa9461f152f9059693a91fc45eeed8
Reviewed-Content-Hash: design/gdd/pond-area-travel.md 47da8bbd48b10596742e2c83b59f62310d31c0c8
Reviewed-Content-Hash: design/gdd/lost-legends.md 99b34964c5abe94c1ad8ef117dce3024ae2f0448
Reviewed-Content-Hash: design/gdd/flip-phone-fishmail.md f0818576f636bc61326121bea448e2011f7794d1

> The `cosmetics.md` hash is taken after this review wrote the verdict into its Status line. Home & Dock Menus, Multiplayer, Shop, Pond & Area Travel, Lost Legends and Flip Phone & FishMail were in design in parallel sessions when they were read, so a re-review will likely see them as CHANGED.

### Design Review: Cosmetics

Specialists consulted: none (lean)
Re-review: No — first review. Reviewed in a fresh session, apart from the authoring session, as `/design-system` requires.

#### Completeness: 6/6 required sections present (standard: 5 + Formulas)

Formulas is required: the system defines numeric rules (spot-count knobs with ranges, a catalogue size, a mount rate). Player Fantasy and Tuning Knobs have no headings of their own. Both are **advisory at `standard`**. The spot knobs sit under Formulas ("Shack display spots") with defaults, ranges and failure modes, and Game Feel carries part of the fantasy. See Nice-to-have N-3.

#### Dependency Graph

- ✓ fishing-log-unc.md — exists (Approved)
- ✓ fish-database-spawn-tables.md — exists (Approved)
- ✓ home-dock-menus.md — exists (In Design, parallel session)
- ✓ gear-item-database.md — exists (Approved)
- ✓ save-load.md — exists (Approved)
- ✓ multiplayer.md — exists (In Design, parallel session)
- ✓ inventory-storage.md — exists (Approved)
- ✓ hud-catch-banner.md — exists
- ✓ retro-rendering.md, player-controller.md — exist (Approved)
- ✓ interaction.md — exists (Approved)
- ✓ economy.md — exists (named in Owed elsewhere)

Bidirectional today: Gear & Item Database (lists Cosmetics as soft, "a skin changes no stat" ✓), Home & Dock Menus (rule 20 and its Interactions row ✓), Multiplayer (its Cosmetics row matches rules 9 and 13 ✓), Shop (never sells cosmetics ✓), Lost Legends (reads `entry_logged` from the log ✓). Stale or missing on the other side: Fishing Log (still lists `personal_best_set`, `title_raised`; owed), Inventory (dresser "cosmetics later", Hard; owed), Fish Database, HUD, Save/Load, Interaction (owed). Player Controller and Retro Rendering are not named in Owed elsewhere (R-4).

#### Registry Values

Searched the whole GDD for all 137 registry entry names (`_` written as `[_ ]`). Hits: `trophy_band` (4 lines: 107, 122, 173, 227), `entries_per_pond` (2: line 107 `trophy_entries_per_pond`), plus one false positive (`yak s` in "kayak skin"). All values agree: `trophy_band` 0.05, safe range 0.01–0.20 (registry ✓); 9 trophy-eligible entries per pond = `entries_per_pond` 10 minus the Lost Legend (registry `non_legend_entries_per_pond` 9 ✓); the trophy rate of about 3.2% matches `catch_weight`'s notes ✓. `weight_skew` 1.6 (1–3) matches Fish Database Tuning Knobs ✓. **No conflicts.**

Arithmetic re-checked: Formula 1 gives 8×6 + 8×4×9 + 8×4 = 368, and 46 for one area ✓. Formula 2 gives t = 1 − 0.95^(1/1.6) = 3.16% ✓; 0.33% at band 0.01, skew 3 ✓; 20% at band 0.20, skew 1 ✓; 27.8% at n = 10, 47.8% at n = 20 ✓. AC-22: 25 B × 368 ≈ 9.2 KB ✓. The rule 10 back-fill argument holds against Fish Database rule 7 and Formula 4 (a trophy is by weight fraction alone, so the heaviest catch of an entry is a trophy if any trophy was landed). Fishing Log's tie rule keeps the earlier catch's flag, which is also a trophy at equal weight.

#### Required Before Implementation

1. **[main review] Detailed Design rule 5; Edge Cases (Showing, "a mounted entry gets a new personal best"); rule 8. A mount's plaque has no defined weight once the wardrobe travels.** Rule 5 says the plaque shows "the player's current best weight", and rule 8 makes the wardrobe, decor choices included, follow the player into every save and every hosted session. A trophy mount earned in slot 1 is therefore still on the wall after New Sesh in slot 2, where that entry has no row and no `best_lb`. A programmer has to guess what the plaque shows then: blank, 0 lb, the old weight, or hide the mount. The rule also never says whose best it reads in co-op. Decor is the host's (rule 12), so it is presumably the host's record in the loaded save, but the GDD does not say so. **Fix:** state the source (the decor owner's record in the loaded save), and what a mount shows when that record has the entry unlogged or without a trophy. One option is to store the trophy weight with the `mount:` key in the wardrobe. Another is to show the name and pond with no weight. Add an AC for it.

#### Recommended Revisions

1. **[main review] Overview.** The Overview says each cosmetic rewards a milestone "(finishing a pond or an area, landing a trophy or a Lost Legend, Unc raising your title)". Rule 6 says "Title steps give nothing", and AC-5 tests that. Drop "Unc raising your title" from the Overview list.
2. **[main review] Rule 10; Edge Cases (Showing, auto-place).** The back-fill is underspecified in three places:
   (a) "When a save is loaded … every key that record already meets": say it is the **local player's own record only** (the host's or the solo player's). The host's save also holds up to 24 guest records, and none of them may feed the local wardrobe.
   (b) A guest's restore back-fill runs on the host's game, but rule 9's only message is `cosmetic_earned`, which raises a banner and a NEW mark. A back-fill must arrive silent and seen. Name a second message or a flag on the provisional Multiplayer line. Also say the guest's game, not the host's, decides whether the key is new, because only the guest's game holds the wardrobe (Edge Cases, repeat key).
   (c) A rebuilt wardrobe can back-fill dozens of mounts and photos at once, and each "fills the first empty spot". Define the order (for example Fish Database id order, or rarity descending then id). Otherwise which six fish end up on a rebuilt wall is implementation-defined, and AC-21 cannot test it.
   Extend AC-9 to cover `area:` and `legends:`, and add a provisional AC for a guest's restore back-fill (silent, seen, no banner).
3. **[main review] Rule 14; Edge Cases (Earning, "one landing meets several keys"). The biggest reward is the likeliest to go unannounced.** HUD rule 12 ranks milestone banners lowest, drops the arriving one when `banner_queue_max` (default 3) are waiting, and holds a landing's milestone events until its catch banner is queued. The landing that completes Pond 4 already raises `rarity_completed`, `pond_completed`, `area_completed`, a strain unlock and possibly `title_raised`. Cosmetics' lines are raised in response to those events, so they arrive after them. The "New look" line for the area's kayak skin, which rule 5 calls "the biggest show-off piece", will usually be dropped, leaving only a NEW mark at the dresser. The GDD accepts a drop as harmless, but the alpha slice's payoff is this moment. Options for the owner: fold the line into the milestone banner it comes from ("Area complete — new look: X"), coalesce one landing's `cosmetic_earned` events into one line, or give cosmetic lines their own rank in HUD rule 12 (owed to HUD). Add an AC for the area-completing landing at the default queue size.
4. **[main review] Dependencies (Owed elsewhere).** The **game brief** is not listed, yet it contradicts rules 8 and 9 as they stand:
   - Systems item 5 says "Dresser [DECIDED] — unlimited storage for weed and for cosmetics".
   - Multiplayer says "Progression is session/save specific: catches, cash and unlocks made in a session belong to that session's save (the host's)."
   The owner decided on 2026-12-18 that the wardrobe travels, so this is a record to update, not a design dispute. The brief is the design record, though, and it must carry the exception: cosmetics sit outside the saves and are the one thing a guest takes home. Also add to Owed elsewhere: **Player Controller** and **Retro Rendering** (listed as soft dependencies, neither names Cosmetics), and **Interaction**'s Interactables row, which still gives the dresser's owner as "Inventory & Storage, through Home & Dock Menus" (Home & Dock Menus now owns it).
5. **[main review] Rule 11; UI Requirements; AC-10. Align with Home & Dock Menus rule 20** (in design, read 2026-12-18). There, the dresser opens the dresser screen, a read-only weed list, and "gains a **Wardrobe** tab" when Cosmetics ships. Cosmetics rule 11 and AC-10 have E at the dresser open "the Wardrobe" directly, and UI Requirements gives the Wardrobe three tabs of its own (Worn, Skins, Decor), which would be tabs inside a tab. Decide which screen E opens and which tab it lands on, then reword rule 11 and AC-10 to match. This is provisional on purpose, but the two drafts now disagree, and the menus session should get the answer.
6. **[main review] Acceptance Criteria gaps.**
   - AC-12's co-op case lists "hat, jacket, kayak and rod skin" but omits the smoke skin, which rule 13 says friends see.
   - Edge Cases "a mount or photo chosen for a second spot moves, leaving the first on Stock" (rule 12) has no AC.
   - "Two Steam accounts on one machine each have their own wardrobe" has no AC. A stubbed account id is enough.
   - Nothing tests the `legends:` piece's "???" hint until the area is complete (UI Requirements).
7. **[main review] Rules 4 and 5. A count of four is hard-coded where Formula 1 treats it as data.** `legends:<area>` is earned on "the area's 4th Lost Legend", and a set is "one piece for each of its four ponds". Formula 1 sources `ponds_per_area` from the Fish Database. Rule 5's load check (a slot missing or used twice) would refuse any area that does not have exactly four ponds. Either word these as "all of the area's Lost Legends" and "each of its ponds", or state that four ponds per area is an invariant the load check enforces.

#### Specialist Disagreements

None. No specialists ran in lean mode.

#### Nice-to-Have

1. Rule 2's heading says "Three groups, seven slots". The groups list 5 worn and skin slots plus 3 decor kinds (set piece, mount spots, photo spots), which is 8, and a regional set has 6 slots. Fix the count.
2. Formula 1 says 6 hand-made pieces at alpha. Visual/Audio adds a plaque and a frame ("2 new assets in total"), so alpha's new art is 6 set pieces + 2 shared assets. Say so, so `/asset-spec` and the producer count 8.
3. Give Player Fantasy and Tuning Knobs their own headings (advisory at `standard`). The content mostly exists: Game Feel, and "Shack display spots" under Formulas. Headings let `/consistency-check` and other tools find them.
4. Pond & Area Travel Open Question 6 ("Should a purchase give a cosmetic, or a text from Unc?") is addressed to Cosmetics. Answer it (rule 4 implies no), or carry it in Open Questions.
5. The `mount:` back-fill reads `best_trophy`. A data update that widens an entry's weight range could let a heavier non-trophy replace a trophy as the best, and a rebuilt wardrobe would then miss that mount. This only matters after a lost wardrobe; one line in Edge Cases is enough.
6. Rule 8 ties the wardrobe to the Steam account. Say what happens when Steam is not running or there is no account id (dev builds, offline), even if the answer is only that the game cannot start without Steam.

#### Senior Verdict

Creative-director synthesis skipped: lean mode. Main review's assessment: the system is small, honest and well bounded. It owns no milestone, item or menu, gives no advantage (rule 1, AC-1), and its one structural bet, a wardrobe outside the saves that rebuilds from any save's log, is coherent and well defended in Edge Cases. Its fit with Pillar 5 is good, and it answers the systems index's art-scope risk with 6 new pieces at alpha and mounts and photos that reuse existing art. One blocker is a genuine "programmer must guess", and it comes straight from the travelling-wardrobe decision. The rest are clarifications and record-keeping. Revising is a short job and should not reopen any owner decision.

#### Scope Signal

Rough scope signal: **L** (producer should verify before sprint planning). Ten dependencies, two of them still in design (Multiplayer, Home & Dock Menus). Two new ADRs are owed before stories: wardrobe storage and Steam Cloud (Open Question 1), and skin rendering by palette swap or shared UV (Open Question 2). The work touches networking, rendering, UI and persistence outside the save system. The formulas are sizing only.

#### Verdict: NEEDS REVISION

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 1 | Recommended: 5
Summary: The revision applied every prior finding and followed both owner decisions of 2026-12-20 (the plaque shows the trophy weight stored in the wardrobe; a new look rides on the banner of the event that earned it). One blocker remained, the co-op form of the old one: a guest's mount weight had no defined delivery, since `cosmetic_earned` carried no weight and a heavier trophy a guest lands in a friend's session was never sent. The recommended items pinned the HUD queue semantics AC-13b depends on, the timing of a guest's new-look line, the plaque's weight format, AC-9c's gaps and a stale earn-line sound.
Prior verdict resolved: Partly — the prior blocker resolved for solo and host, open for guests; 7/7 prior recommended resolved; 5/6 prior nice-to-haves (N-3 not applied)
Findings:
- [BLOCKING] Detailed Design, rules 8–10: a guest's mount weight has no source (applied 2026-12-20: `cosmetic_earned` carries a mount's weight, `cosmetic_weight` for heavier guest trophies, back-fill raises lower weights; AC-9d)
- [RECOMMENDED] Rule 14 / AC-13b / owed HUD edit: catch banner does not take a waiting slot; a carrying banner evicts as an unlock banner; AC-13b's full event order (applied)
- [RECOMMENDED] Rule 14: a guest's `cosmetic_earned` arrives in the same message as the landing's events; a late one adds no line (applied)
- [RECOMMENDED] Rule 5: plaque uses HUD Formula 1's `weight_text`; AC-9c fixture weights (applied)
- [RECOMMENDED] AC-9c: another player's trophy; back-fill raises, never lowers (applied)
- [RECOMMENDED] Visual/Audio: no earn-line sound of its own (applied)
- [NICE-TO-HAVE] Player Fantasy and Tuning Knobs headings; "all four" on the debug edge case; Home & Dock Menus owed wording; AC-17 order; AC-22 size; index row 23 (applied)
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8

> cosmetics.md is left unstamped: it was revised after this verdict, so the next run does a full re-review. Siblings revised in this same pass (Multiplayer, Home & Dock Menus, the systems index) are left out.

## Review — 2026-12-20 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 0 | Recommended: 2
Summary: The revision closes the guest mount-weight blocker: `cosmetic_earned` carries the weight, `cosmetic_weight` raises it, back-fill raises and never lowers, and Multiplayer rules 6 and 17 now carry all three messages. Registry values and every formula check out, and AC-13b matches HUD rule 12 with its owed eviction change. Two interface gaps remained, neither blocking: no message sent the host's decor and plaque weights to a guest's game (which AC-11 assumes), and the owed HUD text did not hold a local landing's `cosmetic_earned` with the landing's events, which its rank depends on.
Prior verdict resolved: Yes (blocker resolved, 5/5 recommended, 6/6 nice-to-have)
Findings:
- [RECOMMENDED] Rules 12–13 / AC-11: host decor (spot keys, mount weights) sent to guests on join and on change (applied after approval; owed to Multiplayer)
- [RECOMMENDED] Rule 14 / owed HUD edit: a landing's `cosmetic_earned` held with its events before ranking (applied after approval)
- [NICE-TO-HAVE] `cosmetic_earned` local vs network signature; AC-13b mount already held; stale sibling statuses; t minimum 0.33%; index row 23 (applied after approval; index synced in this pass)
Reviewed-Content-Hash: design/gdd/cosmetics.md c2b95d490bda0bc3a2160bb8b64291ddc1c8779f
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: docs/architecture/adr-0015-net-transport-and-replication.md 10a7c9f4ec52014eaac524cbfcb8f2c8043399c2

> The cosmetics.md hash is of the document as approved; the fixes above were applied after this APPROVED verdict and are not re-reviewed. Siblings still in this pass are left out.
