class_name Tile
extends GameObject

var def_name := ""
var enterable := false
var settled := true

## Tile constructor (+ the per-class graphics/animation setup done by initGraphics).
func setup_tile(def_key: String, p_tx: int, p_ty: int) -> void:
	def_name = def_key
	tx = p_tx
	ty = p_ty
	type = "tile"
	mobile = false
	var d: Dictionary = GameData.TILES[def_key]
	setup_sprite(d["img"], d["fw"], d["fh"], d["off"])
	var h: Array = d.get("hit", GameData.DEFAULT_TILE_HIT)
	set_hitbox(h[0], h[1], h[2], h[3])
	if d.has("cls"):
		load_anims(d["cls"])
	rx = tx * 64.0
	ry = ty * 128.0
	enterable = def_key in ["tiles/redStoneTile", "tiles/clayTile", "tiles/halfThickStoneTile", "tiles/halfThickClayTile", "tiles/sideLog"]
	init_tile()
	update_position()
	update_layer()
	update_collision_box()

## Subclasses start their first animation / bind their callback here.
func init_tile() -> void:
	pass

## Tile.updatePosition: settled tiles snap to their grid cell.
func update_position() -> void:
	if settled:
		rx = tx * 64.0
		ry = ty * 128.0
	super.update_position()

func is_tile() -> bool:
	return true

func update_layer() -> void:
	layer = tx + ty + 1000

## NOTE: Map.fromXml applies `offsety` to position.y only (TileFactory); static tiles never call update_position() again.

func clingable_with(other: GameObject, from_collision: bool = false) -> bool:
	var d: float = other.direction
	if from_collision:
		d = 1.0 if other.rx - rx < 0.0 else -1.0
	elif d * (other.rx - rx) > 0.0:
		return false
	if d > 0.0 and (fp_world.collide_rect("tile", left - 2, top, 1, 96) != null or fp_world.collide_rect("trap", left - 2, top, 1, 96) != null):
		return false
	if d < 0.0 and (fp_world.collide_rect("tile", right + 1, top, 1, 96) != null or fp_world.collide_rect("trap", right + 1, top, 1, 96) != null):
		return false
	return is_clingable()

func descendable_with(other: GameObject, from_collision: bool = false) -> bool:
	var d: float = other.direction
	if from_collision:
		d = 1.0 if other.rx - rx < 0.0 else -1.0
	if d > 0.0 and (fp_world.collide_rect("tile", left - 2, top, 1, 48) != null or fp_world.collide_rect("trap", left - 2, top, 1, 48) != null or fp_world.collide_point("tile", left, top - 2) != null):
		return false
	if d < 0.0 and (fp_world.collide_rect("tile", right + 1, top, 1, 48) != null or fp_world.collide_rect("trap", right + 1, top, 1, 48) != null or fp_world.collide_point("tile", right - 1, top - 2) != null):
		return false
	return is_descendable()

func climbable_with(other: GameObject, from_collision: bool = false) -> bool:
	var d: float = other.direction
	if from_collision:
		d = 1.0 if other.rx - rx < 0.0 else -1.0
	if d > 0.0 and fp_world.collide_rect("tile", left + 1, top - 96, 1, 95) != null:
		return false
	if d < 0.0 and fp_world.collide_rect("tile", right - 2, top - 96, 1, 95) != null:
		return false
	return true

func collidable_below_with(other: GameObject, from_collision: bool = false) -> bool:
	var d: float = other.direction
	if from_collision:
		d = 1.0 if other.rx - rx < 0.0 else -1.0
	if d > 0.0 and fp_world.collide_rect("tile", left + 1, bottom + 1, 1, 1) != null:
		return false
	if d < 0.0 and fp_world.collide_rect("tile", right - 2, bottom + 1, 1, 1) != null:
		return false
	return true

func is_clingable() -> bool:
	return fp_world.collide_rect("tile", left + 1, top - 2, 2, 1) == null

func is_climbable() -> bool:
	return collide("tile", position.x, position.y - 63.0) == null
