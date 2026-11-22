# Review Log — Shade Sweet Spots

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 3 | Recommended: 8
Summary: The sun math matches Retro Rendering and the registry (every worked example re-derived: 7.5, 15.2, 21.2 and 38 m, 31.5 and 159.6 m², 0.13 m/s tip drift), and the owner decisions are applied consistently. Three small defects blocked approval: a Player Controller dependency its approved GDD denies, an edge-point test that could not be run reliably in floating point, and two wrong ranges in Formula 1. All 3 blocking and all 8 recommended items were applied the same day with the owner's decisions; the file was not re-reviewed.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Dependencies, Interactions, Quick reference: Shade listed Player Controller as a soft upstream, but Player Controller's "Not a dependency" paragraph says Shade reads nothing from it. Applied (owner chose to drop it from Shade): removed everywhere, scene check now reads the pond's own water outline, index row 7 trimmed
- [BLOCKING] Formula 2, AC-4: an exact-edge test needs float equality after rotation, and "agree to the pixel" had no check. Applied: `edge_epsilon_m` (0.1 mm) added to Formula 2 and the edge case; AC-4 rewritten with points either side of the edge and a rotated pond
- [BLOCKING] Formula 1: "0.07 x h at 80 degrees" is wrong (1/tan 80 = 0.176) and `el` 10-80 contradicts Retro Rendering's 5-20 minimum. Applied: 0.18 x h, 5-80 degrees, 10 to 58 at the defaults
- [RECOMMENDED] Rules 4 and 5: "never jump" against the one-frame cut at night. Applied (owner chose hard cut): stated as deliberate; AC-6 and AC-12 test it
- [RECOMMENDED] Rule 3, Interactions, Visual/Audio: the handoff format to Retro Rendering was unspecified. Applied: raw quads, at most `max_casters`, no per-frame union or clip
- [RECOMMENDED] Rule 1, Open Question 3: dock and shack were casters in one place and undecided in another. Applied (owner's choice): allowed per pond, off by default
- [RECOMMENDED] Edge Cases, rule 3: "caster in the water covers every side" was geometrically wrong, and the water outline had no single source. Applied
- [RECOMMENDED] Formula 3, rule 9, Open Question 4: noon feasibility was unstated. Applied: worked example and per-pond threshold overrides
- [RECOMMENDED] Acceptance Criteria: no tests for the clock stopping, the `max_casters` refusal or the island/shoreline case. Applied: AC-15, AC-16, AC-17; AC-14 states how it is measured
- [RECOMMENDED] UI Requirements: the Weather Report belongs to Flip Phone & FishMail, not Settings & Input. Applied
- [RECOMMENDED] Tuning Knobs missing (advisory at standard). Applied: 8-knob table
- [NICE] Game Feel "for minutes" is a minute or two at 20 m. Applied
- [ADVISORY] Player Fantasy section absent (advisory at standard); Overview and Game Feel carry the intent. Not applied
Note: the file hash below is of the document AS REVIEWED (before the revisions), not the revised file, so the next `/design-review` reads CHANGED and runs in full.
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md b4293988952ed9153f374f33eca9e889702a08e1
Reviewed-Content-Hash: design/registry/entities.yaml e4b43c1a309ecbe627ecdf854f295e6ce904abf1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/retro-rendering.md c19357ff198f6a6d3405258ebd9c031d1c6f0f49
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 1 | Recommended: 1
Summary: Re-review of the revised doc. All 3 prior blockers and 7 of 8 prior recommendations are resolved, and every worked example re-derives exactly against Retro Rendering, Day, Night & Sleep and the registry. One blocker remained: the noon-feasibility fix stopped short. Formula 3 with its default thresholds fails the browser sketch's own pond at every sampled hour when only bank trees cast shade, so the build gate would block a sketch-sized MVP pond. All items were applied the same day with the owner's decisions; the revised file has not been re-reviewed.
Prior verdict resolved: Partly — B1, B2, B3 and 7 of 8 recommended items resolved; the noon-feasibility item was only partly resolved and became this review's blocker
Findings:
- [BLOCKING] Formula 3, rule 9, Open Question 4, AC-10: the defaults (300 m2, 45 m) "assume a pond the size of the sketch's", but the sketch pond (~120 m across, 74 bank trees) fails at every hour (45 m2 and 86 m at 13:30; 65 m at 06:00); even a 17 m tree every 3 m of bank leaves 46 m at noon. Applied (owner chose water casters as standard): rule 9 makes casters standing in the water standard on ponds more than ~60 m across; Formula 3 records the sketch result (9 water casters pass all 30 samples: min 326 m2, farthest 38 m); AC-10 tests both ways; OQ4 rewritten. Script and table: side-session notes, shade-re-review-feasibility.md
- [RECOMMENDED] Rule 3, AC-13: the test reads the water outline while Retro Rendering draws on "the water plane"; nothing tied the two. Applied: the water plane is built from the outline; AC-13 samples the shoreline
- [NICE] AC-12: 20:59 vs 21:30 screenshots cannot show a one-frame cut. Applied: points to AC-6
- [NICE] Formula 1, AC-3: h/cw lower bounds hard-coded while min_caster_m is tunable; upper bounds unchecked. Applied: bounds follow min_caster_m; load check refuses h > 40 m, cw > 15 m
- [NICE] Rule 9, Formula 3: per-pond overrides had no limits. Applied: must stay in the knobs' safe ranges; scene check refuses others (AC-10)
- [ADVISORY] Player Fantasy section absent (advisory at standard). Not applied
Note: the shade-sweet-spots.md hash below is of the document AS REVIEWED (before this review's revisions; rebuilt byte-exact, 37,071 bytes), so the next /design-review reads CHANGED and runs in full.
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md 70216a76ac3c1148814f7f933120809f252c648e
Reviewed-Content-Hash: design/registry/entities.yaml e4b43c1a309ecbe627ecdf854f295e6ce904abf1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/retro-rendering.md c19357ff198f6a6d3405258ebd9c031d1c6f0f49
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: prototypes/catch-n-burn/index.html 19b04d371924d8e6452ba296f503a6af96076746
Reviewed-Content-Hash: prototypes/catch-n-burn/config.js 6ecee4a1cb8835bb57f948994d695c438f8052ba

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 4
Summary: Third review. All earlier blockers (the Player Controller dependency, the edge-point test, Formula 1's ranges, noon feasibility) are verified fixed. The sun elevations, `d` convention, every worked example and the AC-4 pattern re-derive against Retro Rendering Formula 2 and the registry. The sketch pond was rebuilt from the sketch's own seed (74 bank trees, 12,268 m2 of water) and run through the GDD's wedge model: bank trees alone fail all 15 sampled hours (48 m2 at noon, 65 m from shade at 06:00), and bank trees plus nine water casters pass (336-352 m2 minimum, 38-41 m farthest). No registry conflicts. Four recommended items remain open.
Prior verdict resolved: Yes — the noon-feasibility blocker and all earlier items resolved
Findings:
- [RECOMMENDED] Acceptance Criteria (AC-10), Formula 3: the "sketch-pond fixture" cannot be built from the GDD alone (needs seed 20261115, the sketch's shoreR outline, the tree list and the ring's starting angle). Name a fixture file or say it is generated from the sketch.
- [RECOMMENDED] Formula 3 ("The sketch pond, checked"): nine water casters alone give 283.5 m2 at solar noon (9 x 31.5), under the 300 default (288 or 304 re-derived, by ring angle). The pass depends on about 45 m2 from bank trees. State it so the nine are not read as sufficient alone.
- [RECOMMENDED] Rule 7, AC-7: "20:59:50" is ambiguous between game and real time (1 real s = 1 game min at the defaults). Rewrite as "10 game-seconds before night begins".
- [RECOMMENDED] Systems index: effort table row 11 says M; this review's scope signal is L (3 formulas, 7 dependencies, scene-check tool, water-outline contract, renderer handoff).
- [NICE] Formula 3: sample solar noon (p = 0.5) explicitly; at night_start_hour other than 21.0 the 0.5 h steps from 06:00 miss it by up to 15 minutes.
- [NICE] Rule 9, Formula 3: "about 60 m" for needing water casters is generous; with a 45 m limit and noon wedges of at most about 10 m, bank-only shade stops working near 55 m.
- [ADVISORY] Player Fantasy section absent (advisory at standard). Not applied.
- [NICE] Status line still reads "awaiting re-review"; update to Approved with the recommended items (kept unedited so this receipt stays valid).
Note: the shade-sweet-spots.md hash below is of the file as reviewed and as it stands now (no edits made by this review), so a re-run with no changes reads UNCHANGED.
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md da9749932fea37b319bae969a7a6e381bf632a30
Reviewed-Content-Hash: design/registry/entities.yaml e4b43c1a309ecbe627ecdf854f295e6ce904abf1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/retro-rendering.md c19357ff198f6a6d3405258ebd9c031d1c6f0f49
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: prototypes/catch-n-burn/index.html 19b04d371924d8e6452ba296f503a6af96076746
Reviewed-Content-Hash: prototypes/catch-n-burn/config.js 6ecee4a1cb8835bb57f948994d695c438f8052ba
