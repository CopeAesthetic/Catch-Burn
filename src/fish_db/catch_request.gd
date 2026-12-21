class_name CatchRequest
extends RefCounted
## What Bite Timing asks Fish DB to roll (Fish DB rules 4-8).

var pond: StringName
var tier: int = 0                 # effective strain tier 0-4 (0 = sober or another pond's strain)
var chill_state: int = 0          # 0 Sober .. 4 Zonked; YAK LOCKED counts as 4
var logged: Dictionary = {}       # entry id (StringName) -> true
var yak_bonus: bool = false       # guaranteed Epic or Legendary
var lost_legend: bool = false     # hooks the pond's Lost Legend
var lure_tag: StringName = &""   # the equipped lure's species tag (Gear rule: lure bias)
var lure_bias: float = 1.0        # weight multiplier for entries carrying lure_tag
