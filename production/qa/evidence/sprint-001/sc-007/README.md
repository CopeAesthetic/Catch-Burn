# SC-007 quit check — 2026-12-16

Story: `production/epics/session-composition/story-007-main-shutdown-teardown.md`
What changed: `Main` now owns quitting. It sets `auto_accept_quit = false`, and a close request marks the quit. The next frame's `_process` then runs `shutdown()`: `teardown()` in reverse build order, then the modules are freed last-built-first, then `quit`.

How: `quit_check.gd.txt` (a copy of the scratch script) boots the real `main.tscn` windowed on the Mac (Godot 4.7.2) and quits it two ways:
- `window`: the window's close request, propagated from the root.
- `menu`: the pause menu's **Quit** driven by keys (Esc, Down, Enter). This request comes from inside the HUD's own tick, which is the path that would have freed the HUD mid-call if shutdown ran immediately.

Result: both runs exit with code 0 and log no errors, warnings or leaked objects (`quit_window.txt`, `quit_menu.txt`). The game quit within the frame after the request; the script's "still running" line never printed. No module has a `teardown()` yet, so this checks the reverse free and the quit path, not module quit-time work.

No screenshot: quitting leaves nothing on screen to capture. The logs are the evidence.

Also on 2026-12-16:
- gdUnit4: 106/106, including `tests/integration/session/main_shutdown_test.gd` (8/8).
- `Godot --headless --path . --quit-after 5`: no errors.
