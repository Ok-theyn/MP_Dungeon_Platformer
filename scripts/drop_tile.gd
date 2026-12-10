class_name DropTile
extends Tile
## tiles/DropTile.as: stand on it and it clicks, then drops away; it rises again once nobody is on it.

var delay := 0.0
var delay_per_drop := 120.0
var delay_per_raise := 60.0

func init_tile() -> void:
	anim_callback = animation_callback
	play_anim("raised")

func animation_callback() -> void:
	match cur_anim:
		"predrop":
			play_animation("dropping")
			play_sound("woodenSliding", 0.25)
		"raising":
			play_animation("raised")
			delay = delay_per_raise
		"dropping":
			play_animation("dropped")
			delay = delay_per_drop

func react_to_collided_with(other: GameObject) -> void:
	super.react_to_collided_with(other)
	if cur_anim == "raised" and delay <= 0.0:
		play_animation("predrop")
		play_sound("click", 0.1)

func fp_update() -> void:
	super.fp_update()
	if delay <= 0.0:
		if cur_anim == "dropped":
			if collide("character", position.x, position.y) == null:
				play_animation("raising")
				play_sound("woodenSlidingDown", 0.25)
	else:
		delay -= 1.0

func update_collision_box() -> void:
	if hit_w == 0.0 and hit_h == 0.0:
		set_hitbox(64, 128, 32, 64)         # Tile.updateCollisionBox
	if cur_anim == "raised" or cur_anim == "predrop":
		set_hitbox(64, 8, 32, 64)
		collidable = true
	else:
		collidable = false
