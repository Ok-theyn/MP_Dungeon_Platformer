class_name CharacterStub
extends FPEntity
## TEMPORARY stand-in for Character/Wolf so levels can be inspected.
## Free-flies with the movement bindings (no collisions) and shows the standing frame of the
## body overlays. Replace with the real Character port (see PORTING_NOTES.md).

const PARTS := ["tail", "rightLeg", "rightArm", "torso", "head", "leftLeg", "leftArm"]
const SPEED := 6.0
var direction := 1.0

func _init() -> void:
	type = "character"
	collidable = false
	for i in PARTS.size():
		var p = PARTS[i]wsw 
		var s := Sprite2D.new()
		s.texture = Game.tex("wolf" + p.substr(0, 1).to_upper() + p.substr(1))
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, 160, 160)    # frame 0 == "standing"
		s.offset = Vector2(-80, -80)             # centerOO on a 160x160 frame
		s.z_index = i
		add_child(s)

func fp_update() -> void:
	var v := Vector2.ZERO
	if Input.is_action_pressed("LEFT"): v.x -= 1
	if Input.is_action_pressed("RIGHT"): v.x += 1
	if Input.is_action_pressed("UP"): v.y -= 1
	if Input.is_action_pressed("DOWN"): v.y += 1
	position += v * SPEED
	if v.x != 0:
		direction = v.x
		scale.x = direction   # TODO: original flips via Spritemap.flipped
	layer = int(roundf(position.x / 64.0) + roundf(position.y / 128.0)) - 1000
