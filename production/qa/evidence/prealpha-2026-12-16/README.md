# Pre-alpha build — 2026-12-16

The first playable build of Catch n' Burn: one greybox pond (Lil' Puffin' Pond), one full day loop,
solo, Godot 4.7.2. Not committed yet.

## Run it

```bash
"/Applications/Godot.app/Contents/MacOS/Godot" --path . --windowed --resolution 1280x720
```

Or open `project.godot` in the editor and press Play (main scene `res://src/main/main.tscn`).

Controls: WASD move / paddle · mouse look · **E** use · hold **Space** to charge a cast, **Space**
to set the hook and to stop the needle · hold **F** smoke · **R** next strain · **Q** eat ·
**Tab** Unc's Fishing Log · **Esc** pause (controls are repeated in the pause menu).

## The loop it plays

Wake in the shack → walk to the dock → board the kayak → cast → wait for the bite → set the hook →
stop the needle on green/blue → fish onto the stringer → log all three Commons → The Guy sells you
Reggie (Bluegill Dream) on the dock payphone → climb out → drop the stringer in The Drop Box (or
Quick Sell to Jimmy) → sleep → Jimmy's payout waits in the box next morning → buy and smoke →
Chill Meter rises, rarer fish open up, the Munchies come.

## Checks

| Check | Command | Result |
|---|---|---|
| Unit tests, gdUnit4 6.2.3 (Fish DB rarity, Economy prices, Session time/RNG, KnobSchema) | `commands.test` in `project.yaml` (`Godot --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode`) | 26 passed, 0 failed, 0 orphans; exit 100 on a failure |
| Scripted play-through, 13 loop checks + screenshots in this folder | `Godot --path . -s res://tests/integration/prealpha/prealpha_capture.gd` | 0 failures |

gdUnit4 v6.2.3 is installed in `addons/gdUnit4` (from the project's GitHub release, owner-approved 2026-12-16) and enabled as an editor plugin. After adding new `class_name` scripts, run `Godot --headless --path . --import` once so the class cache sees them. The two `remote port` errors at the start of a run are expected (gdUnit4 points the debugger at port 0 on purpose).

## Screenshots

`01_wake_in_shack` · `02_dock_from_shore` · `03_dock_prompt_kayak` · `04_paddling_pond` ·
`05_cast_charge` · `06_fish_on` · `07_needle_gauge` · `08_catch_banner` · `09_unc_log` · `09b_get_out_line_is_out` ·
`10_dock_payphone` · `11_drop_box` · `11b_bed_prompt` · `12_smoked_dusk`

## Where it departs from the docs (known, on purpose)

- **No save to disk.** Save sections register and snapshot in memory (ADR-0008); the file format
  waits for ADR-0012 (Proposed).
- **No main menu, intro or audio.** Boots straight into the shack. Those epics are blocked on
  ADR-0011/0013/0014 (Proposed).
- **HUD, prompt, catch banner, menus and the Dock screens** are built ahead of ADR-0011's
  acceptance, on its proposed layer numbers (`src/shared/ui_layers.gd`). Expect rework if the
  owner changes the ADR.
- **No Drunk / beer, no Smoke & Tackle shop, no equip screen.** The starting kit is equipped
  from `data/content/gear.json`; "Cooler" in the HUD is the pack cooler.
- **Single player only**; Session keeps the player seam (ADR-0002) but no net code (ADR-0015).
- `data/areas.json` points at `res://` paths, not `uid://` (ADR-0004 asks for uids once the
  scenes are editor-saved).
- `AreaRoot` has two extra exports (`water_rect`, `pond_id`) and the Event Hub three extra
  signals (`focus_changed`, `stash_changed`, `message_posted`) not yet in ADR-0003.
- The retro blur is folded into the post shader rather than a separate pass (ADR-0001).
- The pond is greybox, built in code (`src/areas/lil_puffin_pond/lil_puffin_pond.gd`).
