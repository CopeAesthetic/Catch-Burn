# Review Log: Main Menu & Intro

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; no senior verdict)
Blocking items: 1 | Recommended: 8
Summary: Structure is complete (5/5 required sections), every cited upstream rule and registry value checks out, the formula arithmetic is correct at its boundaries, and the dependencies are bidirectional. One blocker: the notice line (rule 4) has no consistent home or clearing rule across the title and the two slot lists. The rest is tightening: a "slot" terminology collision, two under-defined data files, and a few unhandled edge cases. All nine items were revised the same day with the owner's decisions (the notice strip on the title and both lists; code entry on the menu's Join screen). The target doc is not stamped below because it changed after review, so the next run does a full re-review.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rule 4 / rules 13 and 15 / Edge Cases / AC-14: notices posted from inside the slot lists contradict "clears when a screen opens" and the title-only notice line. Fixed: one strip on the title and both lists, clearing and ordering rules defined.
- [RECOMMENDED] Detailed Design rule 9 / AC-8 / Dependencies: "slot 1's wake point" collides with save slots. Fixed: "player slot 1's wake point".
- [RECOMMENDED] Detailed Design rule 16: the shared Help data file is claimed but undefined. Fixed: minimal schema (tip id + `tr()` key; bindings never stored).
- [RECOMMENDED] Detailed Design rule 10 / Formulas: the intro data file's fields and the content check's home are undefined. Fixed: global vs per-card fields; the check runs in CI and at Start.
- [RECOMMENDED] Detailed Design rule 2 / AC-2: a Damaged or newer-version slot's effect on showing Repack is unspecified. Fixed: it counts as used; AC-2 gains the Damaged-only case.
- [RECOMMENDED] Detailed Design rules 6 and 13: highlight rules lack a tie-break for unreadable save times. Fixed: unreadable counts as oldest, ties to the lower slot.
- [RECOMMENDED] Detailed Design rule 21: the highlight on Repack contradicts rule 2 when Repack is hidden. Fixed: falls back to New Sesh.
- [RECOMMENDED] Acceptance Criteria AC-5: "same light 60 s apart" is not assertable on frames. Fixed: assert the light's values; keep the capture as evidence.
- [RECOMMENDED] Detailed Design rule 19 / Open Question 7: the brief puts code entry in the phone's Jordan page. Fixed: a code-entry screen on the menu (brief's First minute note added).
- [NICE] Open Question 5 gains the intro reading-time scale; Formula 1's "slow end" wording corrected.
Reviewed-Content-Hash: design/registry/entities.yaml fdc833bad022153b17b71665d8080f25d7260eca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 15ad31ac0cf539718805c1e83369b54a9ab162d8
Reviewed-Content-Hash: design/gdd/save-load.md 102650ba04aca9b5f35f3c7961303f4c4892b98e
Reviewed-Content-Hash: design/gdd/settings-input.md 1fc536728cc7d97dc8f77e9745d655b2f2909b29
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f6f324f80b6233c1692a00a0dd61c20949cd24f7
Reviewed-Content-Hash: design/gdd/player-controller.md a263c72b171de397eecffe3efcdb5acbeb629ed2
Reviewed-Content-Hash: design/gdd/retro-rendering.md 44c5cccba727f9e17b0304a26e24bbeeb1b58e33
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md d4fef87aa794b82711e4e37553b3264064126d83
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; no senior verdict)
Blocking items: 1 | Recommended: 7
Summary: Re-review after the first review's nine fixes, all of which landed (the rule 4 notice strip is now coherent). Structure is complete (5/5 required sections), the registry sweep found no conflicts, the formula arithmetic checks at its boundaries and every cited upstream rule holds. One blocker: an over-length caption behaved two ways (Formula 1 and AC-12 played it clamped, rule 10 and Edge Cases refused the whole intro). The recommended items were data-loss and failure edges (an empty slot overwritten silently, a notice cap that could swallow feedback, a half-failed Delete, no failure path for Start's own set-up) plus skip and AC gaps. All eight were revised the same day with the owner's decisions (CI refuses and counts English text; the runtime clamps, logs and still plays the intro). The target doc is not stamped below because it changed after review, so the next run does a full re-review.
Prior verdict resolved: Yes (first review's blocker and 8 recommended items all fixed; the items below are new)
Findings:
- [BLOCKING] Formula 1 / AC-12 vs rule 10 / Edge Cases: a caption over `words_max` was both clamped-and-played and a failed check meaning no intro. Fixed: CI refuses it on the English text; at Start only the structural check (3 to 10 cards) runs and a long caption is clamped to `card_max_s` with an error logged.
- [RECOMMENDED] Detailed Design rules 6 and 7 / Edge Cases: no pick-time re-read, so a save appearing in an "empty" slot could be replaced silently. Fixed: the pick re-reads the slot and shows the Replace dialog; the all-empty skip re-checks on accept. AC-29.
- [RECOMMENDED] Detailed Design rule 4 / Edge Cases: the two-line cap could drop the player's own-action notice. Fixed: such a notice replaces the previous own notice or the lowest external line.
- [RECOMMENDED] Detailed Design rule 15 / Edge Cases: a part-way Delete failure was undefined. Fixed: backup removed first; either failure posts "Couldn't delete that save."; AC-27.
- [RECOMMENDED] Detailed Design rule 9 / Edge Cases: no failure path if Start's new-game set-up or placement fails. Fixed: reported to Scene Flow, menu returns with the "Couldn't load" message. AC-30.
- [RECOMMENDED] Detailed Design rules 8 and 12: skip availability at the edges. Fixed: the prompt and live `interact` only while the cards play; none with no intro. AC-31.
- [RECOMMENDED] Acceptance Criteria: AC-3, 4, 5, 11 and 28 loose; own-notice, hover-vs-focus, Start back-out checks missing. Fixed.
- [RECOMMENDED] States and Transitions: no Join state; Boot's input unspecified. Fixed.
- [NICE] Tag intro cards (backstory or mechanic) so the content check can require all four mechanics beats; a Tuning Knobs table and a Player Fantasy line; Gear & Item Database does not mention this system (indirect, soft); register `sun_elev_min_deg` if others cite it. Not taken up.
Reviewed-Content-Hash: design/registry/entities.yaml fdc833bad022153b17b71665d8080f25d7260eca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 15ad31ac0cf539718805c1e83369b54a9ab162d8
Reviewed-Content-Hash: design/gdd/save-load.md 102650ba04aca9b5f35f3c7961303f4c4892b98e
Reviewed-Content-Hash: design/gdd/settings-input.md 1fc536728cc7d97dc8f77e9745d655b2f2909b29
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f6f324f80b6233c1692a00a0dd61c20949cd24f7
Reviewed-Content-Hash: design/gdd/player-controller.md a263c72b171de397eecffe3efcdb5acbeb629ed2
Reviewed-Content-Hash: design/gdd/retro-rendering.md 44c5cccba727f9e17b0304a26e24bbeeb1b58e33
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md d4fef87aa794b82711e4e37553b3264064126d83
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; no senior verdict)
Blocking items: 1 | Recommended: 6
Summary: Third review, after the second review's eight fixes (all landed). Structure is complete (5/5 required sections), the registry sweep found no conflicts, the formula arithmetic checks at its boundaries and every cited upstream rule holds. One blocker: Formula 1's `words` had no runtime source, because rule 10 said the runtime never counts words while the formula and the over-length clamp need the count. The recommended items were Boot's undefined owner, the pinned hour sitting on the `phase` Night boundary, an unlisted Scene Flow wording edit, a misplaced failure in an edge case, test gaps and the card picture aspect. All seven were revised the same day with the owner's decisions (CI bakes `words` into each card; cards are 16:9 with Plate bars). The target doc is not stamped below because it changed after review, so the next run does a full re-review.
Prior verdict resolved: Yes (second review's blocker and 7 recommended items all fixed; the items below are new)
Findings:
- [BLOCKING] Formula 1 / Detailed Design rule 10 / Edge Cases: `words` was "calculated from the data file" but the file held no count and the runtime "never counts words", yet the clamp and error need one. Fixed: CI writes `words` per card (English), refuses a stale one; the runtime reads it; the structural check at Start requires it. AC-32.
- [RECOMMENDED] Detailed Design rule 1 / Edge Cases / AC-23: Boot is not a Scene Flow transition and "the menu scene fails to load" was ambiguous. Fixed: the menu scene is the main scene; the diorama is what can fail.
- [RECOMMENDED] Detailed Design rule 5 / Formula 3 / AC-5: the pin sits where `phase` turns Night and the Sunset key holds only because `w_night` is 0. Fixed: the diorama reads the weights, never `phase`; AC-5 asserts `w_night` 0 and a non-moon sun direction.
- [RECOMMENDED] Detailed Design rule 12 / Dependencies: the intro narrows Scene Flow rule 8 (no skip in the fade from the menu) without an owed edit. Fixed: owed edit 9, proposed, not made.
- [RECOMMENDED] Edge Cases (new-game set-up failure) / AC-30: the failure is found in Hold, after the intro. Fixed: wording and AC.
- [RECOMMENDED] Acceptance Criteria: no tests for the unreadable-save-time highlight, the UI-scale scroll, and AC-11's 0.59 s was not on a frame edge. Fixed: AC-6, AC-14, AC-11, AC-33.
- [RECOMMENDED] Visual/Audio Requirements: card picture aspect across 4:3 to 21:9 windows unspecified. Fixed: 480×270 cards, scaled whole, Plate bars; AC-34.
- [NICE] Repack pick does not re-read the slot as New Sesh's does (a doomed load costs a loading screen); no diorama budget stated; Player Fantasy and Tuning Knobs sections (advisory at standard); Gear & Item Database does not mention this system. Not taken up.
Reviewed-Content-Hash: design/registry/entities.yaml fdc833bad022153b17b71665d8080f25d7260eca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 15ad31ac0cf539718805c1e83369b54a9ab162d8
Reviewed-Content-Hash: design/gdd/save-load.md 102650ba04aca9b5f35f3c7961303f4c4892b98e
Reviewed-Content-Hash: design/gdd/settings-input.md 1fc536728cc7d97dc8f77e9745d655b2f2909b29
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f6f324f80b6233c1692a00a0dd61c20949cd24f7
Reviewed-Content-Hash: design/gdd/player-controller.md a263c72b171de397eecffe3efcdb5acbeb629ed2
Reviewed-Content-Hash: design/gdd/retro-rendering.md 44c5cccba727f9e17b0304a26e24bbeeb1b58e33
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md d4fef87aa794b82711e4e37553b3264064126d83
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; no senior verdict)
Blocking items: 1 | Recommended: 8
Summary: Fourth review, after the third review's seven fixes (all landed). Structure is complete (5/5 required sections), the registry sweep found no conflicts, the formula arithmetic checks and every cited upstream rule holds. One blocker: rule 10 had the CI content check both write each card's `words` and refuse a stale one, and AC-32 asked CI to refuse a check that was never run. The recommended items were an undefined pre-menu input context at Boot, the in-memory new game after a failed Start, a float off-by-one in `words_max`, an unassertable "west", a one-way Gear dependency and AC and cross-document wording gaps. All were revised the same day (an author tool bakes `words`; CI runs the same check verify-only). The target doc is not stamped below because it changed after review, so the next run does a full re-review.
Prior verdict resolved: Yes (third review's blocker and 6 recommended items all fixed; the items below are new)
Findings:
- [BLOCKING] Detailed Design rule 10 / Formula 1 / AC-32: CI both wrote and refused `words`. Fixed: the content tool bakes (`--write`); CI is verify-only; AC-32 reworded.
- [RECOMMENDED] Detailed Design rule 1 / States / AC-1 / Settings & Input: no input context before Main Menu at Boot. Fixed: Cutscene / Loading with nothing live; owed edit 10 (Settings & Input row), proposed, not made.
- [RECOMMENDED] Detailed Design rule 9 / Edge Cases / AC-30: a failed Start did not say the in-memory new game is discarded. Fixed.
- [RECOMMENDED] Formula 1 / AC-12: `words_max` floors a float and is off by one at exact multiples (273 tuning combinations). Fixed: whole milliseconds; AC-12 case.
- [RECOMMENDED] Formula 3 / AC-5: "in the west" fails on a rotated pond. Fixed: azimuth `270° + pond_north_deg`.
- [RECOMMENDED] Dependencies: Gear & Item Database row not bidirectional. Fixed: row dropped, with a note.
- [RECOMMENDED] Detailed Design rule 10 / AC-32: word counting lived only in an AC; the Start check tested presence only. Fixed.
- [RECOMMENDED] Acceptance Criteria: no tips-list, missing-picture or screenshot-set criteria. Fixed: AC-17, AC-35, AC-36.
- [RECOMMENDED] Dependencies (owed edits 11 and 12): Save/Load's stale "first launch shows only New Sesh" and the index effort S (reads M). Proposed, not made.
- [NICE] Formula 2's range is at default knobs (6.0 to 124.5 s at the extremes); the intro's host scene is unspecified; the highlight after Delete or dialog Cancel is unspecified; Repack's pick does not re-read the slot; Player Fantasy and Tuning Knobs (advisory); card tags; register `sun_elev_min_deg`. Not taken up.
Reviewed-Content-Hash: design/registry/entities.yaml fdc833bad022153b17b71665d8080f25d7260eca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 15ad31ac0cf539718805c1e83369b54a9ab162d8
Reviewed-Content-Hash: design/gdd/save-load.md 102650ba04aca9b5f35f3c7961303f4c4892b98e
Reviewed-Content-Hash: design/gdd/settings-input.md 1fc536728cc7d97dc8f77e9745d655b2f2909b29
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f6f324f80b6233c1692a00a0dd61c20949cd24f7
Reviewed-Content-Hash: design/gdd/player-controller.md a263c72b171de397eecffe3efcdb5acbeb629ed2
Reviewed-Content-Hash: design/gdd/retro-rendering.md 44c5cccba727f9e17b0304a26e24bbeeb1b58e33
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md d4fef87aa794b82711e4e37553b3264064126d83
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-24 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; no senior verdict)
Blocking items: 0 | Recommended: 5
Summary: Fifth review, after the fourth review's blocker and eight recommended items (all landed and verified in the text: the bake and verify split, the Boot context, discarding the in-memory new game, whole-millisecond `words_max`, the azimuth, the dropped Gear row, AC-17, 35 and 36). Structure is complete (5/5 required sections), the 134-name registry sweep found no conflicts, the formula arithmetic holds at its boundaries, and every cited upstream rule (Scene Flow, Save/Load, Settings & Input, Day, Night & Sleep, Player Controller, Retro Rendering) checks out against its source. No blockers. The recommended items are range labelling, one AC's setup, the mouse-only skip, Delete's AC coverage and four unmade owed edits.
Prior verdict resolved: Yes (fourth review's blocker and 8 recommended items all fixed; the items below are new or carried)
Findings:
- [RECOMMENDED] Formulas 1 and 2 / registry `intro_length`: `card_s` 3.0 to 8.0 and the intro's 9.0 to 84.5 s are default-knob values; the knob ranges allow 2.0 to 12.0 s a card and 6.0 to 124.5 s overall. Label them "at defaults" or give the extremes (registry `output_range`, Scene Flow's `cutscene_s`).
- [RECOMMENDED] Acceptance Criteria AC-36: the first-launch title cannot be captured from "a build with one used slot". Split it into a no-save build and a one-save build.
- [RECOMMENDED] UI Requirements / Detailed Design rule 12: "every screen works by mouse alone", but the skip needs `interact` (E or A by default, no mouse binding, cursor hidden). Exempt the intro or give it a click-hold path (owner decision).
- [RECOMMENDED] Acceptance Criteria AC-16 / rule 15: no AC asserts the Delete dialog's wording (including the damaged variant) or Cancel's highlight; where the highlight lands after Delete or Cancel is unspecified.
- [RECOMMENDED] Dependencies (owed edits 9 to 12): still unmade. Scene Flow rule 8 wording, a Settings & Input Launch row, Save/Load's stale "first launch shows only New Sesh" (`save-load.md` line 229) and the index effort S to M. Make them before Vertical Slice stories cite those documents.
- [NICE] Focus path to the settings icon and wrap at the list ends (UX spec); Repack's pick does not re-read the slot; window focus loss during the intro; the intro's host scene; the runtime trusts the baked `words` (CI is the guard); register `sun_elev_min_deg`; Player Fantasy and Tuning Knobs (advisory at `standard`).
Reviewed-Content-Hash: design/gdd/main-menu-intro.md dcede4ce7cb187349619c2bcee195f662e70051f
Reviewed-Content-Hash: design/registry/entities.yaml fdc833bad022153b17b71665d8080f25d7260eca
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 15ad31ac0cf539718805c1e83369b54a9ab162d8
Reviewed-Content-Hash: design/gdd/save-load.md 102650ba04aca9b5f35f3c7961303f4c4892b98e
Reviewed-Content-Hash: design/gdd/settings-input.md 1fc536728cc7d97dc8f77e9745d655b2f2909b29
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f6f324f80b6233c1692a00a0dd61c20949cd24f7
Reviewed-Content-Hash: design/gdd/player-controller.md a263c72b171de397eecffe3efcdb5acbeb629ed2
Reviewed-Content-Hash: design/gdd/retro-rendering.md 44c5cccba727f9e17b0304a26e24bbeeb1b58e33
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md d4fef87aa794b82711e4e37553b3264064126d83
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
