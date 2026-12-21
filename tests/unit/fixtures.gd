class_name UnitFixtures
extends RefCounted
## Factory functions for unit-test data. Values mirror data/ shapes but are fixed here so the
## tests never read files (test standards: no file I/O in unit tests).

const POND := &"pond_a"


## A one-area, one-pond fish catalogue: two Commons and one of every other rarity, two junk items.
static func fish_content() -> Dictionary:
	return {
		"format": 1,
		"areas": [{"id": "north_east"}],
		"ponds": [{"id": "pond_a", "name": "Pond A", "area": "north_east"}],
		"entries": [
			_fish("c1", "common", 0.5, 1.5), _fish("c2", "common", 0.5, 1.5),
			_fish("u1", "uncommon", 1.0, 3.0), _fish("r1", "rare", 2.0, 5.0),
			_fish("e1", "epic", 3.0, 8.0), _fish("l1", "legendary", 5.0, 12.0),
			_fish("ll1", "lost_legend", 20.0, 40.0),
		],
		"junk": [
			{"id": "boot", "name": "Boot", "value_lo_cents": 10, "value_hi_cents": 30},
			{"id": "tire", "name": "Tire", "value_lo_cents": 50, "value_hi_cents": 101},
		],
	}


static func _fish(id: String, rarity: String, lo: float, hi: float) -> Dictionary:
	var tags := ["bass"] if id == "c2" else ["panfish"]
	return {"id": id, "name": id.to_upper(), "pond": "pond_a", "rarity": rarity, "weight_min_lb": lo, "weight_max_lb": hi, "tags": tags}


## A small gear catalogue: two rods, a lure, a smoking item, the mask and a two-step cooler ladder.
static func gear_content() -> Dictionary:
	return {
		"format": 1,
		"items": [
			{"id": "rod_a", "name": "Rod A", "kind": "rod", "rarity": "common", "stats": []},
			{"id": "rod_b", "name": "Rod B", "kind": "rod", "rarity": "rare",
				"stats": [{"key": "cast_distance", "percent": 0.25}, {"key": "hookset_window", "flat": 0.3}]},
			{"id": "rod_c", "name": "Rod C", "kind": "rod", "rarity": "epic", "stats": [{"key": "cast_distance", "percent": 0.25}]},
			{"id": "line_a", "name": "Line A", "kind": "line", "rarity": "rare", "stats": [{"key": "hookset_window", "flat": 0.3}]},
			{"id": "lure_bass", "name": "Bass Lure", "kind": "lure", "rarity": "uncommon",
				"stats": [{"key": "bite_wait", "percent": -0.2}], "tag": "bass", "bias": 3.0},
			{"id": "pipe", "name": "Pipe", "kind": "smoking_item", "rarity": "common", "stats": [{"key": "chill_per_hit", "factor": 1.5}]},
			{"id": "mask", "name": "Mask", "kind": "mask", "rarity": "legendary", "stats": [{"key": "chill_per_hit", "factor": 2.0}]},
			{"id": "cooler_1", "name": "Cooler 1", "kind": "cooler", "rarity": "common", "stats": [], "step": 0, "stash_slots": 4},
			{"id": "cooler_2", "name": "Cooler 2", "kind": "cooler", "rarity": "rare", "stats": [], "step": 2, "stash_slots": 9},
		],
		"foods": [{"id": "chips", "name": "Chips", "rarity": "common", "munchies": 25, "hunger": 10}],
		"beer": {"id": "beer", "name": "Beer", "drunk": 10},
		"starting_kit": {"equipped": {"rod": "rod_a"}, "owned": ["rod_a", "cooler_1"], "cooler_food": []},
		"stacking": {"pct_floor": -0.5, "pct_cap": 1.0, "per_key": {"cast_distance": {"pct_cap": 0.30}},
			"flat_max": {"hookset_window": 0.5}},
		"lure_bias_cap": 3.0,
	}


static func gear_db() -> GearDB:
	var db := GearDB.new()
	db.setup(gear_content())
	return db


## Fish DB knobs (the shipped values at the time of writing; the tests pin the formula, not the data).
static func fish_knobs() -> Dictionary:
	return {
		"base_weight": [[60, 40, 0, 0, 0], [40, 30, 30, 0, 0], [30, 22, 22, 16, 10], [15, 20, 25, 22, 18]],
		"boosted": [[false, true, false, false, false], [false, false, true, false, false],
			[false, false, false, true, true], [false, false, true, true, true]],
		"state_bonus": 0.3, "junk_chance": 0.4, "new_entry_bias": 2.0, "trophy_band": 0.05, "weight_skew": 1.6, "yak_legendary_share": 0.5,
	}


static func economy_knobs() -> Dictionary:
	return {
		"base_price": [200, 500, 1200, 3000, 8000], "area_mult": [1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5, 2.75],
		"weight_bonus": 0.5, "trophy_mult": 2.0, "quick_sell_pct": 0.5, "leg_repeat_decay": 0.6, "leg_repeat_floor": 0.4,
		"gram_price": [1000, 1800, 3500, 6000], "order_step_mg": 1000, "cash_max": 99999999,
		"rarity_price": [2000, 6000, 15000, 40000, 100000],
		"kind_mult": {"rod": 1.0, "line": 0.5, "lure": 0.3, "smoking_item": 0.8, "mask": 1.0, "cooler": 1.2, "stringer": 1.0, "kayak": 2.0},
		"food_cents_per_point": 10, "beer_price": 200, "picture_base": 25000, "ticket_base": 100000, "appraise_fee_table": [25, 50, 100, 200, 500], "conc_mult": 3.0,
	}


static func strain_content() -> Dictionary:
	return {
		"format": 1,
		"tiers": ["reggie", "home_grown", "top_shelf", "straight_fire"],
		"strains": [
			{"id": "s1", "name": "S One", "pond": "pond_a", "tier": 1},
			{"id": "s2", "name": "S Two", "pond": "pond_a", "tier": 2},
			{"id": "s3", "name": "S Three", "pond": "pond_a", "tier": 3},
			{"id": "s4", "name": "S Four", "pond": "pond_a", "tier": 4},
		],
	}


static func fish_db() -> FishDB:
	var db := FishDB.new()
	db.setup(fish_content(), fish_knobs())
	return db


## A catch dictionary in the shape Inventory stores (CatchResult.to_dict()).
static func catch_dict(entry: String, rarity_index: int, weight_fraction: float, trophy: bool = false, junk: bool = false) -> Dictionary:
	return {"is_junk": junk, "entry": entry, "rarity": "", "rarity_index": rarity_index, "pond": "pond_a",
		"weight_lb": 1.0, "weight_fraction": weight_fraction, "is_trophy": trophy, "is_lost_legend": false, "flag_spent": "none"}
