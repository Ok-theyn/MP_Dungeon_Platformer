class_name ObjectOverlay
extends FPEntity
## A body-part sprite layer that follows a GameObject (ObjectOverlay.as + subclasses).
## The per-animation draw order comes from data/overlay_layers.json (generated from the
## updateLayer() switch of each overlay class).

var parent_obj: GameObject
var layer_class := ""

func _init(p_parent: GameObject, p_layer_class: String, tex_name: String, p_type: String = "overlay",
		fw: int = 160, fh: int = 160, anim_class: String = "Character") -> void:
	parent_obj = p_parent
	layer_class = p_layer_class
	type = p_type
	collidable = false
	setup_sprite(tex_name, fw, fh, Vector2(-fw / 2.0, -fh / 2.0))   # centerOO
	load_anims(anim_class)

func subordinate_update() -> void:
	position.x = parent_obj.position.x
	position.y = parent_obj.position.y + parent_obj.overlay_y_offset
	update_layer()

func play_overlay(anim: String, reset: bool, rate: float) -> void:
	anim_rate = rate
	play_anim(anim, reset)
	update_layer()

func update_layer() -> void:
	if layer_class == "HammerTrapOverlay":
		layer = parent_obj.tx + parent_obj.ty - 1040     # HammerTrapOverlay.updateLayer
		return
	var t: Dictionary = Game.overlay_layers[layer_class]
	var off: int = int(t["anims"].get(cur_anim, t["default"]))
	layer = parent_obj.layer + off
