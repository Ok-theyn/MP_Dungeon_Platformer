class_name TileFactory
## Stand-in for ClassList + Map.fromXml's tile construction.

static func make(def_key: String, p_tx: int, p_ty: int, def: Dictionary = {}) -> Tile:
	var t: Tile
	match def_key:
		"tiles/dropTile": t = DropTile.new()
		"tiles/hidingTile": t = HidingTile.new()
		"tiles/metalElevator": t = MetalElevatorTile.new()
		"tiles/thickDoor": t = ThickDoor.new()
		_: t = Tile.new()
	t.setup_tile(def_key, p_tx, p_ty)
	# Map.fromXml attribute handling
	if t is HidingTile and def.has("initialdelay"):
		(t as HidingTile).delay = float(def["initialdelay"])
	var off := float(def.get("offsety", "0"))
	if absf(off) > 0.0:
		t.position.y += off                  # tile.y += offsety (rx/ry untouched)
	if t is Door and def.has("delay"):
		(t as Door).delay_per_opening = float(def["delay"])
	return t
