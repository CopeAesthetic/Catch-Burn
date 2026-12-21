class_name ShadeCaster
extends Marker3D
## A tree, brush or structure that throws shade onto the water (Shade Sweet Spots, Formula 1).

## The caster's height h in metres (load check: min_caster_m to 40 m).
@export var height_m: float = 12.0
## Half the crown width; the wedge's base is [method crown_width] wide (load check: cw 0.5-15 m).
@export var radius_m: float = 2.5
## Off for a dock or shack the pond has not flagged as a caster (GDD rule 1, default off).
@export var casts_shade: bool = true


## The crown width cw: the wedge's width at its base.
func crown_width() -> float:
	return radius_m * 2.0
