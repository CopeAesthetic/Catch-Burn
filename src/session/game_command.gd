class_name GameCommand
extends RefCounted
## A change to shared state, as plain values so it can cross the network later (ADR-0002 D4).

var kind: StringName
var player: int
var args: Dictionary


static func make(p_kind: StringName, p_player: int, p_args: Dictionary = {}) -> GameCommand:
	var c := GameCommand.new()
	c.kind = p_kind
	c.player = p_player
	c.args = p_args
	return c
