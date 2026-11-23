# Review Log — Casting & Tangle

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 11
Summary: Every registry value restated in the GDD matches the registry and the owning GDDs, and every worked example was re-derived (14 / 15.15 / 16.875 / 28.75 / 29.9 m, 29.9 + 2 ≤ 32, the press table, 2.85 s, the 13° view angle, the 3.1 and 2.3 px bobber widths). The design delivers Pillar 2 (a tangle cannot be failed or timed out, a tap is a valid cast, a tangle never spends the YAK LOCK bonus). The defects are in the documentation: rule 7 describes a float-progress mechanism that Formula 5 rejects (they differ at `w` 0.6: 26 presses against 25), and the Formula 3 and AC-8 ray fixture is physically impossible in the kayak.
Prior verdict resolved: First review
Findings:
- [RECOMMENDED] Rule 7, Formula 5: rule 7 adds `w` to a float progress and frees at 15, and cites "Formula 3" (the landing point); Formula 5 fixes an integer `presses_needed`. A float sum of 0.6 frees on press 26, Formula 5 on 25. Reword rule 7 to `presses_needed`, and state that assist presses from a released hold stay counted (Settings & Input Formula 6).
- [RECOMMENDED] Formula 3 example, AC-8: a horizontal part of (0.36, −0.48) has length 0.6 (a 53° pitch, outside the kayak's −40° to +30° and under the stated 0.77 minimum) and contradicts "tilted down 30°" (0.866). The landing (18.4, 8.8) is right after normalising; build the fixture from heading (0.6, −0.8) and a 30° pitch.
- [RECOMMENDED] Formula 2 example, AC-27 vs AC-28: a +50% rod "held to +30%" cannot load, because Formula 4 and AC-28 refuse any item above the cap. Test the clamp through `stat_value` with an injected band and reword the example.
- [RECOMMENDED] Other data values: `line_recover_s` may be 0, which removes its purpose (the last press of one catch starting the next charge). Raise the floor to at least 0.2 s or define 0.
- [RECOMMENDED] UI Requirements, AC-33: the tangle bar is `n × w / tangle_presses_base` but the line frees at `presses_needed`, and the tick count for `w` other than 1 is undefined. Use `n / presses_needed` with `presses_needed` ticks and add an AC at `w` 1.25 (12 ticks).
- [RECOMMENDED] Visual/Audio style constraints, AC-31: the bobber is sized by width only (0.45 m, 3.1 and 2.3 px); at 29.9 m the water is seen at 2.2° grazing, so a half-submerged bobber is about 1.5 px tall at 75°. Specify the visible height above the waterline.
- [RECOMMENDED] AC-31, AC-32: "the pale band is visible" and "differs … by shape alone" are not measurable. Give a pixel-count or contrast threshold.
- [RECOMMENDED] Missing sections (advisory at standard): Player Fantasy and Tuning Knobs. One table of the seven provisional values (`cast_charge_s`, `cast_min_m`, `cast_base_max_m`, `cast_distance_cap`, `tangle_presses_base`, `cast_flight_s`, `line_recover_s`) with safe ranges and what each affects would serve the first Godot playtest.
- [RECOMMENDED] Dependencies (bidirectional): six edits owed to Approved GDDs (Player Controller kayak-only wording and the hold name `casting`; Day, Night & Sleep flag also while Tangled; Retro Rendering and Shade `cast_max_m` 30 → 29.9; Gear per-key `cast_distance` band and the two bases; the systems index) are listed accurately but not applied. Not applied in this review.
- [RECOMMENDED] Dependencies, Cross-References: Gear is labelled Hard yet "not fatal"; the Baitcaster +25% is cited to Gear's ladder tables but comes from `design/catch-n-burn/content-areas-fish-strains.md` (line 462), and Gear has no number for it (Gear Open Question 2).
- [RECOMMENDED] Rule 2, Open Questions: `fish` on foot gives no feedback at all (owner decision, kayak only), so a first-time player on the dock gets no hint. Add an Open Question for HUD & Catch Banner or Main Menu & Intro to supply a one-line hint.
Reviewed-Content-Hash: design/gdd/casting-tangle.md 8335bbd7cf44e03ac54ba5ac4bf694f491f9b360
Reviewed-Content-Hash: design/registry/entities.yaml 636c135ac3b64ba439855885afd3d21b8698a383
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md 5d0c052a3bdeecc5d3e4fad013fb8ec7c3452e9e
Reviewed-Content-Hash: design/gdd/player-controller.md 88f2748753b32401af45e99a02bbcbc9920c0e3d
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md da9749932fea37b319bae969a7a6e381bf632a30
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 39ec5f52299fa895636dd9488950d2be35e697e7
Reviewed-Content-Hash: design/gdd/retro-rendering.md c19357ff198f6a6d3405258ebd9c031d1c6f0f49
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d
