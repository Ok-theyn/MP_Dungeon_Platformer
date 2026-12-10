class_name SteelJumpPad
extends Trap
## traps/SteelJumpPad.as (LaunchPad, type "launchPad"): springs up when stepped on and launches the
## character: Character.check_collisions reads `my` while it overlaps the pad.

func init_trap() -> void:
	anim_callback = animation_callback
	play_animation("hidden")

func animation_callback() -> void:
	match cur_anim:
		"extending":
			my = -9.0
			play_animation("extended")
		"hiding":
			play_animation("hidden")
			delay = 10.0

func fp_update() -> void:
	super.fp_update()
	if delay > 0.0:
		delay -= 1.0
	if cur_anim == "extended":
		if delay <= 0.0 and not check_trigger():
			play_animation("hiding")
			play_sound("woodenSlidingDown", 0.25)
	if cur_anim == "hidden":
		if delay <= 0.0 and check_trigger():
			trigger()

func trigger() -> void:
	if cur_anim == "hidden":
		play_animation("extending")
		play_sound("metalSpring", 0.5)
	delay = 10.0

func update_collision_box() -> void:
	if hit_w == 0.0 and hit_h == 0.0:
		set_hitbox(62, 4, 31, -4)
