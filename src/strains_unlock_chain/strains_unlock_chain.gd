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


## Rule 6 / Formula 1: tier 1-3 unlock when that rarity of the pond is complete (all Commons ->
## Reggie, Uncommons -> Home Grown, Rares -> Top Shelf), each on its own; tier 4 when the pond's
## Lost Legend is logged. Read from the log's milestone set, so an unlock is never taken back by a
## data update (rule 7, AC-10) and nothing is raised on a load.
func is_unlocked(p: int, pond: StringName, tier: int) -> bool:
	if tier >= 1 and tier <= 3:
		return _log.has_reached(p, "rarity:%s:%s" % [pond, FishDB.RARITIES[tier - 1]])
	if tier == 4:
		var legend := _fish.entries_of(pond, 5)
		return not legend.is_empty() and not _log.row(p, legend[0]).is_empty()
	return false


## Highest tier [param p] has unlocked at [param pond] (0 = none yet).
func highest_unlocked_tier(p: int, pond: StringName) -> int:
	for t in range(4, 0, -1):
		if is_unlocked(p, pond, t):
			return t
	return 0


## Rule 8: a strain can be bought only once its tier is unlocked at its pond, in either form.
func can_buy(p: int, strain: StringName) -> bool:
	var s := StrainCatalogue.strain_of(strain)
	var t := _cat.tier(s)
	return t >= 1 and t <= 4 and is_unlocked(p, _cat.pond(s), t)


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
