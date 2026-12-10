class_name PainHaze
extends UIElement
## ui/PainHaze.as: a red elliptical glow that rises from the bottom of the screen with pain.
## The original bakes a 1200x600 radial gradient (centre (400,300), radii 600x300) into the top
## 800x300 of a bitmap, alpha 1 at the centre -> 0 at the edge. The shader evaluates the same
## gradient per pixel. The entity's y = max(300, 600 - pain).

const SHADER := """
shader_type canvas_item;
void fragment() {
	vec2 p = UV * vec2(800.0, 300.0);
	float r = length(vec2((p.x - 400.0) / 600.0, (p.y - 300.0) / 300.0));
	COLOR = vec4(1.0, 0.0, 0.0, clamp(1.0 - r, 0.0, 1.0));
}
"""

func _init(px: float = 0.0, py: float = 0.0) -> void:
	super(px, py)
	var r := ColorRect.new()
	r.size = Vector2(800, 300)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	r.material = mat
	add_child(r)

func fp_update() -> void:
	position.y = maxf(300.0, 600.0 - Game.player.pain)
