class_name BlurEffect
extends CanvasLayer
## Main.render(): when blurEffectOn and pain > 50 the whole frame gets BlurFilter(pain/25).
## Approximated with a 7x7 box blur of that width (Flash quality 1 is also a box blur).
## Off by default; key 1 toggles it, like the original.

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float amount = 0.0;
void fragment() {
	vec2 px = amount * SCREEN_PIXEL_SIZE / 6.0;
	vec4 c = vec4(0.0);
	for (int i = -3; i <= 3; i++) {
		for (int j = -3; j <= 3; j++) {
			c += texture(screen_tex, SCREEN_UV + vec2(float(i), float(j)) * px);
		}
	}
	COLOR = c / 49.0;
}
"""

var enabled := false
var _mat: ShaderMaterial
var _rect: ColorRect

func _init() -> void:
	layer = 50
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_rect.material = _mat
	add_child(_rect)
	_rect.visible = false

func update_effect(pain: float) -> void:
	var on := enabled and pain > 50.0
	_rect.visible = on
	if on:
		_mat.set_shader_parameter("amount", pain / 25.0)
