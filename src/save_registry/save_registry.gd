class_name SaveRegistry
extends RefCounted
## Save section registry, MVP stub (owner decision D1, ADR-0008): in-memory plain-value snapshots only.
## File format, slots and the atomic write wait for ADR-0012 (Proposed).

var _sections: Array[SectionDef] = []
var _closed: bool = false
var _players: Array[int] = [0]


func register_section(def: SectionDef) -> void:
	assert(not _closed, "register_section after close_registration")
	assert(def.budget_bytes > 0)
	for s in _sections:
		assert(s.name != def.name, "section %s registered twice" % def.name)
	_sections.append(def)


func close_registration() -> void:
	_closed = true


## Applies every section's new-game defaults, in registration order.
func new_game() -> void:
	for s in _sections:
		if s.scope == SectionDef.Scope.WORLD:
			s.new_game.call(-1)
		else:
			for p in _players:
				s.new_game.call(p)


## A Dictionary of plain values: world sections and one record per player.
func snapshot() -> Dictionary:
	var world := {}
	var records := {}
	for p in _players:
		records[str(p)] = {}
	for s in _sections:
		if s.scope == SectionDef.Scope.WORLD:
			world[String(s.name)] = {"v": s.version, "data": s.to_plain.call(-1)}
		else:
			for p in _players:
				records[str(p)][String(s.name)] = {"v": s.version, "data": s.to_plain.call(p)}
	return {"world": world, "players": records}


## Feeds a snapshot back. Missing sections get new-game values.
func restore(data: Dictionary) -> Error:
	var world: Dictionary = data.get("world", {})
	var records: Dictionary = data.get("players", {})
	for s in _sections:
		if s.scope == SectionDef.Scope.WORLD:
			if world.has(String(s.name)):
				var err: Error = s.from_plain.call(-1, world[String(s.name)]["data"])
				if err != OK:
					return err
			else:
				s.new_game.call(-1)
		else:
			for p in _players:
				var rec: Dictionary = records.get(str(p), {})
				if rec.has(String(s.name)):
					var err2: Error = s.from_plain.call(p, rec[String(s.name)]["data"])
					if err2 != OK:
						return err2
				else:
					s.new_game.call(p)
	return OK


## One player's record: every PLAYER section as {name: {v, data}} (Multiplayer rule 17).
func player_record(p: int) -> Dictionary:
	var rec := {}
	for s in _sections:
		if s.scope == SectionDef.Scope.PLAYER:
			rec[String(s.name)] = {"v": s.version, "data": s.to_plain.call(p)}
	return rec


## Restores one player's record; sections it lacks get new-game values.
func restore_player(p: int, rec: Dictionary) -> Error:
	for s in _sections:
		if s.scope != SectionDef.Scope.PLAYER:
			continue
		if rec.has(String(s.name)):
			var err: Error = s.from_plain.call(p, rec[String(s.name)]["data"])
			if err != OK:
				return err
		else:
			s.new_game.call(p)
	return OK
