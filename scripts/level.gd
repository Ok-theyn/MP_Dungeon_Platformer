class_name Level
extends RefCounted
## Port of Map.fromXml + Map.addToWorld / removeFromWorld / addMobile.

var w := 0
var h := 0
var start := Vector2i.ZERO
var end_ := Vector2i.ZERO
var next_map := ""
var tiles: Dictionary = {}          # Vector2i -> Tile
var traps: Dictionary = {}          # Vector2i -> Trap
var cell_entities: Array = []       # tiles/traps in TileHolder order (x outer, y inner)
var mobiles: Array = []
var background: Background
var bg_objects: Array[BgObject] = []
var _world: FPWorld

static func from_file(path: String) -> Level:
	var d := LevelLoader.load_file(path)
	var lv := Level.new()
	lv.w = d["w"]; lv.h = d["h"]
	lv.next_map = d["nextmap"]
	var defs: Dictionary = d["defs"]
	var map: String = d["map"]
	var triggered := {}
	var triggers := {}
	var extra: Array[BgObject] = []

	for x in lv.w:
		for y in lv.h:
			var ch := map[x + y * lv.w]
			if not defs.has(ch):
				continue
			var def: Dictionary = defs[ch]
			var name: String = def["name"]
			match def["type"]:
				"tile":
					var t := TileFactory.make(name, x, y, def)
					lv.tiles[Vector2i(x, y)] = t
					lv.cell_entities.append(t)
					if def.has("triggered"):
						triggered[def["triggered"]] = t
				"trap":
					var tr := TrapFactory.make(name, x, y)
					lv.traps[Vector2i(x, y)] = tr
					lv.cell_entities.append(tr)
					if def.has("triggers"):
						triggers[def["triggers"]] = tr
					if def.has("triggered"):
						triggered[def["triggered"]] = tr
				"start":
					lv.start = Vector2i(x, y)
					extra.append(BgObject.create(name, x, y))
				"end":
					lv.end_ = Vector2i(x, y)
					extra.append(BgObject.create(name, x, y))
	for id in triggers:
		if triggered.has(id):
			triggers[id].triggered_object = triggered[id]

	var bg := Background.new()
	bg.setup(d["bg_tileset"])
	var bdefs: Dictionary = d["bg_defs"]
	var bmap: String = d["bg_map"]
	for x in lv.w:
		for y in lv.h:
			var ch := bmap[x + y * lv.w]
			if not bdefs.has(ch):
				continue
			bg.cells[Vector2i(x, y)] = int(bdefs[ch]["value"])
			var el: String = bdefs[ch].get("elementName", "")
			if el != "":
				lv.bg_objects.append(BgObject.create(el, x, y))
	lv.bg_objects.append_array(extra)
	lv.background = bg
	return lv

## Map.addMobile: place a mobile at (px, py) and register it with the map.
func add_mobile(m: GameObject, px: float, py: float) -> void:
	mobiles.append(m)
	m.rx = px
	m.ry = py
	m.update_position()
	if _world:
		_world.add(m)

func add_to_world(world: FPWorld) -> void:
	remove_from_world()
	_world = world
	for e in cell_entities:
		world.add(e)
	for m in mobiles:
		world.add(m)
	world.add(background)
	for o in bg_objects:
		world.add(o)

func remove_from_world() -> void:
	if _world == null:
		return
	for e in cell_entities:
		_world.remove(e)
	for m in mobiles:
		_world.remove(m)
	_world.remove(background)
	for o in bg_objects:
		_world.remove(o)
	_world = null

func get_tile(x: int, y: int) -> Tile:
	return tiles.get(Vector2i(x, y))
