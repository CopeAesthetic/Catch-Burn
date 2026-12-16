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
	return {"id": id, "name": id.to_upper(), "pond": "pond_a", "rarity": rarity, "weight_min_lb": lo, "weight_max_lb": hi}


## Fish DB knobs (the shipped values at the time of writing; the tests pin the formula, not the data).
static func fish_knobs() -> Dictionary:
	return {
		"base_weight": [[60, 40, 0, 0, 0], [40, 30, 30, 0, 0], [30, 22, 22, 16, 10], [15, 20, 25, 22, 18]],
		"boosted": [[false, true, false, false, false], [false, false, true, false, false],
			[false, false, false, true, true], [false, false, true, true, true]],
		"state_bonus": 0.3, "junk_chance": 0.4, "new_entry_bias": 2.0, "trophy_band": 0.05, "weight_skew": 1.6,
	}


static func economy_knobs() -> Dictionary:
	return {
		"base_price": [200, 500, 1200, 3000, 8000], "area_mult": [1.0, 1.25], "weight_bonus": 0.5,
		"trophy_mult": 2.0, "quick_sell_pct": 0.5, "leg_repeat_decay": 0.6, "leg_repeat_floor": 0.4,
		"gram_price": [1000, 1800, 3500, 6000], "order_step_mg": 1000, "cash_max": 99999999,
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
