class_name BgObject
extends FPEntity
## BackgroundObject: starts, ends, torches, totems, ...

static func create(def_key: String, p_tx: int, p_ty: int) -> BgObject:
	var d: Dictionary = GameData.ELEMENTS[def_key]
	var o := BgObject.new()
	o.collidable = false
	o.position = Vector2(roundf(p_tx * 64.0), roundf(p_ty * 128.0) + float(d.get("elev", 0)))   # BackgroundObject.updatePosition
	o.layer = p_tx + p_ty + 1000
	o.setup_sprite(d["img"], d["fw"], d["fh"], Vector2(-d["fw"] / 2.0, -d["fh"] / 2.0))
	o.load_anims(d["cls"])
	o.play_anim("neutral", true)
	return o
