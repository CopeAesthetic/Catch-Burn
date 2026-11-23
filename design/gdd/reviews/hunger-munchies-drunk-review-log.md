# Review Log: Hunger, Munchies & Drunk

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 2 | Recommended: 5
Summary: The design delivers its Player Fantasy and holds Pillar 2, and every registry value, worked example and AC-28/AC-29 timing reproduces. Two specification gaps blocked approval: the midnight-versus-blackout collision had no mechanism, and the food `munchies` sign contradicted Gear's data key. Both blockers and four recommended items were applied the same day; the owed edits to nine Approved GDDs are not made. The hashes below are of the document as reviewed, before those revisions, so a re-review is not skipped.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Edge Cases, rule 12, AC-18: "the overnight wins because `day_started` sets `drunk` to 0" is not a mechanism. Day-Night rule 8 enters the Cutscene context at the start of the fade-out and `day_started` follows steps 1 to 3 later, so a tenth beer in that window ran a blackout and a second wake. Applied: a `drink` is dropped from the frame the handover begins; a blackout wake and the handover never overlap; AC-18 rewritten.
- [BLOCKING] Formula 3, rule 18, owed edit 3, AC-27: Gear's `munchies` key says "negative lowers it" (gear-item-database.md:86) while this GDD stores a positive 1 to 100 amount and refuses anything else. Applied: positive amounts stated, Gear's text added to owed edit 3, a negative-amount record added to AC-27.
- [RECOMMENDED] AC-1: "1,000 random steps" breaks the determinism rule. Applied: fixed table or fixed seed.
- [RECOMMENDED] Rule 13, AC-16: the per-player `wake_in_bed(player, reason)` is Day-Night's owed edit; the co-op clause waits on it. Applied: noted in AC-16 and owed edit 6.
- [RECOMMENDED] Dependencies: the nine owed edits to Approved GDDs are unmade, so several still read "not designed / provisional". Not applied; make them in one pass before `/consistency-check`.
- [RECOMMENDED] Rule 15, Worked day: with no shop at MVP the top-up is the only food (about 56% of a day Stoned), which caps Pillar 1 progression. Applied by owner decision: stated as the MVP ceiling, `fridge_topup_each` 3 named as the first lever (Open Question 11).
- [RECOMMENDED] Open Question 1: the starting Cooler snack. Applied by owner decision: 2 Cheese Puffs (rule 16, AC-21); the brief's starting kit and Inventory's new-record contents are owed.
- [NICE] Formula 1 / feedback bullet: heavy gear above the cap is about 30% cheaper per usable chill point, not threefold. Applied as a sentence; Open Question 6 owns the decision.
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 9257fe3784d3803ca2c7280d2925b13c3b06770c
Reviewed-Content-Hash: design/registry/entities.yaml cd744b3b22eae6f37ec822ffb17055855cde5c67
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md b0ff169d35a4a6801f73e9ac3de75c2bf13e1d95
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/inventory-storage.md 621ed06c9d1bb7bdc01733e9687d26ff49df3ccb
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/casting-tangle.md 98b86acd865cdda5d0a3a55333b4725b92c22725
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 3
Summary: Both blockers of the first review are resolved (a `drink` is dropped from the frame the handover begins, so a blackout wake and the handover never overlap; food `munchies` is stored as a positive amount and a negative one refuses to load). Every registry value, the Formula 1 table, the Worked day, AC-2, AC-19, AC-20, AC-28 and AC-29 reproduce in a simulation, and the claims about nine sibling GDDs hold. Two small text fixes were applied after approval and are not re-reviewed; the hashes below are of the document with those fixes.
Prior verdict resolved: Yes — NEEDS REVISION on 2026-11-22, both blockers resolved
Findings:
- [RECOMMENDED] States and Transitions, rule 6: the overnight can take Munchies to 100 (95 + 12) while the table said "Any → the same: only the numbers move" and listed no overnight trigger for Maxed. Applied after approval: the overnight is a Munchies to Maxed trigger and raises no event, like a load; the HUD reads the state. New edge case added.
- [RECOMMENDED] Edge Cases (the overnight and the top-up): "`day_started` arrives while ... mid-blackout" implied a case that rule 12, the handover edge cases and AC-18 say cannot exist. Applied after approval: the clause is dropped and the non-overlap is stated.
- [RECOMMENDED] Dependencies: the nine owed edits to Approved GDDs are still unmade (Settings & Input `eat` row, Inventory `first_food` and `top_up_home`, Gear sign and OQ6, Chill, Casting, Day-Night `wake_in_bed`, Player Controller, Save/Load, Retro Rendering). Not applied; make them in one pass before `/consistency-check`.
- [NICE] Worked day: "about 12 Medium foods after the first bar" ignores the free top-up (about 8 with it); say which is meant.
- [NICE] Visual/Audio: returning to Hunger from a non-Maxed Munchies bar raises no named signal (`munchies_cleared` is for Maxed); the relief chime has to be derived from `ate` and the phase.
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 3a29182f5c711e9bf524d39e34fb96d85f26c921
Reviewed-Content-Hash: design/registry/entities.yaml cd744b3b22eae6f37ec822ffb17055855cde5c67
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md b0ff169d35a4a6801f73e9ac3de75c2bf13e1d95
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/inventory-storage.md 621ed06c9d1bb7bdc01733e9687d26ff49df3ccb
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/casting-tangle.md 98b86acd865cdda5d0a3a55333b4725b92c22725
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
