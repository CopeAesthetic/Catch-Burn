class_name NetRules
extends RefCounted
## Multiplayer's pure rules (design/gdd/multiplayer.md Formulas 1-4, 6-9 and the join checks of
## rule 6). No state, no nodes: NetSession and the capture call these, and the unit tests pin them.

## Formula 1: digits 2-9 and letters without I, L or O.
const CODE_ALPHABET := "23456789ABCDEFGHJKMNPQRSTUVWXYZ"
const CODE_LENGTH := 6
## Rule 1 / brief: the host plus at most three guests.
const MAX_PLAYERS := 4


## The knob schema of data/tuning/multiplayer.json (Formulas and Reference values).
static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("code_retries", 1, 10).knob("rtt_cap_s", 0.2, 1.0).knob("hookset_allowance_s", 0, 0.5) \
		.knob("clock_sync_s", 0.5, 5).knob("clock_converge_s", 1, 30).knob("clock_snap_s", 2, 60) \
		.knob("disconnect_timeout_s", 5, 30).knob("join_timeout_s", 5, 60).knob("open_timeout_s", 10, 60) \
		.knob("pass_range_m", 1.5, 5).knob("pass_cone_deg", 20, 120).knob("pass_offer_s", 3, 15) \
		.knob("bump_impulse_scale", 0, 2).knob("bump_min_mps", 0, 1).knob("bump_pair_gap_s", 0.1, 2) \
		.knob("voice_full_m", 1, 20).knob("voice_max_m", 25, 150).knob("join_spacing_m", 1.2, 3) \
		.knob("give_range_m", 2, 8).knob("give_weed_mg", 100, 5000).knob("fish_on_pop_s", 1, 4) \
		.knob("shout_bubble_s", 1, 4).knob("emote_gap_s", 0.5, 10).knob("state_hz", 5, 60) \
		.knob("remote_interp_delay_s", 0.0, 0.5).knob("dev_port", 1024, 65535)


## Formula 1: one six-symbol code drawn uniformly from [constant CODE_ALPHABET].
static func draw_code(rng: RandomNumberGenerator) -> String:
	var out := ""
	for i in CODE_LENGTH:
		out += CODE_ALPHABET[rng.randi_range(0, CODE_ALPHABET.length() - 1)]
	return out


## Formula 1's display: "K7P4QX" -> "K7P-4QX".
static func show_code(code: String) -> String:
	return code.substr(0, 3) + "-" + code.substr(3) if code.length() == CODE_LENGTH else code


## Formula 1's reading of typed input. Case-insensitive; "-" and spaces ignored.
## Returns {kind: "code", code} for six symbols, {kind: "fallback", lobby, code} for 17-20 digits
## followed by six symbols, or {kind: "bad", line} with the line the player sees.
static func read_code(typed: String) -> Dictionary:
	var t := typed.to_upper().replace("-", "").replace(" ", "")
	if t.length() == CODE_LENGTH and _all_in_alphabet(t):
		return {"kind": "code", "code": t}
	if t.length() >= 17 + CODE_LENGTH and t.length() <= 20 + CODE_LENGTH:
		var digits := t.substr(0, t.length() - CODE_LENGTH)
		var code := t.substr(t.length() - CODE_LENGTH)
		if digits.is_valid_int() and _all_in_alphabet(code):
			return {"kind": "fallback", "lobby": digits, "code": code}
	return {"kind": "bad", "line": "Codes look like K7P-4QX."}


static func _all_in_alphabet(t: String) -> bool:
	for c in t:
		if not CODE_ALPHABET.contains(c):
			return false
	return true


## Rule 6: the join checks in order; the first failure answers. [param hello] is the joiner's
## handshake {code, via_invite, version, steam_id}; [param pond] is the host's
## {code, open, version, host_id, ids (Array of Steam IDs in the session), host_name}.
## Returns "" when accepted, else the line the guest sees.
static func join_refusal(hello: Dictionary, pond: Dictionary) -> String:
	var host := String(pond.get("host_name", "The host"))
	if not bool(hello.get("via_invite", false)) and String(hello.get("code", "")) != String(pond.get("code", "")):
		return "No pond with that code."
	if not bool(pond.get("open", false)):
		return "%s closed the pond." % host
	if String(hello.get("version", "")) != String(pond.get("version", "")):
		return "You and %s are on different versions. Update and try again." % host
	var id := String(hello.get("steam_id", ""))
	if id == String(pond.get("host_id", "")) or (pond.get("ids", []) as Array).has(id):
		return "You're already in this game."
	if (pond.get("ids", []) as Array).size() + 1 >= MAX_PLAYERS:
		return "%s's pond is full (%d/%d)." % [host, MAX_PLAYERS, MAX_PLAYERS]
	return ""


## Rule 1: the lowest free guest slot (1..3 in ADR-0002's numbering), or -1 when full.
static func free_slot(taken: Array) -> int:
	for s in range(1, MAX_PLAYERS):
		if not taken.has(s):
			return s
	return -1


## Formula 2: whether the host accepts a guest's hook-set press.
static func hookset_accept(elapsed_s: float, arrival_s: float, window_s: float, rtt_s: float,
		rtt_cap_s: float, allowance_s: float, first_press: bool) -> bool:
	return first_press and elapsed_s <= window_s and arrival_s <= window_s + minf(rtt_s, rtt_cap_s) + allowance_s


## Formula 3: one guest frame of clock follow. Returns the new local hour (never backwards, never
## past 24). [param running] is whether the last sync says the host's clock is running.
static func clock_follow(t_local: float, t_host: float, running: bool, clock_rate: float, rtt_s: float,
		since_sync_s: float, dt: float, converge_s: float, snap_s: float) -> float:
	var target := minf(24.0, t_host + clock_rate * (rtt_s / 2.0 + since_sync_s)) if running else t_host
	var error_s := (target - t_local) / clock_rate
	if error_s > snap_s:
		return target
	if not running:
		return t_local
	return minf(24.0, t_local + clock_rate * dt * clampf(1.0 + error_s / converge_s, 0.0, 2.0))


## Formula 4: silence (real seconds) at or past the timeout.
static func timed_out(now_s: float, last_s: float, timeout_s: float) -> bool:
	return now_s - last_s >= timeout_s


## Formula 6: the friend to pass to, or -1. [param friends] maps slot -> Vector2 position
## (horizontal plane). Nearest candidate wins; ties to the lower slot.
static func pass_target(giver: Vector2, aim: Vector2, friends: Dictionary, range_m: float, cone_deg: float) -> int:
	var best := -1
	var best_d := INF
	var slots: Array = friends.keys()
	slots.sort()
	for s: int in slots:
		var to: Vector2 = (friends[s] as Vector2) - giver
		var d := to.length()
		if d > range_m or d < 0.001:
			continue
		if rad_to_deg(absf(aim.angle_to(to))) > cone_deg / 2.0:
			continue
		if d < best_d - 0.0001:
			best = s
			best_d = d
	return best


## Formula 7: the pair's pushes, {} for no push. [param n] is the horizontal unit vector from A to B.
static func bump_push(v_a: Vector2, v_b: Vector2, n: Vector2, scale: float, min_mps: float, recently: bool) -> Dictionary:
	var closing := maxf(0.0, (v_a - v_b).dot(n))
	if closing < min_mps or recently or scale <= 0.0:
		return {}
	return {"a": -n * closing * scale, "b": n * closing * scale}


## Formula 8: voice and shout gain at distance [param d].
static func voice_gain(d: float, full_m: float, max_m: float, volume: float = 1.0, muted: bool = false) -> float:
	if muted:
		return 0.0
	if d <= full_m:
		return volume
	if d >= max_m:
		return 0.0
	return volume * (1.0 - (d - full_m) / (max_m - full_m))


## Formula 9: where a joining guest stands. [param gdd_slot] is the GDD's 2..4.
static func join_position(join_point: Transform3D, gdd_slot: int, spacing_m: float) -> Transform3D:
	var t := join_point
	t.origin += join_point.basis.x.normalized() * float(gdd_slot - 3) * spacing_m
	return t


## Player Controller Formula 6: does this push tip the kayak? [param in_grace] is the capsize grace.
static func tips(impulse: Vector2, threshold: float, in_kayak: bool, in_grace: bool) -> bool:
	return in_kayak and not in_grace and impulse.length() > threshold
