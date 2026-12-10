class_name FPWorld
extends Node2D
## FlashPunk World: typed entity registry + AABB queries, updated at a fixed 60 Hz.
## FlashPunk prepends to its update and type lists, so BOTH are newest-first:
## the most recently added entity updates first and is returned first by queries.
## (Overlays are added after their owner, so they update - and tick their animation
## callbacks - before the owner does.)

var all: Array[FPEntity] = []          # update order, newest first
var by_type: Dictionary = {}           # type -> Array[FPEntity], newest first

func add(e: FPEntity) -> void:
	all.insert(0, e)
	if not by_type.has(e.type):
		by_type[e.type] = []
	by_type[e.type].insert(0, e)
	e.fp_world = self
	add_child(e)          # newest child draws last = on top within the same z_index
	e.added()

func remove(e: FPEntity) -> void:
	if e.fp_world != self:
		return
	e.removed()
	all.erase(e)
	if by_type.has(e.type):
		by_type[e.type].erase(e)
	e.fp_world = null
	remove_child(e)
	if not e.keep_alive:
		e.queue_free()

func remove_all() -> void:
	for e in all.duplicate():
		remove(e)

## World.collideRect semantics in this (modified) FlashPunk: INCLUSIVE comparisons.
func _overlaps_incl(e: FPEntity, rx: float, ry: float, rw: float, rh: float) -> bool:
	return e.position.x - e.hit_ox + e.hit_w >= rx \
		and e.position.y - e.hit_oy + e.hit_h >= ry \
		and e.position.x - e.hit_ox <= rx + rw \
		and e.position.y - e.hit_oy <= ry + rh

## Entity.collide / collideInto semantics: STRICT comparisons.
func _overlaps_strict(e: FPEntity, rx: float, ry: float, rw: float, rh: float) -> bool:
	return e.position.x - e.hit_ox + e.hit_w > rx \
		and e.position.y - e.hit_oy + e.hit_h > ry \
		and e.position.x - e.hit_ox < rx + rw \
		and e.position.y - e.hit_oy < ry + rh

func collide_rect(t: String, rx: float, ry: float, rw: float, rh: float) -> FPEntity:
	for e: FPEntity in by_type.get(t, []):
		if e.collidable and _overlaps_incl(e, rx, ry, rw, rh):
			return e
	return null

## World.collideRectInto: same inclusive test as collideRect, collects every match.
func collide_rect_into(t: String, rx: float, ry: float, rw: float, rh: float, out: Array) -> void:
	for e: FPEntity in by_type.get(t, []):
		if e.collidable and _overlaps_incl(e, rx, ry, rw, rh):
			out.append(e)

func collide_point(t: String, px: float, py: float) -> FPEntity:
	for e: FPEntity in by_type.get(t, []):
		if e.collidable and px >= e.left and py >= e.top and px < e.right and py < e.bottom:
			return e
	return null

## Entity.collide(type, x, y): strict test of `me`'s hitbox placed at (px, py).
func collide_entity(me: FPEntity, t: String, px: float, py: float) -> FPEntity:
	var rx := px - me.hit_ox
	var ry := py - me.hit_oy
	for e: FPEntity in by_type.get(t, []):
		if e.collidable and e != me and _overlaps_strict(e, rx, ry, me.hit_w, me.hit_h):
			return e
	return null

func collide_entity_into(me: FPEntity, t: String, px: float, py: float, out: Array) -> void:
	var rx := px - me.hit_ox
	var ry := py - me.hit_oy
	for e: FPEntity in by_type.get(t, []):
		if e.collidable and e != me and _overlaps_strict(e, rx, ry, me.hit_w, me.hit_h):
			out.append(e)

func _physics_process(_delta: float) -> void:
	for e in all.duplicate():
		if e.fp_world == self and e.active:
			e.fp_update()
			if e.fp_world == self:
				e.tick_anim()
