# Review Log: Inventory & Storage

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean, single-session analysis)
Blocking items: 2 | Recommended: 8
Summary: The direction fits Pillar 2 (silent keep-the-best, no confirmation dialogs, a blackout that costs only the carried fish and the Cooler). The two blockers were precision defects: a Formula 2 example and AC-6 that contradicted the formula, and a Formula 4 term that went negative for an over-cap stack. All blocking and recommended items were revised the same day (owner chose "Revise now"); the revised text has not been re-reviewed.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formula 2 example 2 and AC-6: "earliest landed" is only the tie-break among equal ranks; with five spoiled fish where the earliest is a Legendary and the rest Commons, a spoiled Common is `lo`, not the Legendary. Fixed: example rewritten; AC-6 split into equal-rank Legendaries and a mixed case.
- [BLOCKING] Formula 4: `stack_cap − amount` is negative for a stack above a lowered cap (Edge Cases), so `room` is understated and `moved` can go negative. Fixed: `max(0, …)` per stack, `room` never negative, example and an AC-10 case added.
- [RECOMMENDED] Rule 3, Formula 2: no landing order is defined and a bumped catch's slot is reused. Fixed: the stringer is an ordered list (oldest first), saved in order (rule 2, AC-2).
- [RECOMMENDED] Rule 3: a bump emits two events but the rule named one. Fixed: `catch_let_go(lo, bumped)` then `catch_kept(new)`; AC-4 asserts both.
- [RECOMMENDED] Formula 3: the hit check's "starter loadout" has no item that smokes concentrate. Fixed: a reference loadout per form (One Hitter for flower; the lightest "needs concentrate" item, no mask, for concentrate); Chill Meter constraint of 100 mg per concentrate hit stated; AC-22 and Open Question 3 updated.
- [RECOMMENDED] Units, Formula 3: "×0.5 to ×6" grams factor is wrong (×6 is Gear's chill maximum). Fixed: ×0.5 to ×3 with shipped gear.
- [RECOMMENDED] Naming: `gram_step` vs `gram_step_mg`, `stack_cap_mg` vs `stack_cap`, `gram_step_mg` unregistered. Fixed: one name each; `gram_step_mg` registered.
- [RECOMMENDED] Rule 2: stacks saved as "grams" while the values are whole milligrams. Fixed.
- [RECOMMENDED] Dependencies: three owed edits to Approved GDDs (Settings & Input dock-menu context row, Day/Night/Sleep AC-13 and its spoilage edge case, Save/Load Interactions row) were only in prose. Fixed: now a numbered list; AC-19/20/21 noted as blocked on the Settings & Input row. The edits themselves are still owed.
- [RECOMMENDED] AC-26: 12 KB allowance adds to the player-record overrun (Fishing Log about 22 KB vs Save/Load's 20 KB). Fixed: 6 KB against an estimate of 2 to 4 KB; the overrun stays the Log's and Save/Load's to settle (Open Question 6).
- [NICE] Container table says the stringer is carried on foot, Visual/Audio hangs it from the kayak: not applied.
- [NICE] Owner of the "starter step flat ≥ 1" load check (this system or Gear's Failed state): not applied.
- [ADVISORY] Player Fantasy and Tuning Knobs sections absent (advisory at standard): not applied.
Note: the GDD was revised after this review, so inventory-storage.md is deliberately NOT stamped below. The next `/design-review` therefore reads it as NEW and runs a full re-review, instead of treating the revised text as the version that failed. The stamped files below are the cross-document facts this review read; the registry hash includes the `gram_step_mg` entry and the `min_hits_per_stack` and cap notes edited during the revision.
Reviewed-Content-Hash: design/registry/entities.yaml 924674b1ddde16609ecf44b6be1a8e6f266c6eba
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean, single-session analysis)
Blocking items: 1 | Recommended: 7
Summary: Full re-review of the text revised after the first review. Both earlier blockers and all eight earlier recommended items are properly resolved; the registry values, the Gear ladders and smoking factors, and the Save/Load, Interaction, Settings & Input, DNS, Fish Database and Strains references all check out. One blocker remained: AC-26's worst-case save size ignored that there are 128 strains in two forms (256 dresser stacks, 15 to 17 KB at the assumed 50 bytes a stack), so its 6 KB limit could not pass and nearly all of Save/Load's approved 20 KB record would be this section. All blocking and recommended items were revised the same day (owner chose "Revise now" and the compact format with an 8 KB limit); the revised text has not been re-reviewed.
Prior verdict resolved: Yes (2 blocking and 8 recommended from the first review)
Findings:
- [BLOCKING] Acceptance Criteria (AC-26), Open Question 6: worst-case player section counts every strain in both forms, 256 dresser stacks (Strains rule 1: 128 strains), so about 15 to 17 KB at 50 bytes a stack, not 2 to 4 KB. Fixed: owner chose the compact stack format (id, form, mg, about 12 to 15 bytes), AC-26 is 8 KB against an estimate of about 7 KB, and the format is named in rule 2.
- [RECOMMENDED] Rule 7, Units: `take_grams` said grams and "rounds to the nearest milligram", while Formula 3 and AC-11 use whole milligrams. Fixed: renamed `take_mg(player, strain, form, mg)`, whole milligrams in and out, nothing rounded.
- [RECOMMENDED] Formula 4, Edge Cases, AC-24: a Cooler holding more stacks than slots gave a negative `free_slots`. Fixed: `free_slots = max(0, …)`, an edge case, and an AC-24 case.
- [RECOMMENDED] Rule 1, Open Questions: co-op authority unspecified (host applies landings, spoilage, blackout and takes; Stash and equip are local, synced before the wake-up save). Fixed: stated as provisional in rule 1 and added as Open Question 12 for Multiplayer.
- [RECOMMENDED] Rule 6, Formula 4, UI Requirements: moves were multiples of `gram_step_mg` while smoking leaves odd milligram stacks, stranding remainders, and the UI showed grams to 0.5 g. Fixed: an "All" choice and a clamp to what the source holds; grams shown to two decimals.
- [RECOMMENDED] Rule 5: fill order among several part-full stacks was unspecified. Fixed: fullest non-full stack first.
- [RECOMMENDED] Dependencies, owed edit 1: Settings & Input's dock-menu row did not say whether `phone` is live. Fixed: added to the owed edit.
- [RECOMMENDED] Formula 3, Open Question 3: the hit check bounds only the lightest loadout; the Blunt Wrap or Full Leaf with the Gas Mask gives about 3 hits a 7,000 mg stack at the example base. Fixed: recorded for Chill Meter & Smoking to set a floor or confirm.
- [NICE] Container table says the stringer is carried on foot, Visual/Audio hangs it from the kayak: not applied.
- [NICE] Four concentrate items tie at ×1.0 for the reference loadout: not applied.
- [NICE] Interaction rule 10's example implies the Cooler's Stash asks for confirmation; this GDD says none is needed: not applied.
- [NICE] Owner of the "starter flat ≥ 1" load check: not applied.
- [ADVISORY] Player Fantasy and Tuning Knobs sections absent (advisory at standard): not applied.
Note: the GDD was revised after this review, so inventory-storage.md is deliberately NOT stamped below. The next `/design-review` therefore reads it as NEW and runs a full re-review, instead of treating the revised text as the version that failed. The stamped files are the cross-document facts this review read; none changed during the revision.
Reviewed-Content-Hash: design/registry/entities.yaml 924674b1ddde16609ecf44b6be1a8e6f266c6eba
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean, single-session analysis)
Blocking items: 0 | Recommended: 7
Summary: Full re-review of the text revised after the second review. The AC-26 blocker is resolved (compact stack format, about 7 KB against an 8 KB limit) and all seven earlier recommended items are properly applied. The registry values (caps 7,000 / 2,000 / 5, hit check 20, step 500, keep_rank), Gear's smoking factors and ladders, and Day, Night & Sleep's day length (AC-20) all check out, and every worked example recomputes. What remains is interface precision that Hunger, Deliveries and Economy will meet, none of it blocking.
Prior verdict resolved: Yes (1 blocking and 7 recommended from the second review)
Findings:
- [RECOMMENDED] Rule 5, rule 6, Edge Cases: the claim "a kind never holds more than one part-full stack after an add" is false (3,000 and 2,000 mg stacks plus 100 mg), and only `take_mg` has a stack order (smallest first); a Stash move home and `take_food` have none, so two moves can leave two part-full stacks. Fix: smallest first for those too; soften the parenthetical.
- [RECOMMENDED] Rule 7, AC-12: `take_food` is defined for food, but beer is its own kind and the 10-beer blackout needs a take from the fridge. Say `take_food` covers beer (fridge only; 0 from the Cooler) and add a beer case.
- [RECOMMENDED] Interactions, Dependencies, ACs: `remove_catch(player, slot)` is ambiguous for an ordered list and shifts indices in a batch (Drop Box, Quick Sell all); no AC covers it. Define the index as at call time or add a batch form, and add an AC.
- [RECOMMENDED] Dependencies: Settings & Input is labeled Soft but its consequence ("menus have no context to open in") and owed edit 1 make it Hard at MVP; Strains is Soft but a stack has no identity without it.
- [RECOMMENDED] AC-26: "about 80 gear ids" is unsourced (Gear has not enumerated lines and lures) and 12 to 15 bytes a stack assumes short ids; restate as a bytes-per-record budget for Save/Load to check.
- [RECOMMENDED] AC-12 and examples: "Honey Bun" and "Gummy Worms" are not defined by Gear; mark as placeholders until Hunger sets foods.
- [RECOMMENDED] Owed edits stay owed: Settings & Input dock-menu context row (AC-19, AC-20, AC-21 blocked on it), Day, Night & Sleep AC-13 and spoilage wording, Save/Load Interactions row.
- [NICE] A Tuning Knobs table for the caps, gram_step_mg and min_hits_per_stack; stringer "on foot" vs hung from the kayak; four concentrate items tie at x1.0 for the reference loadout; watch a spoiled Legendary bumped by a fresh Common in the first playtest.
- [ADVISORY] Player Fantasy and Tuning Knobs sections absent (advisory at standard): not applied.
Reviewed-Content-Hash: design/gdd/inventory-storage.md 621ed06c9d1bb7bdc01733e9687d26ff49df3ccb
Reviewed-Content-Hash: design/registry/entities.yaml 924674b1ddde16609ecf44b6be1a8e6f266c6eba
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md da9749932fea37b319bae969a7a6e381bf632a30
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean, single-session analysis)
Blocking items: 0 | Recommended: 7
Summary: Re-verification only. The GDD and this skill are byte-identical to the approved review; only the entity registry changed (Casting & Tangle added 8 entries and updated `assist_mash_rate` and `fog_start_m`). A whole-document search for those names, casting and tangle printed no lines, the six entries this GDD owns are unchanged, and the Casting & Tangle and Chill Meter & Smoking drafts agree with this GDD's contracts (`take_mg`, whole milligrams, the hit check, "nothing crosses" for a cancelled line). The prior verdict stands; the seven recommended items from the approved review are still open and not blocking.
Prior verdict resolved: Yes (no new findings; prior recommended items unchanged)
Findings:
- none new (the 7 recommended items of the previous APPROVED entry stand)
- [NOTE] Open Question 3: the Chill Meter & Smoking draft states flower 100 to 600 mg a hit and concentrate 80 to 160 mg, which passes the hit check with the starting caps; the floor for heavy gear is that doc's review to confirm.
Reviewed-Content-Hash: design/gdd/inventory-storage.md 621ed06c9d1bb7bdc01733e9687d26ff49df3ccb
Reviewed-Content-Hash: design/registry/entities.yaml 636c135ac3b64ba439855885afd3d21b8698a383
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md da9749932fea37b319bae969a7a6e381bf632a30
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d

## Review — 2026-12-01 (fourth review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 4
Summary: Re-review after `/review-all-gdds` Run 3 (2026-11-30) set this GDD to Needs Revision for C2-01. The fix holds: AC-15 now has 2 Gas-Station Cheese Puffs in the Cooler and Hunger's top-up in the fridge, matching rule 10, Hunger, Munchies & Drunk AC-21, the brief's starting kit and the guest first-join edge case. The registry values for the six entries this GDD owns match, and Chill Meter & Smoking's grams per hit (100 mg flower, 80 mg concentrate) pass Formula 3 at 70 and 25 hits. Nothing new blocks. Run in a session that did not write the fix.
Prior verdict resolved: Yes (C2-01)
Findings:
- [RECOMMENDED] Dependencies / Open Questions: owed edits 2 (Day, Night & Sleep AC-13) and 3 (Save/Load's Drop Box row) had been made, but Open Questions 4 and 5 were still open. Fixed after approval (owner): both marked made, both questions closed.
- [RECOMMENDED] Formula 3 / AC-22: `grams_per_hit_mg` was "Not designed yet" and AC-22 "waits on Chill", though Chill Meter & Smoking Formula 2 supplies it. Fixed after approval (owner).
- [RECOMMENDED] Rule 15 / AC-20 / Open Question 2: the dock-menu context is still missing from Settings & Input (owed edit 1; cross-GDD report C4-03). Left as a report Warning.
- [RECOMMENDED] Open Question 6 / AC-26: the player record is over Save/Load's 20 KB budget with the Fishing Log (cross-GDD report C3-06). Left as a report Warning.
- [NICE] Player Fantasy and Tuning Knobs are absent (advisory at standard). Stale "(Designed 2026-11-23)" labels and line 305 (C-STALE) are still open.
Reviewed-Content-Hash: design/gdd/inventory-storage.md 2004c0f619b2b41ac2a215ce256e31879cc5204f
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 8a7ffe21d0e8d313dd5e01efee817fc325d36ada
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 87c197f08479e0eb7912b950a17662687ed6775b
Reviewed-Content-Hash: design/gdd/save-load.md 8f86efdbd7f86400207ae2aaadbb75436e08b101
Reviewed-Content-Hash: design/gdd/day-night-sleep.md e525d7156dd349f455b1bc1a5cdf0fff6248a6b0
Reviewed-Content-Hash: design/game-brief.md 36c974ba2d40f02e811eeebfa8450be268455fa2
Reviewed-Content-Hash: design/gdd/game-concept.md 43a33fab9084de9f4f702e1e31fa01815f9777b8
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-30.md ff1a2258481e8d63d998249e3a6957e0672e7913

## Review — 2026-12-01 (fifth review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 4
Summary: Re-review of the W-1 change made after approval (cross-GDD review 2026-12-01, owner decision "frozen, catch up once"): rule 11 limits overnight step 1 to players in the session, and an absent guest's stringer spoils once on restore; AC-27 is new. It matches Save/Load rule 14, its Edge Case and AC-35, the note after step 5 in Day, Night & Sleep rule 8, and Hunger rule 14, and stays consistent with this GDD's rules 1, 4, 10 and 12 and its co-op edge cases (leaving mid-overnight either side of step 1 or step 4 is safe, since spoiling is idempotent). Keep-the-best and AC-16 need no change: keep-the-best runs only on a landing, after the catch-up. Registry values for the six owned entries match. Run in a session that did not write the change.
Prior verdict resolved: Yes (fourth review's items unchanged; C4-03 and C3-06 stay report Warnings, out of scope)
Findings:
- [RECOMMENDED] Acceptance Criteria / AC-27: the THEN said "junk is not" spoiled, but the guest record in the GIVEN held no junk. Fixed after approval (owner): the guest record holds 2 fresh fish and 1 junk.
- [RECOMMENDED] Interactions with Other Systems / Dependencies: the Day, Night & Sleep row said "every stringer fish", and no Save/Load row named the catch-up flowing in. Fixed (owner): in-session scope stated; catch-up added to the Save/Load rows.
- [RECOMMENDED] Rule 1 / Open Question 12: "every player's containers" disagreed with rule 11's in-session scope. Fixed (owner): every player in the session, plus a returning guest's catch-up.
- [RECOMMENDED] Edge Cases: no case for a returning guest. Fixed (owner): new co-op case (fish spoiled once on restore, before the guest can land, drop or sell; junk and Cooler untouched; same-day return catches nothing up); "Hiding fish from spoilage" now says leaving the session does not hide them.
- [NICE] Cross-References gains Save/Load rule 14; rule 11 states the test as `day_number` past `left_day`. Both made (owner).
- [NICE] Player Fantasy and Tuning Knobs still absent (advisory at standard); stale "(Designed 2026-11-23)" labels and line 305 (C-STALE) still open.
Reviewed-Content-Hash: design/gdd/inventory-storage.md 9570291dff36986b735f2135e18774b3b7f663d8
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/save-load.md 6b32f3caabba80da0fa98114ee414f3362135ed8
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f7f967424209b4f997959f041ed4c5d9df568ad6
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 4096f83a04065ec0d958a71539d77d1dad67b631
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-01.md ba10142f00ebc10aa66be06ada16e36ff2255b64
