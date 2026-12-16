# ADR-0011: HUD and UI Layer

## Status
Accepted

**Verification owed (was the acceptance condition).** The owner accepted this ADR on 2026-12-16 before these were recorded, so they are its first story's verification items; a result that contradicts a decision here reopens the ADR. Recorded in `production/qa/evidence/`, they were to be taken these are recorded in `production/qa/evidence/` from a greybox build with the `UiFrame`, one HUD element, Interaction's prompt and one focusable screen:

1. **Layer order**: screenshots with the CRT on show, bottom to top, the upscale, the HUD, the prompt, a screen, the player fade at half alpha, Settings, the cover at half alpha and the CRT over all of them.
2. **UI scale (Formula 5, AC-37)**: a 32 px authored element measured at 40 px at 1280×800 and UI scale 1.25, and at 48 px at 1920×1080 and 1.0; a 3440×1440 window shows the UI inside the used rectangle only.
3. **Text crispness**: HUD text at the largest scale (1920×1080, 150%, ×2.25) and at 1280×720, 80%, judged crisp by the owner (verification item 1).
4. **Dual focus**: one screen driven entirely by mouse, entirely by keyboard and entirely by gamepad, with the keyboard/gamepad focus style and the hover style both visible in screenshots.
5. **Screen reader (provisional)**: a polite announcement read once by VoiceOver on macOS, without stealing focus; Windows Narrator owed with the Windows PC. A failure does not block acceptance; it returns HUD Open Question 1 to the owner (point 9).


## Date
2026-12-16

## Last Verified
2026-12-16. Checked against Godot 4.7.2 (installed and pinned), ADR-0001, ADR-0002, ADR-0003, ADR-0005, ADR-0006, ADR-0007 (all Accepted), and the GDDs hud-catch-banner.md, settings-input.md, main-menu-intro.md, interaction.md, deliveries-drop-box.md (all Approved).

## Decision Makers
The owner (technical director role, solo studio), with Claude through `/architecture-decision`, run non-interactively at the owner's request on 2026-12-16. The decisions marked **Owner-confirmed default (2026-12-16):** were taken on the recommended option and wait for the owner. Engine-specialist validation and TD-ADR were not run in this pass (lean review mode).

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

## Summary
ADR-0001 put every UI element in root-viewport `CanvasLayer`s above the upscale, ADR-0007 reserved layers 100 (cover) and 110 (CRT), and ADR-0006 asked for a player-fade layer, but nothing fixed the layer numbers below 100, how Settings & Input Formula 5's UI scale is applied, how UI maps onto the world's used rectangle, or how screens handle Godot 4.6's separate mouse and keyboard/gamepad focus. This ADR fixes the `UILayers` table, gives every UI layer one `UiFrame` root that `RetroFrame` keeps sized to the used rectangle and scaled by Formula 5 (a logical canvas of `used_rect / s`), sets one project `Theme`, makes the HUD and prompt passive, gives screens a small `ScreenBase` focus contract over ADR-0005's pulses, and adds one screen-reader announcement hook.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official) |
| **Domain** | UI |
| **Layer** | Presentation (HUD & Catch Banner, Main Menu & Intro), with the `UiFrame` sizing in Foundation (`RetroFrame`) |
| **Knowledge Risk** | HIGH. 4.5 AccessKit and recursive disable, 4.6 dual focus, 4.7 `accessibility_live` retype and stretch defaults are all after the LLM cutoff |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/ui.md` (4.6 dual focus, `grab_focus()` keyboard/gamepad only; 4.5 AccessKit, recursive disable, `FoldableContainer`; 4.7 `accessibility_live` type, `offset_transform_*`, stretch defaults; `tr()`), `modules/input.md`, `modules/rendering.md` (4.7 `CanvasItem` lines without feather), `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`; ADR-0001 §1, §3 and `world_to_window`; ADR-0005 points 4–6, 9; ADR-0006 point 10; ADR-0007 point 8 |
| **Post-Cutoff APIs Used** | 4.6 dual focus (`grab_focus()` sets keyboard/gamepad focus only); `Control.accessibility_live` typed `AccessibilityServer.AccessibilityLiveMode` (4.7); `Control.offset_transform_*` (4.7, optional, for slide-ins inside containers) |
| **Verification Required** | Verification items for the first HUD story, each **NOT SOURCEABLE** locally unless marked: (1) Text under a `Control.scale` of up to 2.25 is crisp: either dynamic-font oversampling follows the canvas transform in 4.7.2, or MSDF fonts (`multichannel_signed_distance_field`) on text nodes with a linear `texture_filter` are needed (acceptance condition 3). (2) The `AccessibilityServer.AccessibilityLiveMode` value names (a polite mode) and whether a label with `modulate.a = 0` is still announced. (3) The 4.5 recursive mouse/focus disable property's name and its effect; until confirmed, `UiFrame.make_passive()` sets `mouse_filter` and `focus_mode` per node. (4) Under dual focus, whether a mouse click on a `Button` also moves keyboard/gamepad focus; the `ScreenBase` rule (point 6) is written so it holds either way. (5) `CanvasLayer` `layer` values 10–60 order as numbered under the cover (100) and the CRT (110), extending ADR-0007's verified 100-over-upscale result. (6) `Camera3D.unproject_position` on the world viewport camera returns W_int × 270 grid coordinates (ADR-0001 Key Interfaces say so; checked here with a test point) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): UI only in root-viewport layers above the upscale, `RetroGrid.used_rect`, `world_to_window`, the CRT over all UI. ADR-0002 (Accepted): `bind`/`setup`, `Session.game_dt`, menus and HUD run while game time is stopped. ADR-0003 (Accepted): `input_context_changed`, `active_device_changed`, `setting_changed` and the HUD's events. ADR-0005 (Accepted): contexts, `ui_*` pulses, `grab_focus()` on open, `gui_release_focus()` in Gameplay, `binding_label`, `value(&"ui_scale")`. ADR-0006 (Accepted): `UILayers.PLAYER_FADE` placement. ADR-0007 (Accepted): `UILayers.COVER` 100, `UILayers.CRT` 110, nothing else at 100 or above |
| **Enables** | Every HUD & Catch Banner story; Interaction's prompt; the Settings screen and rebinding list; the dock menus; the MVP dock stand-in screen; Main Menu & Intro's screens (Vertical Slice); the Flip Phone (Vertical Slice) |
| **Blocks** | The HUD & Catch Banner epic (TR-hud-catch-banner-001/003/004); Main Menu & Intro's screens (TR-main-menu-intro-001); the Settings screen stories (TR-settings-input-004 screens); Interaction's prompt story; the stand-in screen story (TR-deliveries-drop-box-003) |
| **Ordering Note** | Independent of ADR-0009 and ADR-0010. The pinned Dusk behind the main menu uses ADR-0010's `pin_hour` |

## Context

### Problem Statement
Eleven UI surfaces need a home: the HUD with its banners, Interaction's prompt, Player Controller's fade, the dock menus, the stand-in screen, the pause menu, Settings with its rebinding list and display-confirmation modal, Settings' notices, Save/Load's saving indicator, the main menu (Vertical Slice) and the Flip Phone (Vertical Slice). ADR-0001 says only that they are native, above the upscale and under the CRT; ADR-0007 that they are below 100; ADR-0006 that the player fade is above the HUD and phone and below the cover. Settings & Input Formula 5 defines the UI scale but not its mechanism, and ADR-0001 left it to this ADR. The HUD must be laid out inside the world's rectangle (no element over a 21:9 bar), must never take focus or input, and must cost at most 0.5 ms of CPU (AC-20). Screens must work by mouse, keyboard and gamepad under 4.6's split focus.

### Constraints
- `display/window/stretch/mode` is `disabled` (ADR-0001 §3): the root viewport is the window in screen pixels, so no engine stretch scales the UI.
- Nothing at `layer` 100 or above except the cover and the CRT (ADR-0007).
- Settings & Input is the only reader of devices; GUI focus moves only by its `ui_*` pulses (ADR-0005 points 1, 5).
- No autoloads beyond ADR-0002's one; no `get_node` to `/root`; each owner builds its own layer in `setup`.
- Text through `tr()` from the first UI story (architecture.md, Can defer: localisation).
- Solo developer: one mechanism for every surface.

### Requirements
- Fixed layer order: upscale < HUD < prompt < screens and phone < player fade < pause and Settings < notices < cover < CRT.
- Formula 5: `drawn = authored × content_scale × ui_scale`, `content_scale = min(w/1280, h/720)`; panels authored within 853 × 480; full-screen screens fill the frame and scroll (Settings AC-37, AC-44).
- UI inside `RetroGrid.used_rect` (Retro Rendering Edge Cases; HUD rule 4).
- HUD: no focus, no consumed click (HUD rule 3); shown only in play (rule 5); timing frozen with the solo pause (AC-19); ≤ 0.5 ms CPU (AC-20).
- Prompt: glyph, verb, name at a fixed point just below the view centre, in the reserved band 0.55–0.75 of the height (Interaction rule 8; HUD UI Requirements).
- Screens operable by mouse alone, keyboard alone and gamepad alone (Settings UI Requirements).
- Screen-reader announcements for banners, warnings and priority 1–2 messages (HUD rule 18, provisional).

## Decision

**1. The `UILayers` table.** One constants script, extending ADR-0007's:

| Constant | `layer` | Owner | Holds |
|---|---|---|---|
| `UPSCALE` | 0 | RetroFrame | The nearest upscale `TextureRect` (ADR-0001) |
| `HUD` | 10 | HUD & Catch Banner | Meters, cash, stringer, cues, message line, warnings, banners |
| `PROMPT` | 20 | Interaction (E) | The interact prompt |
| `SCREENS` | 30 | Each screen's owner | Dock menus (Inventory), the stand-in screen (Deliveries), the main menu (VS), the Flip Phone (VS) |
| `PLAYER_FADE` | 40 | Player Controller | ADR-0006 point 10's fade |
| `PAUSE` | 50 | Settings & Input | The solo pause menu, Settings, Rebind Capture, the display-confirmation modal |
| `NOTICES` | 60 | Settings & Input, Save/Load | Settings' notices, the saving indicator, the screen-reader announcer (point 9) |
| `DEBUG` | 90 | Debug tools | Debug builds only |
| `COVER` | 100 | Scene Flow | ADR-0007 |
| `CRT` | 110 | RetroFrame | ADR-0001 |

The player fade sits above screens and the phone (ADR-0006) and below Pause, so a solo pause opened during a frozen `lie_down` fade is not dimmed by it. Notices sit under the cover, so a notice raised during a load shows when the cover lifts. *Owner-confirmed default (2026-12-16):* the numbers and the Pause-over-fade order.

**2. One `UiFrame` per layer, kept by `RetroFrame`.** Each UI layer's owner creates its `CanvasLayer` (as a child of its own module node, which is in the root viewport) and puts one `UiFrame` (`Control`) in it, registered with `frame.register_ui_frame(ui_frame)`. On every grid or UI-scale change `RetroFrame` sets each registered frame:
- `position = used_rect.position`; `scale = Vector2(s, s)`; `size = used_rect.size / s`;
- with `s = content_scale × ui_scale`, `content_scale = min(used_w / 1280, used_h / 720)`.

So every UI is laid out in one **logical canvas** of `used_rect / s` units: 1280 × 720 at 1920×1080 and 100%, 853 × 480 at 1280×720 and 150%. Formula 5 follows for every element with no per-element maths, a panel authored within 853 × 480 fits at any scale, and a full-screen screen anchored full-rect fills the frame and scrolls what does not fit (Formula 5's two authoring rules). `content_scale` is computed from the used rectangle, not the window: the two are equal except outside 4:3–21:9, where Formula 1 adds bars and using the rectangle keeps UI off them (Retro Rendering Edge Cases). *Owner-confirmed default (2026-12-16):* full-screen screens (Settings, the main menu) fill the used rectangle, not the window's bars. `RetroFrame` reads `ui_scale` with `value(&"ui_scale")` in `setup` and on `setting_changed` (ADR-0005 point 9). The pure `UiScale.compute(used_size, ui_scale) -> float` carries the arithmetic and is unit-tested against AC-37.

**3. One project `Theme`.** `res://ui/theme/game_theme.tres` is set on every `UiFrame` and inherited by everything under it. It carries the art bible's UI palette, the fonts and type sizes at the 1280 × 720 reference, the Plate and button styleboxes, a **focus** stylebox (keyboard/gamepad focus) distinct from the **hover** style (mouse), and 2 px minimum strokes (Retro Rendering AC-25; strokes at least 2 screen pixels at 80%). No UI script sets a colour, font or size in code; HUD timing knobs live in `data/tuning/hud.json` (ADR-0004). Text is crisp under `scale` by the route verification item 1 picks; the default route is MSDF fonts on text nodes with a linear `texture_filter`, while icons and plates keep the project's nearest filter (ADR-0001 §3).

**4. The HUD and the prompt are passive.** `UiFrame.make_passive()` sets `mouse_filter = MOUSE_FILTER_IGNORE` and `focus_mode = FOCUS_NONE` on the frame and every descendant (the 4.5 recursive property replaces the walk once verified, item 3). The HUD's and prompt's frames are passive, so no click is consumed and no focus is taken (HUD rule 3). The HUD is shown in Gameplay and Phone, kept under Settings and Rebind Capture opened from play, and hidden in Cutscene / Loading and Main Menu, by its `CanvasLayer.visible`, on `input_context_changed` (ADR-0003; HUD rule 5).

**5. HUD timing and cost.** One `HudPresenter.tick(delta)` is called by `Main._process` in the presentation step (ADR-0002); no HUD control has its own `_process`. Holds, fades and slides advance on `Session.game_dt`, so they freeze with the solo pause (AC-19) and stop with the HUD hidden; screens and modal countdowns run on real `delta` (ADR-0002 Decision 6). Queues and holds (message line, banners, on-change elements) are `RefCounted` logic classes unit-tested without nodes. For AC-20's 0.5 ms: text is written only when its value changes, nothing is allocated per frame, animation moves `position`, `modulate` or (inside containers) `offset_transform_*` (4.7), never a container's minimum size, so layout is not recomputed each frame.

**6. Screens: the `ScreenBase` focus contract.** Every focusable screen (dock menus, stand-in screen, pause, Settings, the main menu, the phone) extends `ScreenBase` (`Control`):
- `open()`: its owner calls `set_context()` (ADR-0005), shows it and calls `grab_focus()` on `first_focus` (ADR-0005 point 5).
- Keyboard and gamepad focus moves only by Settings & Input's `ui_*` pulses; the mouse hovers and clicks independently (4.6 dual focus). **A mouse press on a focusable control also calls `grab_focus()` on it**, so the next key or pad press continues from what the player last clicked (verification item 4). *Owner-confirmed default (2026-12-16).*
- `ui_cancel` goes back a page, then closes (Settings rule 19's back-then-close; ADR-0005's Dock Menu row). A child screen (a confirm dialog) stores the control that opened it and returns focus there on close.
- `close()`: the owner restores the previous context; in Gameplay Settings & Input releases GUI focus (ADR-0005).
There is no global screen stack: ADR-0005's one-context rule already serialises screens, and each owner restores its own. Tabs use `TabContainer` (4.6: tab properties editable in the inspector).

**7. Interaction's prompt (the prompt half of TR-interaction-001).** Interaction owns a `CanvasLayer` at `UILayers.PROMPT` with a passive `UiFrame` holding `InteractPrompt`: the glyph from `settings_input.binding_label(&"interact")`, then `tr(verb)` (or the owner's `text`), then `tr(name)`, centred horizontally at `prompt_y_frac` of the logical frame's height (the 0.55–0.75 band reserved by the HUD). It is shown only with a first answer from the owner, dimmed with no tint when `usable` is false (Interaction rule 9), and refreshes its glyph on `active_device_changed` and on `setting_changed` for bindings, in the same frame (HUD AC-19). The prompt is fixed, never world-anchored (Interaction rule 8).

**8. World-anchored UI.** `RetroFrame.world_to_window(world_pos)` (ADR-0001) maps `Camera3D.unproject_position` from the W_int × 270 grid to window pixels: `used_rect.position + p × used_rect.size / Vector2(w_int, 270)`. This ADR adds `RetroFrame.is_in_view(world_pos) -> bool` (false behind the camera or outside the grid) and `UiFrame.window_to_local(p) = (p − used_rect.position) / s`. A caller must check `is_in_view` before placing anything. The MVP has no world-anchored element (the HUD has no aiming mark, rule 4; the prompt is fixed); the contract exists for co-op nameplates (Alpha) and must not be bypassed by calling `unproject_position` directly.

**9. Accessibility hooks.** One `Announcer` per machine on `UILayers.NOTICES`: a `Label` with `accessibility_live` at the polite mode (`AccessibilityServer.AccessibilityLiveMode`, 4.7 type), never focusable. `announcer.say(text_id)` sets its text. The HUD calls it for every catch, unlock and milestone banner, the warnings and priority 1 and 2 messages (HUD rule 18). It is built at the MVP and verified on macOS (acceptance condition 5); if live regions do not announce, `say` stays a no-op and HUD Open Question 1 returns to the owner. Every focusable control gets an accessible name from its visible `tr()` label (the accessibility-name property is item 2's check). Keeping anything from being conveyed by colour alone (HUD rule 16) is the theme's and the UX spec's job.

**10. Owners and screens at the MVP.**
- HUD & Catch Banner: `UILayers.HUD`.
- Interaction: `UILayers.PROMPT` (point 7).
- Inventory & Storage: Smoke & Tackle and Stash on `UILayers.SCREENS`, in the Dock Menu context (ADR-0005).
- Deliveries & Drop Box: **the stand-in screen** (its rules 14–15) on `UILayers.SCREENS`, two `TabContainer` tabs (Jimmy, The Guy), every price and refusal from Economy. **It runs in the Dock Menu context** like the other dock menus. *Owner-confirmed default (2026-12-16):* ADR-0005 names only Smoke & Tackle and Stash for that context, so its transition list gains the stand when this ADR is accepted. Retired at the Vertical Slice by the Flip Phone.
- Settings & Input: pause menu, Settings (four tabs), Rebind Capture, the display-confirmation modal on `UILayers.PAUSE`; its notices on `UILayers.NOTICES`. When Settings is opened from play, its panel leaves the world visible so Brightness, wobble and CRT changes show at once (Retro Rendering UI Requirements).
- Save/Load: the saving indicator on `UILayers.NOTICES`, in the HUD's reserved bottom-right zone.
- Main Menu & Intro (Vertical Slice): its screens on `UILayers.SCREENS`, over the world at pinned Dusk (`frame.pin_hour`, ADR-0010); the intro's cards ride Scene Flow's cover (ADR-0007, ADR-0013).

### Architecture Diagram

```
 root viewport (stretch disabled; ADR-0001)
  layer   0  UPSCALE      RetroFrame: TextureRect → used_rect
  layer  10  HUD          HUD & Catch Banner ─ UiFrame (passive)
  layer  20  PROMPT       Interaction        ─ UiFrame (passive) ─ InteractPrompt @ prompt_y_frac
  layer  30  SCREENS      Inventory, Deliveries stand-in (MVP); Main Menu, Phone (VS) ─ UiFrame ─ ScreenBase
  layer  40  PLAYER_FADE  Player Controller (ADR-0006)
  layer  50  PAUSE        Settings & Input: pause, Settings, Rebind, display confirm ─ ScreenBase
  layer  60  NOTICES      Settings notices, Save indicator, Announcer (accessibility_live polite)
  layer  90  DEBUG        debug builds only
  layer 100  COVER        Scene Flow (ADR-0007)
  layer 110  CRT          RetroFrame (ADR-0001)

 RetroFrame: grid_changed or setting_changed(ui_scale)
   s = min(used_w/1280, used_h/720) × ui_scale
   each registered UiFrame: position = used_rect.position, scale = s, size = used_rect.size / s
 Settings & Input ─ui_* pulses─► GUI keyboard/gamepad focus      mouse ─► hover / click (+ grab_focus)
```

### Key Interfaces

```gdscript
## Constants. One script; the only source of `layer` values.
class_name UILayers
const UPSCALE := 0
const HUD := 10
const PROMPT := 20
const SCREENS := 30
const PLAYER_FADE := 40
const PAUSE := 50
const NOTICES := 60
const DEBUG := 90
const COVER := 100   # ADR-0007
const CRT := 110     # ADR-0001

## Pure Formula 5. Unit-tested (Settings & Input AC-37).
class_name UiScale extends RefCounted
static func compute(used_size: Vector2i, ui_scale: float) -> float

## The root of every UI layer. Sized and scaled only by RetroFrame.
class_name UiFrame extends Control
func make_passive() -> void                     # mouse IGNORE, focus NONE, recursively
func window_to_local(window_pos: Vector2) -> Vector2

## Additions to RetroFrame (ADR-0001)
signal ui_frame_changed(used_rect: Rect2i, s: float)
func register_ui_frame(f: UiFrame) -> void
func unregister_ui_frame(f: UiFrame) -> void
func ui_scale_factor() -> float                  # s
func is_in_view(world_pos: Vector3) -> bool      # use before world_to_window

## Every focusable screen.
class_name ScreenBase extends Control
@export var first_focus: Control
signal closed
func open() -> void                              # owner has already called set_context
func close() -> void
func back() -> bool                              # ui_cancel: true if a page was popped, false = close

## Screen-reader hook (HUD rule 18, provisional)
class_name Announcer extends Label
func say(text_id: StringName) -> void
```

### Implementation Guidelines
- Every UI `CanvasLayer` **must** take its `layer` from `UILayers`; no literal layer numbers. Nothing **may** use 100 or above except `COVER` and `CRT`.
- Every UI layer **must** have exactly one `UiFrame` root, registered with `RetroFrame`. No UI code **may** set its own position or scale from the window size, or read `get_viewport().size` for layout.
- Every element **must** be authored at the 1280 × 720 reference in logical units; scaled panels **must** fit 853 × 480 (`ui_max_panel_width`, `ui_max_panel_height`).
- UI **must never** be added inside any SubViewport of the frame chain (ADR-0001).
- The HUD's and the prompt's frames **must** be passive (`make_passive()`); no HUD element **may** take focus or consume a click.
- HUD timers **must** advance on `Session.game_dt`; screens and modals **must** use real `delta`. No HUD control **may** override `_process`; `HudPresenter.tick` is the only HUD update.
- HUD labels **must** be written only when their value changes; HUD code **must not** allocate per frame.
- Every focusable screen **must** extend `ScreenBase`, call `grab_focus()` on `first_focus` when opened, call `grab_focus()` on a control the mouse presses, and be tested by mouse alone, keyboard alone and gamepad alone.
- No screen **may** read input itself; navigation arrives as `ui_*` pulses from Settings & Input (ADR-0005).
- Colours, fonts, sizes and styleboxes **must** come from the project `Theme`; HUD timing knobs from `data/tuning/hud.json`.
- Every player-facing string **must** go through `tr()`; glyphs **must** come from `SettingsInput.binding_label`, never a hard-coded key name.
- World-anchored UI **must** use `RetroFrame.is_in_view` and `world_to_window`, never `Camera3D.unproject_position` directly.
- Announcements **must** go through `Announcer.say`; no other control **may** set `accessibility_live`.

## Alternatives Considered

### Alternative 1: Window `content_scale_factor` or a canvas stretch mode
- **Description**: Let Godot scale the whole canvas (`content_scale_factor`, or stretch `canvas_items`).
- **Pros**: Built in; fonts oversample automatically under `canvas_items` stretch.
- **Cons**: ADR-0001 pins stretch `disabled` so the upscale lands on exact screen pixels; a canvas stretch would scale the upscale and the CRT's line rows too. It also scales every layer by one factor, with no per-layer exemption.
- **Rejection Reason**: Breaks ADR-0001's frame.

### Alternative 2: Scale the theme instead of the canvas
- **Description**: Multiply font sizes, margins, icon sizes and minimum sizes by `s` in a theme copy; keep `scale` at 1.
- **Pros**: Text is rasterised at its final size, always crisp.
- **Cons**: Every hard size in every scene must be scaled too, so authoring at the reference breaks, and a missed one shows at the wrong size. Formula 5's "authored × s" becomes a rule for every node.
- **Rejection Reason**: Far more surface for one solo developer. Kept as the fallback if verification item 1 fails for text.

### Alternative 3: A global screen stack service
- **Description**: One Foundation `UiStack` that every screen pushes and pops, owning focus restore and back.
- **Pros**: One place for back navigation.
- **Cons**: A new Foundation service that Core and Feature screens must call; it duplicates the context table ADR-0005 already enforces.
- **Rejection Reason**: Contexts already allow one menu at a time; `ScreenBase` covers the rest.

### Alternative 4: One `CanvasLayer` for all UI with z-ordering
- **Description**: A single UI layer; order by tree position or `z_index`.
- **Pros**: Fewer nodes.
- **Cons**: Order then depends on build order and tree position across modules; ADR-0006 and ADR-0007 already rely on numbered layers.
- **Rejection Reason**: Numbered layers are explicit and scannable.

## Consequences

### Positive
- One mechanism places and scales every UI surface; Formula 5 holds by construction and is tested once.
- No UI can land on a bar or inside the world chain.
- The HUD cannot steal input or focus; the cost rules make AC-20 checkable.
- The focus contract is the same for every screen, built over ADR-0005's pulses.

### Negative
- `RetroFrame` gains UI-frame registration (sizing only; it draws no UI).
- Text crispness under `scale` is unproven (item 1) and may force MSDF fonts or Alternative 2 for text.
- The stand-in screen joins the Dock Menu context, a wording change to ADR-0005 at acceptance.
- Notices under the cover are invisible during a load.

## Risks
- **Scaled text blurs** (item 1). *Mitigation:* MSDF fonts with a linear filter on text nodes; failing that, Alternative 2 for font sizes only.
- **A click does not move keyboard focus, or moves it twice** (item 4). *Mitigation:* the `ScreenBase` rule calls `grab_focus()` explicitly, so it holds either way; tested both ways.
- **Live regions do not announce, or steal focus** (item 2). *Mitigation:* `say` becomes a no-op; HUD Open Question 1 goes back to the owner; not a blocker for acceptance.
- **The HUD exceeds 0.5 ms** (AC-20). *Mitigation:* the change-only text rule; profile the banner slide-in, the likely cost, and use `offset_transform_*` to avoid container re-layout.
- **A layer order mistake hides a fade or a notice** (item 5). *Mitigation:* acceptance condition 1's screenshot, and a CI scan for literal `layer =` values.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| hud-catch-banner.md | Rules 1–17: meters, cash, stringer, cues, message line, warnings, banners; owns no gameplay value (TR-hud-catch-banner-001) | Points 1, 4, 5, 10: the HUD's layer, passive frame, presenter and logic classes; values only from events and queries (ADR-0003) |
| hud-catch-banner.md | Rule 2, rule 4, UI Requirements: native UI outside the world chain; UI scale; inside the world rectangle; `world_to_window` (TR-hud-catch-banner-003) | Points 2, 8 |
| hud-catch-banner.md | AC-20: ≤ 0.5 ms CPU (TR-hud-catch-banner-004) | Point 5's cost rules; acceptance in the first HUD story |
| hud-catch-banner.md | Rule 3: no focus, no consumed click | Point 4 |
| hud-catch-banner.md | Rule 5 and AC-19: shown only in play, frozen with the solo pause | Points 4, 5 |
| hud-catch-banner.md | Rule 17: strokes ≥ 2 px, text at UI scale; rule 18: screen-reader announcements (provisional) | Points 3, 9 |
| hud-catch-banner.md | UI Requirements: the reserved prompt band and save-indicator corner | Points 7, 10 |
| settings-input.md | Formula 5, AC-37, AC-44: UI scale; panels within 853 × 480; full-screen screens fill and scroll | Point 2: `UiFrame`, `UiScale.compute` |
| settings-input.md | Rules 10–14 and UI Requirements: Settings screen and rebinding list, operable by mouse, keyboard and gamepad; dual focus tested (TR-settings-input-004, the screens half) | Points 6, 10 (`ScreenBase` on `UILayers.PAUSE`); the capture logic stays ADR-0005's |
| main-menu-intro.md | Title at pinned Dusk; New Sesh slots, Repack, Delete, Help, Credits, Settings, Quit (TR-main-menu-intro-001) | Points 6, 10: `ScreenBase` screens on `UILayers.SCREENS` over the pinned world (ADR-0010 `pin_hour`); slots and loads stay ADR-0012/0013's |
| interaction.md | Rule 8: glyph, verb, name at a fixed point below the view centre, native, untinted (the prompt half of TR-interaction-001) | Point 7 |
| deliveries-drop-box.md | Rules 14–15: the MVP stand-in screen, Jimmy and The Guy tabs (TR-deliveries-drop-box-003) | Point 10 |
| retro-rendering.md | Rule 1 step 4; Edge Cases (UI inside the clamped rectangle; text under 270 px protected by UI scale) | Points 1, 2 |

TR-interaction-001 and TR-settings-input-004 are registered; the HUD, Main Menu and Deliveries IDs above are provisional (not yet in `tr-registry.yaml`) until `/architecture-review` registers them.

## Performance Implications
- **CPU**: one HUD tick per frame within AC-20's 0.5 ms; `UiFrame` resizing only on grid or scale change; the prompt updates on target or device change only.
- **GPU**: canvas draws at native resolution for visible layers only; text and plates are cheap. The CRT's screen copy (ADR-0001) is unchanged.
- **Memory**: one theme and its fonts (MSDF atlases if chosen); negligible.
- **Load Time**: screens are built in their owners' `setup`, hidden; no load-time spike expected.
- **Network**: none. UI is local to each machine.

## Migration Plan
No production code exists. First stories: `UILayers` and `UiScale` (with AC-37 tests); `UiFrame` registration in `RetroFrame`; the theme stub; the HUD's message-line and banner logic classes; Interaction's prompt; `ScreenBase` with the stand-in screen as its first user. At acceptance, ADR-0005's Dock Menu transition list gains the stand-in screen and ADR-0001's Key Interfaces gain `register_ui_frame` and `is_in_view` (wording, made by the owner's accept run, not by this file).

## Validation Criteria
- Unit tests: `UiScale.compute` (AC-37's three cases), the HUD message queue and banner queue (HUD's Logic ACs), `ScreenBase.back`.
- Acceptance conditions 1–5 with retained screenshots.
- HUD AC-4 and AC-25 layout checks at 150% on 1280×720 and 1280×800 once the UX spec exists.
- Scans: no literal `layer =` on a `CanvasLayer`; no `_process` in HUD controls; no `unproject_position` outside `RetroFrame`; every string through `tr()`.

## Related
- ADR-0001 (UI layers, `world_to_window`, stretch disabled), ADR-0002 (ticks, `game_dt`), ADR-0003 (events), ADR-0005 (contexts, pulses, focus, glyphs), ADR-0006 (`PLAYER_FADE`), ADR-0007 (`COVER`, `CRT`), ADR-0010 (`pin_hour`)
- To write: ADR-0012 (slot summaries for the main menu), ADR-0013 (Start and Repack loads, the intro cover)
- GDDs: hud-catch-banner.md, settings-input.md (Formula 5, UI Requirements), main-menu-intro.md, interaction.md (rules 8–9), deliveries-drop-box.md (rules 14–15), retro-rendering.md (rule 1, Edge Cases)
