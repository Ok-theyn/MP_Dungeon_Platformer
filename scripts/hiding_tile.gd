class_name HidingTile
extends Tile
## tiles/HidingTile.as: a platform that periodically retracts and extends.

var delay := 0.0
var delay_per_extend := 120.0
var delay_per_hide := 60.0

func init_tile() -> void:
	anim_callback = animation_callback
	play_anim("extended")

func animation_callback() -> void:
	match cur_anim:
		"extending":
			play_animation("extended")
			delay = delay_per_extend
		"hiding":
			play_animation("hidden")
			delay = delay_per_hide

func fp_update() -> void:
	super.fp_update()
	if delay <= 0.0:
		if cur_anim == "extended":
			play_animation("hiding")
			play_sound("woodenSlidingDown", 0.25)
		elif cur_anim == "hidden":
			play_animation("extending")
			play_sound("woodenSliding", 0.25)
	else:
		delay -= 1.0

func update_collision_box() -> void:
	if hit_w == 0.0 and hit_h == 0.0:
		set_hitbox(64, 128, 32, 64)
	if cur_anim == "extended":
		set_hitbox(64, 8, 32, 0)
		collidable = true
	else:
		collidable = false
