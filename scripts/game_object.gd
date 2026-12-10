class_name GameObject
extends FPEntity
## Port of GameObject.as: "real" float position (rx, ry), velocity, tile collision reactions.
## Tile-/trap-specific members that Character reads are declared here (as in the AS3 base
## classes) so no cyclic class references are needed.

var rx := 0.0
var ry := 0.0
var vx := 0.0
var vy := 0.0
var tx := 0
var ty := 0
var vertical_shake := 0.0
var horizontal_shake := 0.0
var mobile := false
var overlays: Dictionary = {}     # name -> ObjectOverlay (insertion ordered)
var direction: float = 0.0
var state := "neutral"
var is_grounded := false
var anim_lock := false
var overlay_y_offset := 0.0

# Trap interface (Trap overrides)
var mx := 0.0
var my := 0.0
var static_grounding := false
var vertical_attach := false
var horizontal_attach := false
var depth_attach := false

func is_tile() -> bool:
	return false
func is_trap() -> bool:
	return false

func get_cx() -> float:
	return 0.0
func get_cy() -> float:
	return 0.0

# `climbable`, `clingable`, `descendable` getters
func is_climbable() -> bool:
	return true
func is_clingable() -> bool:
	return true
func is_descendable() -> bool:
	return true

func update_position() -> void:
	var hs := fp_round(horizontal_shake)
	var vs := fp_round(vertical_shake)
	position.x = fp_round(rx + (-hs if int(hs) % 2 == 1 else hs))
	position.y = fp_round(ry + (-vs if int(vs) % 2 == 1 else vs))
	update_tile_position()
	update_layer()

func update_tile_position() -> void:
	tx = int(fp_round(rx / 64.0))
	ty = int(fp_round(ry / 128.0))

func update_layer() -> void:
	layer = tx + ty

func update_collision_box() -> void:
	pass

func update_state() -> void:
	pass

func update_animation() -> void:
	pass

func fp_update() -> void:
	if vertical_shake > 0.0:
		vertical_shake = maxf(0.0, vertical_shake - 0.5)
	if horizontal_shake > 0.0:
		horizontal_shake = maxf(0.0, horizontal_shake - 0.5)
	for o in overlays.values():
		o.subordinate_update()

func check_collisions() -> void:
	var hits: Array = []
	collide_into("tile", rx + get_cx(), ry + get_cy(), hits)
	for t in hits:
		react_to_collision(t)

func check_grounded() -> void:
	is_grounded = false
	var t := collide("tile", rx, ry + 1.0) as GameObject
	if t != null:
		t.react_to_collided_with(self)
		is_grounded = true

func react_to_tile_collision(t: GameObject, dir: String) -> void:
	if dir == "below":
		ground(t)
	elif dir == "above":
		ry -= vy
		vy = 0.0
	elif dir == "left":
		rx = t.right + (position.x - left)
		if vx < 0.0:
			vx = 0.0
	elif dir == "right":
		rx = t.left - (right - position.x)
		if vx > 0.0:
			vx = 0.0

func react_to_collision(other: GameObject) -> void:
	other.react_to_collided_with(self)
	if other.is_tile():
		if other.top > bottom - vy and other.climbable_with(self, true):
			react_to_tile_collision(other, "below")
			return
		if other.bottom < top - vy and other.collidable_below_with(self, true):
			react_to_tile_collision(other, "above")
			return
		if other.top < bottom and other.bottom > top:
			if other.rx < rx:
				react_to_tile_collision(other, "left")
			elif other.rx > rx:
				react_to_tile_collision(other, "right")

func react_to_collided_with(_other: GameObject) -> void:
	pass

func direction_towards(other: GameObject) -> String:
	if absf(rx - other.rx) > absf(ry - other.ry):
		return "horizontal"
	return "vertical"

func added() -> void:
	for o in overlays.values():
		fp_world.add(o)

func removed() -> void:
	for o in overlays.values():
		fp_world.remove(o)

func play_animation(anim: String, reset: bool = false, _keep_bottom: bool = true, rate: float = 1.0) -> void:
	if sprite != null:
		play_anim(anim)       # GameObject.playAnimation: the object's own Spritemap (no reset)
	for o in overlays.values():
		o.play_overlay(anim, reset, rate)
	update_collision_box()

func set_direction(d: float) -> void:
	direction = d

func ground(other: GameObject) -> void:
	if other != null:
		ry = other.top - (bottom - position.y)
		is_grounded = true

func descendable_with(_other: GameObject, _from_collision: bool = false) -> bool:
	return is_descendable()
func clingable_with(_other: GameObject, _from_collision: bool = false) -> bool:
	return is_clingable()
func climbable_with(_other: GameObject, _from_collision: bool = false) -> bool:
	return is_climbable()
func collidable_below_with(_other: GameObject, _from_collision: bool = false) -> bool:
	return true

## GameObject.playSound: volume falls off with distance to the player, pan with x offset.
func play_sound(sound: String, volume: float = 1.0) -> void:
	var dx: float = Game.player.rx - rx
	var dy: float = Game.player.ry - ry
	var dist := absf(dx) + absf(dy)
	var v := maxf(0.0, volume * (1.0 - dist / 1200.0))
	var pan := clampf(-dx / 800.0, -1.0, 1.0)
	Game.play_sound(sound, v, pan)
