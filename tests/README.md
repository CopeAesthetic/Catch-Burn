# Test Infrastructure

**Engine**: Godot 4.7 (installed 4.7.2.stable)
**Test Framework**: gdUnit4 6.2.3 (`addons/gdUnit4/`, capital U)
**CI**: `.github/workflows/tests.yml`
**Setup date**: 2026-12-16

## Directory Layout

```
tests/
  unit/           # Isolated unit tests (formulas, state machines, logic), one folder per system
  integration/    # Cross-system tests (Main composition, build and shutdown order)
  smoke/          # Critical path test list for the /smoke-check gate
```

```
production/qa/
  evidence/       # Screenshot logs and manual test sign-off records
```

> **Manual evidence lives under `production/qa/evidence/`, not `tests/`** — that
> is where every consumer reads it.

## Running Tests

Import first. A fresh clone has no `.godot/` class cache, and a run without one
exits **1** (`GdUnitCmdTool.gd` did not load, so no test ran). Run it again after
adding a new `class_name` script, or the cache fails valid code with 105.

```bash
"/Applications/Godot.app/Contents/MacOS/Godot" --headless --path . --import
```

Then the suite (this is `commands.test` in `project.yaml`):

```bash
"/Applications/Godot.app/Contents/MacOS/Godot" --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode
```

Exit codes:

| Code | Meaning |
|---|---|
| 0 | Every test passed |
| 100 | At least one test failed |
| 101 | Every test passed, but a test leaked nodes (a warning, not a failure) |
| 103, 104 | gdUnit4 could not run (headless refused, Godot older than 4.3) |
| 105 | A test script does not parse |
| 1 | `GdUnitCmdTool.gd` did not load; no test ran (import first) |

`--ignoreHeadlessMode` is required, or gdUnit4 refuses to run headless.
`--remote-debug tcp://127.0.0.1:0` is required too: without it a script error
opens Godot's interactive debugger and the run waits at a `debug>` prompt
forever instead of exiting 105. It makes every run print two `ERROR:` lines
about the remote port; they are expected.

**A run that finds no tests prints `No test cases found` and exits 0. That is
not a pass.**

The scripted pre-alpha play-through is separate from the suite:

```bash
"/Applications/Godot.app/Contents/MacOS/Godot" --path . -s res://tests/integration/prealpha/prealpha_capture.gd
```

## Installing gdUnit4 (fresh machine)

gdUnit4 is committed in `addons/`, so a clone already has it. To check:

1. `res://addons/gdUnit4/bin/GdUnitCmdTool.gd` exists (capital U)
2. Project → Project Settings → Plugins → GdUnit4 is enabled
3. Run the import command above once

## Test Naming

Godot: file `[system]_[feature]_test.gd`, function `test_[scenario]_[expected]`
(`.claude/rules/test-standards.md`):
`economy_price_test.gd` → `test_base_price_returns_expected_value()`

## Story Type → Test Evidence

| Story Type | Required Evidence | Location |
|---|---|---|
| Logic | Automated unit test — must pass | `tests/unit/[system]/` |
| Integration | Integration test OR playtest doc | `tests/integration/[system]/` |
| Visual/Feel | Screenshot + lead sign-off | `production/qa/evidence/` |
| UI | Retained screenshot of each screen touched | `production/qa/evidence/` |
| Config/Data | Smoke check pass | `production/qa/smoke-*.md` |

## CI

Tests run automatically on every push to, and every pull request into, `main`
or `setup/studio-template` (the repo's current default branch; it has no `main` yet).
A failed test suite blocks merging. If you protect `main`, require the
`Run GdUnit4 Tests` job check, not `test-results`: that check run concludes
success even when a test fails.
