# Milestone: Alpha — Full North East

> **Status**: ACTIVE — approved by the owner 2026-12-16. All values once marked [PROPOSED] were
> approved as written. Items marked **[OWNER DECISION]** are still open.
> Sources: `design/gdd/systems-index.md` (Priority Tiers, Alpha row), `design/game-brief.md`
> (Build order, Release path, Out of scope), `design/catch-n-burn/content-areas-fish-strains.md`
> (Area 1), `project.yaml` (performance, platform), `production/epics/index.md`,
> `production/qa/evidence/prealpha-2026-12-16/README.md`.

## Overview

- **Target Date**: **[OWNER DECISION]**. No story is Done yet, so there is no velocity to estimate from. Set it after the first sprint (`/sprint-plan`, then `/estimate`).
- **Type**: Alpha
- **Duration**: To be set with the target date
- **Number of Sprints**: To be set with the target date

## Milestone Goal

Every mechanic in the game exists and works in rough form, across the whole North East:
all four ponds, the 40 fish, the 16 strains, Jane's shop, travel between ponds and the Lost Legends victory lap.
2–4 friends can also play together in drop-in co-op.
Placeholder art, greybox ponds and placeholder audio are fine.
At the end, a player can install an exported Mac (and Windows) build, start a New Sesh, play
through the North East to its Lost Legends, quit, and Repack where they left off. Friends can
join that session over Steam. This is the build that answers "is the whole game fun, solo and
with friends, not just one pond?"

### Decided 2026-12-16: co-op is in this milestone

The owner chose to put co-op in Alpha, following the systems index ("Alpha: Full North East,
then co-op"; Multiplayer row, Priority Alpha). Inside the milestone the order still holds:
single-player North East first (Phases 1–2), then co-op (Phase 3). The one exception is the
GodotSteam transport spike, which runs early because it is the biggest unknown (see Risk Register).

The brief's *Release path* was updated to match on 2026-12-16: multiplayer now sits in the
alpha, ahead of the Steam Playtest beta.

## Success Criteria

The milestone is complete only when all of these are met.

- [ ] The Vertical Slice is done first: every Must Ship row in Phase 1 below is Done, and `/gate-check` Technical Setup → Pre-Production and Pre-Production → Production have passed (or CONCERNS was accepted).
- [ ] All 4 North East ponds can be travelled to from the shack Map, and each has its 9 catchable fish and its Lost Legend.
- [ ] All 40 North East fish can be caught by the real rules, with no debug toggle. That includes the 4 Lost Legends, which open once the area's other 36 fish are logged.
- [ ] All 16 North East strains can be got by the real rules (strains-unlock-chain.md). That covers Reggie, Home Grown and Top Shelf for each pond, and Straight Fire from each pond's Lost Legend.
- [ ] Jane's shop sells gear and items, and Drunk / beer works.
- [ ] Save to disk: quit at any point, then Repack restores the game (ADR-0012).
- [ ] The main menu, the intro and the push-off and climb-out cutscenes work. Placeholder art is OK.
- [ ] Audio is in: buses, cues, ambience and the per-area music slot. Placeholder tracks are OK.
- [ ] There is an exported, launchable build for macOS, plus Windows if the owner decides it is in (see Dependencies).
- [ ] 2–4 players can play host-authoritative drop-in co-op on the host's pond. A guest joins with the host's Steam lobby code (shown in Jordan on the Flip Phone, or via Join a friend on the main menu) and can leave at any time without breaking the host's game.
- [ ] Co-op saves follow the brief: catches, cash and unlocks belong to the host's save, and a guest's own save is untouched (ADR-0008, ADR-0012, ADR-0015).
- [ ] In co-op, every core loop step works for each player: cast, bite, the 1.5 s hook-set, the needle, smoking, eating, the Drop Box and sleep. That includes the hook-set allowance ADR-0015 sets for a guest.
- [ ] Co-op moments work in rough form: passing a joint between kayaks, kayak bump and tip, and seeing a friend YAK LOCKED.
- [ ] Every Must Ship story is marked Done with the evidence its type requires: unit tests for Logic, screenshots in `production/qa/evidence/` for UI and Visual.
- [ ] CI runs the gdUnit4 suite on every push and PR, and it passes.
- [ ] All S1 and S2 bugs resolved.
- [ ] Performance within budget on target hardware (see Quality Gates).
- [ ] Build stable for 3 consecutive days of play with no new S1 bug.

## Feature List

Story counts are from `production/epics/index.md` (2026-12-16). "Built (pre-alpha)" means code
exists from the pre-alpha build, but the stories are not yet marked Done.

### Must Ship — Phase 1: finish the Vertical Slice (Home + Lil' Puffin' Pond)

| Feature | Design Doc | Owner | Sprint Target | Status |
|---------|-----------|-------|--------------|--------|
| Foundation epics: Session, Event Hub, Settings & Input, Day/Night & Sleep, Fish DB, Gear DB, Retro Rendering | the epics' GDDs / ADR-0002, 0003 | gameplay / engine programmers | TBD | Built (pre-alpha); stories not Done |
| Core and Feature loop: Player Controller, Interaction, Shade, Inventory, Fishing Log, Casting, Bite, Needle, Chill Meter, Strains, Economy, Deliveries | the epics' GDDs | gameplay-programmer | TBD | Built (pre-alpha); stories not Done |
| Save/Load: file on disk, atomic write | save-load.md, ADR-0012 | engine-programmer | TBD | Not started (in-memory only) |
| Scene Flow: background loading, push-off and climb-out cutscenes, skip hold | scene-flow-loading.md, ADR-0007, ADR-0013 | engine-programmer | TBD | Partial; stories 012–013 blocked on VS scope (unblocked by this milestone) |
| Main Menu & Intro: New Sesh, Repack, settings, placeholder intro | main-menu-intro.md | ui-programmer | TBD | Not started |
| Audio: buses, cues, ambience, music slots | audio.md, ADR-0014 | sound-designer, gameplay-programmer | TBD | Not started |
| HUD & Catch Banner on the accepted ADR-0011 | hud-catch-banner.md, ADR-0011 | ui-programmer | TBD | Built ahead of the ADR; rework expected |
| Hunger, Munchies & **Drunk** (beer) | hunger-munchies-drunk.md | gameplay-programmer | TBD | Hunger and Munchies built; Drunk not started |
| Retro Rendering: per-vertex lights, interior light switch | retro-rendering.md, ADR-0009, ADR-0010 | technical-artist | TBD | Not started |
| Finished shack interior and its interactables, plus the dock objects | game brief (Home); art bible | level-designer, art-director | TBD | Greybox only |
| **Flip Phone & FishMail**: The Guy, Jimmy and Unc working | **no GDD** (index row 25) | ux-designer, game-designer | TBD | Not designed |
| **Home & Dock Menus** | **no GDD** (index row 28) | ux-designer | TBD | Not designed (pre-alpha has rough Dock screens) |

### Must Ship — Phase 2: Alpha systems and full North East

| Feature | Design Doc | Owner | Sprint Target | Status |
|---------|-----------|-------|--------------|--------|
| **Pond & Area Travel** and the shack Map | **no GDD** (index row 14) | game-designer | TBD | Not designed |
| **Shop (Jane)** | **no GDD** (index row 21) | economy-designer, ux-designer | TBD | Not designed |
| **Lost Legends** | **no GDD** (index row 15) | game-designer | TBD | Not designed |
| Ponds 1-2, 1-3 and 1-4 as greybox scenes: Lake Winnipe-SMOKE-ee, The Connecti-KUSH River, Lake Champ-BLAZE | content-areas-fish-strains.md, Area 1 | level-designer | TBD | Not started |
| North East fish data: 40 entries (30 new) | content-areas-fish-strains.md; fish-database-spawn-tables.md | systems-designer | TBD | 10 of 40 in `data/content/fish.json` |
| North East strain data: 16 entries (12 new) | content-areas-fish-strains.md; strains-unlock-chain.md | systems-designer | TBD | 4 of 16 in `data/content/strains.json` |
| Gear catalogue numbers: lines, lures, The Unc Stick | gear-item-database.md, OQ2 | economy-designer | TBD | Blocked (story gear-014); owner and content work owed |
| Exported build: export presets, then `commands.build` set | ADR-0001 (platform) | devops-engineer | TBD | No export presets |
| CI test workflow `.github/workflows/tests.yml` | coding-standards.md, CI/CD Rules | devops-engineer | TBD | Missing |

### Must Ship — Phase 3: co-op

| Feature | Design Doc | Owner | Sprint Target | Status |
|---------|-----------|-------|--------------|--------|
| **Multiplayer GDD** | **no GDD** (index row 30); brief, Multiplayer (friendslop) | game-designer, network-programmer | Early: alongside Phase 2 design | Not designed |
| **GodotSteam transport spike**: verify every GodotSteam behaviour ADR-0015 marks NOT SOURCEABLE, on Godot 4.7.2 | ADR-0015 | network-programmer | **Early: during Phase 1**, so a failure is known before Phase 3 is planned | Not started |
| Multiplayer epic and stories (`/create-epics`, `/create-stories`) | Multiplayer GDD, ADR-0015 | producer | After the GDD | No epic yet |
| `NetSession` behind `Session.request`; host authority over shared state; each player's own body and minigames | ADR-0002, ADR-0015 | network-programmer | TBD | Not started |
| Steam start-up, lobby, session code, join and leave | ADR-0015; brief | network-programmer | TBD | Not started |
| Join a friend on the main menu; Jordan (Homie) on the Flip Phone shows the code | main-menu-intro.md; Flip Phone GDD | ui-programmer | TBD | Provisional in Main Menu GDD |
| Co-op saves: joins, leaves, guest records by Steam ID | save-load.md, ADR-0008, ADR-0012, ADR-0015 | engine-programmer | TBD | Not started |
| Co-op pass on every gameplay epic: replicate state and events per ADR-0015 | each epic's GDD | gameplay-programmer, network-programmer | TBD | Not started; the pre-alpha keeps the ADR-0002 player seam |
| Co-op scene transitions (each player's own push-off, climb-out and Travel) | scene-flow-loading.md (co-op OQs), ADR-0007 | engine-programmer | TBD | Provisional in Scene Flow GDD |
| Passing a joint, kayak bump and tip, seeing a friend YAK LOCKED | Multiplayer GDD; ADR-0006 (`apply_push`) | gameplay-programmer | TBD | Not started |

### Should Ship (Planned but Cuttable)

| Feature | Design Doc | Owner | Sprint Target | Cut Impact | Status |
|---------|-----------|-------|--------------|-----------|--------|
| Proximity voice chat | Multiplayer GDD | network-programmer, audio-director | TBD | Friends use Discord instead; the fiction loses some charm but every mechanic still works | Not started |
| "FISH ON" shout emotes | Multiplayer GDD | gameplay-programmer | TBD | Fewer friendslop moments; no mechanic lost | Not started |
| Real (non-greybox) art for ponds 1-2 to 1-4 | art bible | art-director | TBD | Alpha reads as greybox; fine for a mechanics milestone | Not started |
| Per-area music track (not placeholder) | audio.md | audio-director | TBD | Placeholder plays instead | Not started |
| Windows export, if the owner defers the Windows PC decision | ADR-0001 1b, 2 | devops-engineer | TBD | Mac-only alpha | Waiting on owner |

### Stretch Goals (Only if Ahead of Schedule)

| Feature | Design Doc | Owner | Value Add |
|---------|-----------|-------|----------|
| Cosmetics (index row 23, Full Vision) | none yet | game-designer | Milestone rewards for finishing ponds; makes the North East loop feel complete |
| Mid Atlantic, Pond 2-1, as a travel test beyond the area | content-areas-fish-strains.md, Area 2 | level-designer | Proves area-to-area travel and the +25% ticket price |

### Out of scope

- More than 4 players; cross-save of guest progress (brief, Out of scope for 1.0).
- Every area except the North East.
- Final cutscene art (the intro stays a placeholder).
- Linux and Steam Deck (owner decision 2026-12-14: Mac and Windows first).
- The Steam page and Steam Playtest. Those come after this milestone.

## Quality Gates

| Gate | Threshold | Measurement Method |
|------|-----------|-------------------|
| Crash rate | 0 crashes in a full in-game week, played through on each target | Manual soak (`/soak-test`) |
| Frame rate | 60 fps (16.67 ms) at 1080p on min-spec M1 Mac and GTX 1060-class PC | `/perf-profile` on target hardware (`project.yaml` performance) |
| Load time | Loading screen at least 1.5 s (`load_min_s`); Repack under 10 s on min spec; no transition hits the 60 s watchdog | Timed transitions (scene-flow-loading.md formulas) |
| Critical bugs | 0 open S1 | Bug reports (`/bug-triage`) |
| High-severity bugs | 0 open S2 | Bug reports |
| Test coverage | Every Logic story has a passing unit test; the gdUnit4 suite is green in CI | gdUnit4 report, `/test-evidence-review` |
| Visual evidence | Every UI and Visual story has a retained screenshot in `production/qa/evidence/` | `/test-evidence-review` |

## Risk Register

| Risk | Probability | Impact | Mitigation | Owner | Status |
|------|------------|--------|-----------|-------|--------|
| Five systems have no GDD: Flip Phone, Home & Dock Menus, Travel, Shop, Lost Legends. Design time is unbudgeted. | High | High | Design them first, in parallel with Phase 1 engineering; use `/quick-design` where the scope is small | game-designer | Open |
| The pre-alpha code was built before the stories. Closing stories may surface rework, especially the HUD against ADR-0011. | Medium | Medium | Run `/story-readiness` and `/code-review` per epic before marking Done | lead-programmer | Open |
| Unanswered owner questions block stories: 10 Blocked stories, ADR-0005 amendment, Day/Night OQ13, Gear OQ2 | Medium | Medium | Batch the questions into one owner session early in Phase 1 | producer | Open |
| Mac signing and notarisation not decided, so testers can't open the build | Medium | High | Decide before the first external hand-off | release-manager | Open |
| The cross-GDD review covered only 8 of the 23 approved GDDs, so system-to-system conflicts may surface in play | Medium | Medium | Run `/review-all-gdds` before Phase 2 design starts | game-designer | Open |
| GodotSteam on Godot 4.7 is untested, with no reference (ADR-0015, Knowledge Risk HIGH) | High | High | Run the transport spike during Phase 1. If it fails, fall back to ENet (ADR-0015 already names it as the fallback) and re-plan Phase 3 | network-programmer | Open |
| Co-op touches every gameplay system, so replication added late causes rework across 25 epics | Medium | High | Every Phase 1–2 story keeps ADR-0002's rules (`request`, slots, plain values; no singleton state). `/code-review` checks this before a story is marked Done | lead-programmer | Open |
| Co-op is hard to test alone: it needs 2–4 machines and Steam accounts | High | Medium | Use ENet on local instances for day-to-day tests; Steam only for the spike and the milestone playtests | qa-lead | Open |
| Co-op makes the milestone much bigger (it is rated L), so the target date slips | High | Medium | Phase 3 rows can be re-planned at the Phase 2 midpoint review; proximity voice and emotes are already Should Ship | producer | Open |

## Dependencies

### Internal Dependencies

| Feature | Depends On | Owner of Dependency | Status |
|---------|-----------|-------------------|--------|
| Pond & Area Travel | Scene Flow Travel kinds (provisional), Economy ticket price, Fishing Log | engine-programmer, economy-designer | Provisional in Scene Flow GDD |
| Lost Legends | Pond & Area Travel, Strains, Fishing Log, Bite Timing (`lost_legend_due`) | game-designer | Travel not designed |
| Shop (Jane) | Economy, Gear DB (catalogue numbers, OQ2), Inventory, Deliveries | economy-designer | Gear OQ2 open |
| Flip Phone & FishMail | Economy, Shop, Deliveries, Fishing Log, Travel | ux-designer | Shop and Travel not designed |
| Ponds 1-2 to 1-4 | Pond & Area Travel; Fish DB spawn tables; Shade Sweet Spots | level-designer | Waiting on Travel GDD |
| Every story marked Done | `/architecture-review` of ADR-0009..0015; ADR-0001's 9 TRs registered | technical-director | Owed |
| Co-op (Phase 3) | Multiplayer GDD; the transport spike; every gameplay epic Done solo | game-designer, network-programmer | Not started |
| Join a friend and Jordan's session code | Multiplayer GDD; Flip Phone GDD | ux-designer | Neither designed |

### External Dependencies

| Dependency | Provider | Status | Risk if Delayed |
|-----------|---------|--------|----------------|
| Apple Developer ID, for signing and notarising the Mac build | Apple | **[OWNER DECISION]** | Testers can't open the build without Gatekeeper workarounds |
| A Windows PC for building and testing (ADR-0001 1b, 2) | Owner | **[OWNER DECISION]** | Windows build untested; it moves to Should Ship |
| Godot 4.7.x export templates | Godot | Not installed / not checked | No exported build |
| GodotSteam GDExtension, a build that works with Godot 4.7.2 | GodotSteam project | No reference; untested on 4.7 | Fall back to ENet; no Steam lobby codes |
| A Steam app ID for lobbies. Options: pay the $100 Steam Direct fee early (the brief plans it for after alpha), or develop on Steam's shared test app ID. **[OWNER DECISION]** | Valve | Not started | Steam start-up and lobby codes cannot be tested |
| 2–4 machines and Steam accounts for co-op playtests | Owner and testers | Not arranged | Co-op is only tested on one machine |

## Review Schedule

| Date | Review Type | Attendees |
|------|-----------|-----------|
| End of the transport spike | Go or no-go on GodotSteam, otherwise ENet | Owner, network-programmer, technical-director |
| End of Phase 1 | `/gate-check` Pre-Production → Production; vertical slice playtest (`/playtest-report`) | Owner, producer |
| Midpoint of Phase 2 | `/milestone-review` early progress check | Owner, producer |
| Before alpha sign-off | `/smoke-check`, `/scope-check` against this file | Owner, producer, qa-lead |
| Target date | `/milestone-review` go / no-go | Owner |
