# ADR-0005: Input Actions, Contexts and Settings File

## Status
Accepted

## Date
2026-12-14

## Last Verified
2026-12-14

## Decision Makers
The owner (two choices on 2026-12-14: a seventh input context, Dock Menu, in which `phone` is not live; the settings file as JSON read through ADR-0004's `DataReader`). Drafted with `/architecture-decision`.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each:
- ADR-0011: the Dock Menu context's transition list gains the Deliveries stand-in screen.
- ADR-0014: the Music volume (default 60) is in the settings file and the Audio tab (settings-input.md rule 8 already lists it).

## Summary
Settings & Input must be the only code that reads a device, turn every input into the named actions of its rule 1 under exactly one active context, follow the active device under Godot 4.7's new device ids, capture rebinds and keep a clamped settings file per machine; the dock menus also have no context yet (review warning C4-03). This ADR has Settings & Input fill `InputMap` from data, keep its own per-action state (pressed, held, released, cancelled) from raw events with the GDD's thresholds, gate actions by a seven-context table that adds **Dock Menu**, detect the device by event type, drive menu navigation with its own `ui_*` pulses, and store settings and bindings in `user://settings.json`, clamped on load.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Input |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH: input changed in 4.5 (SDL3 gamepads), 4.6 (dual focus) and 4.7 (mouse and keyboard device ids) |
| **References Consulted** | `docs/engine-reference/godot/modules/input.md` (4.5 SDL3, 4.6 dual focus, 4.7 `DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD`), `modules/ui.md`, `VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md` |
| **Post-Cutoff APIs Used** | `InputEvent.DEVICE_ID_MOUSE`, `InputEvent.DEVICE_ID_KEYBOARD` (4.7); the 4.6 dual-focus behaviour of `Control.grab_focus()` (keyboard/gamepad focus only); SDL3 gamepad backend (4.5, transparent) |
| **Verification Required** | (1) Devices are told apart by event class (`InputEventKey`, `InputEventMouse*`, `InputEventJoypad*`), never by `device == 0`; with 4.7's ids a joypad and the keyboard never collide (sourced: `input.md`; checked in the first story). (2) `Input.parse_input_event()` with an `InputEventAction` for `ui_*` moves GUI focus the way a key does; injected during `_process` of frame N it arrives before `_process` of frame N+1 (verified by the Godot specialist on 4.7.2 macOS, scratch project; not in the local reference); injected during `_input` it reaches GUI focus in the same frame (point 5; not yet verified). (3) `InputMap.action_erase_events()` empties a built-in `ui_*` action at run time and `has_action` stays true (verified the same way). (4) `Input.joy_connection_changed` fires on disconnect and reconnect under SDL3 on macOS and Windows (NOT SOURCEABLE locally). (5) `NOTIFICATION_APPLICATION_FOCUS_OUT` / `_IN` arrive on window focus loss on macOS and Windows (NOT SOURCEABLE locally). (6) `DisplayServer.window_set_mode`, `window_set_vsync_mode` and `Engine.max_fps` apply the Graphics settings at run time (NOT SOURCEABLE locally; Retina HiDPI is an open platform question). Items 1 and 4–5 are proven in the first Settings & Input story (2, including its `_input` half, and 3 checked there), item 6 in the first Settings screen story |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Accepted 2026-12-15): the `&"settings"` game-time stop, build order. ADR-0003 (Accepted 2026-12-15): Settings & Input's three machine-local Event Hub signals. ADR-0004 (Accepted 2026-12-15): `DataReader`, the `CLAMP` knob policy, the action table and knobs as data |
| **Enables** | ADR-0011 (HUD and UI layer: focus and glyphs), the Flip Phone and Main Menu screens, every system that reads an action |
| **Blocks** | Every story that reads input, and the MVP dock menus (Inventory AC-19 to AC-21) |
| **Ordering Note** | Settings & Input needs its knobs, so ADR-0004's data pass must run before it. This ADR swaps build steps 3 and 4: **step 3 is now the data pass, step 4 Settings & Input** (ADR-0002 diagram, architecture.md §6 and ADR-0004's step numbers are amended in the same changeset) |

## Context

### Problem Statement
Settings & Input (Approved) defines 15 actions with two bindings per device family, six input contexts, an active-device switch, menu navigation from sticks with its own repeat, hysteresis on the trigger, rebinding rules, and a machine-level settings file that is clamped, not refused. None of it says how Godot's `InputMap`, `Input`, GUI focus and the 4.5–4.7 input changes are used. The cross-GDD review also found no context for the dock menus (C4-03): an MVP Tackle Box or Cooler menu would sit in Gameplay with `fish`, `move` and `interact` live, and Inventory AC-19 to AC-21 cannot pass.

### Constraints
- Settings & Input rule 1: no other system reads a key, button, stick or mouse directly.
- Rules 3–5: two families live at once; the engine's `ui_*` defaults do not survive; the active family follows the last input past a threshold.
- Formula 4: stick directions and the trigger use press and release thresholds (hysteresis), and a held `ui_*` direction repeats at one rate from any source.
- Rules 6–7, 20: one context; leaving it cancels holds; forced exits.
- Rules 15–16: the settings file belongs to the machine, carries a version, is clamped and repaired on load.
- Godot 4.7: mouse and keyboard have their own device ids; 4.6 dual focus; 4.5 SDL3.
- One local player per machine at every milestone (co-op is online, ADR-0015).

### Requirements
- One API for every action read, testable with injected events.
- A context table that includes the dock menus.
- No missed or doubled button edges whatever the frame rate.
- Settings applied at once and saved to one file.

## Decision

**1. Settings & Input owns the devices.** It reads raw `InputEvent`s in `_input` and is the only code that does. No other module calls `Input.is_action_*`, `Input.get_vector`, reads an `InputEvent` for game purposes, or names a key or button. GUI controls receive `ui_*` through Godot's normal focus navigation (point 5).

**2. The action table is data; `InputMap` is filled from it.** `res://data/input/actions.json` (read in ADR-0004's data pass) lists rule 1's actions: name, kind (button, 2D axis), the contexts each is live in, and the default bindings per family (primary, secondary). At setup Settings & Input adds the effective bindings (defaults overlaid with the settings file) for the game's own actions to `InputMap`, and erases the events of the navigation `ui_*` actions rule 3 replaces (`ui_accept`, `ui_cancel`, `ui_up`, `ui_down`, `ui_left`, `ui_right`, `ui_focus_next`, `ui_focus_prev`, `ui_page_up`, `ui_page_down`, `ui_home`, `ui_end`; verification item 3). It never erases an action itself (the GUI looks them up by name) and never touches the other built-in `ui_*` actions (`ui_text_*`, `ui_cut`/`ui_copy`/`ui_paste`, the accessibility actions), which text fields and assistive input need. The navigation `ui_*` keys and D-pad bindings live in Settings & Input's own binding table, not in `InputMap`. `project.godot`'s input map holds nothing the game relies on. Adding an action is a GDD rule 1 row plus a data row (rule 2). The table is checked at build step 3 by `SettingsInput.check_actions(parsed, report)`, a static pure function like a `knob_schema()`: every rule 1 action present once, known kinds and contexts, well-formed default bindings; a failure stops the build like any data error (ADR-0004 point 4).

**3. Its own per-action state, not `Input`'s.** From the raw events Settings & Input keeps, per action, a held flag and the edges of the current frame: pressed, released, cancelled. It applies the GDD's thresholds itself: the trigger's `trigger_press` / `trigger_release`, the stick deadzone (Formula 1), the stick-direction hysteresis and the mouse switch threshold (Formula 4). Both families feed the same action (rule 4); an axis takes the stronger input. Edges are stamped with the process frame (`Engine.get_process_frames()`), so a press is `pressed` for exactly one `_process` frame, and an action with no live context drops its input (rule 6). Liveness is also checked when an edge is read: `pressed`, `released` and `cancelled` return true only for an action live in the current context, and `set_context` clears the frame's `pressed` edges, so an action pressed earlier in a frame whose context then changes (the `overnight_started` handover during Day, Night & Sleep's tick) is never seen as pressed by a module that ticks later in that frame. Button edges are read only in `_process` time (the game-time ticks of ADR-0002 and presentation); physics code (Player Controller) reads only held flags and axis values, so a frame with zero or two physics steps never loses or doubles an edge.

**4. Seven contexts.** Exactly one is active. Owner choice: the dock menus get their own context, **Dock Menu**, in which `phone` is not live.

| Context | Live actions | Cursor (keyboard & mouse) | Game time |
|---|---|---|---|
| Main Menu | `ui_*`, `menu` | shown | — |
| Gameplay | `move`, `look`, `fish`, `interact`, `smoke`, `eat`, `strain_next`, `phone`, `menu` | captured | runs |
| Phone | `ui_*`, `phone`, `menu` | shown | runs; character idle |
| **Dock Menu** | `ui_*`, `menu` | shown | runs; character idle (Inventory rule 15) |
| Settings | `ui_*`, `menu` | shown | stopped in solo (`&"settings"`), runs in co-op |
| Rebind Capture | raw input of the family edited; `menu` cancels | hidden | as Settings |
| Cutscene / Loading | `interact` held during a skippable cutscene; nothing else | hidden | stopped in solo (Scene Flow) |

Dock Menu transitions: Gameplay → Dock Menu when Inventory & Storage opens Smoke & Tackle or Stash (an `interact` use); Dock Menu → Gameplay on `menu` or `ui_cancel` at the menu's first page (rule 19's back-then-close); Dock Menu → Cutscene / Loading by a forced exit (rule 20, whose step 4 closes the Dock Menu like the Phone). Settings is not reachable from it. Every other row is Settings & Input's States and Transitions table unchanged.

A context change is requested by its owner with `set_context(context)`; a change not in the transition table is refused (a debug build asserts). Every change cancels held actions (rule 7, including the Toggle-mode `fish` cancel), sets the mouse mode for the row, and announces `input_context_changed(context)` on the Event Hub (ADR-0003's table).

**5. Menu navigation by Settings & Input's own pulses.** The navigation `ui_*` actions have no events in `InputMap` (point 2), so a raw key or D-pad press never moves GUI focus by itself (verified on 4.7.2: an unconsumed raw key would move focus a second time). Settings & Input consumes (marks handled) only the raw events of its navigation bindings, the keys and D-pad buttons bound to the navigation `ui_*` actions, and only while a menu context is active; every other event, including text entry and IME, reaches the GUI untouched. It ignores engine key echo (`is_echo()`), and produces every `ui_*` press itself: from a key or D-pad, and from the left stick past `ui_stick_press` on its stronger axis, then repeats held directions after `ui_repeat_delay` every `ui_repeat_interval` (Formula 4), releases applied before presses within a frame. Each pulse is fed to the GUI with `Input.parse_input_event()` as a **new** `InputEventAction` instance (one object sent twice in a frame is dropped) (verification item 2, verified on 4.7.2), so Godot's focus navigation sees one consistent stream from every source. Its own pulses come back through `_input` (in the same batch, or at once with `use_accumulated_input` off), so `_input` returns immediately for any `InputEventAction`. A pulse injected from `_input` (keys, D-pad) reaches the GUI in the same frame; one injected in `_process` (stick, repeat) arrives the next frame, a one-frame lag accepted for menus. When a context with no menu is entered (Gameplay), `get_viewport().gui_release_focus()` is called so a hidden control cannot keep focus. `ui_accept` and `ui_cancel` never repeat. Under 4.6 dual focus each menu calls `grab_focus()` on its first item when it opens (keyboard and gamepad focus); mouse hover does not move that focus, and both paths are tested (`input.md`).

**6. Active device by event class.** Keyboard & mouse becomes active on a key or mouse button press, or mouse motion past `mouse_switch_px` in a frame, measured from `InputEventMouseMotion.relative` (correct while captured; motion is accumulated once per frame by default); gamepad on a pad button, the trigger past `trigger_press`, or a stick past its deadzone (Formula 4). The class of the event decides, never `device == 0`, which since 4.7 is a joypad id only (`input.md`). Any connected gamepad counts as the one gamepad family. A switch announces `active_device_changed(family)` (`&"keyboard_mouse"`, `&"gamepad"`) on the Event Hub (ADR-0003's table).

**7. Rebind capture.** In Rebind Capture Settings & Input takes the first accepted input-down of the family being edited and refuses mouse motion, stick directions, Steam and Guide buttons, the Windows, Super and Command keys and Print Screen (rule 11). Keys are bound by **physical** key code, so W A S D stays in place on other layouts. The display label comes from the key name (`OS.get_keycode_string`), which is platform-specific (on macOS `KEY_META` is "Command"), so it is never stored or parsed back. Conflicts, Clear, no-action-unbound and Reset follow rules 12–14.

**8. Pauses and holds outside contexts.** The solo `game_time_paused` of rule 17 is the `&"settings"` stop of ADR-0002, placed while any of Settings & Input's three solo reasons holds (the Settings screen, a window focus loss, a disconnect of the active gamepad) and lifted when none does; it is never placed in co-op. Focus loss (`NOTIFICATION_APPLICATION_FOCUS_OUT`) and gamepad disconnect (`Input.joy_connection_changed`) also cancel holds (rule 7). On `NOTIFICATION_APPLICATION_FOCUS_IN` the current context's mouse mode is applied again (whether macOS releases capture on focus loss is NOT SOURCEABLE locally). No module needs a pause signal: game time stops through `Session.game_dt`.

**9. The settings file.** Owner choice: `user://settings.json`, read with ADR-0004's `DataReader` at Settings & Input's setup (build step 4; ADR-0004's step-3-only rule covers `res://data/` only), but under rule 16's policy: a missing file gives the defaults, a value out of range is clamped (a `KnobSchema` with ADR-0004's `CLAMP` policy), an unknown action is ignored, broken bindings are reset (with the "Some controls were reset" notice), never a refusal to start. A file that exists but does not parse, or whose `"format"` is unknown (a newer build, or damage), gives the defaults with the same notice; ADR-0004's refusal of an unknown `format` does not apply here. `DataReader.exists` tells a missing file from a broken one. It carries `"format"`. Bindings are stored as plain descriptions, never as serialised `InputEvent`s: `{"physical_keycode": 87}`, `{"mouse_button": 2}`, `{"joy_button": 0}`, `{"joy_axis": 5, "sign": 1}` (axis numbers from the `JOY_AXIS_*` constants, never literals in code). It is written when Settings closes, on a forced exit and on a quit request while Settings is open (rules 15, 20), to `settings.json.tmp` and then renamed over the old file, so a crash leaves a whole file; on load, if `settings.json` is missing (`DataReader.exists`) and `settings.json.tmp` exists, the tmp is read (whether Windows renames over an existing file atomically is NOT SOURCEABLE locally); a display change awaiting confirmation is never written (rule 8). Settings & Input applies Graphics values through `DisplayServer` and `Engine.max_fps` (verification item 6) and hands the rest to their owners (Audio, Retro Rendering, Player Controller, HUD) as values those modules read: each owner reads `value(setting)` once in its own `setup()` (ADR-0003's pull-by-query rule: Settings & Input is built at step 4, before every owner, so no event reaches them at load), and each value applied later announces `setting_changed(setting)`, on which its owners re-read `value(setting)`, never by polling. The quit-request save runs in Settings & Input's `teardown()` (ADR-0002 Decision 1).

**10. Machine-local, one player.** Input is per machine. The actions are those of `Session.local_player()`; a guest's actions reach shared state as `GameCommand`s (ADR-0002, ADR-0015). This is the one per-player API without a `player` parameter.

### Architecture Diagram

```
 raw InputEvent ──► SettingsInput._input  (the only reader)
                     ├─ active device by event class (4.7 ids) ─► event active_device_changed
                     ├─ context gate (7 contexts) ── dropped if not live
                     ├─ thresholds: deadzone, trigger & stick hysteresis
                     ├─ per-action state: held + this frame's pressed / released / cancelled
                     └─ ui_* pulses (stick, repeat) ─► Input.parse_input_event ─► GUI focus navigation
 game-time ticks / presentation ──► pressed(&"fish"), held(), axis(&"move")      physics ──► held(), axis() only
 owners ──► set_context(&"dock_menu") ─► cancel holds, mouse mode, event input_context_changed
 Settings screen / focus loss / pad loss (solo) ─► Session.stop_time(&"settings")
 user://settings.json ◄─► DataReader (clamp on load) ; written tmp + rename on close / forced exit
```

### Key Interfaces

```gdscript
## Settings & Input (Foundation). Built at step 4, after the data pass. The only reader of devices.
class_name SettingsInput extends Node
func setup(session: Session, events: EventHub, actions: Dictionary, knobs: Dictionary, settings_path: String) -> void
# Actions (local player). Edges are true for one _process frame.
func pressed(action: StringName) -> bool
func held(action: StringName) -> bool
func released(action: StringName) -> bool
func cancelled(action: StringName) -> bool
func axis(action: StringName) -> Vector2          # &"move", &"look": processed (deadzone, sensitivity, invert)
# Contexts
func context() -> StringName                      # &"main_menu", &"gameplay", &"phone", &"dock_menu", &"settings", &"rebind_capture", &"cutscene_loading"
func set_context(next: StringName) -> bool        # false = not in the transition table
# Device and values
func active_device() -> StringName                # &"keyboard_mouse", &"gamepad"
func binding_label(action: StringName) -> String  # glyph or key name for the active device
func value(setting: StringName) -> Variant        # e.g. &"ui_scale", &"fov", &"cast_charge"
# Rebinding (Settings screen)
func begin_capture(action: StringName, family: StringName, slot: int) -> void
func clear_binding(action: StringName, family: StringName, slot: int) -> void
func reset_family(family: StringName) -> void
func save() -> void                               # tmp + rename; skips an unconfirmed display change
func handle_event(event: InputEvent) -> void      # _input forwards here; tests call it directly
static func check_actions(parsed: Dictionary, report: DataReport) -> Dictionary   # build step 3: checks data/input/actions.json (point 2)
func teardown() -> void                           # Main.shutdown(): saves when Settings is open (rule 20 quit request)

# Announced through the Event Hub (signals declared in ADR-0003's table; machine-local, never replicated):
#   announce_input_context_changed(context), announce_active_device_changed(family), announce_setting_changed(setting)
```

### Implementation Guidelines
- No module except Settings & Input may read an `InputEvent` for game purposes or call `Input.is_action_*`, `Input.get_vector`, `Input.get_action_strength` or name a key or button.
- Button edges (`pressed`, `released`, `cancelled`) must be read only in `_process` time (game-time `tick` or presentation); physics code must read only `held` and `axis`.
- Devices must be told apart by event class, never by `device == 0`.
- Every context change must go through `set_context`, which cancels holds; the Dock Menu context must be used for Smoke & Tackle and Stash.
- Menus must call `grab_focus()` on their first item when opened and must be tested with both keyboard/gamepad focus and mouse hover (4.6 dual focus).
- Engine key echo must be ignored; every `ui_*` press reaching the GUI must come from Settings & Input's pulses.
- Keys must be bound by physical key code.
- The settings file must be read through `DataReader`, clamped and repaired on load (never refuse to start), and written to a temp file then renamed. It must never hold an unconfirmed display change.
- Settings & Input must never place the `&"settings"` stop in co-op.
- A module that applies a setting must read `value(setting)` in its `setup()` and again on `setting_changed`; it must never poll.
- Settings & Input must mark handled only the events of its navigation bindings, and only in a menu context.
- Tests must drive input by calling `handle_event(event)` directly, never `Input.parse_input_event` (which arrives a frame later, travels the whole tree and leaves global `Input` state) and never real devices; a test that builds Settings & Input frees it (orphan rule).
- `_input` must return at once for `InputEventAction`; every pulse must be a new `InputEventAction` instance.
- Settings & Input must never erase an `InputMap` action, nor the events of any built-in `ui_*` action other than the navigation ones it replaces.

## Alternatives Considered

### Alternative 1: Systems call Godot's `Input` directly
- **Description**: `InputMap` holds the bindings; each system calls `Input.is_action_just_pressed(&"fish")`.
- **Pros**: Least code; the engine's standard pattern (`input.md`).
- **Cons**: No context gate, no cancelled edge on a context change, no trigger or stick hysteresis, one deadzone per action, and every system would read devices, against Settings & Input rule 1.
- **Rejection Reason**: The GDD's contexts, cancels and thresholds cannot be expressed.

### Alternative 2 (C4-03): Run the dock menus in the Phone context
- **Description**: No new context; `phone` closes a dock menu.
- **Pros**: One fewer row.
- **Cons**: The Phone context would mean two different screens with different closers.
- **Rejection Reason**: Owner chose a separate Dock Menu context with `phone` not live.

### Alternative 3 (file): Godot `ConfigFile` (`user://settings.cfg`)
- **Description**: Godot's sectioned INI format.
- **Pros**: The usual Godot settings store; typed Variants.
- **Cons**: A second format and loader beside ADR-0004's.
- **Rejection Reason**: Owner chose JSON through `DataReader`.

## Consequences

### Positive
- One API for every action, with contexts, cancels and thresholds in one place and testable by injected events.
- The dock menus can be built (closes C4-03); Inventory AC-19 to AC-21 become testable.
- Glyphs, cursor and focus follow one active-device rule that is correct under 4.7's ids.
- One data format across content, tuning and settings.

### Negative
- Settings & Input re-implements action state Godot already keeps, to get contexts and hysteresis.
- Menu navigation depends on synthetic `ui_*` events reaching the GUI (verification item 2).
- Build steps 3 and 4 swap, amending ADR-0002, ADR-0004 and architecture.md.

## Risks
- **A menu moves twice per press** if a navigation `ui_*` action keeps a raw binding in `InputMap` beside the pulse. *Mitigation:* point 2 keeps those actions' events empty; a test sends one raw key and expects one focus move.
- **Settings & Input re-reads its own pulses** (they come back through `_input`). *Mitigation:* the `InputEventAction` early return; a test counts edges per pulse.
- **Built-in navigation `ui_*` bindings survive** (item 3), so Space still accepts in menus. *Mitigation:* a test asserts the navigation `ui_*` actions have no events after setup, and that `ui_text_*` and `ui_copy` still do.
- **Trigger axis range under SDL3** (0 to 1 assumed for `JOY_AXIS_TRIGGER_RIGHT`) is NOT SOURCEABLE locally. *Mitigation:* checked with a real pad in the first story; `trigger_press` is data.
- **SDL3 disconnect or focus notifications differ on macOS and Windows** (items 4, 5). *Mitigation:* checked on both platforms in the first story; the Windows check waits for the owed Windows PC (platform decision 2026-12-14).
- **A physics-time read of an edge** loses or doubles presses. *Mitigation:* the guideline; a `/code-review` scan for `pressed(` in `_physics_process`.
- **Key names differ between platforms** (macOS "Command"; `find_keycode_from_string("Windows")` returns 0 there). *Mitigation:* the file stores `physical_keycode` numbers, never names; a code the engine does not know resets that binding (rule 16). Layout-specific labels cannot be produced headless (`DisplayServer.keyboard_get_keycode_from_physical` errors under `--headless`), so label tests run windowed.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| settings-input.md | Rules 1–5: named actions only, two families, `ui_*` defaults removed, active device (TR-settings-input-001/002) | Points 1–3, 6 |
| settings-input.md | Rules 6–7, States and Transitions: one context, cancels (TR-settings-input-003) | Points 3–4; `set_context` |
| settings-input.md | Formula 4: stick and trigger hysteresis, held-direction repeat, menu navigation (TR-settings-input-002) | Points 3, 5 |
| settings-input.md | Rule 20: forced exits — overnight, scene load, Turn & Burn, quit request (TR-settings-input-007) | Point 4; `set_context`; point 9 (save on a forced exit) |
| settings-input.md | Rules 10–14: rebinding rows, capture, conflicts, clear, reset (TR-settings-input-004) | Point 7 |
| settings-input.md | Rules 15–16: settings file per machine, versioned, clamped on load (TR-settings-input-005) | Point 9 |
| settings-input.md | Rule 17: solo pause, focus loss, disconnect (TR-settings-input-006, routed to ADR-0002) | Point 8 through ADR-0002's `&"settings"` stop |
| settings-input.md | AC-41: ≤ 0.1 ms per frame; an input reaches gameplay in the frame it arrives (TR-settings-input-009) | Point 3 (edges stamped per process frame); Performance Implications |
| settings-input.md | Rule 8: Graphics settings and display confirmation (TR-settings-input-010) | Point 9; verification item 6 |
| settings-input.md, inventory-storage.md | Rule 15, OQ2: dock menus keep time running, need a context (C4-03); AC-19 to AC-21 (TR-settings-input-008, TR-inventory-storage-006) | Dock Menu context |
| casting-tangle.md | `fish` press, hold, release, cancel (TR-casting-tangle-001); tangle mash and the assist modes (TR-casting-tangle-004) | Point 3 (edges, `cancelled` on context change); `value()` for the assist settings |
| hud-catch-banner.md | Glyphs of the active device; hides outside play | `binding_label`, `active_device_changed`, `input_context_changed` |

## Performance Implications
- **CPU**: A handful of events per frame through one `_input`; per-action state is a small Dictionary. Budget ≤ 0.1 ms per frame (Settings & Input AC-41), measured in the first Settings & Input story.
- **Memory**: Negligible.
- **Load Time**: One small JSON read at setup.
- **Network**: None; guests' inputs travel as commands (ADR-0015).

## Migration Plan
No game code exists. Settings & Input's context table gains the Dock Menu row and transitions, rule 20 step 4 names the Dock Menu, and Inventory & Storage closes its Open Question 2, in the same changeset (wording; both GDDs stay Approved). ADR-0002's diagram, architecture.md §6 and ADR-0004's step numbers change from "step 4" to "step 3" for the data pass.

## Validation Criteria
- Unit tests (`tests/unit/settings_input/`): injected events give exactly one `pressed` frame and the right `released`/`cancelled`; trigger and stick hysteresis at the GDD's thresholds; a held direction repeats at `ui_repeat_delay` then `ui_repeat_interval` from a key, the D-pad and a stick; a non-live action is dropped; a press followed by a context change in the same frame is not `pressed` afterwards; every context change cancels holds; `check_actions` fails on each malformed fixture; a joypad event never switches to keyboard & mouse (4.7 ids); rule 16's repairs on fixture settings files; the file round-trips through tmp + rename.
- Integration: Dock Menu opens from the Cooler, `fish` and `phone` do nothing there, time runs (Inventory AC-20), `menu` closes it to Gameplay.
- Manual on macOS (Windows when the PC is available): focus loss and gamepad disconnect pause in solo; menu focus by keyboard, gamepad and mouse.

## Related
- ADR-0002 (game-time stop `&"settings"`, build order), ADR-0003 (Settings & Input's machine-local events), ADR-0004 (`DataReader`, `CLAMP` policy, data pass)
- To write: ADR-0011 (HUD and UI layer)
- architecture.md: Module Ownership (Settings & Input), Required ADRs row 4
- GDDs: settings-input.md, inventory-storage.md, hud-catch-banner.md
- Cross-review warning closed: C4-03 (`design/gdd/gdd-cross-review-2026-11-30.md`)
