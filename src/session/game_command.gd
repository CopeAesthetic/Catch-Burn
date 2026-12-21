class_name GameCommand
extends RefCounted
## A change to shared state, sent through [method Session.request] (ADR-0002 Decision 4).
## Plain values only, so it can cross the network later (ADR-0015).

## The command kind; the owner registered a handler for it with [method Session.register_command].
var kind: StringName
## The player slot the command is for (ADR-0002 Decision 3).
var player: int
## Untyped on purpose: ints, floats, bools, Strings, StringNames, Arrays and Dictionaries of them.
var args: Dictionary


## Builds a command.
static func make(p_kind: StringName, p_player: int, p_args: Dictionary = {}) -> GameCommand:
	var c := GameCommand.new()
	c.kind = p_kind
	c.player = p_player
	c.args = p_args
	return c


## True when [param value] is a plain value: null, bool, int, float, String, StringName,
## or an Array or Dictionary holding only plain values (keys included). Never an Object.
static func is_plain(value: Variant) -> bool:
	match typeof(value):
		TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME:
			return true
		TYPE_ARRAY:
			for v: Variant in value:
				if not is_plain(v):
					return false
			return true
		TYPE_DICTIONARY:
			for k: Variant in value:
				if not is_plain(k) or not is_plain(value[k]):
					return false
			return true
	return false
