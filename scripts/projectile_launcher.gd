class_name ProjectileLauncher
extends Trap
## traps/ProjectileLauncherTrap.as: fires a projectile to the left when triggered (by a pressure plate).

var delay_per_launch := 60.0

func init_trap() -> void:
	anim_callback = animation_callback
	update_collision_box()

func animation_callback() -> void:
	match cur_anim:
		"firing": play_animation("readying")
		"readying": play_animation("neutral")

func fp_update() -> void:
	super.fp_update()
	if delay > 0.0:
		delay -= 1.0

func update_collision_box() -> void:
	if bottom == top:
		set_hitbox(32, 5, 0, 2)

func trigger() -> void:
	super.trigger()
	if delay <= 0.0:
		delay = delay_per_launch
		play_animation("firing")
		play_sound("launcher", 0.5)
		var p := Projectile.new()
		p.vx = -10.0
		p.rx = rx
		p.ry = ry
		fp_world.add(p)
