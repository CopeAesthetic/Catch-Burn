"""Writes data/content/cosmetics.json: each area's six-piece regional set (Cosmetics rule 5).

Milestone -> slot, the GDD's North East default applied to every area: pond 1 -> rod skin,
pond 2 -> hat, pond 3 -> smoke skin, pond 4 -> jacket, the area -> kayak skin, the area's
Lost Legends -> set piece. Names are puns on real places, never real brands (Pillar 3).
Colours avoid the UI's semantic colours (rarity colours, FISH ON red/green, Chill lime,
Munchies orange). Run from the repo root: python3 tools/content/build_cosmetics.py
"""
import json

ORDER = ["rod", "hat", "smoke", "jacket", "kayak", "set_piece"]

# area -> six (name, colour, accent) in ORDER
SETS = {
    "north_east": [("Nor'easter Rod Wrap", "#3a5a8a", "#e8e0c8"), ("Puffin Beanie", "#2a2a3a", "#e8e0c8"),
                   ("Maple Haze Wrap", "#8a3a2a", "#d8a060"), ("Lobster Shack Flannel", "#7a2a2a", "#2a2a2a"),
                   ("Fall Foliage Hull", "#b8602a", "#e8c070"), ("Lighthouse Lamp", "#e8e0c8", "#a83a3a")],
    "mid_atlantic": [("Crab Shack Rod Tape", "#c8a050", "#3a4a6a"), ("Boardwalk Visor", "#f0e8d0", "#3a6a8a"),
                     ("Old Bay Haze Wrap", "#a8603a", "#e8d090"), ("Chesapeake Windbreaker", "#3a4a7a", "#e8e0c8"),
                     ("Blue Crab Hull", "#3a6aa8", "#c86a4a"), ("Rowhouse Stoop Sign", "#8a4a3a", "#f0e8d0")],
    "south_east": [("Gator Grip Wrap", "#4a5a2a", "#c8b070"), ("Swamp Boonie", "#6a6a3a", "#4a3a2a"),
                   ("Sweet Tea Swirl", "#8a5a2a", "#e8c890"), ("Spanish Moss Poncho", "#7a8a6a", "#4a4a3a"),
                   ("Airboat Fan Hull", "#d8d0b0", "#4a5a6a"), ("Porch Swing", "#c8b890", "#5a4a3a")],
    "mid_west": [("Cornfield Wrap", "#d8b850", "#5a6a3a"), ("Ice Fishing Trapper", "#5a3a2a", "#e8e0d0"),
                 ("Hotdish Haze", "#a87a4a", "#e8d8b0"), ("Lake Effect Parka", "#4a6a8a", "#e8e8e8"),
                 ("Walleye Gold Hull", "#c8a03a", "#5a5a3a"), ("Supper Club Neon", "#c84a8a", "#3a3a5a")],
    "pacific_northwest": [("Doug Fir Rod Wrap", "#2a4a3a", "#a8885a"), ("Rain Bucket Hat", "#d8c83a", "#2a3a3a"),
                          ("Drip Coffee Swirl", "#4a3a2a", "#c8a880"), ("Flannel Fog Shirt", "#6a3a3a", "#3a3a3a"),
                          ("Orca Hull", "#1a1a22", "#f0f0f0"), ("Rain Barrel", "#5a6a7a", "#3a4a3a")],
    "west_coast": [("Surf Wax Wrap", "#e8d8b0", "#3a8aa8"), ("Sun Bleached Cap", "#d8d0c0", "#a8c8d8"),
                   ("Golden Hour Glaze", "#e8a85a", "#8a4a6a"), ("Fog City Hoodie", "#8a8a90", "#c8c8d0"),
                   ("Sunset Stripe Hull", "#e87a5a", "#5a3a7a"), ("Surfboard Rack", "#3a8aa8", "#e8d8b0")],
    "south_west": [("Turquoise Inlay Wrap", "#3aa8a0", "#8a5a3a"), ("Sunburn Straw Hat", "#d8b878", "#8a3a2a"),
                   ("Desert Bloom Swirl", "#c86a8a", "#e8d8a0"), ("Canyon Duster", "#9a6a4a", "#d8c8a0"),
                   ("Red Rock Hull", "#a8442a", "#e8c890"), ("Saguaro Lamp", "#4a7a4a", "#e8d8a0")],
    "us_islands": [("Reef Wrap", "#3a9ab8", "#e8d870"), ("Palm Frond Hat", "#c8b870", "#3a6a3a"),
                   ("Coconut Cloud", "#e8e0d0", "#7a5a3a"), ("Tide Pool Shirt", "#3a7aa8", "#e8a8c8"),
                   ("Outrigger Hull", "#8a5a3a", "#3ab8a8"), ("Tiki Torch", "#7a5a3a", "#e8a83a")],
}


def main():
    travel = json.load(open("data/content/travel.json"))
    out = {"format": 1, "sets": {}}
    for a in travel["areas"]:
        area = a["id"]
        ponds = [p["id"] for p in sorted(a["ponds"], key=lambda p: p["order"])]
        keys = ["pond:" + ponds[0], "pond:" + ponds[1], "pond:" + ponds[2], "pond:" + ponds[3],
                "area:" + area, "legends:" + area]
        pieces = []
        for slot, key, (name, colour, accent) in zip(ORDER, keys, SETS[area]):
            pieces.append({"key": key, "slot": slot, "name": name, "colour": colour, "accent": accent})
        out["sets"][area] = pieces
    with open("data/content/cosmetics.json", "w") as f:
        json.dump(out, f, indent=1)
        f.write("\n")
    print("cosmetics.json: %d areas, %d pieces" % (len(out["sets"]), sum(len(v) for v in out["sets"].values())))


if __name__ == "__main__":
    main()
