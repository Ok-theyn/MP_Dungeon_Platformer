class_name MenuText
extends FPEntity
## A plain white text entity (BindKeyScreen's "Press key"), centred inside `width`.

var text := ""
var width := 800

func _init(p_text: String = "", px: float = 0.0, py: float = 0.0, p_width: int = 800) -> void:
	type = "text"
	collidable = false
	keep_alive = true
	position = Vector2(px, py)
	text = p_text
	width = p_width

func _draw() -> void:
	var f := MenuFont.get_font()
	draw_string(f, Vector2(0, f.get_ascent(MenuFont.SIZE)), text, HORIZONTAL_ALIGNMENT_CENTER, width,
		MenuFont.SIZE, Color.WHITE)
