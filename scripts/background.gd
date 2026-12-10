class_name Background
extends FPEntity
## MapBackground: a 64x128 Tilemap drawn behind everything, at (-32, -74).

var tex: Texture2D
var cells: Dictionary = {}   # Vector2i -> tile index

func _init() -> void:
	collidable = false
	position = Vector2(-32, -74)
	layer = 100000

func setup(tileset: String) -> void:
	tex = Game.tex(GameData.BACKGROUND_IMAGES[tileset])

func _draw() -> void:
	if tex == null:
		return
	var cols := tex.get_width() / 64
	for c: Vector2i in cells:
		var idx: int = cells[c]
		var src := Rect2((idx % cols) * 64, (idx / cols) * 128, 64, 128)
		draw_texture_rect_region(tex, Rect2(c.x * 64, c.y * 128, 64, 128), src)
