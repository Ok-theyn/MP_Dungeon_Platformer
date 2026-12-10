class_name HammerTrap
extends Trap
## traps/HammerTrap.as: a hammer in the wall that swings out sideways when a character walks
## over it. Drawn as the trap sprite (behind characters) plus a "hammer" overlay (in front).

const M := 10.0

func init_trap() -> void:
	mx = M
	anim_callback = animation_callback
	var o := ObjectOverlay.new(self, "HammerTrapOverlay", "hammerTrapOverlay", "overlay", 64, 32, "HammerTrap")
	overlays["hammer"] = o
	play_animation("hidden")

func fp_update() -> void:
	super.fp_update()
	if check_trigger():
		trigger()

func check_trigger() -> bool:
	return cur_anim == "hidden" and fp_world.collide_rect("character", rx - 7.0, ry - 4.0, 14.0, 8.0) != null

func trigger() -> void:
	var c := fp_world.collide_rect("character", rx - 20.0, ry - 4.0, 40.0, 8.0) as GameObject
	if c != null:
		if c.rx < rx:
			play_animation("extending left")
			direction = -1.0
		else:
			play_animation("extending right")
			direction = 1.0

func animation_callback() -> void:
	match cur_anim:
		"extending left":
			mx = -M
			play_animation("extended")
		"extending right":
			mx = M
			play_animation("extended")
		"extended":
			if direction < 0.0:
				play_animation("hiding right")
				mx = M
			else:
				play_animation("hiding left")
				mx = -M
		"hiding left", "hiding right":
			play_animation("hidden")

func update_collision_box() -> void:
	match cur_anim:
		"extended":
			set_hitbox(14, 8, 7, 4)
			collidable = true
		"hiding right":
			set_hitbox(12, 8, -1, 4)
			collidable = true
		"hiding left":
			set_hitbox(12, 8, 13, 4)
			collidable = true
		_:
			collidable = false
