# Review Log — Bite Timing

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 2 | Recommended: 3
Summary: The design is coherent: shade pays for reading the water, a miss costs one cast, and nothing here can raise a rarity (Pillars 1 and 2). All 9 registry constants and 3 formulas match the registry, the cited rules in Casting, Shade, Day/Night and Chill are accurate, and the owed edits in Gear, Chill and Day/Night are present. Two small contradictions block approval: the floor threshold in Formula 2 is stated as 0.9 s but is 1.2 s, and Formula 3 claims the window is never below the base while allowing any `Σflat`.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formulas (Formula 2 output range) and Edge Cases (timing): the 0.6 s floor is touched by any mean under 1.2 s (lowest draw is mean/2), not 0.9 s. Gear's own 1.19 s example touches it, so "only the strongest shade gear" is false. Fix the number, reword, add an AC-15 boundary at 1.2 s.
- [BLOCKING] Formulas (Formula 3): `Σflat` range "any" contradicts "never below the base, so gear only ever helps". Gear allows negative flats in general (its data rule 10 bounds only the top). State `Σflat >= 0` for this key with a Gear load check, or drop the claim.
- [RECOMMENDED] Detailed Design rules 2 and 7, Edge Cases: say whether the wait draw and the catch dice are one random stream or two. One stream lets a wait draw shift every player's catch sequence and makes AC-13 hold only with a fake Fish Database. Two streams recommended.
- [RECOMMENDED] Detailed Design rule 11, Edge Cases (degenerate strategies): a player who reads the bonus fish's rarity from the Needle can let it go to reroll for the Legendary at the cost of one cast, which turns `yak_legendary_share` into a choice. Owner call: accept and state it, or add a contract for the Needle GDD.
- [RECOMMENDED] Acceptance Criteria: no AC for the press in the window's closing step, same-step `line_lost` at wait 0, Hold-mode presses, Lost Legend plus YAK precedence, phone open during the window, release-build Fish Database refusal, two-player same-step order, or co-op independence. AC-22 has no pass/fail threshold.
- [NICE] Tables at lines 112 and 129 use `|` inside cells (`landed | lost`), which splits the columns when rendered.
- [NICE] Open Question 7: the Chill half of the owed edit is already made (Chill rule 11); narrow it to Lost Legends.
- [NICE] The doc's `gap` / "3 s shade gap" collides in name with the registry's `shade_gap` (Retro Rendering's contrast ratio).
- [NICE] Several "Hard" dependencies have "Without it" cells describing graceful fallbacks; define "Hard" or relabel. A short Tuning Knobs table (advisory at standard) would put the 12 data values in one place.
Reviewed-Content-Hash: design/gdd/bite-timing.md bc9f807c53c1d9d313a79a6a746a34991ac30e09
Reviewed-Content-Hash: design/registry/entities.yaml 9c1350fe5811b76332f61a7f76a3e5ac9a601d8d
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/casting-tangle.md 751c420db0a9b4a115b01f7e28652bfbd69f507a
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md 47e19ac9704f27fd55c57a71867389889e89cbde
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md cda54f8fd69067b1a1abc657cbb6fc8c35f6077d
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 63628dfe8cb5d229c800d4e72734ea5a736be307
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 5673edb9378cfa767da644db0416041e7f9deca0
Reviewed-Content-Hash: design/gdd/gear-item-database.md d3a0e1d92e9a44116b4992e6b03cb09155266fef
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md cf066f64ef754ec1a21079644136dc38980c0b11
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 9c8325fa49c67c53f332beb73a038bf04c90bf44
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
