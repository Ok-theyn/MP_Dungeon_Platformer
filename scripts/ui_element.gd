class_name UIElement
extends FPEntity
## ui/UIElement.as: screen-space entity (no camera scroll) on layer -100000.
## Lives in the HUD FPWorld, which sits on a CanvasLayer.

func _init(px: float = 0.0, py: float = 0.0) -> void:
	type = "ui"
	collidable = false
	layer = -100000
	position = Vector2(px, py)
