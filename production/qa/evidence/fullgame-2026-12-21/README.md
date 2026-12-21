# C3 full play-through — 2026-12-21

Capture: `tests/integration/fullgame/fullgame_capture.gd`
(`godot --path . -s res://tests/integration/fullgame/fullgame_capture.gd`). Result: **36 checks, 0 failures**.

One run from the title through three in-game days, by real key events wherever a player presses keys:

| Shot | What it shows |
|---|---|
| 01_title | Boot lands on the title (first launch: New Sesh first) |
| 02_intro | New Sesh plays the intro; held E skips it |
| 03_wake_in_shack | Day 1, 7:00 AM, first save already on disk |
| 04_dock | Walked out of the shack with W (2.5 m/s) |
| 05_catch_on_water | Boarded (push-off skipped with a hold of E); three real catches (cast, FISH ON, needle) |
| 06_drop_box | Climbed out (skipped); the stringer dropped in the box |
| 07_day2_collected | The bed ran the overnight; Jimmy's payout collected |
| 08_phone_the_guy | The Guy on the flip phone, Bluegill Dream open |
| 09_smoked_on_water | Day 3: order and Jane's food delivered and collected, Cooler packed, F smokes (Chill Meter rises) |
| 10_chilled_catch | Q ate a Cooler snack; a catch while chilled |
| 11_map_pinned | The pond logged; the next pond's picture bought and pinned |
| 12_new_pond | Go: the put-in of Lake Winnipe-SMOKE-ee, in the kayak |
| 13_title_repack | Head home, then Turn & Burn back to the title (Repack first) |
| 14_repacked | Repack: day, cash, owned pond and log all restored |

**Grind skip (not the real path):** after the three real catches, the rest of Lil' Puffin' Pond's
entries are logged through `fish_landed`, the same event a real catch sends, and the run adds a
little test cash (the few real catches pay less than a starter order and a picture).

**Known look departures (recorded in the build plan):** put-in levels are built in code from the
same dock template (B3), so shot 12 resembles the home dock without the shack; the Map is text, not
pictures.
