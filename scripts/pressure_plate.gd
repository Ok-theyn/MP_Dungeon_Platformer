class_name PressurePlate
extends Trap
## traps/PressurePlate.as (Trigger): while a character stands on it, it triggers its linked
## object (a Door -> open(), a Trap -> trigger()).

func init_trap() -> void:
	play_anim("neutral")        # initAnimations: plain play(), no click sound
	update_collision_box()

func trigger() -> void:
	if triggered_object != null:
		if triggered_object is Trap:
			triggered_object.trigger()
		elif triggered_object is Door:
			triggered_object.open()

func fp_update() -> void:
	super.fp_update()
	if check_trigger():
		play_animation("pressed")
		trigger()
	else:
		play_animation("neutral")

func play_animation(anim: String, reset: bool = false, keep_bottom: bool = true, rate: float = 1.0) -> void:
	if cur_anim != anim:
		match anim:
			"pressed": play_sound("caclick", 0.125)
			"neutral": play_sound("click", 0.125)
	super.play_animation(anim, reset, keep_bottom, rate)

func update_collision_box() -> void:
	if hit_w == 0.0 and hit_h == 0.0:
		set_hitbox(62, 4, 31, 2)
