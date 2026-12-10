class_name ExtendingTrap
extends Trap
## BeamTrap / SideBeamTrap / PoleTrap: pop out of the floor when a character stands on them,
## shoving whoever is above (or beside, for the side beam) while extending, then retract.
## The three classes differ only in the push axis/strength and in what trigger() accepts.

const CFG := {
	"traps/beamTrap":     {"axis": "my", "push": -10.0, "hit": [30, 50, 15, 0]},
	"traps/sideBeamTrap": {"axis": "mx", "push": -10.0, "hit": [64, 6, 32, 2]},
	"traps/poleTrap":     {"axis": "my", "push": -5.0, "hit": [7, 65, 3, 16]},
}

var _cfg: Dictionary

func init_trap() -> void:
	_cfg = CFG[def_name]
	anim_callback = animation_callback
	play_animation("hidden")

func animation_callback() -> void:
	match cur_anim:
		"extending":
			play_animation("extended")
			set(_cfg["axis"], _cfg["push"])
		"hiding":
			play_animation("hidden")
			update_layer()
			delay = 60.0

func fp_update() -> void:
	super.fp_update()
	if delay > 0.0:
		delay -= 1.0
	if cur_anim == "extended":
		if delay <= 0.0 and not check_trigger():
			play_animation("hiding")
			play_sound("woodenSlidingDown", 0.5)
	if cur_anim == "hidden":
		if delay <= 0.0 and check_trigger():
			trigger()

func update_collision_box() -> void:
	if hit_w == 0.0 and hit_h == 0.0:
		var h: Array = CFG[def_name]["hit"]
		set_hitbox(h[0], h[1], h[2], h[3])
	collidable = cur_anim == "extended"

func trigger() -> void:
	if def_name == "traps/poleTrap":
		if cur_anim != "extended" and cur_anim != "extending":
			play_animation("extending")
			play_sound("woodenSliding", 0.5)
	elif cur_anim == "hidden":
		play_animation("extending")
		play_sound("woodenSliding", 0.5)
	delay = 120.0
