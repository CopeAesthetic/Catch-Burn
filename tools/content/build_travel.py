#!/usr/bin/env python3
"""Writes data/content/travel.json (Pond & Area Travel rule 1): each area's palette and its four
ponds in order, with each pond level's shape (seeded) and its recorded reach_m (Formula 1).
The pond order comes from data/content/fish.json, which owns each pond's area."""
import json, pathlib, random

ROOT = pathlib.Path(__file__).resolve().parents[2]
PALETTES = {
    "north_east":        {"ground": "#4f6b3a", "tree": "#2f5a3a", "trunk": "#5a4632", "sand": "#b8a676", "rock": "#6e6e66", "style": "pine"},
    "mid_atlantic":      {"ground": "#56703c", "tree": "#3d6a32", "trunk": "#5e4630", "sand": "#b9a47a", "rock": "#77746a", "style": "broadleaf"},
    "south_east":        {"ground": "#4a5f30", "tree": "#355a2a", "trunk": "#6a5a44", "sand": "#a89a6a", "rock": "#6a6a5a", "style": "cypress"},
    "mid_west":          {"ground": "#6a7a3e", "tree": "#4a6a34", "trunk": "#5a4a34", "sand": "#c0ac7a", "rock": "#7a7466", "style": "broadleaf"},
    "pacific_northwest": {"ground": "#3c5a34", "tree": "#24452c", "trunk": "#4a3a2a", "sand": "#8a8270", "rock": "#5e625e", "style": "pine"},
    "west_coast":        {"ground": "#7a7a48", "tree": "#4a6438", "trunk": "#5a4a3a", "sand": "#c8b48a", "rock": "#847a6a", "style": "broadleaf"},
    "south_west":        {"ground": "#a08a5a", "tree": "#6a7a44", "trunk": "#6a5038", "sand": "#d0b884", "rock": "#9a7a5a", "style": "scrub"},
    "us_islands":        {"ground": "#5a8040", "tree": "#3a7a3a", "trunk": "#7a6040", "sand": "#e0d0a0", "rock": "#6e6a5e", "style": "palm"},
}


def main():
    fish = json.loads((ROOT / "data/content/fish.json").read_text())
    areas = []
    for a in fish["areas"]:
        ponds = []
        for k, pid in enumerate(a["ponds"]):
            rng = random.Random(pid)
            w = rng.choice([60, 70, 80])
            d = rng.choice([60, 70, 90])
            # reach_m: the longest paddle from the far corner to the put-in berth (Formula 1).
            reach = round(((w / 2) ** 2 + (d + 3) ** 2) ** 0.5)
            ponds.append({"id": pid, "order": k + 1, "water_w": w, "water_d": d, "seed": rng.randint(1, 9999),
                          "reach_m": reach, "picture": f"res://assets/art/map/{pid}.png"})
        areas.append({"id": a["id"], "palette": PALETTES[a["id"]], "dock_to_box_s": 6.0, "ponds": ponds})
    out = {"format": 1, "areas": areas}
    (ROOT / "data/content/travel.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("areas", len(areas), "ponds", sum(len(a["ponds"]) for a in areas))


if __name__ == "__main__":
    main()
