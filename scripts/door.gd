class_name Door
extends Tile
## tiles/Door.as: opens when triggered (by a pressure plate), closes again after `delay_per_opening` ticks.

var timed := false
var timer := 0.0
var openness := 0.0
var target_openness := 0.0
var opening_speed := 4.0
var closing_speed := 2.0
var delay := 0.0
var delay_per_opening := 120.0

func open() -> void:
	target_openness = 100.0
	delay = delay_per_opening

func close() -> void:
	target_openness = 0.0

func update_openness() -> void:
	if target_openness != openness:
		if opening_speed > 0.0 and target_openness > openness:
			openness = minf(target_openness, openness + opening_speed)
		elif closing_speed > 0.0 and target_openness < openness:
			openness = maxf(target_openness, openness - closing_speed)
		else:
			openness = (target_openness * 99.0 + openness) / 100.0
			if absf(openness - target_openness) < 1.0:
				openness = target_openness

func fp_update() -> void:
	super.fp_update()
	update_openness()
	if delay > 0.0:
		delay -= 1.0
		if delay <= 0.0:
			close()
