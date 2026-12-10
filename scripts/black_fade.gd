class_name BlackFade
extends UIElement
## ui/BlackFade.as: full-screen black overlay, alpha moves 0.01 per tick.
## Starts fully black and fades out once the level starts.

var alpha := 1.0
var fading_in := false
var _rect: ColorRect

func _init() -> void:
	layer = 100
	_rect = ColorRect.new()
	_rect.color = Color(0, 0, 0, 1)
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)

func fade_in() -> void:
	fading_in = true

func fade_out() -> void:
	fading_in = false

func fp_update() -> void:
	if fading_in:
		alpha = minf(1.0, alpha + 0.01)
	else:
		alpha = maxf(0.0, alpha - 0.01)
	_rect.color.a = alpha
