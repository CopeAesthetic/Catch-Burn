# EH-003 regression capture — 2026-12-16

Story: `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
Why: EH-003 regenerated `src/event_hub/event_hub.gd` from ADR-0003's signal table: 8 signals added, the existing 56 reordered by owner. Every HUD update players see arrives through the hub.

How: `tests/integration/prealpha/prealpha_capture.gd`, unchanged except that `OUT` points at this folder, run windowed on the Mac (Godot 4.7.2).

Result: **13/13 loop checks PASS, 0 failures**, no `ERROR` lines. The 13 screenshots show the HUD fed by the hub as before: the catch banner (`fish_landed`), the stringer count (`stash_changed`), the prompts (`focus_changed`) and the message line (`message_posted`).

Also on 2026-12-16:
- gdUnit4: 85/85, including `tests/unit/event_hub/event_hub_signals_test.gd` (6/6).
- `Godot --headless --path . --quit-after 5`: no errors.
