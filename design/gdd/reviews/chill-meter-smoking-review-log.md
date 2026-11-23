# Review Log — Chill Meter & Smoking

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 4 | Recommended: 6
Summary: The design is coherent and every number reconciles: the five formulas, AC-1, 4, 7, 10 to 14 and 18, the Formula 5 pace (162 s, at most 7 bonuses a day) and every registry value restated in the GDD match the registry and the owning GDDs, with no conflicts. The four blockers are cross-reference and contract errors with small fixes, not design flaws: a stale concentrate clause in the hit check, a Pillar 1 guard that the GDD and Strains each hand to the other, a drain-time rule that contradicts the day clock, and an unspecified hit cadence.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Rules, rule 2 check 6: refuses a concentrate hit when the Cooler holds none of "the current strain's" concentrate, which contradicts rule 4, AC-5 and AC-7 (any usable concentrate kind can be chosen and smoked). Delete the clause; Gear's edge case (its line 258) needs the same wording.
- [BLOCKING] Detailed Rules rule 16, Edge Cases, AC-23: claims a shared hit's tier is read from the session's Fishing Log through `tier_for`, but Strains rule 11 says `tier_for` does not check unlock status and its line 200 hands the guard back to this system, so nothing guards it. Check `highest_unlocked_tier` here or hand the guard to Multiplayer explicitly and drop the "can never" claim.
- [BLOCKING] Detailed Rules rule 8, Edge Cases: says the meter drains through cutscenes, but Day, Night & Sleep rule 2 stops the clock in Cutscene / Loading unless Scene Flow says otherwise (Settings: "Scene Flow decides"). Tie drain to the day clock's game time. Correction made while revising: the dock-menu half of this finding was over-stated. Dock menus keep time running by owner decision in Inventory & Storage rule 15 (provisional until Settings gains a context for them), so the GDD's claim is right and only its citation (Settings, not Inventory) was wrong.
- [BLOCKING] Detailed Rules rules 1 and 6, Formula 5: no rule for a press during the 1.2 s hold or straight after a hit, and the Puff-Go takes no hold, so F can be mashed. Formula 5's `t_refill` of 2.4 s assumes holds serialise hits. Decide, add a check row and an AC, recompute `t_refill`.
- [RECOMMENDED] Dependencies: owed-edit list misses Gear's line 258 (strain-in-effect concentrate check) and Save/Load's line 188 (it also lists this system as registering a section).
- [RECOMMENDED] Tuning Knobs, registry: `chill_drain_base` (0.5), `full_hold_s` (5 s) and `chill_base_pct` are cited across systems but not registered.
- [RECOMMENDED] Formulas, Formula 2 "Chill per gram": says concentrate is "about four times" flower per gram; against flower of the same chill factor it is 2.5x (Nectar Collector) to 3.75x (Dab Rig, Puff-Go). Feeds Economy's pricing (D-02); fix with Open Question 6.
- [RECOMMENDED] Acceptance Criteria: no AC for the chosen-kind re-derivation after an equip change, an unknown strain id, a press in the step the window ends, rule 8 time behaviour in Cutscene / Loading, or hit cadence.
- [RECOMMENDED] Acceptance Criteria, AC-25 and AC-17: "Pond 1-2" should name Lake Winnipe-SMOKE-ee; AC-17 mixes tier names with strain names.
- [RECOMMENDED] Acceptance Criteria, AC-31: the 0.05 ms budget has no source (the doc says so); source it at architecture time.
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 057d608434a158ec5bcd24ffb5659d4bc6cfe262
Reviewed-Content-Hash: design/registry/entities.yaml aad860d1036ea1fdd9f75f175881b64792ec1cbd
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/inventory-storage.md 621ed06c9d1bb7bdc01733e9687d26ff49df3ccb
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/gdd/retro-rendering.md 7642c40d3cc6499f87132b9b51543f8292583bbf
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/casting-tangle.md 98b86acd865cdda5d0a3a55333b4725b92c22725
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 7
Summary: All four blockers from the first review are resolved and checked against the GDD text (any-strain concentrate check, `unlocked(player, strain)` guard on a shared hit, drain tied to the day clock, `hit_gap_s` 0.6 s with `t_refill` recomputed). No registry value conflicts (about 16 lines searched), and AC-1, 3, 4, 7, 10 to 14 and 18, Formula 1's hit table and Formula 5's 161 s and 7-a-day figures recompute correctly against the Gear table and registry. What remains is interface tidying and sync work, nothing that stops implementation.
Prior verdict resolved: Yes (4 of 4 blocking; 4 of 6 recommended applied, the other 2 carried below)
Findings:
- [RECOMMENDED] Detailed Rules rule 11, Dependencies: the "current pond" for `tier_for` and the `left_pond` lapse have no owner. Pond & Area Travel is not listed, and Strains' Interactions row says Bite Timing asks Chill where the player is fishing. Add the dependency (soft, provisional) and name the supplier.
- [RECOMMENDED] Detailed Rules rule 16, Edge Cases (co-op): a shared hit is "refused exactly as their own hit would be" yet uses none of the receiver's weed or item. State which of checks 2 to 7 apply and whether `smoked` (so Hunger cost) is raised for the receiver.
- [RECOMMENDED] Detailed Rules rule 13, AC-21: the blackout reset keys on "the wake-in-bed routine", but Day, Night & Sleep rule 9 exposes a routine, not an event. Agree a named signal with Day, Night & Sleep and Hunger.
- [RECOMMENDED] Formula 3 Output Range: "drain 0.35 to 0.5" contradicts "−20% at most: 0.40" in the same paragraph. Use 0.40 to 0.5.
- [RECOMMENDED] Dependencies (owed edits): the 8 owed edits to Approved GDDs are unmade, and several contradict approved text now (Gear AC-31, the Puff-Go flag, the Scientific Bong cough line, Player Controller rule 13 and its published-state paragraph). Make them or run `/propagate-design-change` before stories.
- [RECOMMENDED] Acceptance Criteria: AC-30's "visibly darker" should be a measured contrast against `shade_gap_min`; no AC for a shared hit during YAK LOCKED, the `smoking` hold released on a `place`, or which states accept `strain_next`; AC-31's 0.05 ms budget is still unsourced.
- [RECOMMENDED] Tuning Knobs, registry: `chill_drain_base`, `full_hold_s` and `chill_base_pct` are not registered (only this GDD cites them today; Hunger and Reel-in Needle will tune against them).
- [NICE] Formula 2 / Open Question 6: "2.5 to 3.75 times" concentrate over flower per milligram holds only against flower items with a chill-to-grams ratio of 2.0; against the Blunt Wrap it is up to 7.5 times.
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md b0ff169d35a4a6801f73e9ac3de75c2bf13e1d95
Reviewed-Content-Hash: design/registry/entities.yaml 5e92a65afefd47d2213c5b45cd2d53f880bd062f
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/inventory-storage.md 621ed06c9d1bb7bdc01733e9687d26ff49df3ccb
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/gdd/retro-rendering.md 7642c40d3cc6499f87132b9b51543f8292583bbf
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/casting-tangle.md 98b86acd865cdda5d0a3a55333b4725b92c22725
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
