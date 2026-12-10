class_name PartUI
extends UIElement
## ui/BodyPartUI/*: the damage indicator at the bottom of the screen. One class, configured per
## variant (LeftNutUI, RightNutUI, LeftTesticleUI, RightTesticleUI, TacoUI, PartedVulvaUI).
## It swells and pulses with pain, sways when damaged and shows healthy / bruised / swollen /
## popped frames. Variants with `blood` also spurt and drip blood particles.

const PARTS := {
	"leftNut":        {"img": "uiLeftNut", "fw": 32, "fh": 32, "ox": 6, "oy": 24, "dmg": "left", "blood": false},
	"rightNut":       {"img": "uiRightNut", "fw": 32, "fh": 32, "ox": 26, "oy": 24, "dmg": "right", "blood": false},
	"leftTesticle":   {"img": "uiLeftTesticle", "fw": 32, "fh": 32, "ox": 6, "oy": 24, "dmg": "left", "blood": true},
	"rightTesticle":  {"img": "uiRightTesticle", "fw": 32, "fh": 32, "ox": 26, "oy": 24, "dmg": "right", "blood": true},
	"taco":           {"img": "uiTaco", "fw": 32, "fh": 32, "ox": 16, "oy": 16, "dmg": "mid", "blood": false},
	"partedVulva":    {"img": "uiPartedVulva", "fw": 32, "fh": 64, "ox": 16, "oy": 32, "dmg": "mid", "blood": true, "vulva": true},
}

var cfg: Dictionary
var pulse := 0.0
var sway := 0.0
var last_damage := 0.0
var origin_x := 0.0
var origin_y := 24.0
var part_scale := 1.0

static func create(key: String, px: float, py: float) -> PartUI:
	var p := PartUI.new(px, py)
	p.cfg = PARTS[key]
	p.layer -= 10                      # PartUI: layer -= 10 (drawn above the hazes)
	p.origin_x = p.cfg["ox"]
	p.origin_y = p.cfg["oy"]
	p.setup_sprite(p.cfg["img"], p.cfg["fw"], p.cfg["fh"], Vector2(-p.origin_x, -p.origin_y))
	return p

func _damage() -> float:
	match cfg["dmg"]:
		"left": return Game.player.left_damage
		"right": return Game.player.right_damage
	return Game.player.mid_damage

func fp_update() -> void:
	var pain: float = Game.player.pain
	part_scale = minf(8.0, 1.0 + pain / 200.0 + sin(pulse) * pain / 800.0)
	sprite.scale = Vector2(part_scale, part_scale)
	origin_y = 24.0 + cos(sqrt(maxf(sway, 0.0)) * PI) * sway
	pulse = fmod(pulse + (pain / 400.0 + 1.0) * PI / 40.0, TAU)
	if sway > 0.0:
		sway *= 0.95

	var dmg := _damage()
	if dmg >= 100.0:
		set_frame(3)       # popped
	elif dmg >= 66.0:
		set_frame(2)       # swollen
	elif dmg >= 33.0:
		set_frame(1)       # bruised
	else:
		set_frame(0)       # healthy
	if last_damage != dmg:
		sway += dmg - last_damage
		if dmg >= 100.0:
			sway += dmg - last_damage
			_blood_spurt()
	last_damage = dmg
	if last_damage >= 100.0:
		_blood_drip()
	if cfg.get("vulva", false):
		origin_y = 32.0 + cos(sqrt(maxf(sway, 0.0)) * PI) * sway
	sprite.offset = Vector2(-origin_x, -origin_y)
	if Game.pain_particles_on:
		_emit_pain()

## PartUI.emmitPain (dead code in the original): sparks fly off the icon with a probability of pain / 4000
## per tick, faster the more pain there is, at half the icon's current scale.
func _emit_pain() -> void:
	var pain: float = Game.player.pain
	if randf() < pain / 4000.0:
		var speed := 1.0 + pain / 20.0
		var px := position.x + ((frame_w / 2.0 - origin_x) * 0.5 + randf() * 8.0 - 4.0) * part_scale
		var py := position.y + ((frame_h / 2.0 - origin_y) * 0.5 + randf() * 8.0 - 4.0) * part_scale
		fp_world.add(UIPainParticle.new(px, py, randf() * speed - speed / 2.0, randf() * speed - speed / 2.0, part_scale / 2.0))

func _blood_spurt() -> void:
	if not cfg["blood"]:
		return
	if cfg.get("vulva", false):
		for i in 40:
			fp_world.add(UIBloodParticle.new(position.x + randf() * 5.0 - 2.5, position.y + randf() * 20.0 - 10.0,
				randf() * 7.0 - 4.0, randf() * 9.0 - 4.5))
	else:
		for i in 80:
			fp_world.add(UIBloodParticle.new(position.x + randf() * 10.0 - 5.0, position.y + randf() * 10.0 - 5.0,
				randf() * 7.0 - 4.0, randf() * 9.0 - 8.0))

func _blood_drip() -> void:
	if not cfg["blood"]:
		return
	if randf() < 0.0005 * Game.player.pain:
		var px := position.x + ((frame_w / 2.0 - origin_x) * 0.5 + randf() * 8.0 - 4.0) * part_scale
		var py := position.y + ((frame_h / 2.0 - origin_y) * 0.5 + randf() * 8.0 - 4.0) * part_scale
		fp_world.add(UIBloodParticle.new(px, py, randf() * 2.0 - 1.0, randf() * 4.0 - 2.0))
