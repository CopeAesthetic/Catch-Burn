class_name StrainsUnlockChain
extends Node
## Strains & Unlock Chain (Feature). The unlock state per player per pond, derived from the Log:
## all Commons -> Reggie, all Uncommons -> Home Grown, all Rares -> Top Shelf (brief, Progression);
## the pond's Lost Legend logged -> Straight Fire (rules 5-7).

var _events: EventHub
var _fish: FishDB
var _log: FishingLogUnc
var _cat: StrainCatalogue
var _announced: Dictionary = {}   # player -> {strain: true}


func setup(events: EventHub, fish: FishDB, log: FishingLogUnc, catalogue: StrainCatalogue) -> void:
	_events = events
	_fish = fish
	_log = log
	_cat = catalogue
	events.rarity_completed.connect(_on_rarity_completed)
	events.entry_logged.connect(_on_entry_logged)


## Highest tier [param p] may buy at [param pond] (0 = none yet).
func highest_unlocked_tier(p: int, pond: StringName) -> int:
	var logged := _log.logged_set(p, pond)
	var t := 0
	for r in 3:
		for id in _fish.entries_of(pond, r):
			if not logged.has(id):
				return t
		t = r + 1
	var legend := _fish.entries_of(pond, 5)
	if not legend.is_empty() and logged.has(legend[0]):
		t = 4
	return t


func can_buy(p: int, strain: StringName) -> bool:
	var t := _cat.tier(strain)
	return t >= 1 and t <= 4 and t <= highest_unlocked_tier(p, _cat.pond(strain))


## Effective tier (registry: effective_tier): 0 if no strain or another pond's strain.
func effective_tier(strain: StringName, pond: StringName) -> int:
	if strain == &"" or _cat.pond(strain) != pond:
		return 0
	return _cat.tier(strain)


func _on_rarity_completed(p: int, pond: StringName, rarity: StringName) -> void:
	var ri := FishDB.RARITIES.find(rarity)
	if ri < 0 or ri > 2:
		return
	var strain := _cat.of_pond(pond, ri + 1)
	if strain == &"":
		return
	if not _announced.has(p):
		_announced[p] = {}
	if not _announced[p].has(strain):
		_announced[p][strain] = true
		_events.announce_strain_unlocked(p, strain)


## Rule 7: photographing a pond's Lost Legend unlocks its Straight Fire (once, live only).
func _on_entry_logged(p: int, entry: StringName, _w: float, _t: bool) -> void:
	var e := _fish.entry(entry)
	if String(e.get("rarity", "")) != "lost_legend":
		return
	var strain := _cat.of_pond(StringName(String(e["pond"])), 4)
	if strain == &"":
		return
	if not _announced.has(p):
		_announced[p] = {}
	if not _announced[p].has(strain):
		_announced[p][strain] = true
		_events.announce_strain_unlocked(p, strain)
