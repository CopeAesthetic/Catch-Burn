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
