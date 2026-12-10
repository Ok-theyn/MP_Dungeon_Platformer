class_name BlackoutHaze
extends UIElement
## ui/BlackoutHaze.as: vignette that closes in as consciousness drops. With
## c = clamp(1 - consciousness/100, 0, 1) the radial gradient (centre (400,300), radii 400x300)
## goes from alpha c^4 at the centre to c at the edge. Like the original it is only
## refreshed when consciousness has moved by more than 5 since the last refresh.

const SHADER := """
shader_type canvas_item;
uniform float c = 0.0;
void fragment() {
	float r = length((UV - vec2(0.5)) * 2.0);
	COLOR = vec4(0.0, 0.0, 0.0, mix(pow(c, 4.0), c, clamp(r, 0.0, 1.0)));
}
"""

var previous_consciousness := 100.0
var _mat: ShaderMaterial

func _init(px: float = 0.0, py: float = 0.0) -> void:
	super(px, py)
	var r := ColorRect.new()
	r.size = Vector2(800, 600)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	r.material = _mat
	add_child(r)
	_refresh()

func _refresh() -> void:
	var cons: float = Game.player.consciousness / 100.0 if Game.player else 1.0
	_mat.set_shader_parameter("c", clampf(1.0 - cons, 0.0, 1.0))

func fp_update() -> void:
	if absf(previous_consciousness - Game.player.consciousness) > 5.0:
		_refresh()
		previous_consciousness = Game.player.consciousness
