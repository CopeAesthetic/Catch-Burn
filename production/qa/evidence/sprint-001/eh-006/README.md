# EH-006 regression capture — 2026-12-16

Story: `production/epics/event-hub/story-006-main-builds-event-hub.md`
Why: EH-006 changed how `Main` builds the `Services` bundle the pond binds with (now `make_services()`) and added the hub's `setup()` call at build step 2. Binding the area and every HUD event depend on both.

How: `tests/integration/prealpha/prealpha_capture.gd`, unchanged except that `OUT` points at this folder, run windowed on the Mac (Godot 4.7.2).

Result: **13/13 loop checks PASS, 0 failures**, no `ERROR` lines. `03_dock_prompt_kayak.png` shows the kayak prompt, so the pond's interactables were registered through the bundle `make_services()` built.

Also on 2026-12-16:
- gdUnit4: 91/91, including `tests/integration/event_hub/main_builds_event_hub_test.gd` (6/6).
- `Godot --headless --path . --quit-after 5`: no errors.
