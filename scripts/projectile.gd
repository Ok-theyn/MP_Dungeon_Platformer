class_name Projectile
extends GameObject
## traps/Projectile.as: a small fast bolt. Hitting the character is handled in Character.check_collisions.

func _init() -> void:
	mobile = true
	type = "projectile"
	setup_sprite("projectile", 16, 16, Vector2(-8, -8))   # centerOrigin
	set_hitbox(6, 6, 3, 3)

func added() -> void:
	super.added()
	update_position()   # avoid a one-frame flash at (0,0)

func fp_update() -> void:
	super.fp_update()
	rx += vx
	ry += vy
	if vy < 10.0:
		vy += 0.03
	check_collisions()
	if fp_world == null:      # removed by a tile collision this tick
		return
	update_position()
	update_layer()

func react_to_tile_collision(_t: GameObject, dir: String) -> void:
	if fp_world == null:      # already removed by an earlier tile in the same collision pass
		return
	if dir == "below" or dir == "above":
		remove_self()
	else:
		if vy < 2.0 and absf(vy) > 5.0:
			vy = -2.0
		vx = -vx / 2.0
		rx += vx

func update_layer() -> void:
	super.update_layer()
	layer -= 1020
