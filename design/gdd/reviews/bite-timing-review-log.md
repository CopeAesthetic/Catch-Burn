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

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 2 | Recommended: 5
Summary: Both blockers from the first review are fixed (floor at 1.2 s, non-negative summed flats), and the two-streams rule, the accepted reroll decision and the missing ACs (AC-23 to AC-27) are in. All 9 registry constants and 3 formulas match the registry. Two new small contradictions block approval: Formula 3 lacks the clamp that AC-16 tests, and Formula 1's "gap never reaches the open wait" holds only at the starting values, not across the stated data ranges.
Prior verdict resolved: Yes (2 of 2 blocking, 3 of 3 recommended)
Findings:
- [BLOCKING] Formulas (Formula 3): AC-16 expects a negative flat to leave the window at 1.5 s, but the formula is base + min(Σflat, flat_max) and Gear's resolve allows negative flats, so it would give 1.2 s. Add max(base, resolved) to the formula or rule. Output range "1.1–3.0 s" should read 1.0–3.0 s.
- [BLOCKING] Formulas (Formula 1) and AC-17: "gap never reaches 5, so a shaded base wait is never 0" holds only at 5 s / 2 s. Max gap is 1.5 x (open - shade), so open 10 / shade 2 (gap 12), open 5 / shade 0.5 and open 6 / shade 2 all hit the max(0, ...) guard and pin shaded waits to the 0.6 s floor, inside the stated ranges. Add (1 + cap) x (open - shade) < open to the data check and AC-17, or narrow the ranges.
- [RECOMMENDED] Detailed Design rule 8 / Needle contract: the hook-set press is the same fish press the Needle reads; say it is consumed and the Needle reads only later presses.
- [RECOMMENDED] Detailed Design rule 2 / Edge Cases: define order for two line_landed events in one step (wait dice draws); AC-27 covers only FISH ON.
- [RECOMMENDED] Acceptance Criteria / rule 14: no AC for a wait reaching 0 in the same step the clock reaches 24.0.
- [RECOMMENDED] Acceptance Criteria (AC-22): "attentive testers" is undefined; state the protocol.
- [RECOMMENDED] Edge Cases (Fish Database refusal): say whether fish_on is emitted before a release-build refusal ends the catch as hook_missed.
- [NICE] Formula 2: the floor shifts a 1.19 s mean to about 1.19001 s, not 1.1906 s.
- [NICE] Formula 2 "why uniform": reword "j <= mean / 2" to "j < mean" (holds across the 0.8 cap).
- [NICE] The "3 s shade gap" / gap wording still shares a name with the registry's shade_gap (Retro Rendering).
- [NICE] Tuning Knobs table (advisory at standard) would collect the 12 data values.
Reviewed-Content-Hash: design/gdd/bite-timing.md 8e8f315756303618c3c63dcd289322c056f246ac
Reviewed-Content-Hash: design/registry/entities.yaml 0bcf41ebb607ed285c02eb614f8fa70dd08c4c4a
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

## Review — 2026-11-23 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 5
Summary: Both blockers from the second review are fixed (Formula 3 now clamps at the base, and the `bite_shade_base` data range ties the capped gap below the open wait), along with all five recommended items (the consumed hook-set press, same-step landings, the midnight same-step AC, the AC-22 protocol, the refused-request signals). All 9 registry constants and 3 formulas match the registry, every formula boundary re-derives correctly, and the Approved neighbours name this system. What remains is advisory: a cross-file data check with no named owner, a few AC gaps, and a missing transition row.
Prior verdict resolved: Yes (2 of 2 blocking, 5 of 5 recommended)
Findings:
- [RECOMMENDED] Formulas (Formula 1) and AC-17: the `bite_shade_base` range check depends on `sweet_spot_bonus`'s per-key `pct_cap` in Gear's data (Gear allows up to 3). Name which loader runs the check and in what order (Gear AC-34 load order).
- [RECOMMENDED] Acceptance Criteria: no AC for the clock reaching 24:00 during a Biting window, for a flag lapsing while Hooked and then being landed, or for a plain `line_lost` while Waiting (AC-24 covers only the same-step case); AC-22 gives no sample size.
- [RECOMMENDED] States and Transitions: the refused-request path (Waiting to Idle as `hook_missed`, never Biting) is in Edge Cases but not in the transition table.
- [RECOMMENDED] Detailed Design rules 2 and 15: say that a `line_landed` ignored by rule 15 takes no wait draw, so a fixed seed stays reproducible.
- [RECOMMENDED] Dependencies (owed edit 8): Gear's load check refusing a negative `hookset_window` flat is still not made; the seven edits made to Approved GDDs have not been re-reviewed.
- [NICE] The doc's `gap` and "3 s shade gap" wording still shares a name with the registry's `shade_gap` (Retro Rendering); third review to flag it.
- [NICE] Rule 4 says nothing about the wait's length is published, but `line_in_shade` tells the wait's class; reword to "nothing beyond `line_in_shade`".
- [NICE] The `mean_wait` range 0.35–15 s in the Formula 1 variable table holds only at the starting data; label it.
- [NICE] A Tuning Knobs table (advisory at standard) would collect the 12 data values; Player Fantasy is also absent (advisory).
Reviewed-Content-Hash: design/gdd/bite-timing.md 3fac2010b8c42af86b38486946289422835d7a73
Reviewed-Content-Hash: design/registry/entities.yaml f360e40259529c2db0db31f9caa4cdc6f864298b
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
