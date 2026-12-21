#!/usr/bin/env python3
"""Builds data/content/{fish,strains,gear}.json from design/catch-n-burn/content-areas-fish-strains.md.

The content file is the source of truth for names (areas, ponds, fish, strains, shop items).
Numbers the file does not give (weights, tags, gear modifiers) come from the tables below,
which follow the Gear & Item Database Formulas 2-3 and the Fish Database's tag rule 9.
Lil' Puffin' Pond keeps its hand-tuned data and ids (save compatibility).

Run: python3 tools/content/build_content.py
"""
import json
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "design/catch-n-burn/content-areas-fish-strains.md"
OUT = ROOT / "data/content"

RARITIES = ["common", "uncommon", "rare", "epic", "legendary", "lost_legend"]
RARITY_ROW = {"Common": "common", "Uncommon": "uncommon", "Rare": "rare", "Epic": "epic",
              "Legendary": "legendary", "Lost Legend": "lost_legend"}
AREA_IDS = ["north_east", "mid_atlantic", "south_east", "mid_west", "pacific_northwest",
            "west_coast", "south_west", "us_islands"]
AREA_NAMES = ["North East", "Mid Atlantic", "South East", "Mid West", "Pacific Northwest",
              "West Coast", "South West", "US Islands"]
TAGS = ["bass", "panfish", "catfish", "pike", "trout", "sturgeon", "carp", "gar", "baitfish", "saltwater"]

# keyword -> (max weight lb, tag). First match wins, so specific words come first.
SPECIES = [
    ("rock bass", 1.5, "panfish"), ("white bass", 3.5, "bass"), ("yellow bass", 1.5, "bass"),
    ("striped bass", 40, "bass"), ("hybrid striped", 15, "bass"), ("sunshine bass", 12, "bass"),
    ("peacock", 12, "bass"), ("bass", 10, "bass"),
    ("crappie", 3, "panfish"), ("bluegill", 1.5, "panfish"), ("sunfish", 1.2, "panfish"),
    ("pumpkinseed", 0.9, "panfish"), ("warmouth", 1.0, "panfish"), ("perch", 1.8, "panfish"),
    ("logperch", 0.1, "panfish"), ("darter", 0.05, "panfish"), ("mojarra", 1.0, "panfish"),
    ("tilapia", 5, "panfish"), ("oscar", 3, "panfish"), ("cichlid", 2, "panfish"),
    ("bullhead", 3, "catfish"), ("blue catfish", 100, "catfish"), ("flathead", 70, "catfish"),
    ("cat", 40, "catfish"), ("madtom", 0.1, "catfish"),
    ("muskellunge", 45, "pike"), ("muskie", 35, "pike"), ("pike", 25, "pike"), ("pickerel", 5, "pike"),
    ("walleye", 13, "pike"), ("sauger", 5, "pike"), ("snakehead", 18, "pike"),
    ("pikeminnow", 25, "pike"),
    ("salmon", 35, "trout"), ("king", 60, "trout"), ("steelhead", 20, "trout"), ("trout", 10, "trout"),
    ("char", 8, "trout"), ("dolly varden", 8, "trout"), ("grayling", 3, "trout"), ("whitefish", 6, "trout"),
    ("kokanee", 3, "trout"), ("mackinaw", 35, "trout"), ("tullibee", 2, "trout"), ("cisco", 2, "trout"),
    ("sturgeon", 150, "sturgeon"), ("paddlefish", 90, "sturgeon"),
    ("carp", 35, "carp"), ("buffalo", 45, "carp"), ("sucker", 6, "carp"), ("carpsucker", 8, "carp"),
    ("drum", 25, "carp"), ("koi", 15, "carp"), ("hitch", 1, "carp"), ("splittail", 2, "carp"),
    ("blackfish", 6, "carp"), ("chub", 3, "carp"), ("fallfish", 2, "carp"), ("peamouth", 1, "carp"),
    ("redside", 0.3, "baitfish"),
    ("gar", 80, "gar"), ("bowfin", 12, "gar"), ("alligator", 200, "gar"),
    ("shad", 5, "baitfish"), ("herring", 1, "baitfish"), ("smelt", 0.3, "baitfish"), ("shiner", 0.4, "baitfish"),
    ("minnow", 0.15, "baitfish"), ("dace", 0.1, "baitfish"), ("goby", 0.3, "baitfish"), ("mosquitofish", 0.05, "baitfish"),
    ("eulachon", 0.2, "baitfish"), ("hooligan", 0.2, "baitfish"), ("mooneye", 2, "baitfish"), ("cavefish", 0.05, "baitfish"),
    ("burbot", 12, "catfish"), ("cusk", 12, "catfish"), ("eelpout", 12, "catfish"), ("eel", 6, "catfish"),
    ("lamprey", 2, "baitfish"), ("ʻoʻopu", 0.3, "baitfish"),
    ("tarpon", 150, "saltwater"), ("sábalo", 150, "saltwater"), ("snook", 30, "saltwater"), ("bonefish", 12, "saltwater"),
    ("jack", 25, "saltwater"), ("ladyfish", 5, "saltwater"), ("snapper", 10, "saltwater"), ("needlefish", 2, "saltwater"),
    ("mullet", 6, "saltwater"), ("red drum", 40, "saltwater"), ("sleeper", 6, "saltwater"), ("guavina", 6, "saltwater"),
    ("razorback", 10, "carp"), ("bonytail", 4, "carp"), ("champ", 400, "sturgeon"),
]
RARITY_SIZE = {"common": 1.0, "uncommon": 1.0, "rare": 1.0, "epic": 1.15, "legendary": 1.35, "lost_legend": 1.6}


def slug(s: str) -> str:
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()
    s = s.lower().replace("'", "").replace("&", "and")
    s = re.sub(r"[^a-z0-9]+", "_", s).strip("_")
    return s


def species_facts(name: str):
    low = name.lower()
    for key, w, tag in SPECIES:
        if key in low:
            return w, tag
    return 4.0, "panfish"


def weight_range(name: str, rarity: str, note: str):
    w, tag = species_facts(name)
    m = re.search(r"(\d+)-lb", note + " " + name)
    top = float(m.group(1)) if m else w * RARITY_SIZE[rarity]
    lo = round(max(0.02, top * 0.15), 2)
    return lo, round(top, 2), tag


def parse():
    text = SRC.read_text(encoding="utf-8")
    areas = []
    for ai, block in enumerate(re.split(r"\n## AREA \d+ — ", text)[1:9]):
        ponds = []
        for pblock in re.split(r"\n### Pond \d-\d: ", block)[1:]:
            head = pblock.split("\n", 1)[0]
            pun = re.search(r"\*\*(.+?)\*\*", head).group(1)
            real = re.search(r"\((.+?)\)", head)
            fish = []
            for row in re.findall(r"^\| (Common|Uncommon|Rare|Epic|Legendary|Lost Legend) \| (.+?) \|$", pblock, re.M):
                rarity = RARITY_ROW[row[0]]
                if rarity == "lost_legend":
                    full = row[1]
                    name, _, note = full.partition(" — ")
                    fish.append((rarity, name.strip(), note.strip()))
                else:
                    for n in row[1].split(" · "):
                        fish.append((rarity, n.strip(), ""))
            sm = re.search(r"Strains: Reggie \*\*(.+?)\*\*.*?Home Grown \*\*(.+?)\*\*.*?Top Shelf \*\*(.+?)\*\*.*?Straight Fire \*\*(.+?)\*\*", pblock)
            ponds.append({"pun": pun, "real": real.group(1) if real else "", "fish": fish, "strains": list(sm.groups())})
        areas.append(ponds)
    return areas


def build_fish(areas):
    old = json.loads((OUT / "fish.json").read_text())
    home_entries = [e for e in old["entries"] if e["pond"] == "lil_puffin_pond"]
    out = {"format": 1, "tags": TAGS, "areas": [], "ponds": [], "rarities": RARITIES, "entries": [], "junk": old["junk"]}
    for ai, ponds in enumerate(areas):
        aid = AREA_IDS[ai]
        pond_ids = []
        for pi, p in enumerate(ponds):
            pid = "lil_puffin_pond" if (ai == 0 and pi == 0) else slug(p["pun"])
            pond_ids.append(pid)
            out["ponds"].append({"id": pid, "name": p["pun"], "real_name": p["real"], "area": aid, "index": pi})
            if pid == "lil_puffin_pond":
                for he in home_entries:
                    he = dict(he)
                    if not he.get("tags"):
                        he["tags"] = [species_facts(he["name"])[1]]
                    out["entries"].append(he)
                continue
            for rarity, name, note in p["fish"]:
                clean = re.sub(r"\s*\(.*?\)", "", name).strip()
                lo, hi, tag = weight_range(name, rarity, note)
                e = {"id": f"{pid}__{slug(clean)}", "name": clean, "pond": pid, "rarity": rarity,
                     "weight_min_lb": lo, "weight_max_lb": hi, "tags": [tag]}
                if note:
                    e["note"] = note
                out["entries"].append(e)
        out["areas"].append({"id": aid, "name": AREA_NAMES[ai], "ponds": pond_ids})
    # Home pond tags were set by the owner; make sure they are on the list.
    for e in out["entries"]:
        for t in e.get("tags", []):
            assert t in TAGS, (e["id"], t)
    return out


def build_strains(areas, fish):
    out = {"format": 1, "tiers": ["reggie", "home_grown", "top_shelf", "straight_fire"], "strains": []}
    pi = 0
    for ai, ponds in enumerate(areas):
        for p in ponds:
            pid = fish["ponds"][pi]["id"]
            for t, name in enumerate(p["strains"]):
                sid = slug(name)
                if pid == "lil_puffin_pond":
                    sid = ["bluegill_dream", "devil_driftwood", "trout_runtz", "silver_smoke"][t]
                out["strains"].append({"id": sid, "name": name, "pond": pid, "tier": t + 1})
            pi += 1
    ids = [s["id"] for s in out["strains"]]
    assert len(ids) == len(set(ids)), "duplicate strain id"
    return out


def stat(key, kind, amount):
    return {"key": key, kind: amount}


RETIRED_GEAR = []  # ids of gear removed after release (none yet)


def build_gear():
    items = []

    def item(name, kind, rarity, stats=(), **extra):
        d = {"id": slug(name), "name": name, "kind": kind, "rarity": rarity, "stats": list(stats)}
        d.update(extra)
        items.append(d)

    # Rods (content file).
    item("Grandpa's Cane Pole", "rod", "common")
    item("Spincast Combo", "rod", "common", [stat("cast_distance", "percent", 0.10)])
    item("Ultralight Spinner", "rod", "uncommon", [stat("hookset_window", "flat", 0.2)])
    item("Medium Spinning Rod", "rod", "uncommon", [stat("green_zone", "percent", 0.10)])
    item("Baitcaster", "rod", "rare", [stat("cast_distance", "percent", 0.25), stat("needle_speed", "percent", -0.10)])
    item("Graphite Pro Rod", "rod", "epic", [stat("green_zone", "percent", 0.20), stat("blue_zone", "percent", 0.15)])
    item("The Unc Stick", "rod", "legendary", [stat("cast_distance", "percent", 0.25), stat("green_zone", "percent", 0.25),
         stat("blue_zone", "percent", 0.25), stat("hookset_window", "flat", 0.3), stat("needle_speed", "percent", -0.10)],
         price_override=250000)
    # Lines.
    item("Mono Line", "line", "common", [stat("line_forgiveness", "flat", 1), stat("tangle_escape", "percent", 0.10)])
    item("Fluoro Line", "line", "uncommon", [stat("line_forgiveness", "flat", 1), stat("tangle_escape", "percent", 0.25)])
    item("Braid Line", "line", "rare", [stat("line_forgiveness", "flat", 2), stat("tangle_escape", "percent", 0.40)])
    item("Super Braid", "line", "epic", [stat("line_forgiveness", "flat", 2), stat("tangle_escape", "percent", 0.60)])
    # Lures: bite wait, sweet-spot bonus, species tag and bias.
    lures = [("Worm & Bobber", "common", -0.05, 0.0, "panfish", 1.5), ("Inline Spinner", "common", -0.08, 0.0, "trout", 1.5),
             ("Crankbait", "uncommon", -0.10, 0.0, "bass", 2.0), ("Soft Plastic", "uncommon", -0.12, 0.10, "bass", 2.0),
             ("Spoon", "rare", -0.15, 0.10, "pike", 2.0), ("Jig", "rare", -0.15, 0.20, "panfish", 2.5),
             ("Topwater Frog", "epic", -0.20, 0.30, "bass", 3.0), ("Swimbait", "epic", -0.20, 0.30, "pike", 3.0),
             ("Fly", "legendary", -0.25, 0.50, "trout", 3.0)]
    for name, r, bw, ss, tag, bias in lures:
        st = [stat("bite_wait", "percent", bw)]
        if ss:
            st.append(stat("sweet_spot_bonus", "percent", ss))
        item(name, "lure", r, st, tag=tag, bias=bias)
    # Ladders (Formula 3).
    for i, (name, r, n) in enumerate([("Lunchbox", "common", 4), ("Hard-Side Cooler", "uncommon", 6),
                                      ("Marine Cooler", "rare", 9), ('"Big Chill" Roto-Molded Cooler', "epic", 12)]):
        item(name, "cooler", r, [stat("stash_slots", "flat", n)], step=i, stash_slots=n)
    items[-4]["id"] = "lunchbox_cooler"
    for i, (name, r, n) in enumerate([("Rope Stringer", "common", 5), ("Chain Stringer", "uncommon", 8),
                                      ("Wire Fish Basket", "rare", 12), ("Floating Livewell", "epic", 18)]):
        item(name, "stringer", r, [stat("stringer_slots", "flat", n)], step=i, stringer_slots=n)
    for i, (name, r, sp, tip) in enumerate([("Rental Kayak", "common", 0.0, 0.0), ("Sit-on-Top", "uncommon", 0.75, 1.5),
                                            ("Pedal Kayak", "epic", 1.5, 3.0)]):
        st = [stat("paddle_speed", "flat", sp), stat("tip_resistance", "flat", tip)] if sp else []
        item(name, "kayak", r, st, step=i)
    # Smoking items (Formula 2).
    smoking = [("One Hitter", "common", 1.0, 0.5, 0, []), ("Rolling Papers", "common", 1.25, 1.0, 0, ["shareable"]),
               ("Glass Pipe", "uncommon", 1.5, 0.75, 0, []), ("Blunt Wrap", "uncommon", 1.5, 1.5, -0.10, []),
               ("Full Leaf", "rare", 1.75, 1.5, -0.20, []), ("Bubbler", "rare", 1.75, 1.0, 0, []),
               ("Beaker Bong", "rare", 2.0, 1.0, 0, []), ("Scientific Bong", "epic", 2.0, 1.0, 0, []),
               ("Heady Bong", "legendary", 2.5, 1.0, 0, ["glow"]),
               ("Nectar Collector", "epic", 2.0, 1.0, 0, ["needs_concentrate"]),
               ("Mini Rig", "epic", 2.5, 1.0, 0, ["needs_concentrate"]),
               ("Dab Rig", "legendary", 3.0, 1.0, 0, ["needs_concentrate"]),
               ("Puff-Go", "legendary", 3.0, 1.0, 0, ["needs_concentrate", "usable_paddling"])]
    for name, r, c, g, drain, flags in smoking:
        st = [stat("chill_per_hit", "factor", c), stat("grams_per_hit", "factor", g)]
        if drain:
            st.append(stat("chill_drain", "percent", drain))
        item(name, "smoking_item", r, st, flags=flags)
    item("Gas Mask", "mask", "legendary", [stat("chill_per_hit", "factor", 2.0), stat("grams_per_hit", "factor", 2.0)])

    # Foods: Hunger's ladder tiny 10, small 25, medium 45, large 70, huge 90, full 100.
    L = {"tiny": 10, "small": 25, "med": 45, "large": 70, "huge": 90, "full": 100}
    foods = []

    def food(name, r, munch, hung, region=""):
        d = {"id": slug(name), "name": name, "rarity": r, "munchies": L[munch], "hunger": L[hung]}
        if region:
            d["region"] = region
        foods.append(d)

    food("Sunflower Seeds", "common", "small", "tiny")
    food("Gas-Station Cheese Puffs", "common", "small", "small")
    food("Gummy Worms", "common", "med", "small")
    food("Instant Ramen", "uncommon", "med", "med")
    food("Frozen Burrito", "uncommon", "med", "large")
    food("Honey Bun", "uncommon", "large", "small")
    food("Pizza Rolls", "rare", "large", "med")
    food("Cold Pizza", "rare", "large", "large")
    food("Bodega Chopped Cheese", "epic", "huge", "large")
    for name, area in [("Lobster Roll", "north_east"), ("Philly Cheesesteak", "mid_atlantic"), ("Boiled Peanuts", "south_east"),
                       ("Cheese Curds", "mid_west"), ("Smoked Salmon Jerky", "pacific_northwest"),
                       ("California Burrito", "west_coast"), ("Green Chile Cheeseburger", "south_west"),
                       ("Luncheon Meat Musubi", "us_islands")]:
        food(name, "legendary", "full", "full", area)
    beer = {"id": "beer", "name": "Beer", "drunk": 10}
    # Gear Edge Cases: an item removed after release goes in RETIRED, never reused.
    return {"format": 1, "retired": RETIRED_GEAR, "items": items, "foods": foods, "beer": beer,
            "starting_kit": {"equipped": {"rod": "grandpas_cane_pole", "smoking_item": "one_hitter"},
                             "owned": ["grandpas_cane_pole", "one_hitter", "lunchbox_cooler", "rope_stringer", "rental_kayak"],
                             "cooler_food": [{"food": "gas_station_cheese_puffs", "count": 2}], "fridge_beer": 0, "cash_cents": 0},
            "stacking": {"pct_floor": -0.5, "pct_cap": 1.0,
                         "per_key": {"cast_distance": {"pct_cap": 0.30}, "sweet_spot_bonus": {"pct_cap": 0.5},
                                     "bite_wait": {"pct_floor": -0.3}, "needle_speed": {"pct_floor": -0.25},
                                     "green_zone": {"pct_cap": 0.25}, "blue_zone": {"pct_cap": 0.25}},
                         "flat_max": {"hookset_window": 0.5, "line_forgiveness": 2}},
            "lure_bias_cap": 3.0}


def main():
    areas = parse()
    assert len(areas) == 8 and all(len(a) == 4 for a in areas), [len(a) for a in areas]
    fish = build_fish(areas)
    assert len(fish["entries"]) == 320, len(fish["entries"])
    strains = build_strains(areas, fish)
    assert len(strains["strains"]) == 128
    gear = build_gear()
    for name, data in [("fish.json", fish), ("strains.json", strains), ("gear.json", gear)]:
        (OUT / name).write_text(json.dumps(data, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"ponds {len(fish['ponds'])}, entries {len(fish['entries'])}, strains {len(strains['strains'])}, "
          f"items {len(gear['items'])}, foods {len(gear['foods'])}")


if __name__ == "__main__":
    main()
