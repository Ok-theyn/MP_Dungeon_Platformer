class_name Character
extends GameObject
## Port of Character.as (+ Wolf / WolfFemale). Method names are the AS3 names in snake_case.
## Functions are kept in the original order and with the original quirks so behaviour matches.

var attached_to: GameObject = null
var object_attach_point: Variant = null   # Vector2 or null
var attach_point: Variant = null          # Vector2 or null
var move_lock := false
var planted_on: GameObject = null
var is_recovering := false
var is_crouching := false
var is_grabbing := false
var is_side_stepping := false
var is_balancing := false
var fallen_time := 0.0
var consciousness := 100.0
var pain := 0.0
var target_pain := 0.0
var sore_pain := 0.0
var left_damage := 0.0
var right_damage := 0.0
var mid_damage := 0.0
var previous_frame := 0
var no_hit := false
var gender := "male"
var time_left := 3600.0

var torso: ObjectOverlay:
	get: return overlays["torso"]

var current_anim: String:
	get: return torso.cur_anim

func _init(p_gender: String = "male") -> void:
	gender = p_gender
	type = "character"
	direction = 1
	mobile = true
	keep_alive = true
	_build_overlays()

func _build_overlays() -> void:
	var prefix := "wolf" if gender == "male" else "wolfF"
	var parts := [["head", "Head", "Head"], ["torso", "Torso", "Torso"], ["leftArm", "LeftArm", "LeftArm"],
		["rightArm", "RightArm", "RightArm"], ["leftLeg", "LeftLeg", "LeftLeg"],
		["rightLeg", "RightLeg", "RightLeg"], ["tail", "Tail", "Tail"]]
	if gender == "male":
		parts.append(["balls", "Balls", "Balls"])
		parts.append(["penis", "Penis", "Penis"])
	else:
		parts.append(["breasts", "Breasts", "Breasts"])
	for p in parts:
		var tex_name: String = prefix + p[2] if p[0] != "tail" or gender != "male" else "wolfTail"
		var o := ObjectOverlay.new(self, p[1], tex_name, "torso" if p[0] == "torso" else "overlay")
		o.keep_alive = true        # the player is removed/re-added between levels
		overlays[p[0]] = o
	if gender != "male":
		pass
	torso.collidable = true
	torso.set_hitbox(8, 49, 4, 39)               # Torso.updateHitbox (default case)
	torso.anim_callback = animation_callback

func added() -> void:
	super.added()
	for o in overlays.values():
		o.subordinate_update()   # (not in the original) avoids a one-frame flash at (0,0)

func set_direction(d: float) -> void:
	direction = 1.0 if d > 0.0 else -1.0
	for o in overlays.values():
		o.flipped = d <= 0.0

func plant(go: GameObject) -> void:
	if go.depth_attach:
		attached_to = go
		object_attach_point = Vector2(go.position.x, go.top)
		fallen_time = 60
		play_animation("sidebeam fall off 1", false, false)
	else:
		planted_on = go
		ry = go.top - (torso.bottom - torso.position.y)
		if go.static_grounding:
			rx = go.rx
	vy = 0.0
	vx = 0.0
	is_grounded = false

func fp_update() -> void:
	check_recovering()
	pain += (target_pain - pain) * 0.001
	target_pain *= 0.995
	if is_recovering:
		target_pain *= 0.5 if current_anim == "recovering" else 0.99
	if is_planted():
		target_pain *= 1.001
	if target_pain < 1.0:
		target_pain = 0.0
	if pain > 300.0:
		consciousness += (400.0 - pain - consciousness) * 0.001
	else:
		consciousness += (100.0 - consciousness) * 0.001
	ry += vy
	rx += vx
	check_collisions()
	if is_grounded:
		check_grounded()
	if vx != 0.0 and is_grounded and current_anim != "rolling forward" and current_anim != "rolling backward" and current_anim != "jump 1 launch":
		vx *= 0.95
		if absf(vx) < 0.1:
			vx = 0.0
	elif not is_grounded:
		vx *= 0.99
	if not is_grounded and not is_planted() and attached_to == null:
		vy = minf(20.0, vy + 0.3)
	elif attached_to != null:
		if attached_to.is_trap():
			if attached_to.vertical_attach:
				vy *= 0.9
				object_attach_point.y += vy
			else:
				vy = 0.0
		else:
			vy = 0.0
	else:
		vy = 0.0
	if pain > 300.0 or consciousness <= 0.0:
		fallen_time = 60
		attached_to = null
	update_state()
	if not move_lock:
		check_controls()
	if attached_to != null and attached_to.is_trap() and attached_to.vertical_attach:
		check_vertical_attachment()
	elif attached_to != null:
		check_attachment()
	update_animation()
	check_sound()
	update_position()
	super.fp_update()

func check_attachment() -> void:
	if not attached_to.collidable:
		anim_lock = false
		move_lock = false
		attached_to = null
	elif attached_to.mobile:
		attach_to(attached_to)

func update_position() -> void:
	if attached_to != null and attach_point != null and object_attach_point != null:
		rx = object_attach_point.x - attach_point.x
		ry = object_attach_point.y - attach_point.y
	super.update_position()

func check_controls() -> void:
	if current_anim != "crouching" or current_anim != "hard fall" or fp_world.collide_rect("tile", position.x - 7, bottom - 97, 14, 96) == null:
		is_crouching = false
	if current_anim == "crouching" and fp_world.collide_point("tile", position.x, top - 32) != null:
		is_crouching = true
	is_side_stepping = false
	is_grabbing = false
	if state == "neutral":
		check_neutral_controls()
	elif state == "planted":
		check_planted_controls()
	elif state == "fallen":
		check_fallen_controls()
	elif state == "attached":
		check_attached_controls()

func check_neutral_controls() -> void:
	if Input.is_action_pressed("HOLD"):
		is_grabbing = true
	if is_grounded:
		if Input.is_action_pressed("RECOVER") and pain > 25.0 and not is_balancing:
			play_animation("recovering", false, true, 0.5 + pain / 200.0)
		elif Input.is_action_just_pressed("JUMP"):
			play_animation("jump 1 launch")
		elif Input.is_action_pressed("DOWN"):
			is_crouching = true
		elif Input.is_action_pressed("UP"):
			var end_cell: Vector2i = Game.main.level.end_
			var dist := distance_to_point(end_cell.x * 64.0, end_cell.y * 128.0)
			if dist < 32.0:
				Game.main.end_level()
			else:
				no_hit = true
				overlay_y_offset = -2.0
				is_side_stepping = true
		if is_crouching and Input.is_action_just_pressed("HOLD"):
			var t := collide("tile", rx, ry + 1.0) as GameObject
			if t != null and t.descendable_with(self, true):
				attach_to(t)
				play_animation("climbing down 1", false, false)
				is_grabbing = false
			else:
				var tr := collide("trap", rx, ry + 1.0) as GameObject
				if tr != null:
					if tr.vertical_attach:
						state = "attached"
						attach_to(tr)
						object_attach_point.y = tr.top
						play_animation("pole climbing down 1", false, false)
					elif tr.horizontal_attach:
						state = "attached"
						attach_to(tr)
						object_attach_point.y = tr.top
						play_animation("beam climbing down 1", false, false)
					elif tr.depth_attach:
						state = "attached"
						attach_to(tr)
						object_attach_point.y = tr.top
						play_animation("sidebeam climbing down 1", false, false)
	if Input.is_action_pressed("RIGHT"):
		if is_crouching and not is_balancing:
			vx = maxf(3.0, vx)
			if direction == 1:
				play_animation("rolling forward")
			else:
				play_animation("rolling backward")
		elif is_side_stepping and not is_balancing:
			set_direction(1)
			play_animation("side stepping 1")
		else:
			if vx < 2.0 or (not is_balancing and vx < 4.0):
				vx += 0.25
			set_direction(1)
	elif Input.is_action_pressed("LEFT"):
		if is_crouching and not is_balancing:
			vx = minf(-3.0, vx)
			if direction == -1:
				play_animation("rolling forward")
			else:
				play_animation("rolling backward")
		elif is_side_stepping and not is_balancing:
			set_direction(-1)
			play_animation("side stepping 1")
		else:
			if vx > -2.0 or (not is_balancing and vx > -4.0):
				vx -= 0.25
			set_direction(-1)
	if not is_grounded and Input.is_action_pressed("JUMP") and vy < 0.0:
		vy -= 0.15

func check_planted_controls() -> void:
	if Input.is_action_just_pressed("RIGHT") or Input.is_action_just_pressed("LEFT") or Input.is_action_just_pressed("JUMP") or consciousness <= 0.0:
		planted_on = null
		no_hit = true
		overlay_y_offset = -2.0

func check_fallen_controls() -> void:
	if is_grounded and pain < 100.0:
		fallen_time -= 1

func check_attached_controls() -> void:
	var tr := attached_to
	if tr != null and tr.is_trap() and tr.vertical_attach:
		if Input.is_action_pressed("UP"):
			play_animation("pole climbing 1", false, false)
		elif Input.is_action_pressed("DOWN"):
			vy = 2.0
		elif Input.is_action_just_pressed("JUMP"):
			attached_to = null
			vx = -direction * 2.0
			vy = -4.0
			set_direction(-direction)
		elif (Input.is_action_pressed("RIGHT") and direction > 0) or (Input.is_action_pressed("LEFT") and direction < 0):
			play_animation("pole switch", false, false)
	elif tr != null and tr.is_trap() and tr.horizontal_attach:
		if Input.is_action_pressed("UP"):
			play_animation("beam climbing 1", false, false)
		elif Input.is_action_pressed("DOWN"):
			attached_to = null
	elif tr != null and tr.is_trap() and tr.depth_attach:
		if Input.is_action_pressed("UP"):
			play_animation("sidebeam climbing 1", false, false)
		elif Input.is_action_pressed("DOWN"):
			anim_lock = false
			move_lock = false
			attached_to = null
			ry += 16.0
	elif Input.is_action_just_pressed("UP") or Input.is_action_just_pressed("JUMP"):
		if attached_to.climbable_with(self):
			play_animation("climbing 1")
	elif Input.is_action_just_pressed("DOWN"):
		attached_to = null

func check_collisions() -> void:
	super.check_collisions()
	var tr := torso.collide("trap", rx, ry + 1.0) as GameObject
	if tr != null and (not no_hit or tr.depth_attach):
		react_to_torso_collision(tr)
	else:
		planted_on = null
		tr = collide("trap", rx, ry + 1.0) as GameObject
		if tr != null:
			react_to_collision(tr)
		else:
			if fallen_time == 0.0 and not is_side_stepping:
				no_hit = false
				overlay_y_offset = 0.0
			var lp := collide("launchPad", rx, ry) as GameObject
			if lp != null:
				if lp.mx != 0.0:
					vx = lp.mx
				if lp.my != 0.0:
					anim_lock = false
					move_lock = false
					vy = lp.my
					ry += vy
					fallen_time = 0
					is_grounded = false
			elif not is_side_stepping:
				var pr := torso.collide("projectile", rx, ry) as GameObject
				if pr != null:
					vx = pr.vx / 2.0
					overlay_y_offset = -2.0
					no_hit = true
					play_sound("hitLanding", minf(absf(vx) / 8.0, 0.5))
					fallen_time = 30
					pr.rx -= pr.vx
					pr.vx = -vx / 2.0
					if pr.ry > torso.position.y:
						if pr.vx * direction < 0.0:
							play_animation("falling forward lowhit", false, false)
						else:
							play_animation("falling backward lowhit", false, false)
							apply_low_damage(absf(vx) * 100.0)
					else:
						if pr.ry > torso.top - 10.0:
							apply_high_damage(absf(vx) * 100.0)
						play_animation("standing", false, true)
						if pr.vx * direction < 0.0:
							play_animation("falling forward", false, false)
						else:
							play_animation("falling backward", false, false)

func check_grounded() -> void:
	is_balancing = false
	super.check_grounded()
	var tr := collide("trap", rx, ry + 1.0) as GameObject
	if tr != null and not no_hit:
		if pain > 100.0 or consciousness <= 0.0:
			no_hit = true
			fallen_time = 60
			overlay_y_offset = -2.0
		elif not is_grounded:
			is_grounded = true
			is_balancing = true
			return
	if current_anim == "jump 1 launch" and not is_grounded:
		play_animation("jump 1 up")
		ry += -4.0
		vy = -4.0

func check_recovering() -> void:
	is_recovering = false
	if current_anim in ["recovering", "writhing kneeling", "writhing kneeling still", "writhing standing",
			"writhing lying knees", "writhing lying back", "writhing lying left", "writhing lying right"]:
		is_recovering = true

func check_vertical_attachment() -> void:
	var tr := attached_to
	if ry < tr.ry:
		var above := tr.collide("trap", tr.rx, tr.top - 1.0) as GameObject
		if object_attach_point.y < tr.top and above != null:
			attach_to(above)
		elif object_attach_point.y - 36.0 < tr.top:
			if above == null and tr.collide("tile", tr.rx, tr.top - 1.0) == null \
					and current_anim.substr(0, 16) != "pole climbing up" and current_anim.substr(0, 18) != "pole climbing down":
				vy = 0.0
				object_attach_point.y = attached_to.top
				if current_anim == "pole climbing 3" or current_anim == "pole climbing 4":
					play_animation("pole climbing up 1", false, false)
				else:
					play_animation("pole climbing up 3", false, false)
	else:
		var below := tr.collide("trap", tr.rx, tr.bottom + 1.0) as GameObject
		if object_attach_point.y > tr.bottom and below != null:
			attach_to(below)
		elif object_attach_point.y + 49.0 > tr.bottom:
			if below == null:
				attached_to = null
				no_hit = true
				overlay_y_offset = -2.0

func react_to_torso_collision(go: GameObject) -> void:
	if go.is_trap() and attached_to == null:
		var dy := absf(vy - go.my)
		var dx := absf(vx - go.mx)
		if not is_side_stepping and (dy > 0.0 or dx == 0.0) and go.is_climbable() and (torso.bottom < go.top + 20.0 or go.my != 0.0):
			if planted_on != go and attached_to != go:
				apply_low_damage(dy * 100.0)
				play_sound("hitLanding", maxf(minf(dy / 4.0, 0.5), 0.1))
				plant(go)
		elif absf(go.mx) > 0.0:
			if torso.bottom < go.top + 20.0:
				if go.mx * direction > 0.0:
					play_animation("falling forward lowhit", false, false)
				else:
					play_animation("falling backward lowhit", false, false)
					apply_low_damage(dx * 100.0)
				if go.mx > 0.0:
					rx = go.right + rx - left
				else:
					rx = go.left - right + rx
				vx = go.mx / 2.0
				overlay_y_offset = -2.0
				no_hit = true
				play_sound("hitLanding", minf(dx / 8.0, 0.5))
				fallen_time = 30
			else:
				play_animation("standing", false, true)
				if go.mx * direction > 0.0:
					play_animation("falling forward", false, false)
					apply_high_damage(dx * 100.0)
				else:
					play_animation("falling backward", false, false)
					apply_high_damage(dx * 50.0)
				if go.mx > 0.0:
					rx = go.right + rx - left
				else:
					rx = go.left - right + rx
				vx = go.mx / 2.0
				play_sound("hitLanding", minf(dx / 8.0, 0.5))
				fallen_time = 60
		elif go.depth_attach:
			if is_side_stepping:
				if go.rx < rx:
					rx = go.right + rx - left
				else:
					rx = go.left - right + rx
			vy = 0.0
		else:
			overlay_y_offset = -2.0
			no_hit = true

func react_to_tile_collision(t: GameObject, dir: String) -> void:
	if state == "neutral":
		if dir == "below":
			if t.left >= right or t.right <= left:
				rx += direction
			if vy > 12.0:
				if vx > 1.0:
					vx = maxf(vx, 3.0)
				elif vx < -1.0:
					vx = minf(vx, -3.0)
				if collide("launchPad", rx, ry) == null:
					if vx * direction > 1.0:
						play_animation("rolling forward")
						Game.play_sound("step", absf(vy) / 16.0)
					elif vx * direction < -1.0:
						play_animation("rolling backward")
						Game.play_sound("step", absf(vy) / 16.0)
					else:
						is_crouching = true
						play_animation("hard fall")
						Game.play_sound("landing", absf(vy) / 4.0)
			else:
				play_animation("jump 1 land")
				Game.play_sound("step", absf(vy) / 8.0)
				Game.play_sound("step", absf(vy) / 16.0)
		elif dir == "right" or dir == "left" or dir == "above":
			if is_grabbing:
				if position.y < t.top and t.descendable_with(self):
					play_animation("hanging 5")
					play_sound("catch", maxf(minf(absf(vx) + vy, 0.5), 0.1))
					attach_to(t)
				elif t.clingable_with(self) and top - t.top < 32.0:
					attach_to(t)
					play_sound("catch", maxf(minf(absf(vx) + vy, 0.5), 0.1))
	elif state == "fallen":
		if dir == "below" or dir == "above":
			apply_high_damage(absf(vy) * 50.0)
		else:
			apply_high_damage(absf(vx) * 50.0)
	super.react_to_tile_collision(t, dir)

func react_to_collision(other: GameObject) -> void:
	if other.is_trap():
		if is_grabbing and other.vertical_attach and not is_grounded and not no_hit:
			if not other.is_climbable() or other.top < ry:
				attach_to(other)
		elif is_grabbing and other.horizontal_attach and not is_grounded and not no_hit:
			if other.top < ry:
				attach_to(other)
		elif is_grabbing and other.depth_attach and not is_grounded and not no_hit:
			if not other.is_climbable() or other.top < ry:
				attach_to(other)
		elif other.depth_attach:
			if other.top > bottom - 5.0 and vy < 6.0:
				ground(other)
			else:
				rx -= vx
		elif attached_to == null and (torso.bottom > other.top + 10.0 or not other.is_climbable()):
			no_hit = true
			overlay_y_offset = -2.0
		elif vy < 6.0 and current_anim.substr(0, 7) != "rolling":
			if other.top > bottom - 5.0 and other.is_climbable():
				ground(other)
			elif not no_hit and torso.bottom > other.top:
				rx -= vx
	super.react_to_collision(other)

func update_collision_box() -> void:
	collidable = true
	var rule: Array = CharacterTables.HITBOX_RULES.get(current_anim, CharacterTables.HITBOX_RULES["__default"])
	if rule[4] == false:
		collidable = false
	if rule[0] != -1:
		var ox: float = rule[2]
		if rule[5]:
			ox = 16.0 - 8.0 * direction     # writhing poses: origin depends on facing
		set_hitbox(rule[0], rule[1], ox, rule[3])

func update_state() -> void:
	if is_planted():
		state = "planted"
		return
	if fallen_time > 0.0:
		state = "fallen"
		return
	if attached_to != null:
		state = "attached"
		return
	if pain > 100.0 and is_grounded:
		state = "pained"
		return
	state = "neutral"

func update_animation() -> void:
	if state == "planted":
		update_planted_animation()
		return
	if not anim_lock:
		match state:
			"neutral": update_neutral_animation()
			"pained": update_pained_animation()
			"fallen": update_fallen_animation()
			"attached": update_attached_animation()

func update_neutral_animation() -> void:
	if not is_grounded:
		if vy < -1.0:
			play_animation("jump 1 up grabbing" if is_grabbing else "jump 1 up")
		elif vy < 1.0:
			play_animation("jump 1 mid grabbing" if is_grabbing else "jump 1 mid")
		elif is_grabbing:
			play_animation("jump 1 down grabbing")
		else:
			play_animation("jump 1 down")
	elif not anim_lock:
		if is_crouching and not is_balancing:
			if current_anim == "standing" or current_anim == "pained standing":
				play_animation("to crouch 1")
			else:
				play_animation("crouching")
			return
		if current_anim == "writhing kneeling" or current_anim.substr(0, 5) == "lying":
			play_animation("crouching")
		elif current_anim == "crouching" or current_anim == "hard fall":
			play_animation("from crouch 1")
		elif absf(vx) > 1.0:
			if is_balancing:
				play_animation("balancing walking", false, true, absf(vx) / 3.0)
			else:
				play_animation("running", false, true, absf(vx) / 4.0)
		elif is_balancing:
			play_animation("balancing")
		elif is_side_stepping:
			play_animation("side standing")
		elif pain > 25.0:
			play_animation("pained standing", false, true, pain / 100.0)
		elif current_anim != "crouching" and current_anim != "hard fall":
			play_animation("standing")

func update_planted_animation() -> void:
	if torso.cur_anim != "planted writhing":
		play_animation("planted")

func update_pained_animation() -> void:
	if pain > 200.0:
		play_animation("writhing kneeling still", false, true)
	elif pain > 150.0 or current_anim == "writhing kneeling":
		play_animation("writhing kneeling", false, true, minf(1.5, (pain - 75.0) / 100.0))
	else:
		play_animation("writhing standing", false, true, minf(1.5, (pain - 25.0) / 100.0))

func update_fallen_animation() -> void:
	if is_grounded:
		if pain > 100.0 and consciousness > 0.0:
			if current_anim.substr(0, 14) != "writhing lying":
				if current_anim.substr(0, 16) == "falling backward" or current_anim == "lying back":
					set_direction(-direction)
					play_animation("writhing lying back")
				else:
					play_animation("writhing lying knees")
		elif fallen_time > 0.0:
			if current_anim.substr(0, 5) != "lying":
				if vx * direction <= 0.0 and current_anim != "writhing lying knees":
					if current_anim.substr(0, 14) == "writhing lying":
						set_direction(-direction)
					play_animation("lying back")
				else:
					play_animation("lying front")
		elif current_anim == "lying front":
			play_animation("lying front rising 1")
		elif current_anim == "lying back":
			play_animation("lying back rising 1")
	else:
		var ratio := absf(vx) / absf(vy)     # may be inf/NaN when vy == 0, same as AS3
		if vx * direction > 0.0:
			if ratio > 5.0:
				play_animation("falling forward fast", false, false)
			elif ratio > 0.5:
				play_animation("falling forward medium", false, false)
			elif ratio > 0.1:
				play_animation("falling forward slow", false, false)
			else:
				play_animation("falling forward down", false, false)
		elif ratio > 5.0:
			play_animation("falling backward fast", false, false)
		elif ratio > 0.5:
			play_animation("falling backward medium", false, false)
		elif ratio > 0.1:
			play_animation("falling backward slow", false, false)
		else:
			play_animation("falling backward down", false, false)

func update_attached_animation() -> void:
	if attached_to != null and attached_to.is_trap():
		var tr := attached_to
		if tr.vertical_attach:
			if vy > 1.0:
				play_animation("pole sliding down", false, false)
			else:
				play_animation("pole clinging", false, false)
		elif not tr.horizontal_attach:
			if tr.depth_attach:
				play_animation("hanging", false, false)
	else:
		play_animation("hanging", false, false)

func update_balancing_animation() -> void:
	play_animation("balancing", false, true)

func play_animation(anim: String, reset: bool = false, keep_bottom: bool = true, rate: float = 1.0) -> void:
	var old_bottom := bottom
	var old_torso_bottom := torso.bottom
	if anim == CharacterTables.POLE_CLIMBING_6:
		anim_lock = true
		move_lock = true
		if object_attach_point != null:
			object_attach_point.y -= 22.0
	elif anim in CharacterTables.LOCK_ANIMS:
		anim_lock = true
		move_lock = true
	else:
		anim_lock = false
		move_lock = false
	super.play_animation(anim, reset, keep_bottom, rate)
	update_attach_point()
	if is_planted() and keep_bottom and old_torso_bottom != torso.bottom:
		ry += old_torso_bottom - torso.bottom
	elif not is_planted() and keep_bottom and old_bottom != bottom:
		ry += old_bottom - bottom

func is_planted() -> bool:
	return planted_on != null

func _last_digit() -> int:
	return int(current_anim.substr(current_anim.length() - 1))

## Called by the torso spritemap when a non-looping animation finishes / a loop wraps.
func animation_callback() -> void:
	var a := current_anim
	match a:
		"start standing":
			play_animation("standing", false, true)
		"jump 1 launch":
			anim_lock = false
			move_lock = false
			if is_grounded:
				ry -= 4.0
				vy = -5.0
		"from crouch 1":
			play_animation("from crouch 2")
		"falling forward lowhit", "falling backward lowhit", "jump 1 land", "recovering", "from crouch", "from crouch 2":
			anim_lock = false
			move_lock = false
		"sidebeam fall off 1", "sidebeam fall off 2", "sidebeam fall off 3":
			play_animation("sidebeam fall off %d" % (_last_digit() + 1))
		"sidebeam fall off 4":
			# (AS3 throws here if attached_to was cleared mid-fall, which would leave the locks set;
			# the port just skips the sideways nudge and still releases the locks.)
			if attached_to != null:
				if rx > attached_to.rx:
					rx = attached_to.right + (position.x - left)
					position.x = rx
				else:
					rx = attached_to.left - (right - position.x)
					position.x = rx
			anim_lock = false
			move_lock = false
			attached_to = null
			vx = -direction * 1.0
		"climbing 1", "climbing 2", "climbing 3", "climbing 4", "climbing 5", "climbing 6", "climbing 7":
			play_animation("climbing %d" % (_last_digit() + 1))
		"hanging 5":
			play_animation("climbing 6")
		"climbing 8":
			ground(attached_to)
			attached_to = null
			is_crouching = true
			play_animation("balancing")
		"climbing down 1", "climbing down 2", "climbing down 3", "climbing down 4", "climbing down 6", "climbing down 7":
			play_animation("climbing down %d" % (_last_digit() + 1))
		"climbing down 5":
			if attached_to == null or not attached_to.clingable_with(self, true):
				attached_to = null
				play_animation("neutral")     # (sic) no such animation in the original
			else:
				play_animation("climbing down 6")
		"climbing down 8":
			play_animation("hanging")
		"pole climbing 1", "pole climbing 2", "pole climbing 3", "pole climbing 4", "pole climbing 5":
			play_animation("pole climbing %d" % (_last_digit() + 1))
		"pole climbing 6":
			play_animation("pole clinging")
		"pole climbing up 1", "pole climbing up 2", "pole climbing up 3", "pole climbing up 4":
			play_animation("pole climbing up %d" % (_last_digit() + 1))
		"pole climbing up 5":
			play_animation("balancing")
			ground(attached_to)
			attached_to = null
		"pole climbing down 1", "pole climbing down 2", "pole climbing down 3", "pole climbing down 4":
			play_animation("pole climbing down %d" % (_last_digit() + 1))
		"beam climbing 1", "beam climbing 2", "beam climbing 3", "beam climbing 4", "beam climbing 5", \
		"beam climbing 6", "beam climbing 7", "beam climbing 8", "beam climbing 9":
			play_animation("beam climbing %d" % (_last_digit() + 1))
		"beam climbing 10":
			ground(attached_to)
			attached_to = null
			play_animation("balancing", false, true)
		"beam climbing down 1", "beam climbing down 2", "beam climbing down 3", "beam climbing down 4", \
		"beam climbing down 5", "beam climbing down 6", "beam climbing down 7", "beam climbing down 8", \
		"beam climbing down 9":
			play_animation("beam climbing down %d" % (_last_digit() + 1))
		"beam climbing down 10":
			play_animation("beam hanging")
		"pole climbing down 5":
			play_animation("pole clinging")
			attach_to(attached_to)
		"sidebeam climbing 1", "sidebeam climbing 2", "sidebeam climbing 3", "sidebeam climbing 4":
			play_animation("sidebeam climbing %d" % (_last_digit() + 1))
		"sidebeam climbing 5":
			play_animation("balancing")
			ground(attached_to)
			attached_to = null
		"sidebeam climbing down 1", "sidebeam climbing down 2", "sidebeam climbing down 3", "sidebeam climbing down 4":
			play_animation("sidebeam climbing down %d" % (_last_digit() + 1))
		"sidebeam climbing down 5":
			anim_lock = false
			move_lock = false
			play_animation("hanging")
		"side stepping 1":
			rx += direction * 5.0
			play_animation("side stepping 2")
		"side stepping 2":
			rx += direction * 4.0
			play_animation("side stepping 3")
		"side stepping 3":
			rx += direction * 4.0
			play_animation("side stepping 4")
		"side stepping 4":
			rx += direction * 5.0
			anim_lock = false
			move_lock = false
		"lying front rising 1":
			rx += -direction * 8.0
			play_animation("lying front rising 2")
		"lying front rising 2":
			rx += -direction * 10.0
			play_animation("lying front rising 3")
		"lying front rising 3":
			rx += -direction * 11.0
			play_animation("lying front rising 4")
		"lying front rising 4":
			rx += -direction * 11.0
			play_animation("crouching")
		"lying back rising 1":
			rx += -direction * 3.0
			play_animation("lying back rising 2")
		"lying back rising 2":
			rx += direction * 11.0
			play_animation("lying back rising 3")
		"lying back rising 3":
			play_animation("crouching")
		"pole switch":
			set_direction(-direction)
			play_animation("pole switched")
			attach_to(attached_to)
		"pole switched":
			play_animation("pole clinging")
		"to crouch 1":
			play_animation("to crouch 2")
		"rolling forward", "rolling backward", "to crouch", "to crouch 2":
			anim_lock = false
			move_lock = false
			is_crouching = true
			play_animation("crouching")
		"planted":
			anim_lock = false
			move_lock = false
			play_animation("planted writhing")
		"writhing kneeling still":
			horizontal_shake = 2.0
		"writhing lying knees-left", "writhing lying back-left":
			play_animation("writhing lying left", false, true, pain / 300.0)
			move_lock = false
			anim_lock = false
		"writhing lying left-back", "writhing lying right-back":
			play_animation("writhing lying back", false, true, pain / 300.0)
			move_lock = false
			anim_lock = false
		"writhing lying back-right", "writhing lying knees-right":
			play_animation("writhing lying right", false, true, pain / 300.0)
			move_lock = false
			anim_lock = false
		"writhing lying left-knees", "writhing lying right-knees":
			play_animation("writhing lying knees", false, true, pain / 300.0)
			move_lock = false
			anim_lock = false
		"writhing lying back":
			move_lock = false
			anim_lock = false
			if randf() < pain / 200.0:
				if randf() < 0.5:
					play_animation("writhing lying back-left", false, true, pain / 300.0)
				else:
					play_animation("writhing lying back-right", false, true, pain / 300.0)
		"writhing lying knees":
			move_lock = false
			anim_lock = false
			if randf() < pain / 200.0:
				if randf() < 0.5:
					play_animation("writhing lying knees-right", false, true, pain / 300.0)
				else:
					play_animation("writhing lying knees-left", false, true, pain / 300.0)
		"writhing lying left":
			move_lock = false
			anim_lock = false
			if randf() < pain / 200.0:
				if randf() < 0.1:
					play_animation("writhing lying left-knees", false, true, pain / 300.0)
				else:
					play_animation("writhing lying left-back", false, true, pain / 300.0)
		"writhing lying right":
			move_lock = false
			anim_lock = false
			if randf() < pain / 200.0:
				if randf() < 0.9:
					play_animation("writhing lying right-back", false, true, pain / 300.0)
				else:
					play_animation("writhing lying right-knees", false, true, pain / 300.0)
			# AS3 switch falls through to "hard fall" here
			anim_lock = false
			move_lock = false
		"hard fall":
			anim_lock = false
			move_lock = false

func apply_low_damage(amount: float) -> void:
	if gender == "male":
		Game.vertical_screen_shake = amount / 4.0
		var r := randf()
		var left_was_ok := left_damage < 100.0
		var right_was_ok := right_damage < 100.0
		left_damage = minf(100.0, left_damage + (0.5 + 0.5 * r) * amount / 50.0)
		right_damage = minf(100.0, right_damage + (0.5 + 0.5 * (1.0 - r)) * amount / 50.0)
		if left_damage == 100.0 and left_was_ok:
			target_pain += 100.0
			play_sound("crunch", 1.0)
		if right_damage == 100.0 and right_was_ok:
			target_pain += 100.0
			play_sound("crunch", 1.0)
		target_pain += amount * (1.0 + left_damage / 200.0 + right_damage / 200.0)
		pain += amount / 50.0
	else:
		Game.vertical_screen_shake = amount / 4.0
		var mid_was_ok := mid_damage < 100.0
		mid_damage = minf(100.0, mid_damage + amount / 100.0)
		if mid_damage == 100.0 and mid_was_ok:
			target_pain += 100.0
			play_sound("crunch", 0.5)
		target_pain += amount * (0.75 + mid_damage / 100.0)
		pain += amount / 50.0

func apply_high_damage(amount: float) -> void:
	if gender == "male":
		Game.vertical_screen_shake = amount / 2.0
		consciousness -= amount / 10.0
	else:
		Game.vertical_screen_shake = amount
		consciousness -= amount / 7.5

func ground(other: GameObject) -> void:
	super.ground(other)
	if other != null and other.is_trap():
		is_balancing = true
		no_hit = false
		if other.static_grounding:
			vx = 0.0
			rx = other.rx

func update_attach_point() -> void:
	if CharacterTables.ATTACH_POINTS.has(current_anim):
		var p: Array = CharacterTables.ATTACH_POINTS[current_anim]
		attach_point = Vector2(direction * p[0], p[1])
	else:
		attach_point = null

func attach_to(go: GameObject) -> void:
	attached_to = go
	vx = 0.0
	if go == null:
		return     # AS3: `null is Tile` / `is Trap` are false, so attachTo(null) only clears the fields
	if go.is_tile():
		if go.rx > rx:
			object_attach_point = Vector2(go.left, go.top)
			set_direction(1)
		else:
			object_attach_point = Vector2(go.right, go.top)
			set_direction(-1)
	elif go.is_trap():
		if go.vertical_attach:
			object_attach_point = Vector2(go.position.x - direction * go.hit_w / 2.0, position.y)
			no_hit = false
			play_animation("pole climbing")
			overlay_y_offset = 0.0
		elif go.horizontal_attach:
			object_attach_point = Vector2(maxf(minf(position.x, go.right), go.left), go.top)
			overlay_y_offset = 0.0
			no_hit = false
			play_animation("beam hanging")
		elif go.depth_attach:
			object_attach_point = Vector2(go.position.x - direction * go.hit_w / 2.0, go.top)
			no_hit = false
			play_animation("hanging")
			overlay_y_offset = 0.0

func check_sound() -> void:
	var cols := torso.columns
	var f := torso.cur_frame
	if f != previous_frame:
		previous_frame = f
		if f == cols + 3 or f == cols + 7:
			play_sound("step", absf(vx) / 8.0)
		elif f == cols * 11 + 4 or f == cols * 11 + 8:
			play_sound("step", absf(vx) / 24.0)
		elif f == 0:
			play_sound("friction", absf(vx) / 20.0)
		elif f == cols * 5 + 1:
			if is_grounded:
				play_sound("roll2", 0.1)
		elif f == cols * 5 + 3:
			if is_grounded:
				play_sound("roll1", 0.1)
		elif f == cols * 5 + 5:
			if is_grounded:
				play_sound("roll2", 0.1)

func update_layer() -> void:
	super.update_layer()
	layer -= int(1000 + overlay_y_offset * 100)

func knock_out_time() -> float:
	return -consciousness * 2.0

## Character.cx: while grabbing, collisions are probed one pixel further in the facing direction.
func get_cx() -> float:
	if is_grabbing:
		return direction
	return 0.0
