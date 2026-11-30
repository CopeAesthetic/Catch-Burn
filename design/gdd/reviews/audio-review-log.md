# Review Log: Audio

## Review — 2026-11-25 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean mode; no senior verdict)
Blocking items: 2 | Recommended: 9
Summary: Structure is complete (6/6 required at standard, Formulas required for its dB, time and cutoff rules; Player Fantasy and Tuning Knobs advisory, covered by Formulas and Other values), every registry value and every formula example and boundary check out, and all 18 related Approved GDDs carry the owed edits and name Audio. The one real defect was architectural: the cover cues cannot escape a cover duck applied on the Sound effects bus they play on, and AC-1 counted six buses under Master while naming five. Both blockers and all 9 recommended items were revised the same session after the owner's decisions; nice-to-haves left open.
Prior verdict resolved: First review
Owner decisions 2026-11-25: revise now; blocker 1 resolved by two internal buses under Sound effects, SFX world (cover-ducked) and SFX cover (cover cues, never cover-ducked), both at unity under the Sound effects slider; apply all 9 recommended items; record the review and set the index to In Review
Findings:
- [BLOCKING] Rules 1, 2 and 14 / AC-1 / AC-24: cover cues play on Sound effects, which the bus-level cover duck lowers, so the exemption could not be built; resolved by the SFX world / SFX cover internal buses (rules 1, 2, 4, 14; Formula 1 variables; Voice duck overlay; AC-1, AC-21, AC-24)
- [BLOCKING] AC-1 vs rule 1: "exactly six buses sit under Master" named five; resolved (five player buses under Master, six with Master, plus the two internal buses)
- [RECOMMENDED] Overview: "five volume sliders" stale after the Music slider; now six
- [RECOMMENDED] Formula 1: slider_db range "−40 to 0" wrong; Settings Formula 7 gives −80 at slider 1 (−120 at curve 3.0); corrected
- [RECOMMENDED] Rule 10 vs Formula 3: one spot timer per set or per sound was ambiguous (about 5x density); now one per set, uniform pick of an allowed sound, no back-to-back repeat, nothing when none allowed; AC-37 added
- [RECOMMENDED] Rule 4: cue fields lacked loop, game-time and soft-tag flags that rules 19, 21 and Formula 6 need; added
- [RECOMMENDED] Formula 4: a second phase_changed mid-crossfade leaves three beds; equal-power three-bed rule added, AC-16 extended
- [RECOMMENDED] Rule 18 vs Formula 6: "no louder at that moment" promised more than a default-slider peak check; rule reworded, peak-as-proxy note added
- [RECOMMENDED] Edge Cases / rule 16: in co-op a quip part-way through plays on over the overnight's black (Voice is not cover-ducked) and replays after the wake; the quip now fades with the cover; edge case and AC-36 added
- [RECOMMENDED] AC-21: "reach −18 dB" read as absolute; now 18 dB below the slider levels
- [RECOMMENDED] Game Feel: the same-frame sound start had no criterion; AC-38 added
- [NICE-TO-HAVE, open] Rule 7: "over its instance cap does not play" vs "a Critical cue is never refused"; a remote player's FISH ON needs its own cue id to sit at Normal tier
- [NICE-TO-HAVE, open] Formula 5: state that m is linear and that a ramp reverses from the current m when YAK LOCKED ends mid-ramp
- [NICE-TO-HAVE, open] Rule 16: whether the quip_delay_s timer stops in a solo pause
- [NICE-TO-HAVE, open] Settings & Input's conflict buzz should carry the refusal soft tag so Formula 6 checks it
- [NICE-TO-HAVE, open] Game concept Technical Considerations "Audio Needs" predates the soundtrack decision (the brief records it)
Reviewed-Content-Hash: design/gdd/audio.md not stamped (revised after this review; the next run must read it as CHANGED and review it in full)
Reviewed-Content-Hash: design/registry/entities.yaml 3b7e9650d18dad980281d629ff4ab5d9bf2f34e3
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md f340dfcc4d87f8a148614ce9b6d638880d4b803b
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 83b87ca561a2425c5b67704f9ffcaf05bd5ea9de
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 794fda67863601c7283edda239e6bf737aa2ed91
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 8f08a68dc5b49cfb929b05f5cce508d4143dc694
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md d17e25082e34e3b26a8778b369e4c4327a665cdb
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 87c197f08479e0eb7912b950a17662687ed6775b
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 16ac6766d31000220328abad15003a9cafec436f
Reviewed-Content-Hash: design/gdd/bite-timing.md 5d978f5c21217f69a2797e86cfbb6bff03351fb2
Reviewed-Content-Hash: design/gdd/reel-in-needle.md b4135509c67014c2be960f879caa1ca28bc2cdc0
Reviewed-Content-Hash: design/gdd/casting-tangle.md 75a601d4d1af40009091284bbac20ac2b20e86a4
Reviewed-Content-Hash: design/gdd/player-controller.md 40399d14a22d10ecacb9dcf1a3704ae40a137dcc
Reviewed-Content-Hash: design/gdd/interaction.md 6e7a4867bd0f9ee064c2beb40c6fc7e58e69dcf6
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 8a7ffe21d0e8d313dd5e01efee817fc325d36ada
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/save-load.md 13d51bedd1733954a333bf9b2575ae5a4306a229
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md deadbb51b560bb77264d386e232642e68c1f5bd8
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 36c974ba2d40f02e811eeebfa8450be268455fa2

## Review — 2026-11-25 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean mode; no senior verdict)
Blocking items: 0 | Recommended: 3
Summary: Full re-read of the revised document. Both earlier blockers hold as fixed (the SFX world / SFX cover split is consistent across rules 1, 2, 4 and 14, Formula 1, the Voice duck overlay and AC-1, AC-21, AC-24) and all 9 recommended items are in the GDD; every registry value (cover_duck_db, quip_delay_s, cover_fade_s, yak_s, the slider defaults) and every worked example re-derives (Formula 4's three-bed sum stays equal power). The three new findings are precision: two ACs still name the Sound effects bus where the ducks now sit on its internal buses, rule 16 tied the quip's end to the Cover's fade where the HUD hides at the Cutscene / Loading context's start, and the Game paused overlay's trigger read broadly enough to freeze the blackout's snore loop.
Prior verdict resolved: Yes (2 of 2 blockers and 9 of 9 recommended verified, none new blocking)
Owner decisions 2026-11-25: set index row 29 to Approved; record this review; apply all 3 recommended items now (applied after approval, not re-reviewed)
Findings:
- [RECOMMENDED, applied] Acceptance Criteria AC-25 and AC-33: "Sound effects drop 6 dB / is not ducked" read on the Sound effects bus, but the voice duck now sits on SFX world and SFX cover (rule 2); both ACs now name the internal buses
- [RECOMMENDED, applied] Rule 16 / Edge Cases / AC-36: the quip ended "when the HUD hides (a Cover's fade)", but HUD & Catch Banner rule 5 hides the HUD when the Cutscene / Loading context starts, which is a push-off's or climb-out's cutscene start; the quip now fades over cover_fade_s at that start, and AC-36 tests a climb-out and an overnight
- [RECOMMENDED, applied] Rule 19 / States (Game paused overlay): "game time stops in solo" also matched Scene Flow & Loading rule 7's stop for every transition, which would freeze the blackout's snore loop (a game-time loop and a cover cue) behind the black; the trigger is now `game_time_paused` only
- [NICE-TO-HAVE, open] Game Feel says a sound starts "at most 1 frame" after its event; AC-38 requires the same frame
- [NICE-TO-HAVE, open] The slider-sample sub-bullet sits under rule 20 (focus mute); it reads better as its own rule
- [NICE-TO-HAVE, open] The registry's cover_duck_db unit names "the Ambient, Music and Sound effects buses"; it could name SFX world (registry edit, outside this review)
- [NICE-TO-HAVE, open] The 5 nice-to-have items of the first review remain open
Dependency graph: all 18 named GDDs exist and name Audio; Flip Phone & FishMail, Pond & Area Travel and Multiplayer not designed (provisional rows, expected)
Reviewed-Content-Hash: design/gdd/audio.md not stamped (revised after this review: status line and the 3 recommended items; the next run must read it as CHANGED and review it in full)
Reviewed-Content-Hash: design/registry/entities.yaml 3b7e9650d18dad980281d629ff4ab5d9bf2f34e3
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md f340dfcc4d87f8a148614ce9b6d638880d4b803b
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 83b87ca561a2425c5b67704f9ffcaf05bd5ea9de
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 794fda67863601c7283edda239e6bf737aa2ed91
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 8f08a68dc5b49cfb929b05f5cce508d4143dc694
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md d17e25082e34e3b26a8778b369e4c4327a665cdb
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 87c197f08479e0eb7912b950a17662687ed6775b
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 16ac6766d31000220328abad15003a9cafec436f
Reviewed-Content-Hash: design/gdd/bite-timing.md 5d978f5c21217f69a2797e86cfbb6bff03351fb2
Reviewed-Content-Hash: design/gdd/reel-in-needle.md b4135509c67014c2be960f879caa1ca28bc2cdc0
Reviewed-Content-Hash: design/gdd/casting-tangle.md 75a601d4d1af40009091284bbac20ac2b20e86a4
Reviewed-Content-Hash: design/gdd/player-controller.md 40399d14a22d10ecacb9dcf1a3704ae40a137dcc
Reviewed-Content-Hash: design/gdd/interaction.md 6e7a4867bd0f9ee064c2beb40c6fc7e58e69dcf6
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 8a7ffe21d0e8d313dd5e01efee817fc325d36ada
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/save-load.md 13d51bedd1733954a333bf9b2575ae5a4306a229
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md deadbb51b560bb77264d386e232642e68c1f5bd8
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 36c974ba2d40f02e811eeebfa8450be268455fa2
