# AC-31 edge walker — 2026-12-21

Capture: `tests/integration/edge_walker/edge_walker_capture.gd`
(`godot --path . -s res://tests/integration/edge_walker/edge_walker_capture.gd`). Result: **43 checks, 0 failures**
(before the edge walls: 19 failures).

Player Controller AC-31 (rule 9). On the home level, a player on foot faces each of 13 edges and holds W for
10 s: the four shack walls (the front one beside the door, not at it: AC-32), the porch ends, the bank either
side of the dock, the path's side, the dock's sides and end, and behind the shack. Every frame it checks that
the body never enters the water, never leaves the walkable area (the shack and porch; the yard x -16..16,
z -5..18; the dock) and is never placed (no jump over 1 m). Then the route shack, door, porch, path, dock end
is sampled every 0.1 m for steps over 0.3 m and slopes over 40 degrees.

The edges are invisible walls on the `foot_wall` layer (ADR-0006 point 5): only the foot body meets them,
so the kayak and Interaction's cast pass through.

| Shot | What it shows |
|---|---|
| 01_dock_end_hold | Five seconds into holding W at the dock's end: still on the deck at eye height, nothing drawn |
| 02_bank_hold | Five seconds into holding W at the bank east of the dock |
