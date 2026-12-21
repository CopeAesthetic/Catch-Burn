class_name MessageLine
extends RefCounted
## HUD & Catch Banner rules 9 and 10: the one message line. Priorities: 1 Warning, 2 Refusal,
## 3 Result, 4 Hint. A higher priority (a smaller number) replaces the showing message at once
## (the replaced one is dropped). Equal or lower waits in a queue ordered by priority, then
## arrival, at most [member max_queue]; when full, the lowest-priority, oldest of the queue and the
## arrival is dropped (which can be the arrival). The same id while showing restarts its hold; the
## same id while a copy waits is dropped.

var max_queue: int = 2
var showing: Dictionary = {}   # {id, text, priority, hold, t, until_cleared}
var queue: Array = []
var _arrivals: int = 0


## Posts a message. [param hold] is its hold in seconds; a hold below 0 holds until [method
## end_reason] clears it (rule 15's midnight-grace lines).
func post(id: String, text: String, priority: int, hold: float) -> void:
	_arrivals += 1
	var m := {"id": id, "text": text, "priority": priority, "hold": hold, "t": hold, "n": _arrivals}
	if showing.is_empty():
		showing = m
		return
	if String(showing["id"]) == id:
		showing["t"] = hold
		showing["text"] = text
		return
	if priority < int(showing["priority"]):
		showing = m
		return
	for q: Dictionary in queue:
		if String(q["id"]) == id:
			return
	queue.append(m)
	queue.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["priority"]) < int(b["priority"]) if int(a["priority"]) != int(b["priority"]) else int(a["n"]) < int(b["n"]))
	while queue.size() > max_queue:
		var worst := 0
		for i in queue.size():
			var w: Dictionary = queue[worst]
			var c: Dictionary = queue[i]
			if int(c["priority"]) > int(w["priority"]) or (int(c["priority"]) == int(w["priority"]) and int(c["n"]) < int(w["n"])):
				worst = i
		queue.remove_at(worst)


## Ends a message held until its reason ends (rule 15).
func end_reason(id: String) -> void:
	if not showing.is_empty() and String(showing["id"]) == id:
		_next()
	queue = queue.filter(func(q: Dictionary) -> bool: return String(q["id"]) != id)


## Advances the hold; returns the text to show ("" for none).
func tick(dt: float) -> String:
	if showing.is_empty():
		return ""
	if float(showing["hold"]) >= 0.0:
		showing["t"] = float(showing["t"]) - dt
		if float(showing["t"]) <= 0.0:
			_next()
	return String(showing.get("text", ""))


## Seconds left on the showing message (for its fade).
func time_left() -> float:
	return 99.0 if showing.is_empty() or float(showing["hold"]) < 0.0 else float(showing["t"])


func clear() -> void:
	showing = {}
	queue.clear()


func _next() -> void:
	showing = queue.pop_front() if not queue.is_empty() else {}
	if not showing.is_empty():
		showing["t"] = showing["hold"]
