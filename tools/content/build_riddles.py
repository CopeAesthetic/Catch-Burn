#!/usr/bin/env python3
"""Writes data/content/legend_riddles.json (Lost Legends rule 11): one riddle per Lost Legend,
id legend_riddle:<entry>, pointing at its key strain by its pond (Formula 1) without naming it."""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
LINES = [
    "{legend} won't wake for its own water's smoke. Bring the top shelf from {key}.",
    "Ask {key} for its best and burn it at {pond}. That's when {legend} comes up.",
    "Old-timers swore {legend} smells {key}'s top shelf from a mile off. Smoke it on {pond}.",
    "{pond} keeps {legend} asleep till the good stuff from {key} drifts over the water.",
]


def main():
    fish = json.loads((ROOT / "data/content/fish.json").read_text())
    names = {p["id"]: p["name"] for p in fish["ponds"]}
    legends = {e["pond"]: e for e in fish["entries"] if e["rarity"] == "lost_legend"}
    out = {}
    for a in fish["areas"]:
        ponds = a["ponds"]
        for i, pid in enumerate(ponds):
            key = ponds[(i + 1) % len(ponds)]
            e = legends[pid]
            out["legend_riddle:" + e["id"]] = LINES[i % len(LINES)].format(legend=e["name"], key=names[key], pond=names[pid])
    (ROOT / "data/content/legend_riddles.json").write_text(json.dumps({"format": 1, "riddles": out}, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("riddles", len(out))


if __name__ == "__main__":
    main()
