class_name DebugHud
extends CanvasLayer
## Port-only developer overlay (key 6 / F3): live player stats for testing and balancing.

var label: Label
var panel: ColorRect

func _init() -> void:
	layer = 60                       # above the blur layer so the text stays readable
	visible = false
	panel = ColorRect.new()
	panel.color = Color(0, 0, 0, 0.65)
	panel.position = Vector2(4, 4)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	label = Label.new()
	label.position = Vector2(10, 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Menlo", "DejaVu Sans Mono", "Liberation Mono", "monospace"])
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.85))
	add_child(label)

static func _name_of(o: Object) -> String:
	if o == null:
		return "-"
	if "def_name" in o:
		return o.def_name
	return o.get_class()

func update_hud(p: Character, level_name: String) -> void:
	var flags: Array[String] = []
	if p.is_grounded: flags.append("grounded")
	if p.is_balancing: flags.append("balancing")
	if p.is_crouching: flags.append("crouching")
	if p.is_grabbing: flags.append("grabbing")
	if p.is_side_stepping: flags.append("sidestep")
	if p.is_recovering: flags.append("recovering")
	if p.anim_lock: flags.append("anim_lock")
	if p.move_lock: flags.append("move_lock")
	if p.no_hit: flags.append("no_hit")
	var lines: Array[String] = []
	lines.append("FPS %d   level %s   %s" % [Engine.get_frames_per_second(), level_name, p.gender])
	lines.append("state    %s" % p.state)
	lines.append("anim     %s  (frame %d)" % [p.current_anim, p.torso.cur_frame])
	lines.append("pain     %.1f  (target %.1f)" % [p.pain, p.target_pain])
	lines.append("conscious %.1f" % p.consciousness)
	if p.gender == "male":
		lines.append("damage   left %.1f   right %.1f" % [p.left_damage, p.right_damage])
	else:
		lines.append("damage   mid %.1f" % p.mid_damage)
	lines.append("pos      rx %.1f  ry %.1f   tile (%d, %d)" % [p.rx, p.ry, p.tx, p.ty])
	lines.append("vel      vx %.2f  vy %.2f   dir %+d" % [p.vx, p.vy, int(p.direction)])
	lines.append("fallen   %d   overlayY %.0f" % [int(p.fallen_time), p.overlay_y_offset])
	lines.append("attached %s" % _name_of(p.attached_to))
	lines.append("planted  %s" % _name_of(p.planted_on))
	lines.append("hitbox   %dx%d  origin (%d, %d)  collidable %s" % [p.hit_w, p.hit_h, p.hit_ox, p.hit_oy, str(p.collidable)])
	lines.append("shake    screen %.1f   body v %.1f h %.1f" % [Game.vertical_screen_shake, p.vertical_shake, p.horizontal_shake])
	lines.append("flags    %s" % (", ".join(flags) if not flags.is_empty() else "-"))
	label.text = "\n".join(lines)
	panel.size = label.get_minimum_size() + Vector2(12, 8)
