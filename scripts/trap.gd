class_name Trap
extends GameObject

var def_name := ""
var triggered_object: Node = null   # set by Level for pressure plates
var delay := 0.0

## Trap constructor + TileHolder.trap setter (position = cell + _placementHeight).
func setup_trap(def_key: String, p_tx: int, p_ty: int) -> void:
	var d: Dictionary = GameData.TRAPS[def_key]
	def_name = def_key
	type = d.get("type", "trap")
	for f in d.get("flags", []):
		set(f, true)
	tx = p_tx
	ty = p_ty
	rx = p_tx * 64.0
	ry = p_ty * 128.0 + d["place"]
	setup_sprite(d["img"], d["fw"], d["fh"], d["off"])
	var h: Array = d["hit"]
	set_hitbox(h[0], h[1], h[2], h[3])
	if d.has("cls"):
		load_anims(d["cls"])
	layer_fixed = d.get("layer_fixed", -1)
	layer_adj = int(d.get("layer_adj", 0))
	init_trap()
	update_position()

## Subclasses create overlays, bind callbacks and play their first animation here.
func init_trap() -> void:
	update_collision_box()

func check_trigger() -> bool:
	return collide("character", position.x, position.y) != null

func trigger() -> void:
	pass

var layer_fixed := -1
var layer_adj := 0

func is_trap() -> bool:
	return true

func update_layer() -> void:
	if layer_fixed >= 0:
		layer = layer_fixed
	else:
		layer = tx + ty - 1020 + layer_adj

func fp_update() -> void:
	super.fp_update()
	mx = 0.0
	my = 0.0

func is_climbable() -> bool:
	return collide("trap", position.x, position.y - 1.0) == null
