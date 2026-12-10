class_name MenuFont
## FlashPunk's Text default: size 16. The embedded pixel font is not part of the archive, so an optional
## TTF at res://assets/fonts/04B_03__.TTF is used when present, otherwise Godot's default font.

const SIZE := 16
const PATH := "res://assets/fonts/04B_03__.TTF"

static var _font: Font

static func get_font() -> Font:
	if _font == null:
		if ResourceLoader.exists(PATH):
			_font = load(PATH)
		else:
			_font = ThemeDB.fallback_font
	return _font
