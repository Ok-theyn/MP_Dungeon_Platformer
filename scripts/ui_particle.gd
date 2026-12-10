class_name UIParticle
extends UIElement
## ui/UIParticle.as. NOTE: the original swaps the multipliers (the "vertical" multiplier damps vx and the
## "horizontal" one damps vy); kept as is.

var gravity := 0.1
var lifespan := -1.0
var vertical_multiplier := 0.99
var horizontal_multiplier := 1.0
var pvx := 0.0
var pvy := 0.0
var prx := 0.0
var pry := 0.0

func _init(px: float = 0.0, py: float = 0.0, vx_: float = 0.0, vy_: float = 0.0) -> void:
	super(px, py)
	pvx = vx_
	pvy = vy_
	prx = px
	pry = py

## Returns false when the particle removed itself.
func step() -> bool:
	pvx = vertical_multiplier * pvx
	pvy = minf(20.0, horizontal_multiplier * pvy + gravity)
	prx += pvx
	pry += pvy
	position = Vector2(prx, pry)          # UIParticle.updatePosition: x = _rx, y = _ry (not rounded)
	if lifespan > 0.0:
		lifespan -= 1.0
		if lifespan <= 0.0:
			remove_self()
			return false
	return true
