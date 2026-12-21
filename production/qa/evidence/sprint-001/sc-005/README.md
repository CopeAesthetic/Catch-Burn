# SC-005 regression capture — 2026-12-16

Story: `production/epics/session-composition/story-005-main-composition-root.md`
Why: SC-005 rewrote `Main.build()` as one ordered build list. Every module now gets `setup()` before `add_child()`, and RetroFrame's window hook moved from `setup()` to `_ready()`. Boot and the frame are the parts players see that it changed.

How: `tests/integration/prealpha/prealpha_capture.gd`, unchanged except that `OUT` points at this folder, run windowed on the Mac (Godot 4.7.2) with `Godot --path . -s <copy>`.

Result: **13/13 loop checks PASS, 0 failures**, no `ERROR` lines. The 13 screenshots match `../../prealpha-2026-12-16/` (same 1280×720 window, 270-line grid, HUD and scene). The remaining small differences in tree outlines come from the vertex wobble.

Also on 2026-12-16:
- gdUnit4: 55/55, including `tests/integration/session/main_build_order_test.gd` (8/8).
- `Godot --headless --path . --quit-after 5`: no errors.
