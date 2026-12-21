extends PondLevel
## Lil' Puffin' Pond, the North East home level (pre-alpha greybox): the shack (bed, fridge, Drop
## Box, dresser, Map, Computer), the dock (Cooler, Tackle Box, kayak berth, ladder) and a ring of
## trees whose shade falls on the water. Built by [PondLevel] with its original palette and size.


func _init() -> void:
	build({"level_id": "lil_puffin_pond", "pond": "lil_puffin_pond", "home": true, "water_w": 70.0, "water_d": 70.0, "seed": 0,
		"palette": {"ground": "#4f6b3a", "tree": "#2f5a3a", "trunk": "#5a4632", "sand": "#b8a676", "rock": "#6e6e66", "style": "pine"}})
