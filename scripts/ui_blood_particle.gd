class_name UIBloodParticle
extends UIParticle
## ui/UIBloodParticle.as. The 16x16 sheet is 8 columns; frame (round(vx)+3) + (round(vy)+3) * columns
## picks the streak direction. Removed once it falls below y = 900.

func _init(px: float = 0.0, py: float = 0.0, vx_: float = 0.0, vy_: float = 0.0) -> void:
	super(px, py, vx_, vy_)
	layer = -100020
	setup_sprite("uiBloodParticle", 16, 16, Vector2(-8, -8))   # centerOrigin()

func fp_update() -> void:
	if not step():
		return
	var cx := clampf(fp_round(pvx), -3.0, 3.0)
	var cy := clampf(fp_round(pvy), -3.0, 3.0)
	set_frame(int(cx + 3.0) + int(cy + 3.0) * columns)
	if position.y > 900.0:
		remove_self()
