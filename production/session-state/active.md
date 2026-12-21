# Active Session State — Catch-Burn (setup/studio-template)

<!--
  HOW THIS FILE WORKS. Read this before editing it.

  This file has TWO regions and they are not interchangeable:

    1. The CHECKPOINT region below (STATUS + CHECKPOINT blocks) is the part
       machines read. session-start.sh shows it verbatim in the context, so it is
       BOUNDED BY CONSTRUCTION: keep it under ~25 lines. It is OVERWRITTEN on
       every update, never appended to.

    2. Everything after the closing CHECKPOINT marker is free-form narrative for
       humans and for a returning agent that wants detail. No hook ever injects
       it, so it may grow — but see Rotation below.

  Why the split exists: one append-only file doing both jobs grows without
  bound, and every consumer then reads a different slice of it: the top, the
  bottom, or a block nothing writes. They disagree because there is no contract
  to agree on. With the named regions, every consumer reads the same part.

  ROTATION. When the narrative below grows past ~200 lines, move it to
  `production/session-logs/` and start it fresh:
      bash .claude/scripts/rotate-session-state.sh
  Nothing is lost — and the commit history already records most of what the
  narrative repeats.
-->

<!-- STATUS -->
Epic: all 25 epics have stories
Feature: Pre-alpha build playable (solo, Lil' Puffin' Pond, full day loop)
Task: 2026-12-16 wrote ADR-0009..0015 (Proposed), stories for 18 epics, pre-alpha build + tests
<!-- /STATUS -->

<!-- CHECKPOINT -->
- FULL-GAME AUTONOMOUS BUILD (owner request 2026-12-20, "use all GDDs to create the full game"): plan + run log + owner-question log in production/build-plan-full-game.md. Hourly auto-continue cron REMOVED 2026-12-21 (every item ticked). Done: Phase A complete (A1 Save/Load, A2 Main Menu & Intro, A3 Settings, A4 Audio, A5 Home & Dock Menus, A6 Flip Phone & FishMail, A7 Drunk/beer); B4 content data generated (tools/content/build_content.py). B1 Shop (Jane), B2 Gear, B3 Pond & Area Travel, B4 Content, B5 Lost Legends, B6 Multiplayer (ENet, debug builds) and C1 Cosmetics done. C2 AC sweep DONE 2026-12-21 (report production/qa/ac-sweep-2026-12-21.md). C3 full play-through capture DONE 2026-12-21 (tests/integration/fullgame, 36 checks; evidence production/qa/evidence/fullgame-2026-12-21/). ALL BUILD-PLAN ITEMS TICKED; left: owner questions in the build plan, open items in the C2 report. Committed through B5 as 0e3a0f1 (owner asked 2026-12-21); B6, C1 and C2-so-far are uncommitted. Tests: 307 unit; captures prealpha / vslice / home_menus / flip_phone / shop_jane / gear_flags / travel / lost_legends / coop / cosmetics / fullgame all 0 failures
- Branch: test/adr-0001-acceptance-checks. Stage: Technical Setup -> pre-alpha build exists
- ADRs 0001-0015 all Accepted (0009-0015 accepted 2026-12-16 by the owner as written; their acceptance evidence is owed by each first story; amendment notes added to 0001-0008; GDD OQs closed)
- Stories: all 25 epics; 341 Ready, 10 Blocked on non-ADR reasons (Deck-only ACs, GDD OQs, unbuilt modules, VS scope, ADR-0005 amendment). TR registry 121 entries; control manifest covers ADR-0001..0015
- Pre-alpha: project.godot at root, code in src/, data in data/. Run: Godot --path . ; README + 13 screenshots in production/qa/evidence/prealpha-2026-12-16/
- Tests: gdUnit4 6.2.3 in addons/ (owner-approved), 26/26 pass via commands.test; prealpha_capture.gd 13/13 loop checks pass
- Known departures (README): no disk save, no menu/intro/audio, HUD ahead of ADR-0011, no Drunk/shop/equip, solo only, res:// area paths
- Owner decisions owed: Windows PC (ADR-0001 1b, 2); Mac signing; the 10 blocked stories' own questions
- Owed: /architecture-review of ADR-0009..0015 (coverage verdicts); ADR-0001's 9 TRs never registered
- Git: a92ffc0, cadb995, 978daef pushed to origin (branch test/adr-0001-acceptance-checks); no PR
- Alpha milestone: production/milestones/alpha.md (draft, 2026-12-16; owner put co-op IN alpha; brief's Release path updated to match; target date and [PROPOSED] gates open; uncommitted)
<!-- /CHECKPOINT -->

---

## Notes

### 2026-11-25 - Audio second design review checkpoint (replaced by the technical-setup gate, 2026-11-30)

- Branch: setup/studio-template
- Status 2026-11-25: Audio second design review (lean, standard tier) APPROVED: 0 blocking, 3 recommended (applied after approval, not re-reviewed), 3 new nice-to-have. All 2 blockers + 9 recommended of the first review verified fixed. Index row 29 Approved; tracker 23 started / 22 reviewed / 22 approved
- Files: design/gdd/audio.md (status + 3 fixes), design/gdd/reviews/audio-review-log.md (2nd entry appended; audio.md deliberately NOT stamped), design/gdd/systems-index.md (row 29, approved count, Last Updated, VS tracker text)
- Owner decisions 2026-11-25: set Approved; record the review; apply all 3 recommended now
- Applied: AC-25 + AC-33 name SFX world / SFX cover; rule 16 + edge case + AC-36: quip fades when the Cutscene / Loading context starts (cutscene start for push-off/climb-out, else Cover fade); rule 19 + Game paused overlay: trigger is `game_time_paused` only, not Scene Flow rule 7's transition stop (blackout snore plays on)
- Open (nice-to-have, logged): Game Feel "at most 1 frame" vs AC-38 same frame; slider-sample sub-bullet under rule 20; registry cover_duck_db unit names Sound effects (registry edit); plus the first review's 5
- No registry change; no sibling GDD edited by this review
- Next: Flip Phone & FishMail or Home & Dock Menus (Vertical Slice, /design-system); optional /consistency-check
- Git: NOT committed (audio.md, review log, index; large earlier uncommitted batch)

### 2026-11-24 - Audio Designed checkpoint (replaced by the Audio first design review, 2026-11-25)

- Branch: setup/studio-template
- Status 2026-11-24: Audio GDD complete, Designed (lean, guided, standard tier; CD-GDD-ALIGN skipped). Index row 29 Designed; tracker 23 started / 21 reviewed / 21 approved; Vertical Slice 4/6
- File: design/gdd/audio.md
- Sections: Summary, Overview, Detailed Design (rules 1-21, base states + overlays, Interactions), Formulas (6 + Other values), Edge Cases, Dependencies (9 owed edits, all MADE, not re-reviewed), Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria (AC-1..35), Open Questions (9)
- Owner decisions 2026-11-24: per-area soundtrack slots (8 + intro) on a new Music bus, placeholder tracks swapped in later by file; announcer = TV fishing-show commentator; Formulas defaults and 3 boundary fixes approved (cover -18, voice -6, critical -4, floor -24, xfade 20 s, spot 10-35 s, muffle 700 Hz, headroom 6 dB, pool 32, quip delay 0.6 s)
- Proposed, not asked: Music slider default 60; menu plays no music (OQ9); cover cues exempt from the cover duck; own sounds flat, world sounds 3D; focus mute applies in co-op too
- Owed edits MADE 2026-11-24 (NOT re-reviewed): Settings & Input (Music row, six volumes, Formula 7 text), Scene Flow (OQ10 closed, rows, V/A), Day-Night (OQ10 Audio half, rows, V/A), Main Menu (rows, intro bed on Music bus), HUD (announcer + quip_delay_s, rows), labels in Bite, Casting, Chill, Hunger (+cover cues note), Interaction, Player Controller, Reel-in, Strains; game brief Audio reference (owner-approved); systems index
- Registry: +2 constants (cover_duck_db, quip_delay_s); referenced_by +audio on cover_fade_s, yak_s (137 entries); validate clean
- Engine: modules/audio.md read (4.7 area_mask default 0 -> OQ8 ADR); no ADRs
- Self-check: full read-back of Core Rules + States; 5 fixes (bus count wording, rule 15, rule 18 formula ref, rule 9 ref, Menu/Intro state path)
- Main Menu & Intro: APPROVED at fifth review; its 5 recommended items still open
- Next: /design-review design/gdd/audio.md in a FRESH session; /consistency-check; then Flip Phone & FishMail or Home & Dock Menus (Vertical Slice)
- Git: NOT committed (audio.md new; 15 GDDs, brief, index, registry edited; large earlier uncommitted batch)

### 2026-11-24 — Parallel Main Menu & Intro session's checkpoint (STALE: that session stopped; the owner continued in the other session. Its open items were settled 2026-11-24: Help stays on the menu, Quit added, join is a provisional menu item, New Sesh with every slot empty uses slot 1)

- Branch: setup/studio-template
- Status 2026-11-24: Main Menu & Intro GDD IN DESIGN (lean, guided, standard tier). Skeleton created; no section written yet
- File: design/gdd/main-menu-intro.md
- Sections written: Overview (2026-11-24; specialist not consulted, Lean mode). Next: Section C (Detailed Design) questions; Summary is authored in Phase 5
- Context read: brief First minute and Menus; Save/Load rules 1-4, 8, 11 and UI Requirements; Scene Flow rules 4, 8-10, 13-14 (Start, Repack); Settings & Input rules 18-20 and the Main Menu context; Retro Rendering rule 14 (menu pins Dusk, this GDD chooses the hour); art bible menu mood
- Feasibility: no scripting.md or core.md and no ADRs, so intro playback method and menu scene loading are NOT SOURCEABLE; UI reference read (4.6 dual focus: test mouse and gamepad)
- Open to decide: Weather Report owner (index says this system; brief, Settings & Input and Shade Sweet Spots say the Flip Phone); multiplayer join hook (Alpha, offered only from the menu); a Quit entry (not in the brief); intro skippable or not
- Previous checkpoint (Scene Flow & Loading, Approved 2026-11-24) moved to Notes below
- Git: NOT committed (main-menu-intro.md new; earlier uncommitted batch)

### 2026-11-24 - Scene Flow & Loading checkpoint (replaced by the Main Menu & Intro session)

- Branch: setup/studio-template
- Status 2026-11-23: Scene Flow & Loading GDD complete, Designed (lean, guided, standard tier; CD-GDD-ALIGN skipped). Index row 5 Designed; tracker 21 started / 20 reviewed / 20 approved; Vertical Slice 2/6
- File: design/gdd/scene-flow-loading.md
- Sections: Summary, Overview, Detailed Design (rules 1-16, States and Transitions, Interactions), Formulas (3: transition time, skip progress, fade alpha), Edge Cases, Dependencies (+8 owed edits MADE 2026-11-23, not re-reviewed), Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria (AC-1..28), Open Questions (11, OQ3 closed)
- Owner decisions 2026-11-23: one transition contract (6 Vertical Slice kinds + provisional Travel); push-off, climb-out and intro skippable by holding `interact` 0.6 s (no new action); starting lengths push-off 4.0 s, climb-out 2.5 s, fades 0.4 s, loading screen >= 1.5 s. Proposed, not asked: time stops for the whole transition, old scene freed only after the new one is placed, 60 s watchdog, Start's first save is last act of its Hold (owed edit to Save/Load rule 6)
- Registry: +1 formula (transition_time), +6 constants (cover_fade_s, pushoff_s, climbout_s, skip_hold_s, load_min_s, hold_cap_s), referenced_by on day_length_s (130 entries); validate clean
- Engine: no core.md and no ADRs, so the Godot loading mechanism is NOT SOURCEABLE (Open Question 2); UX flag and asset-spec flag raised
- Owed edits MADE 2026-11-23 (NOT re-reviewed): Settings & Input (context row: interact live, time stopped; 2 Scene Flow rows), Player Controller (rules 15-16, 2 rows, note), Day-Night (rules 2, 8, 9; 2 rows; OQ8, OQ9 pointers), Save/Load (rule 6 first-save exception; 2 rows), Retro Rendering (2 rows, note), Chill (rule 8, Formula 3 text, edge case, AC-11), HUD (Not dependencies line)
- Self-check: scripted structure check (6 required sections present, no placeholders) plus targeted cross-reference fixes; not a full read-back
- Next: /design-review design/gdd/scene-flow-loading.md in a FRESH session; /consistency-check; then Pond & Area Travel or Main Menu & Intro
- Git: NOT committed (scene-flow-loading.md new; 7 GDDs edited; index; registry; earlier uncommitted batch)

### 2026-11-23 — Economy checkpoint (replaced by the Scene Flow & Loading session)

- Branch: setup/studio-template
- Status 2026-11-23: Economy GDD complete, Designed (lean, guided, standard tier; CD-GDD-ALIGN skipped). Index row 20 Designed; tracker 18 started / 17 reviewed / 17 approved; MVP 18/19
- File: design/gdd/economy.md
- Sections: Summary, Overview, Detailed Design (rules 1-15, catch price states, interactions), Formulas (6: full price, quick price + repeat Legendary, Appraise fee, strain price, item price, travel price), Edge Cases, Dependencies (+10 owed edits, MADE), Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria (AC-1..21), Open Questions (6)
- Owner decisions 2026-11-23: price = rarity base x weight (up to +50%) x trophy (x2); Quick Sell = 50% of rarity BASE (also the spoiled price) so Appraise (flat fee by rarity) reveals the weight/trophy premium; repeat Legendary x0.6 a sale, floor x0.4 (D-11); one wallet per player, dropper paid (D-13); starting prices approved: fish 2/5/12/30/80 $, flower 10/18/35/60 $/g, concentrate x3, picture $250, ticket $1,000 base, +25% per area, gear by rarity x kind, food 10 cents per point
- Registry: +5 formulas, +11 constants (123 entries); referenced_by on day_length_s, gram_step_mg, trophy_band; validate clean
- Owed edits MADE 2026-11-23 (NOT re-reviewed): Inventory (appraised flag, 2 rows, OQ1), Fishing Log (row + sold read, OQ6 closed), Day-Night (step 2 + row), Save/Load (row, OQ1 cash), Strains (2 rows, OQ4 answered), Gear (cross-ref row, OQ11), Fish Database (cross-ref row, OQ10 closed), Chill (2 rows, OQ5, OQ6), Hunger (row, OQ3 closed); index D-11, D-13 answered
- Self-check: scripted structure check (6 required sections present, no placeholders); not a full read-back
- Before this: Reel-in Needle APPROVED (3rd review); /consistency-check PASS; 4 stale wordings fixed
- Next: /design-review design/gdd/economy.md in a FRESH session; /consistency-check; then Deliveries & Drop Box (next in design order, #19)
- Git: NOT committed (economy.md new; Needle + review log; index; registry; owed edits in 9+ GDDs; Hunger batch)

### 2026-11-17 — Retro Rendering first-review checkpoint (replaced by the re-review session)

- Task: /design-review of Retro Rendering, 2026-11-17 (lean, guided; fresh session; branch setup/studio-template)
- Verdict: NEEDS REVISION, 1 blocker + 9 recommended, all applied same day; GDD status In Review, re-review pending in a FRESH session
- Blocker: CRT scanlines darkened sRGB-encoded values but Formula 5 counted m=0.92 as linear (real ~0.85) -> Sunrise/Sunset 2.94/2.95 at Brightness 0.8 + CRT on. Owner fix: CRT darkens in linear light (decode, darken, re-encode); worst case back to 3.05/3.12/3.06; scanlines subtler on screen (~12% Deck, ~16% 1080p, cap ~21%)
- Recommended applied: post-pass order now blur > Brightness > vibrance > dither; CRT max(scale,1); h4 range 23.4; Formula 1 integer W_int + scale_x fill (no crop); rule 15 region Lit/Shade Y match NE within 0.005 (art bible "identical gap"); AC-1 opaque-pixel mask; AC-25 4.5:1 label contrast; blur kernel + yak_blur_taps; unbiased Bayer offset; ACs 4, 11, 12, 17, 18, 23 updated
- Registry: sun_direction (+sunrise_hour) and shade_gap (vars f_c, b, m; linear CRT note) revised; validate clean. sunrise_hour / night_start_hour still unregistered (DNS's job)
- Files: design/gdd/retro-rendering.md, design/gdd/reviews/retro-rendering-review-log.md (new; GDD hash deliberately not stamped), systems-index row 6 In Review + tracker 5 reviewed, registry
- Not done (nice-to-have): vibrance hue drift ~6 deg untested; AC-19 "waits on Multiplayer"; Player Fantasy / Tuning Knobs sections; Dependencies' S&I status label
- Still open in GDD: OQ2 (engine prototype + ADR), 4, 6, 7, 8
- Next, in FRESH sessions: /design-review design/gdd/retro-rendering.md (owner's pick); pending re-reviews of settings-input.md and day-night-sleep.md; then /design-system Save/Load (Repack) (6th)
- Gate: Concept -> Systems Design is CONCERNS; stage still Concept
- Git: nothing committed. Uncommitted: retro-rendering.md (+review log), settings-input.md (+log), day-night-sleep.md (+log), art-bible.md, engine-reference rendering.md, systems index, registry, this file

### 2026-11-17 — Retro Rendering design checkpoint (replaced by the review session)

- Task: Retro Rendering GDD, 2026-11-17 (/design-system, guided, lean; branch setup/studio-template)
- Status: Complete, Designed (CD-GDD-ALIGN skipped, lean); NOT yet reviewed
- File: design/gdd/retro-rendering.md
- Sections: Summary, Overview, Detailed Design (rules 1-16, states, interactions), Formulas (8), Edge Cases, Dependencies, Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria (AC-1..31), Open Questions (9)
- Owner decisions 2026-11-17: shade = Shade Sweet Spots' shapes filled with Shade Water under the same light (no engine shadows); 3:1 gap = contrast ratio (Y1+0.05)/(Y2+0.05); 270 lines tall, width follows aspect, nearest fill; sun path owned here (Shade reads it); CRT over whole frame; gap holds at every Brightness and CRT state, so water light >= 0.90 of noon while shade exists
- Key consequence: fog must start past the longest cast (fog_start 32 m vs provisional cast_max 30 m)
- Done: registry +6 (sun_direction, shade_gap, internal_height, shade_gap_min, fog_start_m, max_local_lights; validate clean); index row 6 Designed + soft deps DNS, Casting; tracker counts corrected to 5 started / 4 reviewed / 5 of 19 MVP
- Open items handled 2026-11-17: OQ1 closed (DNS Interactions + Dependencies now publish dawn_end/dusk_start/night_start hours); OQ3 closed (owner: sky keys 10-15% sat; art bible Fog Pale note); OQ5 closed (owner: rule 17 Deck fallback, blur taps then lights); OQ9 closed (NE starting keys in Visual/Audio, worst-case C 3.05); OQ2 narrowed (4.7 docs verified, added to engine-reference rendering.md; Forward+ vertex shading, scaling_3d range, Compositor resolution still need the prototype). Still open: OQ2, 4, 6, 7, 8
- Next: /design-review of retro-rendering.md started in a fresh session 2026-11-17; pending re-reviews of settings-input.md and day-night-sleep.md; then /design-system Save/Load (Repack) (6th)
- Day, Night & Sleep (prev task): reviewed 2026-11-17 NEEDS REVISION, 4 blockers fixed, re-review pending; its registry values still unregistered; HUD, Flip Phone, Player Controller, Chill index rows still lack it
- Gate: Concept -> Systems Design is CONCERNS; stage still Concept
- Git: uncommitted: retro-rendering.md (new), settings-input.md (+review log), day-night-sleep.md (+review log; Retro Rendering interface rows edited), art-bible.md (Fog Pale note), engine-reference rendering.md, systems index, registry, this file

### 2026-11-17 — Day, Night & Sleep checkpoint (moved here by the Retro Rendering session)

- Task: Day, Night & Sleep GDD, 2026-11-17 (branch setup/studio-template)
- Status: Complete, Designed (lean; CD-GDD-ALIGN skipped); NOT yet reviewed
- File: design/gdd/day-night-sleep.md
- Sections: Summary, Overview, Detailed Design (rules 1-10, states, interactions), Formulas (4), Edge Cases, Dependencies, Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria (AC-1..22), Open Questions (8)
- Owner decisions 2026-11-17: co-op everyone sleeps together (shared host clock); two warnings 180 s / 60 s before midnight; bed at any hour; night = no shade + slower bites and begins at the first warning. My picks to confirm: day_length_s 1080, grace 20 s, overnight order spoil>payout>deliveries>new day>wake
- Not done: registry (day_length_s, warn1_lead_s, warn2_lead_s, midnight_grace_s NOT registered); index row 3 still Not Started and tracker not updated (only dependency columns edited); Chill, Retro Rendering, HUD, Flip Phone, Player Controller rows lack Day, Night & Sleep
- Open: beds in shared shack; blackout wake (Hunger GDD); sleep-on-demand resets; Cooler preserving fish; host leaves; day length playtest; where time shows. UX flag: warning banners, co-op wait list, overnight card
- Settings & Input: third /design-review 2026-11-16 NEEDS REVISION, 3 blockers fixed; re-review pending in a fresh session
- Next, in FRESH sessions: /design-review design/gdd/settings-input.md; /design-review design/gdd/day-night-sleep.md; then /design-system Retro Rendering (5th)
- Gate: Concept -> Systems Design is CONCERNS; stage still Concept
- Git: uncommitted: settings-input.md (+review log), day-night-sleep.md (new), systems index, registry (S&I only), this file

### 2026-11-16 — previous checkpoints (kept for history)

- Foundation GDDs closed out + owner decisions (branch setup/studio-template).
  Fish Database and Gear & Item Database both Approved (lean); post-approval
  edits NOT re-reviewed.
- Fish DB edits: Formula 1 missing-rarity term (Chill also lifts rarities with
  unlogged entries; Top Shelf ~22 -> ~18 bites); Formula 5 + knob
  yak_legendary_share 0.5 (0.2-0.8); rule 11 reference check; one-off Lost
  Legends need no tag; AC-33 at 100k; AC-45..49; Pond 1 tags in content file.
- Owner decisions: tags = lure families (bass, panfish, catfish, pike, trout);
  perf 60 fps Steam Deck (project.yaml performance); meters 0-100 points;
  sweet_spot_bonus applies to the 3 s gap; Lost Legends: 3 verified, 3 replaced
  with real records, 2 resized, Abuelo Guavina stays invented.
- Gear: recommended items 1-4 done after approval; OQ 1 closed (stringer
  5/8/12/18, Rope Stringer starter).
- Open: optional fresh re-review of both GDDs; Gear AC-1 needs item numbers;
  integration ACs wait on other docs; Fish log has no 4th-review entry.
- This file previously held two copies of its header and checkpoint (the first
  one malformed); rewritten into one on 2026-11-16 by the Settings & Input
  session.

<!--
  FIELD NOTES

  STATUS block
    Drives the status-line breadcrumb (`Combat System > Melee > Hitboxes`), and
    only at Production / Polish / Release stage. All three fields are optional —
    leave a field blank when it does not apply, and blank all three when there is
    no active focus. Do not delete the markers themselves — `statusline.sh`
    expects them to exist.

  CHECKPOINT block
    The recovery payload. `session-start.sh` shows it when a previous session
    left state, and again after a compaction (SessionStart runs then too).
    It reads THIS region and nothing else, which is what keeps the cost fixed
    no matter how long the narrative gets.

    Keep `Branch` current. This file is not committed, so it stays put when you
    switch branches; session-start.sh compares `Branch` with the branch you are
    on and adds one line when they differ.

    Write it so a cold reader can resume without reading anything else. "Current
    task: fixing the thing" is useless; "Current task: adding wall-jump to
    player_movement.gd" is not.
-->

<!-- CONSISTENCY-CHECK: 2026-11-17 | GDDs checked: 4 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

<!-- CONSISTENCY-CHECK: 2026-11-17 | GDDs checked: 5 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
- Consistency check 2026-11-17 (PASS, 0 conflicts) left registry work for the Retro Rendering session: sun_direction variables lack sunrise_hour and expression hard-codes 6; shade_gap variable names (fog_at_cast_range, brightness, crt_mean_darkening) differ from Formula 5 (f_c, b, m, gap_min, k); night_start_hour (DNS Formula 2, default 21.0, 16.5-22.5) and sunrise_hour (6.0) are shared by DNS and Retro Rendering but unregistered.

<!-- CONSISTENCY-CHECK: 2026-11-17 | GDDs checked: 6 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
- Consistency check 2026-11-17 (6 GDDs incl. save-load.md; PASS, 0 conflicts, 0 stale): registered sunrise_hour (constant 6.0) and night_start_hour (formula) with source day-night-sleep.md (owner OK); registry 30 entries, validate clean.

<!-- CONSISTENCY-CHECK: 2026-11-17 | GDDs checked: 6 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

<!-- CONSISTENCY-CHECK: 2026-11-17 | GDDs checked: 7 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
<!-- CONSISTENCY-CHECK: 2026-11-17 | GDDs checked: 8 | Conflicts found: 0 (1 wrong citation in interaction.md fixed) | Log: docs/consistency-failures.md -->

## Session Extract — /review-all-gdds 2026-11-17
- Verdict: FAIL
- GDDs reviewed: 8 of 8 present
- Phases not run: None (Phase 2 agent resumed once after its turn limit; PC AC-1..23, 26..36 and most Retro Rendering ACs only grep-scanned for 2f)
- Flagged for revision: retro-rendering.md, player-controller.md, day-night-sleep.md (Blocking; set to Needs Revision in systems-index); interaction.md, save-load.md, gear-item-database.md, settings-input.md, fish-database-spawn-tables.md (Warning, statuses unchanged)
- Blocking issues: 2 — C-01 one light profile per scene vs one home scene holding shack + dock; S4 co-op In Bed (waiting) has no body/camera owner
- Recommended next: owner decisions on C-01 and S4, revise the three flagged GDDs, then /design-review design/gdd/interaction.md in a fresh session
- Report: design/gdd/gdd-cross-review-2026-11-17.md
- Follow-up same day: owner decided C-01 (Interior zone) and S4 (Player Controller In Bed state); edits applied to retro-rendering.md, player-controller.md, day-night-sleep.md, interaction.md. Both blockers resolved in text, not yet re-reviewed
- Quick fixes C-03, C-04, C-08, C-10, C-11, C-12, C-13, C-16 applied the same day (8 GDDs + systems index; wording and dependency rows only)

## Session Extract — /review-all-gdds 2026-11-17 (Run 2)
- Verdict: CONCERNS
- GDDs reviewed: 8 of 8 present
- Phases not run: None (Fish DB and Gear consistency re-check by targeted grep only)
- Flagged for revision: player-controller.md, interaction.md, day-night-sleep.md, retro-rendering.md, save-load.md (Warning); gear-item-database.md (Info); index statuses unchanged by owner choice
- Blocking issues: None
- Recommended next: Run 2 quick fixes, then /design-review the three Needs Revision GDDs and interaction.md in fresh sessions
- Report: design/gdd/gdd-cross-review-2026-11-17.md
- Run 2 quick fixes applied the same day (7 files; owner approved Claude's defaults for N-01, D-18, N-02, SA)

## Session Extract — /design-review player-controller (re-approval) 2026-11-22
- Verdict: APPROVED (lean, standard), 0 blockers, 7 recommended + nice-to-haves, all applied with owner approval
- Owner decision: co-op wake point per player slot (slot 1 at the bed, others at their bedside_point; PC rule 17). DNS rule 9 wording still fits; DNS may mention it on its own re-review
- Status line and systems-index row 1 set to Approved; tracker text updated; review log entry written (hash taken after fixes)
- Still open from 2026-11-17: AC-2 tolerance, AC-21 release point, eye height vs capsule, wedged probe distance, OQ 4 FOV label
- Not committed

## Session Extract — /design-review retro-rendering (re-approval) 2026-11-22
- Verdict: APPROVED (lean, standard), 0 blockers, 4 recommended, all applied after approval with owner OK (not re-reviewed)
- Applied: lights belong to one profile and light only its geometry (rule 13, rule 3, AC-3, edge case, Visual/Audio); hiding surface blocks Interaction's cast and sits at the zone boundary (rule 13); AC-32 per-frame profile log + no interior light on the dock wall; owner decision: per-object tint defined now (rule 18, AC-33, Interaction rows) answering Interaction OQ1
- Status line and systems-index row 6 set to Approved; tracker text updated; review log entry written (hash of the reviewed version, before fixes)
- For other GDDs (not edited): Interaction OQ1 can close against rule 18, and its Formula 3 counts tint levels as if encoded while rule 18 blends linear; PC rule 6 "nothing else needs the camera's transform"; registry max_local_lights unit "per scene" → per profile
- Not committed

## Session Extract — /design-review day-night-sleep (re-approval) 2026-11-22
- Verdict: APPROVED (lean, standard), 0 blockers, 17 recommended; 14 applied with owner approval (5 of them as Open Questions 8–12)
- Verified today's cross-review edits: rule 7 In Bed via PC lie_down/get_up, SB exit, D-19 "in bed" line, rule 8 C-07 MVP context, PC Upstream, Interaction Soft both ways, PC Cross-References row
- Applied: PC published state as input for the SB exit + In Bed → Running row; Scene Flow Interactions and Dependencies rows aligned with C-07 and PC's `place`; wake `place` on black with no fade of its own (rule 9, Game Feel); PC in Quick reference; AC-23 for the waiting / "in bed" lines; OQ1 closed by PC rule 17's per-slot wake; Formula 1 example 80 s; Dawn/Dusk blend by whole phase; AC-9 and AC-12 wording
- Status line and systems-index row 3 set to Approved; design-order estimate S → L; tracker text updated; review log entry written (hash after fixes)
- For other GDDs (not edited): PC line 111 readers of its published state should list DNS (SB exit); index rows 11, 25, 26 should list DNS; brief l.135 still [PROPOSED] for night shade/bites and bed at any hour; Settings rule 17 and l.454 list spoilage on game time
- Not committed

## Session Extract — /design-review interaction (third review) 2026-11-22
- Verdict: APPROVED (lean, standard), 0 blockers; all 4 blockers of the second review confirmed fixed; every cited PC, S&I, DNS and RR rule/value matches; registry search clean
- Applied after approval (owner-approved, not re-reviewed): Formula 3 levels recounted in linear light (3.2 at 0.25, 1.3 at 0.1, 5.9 at 0.5; pale objects need a hue-different highlight); AC-19 in `w`; cast mask (own body/kayak excluded, RR rule 13 cast-blocking layer, own solid counts as the interactable); bed never dimmed ("Waiting for [names]" is DNS's HUD line); I&S Hard at MVP; prompt follows UI scale, AC-17 80%/150% at 16:10 and 21:9; new AC-26 (one-step budget); Overview Map owner; Suspended fade wording
- Owner decisions: a player's own kayak only ("Get in", PC answers, always usable); no prompt until a shared object's owner answers (guest waits one round trip)
- Status line and systems-index row 2 + tracker text set to Approved (GDD said In Review, index said Needs Revision)
- For other GDDs (not edited): PC Interactions row should add `query` for the own kayak, PC l.380 still "Designed" with a short interface list; DNS Interactions row l.83 still sends "Waiting for [names]" to Interaction; index row 19 lists Interaction as soft for I&S (Hard at MVP)
- Review log entry: written (APPROVED, receipts stamped after fixes)
- Not committed

## Session Extract — /design-review fishing-log-unc (second review) 2026-11-22
- Verdict: NEEDS REVISION (lean, standard), 1 blocker, 7 recommended; all 12 first-review items verified; registry search clean
- Blocker fixed (owner decision): a repeat Lost Legend landing emits `personal_best` if heavier, like any fish (edge case, AC-5)
- Applied: title steps keep their configured index, thresholds at or above the total skipped not renumbered (Formula 2, AC-11, AC-14, knob note); log Complete → In progress on a data update, `sold` on an unlogged row (States); silent load catch-up for the title and entry stories, `story_unlocked` last in the event order, new AC-28; `is_night` in the phone's Ask Unc request; Deliveries reports every arrival; AC-9 stub data; nice-to-haves (floor(v·|L|), no-next-pond tip, AC-12 WHEN, guest-cap edge case, Formula 3 example, OQ2)
- Status line In Review; index row 16 stays In Review, tracker text updated; review log entry written (hashes after fixes)
- For other GDDs (not edited): Day, Night & Sleep should list Fishing Log & Unc as a soft dependent (`day_number`; `is_night` via the phone); systems index design-order line 158 lists only Fish Database for this system
- Next: third /design-review design/gdd/fishing-log-unc.md in a fresh session
- Not committed
<!-- CONSISTENCY-CHECK: 2026-11-22 | GDDs checked: 10 | Conflicts found: 1 | Log: docs/consistency-failures.md -->

## Session Extract — review follow-ups 2026-11-22 (cross-review session)
- Status since the CHECKPOINT above was written: Interaction (E) is APPROVED at its 3rd review (index row 2); Fishing Log & Unc 2nd review NEEDS REVISION (1 blocker fixed), 3rd review running in session review-flu-3
- Review follow-ups APPLIED (owner asked; wording/dependency rows only, not re-reviewed): PC rule 6 camera readers; PC published-state readers + Day, Night & Sleep; PC Interaction rows ("Get in" query on own kayak; Approved); DNS Interaction row (bed never dimmed; "Waiting for [names]" is the HUD line); DNS lists Fishing Log & Unc (soft); DNS rule 9 per-slot wake point; Settings rule 17 + Dependencies drop spoilage from game time; index rows 11, 19 (Interaction hard for I&S at MVP), 25, 26 + Core-layer Fishing Log line; brief night/bed now [DECIDED]; registry max_local_lights unit per light profile (validate clean)
- Stale, not acted on: Retro Rendering log's note that sunrise_hour/night_start_hour are unregistered (both are registered)
- Not committed

## Session Extract — /design-review fishing-log-unc (third review) 2026-11-22
- Verdict: APPROVED (lean, standard), 0 blockers, 6 recommended; all 8 second-review items verified (DNS l.254 now lists this system); registry search clean (52 lines)
- Applied after approval (owner-approved, not re-reviewed): Strains contract in Interactions/Dependencies (Designed; `has_reached`, a Lost Legend's `entry_logged`, `is_logged`, per-pond any-logged); `title_raised` only when the shown step rises (AC-16); strain story triggers on either form (flower or concentrate); milestone keys use Fish DB ids + lowercase rarity; previous Ask Unc line saved by id
- Owner decisions: Ask Unc reads Strains `highest_unlocked_tier(player, pond)`; milestones back-fill silently on EVERY load (data update can't strand a pond/area; AC-22 extended)
- Status line + index row 16 + tracker text set to Approved; review log entry written (hashes after fixes)
- For other GDDs (not edited): Strains Open Questions / rule 12 can close "which tier Ask Unc wants" (answered: highest_unlocked_tier); Strains rule 7's "data change unlocks silently" now holds via the every-load back-fill; index counters "reviewed 7 / approved 7" look low (8 rows read Approved before this one)
- Not committed

## Session Extract — /design-review strains-unlock-chain (first review) 2026-11-22
- Verdict: APPROVED (lean, standard), 0 blockers, 6 recommended; registry search clean (effective_tier, strains_per_pond, rarity counts); all 4 Fishing Log contract points match (Ask Unc highest_unlocked_tier, silent back-fill vs rule 7/AC-10, lowercase rarity keys, stories on either form)
- Applied after approval (owner-approved, not re-reviewed): rule 7 + Formula 1 the milestone event itself is the unlock; strain_unlocked only on Locked->Unlocked (AC-17); back-fill edge case + AC-10 case; AC-4 names Chill 1-4 + YAK LOCKED; AC-5 stub adds key after emit; Formula 3 boundary; l.111 wording; <pond_id> keys; Tuning Knobs table (debug toggle)
- NOT applied (owner's choice): close OQ1 (Ask Unc answered by Fishing Log rule 11) and OQ6 / stale "on approval" bookkeeping lines (all already done on disk); Fishing Log status at Dependencies still "In Review"
- Owner follow-up, other GDD (not edited): Fishing Log rule 6 should say the milestone key is added BEFORE the event is emitted
- Status line + index row 13 + tracker text set to Approved; index counters reviewed/approved 7 -> 10 (10 rows read Approved); review log created (hashes after fixes)
- Not committed

## 2026-11-22 — Shade Sweet Spots re-review (/design-review, lean)
- Verdict: NEEDS REVISION (1 blocking, 1 recommended, 3 nice); prior B1-B3 + 7/8 recs verified resolved
- Blocker: Formula 3 defaults failed the sketch pond at every hour with bank casters only -> owner chose water casters as standard (rule 9; 9 water casters pass all 30 samples); water plane built from water outline (rule 3, AC-13); AC-12 wording, caster size limits, override limits
- All applied; review log appended (hash = doc as reviewed, so next run reads CHANGED); index row 7 stays In Review; doc now 40.5 KB (read by section)
- Git: nothing committed
- Next: /design-review design/gdd/shade-sweet-spots.md in a FRESH session; then 12 Inventory & Storage

## Checkpoint — 2026-11-22 (design-review, Shade Sweet Spots, third review)
- Verdict APPROVED (lean, standard), 0 blockers, 4 recommended open: AC-10 sketch-pond fixture source, thin noon margin (9 water casters alone = 283.5 m2 < 300), AC-7 time notation, index effort row M vs L. Sketch pond re-derived in Python (bank-only fails all hours; bank + 9 water casters pass).
- Done: systems-index row 7 Approved + tracker line; review log entry appended (hash receipts stamped; shade GDD header Status line deliberately NOT edited so the receipt stays UNCHANGED).
- Not committed: shade GDD, systems-index, review log, this file.
- Next (owner's pick): /design-system Inventory & Storage (#12 in design order) in a FRESH session.
<!-- CONSISTENCY-CHECK: 2026-11-22 | GDDs checked: 14 | Conflicts found: 1 | Log: docs/consistency-failures.md -->
<!-- CONSISTENCY-CHECK: 2026-11-22 | cast_max_m conflict resolved (retro-rendering, shade-sweet-spots edited) | Log: docs/consistency-failures.md -->

## Status 2026-11-22 (later): Chill Meter & Smoking APPROVED
- Second `/design-review` (lean): APPROVED, 0 blocking, 7 recommended open. All 4 first-review blockers verified fixed; no registry conflicts.
- Updated: GDD Status line, systems-index row 11 (Approved), tracker (14 approved), review log entry with hash receipt (verified UNCHANGED).
- Open recommended: Pond & Area Travel owner for current pond (rule 11); shared-hit checks and `smoked` for receiver (rule 16); named blackout-wake signal (rule 13 / DNS); Formula 3 drain range 0.40 not 0.35; the 8 owed edits to Approved GDDs (Gear AC-31 and Player Controller rule 13 contradict now); AC gaps (AC-30 measured contrast, shared hit in YAK LOCKED, `strain_next` states); register `chill_drain_base`, `full_hold_s`, `chill_base_pct`.
- Not committed.
- Next: `/design-system` for #15 Hunger, Munchies & Drunk in a fresh session (settles `can_smoke`, per-hit hunger cost OQ4, `food_cap`, the blackout-wake signal).

<!-- CONSISTENCY-CHECK: 2026-11-22 | GDDs checked: 16 | Conflicts found: 2 | Log: docs/consistency-failures.md -->
<!-- CONSISTENCY-CHECK: 2026-11-22 (re-run) | GDDs checked: 16 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
<!-- Owed edits applied 2026-11-22 after consistency re-run: Gear (Scientific Bong cough stun dropped, OQ5 + OQ15 closed, concentrate edge case, flag tag), Player Controller + Inventory Chill rows now Approved. NOT re-reviewed. Still owed from Chill: Settings strain_next row, Interaction hold text, Save/Load rows 84/189, Retro row 376, Fish DB row 383 -->
<!-- 2026-11-22: remaining Chill owed edits applied (Settings strain_next row + Gameplay context + interaction rows; Interaction smoking hold shows no text; Save/Load rows 84/189 drop Chill; Retro rows 93/253/376 + edge case D-09 closed; Fish DB rule 11 pointer + Cross-Ref row). NOT re-reviewed. Stale "(not designed)" Chill labels remain in casting-tangle:97, strains-unlock-chain:118/242 -->
<!-- 2026-11-22: stale Chill "(not designed)" labels fixed in casting-tangle:97, strains-unlock-chain:118/242; Fish DB Strains Cross-Ref row 382 now Approved. Not re-reviewed, not committed -->
<!-- 2026-11-22: Gear Cross-References rows 351/353 updated to the written GDDs. Not re-reviewed, not committed -->
<!-- 2026-11-23: /design-review bite-timing (lean): NEEDS REVISION, 2 blocking + 3 recommended, all revised same session (floor threshold 1.2 s; hookset flats >= 0 with Gear load check OWED; separate wait/catch dice; bonus-fish reroll accepted; AC-23..27 added). Index row 9 = Needs Revision, log at design/gdd/reviews/bite-timing-review-log.md. Needs a re-review in a fresh session. Not committed -->

<!-- CONSISTENCY-CHECK: 2026-11-23 | GDDs checked: 16 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

<!-- CONSISTENCY-CHECK: 2026-11-23 | GDDs checked: 17 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

<!-- 2026-11-23: /design-review reel-in-needle (lean, re-review): NEEDS REVISION, 1 blocking + 9 recommended, all revised same session. Owner decisions: spare misses stand in for cheaper pulls (brief deviation, rule 13); Baitcaster needle_speed +10% (Gear costs check, AC-21, AC-33 + clamp example edited; content-areas doc still says -10%, not edited); one needle-dice stream per player. Added: effective-windows table, Tuning Knobs, AC-27..29; registry +edge_margin, +zone_gap, needle_fight_setup output_range 0.33-2.34. Index row 10 stays In Review. Needs: second re-review in a FRESH session (hash of the GDD deliberately not stamped); Gear and Casting edits not re-reviewed. -->

<!-- CONSISTENCY-CHECK: 2026-11-23 | GDDs checked: 17 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
<!-- CONSISTENCY-CHECK: 2026-11-23 | GDDs checked: 18 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

## Designing: Deliveries & Drop Box (2026-11-23)
- Task: Designing deliveries-drop-box GDD (lean, guided, standard)
- Current section: Starting (skeleton created)
- File: design/gdd/deliveries-drop-box.md
- Context: Economy review done (NEEDS REVISION, revised, In Review; /consistency-check PASS 2026-11-23); contracts this GDD owes are in Economy rules 8/11, Day-Night rule 8 steps 2-3, Inventory add_home/remove_catch, Fishing Log item_received, Interaction row
- Written: Overview, Core Rules (16), States and Transitions, Interactions. Next: Formulas (none, invariants only), Edge Cases, Dependencies, ACs, optional sections, Summary
- Written: Formulas (none, 5 conservation rules), Edge Cases. Next: Dependencies, Acceptance Criteria (read lens-qa-lead), optional sections, Summary, registry, index
- Written: Dependencies (8 owed edits NOT made), Acceptance Criteria (AC-1..22). Next: optional sections (Visual/Audio, Game Feel, UI Req, Cross-Refs, Open Questions), Summary, registry check, index
- Status 2026-11-23: Deliveries & Drop Box GDD complete, Designed (lean, guided, standard; CD-GDD-ALIGN skipped). Index row 22 Designed; tracker 19 started / 18 reviewed / 17 approved; MVP 19/19. File: design/gdd/deliveries-drop-box.md
- Sections authored: Summary, Overview, Detailed Design (16 rules, states, interactions), Formulas (none: 5 conservation rules), Edge Cases, Dependencies (+8 owed edits NOT made), Visual/Audio, Game Feel, UI Requirements, Cross-References, Acceptance Criteria (AC-1..22), Open Questions (7)
- Owner decisions: new dock stand for MVP order/Quick Sell screen ("Call"); one Collect all press; take back own dropped catches until the overnight; cancel an order for full refund until the overnight; one box per save (OQ1)
- Registry: no new entries (no numeric rule); referenced_by added on gram_step_mg, cash_max, guest_record_cap; validate clean
- Owed edits NOT made: Inventory (return_catch, rule 13), Economy (rule 11 arrival into box, order_strain, price_box seq/payout), Interaction (dock stand row, MVP frame, Drop Box text), Day-Night, Save/Load, Fishing Log, Strains, index circular dep (made)
- Next: /design-review design/gdd/deliveries-drop-box.md and /design-review design/gdd/economy.md in FRESH sessions; make the owed edits; then Shop (Jane)/next in design order
- Git: NOT committed
<!-- CONSISTENCY-CHECK: 2026-11-23 (2nd run, after Deliveries & Drop Box) | GDDs checked: 19 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
- 2026-11-23: all 8 owed edits from Deliveries & Drop Box MADE (Inventory return_catch/rule 13/OQ7, Economy rules 8+11 and rows, Interaction stand + MVP frame + AC-15, Day-Night steps 2-3 + rows, Save/Load rows 82/86 + OQ1, Fishing Log row 98, Strains row 122); NOT re-reviewed. save-load.md:189 still lists Deliveries under "(not designed)" (pre-existing stale label)

- Update 2026-11-23 (later): Economy re-reviewed (/design-review, lean): APPROVED, 0 blocking, 4 recommended (stringer-capacity pace assumption, AC-18(f)/Edge Cases fee wording, Appraise OQ, refund AC). Index row 20 Approved; tracker approved 18. Review log appended with receipt. NOT committed. Next: /design-review design/gdd/deliveries-drop-box.md in a fresh session.
- 2026-11-23 Deliveries & Drop Box first /design-review (lean, standard): NEEDS REVISION, 1 blocking (guest-eviction vs Economy: owner chose boxed catches paid to host) + 6 recommended + 3 nice-to-have, all applied; stale-order refund = refund line (owner); index row 22 In Review; review log created (target not hash-stamped, revised after review); NOT committed. Next: re-review deliveries-drop-box.md in a FRESH session.
- 2026-11-23 Deliveries & Drop Box re-review (lean): APPROVED, 0 blocking; all 7 first-review fixes confirmed; 1 recommended (conservation rule 1 + stale-arrival refund) and 1 nice-to-have (owed edit 3: sixth MVP object) applied; GDD Status header updated; review log appended with receipt (GDD 11251ce); index row 22 LEFT In Review (owner did not select the index update); Economy's own Status header still says 're-review pending'; next: /consistency-check; NOT committed
<!-- CONSISTENCY-CHECK: 2026-11-23 | GDDs checked: 19 | Conflicts found: 0 | Log: docs/consistency-failures.md -->
- 2026-11-23 /consistency-check (standard, required sections): PASS, 123 entries x 19 GDDs, 0 conflicts, 0 stale registry; then (owner request) stale labels fixed: 'Economy (Designed 2026-11-23)' -> Approved in 11 rows of 8 GDDs, Economy Status header -> APPROVED, index tracker line 294 (Economy + Deliveries reviews). Label-only edits change review receipts: economy.md and 7 stamped neighbours will read CHANGED on the next Deliveries/Economy re-review check (no values changed). Index row 22 still In Review. NOT committed
- 2026-11-23 (owner) systems-index row 22 Deliveries & Drop Box -> Approved; tracker 19 started / 19 reviewed / 19 approved; Last Updated line updated. NOT committed
- 2026-11-23 Task: Designing HUD & Catch Banner GDD (index row 26; lean, guided, standard). Current section: Starting (skeleton created). File: design/gdd/hud-catch-banner.md
- HUD & Catch Banner: Overview + Detailed Design written (rules 1-18; owner decisions: meters always/cash+stringer on change, 4 s banner with NEW/PB/TROPHY, text quips at MVP voice VS, head-home = stringer full or Getting late, midnight-grace line + 'Won't keep till morning', missed warning once on getting up, one priority message line, weight lb/oz)
- HUD: Formulas written (F1 weight lb/oz, F2 head-home, F3 FISH ON ramp + hook-set bar, F4 banner timeline; timings info 3 s, message 2.5 s, banner 4 s / minor 2.5 s, warning 4 s)
- HUD: Edge Cases written (owner decision: a midnight-grace catch banner is held and shown after the wake, quip 'Didn't keep till morning.')
- HUD: Dependencies written (7 owed edits listed, NOT made)
- HUD: Visual/Audio, Game Feel, UI Requirements (zone layout map), Cross-References written
- HUD: Acceptance Criteria written (AC-1..21)
- HUD: Summary + Open Questions (7) written; Status Designed; CD-GDD-ALIGN skipped (lean). Self-check: scripted structure check (6 required present, 0 placeholders) + read-back of Core Rules; fixed a duplicated placeholder block, rule 12 queue-drop order, banner hold per kind
- HUD: index row 26 Designed (+5 soft deps, tracker 20 started, D-15/D-19/S2 answered); registry referenced_by +hud on bite_hookset_window, hookset_window_base, needle_pulls, cash_max (validate clean); owed edits MADE: HUD rows 'not designed' -> Designed in 11 GDDs (+ 'Not designed yet' lists), DNS OQ7/OQ11/OQ12(first half), Fishing Log OQ7, Interaction OQ5, Inventory OQ11 closed/answered, Fish DB OQ1 display answered ('< 1 oz' added to Formula 1). Not re-reviewed. NOT committed. Next: /design-review design/gdd/hud-catch-banner.md in a FRESH session; /consistency-check
<!-- CONSISTENCY-CHECK: 2026-11-23 | GDDs checked: 21 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

## Update 2026-11-24 — Scene Flow & Loading third design review (lean)
- Verdict NEEDS REVISION (1 blocking, 15 recommended); all 16 revised the same session after 3 owner decisions (Repack quit exits at once; failed first save = failed wake-up save; a quit mid first-write lets it finish). Status In Review, NOT re-reviewed.
- Edited: scene-flow-loading.md (new Tuning Knobs section, AC-33..39, rules 5, 9, 12-15), save-load.md (rules 5, 6, 10, edge cases, AC-8, new AC-32), settings-input.md (context table rows), day-night-sleep.md (rule 2 solo scope), registry (skip_hold_s range 0.3-1.0), systems-index row 5, review log. Registry validates clean.
- Interaction and Hunger GDDs deliberately NOT edited: listed under "Not dependencies" in Scene Flow Dependencies.
- Next: /design-review design/gdd/scene-flow-loading.md in a FRESH session (Save/Load, S&I and DNS changed too); then /consistency-check.
- Git: nothing committed.

<!-- CONSISTENCY-CHECK: 2026-11-24 | GDDs checked: 21 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

## Checkpoint 2026-11-24 — Main Menu & Intro first design review
- /design-review design/gdd/main-menu-intro.md (lean, standard): NEEDS REVISION, 1 blocking (notice line home) + 8 recommended
- All 9 revised same session. Owner decisions: notice strip on title + both slot lists (rule 4, fixed priority order); friend-code entry on a menu Join screen (rule 19; brief First minute note added)
- Systems index row 27 → In Review; tracker line updated; review log created (target doc deliberately NOT stamped, so next run is a full review)
- Next: fresh-session /design-review design/gdd/main-menu-intro.md; then /consistency-check
- Git: still NOT committed

<!-- CONSISTENCY-CHECK: 2026-11-24 | GDDs checked: 22 (scope: Main Menu & Intro entries) | Conflicts found: 1 | Log: docs/consistency-failures.md -->

<!-- CONSISTENCY-CHECK: 2026-11-24 (after Audio) | GDDs checked: 23 (137 entries, required sections) | Conflicts found: 0 | Log: docs/consistency-failures.md -->
- 2026-11-24 registry upkeep after /consistency-check: 20 missing referenced_by paths added (hold_cap_s, hit_hold_s, midnight_grace_s, trophy_pulls and 12 others); validate clean, 137 entries. Audio design-review session hit the usage limit before writing a log.

## Checkpoint 2026-11-25 — Audio second design review
- /design-review design/gdd/audio.md (lean, standard), fresh side session: APPROVED, 0 blocking, 3 recommended, 3 nice-to-have
- Verified all 11 first-review items; registry values and worked examples re-derive; 18 related GDDs unchanged since the first review
- Owner: Approved, log appended, 3 recommended applied after approval (not re-reviewed)
- Git: still NOT committed

## 2026-11-30 — retro-shade-concept Phase 6 debrief (in progress)
- Scripted run done: AC-12 strict 30/30 PASS (worst C 3.065); AC-2 exact; AC-25 10.5:1; OQ2 a/b/c/e answered; AC-31 + tint cost NOT ASSESSED (Metal GPU timers 0); AC-12 25 m wedge only 3 rows (AC wording needs fix). Findings in prototypes/retro-shade-concept/README.md
- Q1 Hypothesis: CONFIRMED (owner). Far wedges (>15 m) read as cast spots. Dusk reads as dusk (closes Retro OQ6)
- Q2 (best moment) was dismissed when asked; re-ask in plain text. Q3-Q5 pending
- Q2 Best moment: owner declined — too early in the build for a best-moment narrative (tech prototype, not a feel test)
- Q3 Worst moment: owner declined — too early in the build; no broken moment reported
- Q4 Surprise: none
- Q5 Verdict: PROCEED — 'I'd like to see more of where this is going before a verdict to pivot or kill'. Next: Phase 7 report
- 2026-11-30: Phase 7 done: prototypes/retro-shade-concept/REPORT.md written, prototypes/index.md created (owner approved). Phase 8 CD-PLAYTEST skipped (lean). Verdict PROCEED. README status set to concluded
- Next-step sessions started from the main session: Steam Deck test breakdown; rendering ADR; GDD follow-ups + stale headers + /review-all-gdds; owner decisions (Save/Load at MVP, date vs scope, stage). /create-architecture waits for the ADR and the owner decisions

## 2026-11-30 — Technical Setup owner decisions (side session)

Record: `production/decisions/2026-11-30-technical-setup-owner-decisions.md`
- D1 Save/Load at MVP: in-memory stub on the real section contract (rule 9 registry = Foundation code); no disk, slots or save UI; Save/Load stays Vertical Slice
- D2 Date vs scope: 2027-02-14 = loop milestone (kill-test build, 14 systems trimmed to loop-critical ACs, fixed starter strain, cash/log stubbed); full 19-system MVP dated after ~4 weeks of measured velocity. 591 MVP ACs counted
- D3 Stage: both gates' concerns accepted (6 + 9); stage Concept -> **Technical Setup** (set-stage.sh, both files verified)
- Written: decision record; Accepted Risks in both gate reports (+ addendum in tech-setup gate); game-concept.md MVP Definition + Scope Tiers
- Owed (other sessions' files): systems-index rows 16/19/22/24 + Priority Tiers + Next Steps; save-load.md MVP note; deliveries AC-18 + deps note; fishing-log AC-22 note; game-brief.md line 4 + MVP frame; `/cut` or `/scope-check` for the loop-critical trim
- Next: rendering ADR (Deck frame time first), then /create-architecture
- Git: NOT committed

## 2026-11-30 — Steam Deck frame-time test prepared (side session)

- Guide: `prototypes/retro-shade-concept/STEAM-DECK-TEST.md` (templates → export → copy to Deck → Konsole check → Game Mode AC-31 run → results back → rule 17 fallback; PC Vulkan fallback marked not-Deck)
- `main.gd` gained `-- --perf [--taps=4] [--lights=2] [--secs=60] [--out=]`: 1280x800 Dusk 20:30, YAK LOCKED, CRT, wobble, 4 Ember omni lights; per-frame wall-clock + GPU of world/blur/post/out/root; post+upscale+CRT = blur+post+out; tint A/B 500 cubes; writes perf_*.tsv/_frames.tsv/_frame.png. Smoke-tested on the Mac (Metal timers 0 → reports NO / NOT MEASURED)
- `export_presets.cfg` (Linux x86_64, embedded PCK, → build/linux/, gitignored). Root .gitignore ignores export_presets.cfg by name: committing needs `git add -f`
- Export templates 4.7.2 installed on the Mac (SHA-512 checked); Linux export verified (73.6 MB x86-64 ELF)
- AC-31, Deck tint cost, Deck GPU timers: NOT ASSESSED until the owner runs it on a Deck
- Git: NOT committed

## 2026-11-30 — ADR-0001 rendering pipeline (side session, /architecture-decision)
- Written: `docs/architecture/adr-0001-rendering-pipeline.md`, **Proposed** (owner approved the write). Layer Foundation (owner). godot-specialist: 0 blocking, minor notes folded in; TD-ADR skipped (lean)
- Decision: SubViewport chain at W_int x 270 (not scaling_3d / Compositor, deliberate departure from rendering.md), post at internal res, UI native in root CanvasLayers, CRT on hint_screen_texture in linear light, one vertex-lit land shader (snap, affine, tint instance uniforms), one unshaded water shader that tests the shade wedges itself (owner choice over the prototype's overlay mesh), LINEAR tonemap 1.0, FOG_MODE_DEPTH 32-180
- Acceptance condition: (1) Deck AC-31; (2) Deck tint cost with every mesh on the tint shader; (3) AC-12 re-run with water-shader shade + 128 wedges in the Deck run; (4) fog f = 0 at 29.9 m at frame edges/corners (prototype: depth fog stronger than radial off-axis)
- Follow-up ADRs named: max_local_lights; Interior light-profile switch (rule 13)
- Not written (outside this session's scope): docs/registry/architecture.yaml candidates; tr-registry (owned by /architecture-review)
- GDD changes implied (for the GDD follow-ups session): Retro rule 5 + Shade rule 3/Visual-Audio "overdraw is the union" -> water-shader OR test; Formula 4 `d` note; OQ2 answered; rule 18 route; Shade AC-14 note
- Git: NOT committed

## 2026-11-30 — GDD follow-ups, stale references, /review-all-gdds Run 3 (side session)
- Part 1 written (owner approved): Retro Rendering (AC-12 on a 6–14 m wedge at the default 75° vertical FOV; Formula 4 measured-fog note; OQ6 closed; OQ2 (a)(b-scale)(c)(d)(e) answered, CompositorEffect + Deck tint cost open); Shade (header Approved, Casting/`is_water` refs, Casting as Hard dependent, OQ5 closed); headers to Approved for Bite, Casting, Deliveries, Economy, HUD, Reel-in; systems-index status/tracker/Next Steps; Settings & Input names Inventory & Storage; Fish DB review-log bookkeeping note (4th review entry never written). Registry untouched, so no /consistency-check
- Not done here (from other sessions' notes above, owner to route): ADR-0001's implied GDD edits (Retro rule 5 / Shade rule 3 "overdraw is the union", rule 18 route, Shade AC-14); owner-decision owed edits (index rows 16/19/22/24 + Priority Tiers, save-load MVP note, deliveries AC-18, fishing-log AC-22)

## Session Extract — /review-all-gdds 2026-11-30
- Verdict: FAIL
- GDDs reviewed: 23 of 23 present
- Phases not run: None (agents list uncovered cross-edges in the report's Coverage gaps)
- Flagged for revision: day-night-sleep, settings-input, gear-item-database, inventory-storage, deliveries-drop-box, save-load (index rows set to Needs Revision; C3-01 changes only one of the last two)
- Blocking issues: 6 — C1-01 Gear lacks `cast_distance` per-key cap; C2-01 Inventory AC-15 vs rule 10/Hunger AC-21; C3-01 guest eviction inside the overnight (Deliveries vs Save/Load, owner picks); C3-04 DNS AC-13 fish in the Cooler; C4-01 Settings "13 actions" vs 15; C4-02 "minimum text size" read by 6 GDDs, undefined in Settings
- Recommended next: fix the 6 blockers (5 one-liners + owner call on C3-01), then /review-all-gdds since-last-review; clear C4-03, C5-01, S-10, C3-06, C3-08 before interface ADRs
- Report: design/gdd/gdd-cross-review-2026-11-30.md
- Git: NOT committed
<!-- CONSISTENCY-CHECK: 2026-11-30 | GDDs checked: 23 | Conflicts found: 0 | Log: docs/consistency-failures.md -->

## 2026-12-01 — Deck perf mode extended for ADR-0001 acceptance (side session)

- Asked by the rendering-adr session; owner approved. `--perf` now: shade in `shaders/water_shade.gdshader` (128 wedges, point-in-quad per fragment; overlay mesh hidden), tint uniforms live on all 56 land meshes, debug HUD hidden in the 60 s AC-31 sample (+15 s HUD-on reference), Sky.radiance_size 32 + 15 s moving-clock segment, tint median/p99 frame deltas. Run ≈ 3 min. `--wedges=N`; `--capture --water-shade` → `retro-shade-2026-11-30/water-shade/`
- Mac checks: perf smoke run OK (GPU timers 0 on Metal, as expected); water-shade AC-12 into scratchpad: 30/30 strict PASS, worst C 3.065 (same as overlay). Not evidence; ADR session owns the evidence run
- Linux build re-exported 2026-12-01. STEAM-DECK-TEST.md + README updated
- Still NOT ASSESSED until a Deck run: AC-31, Deck tint cost, Deck GPU timers, ADR-0001 conditions 1–2
- Git: NOT committed
- 2026-11-30 (cont.): all 6 /review-all-gdds blockers fixed with owner approval (C3-01: Save/Load defers overnight-joiner record + eviction to handover end, AC-34; C4-02: "minimum text size" refs dropped). Registry notes C1-09/C4-13 cleared; /consistency-check PASS. Index: DNS, Settings, Gear, Inventory, Save/Load = Needs Revision pending /design-review; Deliveries back to Approved. Addendum in design/gdd/gdd-cross-review-2026-11-30.md. Git: NOT committed

## 2026-12-01 — /design-review of the 5 Needs Revision GDDs (side session)
- All 5 APPROVED, lean, 0 blocking each: Gear (C1-01), Inventory (C2-01), Day, Night & Sleep (C3-04), Settings & Input (C4-01), Save/Load (C3-01). New entries in design/gdd/reviews/
- systems-index: 23/23 Approved, 0 Needs Revision; Status, Last Updated and tracker updated
- Owner-approved wording fixes made during the reviews: Gear knobs row (six per-key overrides); Inventory OQ4/OQ5 closed + grams-per-hit notes; DNS rule 8 + co-op edge case name the overnight joiner's slot (after wake-up save, before step 5), "Cooler's contents"; Settings Formula 4 (18 rows, 2.1 s), 28 Settings rows, AC-7 R/Q; Save/Load rule 18/F1/edge/AC-34 match DNS, OQ1 Inventory answered
- Report Warnings untouched (C1-03, C3-06/07/08/10, C4-03, C4-09, C5-01, S-10, C-STALE). Registry not edited
- Git: NOT committed

## Session Extract — /review-all-gdds 2026-12-01
- Verdict: CONCERNS (since-last-review; consistency + design theory, run in-session, no subagents)
- GDDs reviewed: 12 of 23 present (5 changed + 7 dependents; Deliveries/Economy eviction sections also read)
- Phases not run: None (fresh-context subagent pass not run; noted in report)
- Flagged for revision: None in the index (owner kept all 23 Approved); Warnings on save-load.md (W-1) and casting-tangle.md (W-2, fixed except base-values half)
- Blocking issues: None
- Recommended next: settle W-1 (absent guest records vs overnight steps) with the save-format ADR; then /create-architecture
- Report: design/gdd/gdd-cross-review-2026-12-01.md
- Git: NOT committed
- 2026-12-01 (cont.): W-1 settled (owner: frozen, catch up once). Absent guest records are skipped by overnights; on restore after a day has passed, the stringer spoils once and Hunger applies one night. Edits: Save/Load rule 14 + edge + AC-35; Inventory rule 11 + AC-27; Hunger rule 14 + AC-32; DNS rule 8 note. Report addendum written. Not re-reviewed, not committed
- 2026-12-02: W-1 re-reviews done (4 side sessions, lean): Inventory & Storage APPROVED (5th, 6 fixes applied); Day, Night & Sleep APPROVED (5th, 4 fixes applied); Hunger APPROVED (3 recommended logged, not applied); Save/Load 5th NEEDS REVISION (rule 14 froze steps 2-3, which credit absent guests) -> revised with owner decisions -> 6th APPROVED 2026-12-02. Systems index unchanged (all four rows already Approved, 23 approved). OPEN: Day, Night & Sleep Edge Case "guest leaves during the overnight" (copied as they leave) contradicts Save/Load rule 16 (copied after step 4, left_day = new day). Git: NOT committed
- 2026-12-02 (cont.): Day, Night & Sleep's overnight-leave Edge Case and rule 8 note fixed to match Save/Load rule 16 (copy after step 4, left_day = new day); owner approved, after approval, not re-reviewed. Git: NOT committed

## 2026-12-02 — /create-architecture (side session, guided, lean, workflow standard)
- Phase 0: 23 GDDs read by section; TR baseline 143 reqs, all provisional (tr-registry empty); ADR-0001 covers 9 (retro-rendering). NOT SOURCEABLE: loading, scripting/core, GodotSteam, physics interpolation
- Owner decisions (2026-12-02): proceed with HIGH-risk flags; composition root + DI (one boot node, at most one autoload); typed event hub for announcements + direct calls for queries/commands; layer map approved (Scene Flow -> Foundation; overnight step slots registered by Feature systems; host-authority seam Foundation now, net transport Alpha)
- Next: draft Phases 2-6, then ask to write docs/architecture/architecture.md (new file)
- Correction: TR baseline is 129 reqs (not 143), 10 covered by ADR-0001, 119 gaps
- Phases 2-6 drafted (guided: minor, recorded here): ownership tables per layer; data flow (frame path via Session.game_dt; synchronous ordered Event Hub dispatch, needed by Needle rule 9 + HUD rule 11; catch path; overnight slots; MVP in-memory save; 13-step boot order); API boundaries (Session, EventHub, SaveRegistry, overnight slots, transition, roll/resolve)
- ADR plan, must-have in order: accept ADR-0001 (Deck run); 0002 composition/session/game time (+authority seam, rng streams); 0003 event & interface contracts (C5-01, S-10, C3-08, C5-02/03); 0004 content data format; 0005 input actions/contexts/settings file (C4-03); 0006 kayak body & physics; 0007 scene structure & transitions (MVP fade-only stub); 0008 save section registry (D1, W-1, C3-06/07). Should-have: 0009 local lights, 0010 interior profile, 0011 HUD/UI layer, 0012 save file+threading (VS), 0013 background loading (VS), 0014 audio (VS), 0015 net transport (Alpha)
- Draft: scratchpad architecture.md; awaiting owner OK to write docs/architecture/architecture.md
- 2026-12-02: architecture.md v1 WRITTEN (owner approved). Sign-off gates skipped (lean). Handoff given; not committed

### 2026-12-14 - Platform priority decision (branch docs/platform-mac-windows-first)

- Owner decided: Mac + Windows primary; Linux + Steam Deck later (Deck rules dormant, not deleted). Min spec M1 Mac / GTX 1060-class PC at 1080p; 60 fps / 16.67 ms budget unchanged. No Windows PC yet: ADR-0001 may be Accepted on Mac evidence (conditions 1a, 3, 4); PC GPU-time (1b) and tint cost (2) owed before outside testers. Gamepad stays at MVP.
- Record: production/decisions/2026-12-14-platform-priority-mac-windows.md
- Next: its follow-up changeset (project.yaml platform block, game-concept Platform rows, ADR-0001 amendment, architecture.md QQ-10, Deck-named perf ACs, checkpoint), then ADR-0002
- Git: NOT committed

### 2026-12-14 - ADR-0002 written (Proposed)

- docs/architecture/adr-0002-game-composition-session-and-game-time.md: main.tscn composition root, zero autoloads, setup() before add_child, bind(services) for scene roots; int player slots (0 = host); Session.request(GameCommand) seam (never read results synchronously; session_defer_commands debug queue); per-stream RNG (catch, wait saved; audio local), FNV-1a seed derivation, 64-bit seeds/states never as JSON numbers; Session.game_dt(delta, player) with named stops (settings, transition, overnight); Main ticks game-time modules explicitly; shutdown on WM close request.
- godot-specialist review: 2 blocking (exit_tree teardown order; 64-bit JSON precision) + 8 minor, all folded in. TD-ADR skipped (lean). GDD sync: 9 GDDs, no conflicts.
- Registry: 12 stances added (3 state, 2 interface, 2 api, 5 forbidden); registry.sh validate clean.
- ADR-0008 must honour the exact 64-bit round-trip rule for the rng section.
- Next: ADR-0003 event and interface contracts
- Git: NOT committed

## 2026-12-14 — ADR-0003 Event Hub and Interface Contracts (Proposed)
- Written: docs/architecture/adr-0003-event-hub-and-interface-contracts.md. Owner choices: S-10 lines end on `overnight_started`; past-tense renames with GDD edits; Godot connection order + first-story test (fallback: hub-managed list)
- Rule: calls only to modules built earlier; later = event; lower asks higher = registration. Hunger now built before Chill (ADR-0002 diagram + architecture.md §6 edited)
- Closes C5-01, C2-03, C5-02, C5-03, S-10, C3-08. GDD sync applied (wording only, all stay Approved): bite-timing, hud-catch-banner, reel-in-needle, audio (event rows only; cue ids keep `fish_on`), fishing-log-unc (player first), hunger, chill, casting-tangle, day-night-sleep, economy; architecture.md names
- Renames: fish_on→fish_bit, catch_over→catch_finished, line_in_shade→line_shade_checked, needle_stop→needle_stopped, personal_best→personal_best_set, blackout(signal)→blacked_out, bonus_not_ready→bonus_withheld, strain_next changes→kind_chosen
- Godot specialist: 2 blocking folded in (CatchResult to_dict/from_dict over the wire; wrapper type-check scope); TD-ADR skipped (lean)
- Registry: +10 (4 interfaces, 2 api_decisions, 4 forbidden_patterns); validate exit 0
- Next: ADR-0004 (content data format), ADR-0005 (input actions and contexts). Git: NOT committed

## 2026-12-14 — ADR-0004 Content Data Format (Proposed)
- Written: docs/architecture/adr-0004-content-data-format.md. Owner choices: JSON for everything under res://data/; fish one file per area (content/world.json lists area files; gear.json, strains.json; tuning/<system>.json)
- All data (content + every tuning file) checked at build step 4; Main.build() returns DataReport; real start shows error screen, headless quit(1); never repaired except GDD-sanctioned FALLBACK knobs (HUD AC-18)
- Content DBs are RefCounted held by Main (ADR-0002 §1 + diagram step 4 amended; architecture.md §6 step 4 amended). Fish DB OQ6 and Gear OQ8 closed
- Godot specialist: 4 blocking folded in (load→load_catalogue, read-only via getters + make_read_only, step-4 tuning + held DBs, no quit in tests). TD-ADR skipped (lean)
- Registry: +8 (1 state, 1 interface, 2 api, 4 forbidden); validate exit 0 (30 entries)
- Next: ADR-0005 (input actions, contexts, settings file; dock-menu context C4-03). Git: NOT committed

## 2026-12-15 — ADR-0005 Input Actions, Contexts and Settings File (Proposed)
- Written: docs/architecture/adr-0005-input-actions-contexts-and-settings-file.md. Owner choices: new Dock Menu context (phone not live; closes C4-03); settings file user://settings.json via DataReader (clamp on load)
- Settings & Input sole device reader; own edge state (one _process frame); physics reads held/axis only; menu nav by its own ui_* InputEventAction pulses (nav ui_* have no InputMap events; only navigation ui_* erased, never ui_text_*); device by event class (4.7 ids); physical_keycode bindings; tmp+rename
- Build order swapped: step 3 = data pass, step 4 = Settings & Input (ADR-0002 diagram, architecture.md §6, ADR-0004 13x step 4→3)
- GDD sync: settings-input (Dock Menu row, 3 transitions, rule 20 step 4), inventory-storage (rule 15, OQ2 closed, AC-20 note)
- Godot specialist: 3 blocking folded in (verified on installed 4.7.2 in a scratch project): double menu move, own-pulse re-entry, over-broad ui_* erase. TD-ADR skipped (lean)
- Registry: +8 new; 3 ADR-0004 entries superseded_by ADR-0005 and re-added as *_v2 with step 3; validate exit 0 (41)
- ADRs 0002-0005 all Proposed. Next: /architecture-review in a FRESH session; then ADR-0006 (kayak physics), 0007 (scene structure), 0008 (save sections); ADR-0001 Mac interim run. Git: NOT committed

## Session Extract — /architecture-review 2026-12-15
- Verdict: CONCERNS
- Requirements: 73 total (routed to ADR-0002 to ADR-0005) — 52 covered (Proposed), 16 partial, 5 gaps
- New TR-IDs registered: 73
- GDD revision flags: None
- Top ADR gaps: per-system performance budgets (interaction, shade, casting, strains); Interaction focus along aim_ray; none needs a new ADR in this scope
- Report: docs/architecture/architecture-review-2026-12-15.md
- Follow-up same day: C1–C4 and ADR-0005's TR citations fixed in ADRs 0002–0005 (branch docs/architecture-review-adr-0002-0005). Open: I2–I6, I8, five ❌ rows, stale architecture.md passages. Git: NOT committed

## Session Extract — /architecture-review 2026-12-15 (re-run, ADRs 0002-0005)
- Verdict: CONCERNS (run 1's C1–C4 resolved; no new blocking conflict; all four ADRs still Proposed)
- Requirements: 74 total — 55 covered (Proposed), 14 partial, 5 gaps
- New TR-IDs registered: TR-settings-input-010 (rule 8, Graphics settings); registry.sh validate exit 0
- GDD revision flags: None
- Top ADR gaps: N1 KnobSchema lacks bool/enum knobs for the CLAMP settings file (0004/0005); N2 setting owners never read values at setup (0003/0005); open I2–I6, I8, rest of I7/I9; five ❌ rows and stale passages (now incl. ADR-0001 Accepted) in architecture.md
- Report: docs/architecture/architecture-review-2026-12-15.md (run 1 renamed to architecture-review-2026-12-15-run1.md)
- Git: NOT committed
- 2026-12-15 (cont.): review follow-ups applied (owner approved the changeset; wording only, ADRs 0002-0005 stay Proposed). ADR-0002: teardown() contract (I3), Depends On no longer names ADR-0001 (false edge gone in adr-dep-graph), Enables + Related (I9). ADR-0003: Decision 8 matches Bite Timing rules 10/12 (I8), take_mg Alpha note (N3). ADR-0004: bool_knob/enum_knob for CLAMP (N1), read-only setters (I6), check_actions named (I7). ADR-0005: liveness at query time (I2), nav-only consumption (I4), verification item 2 _input half (I5), check_actions + teardown in API (I7), owners read value() at setup (N2), rule 20 double cite (N4), TR-settings-input-010 cited. architecture.md v2: ADR-0001 Accepted, ADR audit rows 0002-0005, coverage counts, Required ADRs marks, QQ-03/06/07/10 answered, Data Flow §1/§2, 5 ❌ rows re-routed (interaction-001/003 + player-controller-002 -> 0006; three perf budgets -> first-story ACs). registry.sh validate clean. Next: /architecture-decision accept ADR-0002, then 0003, 0004, 0005 (a re-run review will read the ADRs as CHANGED). Git: NOT committed
- 2026-12-15: ADR-0002 ACCEPTED (owner, /architecture-decision accept). Date 2026-12-14 kept. No stories existed to unblock. "ADR-0002 (Proposed)" mentions updated in ADR-0003, 0004, 0005 and architecture.md (audit row, Required ADRs row 1, Document Status). Partials left: TR-day-night-sleep-007, reel-in-needle-001, chill-meter-smoking-006; verification items 1-5 owed by the first Session story. Next: accept ADR-0003, then 0004, 0005. Git: NOT committed
- 2026-12-15: ADR-0003 ACCEPTED (owner, /architecture-decision accept). Date 2026-12-14 kept. No stories to unblock. Mentions updated: ADR-0004/0005 Depends On; architecture.md Document Status, audit row, Required ADRs row 2, QQ-06/07, coverage paragraph. Left: 8 partial TRs (see review); verification items 1-5 owed by the first Event Hub story (connection-order dispatch, QQ-01). Next: accept ADR-0004, then 0005. Git: NOT committed
- 2026-12-15: ADR-0004 ACCEPTED (owner, /architecture-decision accept). Date 2026-12-14 kept. No stories to unblock. Mentions updated: ADR-0005 Depends On; architecture.md Document Status, audit row, Required ADRs row 3, QQ-03, coverage paragraph. Left: 3 partial TRs (fish-db-005, inventory-storage-004, economy-002); first content story proves make_read_only, read-only setters, headless quit(1); export check (item 3). Next: accept ADR-0005. Git: NOT committed
- 2026-12-15: ADR-0005 ACCEPTED (owner, /architecture-decision accept). Date 2026-12-14 kept. No stories to unblock. ADRs 0001-0005 now ALL Accepted. Mentions updated: ADR-0002/0003 Related; architecture.md Document Status, audit row, Required ADRs row 4, coverage paragraph. Owed: verification items (first Settings & Input story: 1, 2 incl. _input half, 3, 4, 5; Settings screen story: 6; Windows checks wait for the PC). Next: fresh-session /architecture-review (ADRs changed after the last report), then ADR-0006 kayak physics, 0007 scene structure, 0008 save sections. Git: NOT committed

## 2026-12-15 — ADR-0006 written (Proposed)
- docs/architecture/adr-0006-kayak-body-and-player-physics.md: kinematic CharacterBody3D (foot capsule grounded; kayak floating cylinder at water height); Main._physics_process -> physics_tick (PC then Interaction), game_dt 0 skips; own interpolation (engine physics_interpolation off, jitter_fix 0.5); steps = ramp collision; 5 named collision layers; aim_origin/aim_direction; Interaction sphere cast (start-overlap get_rest_info, then cast_motion); register_bed_handlers on DNS; set_kayak from Inventory
- godot-specialist BLOCKING fixed: floating move_and_slide leaves velocity unchanged -> own Formula 5 on stored velocity, wall_min_slide_angle 0 (verified 4.7.2 Jolt probe: 45° 3.18, 10° 0.78, head-on 0, sloped bank = wall)
- Sync (wording, GDDs stay Approved): player-controller.md (tuning JSON, rule 9 ramps + edge case, AC-34 min-spec, Game Feel smooth line, OQ5 closed); interaction.md (tuning JSON); architecture.md (QQ-02 answered, Interaction rows sphere cast, Required ADRs row 5 written/Proposed); ADR-0003 registration list + register_bed_handlers
- Registry: +11 stances (52 total), validate all 0
- Next: /architecture-decision accept ADR-0006 when settled; fresh-session /architecture-review; ADR-0007, ADR-0008. Nothing committed

## 2026-12-15/16 — ADR-0007 written (Proposed)
- docs/architecture/adr-0007-scene-structure-and-transitions.md: one world under the world viewport (AreaSlot = Scene Flow, Players = Player Controller); AreaRoot typed-export contract + area check (CI); data/areas.json with uid:// paths; area loaded+bound after build step 12, area_ready(area_id), reveal_boot(); Interactable extends StaticBody3D, register_owner; TransitionRequest with on_hold/on_ended Callables, release(player, ok); context + time stop on accept; real-time fades, wall-clock watchdog; cover CanvasLayer 100 under CRT 110; register_transitions on DNS and Save/Load. MVP: fade-only stub
- Owner choices 2026-12-15: registration (no build reorder); area bound at end of build; ADR-0002/0006 physics-tick wording fixed here
- godot-specialist BLOCKING fixed: CRT must stay topmost (ADR-0001) -> cover 100, CRT 110. Verified on 4.7.2: exports set before add_child (no global transforms outside tree), layer order, freed bodies gone next physics step, instance id = collider_id, find_world_3d(), delta capped after stall
- Sync (wording): ADR-0001 CRT layer 110; ADR-0002 Decision 7 physics sentence, step 9, Services MVP fields; ADR-0003 area_ready, register_transitions, register_owner; ADR-0006 amends note; architecture.md step 9, row 6, Scene Flow sketch; player-controller.md and day-night-sleep.md stand-in fades -> Scene Flow fade stub (DNS AC-22 now 3.3 s only)
- Registry: +11 (63 total), validate all 0
- Next: accept ADR-0006 then ADR-0007; ADR-0008; fresh-session /architecture-review. Nothing committed

## 2026-12-16 — ADR-0008 written (Proposed)
- docs/architecture/adr-0008-save-section-registry-and-state-ownership.md: SaveRegistry RefCounted at step 5 (all of Save/Load at MVP, in memory, D1); SectionDef (name, scope, version, to_plain, from_plain -> Error, new_game, pure upgrades n->n+1, catch_up + step 1|4, budget_bytes); JSON-safe plain values + canonical form (sorted, full precision, integral floats -> int); snapshot shape {format, world, players{record}}; slot->record map ("host" at MVP); restore: upgrades before any from_plain; catch-up step 1 then 4
- Owner choices 2026-12-16: per-section byte budgets in the 20 KB record (Log 10 KB compact, Inventory 8 KB, others 2 KB); Deliveries 100 KB declared, owner fixes overrun. Closes C3-06, C3-07 (QQ-05)
- godot-specialist BLOCKING fixed: from_plain returns Error (Callable runtime error returns null); kept records canonicalised (int -> N.0 growth); StringName caught only by is_plain typeof check
- Sync (wording): fishing-log-unc OQ4 closed; inventory-storage OQ6 closed; deliveries-drop-box 100 KB budget; save-load record budget split; architecture.md QQ-05, row 7, Save/Load sketch
- Registry: +8 (71 total), validate all 0
- Next: accept ADR-0006, then 0007, then 0008 (each depends on the previous); fresh-session /architecture-review. Nothing committed

## 2026-12-16 — ADR-0006 Accepted
- Owner accepted ADR-0006 (deps 0001-0005 all Accepted; no stories: production/epics absent). Status edited; Date kept 2026-12-15
- architecture.md: ADRs Referenced, ADR Audit row, Required ADRs row 5, QQ-02; ADR-0007 Depends On now names ADR-0006 Accepted
- Owed in first stories: 40° ramp/corners, AC-36 on 120 Hz Mac, top_level under world viewport, per-step budgets
- Next: accept ADR-0007, then ADR-0008; fresh-session /architecture-review. Nothing committed

## 2026-12-16 — ADR-0007 Accepted
- Owner accepted ADR-0007 (deps 0001-0006 all Accepted; no stories). Status edited; Date kept 2026-12-15
- architecture.md: ADRs Referenced, ADR Audit row, Required ADRs row 6; ADR-0008 Depends On names ADR-0007 Accepted
- Owed in first stories: CRT-on cover screenshot, boot load time on the Mac, uid:// area paths + export filter
- Next: accept ADR-0008; fresh-session /architecture-review. Nothing committed

## 2026-12-16 — ADR-0008 Accepted
- Owner accepted ADR-0008 (deps 0002, 0003, 0004, 0007 all Accepted; no stories). Status edited; Date kept 2026-12-16
- architecture.md: ADRs Referenced (0001-0008 all Accepted), ADR Audit row, Required ADRs row 7, QQ-05
- Owed in first stories: byte-stable write-back over two load-save cycles; Fishing Log 10 KB and Deliveries 100 KB budgets measured
- All ADRs required before code (0001-0008) are Accepted. Next: fresh-session /architecture-review; then /create-control-manifest, /create-epics. Nothing committed

## Session Extract — /architecture-review 2026-12-16 (ADRs 0006-0008)
- Verdict: CONCERNS (all three Accepted; no blocking cross-ADR conflict)
- Requirements: 31 total — 25 covered, 6 partial, 0 gaps
- New TR-IDs registered: 28 (baseline IDs kept; dns-008, save-load-008, inventory-storage-005, fishing-log-unc-004, deliveries-drop-box-005 in current GDD wording); registry.sh validate exit 0 (102 entries)
- GDD revision flags: None (stale wording: deliveries-drop-box 4.25 s -> 3.3 s; Deck-named DNS AC-20, Fishing Log AC-25)
- Top ADR gaps: C1 Player Controller's own placeholder_fade_s vs ADR-0007 "place only in Hold"; N1 kayak not an Interactable (no route from a cast hit); N2/N6 PlayerController.setup lacks scene_flow, boot placement unnamed
- Report: docs/architecture/architecture-review-2026-12-16.md
- Git: NOT committed

## 2026-12-16 — Review findings fixed (ADRs 0006-0008)
- Owner chose C1 option (b) and approved the whole changeset
- Edited: ADR-0006 (point 10 own fade, kayak_slot, setup scene, points 5/7/8, verification item 1), ADR-0007 (point 4 close_registration + boot placement + area section, point 5 kayak, point 7 real-time wording, guidelines, Consequences, Ordering Note, diagram), ADR-0008 (typed Dictionary); architecture.md (§4, §6 steps 9/13, place guarantee, Can defer budgets, Appendix counts/rows, coverage paragraph); GDD wording: deliveries-drop-box, day-night-sleep AC-20, fishing-log-unc AC-25, player-controller AC-20 + States; docs/registry/architecture.yaml (2 entries revised); report gained "Addressed after the review"
- registry.sh validate exit 0. Nothing committed

## 2026-12-16 — Alpha kickoff
- Owner approved production/milestones/alpha.md as written (Status ACTIVE; [PROPOSED] markers removed; target date still open until after Sprint 1)
- /sprint-plan new: production/sprints/sprint-001.md + production/sprint-status.yaml written (2026-12-17..12-30; 10 stories: SC-001/003/004/005/007/008, EH-001/002/003/006). Parallel track: GodotSteam spike, 5 missing GDDs, owner-question batch, /architecture-review ADR-0009..0015
- Next: /qa-plan sprint before implementation. Nothing committed
<!-- QA-PLAN: 2026-12-16 | System: sprint-001 | Plan written: production/qa/qa-plan-sprint-001-2026-12-16.md -->

## Session Extract — /architecture-review 2026-12-16 (ADRs 0009-0015)
- Verdict: CONCERNS (all seven Accepted; no gaps)
- Requirements: 25 total — 20 covered, 5 partial, 0 gaps
- New TR-IDs registered: 9 (ADR-0001's baseline: TR-retro-rendering-001..008, TR-shade-sweet-spots-003); registry v5, 130 entries, validate clean
- GDD revision flags: None
- Top ADR gaps: C1 Depends On cycle 0012<->0013<->0015 (0014 blocked); C2 amendment notes never folded into Key Interfaces of ADR-0002/0003/0007 (hits Sprint 1 EH-003, SC-003, SC-007); modules/core.md reference missing (ADR-0013)
- Report: docs/architecture/architecture-review-2026-12-16-adr-0009-0015.md; C1 logged in docs/consistency-failures.md. Nothing committed
- 2026-12-16: review C2 fixed (owner approved): amendment notes folded into Key Interfaces of ADR-0002 (Main _ready/_process/shutdown, exit_game, Session.has_stop), ADR-0003 (transition_phase_changed, register_quip_player), ADR-0007 (ADR-0013 Scene Flow calls, on_area_ready, &"join", AreaRoot exports from 0009/0010). Report gained "Addressed after the review". Sprint 1 EH-003 now tests against a table with transition_phase_changed. Story files NOT edited: SC-003 ACs do not yet name has_stop (add it, or leave it to the first SaveLoad story); SC-007 ACs cover the MVP close-request path, which ADR-0002 still names. Open: C1, N1, E2, architecture.md items. Nothing committed
- 2026-12-16: SC-003 gained a has_stop AC + implementation note ("any scope counts"); QA plan SC-003 section +2 tests (sprint ~66). Nothing committed
- 2026-12-16: SC-001 implemented (owner approved changeset): Session master seed + derive_seed/draw_master_seed + close_registration (ADR-0002 Key Interfaces note, Main calls it), error paths; tests/unit/session/session_streams_test.gd 11/11; suite 35/35; headless boot clean. Story Status still Ready (no /story-done run); sprint-status.yaml untouched. Nothing committed
- 2026-12-16: SC-004 implemented (owner approved): register_command build-time-only + duplicate refusal, request drops unknown kind / non-plain args (GameCommand.is_plain), drain_commands documented; session_commands_test.gd 12/12; suite 47/47; boot clean. Status still Ready (no /story-done). Nothing committed
- 2026-12-16: SC-005 implemented (owner chose the full conversion): Main.build runs mvp_build_list through run_build_list (setup before add_child, RefCounted held, build_order, stop on data error); RetroFrame resize hook -> _ready; tests/integration/session/main_build_order_test.gd 8/8; suite 55/55; headless boot clean; loop capture 13/13 + 13 shots in production/qa/evidence/sprint-001/sc-005/. Status still Ready. Nothing committed
- 2026-12-16: SC-008 implemented (owner approved): src/areas/services.gd doc comments (bind rule, per-field; frame = pre-alpha addition owed an ADR-0007 amendment, ADR not edited); tests/unit/session/services_bind_test.gd 5/5; suite 60/60; boot clean. File left at src/areas/ (story listed src/session/). Status still Ready. Nothing committed
- 2026-12-16: EH-001 done in code (owner approved): tests/unit/event_hub/event_hub_dispatch_test.gd 9/9 (suite 69/69); ADR-0003 items 1-5 verified on 4.7.2, Verification Result row added; finding: float silently truncates to an int listener, wrappers are the type boundary; get_argument_count reliable for EH-005. Parse-time literal test dropped (gdUnit counts parse errors). Status still Ready. Nothing committed
- 2026-12-16: EH-002 done in code (owner approved; owner kept rarity_index + pond, ADR-0003 amended): catch_result.gd strict from_dict; catch_result_round_trip_test.gd 10/10; suite 79/79; boot clean. Status still Ready. Nothing committed
- 2026-12-16: EH-003 done in code (owner approved; owner added focus_changed/stash_changed/message_posted to ADR-0003): event_hub.gd regenerated from the table (64 signals, +8); event_hub_signals_test.gd 6/6; suite 85/85; boot clean; loop capture 13/13 in production/qa/evidence/sprint-001/eh-003/. message_posted free English text = localization owed. Status still Ready. Nothing committed. Sprint 1 Must Haves all code-complete
- 2026-12-16: EH-006 done in code (owner approved, with empty EventHub.setup()): Main hub step calls setup; Main.make_services(); ADR-0003 lists setup(); main_builds_event_hub_test.gd 6/6; suite 91/91; boot clean; loop capture 13/13 in production/qa/evidence/sprint-001/eh-006/. Status still Ready. Nothing committed
- 2026-12-16: SC-003 done in code (owner approved): Session time docs, has_stop (any scope), is_time_stopped removed; session_game_time_test.gd 10/10 replaces session_time_test.gd (deleted); suite 98/98; boot clean. Status still Ready. Nothing committed. Sprint 1: only SC-007 (Nice) left
- 2026-12-16: SC-007 done in code (owner approved; owner chose shutdown at frame start): Main auto_accept_quit=false, close request -> next _process runs shutdown (teardown reverse, free reverse, quit_game); main_shutdown_test.gd 8/8; suite 106/106; boot clean; real quit check (window + pause-menu Quit) exit 0, no errors, in production/qa/evidence/sprint-001/sc-007/ (logs as .txt, since .gitignore drops *.log). Exit order verified (ADR-0002 item 2). Sprint 1: all 10 stories code-complete. Not committed
- 2026-12-16: PR opened (owner asked): https://github.com/CopeAesthetic/Catch-Burn/pull/1 test/adr-0001-acceptance-checks -> setup/studio-template (repo has no main), 8 commits, 0 checks (no CI). Not bound in the app (gh not installed). Not merged

- 2026-12-20: systems-index.md synced — rows 14, 15, 21, 23, 25, 28, 30 now link their GDDs with each file's status (24 Approved, 4 In Review, 1 Needs Revision, 1 In Design); tracker adds Alpha 4/4 and Full Vision 1/1 rows; Next Steps adds the re-review list. Uncommitted.
- 2026-12-20: approval pass done. Pond & Area Travel, Lost Legends, Cosmetics, Flip Phone & FishMail, Home & Dock Menus, Multiplayer all APPROVED at /design-review (lean, fresh-context subagents); review logs updated (flip-phone and multiplayer logs created); index rows 14/15/23/25/28/30 Approved, 30/30. Owner decisions 2026-12-20: held trip stops new bites; failed overnight load keeps the day; fallback code = lobby ID + 6 symbols. Open: Flip Phone Confirm for non-money ops. Uncommitted.
- 2026-12-20: owner decision — Flip Phone: Fly and Send home open a Confirm (focus Not yet); Stay, Go Fishin'?, Close the pond do not. Applied to rule 4, States, AC-19, AC-21; log and index updated. Uncommitted.
