class_name ThickDoor
extends Door
## tiles/ThickDoor.as: 10 frames ("0" closed .. "9" open); the hitbox shrinks from the bottom as it opens.

const HEIGHTS := {"0": 128, "1": 112, "2": 96, "3": 80, "4": 64, "5": 48, "6": 32, "7": 16, "8": 8, "9": 4}

func init_tile() -> void:
	play_anim("0")

func update_collision_box() -> void:
	if HEIGHTS.has(cur_anim):
		set_hitbox(16, HEIGHTS[cur_anim], 8, 64)

func play_animation(anim: String, reset: bool = false, keep_bottom: bool = true, rate: float = 1.0) -> void:
	if anim != cur_anim:
		if anim == "0":
			play_sound("rockSlam", maxf(closing_speed / 4.0, 0.25))
		elif anim != "9":
			play_sound("rockRumble", 0.25)
	super.play_animation(anim, reset, keep_bottom, rate)

func update_openness() -> void:
	super.update_openness()
	play_animation(str(int(fp_round(openness * 9.0 / 100.0))))
