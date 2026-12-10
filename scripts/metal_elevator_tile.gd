class_name MetalElevatorTile
extends MobileTile
## tiles/MetalElevatorTile.as: the moving platform; its 3 frames scroll with its y position.

func update_collision_box() -> void:
	if hit_w == 0.0 and hit_h == 0.0:
		set_hitbox(64, 128, 32, 64)
	set_hitbox(64, 8, 32, 0)

func fp_update() -> void:
	super.fp_update()
	play_animation(str(int(floorf(fmod(position.y / 2.0, 3.0)))))
