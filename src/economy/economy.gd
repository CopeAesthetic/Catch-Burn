class_name Economy
extends Node
## Economy (Feature). One wallet per player in whole cents, and every price (design/gdd/economy.md
## Formulas 1-5). Cash changes only through add_cash / spend.

var _events: EventHub
var _fish: FishDB
var _cat: StrainCatalogue
var _log: FishingLogUnc
var _k: Dictionary
var _cash: Dictionary = {}
var _gear: GearDB


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("base_price", 10, 100000).knob("area_mult", 1, 5).knob("weight_bonus", 0, 2) \
		.knob("trophy_mult", 1, 5).knob("quick_sell_pct", 0.1, 0.9).knob("leg_repeat_decay", 0.3, 1) \
		.knob("leg_repeat_floor", 0.1, 1).knob("gram_price", 100, 100000).knob("order_step_mg", 100, 7000).knob("cash_max", 1000, 99999999) \
		.knob("rarity_price", 100, 1000000).knob("kind_mult", 0.1, 5.0).knob("food_cents_per_point", 1, 100).knob("beer_price", 50, 2000) \
		.knob("picture_base", 1000, 1000000).knob("ticket_base", 1000, 10000000) \
		.knob("appraise_fee_table", 0, 10000).knob("conc_mult", 1, 6)


func setup(events: EventHub, fish: FishDB, catalogue: StrainCatalogue, log: FishingLogUnc, save: SaveRegistry, knobs: Dictionary) -> void:
	_events = events
	_fish = fish
	_cat = catalogue
	_log = log
	_k = knobs
	var def := SectionDef.new()
	def.name = &"economy"
	def.to_plain = func(p: int) -> Dictionary: return {"cash": cash(p)}
	def.from_plain = _from_plain
	def.new_game = func(p: int) -> void: _cash[p] = 0
	def.budget_bytes = 128
	save.register_section(def)


## Gives Economy the gear catalogue for Formula 5 (shop prices).
func set_gear(gear: GearDB) -> void:
	_gear = gear


## Formula 5: an item's price (price_override wins).
func item_price(id: StringName) -> int:
	var it := _gear.item(id)
	if it.has("price_override"):
		return int(it["price_override"])
	var r := GearDB.RARITY_ORDER.find(StringName(String(it.get("rarity", "common"))))
	var km: Dictionary = _k.get("kind_mult", {})
	return int(round(float(_k["rarity_price"][maxi(r, 0)]) * float(km.get(String(it.get("kind", "")), 1.0))))


## Formula 5, food: cents per point times the average of its hunger and munchies amounts.
func food_price(id: StringName) -> int:
	var f := _gear.food(id)
	return int(round(float(_k["food_cents_per_point"]) * (float(f.get("hunger", 0)) + float(f.get("munchies", 0))) / 2.0))


func beer_price() -> int:
	return int(_k["beer_price"])


## Formula 3: the fee to appraise one fresh fish of rarity index [param r].
func appraise_fee(r: int) -> int:
	var t: Array = _k["appraise_fee_table"]
	return int(t[clampi(r, 0, t.size() - 1)])


## Rule 10: whether [param entry] (a stringer entry {catch, fresh}) can be appraised.
static func can_appraise(entry: Dictionary) -> bool:
	var c: Dictionary = entry["catch"]
	return bool(entry.get("fresh", true)) and not bool(c.get("is_junk", false)) and not bool(c.get("appraised", false)) \
		and not bool(c.get("is_lost_legend", false))


## Formula 6: the Map picture of a pond in area index [param area].
func picture_price(area: int) -> int:
	return int(round(float(_k["picture_base"]) * _area_mult_at(area)))


## Formula 6: Joe's ticket to area index [param area].
func ticket_price(area: int) -> int:
	return int(round(float(_k["ticket_base"]) * _area_mult_at(area)))


func _area_mult_at(area: int) -> float:
	var am: Array = _k["area_mult"]
	return float(am[clampi(area, 0, am.size() - 1)])


func _from_plain(p: int, d: Dictionary) -> Error:
	_cash[p] = clampi(int(d.get("cash", 0)), 0, int(_k["cash_max"]))
	return OK


func cash(p: int) -> int:
	return int(_cash.get(p, 0))


func can_afford(p: int, cents: int) -> bool:
	return cash(p) >= cents


func add_cash(p: int, cents: int, reason: StringName) -> void:
	var before := cash(p)
	_cash[p] = clampi(before + cents, 0, int(_k["cash_max"]))
	_events.announce_cash_changed(p, cash(p), cash(p) - before, reason)


## Takes [param cents] if the wallet holds them; false (nothing taken) otherwise.
func spend(p: int, cents: int, reason: StringName) -> bool:
	if not can_afford(p, cents):
		return false
	add_cash(p, -cents, reason)
	return true


func _area_mult(pond: StringName) -> float:
	var am: Array = _k["area_mult"]
	return float(am[clampi(_fish.area_index(pond), 0, am.size() - 1)])


func _repeat_mult(p: int, c: Dictionary, sold_before: int) -> float:
	if String(c["rarity"]) != "legendary":
		return 1.0
	return maxf(float(_k["leg_repeat_floor"]), pow(float(_k["leg_repeat_decay"]), sold_before))


## Formula 1: full price of a fresh catch (Drop Box). Junk pays the middle of its band.
func full_price(p: int, c: Dictionary, sold_before: int = -1) -> int:
	if bool(c["is_junk"]):
		return junk_value(StringName(c["entry"]))
	var r := int(c["rarity_index"])
	if r > 4:
		return 0
	var sb := sold_before if sold_before >= 0 else _log.sold_count(p, StringName(c["entry"]))
	var price := float(_k["base_price"][r]) * _area_mult(StringName(c["pond"])) * (1.0 + float(_k["weight_bonus"]) * float(c["weight_fraction"]))
	if bool(c["is_trophy"]):
		price *= float(_k["trophy_mult"])
	return int(round(price * _repeat_mult(p, c, sb)))


## Formula 2: Quick Sell (and the spoiled price): a share of the rarity's base price.
func quick_price(p: int, c: Dictionary) -> int:
	if bool(c["is_junk"]):
		return junk_value(StringName(c["entry"]))
	var r := int(c["rarity_index"])
	if r > 4:
		return 0
	return int(floor(float(_k["quick_sell_pct"]) * float(_k["base_price"][r]) * _area_mult(StringName(c["pond"])) \
		* _repeat_mult(p, c, _log.sold_count(p, StringName(c["entry"])))))


func junk_value(id: StringName) -> int:
	var j := _fish.entry(id)
	return int(floor((int(j.get("value_lo_cents", 0)) + int(j.get("value_hi_cents", 0))) / 2.0))


## Formula 4: price for [param mg] of a strain kind (concentrate kinds cost conc_mult times flower).
func strain_price(strain: StringName, mg: int) -> int:
	var t := _cat.tier(strain)
	var form := float(_k["conc_mult"]) if StrainCatalogue.is_concentrate(strain) else 1.0
	return int(round(float(_k["gram_price"][t - 1]) * form * _area_mult(_cat.pond(strain)) * mg / 1000.0))


func order_step_mg() -> int:
	return int(_k["order_step_mg"])


## Overnight payout (Deliveries' step 2): prices the box lines in drop order, emitting fish_sold
## before the next is priced. Lines: {dropper, catch, fresh}. Returns player -> {lines, total}.
func price_box(lines: Array) -> Dictionary:
	var out := {}
	for l: Dictionary in lines:
		var p := int(l["dropper"])
		var c: Dictionary = l["catch"]
		if not sellable(c):
			push_warning("Economy: refused to price %s (rarity %s)" % [c.get("entry", "?"), c.get("rarity_index", "?")])
			continue   # Edge Cases: refused, the catch stays where it is
		var price := full_price(p, c) if bool(l["fresh"]) else quick_price(p, c)
		if not out.has(p):
			out[p] = {"lines": [], "total": 0}
		out[p]["lines"].append({"entry": String(c["entry"]), "price": price, "fresh": bool(l["fresh"])})
		out[p]["total"] = int(out[p]["total"]) + price
		if not bool(c["is_junk"]):
			_events.announce_fish_sold(p, StringName(c["entry"]))
	return out


## Quick Sell now: pays each catch's quick price. Returns the cents paid.
func quick_sell(p: int, entries: Array) -> int:
	var total := 0
	for e: Dictionary in entries:
		var c: Dictionary = e["catch"]
		if not sellable(c):
			continue   # AC-4: refused; the caller keeps it
		total += quick_price(p, c)
		if not bool(c["is_junk"]):
			_events.announce_fish_sold(p, StringName(c["entry"]))
	if total > 0:
		add_cash(p, total, &"quick_sell")
	return total


## Rule 4 and Edge Cases: junk, or a fish of rarity 0 to 4. A Lost Legend (5) or a bad rarity is
## refused: the sale does not happen and the catch stays where it is.
static func sellable(c: Dictionary) -> bool:
	if bool(c.get("is_junk", false)):
		return true
	var r := int(c.get("rarity_index", -1))
	return r >= 0 and r <= 4


## Economy's cash format, "$1,234.56" (UI table), with a leading "-" when negative.
static func format_cents(cents: int) -> String:
	var whole := str(absi(cents) / 100)
	var grouped := ""
	while whole.length() > 3:
		grouped = "," + whole.substr(whole.length() - 3) + grouped
		whole = whole.substr(0, whole.length() - 3)
	return "%s$%s%s.%02d" % ["-" if cents < 0 else "", whole, grouped, absi(cents) % 100]
