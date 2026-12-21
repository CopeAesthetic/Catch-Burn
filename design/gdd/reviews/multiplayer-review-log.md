# Multiplayer — Design Review Log

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 3 | Recommended: 18
Summary: First review. The session model, join checks, host authority, per-player loop and friendslop rules are consistent with ADR-0015 and Save/Load rules 12–18 and serve Pillar 5 without touching solo play. Three items blocked: the GDD said a guest's game writes nothing and left Open Question 1 open although the owner decided on 2026-12-18 that the Cosmetics wardrobe travels; it still named the guest's leave item "Head home" against Flip Phone's "Bounce"; and Formula 3's clock target never advanced between syncs, so the guest clock lagged and could stop and start. The 18 recommended items closed specification gaps; two needed owner choices.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Rules 6, 7, 17 / AC-11 / OQ1: guest writes vs the travelling wardrobe (applied 2026-12-20; AC-11b)
- [BLOCKING] Rule 7 / owed edit 15 / OQ5: "Bounce" (applied)
- [BLOCKING] Formula 3: guest clock target advances with `since_sync_s` (applied; AC-18 steady-trace check)
- [RECOMMENDED] Rules 3, 4 / Formula 1: public lobby search lets strangers join (applied, owner decision 2026-12-20: the code is checked on join, or a Steam invite / Join Game; raw-ID entry dropped; AC-06b)
- [RECOMMENDED] Steam offline mode (applied, owner decision 2026-12-20: no co-op, "No signal.", Join a friend hidden)
- [RECOMMENDED] 16 further specification gaps (Formula 1 retries; clean leaves; "another player is connected"; rule 5's host-with-no-guests case; Dependencies; Stash; bump poses; ADR-0015 tensions; shouts; input contexts; host save failure; pond-level join; guest put-in prompt and the queued trip; outcome events; AC gaps; Player Fantasy and Tuning Knobs) (applied)
- [NICE-TO-HAVE] 9 items (applied)
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: docs/architecture/adr-0015-net-transport-and-replication.md 10a7c9f4ec52014eaac524cbfcb8f2c8043399c2
Reviewed-Content-Hash: docs/architecture/adr-0002-game-composition-session-and-game-time.md 9ce0b116bf23594272111ed2623680f031c51a98
Reviewed-Content-Hash: docs/architecture/adr-0007-scene-structure-and-transitions.md 84dbcdd564ab41463c2ac83e3ecd26b5323f1a92
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 2ccceb3152743f5a3fde0ae17167661d5374de35
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 4f62d2de4dc28388290660abb20c0cbe11fd5659
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/bite-timing.md 2f9dcb608b90c2d01b3941a4c57a0532cc06605d
Reviewed-Content-Hash: design/gdd/gear-item-database.md acb3cf4f36edb607264e83e57c14a97d2e123def
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8

> multiplayer.md is left unstamped: it was revised after this verdict, so the next run does a full re-review. Siblings revised in this same pass are left out.

## Review — 2026-12-20 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: XL
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 0 | Recommended: 6
Summary: Second review. All three prior blockers are resolved: the wardrobe is the guest's one take-home with the slot files byte-identical (AC-11b), the guest's leave item is "Bounce", and Formula 3's target advances with `since_sync_s` (worked example verified: 0.9×, 1.4×, ~1.58×, 0.39 s left after 10 s). The 18 prior recommendations were applied. Remaining items were recommended, not blocking: the raw-lobby-ID fallback code let a lobby-list reader join; check 1's invite exemption was trusted from the client; "Opening…" had no timeout; the held-trip cast gate had no rule for how a guest learns of it or for the cast race; check 4's table row disagreed with the Edge Cases; owed edit 13 missed Save/Load rule 17.
Prior verdict resolved: Yes (3/3 blocking, 18/18 recommended)
Findings:
- [RECOMMENDED] Formula 1 fallback code — owner decision 2026-12-20: the lobby ID followed by the 6-symbol code, checked in the handshake (applied after approval; rule 4, Formula 1, AC-05, AC-06, OQ4, owed edit 12, UI row)
- [RECOMMENDED] Check 1: invite origin trusted only by a host-verifiable signal; until found, Steam friends only (applied after approval)
- [RECOMMENDED] `open_timeout_s` (20 s, 10–60) bounds Opening, raising `pond_open_refused(steam_failed)` (applied after approval; Formula 4, Tuning Knobs, AC-03)
- [RECOMMENDED] Rule 13: `trip_held` broadcast, the host cancels a late cast (applied after approval; AC-24)
- [RECOMMENDED] Check 4 refuses a Steam ID already in the session (applied after approval; AC-09)
- [RECOMMENDED] Owed edit 13: Save/Load rule 17 "without writing any save" (applied after approval)
- [NICE-TO-HAVE] 63 %; clear zone ±(`join_spacing_m` + 1) m; Casting & Tangle row; AC-24 drop cases; second "Go Fishin'?" answers at once; Last Verified (applied after approval). Formula 3 host-hitch note (not applied)
Reviewed-Content-Hash: design/gdd/multiplayer.md fa94f7286d9c63c23a8657ab43edf6902fac1c21
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: docs/architecture/adr-0015-net-transport-and-replication.md 10a7c9f4ec52014eaac524cbfcb8f2c8043399c2
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 2ccceb3152743f5a3fde0ae17167661d5374de35
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 4f62d2de4dc28388290660abb20c0cbe11fd5659
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd

> The multiplayer.md hash is of the document as approved; the fixes above were applied after this APPROVED verdict and are not re-reviewed. Siblings still in this pass are left out.
