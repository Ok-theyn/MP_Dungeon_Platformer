class_name MobileTile
extends Tile
## tiles/MobileTile.as: shuttles between its start cell and the cell two rows up, carrying
## whatever character stands on it.

var dx1 := 0
var dy1 := 0
var dx2 := 3
var dy2 := 10
var tgtx := 0.0
var tgty := 0.0
var speed := 0.0
var max_speed := 1.0
var delay := 0.0
var delay_per_stop := 60.0
var dir := false

func init_tile() -> void:
	dx1 = tx
	dy1 = ty
	dx2 = dx1
	dy2 = dy1 - 2
	tgtx = dx1 * 64.0
	tgty = dy1 * 128.0
	settled = false
	mobile = true

func fp_update() -> void:
	super.fp_update()
	if delay <= 0.0:
		if tgtx != position.x or tgty != position.y:
			var riders: Array = []
			var mvx := 0.0
			var mvy := 0.0
			var dx := tgtx - position.x
			var dy := tgty - position.y
			speed = (speed * 99.0 + max_speed) / 100.0
			var sx := speed * (dx / (dx + dy))
			var sy := speed * (dy / (dx + dy))
			fp_world.collide_rect_into("character", left + 1.0, top - 2.0, hit_w - 2.0, 2.0, riders)
			if tgtx != position.x:
				mvx = minf(sx, absf(dx))
				if dx < 0.0:
					mvx = -mvx
				rx += mvx
			if tgty != position.y:
				mvy = minf(sy, absf(dy))
				if dy < 0.0:
					mvy = -mvy
				ry += mvy
			update_position()
			for c in riders:
				c.rx += mvx
				c.ground(self)
		else:
			speed = 0.0
			delay = delay_per_stop
			if dir:
				tgtx = dx2 * 64.0
				tgty = dy2 * 128.0
			else:
				tgtx = dx1 * 64.0
				tgty = dy1 * 128.0
			dir = not dir
	else:
		delay -= 1.0
