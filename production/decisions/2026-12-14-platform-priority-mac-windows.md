# Owner Decisions: Platform Priority — Mac and Windows First

**Date**: 2026-12-14
**Decided by**: the owner
**Supersedes**: the platform part of the 2026-11-16 owner decision "60 fps on Steam Deck-class hardware" (`project.yaml` `performance`), and `game-concept.md`'s Platform row (PC: Windows + Linux first, Steam Deck stretch)
**Needed before**: the ADR-0001 amendment, ADRs 0002–0008, `/gate-check pre-production`

---

## P1. Primary platforms: macOS and Windows

**Decision**: The pre-alpha (loop milestone) and the full MVP target **macOS and Windows** natively. **Linux and the Steam Deck become later targets.** They are grouped together because the Deck runs the Linux build.

**Why**: Most expected players are on Mac and PC. The Deck requirement was blocking the rendering ADR and every rendering story behind it.

**What stays**: Every Deck-specific rule stays in the GDDs, **dormant** and not deleted:
- Retro Rendering rule 17's fallback order
- Settings & Input's 125% first-run UI scale and Steam Input questions
- Save/Load Open Question 5 (overlay quit timing)

They come back into play when the Deck becomes a target, so the Deck stays reachable without a redesign.

## P2. Minimum spec and performance target

**Decision**: The budget is unchanged: **60 fps, 16.67 ms per frame (p99)**. It is now stated against this minimum spec:

| Platform | Minimum spec | Resolution |
|---|---|---|
| macOS | Apple Silicon M1 (base GPU), 8 GB. Intel Macs not supported | 1920×1080 window |
| Windows | 64-bit Windows 10/11, GTX 1060 6 GB / RX 580 class, 8 GB | 1920×1080 |

**Why**: This hardware is roughly Deck-class, so a build that holds 60 fps here leaves the Deck within reach later. Every per-system budget in the GDDs keeps its number. Only the hardware it's measured on changes.

## P3. Measurement without a Windows PC (interim)

**The constraint**: Godot's GPU timers return 0 on Metal, so the Mac can't measure per-pass GPU cost (ADR-0001 Risks). The owner has no Windows PC today.

**Decision**: Rendering work proceeds **at risk**, with these interim conditions for ADR-0001:
1. **Condition 1 splits in two:**
   - **(1a)** Frame time p99 ≤ 16.67 ms with vsync off: the AC-31 scene at 1920×1080 on the owner's M3 Pro. This is interim evidence only, because the M3 Pro is above the M1 floor.
   - **(1b)** The ≤ 1.0 ms GPU budget for post + upscale + CRT, read from GPU timers on min-spec Windows hardware. **Owed.**
2. **Condition 2 (tint cost)**: the M3 Pro result (no measurable difference) stands for now. Min-spec PC run **owed**.
3. **Conditions 3 and 4** (shade-gap re-run, off-axis fog): unchanged, run on the Mac.
4. **Steam Deck run**: moves to the milestone that adds Linux/Deck.

ADR-0001 may move to **Accepted** once 1a, 3 and 4 pass. 1b and 2 are recorded as owed evidence, and the ADR names them.

**Try first (not verified)**: Godot can run on macOS under Vulkan via MoltenVK. If its GPU timers return real values there, part of 1b can be read on the Mac. This is NOT SOURCEABLE; it is checked in the first rendering story.

**Owed before any outside tester gets a build**:
- A Windows run of the pre-alpha
- Conditions 1b and 2

Hardware options (not chosen): borrow a PC, a tester with a GTX 1060-class machine, or a rented cloud Windows GPU machine.

## P4. Gamepad stays at MVP

**Decision**: The gamepad layout stays in the MVP and the loop build. Settings & Input is unchanged.

**Why**: It's already designed. Many PC players fish on a pad, and it keeps the Deck path open.

## Still open
- **Mac signing and notarization**: a paid Apple Developer account, or testers get Gatekeeper warnings. Decide before the first outside-tester build.
- **Windows test hardware**: see P3.
- **Retina / HiDPI** (ADR-0001 Risks): now a primary-platform risk. Still settled in the first rendering story.

## Changes this decision requires (separate changeset, each with its own approval)
1. `project.yaml`, via `/project-settings`:
   - `platform.targets: [PC]` (covers Mac + Windows)
   - `gamepad_support: Full`
   - the `performance` comment
2. `game-concept.md`: the Platform rows (lines 23, 217).
3. ADR-0001, via `/architecture-decision`: Status and conditions per P3.
4. `architecture.md`: QQ-10, the "Accept ADR-0001" row, the Platform layer line.
5. GDD performance ACs that name the Deck → "min-spec hardware":
   - Retro Rendering AC-31 (plus the 1280×800 window in AC-5 and AC-12, which stays as a later Deck check)
   - Settings & Input AC-41
   - HUD AC-20
   - Interaction AC-24
   - Fish DB AC-49
   - Main Menu AC-28
   - Save/Load's write budget
6. `production/session-state/active.md`: the checkpoint.
