class_name UIPainParticle
extends UIParticle
## ui/UIPainParticle.as: a small spark that drifts away from a body-part icon, spinning and fading over
## 60 ticks. The original never spawns these (PartUI.emmitPain is dead code); the port wires it up behind
## a toggle (key 5).

var spin := 0.0          # degrees per tick (FlashPunk angle: positive = counter-clockwise)

func _init(px: float = 0.0, py: float = 0.0, vx_: float = 0.0, vy_: float = 0.0, p_scale: float = 1.0) -> void:
	super(px, py, vx_, vy_)
	gravity = 0.0
	vertical_multiplier = 0.95
	horizontal_multiplier = 0.95
	lifespan = 60.0
	spin = randf() * 8.0 - 4.0
	layer = -100020
	setup_sprite("uiPainParticle", 32, 32, Vector2(-16, -16))   # centerOO
	sprite.scale = Vector2(p_scale, p_scale)                      # Image.scale = part scale / 2

func fp_update() -> void:
	if not step():
		return
	sprite.modulate.a = lifespan / 60.0
	if spin != 0.0:
		sprite.rotation_degrees -= spin        # Godot rotates clockwise, FlashPunk counter-clockwise
