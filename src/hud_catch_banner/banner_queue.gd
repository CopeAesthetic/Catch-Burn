class_name BannerQueue
extends RefCounted
## HUD & Catch Banner rule 12 and Formula 4: the lower band's queue. One banner shows at a time;
## at most [member max_waiting] wait, in arrival order. Ranks: catch > unlock > milestone (a
## milestone banner that carries a new look ranks as an unlock: Cosmetics rule 14). When full, the
## newest banner of the lowest rank goes: an arriving milestone is dropped itself; an arriving
## unlock evicts the newest waiting milestone (else is dropped); a catch is never dropped: it
## evicts the newest milestone, then the newest unlock, else it waits beyond the cap with the
## minor hold.

const RANK := {&"milestone": 1, &"unlock": 2, &"catch": 3}

var max_waiting: int = 3
var waiting: Array = []    # banners: {kind, title, sub, rarity, look: bool, short_hold: bool}
## The banners dropped so far (for tests and the log).
var dropped: Array = []


static func rank_of(b: Dictionary) -> int:
	if b.get("kind", &"") == &"milestone" and bool(b.get("look", false)):
		return RANK[&"unlock"]
	return int(RANK.get(b.get("kind", &"milestone"), 1))


## Queues [param b] under rule 12. Returns false when it was dropped.
func push(b: Dictionary) -> bool:
	if waiting.size() < max_waiting:
		waiting.append(b)
		return true
	var r := rank_of(b)
	for evict_rank in range(1, r):
		for i in range(waiting.size() - 1, -1, -1):
			if rank_of(waiting[i]) == evict_rank:
				dropped.append(waiting[i])
				waiting.remove_at(i)
				waiting.append(b)
				return true
	if b.get("kind", &"") == &"catch":
		b["short_hold"] = true   # beyond the cap: queued anyway, with the minor hold
		waiting.append(b)
		return true
	dropped.append(b)
	return false


func pop() -> Dictionary:
	return waiting.pop_front() if not waiting.is_empty() else {}


func clear() -> void:
	waiting.clear()


## Formula 4: how long [param b] is on screen.
static func total_s(b: Dictionary, k: Dictionary) -> float:
	return float(k["banner_in_s"]) + hold_s(b, k) + float(k["banner_out_s"])


static func hold_s(b: Dictionary, k: Dictionary) -> float:
	if b.get("kind", &"") == &"catch" and not bool(b.get("short_hold", false)):
		return float(k["banner_hold_s"])
	return float(k["minor_banner_hold_s"])
