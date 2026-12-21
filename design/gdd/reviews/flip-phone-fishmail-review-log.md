# Flip Phone & FishMail — Design Review Log

> The first two reviews (2026-12-18 and 2026-12-19) were not logged to this file; the GDD's Status line and its "design review" / "second design review" markers are their only record. Both were NEEDS REVISION and all their items were applied.

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 1 | Recommended: 8
Summary: Third review of the 2026-12-19 revision. Every prior blocker is resolved (midnight grace, the outcome-event seam, Waiting before `request`), and all registry values agree (0 conflicts across 19 matched lines). One new blocker: the GDD never took Lost Legends' owed edit 11 — the Ask Unc request lacked `legend_route`, AC-17 asserted an exact request that ruled it out, and there was no "they're awake" Unc message. The recommended fixes covered a Turn & Burn state-table gap, Shop's seven card states, an undefined clickable keypad, Chill Meter wrongly listed as a non-dependency, FishMail's back-navigation, the handheld's size against "never covers the centre", default-focus fallbacks and an unmeasurable AC-38.
Prior verdict resolved: Yes (checked against in-doc markers)
Findings:
- [BLOCKING] Detailed Design rules 10 and 21 / AC-17 / Dependencies: Lost Legends' `legend_route` and "they're awake" message missing (applied 2026-12-20, owner decision: the riddles ride on Unc's `area_completed` text; seventh Ask Unc field; AC-17 and AC-29 extended)
- [RECOMMENDED] States and Transitions: a Saving state for Turn & Burn's async write (applied; AC-23 extended)
- [RECOMMENDED] Rule 12 / AC-20: Shop's seven card states (applied)
- [RECOMMENDED] Rule 4: what a keypad click does (applied, owner decision 2026-12-20: beep and speed dial, never amounts; Shop (Jane) UI line edited)
- [RECOMMENDED] Dependencies: Chill Meter & Smoking is a soft dependency; Inventory row reads the Cooler (applied)
- [RECOMMENDED] Rule 23: FishMail's navigation (applied)
- [RECOMMENDED] Visual/Audio / AC-37: the handheld never contains the screen centre (applied)
- [RECOMMENDED] Rule 4: default-focus fallback (applied)
- [RECOMMENDED] AC-38 measurable (applied)
- [NICE-TO-HAVE] 11 items: status dates, quit as a forced exit, Confirm → Closed on `phone`, wake texts up to three, ADR-0012 cross-reference, quick reference (applied); guest Joe wording, retry after a timeout, UX spec path, contact labels, performance note (open)
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md a224d7d9a93b0f517947e4c1b9023b4b76e1ed16
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 2ccceb3152743f5a3fde0ae17167661d5374de35
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 5c0316bca78f7ac33e4ace35b224d1d7a0b76a45
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/audio.md 9bb4a49983583d236f920dc9bee03c79e9182e68
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: docs/architecture/adr-0002-game-composition-session-and-game-time.md 9ce0b116bf23594272111ed2623680f031c51a98
Reviewed-Content-Hash: docs/architecture/adr-0008-save-section-registry-and-state-ownership.md 9b22e2c49254c0010ec1aa519c476cc05299a6cb
Reviewed-Content-Hash: docs/architecture/adr-0011-hud-and-ui-layer.md 3f3a1653776b1fc0608aa6dd0b54a8afa012a052
Reviewed-Content-Hash: docs/architecture/adr-0012-save-file-format-atomic-write-and-threading.md be803859f862a9ad8e336c9704143968cd6b2975
Reviewed-Content-Hash: docs/architecture/adr-0015-net-transport-and-replication.md 10a7c9f4ec52014eaac524cbfcb8f2c8043399c2

> flip-phone-fishmail.md is left unstamped: it was revised after this verdict, so the next run does a full re-review. Siblings revised in this same pass (Travel, Shop (Jane), Multiplayer, Lost Legends, Home & Dock Menus, Cosmetics, the systems index) are left out.

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 1 | Recommended: 4
Summary: Fourth review, of the 2026-12-20 revision. All 9 items from the third review are resolved (Lost Legends' `legend_route` and riddles on the `area_completed` text, the Saving state, Shop's seven card states, the keypad, Chill Meter as a soft dependency, FishMail navigation, the screen centre, the focus fallback, AC-38); the registry has 0 conflicts across 40 lines. One new blocker came from a same-day sibling change: Travel and Multiplayer now hold a host's trip while anyone has a fish on, and the phone's Waiting and 5 s timeout told the host to "Try again", which would cancel that held trip. The recommended items were mostly Multiplayer's unapplied owed edit 15 ("Opening…" exemption, event names, offline "No signal.", Open Question 5), plus Fly's allowed places and an AC for keypad clicks.
Prior verdict resolved: Yes (9/9)
Findings:
- [BLOCKING] Rules 5, 11 / Formula 6 / AC-19: a held Fly against Waiting and the timeout (applied: `held`/`departing` outcome, held line and Stay, owed item 17 to Travel)
- [RECOMMENDED] Multiplayer owed edit 15: "Opening…" exempt from the timeout, outcome event names, AC-21b, OQ12 partly closed (applied)
- [RECOMMENDED] Steam offline mode reads "No signal."; OQ5 narrowed (applied)
- [RECOMMENDED] Fly allowed On foot anywhere on a home level (applied)
- [RECOMMENDED] Keypad click AC-6b (applied)
- [NICE-TO-HAVE] Last Updated; sibling statuses; rule 5 Buy row rules 6, 13; owed edit 11 adds Chill Meter (applied). Interactions rows for Lost Legends/Chill, Fishing Log edit citation, "pending tick" naming, UX spec path (not applied)

> Doc left unstamped: it was revised after this verdict, so the next run re-reviews it in full.

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 1 | Recommended: 2
Summary: Fifth review, of the 2026-12-20 revision. All 5 items from the fourth review are in the text (held Fly outcome, Multiplayer's owed edit 15, Steam offline "No signal.", Fly On foot on any home level, AC-6b), and the registry has 0 conflicts across 55 matched lines. One new blocker followed from B1's own fix: Stay re-sent Fly, but Travel defined no outcome for that cancel, so the page would wait out the timeout and show "No answer. Try again.", even in solo; and Joe learned of a hold only from the outcome, so a reopened page showed plain Fly. The recommended items were the "Go Fishin'?" bound (Multiplayer's 20 s `open_timeout_s` and its `steam_failed` line) and a guest's Fly line.
Prior verdict resolved: Yes (5/5)
Findings:
- [BLOCKING] Rules 5, 11 / owed item 17 / AC-19: Stay's `dropped` outcome; Joe reads Travel's trip state on open and on change; Fly dimmed while a Map Go is held (applied; Travel's Flip Phone row takes the outcome and trip state)
- [RECOMMENDED] Formula 6 / Waiting / rule 13 / AC-21b: "Go Fishin'?" bounded by `open_timeout_s`; "Opening…" on a reopened page (applied)
- [RECOMMENDED] Rule 11 / AC-19: a guest's Fly reads "[host] picks the pond", dimmed (applied)
- [NICE-TO-HAVE] Sibling statuses to Approved; fallback code shown whole; one request with `held` then `departing` (applied). Interactions rows for Lost Legends/Chill, UX spec path, "pending tick" (carried over, not applied)

> Doc left unstamped: it was revised after this verdict, so the next run re-reviews it in full.

## Review — 2026-12-20 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 0 | Recommended: 4
Summary: Sixth review, of the 2026-12-20 revision. All 3 items from the fifth review are in the text and agree with the siblings: Stay's `dropped` outcome and the readable trip state (Travel's Flip Phone row), every Fly dimmed during a held Map Go, "Go Fishin'?" bounded by Multiplayer's 20 s `open_timeout_s` with its `steam_failed` line and "Opening…" on reopen, and a guest's "[host] picks the pond". The registry has 0 conflicts across 18 matched lines plus 6 values checked by hand. The recommended items are ambiguities in the new trip-hold UI: a guest's line during a hold, other areas' Fly while a Fly is held, where "[name]" comes from, and which operations other than money ones open a Confirm (owner decision).
Prior verdict resolved: Yes (3/3)
Findings:
- [RECOMMENDED] Rule 11 / AC-19: a guest's Joe ignores the hold ("[host] picks the pond" wins) (applied after approval)
- [RECOMMENDED] Rule 11 / AC-19: while a Fly is held, other areas' Fly items are dimmed with the held line (applied after approval)
- [RECOMMENDED] Rule 11 / owed item 17 / Interactions: the source of "[name]" in the held line (applied after approval; owed to Travel)
- [RECOMMENDED] Rule 4 / States / AC-19: which non-money operations open a Confirm — owner decision 2026-12-20: Fly and Send home, focus on Not yet (applied after approval)
- [NICE-TO-HAVE] Forced-exit row omits quit and the trip's scene load (applied after approval); a reopened Jordan page misses the open-failed line; Travel's stale statuses and missing `dropped` AC (owed to Travel); Interactions rows for Lost Legends/Chill, UX spec path, "pending tick" (carried over)
Reviewed-Content-Hash: design/gdd/flip-phone-fishmail.md 5cd412c96fa34be198e480555537570d5557fb5f
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/pond-area-travel.md 79ae116e298a842ca3585b550a2948ce3b8107d9
Reviewed-Content-Hash: design/gdd/multiplayer.md 184045da23119af1da1cd136b8be16010def76f4
Reviewed-Content-Hash: design/gdd/lost-legends.md 0511a5fd4068ed82b5c0c966de9ecb7efc8db6b6
Reviewed-Content-Hash: design/gdd/shop-jane.md 5b24a0a0bd5838f0afdde3a2b6bb44ff5bd998e1

> The flip-phone-fishmail.md hash is of the document as approved; the fixes above were applied after this APPROVED verdict and are not re-reviewed.
