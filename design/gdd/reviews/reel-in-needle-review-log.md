# Review Log — Reel-in Needle

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 3 | Recommended: 8
Summary: The design is sound and well documented: every formula re-derives (the windows table, zone placement, the swept-scoring example), all 14 registry constants and both formulas match, and the Approved neighbours name this system with matching interfaces. Three small gaps blocked approval: the needle's resume position after a scoring stop was undefined, the data checks did not enforce the Pillar 2 promise that the first miss never loses the fish, and "a trophy Lost Legend, 12 pulls" contradicted Fish Database rule 7.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formula 4 / Detailed Rules 6: a scoring stop is drawn up to 0.07 of the gauge from the needle's true position, and "moves on from where it stopped" did not say which. Fixed the same day: the drawn point becomes the needle's position and direction is kept; AC-16 gained a case where the two differ.
- [BLOCKING] Formula 2 / AC-17: `pulls_miss` (1–3) and `pulls_start` (1–3) were checked separately, so `pulls_start` 1 with `pulls_miss` 2 loaded and lost the fish on the first miss. Fixed the same day: `pulls_miss` must not exceed `pulls_start` (Formula 2 rows and boundary, Edge Cases, AC-17).
- [BLOCKING] Formula 2 Output Range, AC-15, registry `needle_pulls`: "trophy Lost Legend 12" cannot occur (Fish Database rule 7). Fixed the same day: the trophy flag is ignored for a Lost Legend as for junk, range 2–10, AC-15 and the registry corrected.
- [RECOMMENDED] Formula 1 and Summary: "gear is worth just under two rarity steps" is overstated; 1.67× is about one step (a geared Rare 0.298 s is easier than an ungeared Uncommon 0.28 s). "Under two" is only the loose bound AC-17 checks.
- [RECOMMENDED] Formulas (windows table): leaves out the 16.7 ms swept scoring adds to every window, which changes the ratios (Lost Legend blue about 0.038 s, Legendary green about 0.096 s, YAK narrows about 17% not 20%). Add an effective-window column; playtest question 1 and Open Question 6 quote the lower figure.
- [RECOMMENDED] Game Feel and Edge Cases (midnight): fight-length targets ("a Legendary about 7 stops, 6 to 10 s", "typical fights well inside 20 s") assume all-green play. At a 70% hit rate it is about 17 stops, about 19 s, and the ramp shrinks the windows. Add an expected-length model or a scripted-hit-rate test.
- [RECOMMENDED] Detailed Rules 4, 6, 17 and Edge Cases: "each player's own dice draws" vs one shared needle-dice stream; zones placed "after every stop" vs at pause end. Pick one wording each (fixed-seed reproducibility).
- [RECOMMENDED] Edge Cases: a new zone can be placed under the stationary needle and a press can be timed to the pause end; state both as allowed.
- [RECOMMENDED] Acceptance Criteria: no AC for `S` touching both blue and green (blue wins, including over a bounce), the speed cap reached mid-fight, or a deciding stop surviving a later `catch_cancelled`; AC-17 bundles 10+ checks into one criterion; AC-20's "first press" is ambiguous.
- [RECOMMENDED] Open Questions 5: the Baitcaster's "slower needle" is called a trade-off in Gear's costs check but is an easier needle in its stat table and AC-21. Needs an owner decision before Gear's item numbers are final.
- [RECOMMENDED] Dependencies: the 8 edits to Approved GDDs (Gear, Chill, Bite Timing and others) were made after their approvals and have not been re-reviewed; `edge_margin` and `zone_gap` are not registered.
- [NICE] Garbled `trophy` row wording (fixed with blocker 3); "ends at 1.41x / 1.55x" includes a ramp never applied after the deciding stop (1.34x / 1.48x); `speed_0` range 0.33-2.13 assumes no speed-raising gear (+100% gives 4.25); "Common lands in 2 or 3 stops" (one blue lands it); Tuning Knobs table and Player Fantasy (advisory at `standard`).
Note: the content hash of reel-in-needle.md is deliberately not stamped. The GDD was revised after this review (the three blockers above), so a byte-identical check on the next run would wrongly treat the revised text as already reviewed. The next `/design-review` runs in full.
Reviewed-Content-Hash: design/registry/entities.yaml ca96d5c87174b44d119b221837507ed2af144b05
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 30599432b355aad70359cd374b6d0c005cdf6e52
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 762716f693a624b9d5246569f15a88de72b197b0
Reviewed-Content-Hash: design/gdd/gear-item-database.md 6ca22e48e6e1ef5bf82b1c81b05d222ff9d102ad
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 72e42823e543651132346641e86b6b94e86f1a1c
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md afb1b41f7f280bee8ba3de6f743b6c9139db82f4
Reviewed-Content-Hash: design/gdd/inventory-storage.md d2e8071a79a2a4425cca884d476a9c8c8e700fb9
Reviewed-Content-Hash: design/gdd/day-night-sleep.md e0f3aca97548010cf9922a27f4d98acbebe3ec28
Reviewed-Content-Hash: design/gdd/casting-tangle.md 751c420db0a9b4a115b01f7e28652bfbd69f507a
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 1 | Recommended: 9
Summary: The three blockers of the first review are closed in the text and every formula, window and registry value re-derives. One new error came in with the first fix: AC-16's last case expected the needle at 0.5442 after the pause, but rule 6 applies the 5% speed-up first, so it is 0.5454. The recommended items were mostly carried from the first review (the "just under two rarity steps" claim, windows without the 16.7 ms, all-green fight lengths, dice wording, AC bundling) plus a new Overview vs rule 13 contradiction about gear and pulls. All were revised the same day after three owner decisions.
Prior verdict resolved: Yes (3 of 3 first-review blockers closed; 1 new blocker found and fixed)
Findings:
- [BLOCKING] Acceptance Criteria (AC-16): after the pause the needle is at 0.5454 at speed 1.5225 (0.5200 + 1.45 × 1.05 ÷ 60), not 0.5442. Fixed.
- [RECOMMENDED] Overview vs rule 13: the Overview said gear loosens speed, zones and pulls; rule 13 says gear never changes pulls. Owner decision: spare misses stand in for cheaper pulls; Overview, Summary, rule 13 and the brief cross-reference now say so.
- [RECOMMENDED] Formula 1: "just under two rarity steps" overstated; gear's 1.67× is a bit more than one step. Reworded in Summary, Formula 1, Formula 4 feedback loops and the registry note.
- [RECOMMENDED] Formula 1: windows table left out the 16.7 ms of swept scoring. Added an effective-windows table; playtest question 1 and Open Question 6 use it.
- [RECOMMENDED] Game Feel and Edge Cases: fight lengths assumed all-green play. Added the 70% hit-rate estimate (about 17 stops, about 19 s) and playtest question 5; "Common lands in 2 or 3 stops" corrected to 1 or 2.
- [RECOMMENDED] Rules 4 and 17, Edge Cases: dice wording. Owner decision: one needle-dice stream per player, zones drawn when the pause ends; rules 4, 17, Formula 3, the co-op edge case and AC-23 reworded.
- [RECOMMENDED] Edge Cases: added the zone placed under the stationary needle as allowed.
- [RECOMMENDED] Acceptance Criteria and knobs: AC-17 split into cases (a) to (i); AC-20 reworded; AC-27 (blue beats green, including over a bounce), AC-28 (speed cap mid-fight) and AC-29 (deciding stop vs a later or same-step cancel) added; Tuning Knobs table added; `edge_margin` and `zone_gap` registered.
- [RECOMMENDED] Open Question 5: owner decision, the Baitcaster's `needle_speed` is +10% (a faster needle). Gear's costs check, AC-21, AC-33 and a stale clamp example edited; AC-18 expects 1.595; registry `needle_fight_setup` output range is now 0.33 to 2.34. The owner's source list `design/catch-n-burn/content-areas-fish-strains.md` still says −10% and was not edited.
- [RECOMMENDED] Dependencies: the edits to Approved GDDs are still not re-reviewed (now ten, including Gear and Casting & Tangle's stale "not designed" row, fixed).
- [NICE] Stale "ends at 1.41x / 1.55x" corrected to 1.34x / 1.48x; `speed_0` range note; `needle_stop` added to the emit order of rules 8 and 9; Player Fantasy still absent (advisory).
Note: the content hash of reel-in-needle.md is deliberately not stamped. The GDD was revised after this review, so a byte-identical check on the next run would wrongly treat the revised text as already reviewed. The next `/design-review` runs in full.
Reviewed-Content-Hash: design/registry/entities.yaml f4372dd28722c3d63136315b57352cda75950b18
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 30599432b355aad70359cd374b6d0c005cdf6e52
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 762716f693a624b9d5246569f15a88de72b197b0
Reviewed-Content-Hash: design/gdd/gear-item-database.md 322b4b94dce0dac7c6b7662c006e07b538dc372b
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 72e42823e543651132346641e86b6b94e86f1a1c
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md afb1b41f7f280bee8ba3de6f743b6c9139db82f4
Reviewed-Content-Hash: design/gdd/inventory-storage.md d2e8071a79a2a4425cca884d476a9c8c8e700fb9
Reviewed-Content-Hash: design/gdd/day-night-sleep.md e0f3aca97548010cf9922a27f4d98acbebe3ec28
Reviewed-Content-Hash: design/gdd/casting-tangle.md 5967d47d4a84cae35804cb7eedf7693687b65f27
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-23 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 6
Summary: The design is internally consistent and implementable. Every formula, both window tables, the zone-placement example and the AC-11, AC-15, AC-16, AC-18 and AC-28 numbers re-derive; all 16 owned registry constants and both formulas match; no conflicting registry value appears anywhere in the document; the neighbouring GDDs name this system with matching interfaces. All four blockers of the earlier reviews hold as fixed. Remaining items are estimate wording, one interface gap for the HUD, one implementation ambiguity and stale upstream wording.
Prior verdict resolved: Yes (4 of 4 earlier blockers closed, none new)
Findings:
- [RECOMMENDED] Game Feel and Edge Cases (midnight): "70% hit rate, about 17 stops, about 19 s" holds the rate fixed, but the ramp reaches its 2x cap by stop 15 and halves the windows, so 19 s is a lower bound and the 20 s grace is likely short for a typical Legendary fight. Restate it as a lower bound and give playtest question 5 a target. A clean-green Legendary reads "6 to 8 s" in Edge Cases and "6 to 10 s" in Game Feel.
- [RECOMMENDED] Rule 6 and UI Requirements: the state is Idle in the deciding step, the UI table shows the gauge only while Fighting or Settling, and `needle_stop` carries no needle position or zones, yet the needle stays drawn while the result plays. Publish a final gauge snapshot in the deciding step, or add position and zones to `needle_stop`.
- [RECOMMENDED] Rule 6 and AC-6: `stop_pause_s` (0.1 to 1.0 s) includes values that are not whole fixed steps, so "a press in the step the pause ends counts" depends on float accumulation. Define `pause_steps = round(stop_pause_s x 60)` (0.4 s is 24 steps).
- [RECOMMENDED] Upstream wording: Bite Timing rule 9 still says "provisional contract; Open Question 5" and "provisional names" although Open Question 5 is closed; the concept (line 113) and brief (lines 75, 162) still say "Gear modifies all of these" against rule 13's owner decision.
- [RECOMMENDED] Acceptance Criteria: AC-8 and AC-9 omit the `needle_stop` that rules 8 and 9 emit first; AC-5's miss example gives no needle speed, so `S` is undefined; AC-17(i) is vacuous for Common and Uncommon and checks green only (a geared Lost Legend's blue, 0.034 s, is about 9% under an ungeared Epic's 0.0375 s).
- [RECOMMENDED] Dependencies: the ten edits to Approved GDDs (Gear, Chill, Bite Timing, Casting and others) were made after those approvals and are not re-reviewed; Gear's per-key limits and the Baitcaster's +10% matter most.
- [NICE] Player Fantasy is absent (advisory at `standard`); the edge case "a free hit only by pressing in that one step" is overstated, because a wide zone placed under the needle stays hittable while the needle is inside it.
Note: unlike the two earlier entries, the content hash of reel-in-needle.md is stamped, because the document was not revised after this review other than its status line (the Approved status), which is included in the hash.
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 0ddec54ab17541c8b82efef80f4e4896133a44d9
Reviewed-Content-Hash: design/registry/entities.yaml f4372dd28722c3d63136315b57352cda75950b18
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 30599432b355aad70359cd374b6d0c005cdf6e52
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 762716f693a624b9d5246569f15a88de72b197b0
Reviewed-Content-Hash: design/gdd/gear-item-database.md 322b4b94dce0dac7c6b7662c006e07b538dc372b
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 72e42823e543651132346641e86b6b94e86f1a1c
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md afb1b41f7f280bee8ba3de6f743b6c9139db82f4
Reviewed-Content-Hash: design/gdd/inventory-storage.md d2e8071a79a2a4425cca884d476a9c8c8e700fb9
Reviewed-Content-Hash: design/gdd/day-night-sleep.md e0f3aca97548010cf9922a27f4d98acbebe3ec28
Reviewed-Content-Hash: design/gdd/casting-tangle.md 5967d47d4a84cae35804cb7eedf7693687b65f27
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
