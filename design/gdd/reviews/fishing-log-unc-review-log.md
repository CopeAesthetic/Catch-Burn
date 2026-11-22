# Review Log — Fishing Log & Unc

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 3 | Recommended: 9
Summary: The record, formulas and most acceptance criteria were sound, but the milestone-event layer contradicted a decided rule (an area's Lost Legends open at its 36, not at 288) and could not keep its own "emitted once" promise across saves. A fixture error (a 1.6 lb Yellow Perch outside its 0.3–1.4 lb range) was found in passing. All blocking and recommended items were applied the same day (owner decisions: the title counts every entry, `log_completed` fires again once per new data total); the revised file awaits a re-review in a fresh session.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Overview, rule 6, rule 12, Formula 2, Dependencies, AC-12: `legends_open` at 288 contradicted the brief ([DECIDED]), the concept (l.131), the systems index and the registry note; Lost Legends now open per area via `area_completed`
- [BLOCKING] Rule 6, edge cases, save section: "emitted once" had no saved state; added a milestone set, `has_reached`, a silent back-fill and a per-total `log_completed`
- [BLOCKING] AC-11 (and AC-3, Formula 4 example): the fixture omitted an event a correct build emits; AC-3 used a 1.6 lb Yellow Perch outside its range
- [RECOMMENDED] Rule 6: event payloads undefined; added payloads
- [RECOMMENDED] Rule 3, Formula 4: trophies on a first catch or below the best were invisible to Cosmetics; added `trophy_landed`
- [RECOMMENDED] Rule 6: `rarity_completed` for the Lost Legend unspecified; limited to the five fish rarities
- [RECOMMENDED] Rule 11: tip condition 2 vague and the tier-to-rarity table not listed as an input; four named conditions and a dependency row
- [RECOMMENDED] Formula 3: second random draw and draw order unspecified; added `v` and a fixed order
- [RECOMMENDED] AC-25, Open Question 4: 10 KB budget likely too small as text (about 22 KB for 320 rows); gate made advisory pending Save/Load's format decision
- [RECOMMENDED] Interactions, Dependencies, Game Feel: stale Day, Night & Sleep status and bookkeeping lines fixed; Day, Night & Sleep still needs to list this system
- [RECOMMENDED] Missing advisory sections: Player Fantasy and Tuning Knobs added
- [RECOMMENDED] Edge cases: a saved previous Ask Unc line the content no longer has, and a debug-landed Lost Legend, added
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 525c249f50f306001aab2ebfd0dd3c398101744e
Reviewed-Content-Hash: design/registry/entities.yaml c8543a2d8bf555408f5df2e700a4dab07853f22b
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 936e1f8cd8f27336aeb3b2e67af7f7b38c631f7a
Reviewed-Content-Hash: design/gdd/save-load.md 7dac510ed9768729fb095716938a8d2378eea3d1
Reviewed-Content-Hash: design/gdd/day-night-sleep.md dfd3ca6f72afe0d25432d7eb1ca7f06a18921a7b
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 1a218db75ccfe8ec87b9840e3e7f567cd484ad1c
Reviewed-Content-Hash: design/gdd/systems-index.md a2d4c9368e3f9ea88b93a74cf234334c476229f1
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 1 | Recommended: 7
Summary: All 3 blockers and 9 recommended items of the first review were confirmed in place; the registry search (30 lines) found no conflicts. One blocker remained: rule 3 and Formula 4 emit `personal_best` for a heavier repeat landing, but the edge case and AC-5 said a second Lost Legend landing emits nothing. Owner decisions: a repeat Lost Legend gets a personal best like any fish; title steps keep their index in the configured list. The blocker and the 6 recommended items inside this GDD, plus the nice-to-haves, were applied the same day; Day, Night & Sleep listing this system is still open (another GDD). Awaiting a third review.
Prior verdict resolved: Yes (all 12 first-review items verified)
Findings:
- [BLOCKING] Edge Cases, AC-5: a repeat Lost Legend landing contradicted rule 3 and Formula 4 on `personal_best`; now emitted if heavier, AC-5 covers both weights
- [RECOMMENDED] Formula 2, Edge Cases, Tuning Knobs, AC-11, AC-14: dropped thresholds renumbered the steps, so a saved step changed meaning when the data grew; steps now keep their configured index (`all` is always step 7), skipped "at or above" the total
- [RECOMMENDED] States and Transitions: "counts change only inside Logged" contradicted `sold` on an unlogged row (AC-6); Complete → In progress on a data update added
- [RECOMMENDED] Edge Cases, event order, AC-28: load-time catch-up for the title and entry-triggered stories (silent); `story_unlocked` added to the fixed order
- [RECOMMENDED] Rule 11, Interactions, Dependencies, OQ2: the `night` tip read Day, Night & Sleep directly; `is_night` now arrives in the phone's request
- [RECOMMENDED] Interactions (Deliveries): `item_received` "first time only" contradicted rule 10 and AC-17; Deliveries reports every arrival, the log keeps the first
- [RECOMMENDED] AC-9: a pond with no Epic cannot pass Fish Database rule 1; the AC now uses a stub data source
- [RECOMMENDED] Dependencies (bidirectional): Day, Night & Sleep still does not list this system; not edited here (another GDD)
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md da3ec41ba1411187532622e32537dffb81d6944b
Reviewed-Content-Hash: design/registry/entities.yaml 2e49e30d20f9fa1ee1b4b6306137b4e50bd66117
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/day-night-sleep.md dfd3ca6f72afe0d25432d7eb1ca7f06a18921a7b
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c3868fbabd95aaf7ae6ad77012e4cfe1839bb767
Reviewed-Content-Hash: design/gdd/systems-index.md ec79e843941a75f54012627532c7727bf4349f65
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 6
Summary: All 8 second-review items were confirmed: the blocker and the 6 recommended items in this GDD were in place, and Day, Night & Sleep now lists this system (its l.254, added the same day by another session). A full read found no blockers, and the registry search (52 lines) found no conflicts. The remaining items sat at the edges with Strains & Unlock Chain (designed the same day) and with data updates. Owner decisions: Ask Unc reads `highest_unlocked_tier`, and milestones back-fill silently on every load. All recommended items and both nice-to-haves were applied after approval and not re-reviewed. Hashes below were stamped after those edits.
Prior verdict resolved: Yes (blocker and all 7 recommended items verified)
Findings:
- [RECOMMENDED] Interactions, Dependencies: the Strains rows were stale ("not designed", counts and `rarity_completed` only); they now list Strains's contract (`has_reached`, a Lost Legend's `entry_logged`, `is_logged`, per-pond any-logged)
- [RECOMMENDED] Rule 11: "their strain tier there" was ambiguous (Strains asks this doc to confirm); it is now `highest_unlocked_tier(player, pond)` (owner decision)
- [RECOMMENDED] Rule 6, Edge Cases, AC-22: the silent milestone back-fill ran only for saves without a milestone set, so a data update that completes a scope without a landing could strand a pond or area; it now runs on every load (owner decision)
- [RECOMMENDED] Rule 9, AC-16: `title_raised` when the live step climbs back to an already-reached step was unspecified; it now fires only when the shown step rises
- [RECOMMENDED] Rule 10: a strain story's trigger didn't say what happens with concentrate (Strains rule 2); it now triggers on either form
- [RECOMMENDED] Dependencies (bidirectional): Day, Night & Sleep had not listed this system; resolved in that GDD during this review
- [NICE-TO-HAVE] Rule 6: milestone keys now use Fish Database ids with lowercase rarity ids, matching Strains; rule 11, Formula 3, AC-20: the previous Ask Unc line is now saved by its id
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
Reviewed-Content-Hash: design/registry/entities.yaml 4bd68b73b4331a790044617f2c2617ef8ecbad59
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 81e35ff724531a7f191264cac77a595c8e97ac86
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d
Reviewed-Content-Hash: design/gdd/systems-index.md d288d225b412d7b6b110879f1f748d3a23f17c15
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f
