# Smoke Test: Critical Paths

**Purpose**: Run these checks in under 15 minutes before any QA hand-off.
**Run via**: `/smoke-check` (which reads this file)
**Update**: Add new entries when new core systems are implemented.

> Seeded 2026-12-16 from the pre-alpha loop
> (`production/qa/evidence/prealpha-2026-12-16/README.md`). Items marked
> *(not yet built)* have no code behind them, so a smoke run reports them as
> **NOT ASSESSED**, never as a pass.

## Core Stability (always run)

1. Game launches (`Godot --path . --windowed --resolution 1280x720`) into the shack without a crash or script error in the output
2. A session starts and the player can move (WASD) and look (mouse) immediately
3. Pause (Esc) opens the pause menu, repeats the controls, and resumes without freezing
4. Quitting the window runs the Main shutdown in reverse build order with no error (SC-007)
5. *(not yet built)* Game launches to a main menu, and New Game starts a session from it

## Core Mechanic (update per sprint)

6. Fishing loop completes: walk to the dock → board the kayak → cast (hold Space) → bite → set the hook → stop the needle → a fish lands on the stringer
7. Catch is logged: the catch banner shows, and Unc's Fishing Log (Tab) lists the fish
8. Sell loop completes: drop the stringer in The Drop Box → sleep → Jimmy's payout waits the next morning
9. Smoke loop completes: buy and smoke (hold F) → the Chill Meter rises

## Data Integrity

10. `data/` content loads with no schema-validation error at boot (KnobSchema, Fish DB)
11. *(not yet built)* Save game completes without error — ADR-0012 is Proposed and there is no disk save
12. *(not yet built)* Load game restores the correct state

## Automated

13. `commands.test` (gdUnit4 suite) exits 0 with at least one test found
14. `tests/integration/prealpha/prealpha_capture.gd` reports 0 failures across its loop checks

## Performance

15. No visible frame rate drops on target hardware (60fps target)
16. No memory growth over 5 minutes of play
