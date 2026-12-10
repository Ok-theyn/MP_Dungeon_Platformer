class_name GameButton
extends FPEntity
## ui/GameButtons/GameButton.as: text button (grey, white when selected), centred on its position.

const GREY := Color(0.6666667, 0.6666667, 0.6666667)   # 0xAAAAAA
var selected := false
var text := "":
	set(v):
		text = v
		_relayout()
var callback := Callable()

func _init(p_text: String = "", px: float = 0.0, py: float = 0.0, p_callback: Callable = Callable()) -> void:
	type = "button"
	collidable = true
	keep_alive = true       # screens are removed and re-added when navigating back
	position = Vector2(px, py)
	callback = p_callback
	text = p_text

func _relayout() -> void:
	var f := MenuFont.get_font()
	var sz := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, MenuFont.SIZE)
	var h := f.get_height(MenuFont.SIZE)
	set_hitbox(sz.x, h, sz.x / 2.0, h / 2.0)       # centerOrigin hitbox
	queue_redraw()

func select() -> void:
	selected = true
	queue_redraw()

func deselect() -> void:
	selected = false
	queue_redraw()

func pressed() -> void:
	if callback.is_valid():
		callback.call(self)

func _draw() -> void:
	var f := MenuFont.get_font()
	var asc := f.get_ascent(MenuFont.SIZE)
	draw_string(f, Vector2(-hit_ox, -hit_oy + asc), text, HORIZONTAL_ALIGNMENT_LEFT, -1, MenuFont.SIZE,
		Color.WHITE if selected else GREY)
