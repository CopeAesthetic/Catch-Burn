#!/usr/bin/env bash
# Runs every run-and-observe capture in tests/integration/*/*_capture.gd, one at a time,
# windowed (they take screenshots into production/qa/evidence/). Prints one line per capture
# with its exit code and the capture's own last RESULT line; the log of each run goes to
# $LOG_DIR (default: a temp folder). Observations only: it never decides what a failure means.
set -u
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LOG_DIR="${LOG_DIR:-$(mktemp -d)}"
mkdir -p "$LOG_DIR"
echo "logs: $LOG_DIR"
for f in "$ROOT"/tests/integration/*/*_capture.gd; do
	rel="res://${f#"$ROOT"/}"
	name="$(basename "$f" .gd)"
	"$GODOT" --path "$ROOT" --windowed --resolution 1280x720 -s "$rel" >"$LOG_DIR/$name.log" 2>&1
	code=$?
	last="$(grep -E "RESULT|failures" "$LOG_DIR/$name.log" | tail -1)"
	echo "$name exit=$code $last"
done
