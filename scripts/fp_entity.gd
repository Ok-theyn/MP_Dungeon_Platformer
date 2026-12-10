class_name FPEntity
extends Node2D
## Minimal FlashPunk Entity: hitbox with origin, layer, Spritemap-style animation.
## position == FlashPunk x,y. FlashPunk draws HIGHER layer values first (behind),
## so z_index = -layer.

var type := ""
var collidable := true
var active := true
var keep_alive := false   # entities that are removed and re-added (player + overlays) must not be freed
var fp_world: FPWorld = null

var hit_w := 0.0
var hit_h := 0.0
var hit_ox := 0.0
var hit_oy := 0.0

var layer: int = 0:
	set(v):
		layer = v
		if v <= -50000:
			z_index = clampi(-v - 100000, -4096, 4096)   # UI layers: -100000 -> 0, -100010 -> 10, ...
		else:
			z_index = clampi(-v, -4096, 4096)

var left: float:
	get: return position.x - hit_ox
var right: float:
	get: return position.x - hit_ox + hit_w
var top: float:
	get: return position.y - hit_oy
var bottom: float:
	get: return position.y - hit_oy + hit_h

# --- Spritemap state ---
var sprite: Sprite2D
var frame_w := 0
var frame_h := 0
var columns := 1
var frame_count := 1
var cur_frame := 0
var anims: Dictionary = {}
var cur_anim := ""
var anim_index := 0
var anim_timer := 0.0
var anim_complete := true
var anim_rate := 1.0
var anim_callback := Callable()
var flipped := false:
	set(v):
		flipped = v
		if sprite:
			sprite.flip_h = v

## Math.round() as in AS3 (halves round toward +infinity).
static func fp_round(v: float) -> float:
	return floorf(v + 0.5)

func set_hitbox(w: float, h: float, ox: float = 0.0, oy: float = 0.0) -> void:
	hit_w = w; hit_h = h; hit_ox = ox; hit_oy = oy

## `top_left` = where the frame's top-left lands relative to the entity (graphic offset - origin).
func setup_sprite(tex_name: String, fw: int, fh: int, top_left: Vector2) -> void:
	var t := Game.tex(tex_name)
	sprite = Sprite2D.new()
	sprite.texture = t
	sprite.centered = false
	sprite.region_enabled = true
	sprite.offset = top_left
	sprite.flip_h = flipped
	frame_w = fw; frame_h = fh
	columns = maxi(1, t.get_width() / fw)
	frame_count = columns * maxi(1, t.get_height() / fh)
	add_child(sprite)
	set_frame(0)

func set_frame(f: int) -> void:
	cur_frame = f
	if sprite == null:
		return
	sprite.region_rect = Rect2((f % columns) * frame_w, (f / columns) * frame_h, frame_w, frame_h)

func load_anims(class_key: String) -> void:
	anims = {}
	var src: Dictionary = Game.anims.get(class_key, {})
	for n in src:
		var fr: Array = []
		for v in src[n]["frames"]:
			fr.append(posmod(int(v), frame_count))   # Spritemap.add wraps frames
		anims[n] = {"frames": fr, "rate": src[n]["rate"], "loop": src[n]["loop"]}

## Spritemap.play(name, reset)
func play_anim(n: String, reset: bool = false) -> void:
	if not reset and cur_anim == n:
		return
	anim_index = 0
	anim_timer = 0.0
	if not anims.has(n):
		cur_anim = ""          # Spritemap.play(unknown): _anim = null -> currentAnim == ""
		anim_complete = true
		set_frame(0)
		return
	cur_anim = n
	anim_complete = false
	set_frame(anims[n]["frames"][0])

## Spritemap.update() with FP.timeInFrames == true (rate = frames advanced per tick).
## Callbacks may call play_anim(), so the current animation is always looked up live.
func tick_anim() -> void:
	if not anims.has(cur_anim) or anim_complete:
		return
	anim_timer += float(anims[cur_anim]["rate"]) * anim_rate
	if anim_timer < 1.0:
		return
	while anim_timer >= 1.0:
		anim_timer -= 1.0
		anim_index += 1
		var a: Dictionary = anims[cur_anim]
		if anim_index == a["frames"].size():
			if a["loop"]:
				anim_index = 0
				if anim_callback.is_valid():
					anim_callback.call()
			else:
				anim_index = a["frames"].size() - 1
				anim_complete = true
				if anim_callback.is_valid():
					anim_callback.call()
				break
	if anims.has(cur_anim):
		set_frame(anims[cur_anim]["frames"][anim_index])

# --- FlashPunk Entity API ---
func collide(t: String, px: float, py: float) -> FPEntity:
	return fp_world.collide_entity(self, t, px, py)

func collide_into(t: String, px: float, py: float, out: Array) -> void:
	fp_world.collide_entity_into(self, t, px, py, out)

func distance_to_point(px: float, py: float) -> float:
	return Vector2(position.x - px, position.y - py).length()

## world.remove(this) that is safe to call more than once (FlashPunk queues removals, so a second
## call in the same tick was harmless there; here the first call already clears fp_world).
func remove_self() -> void:
	if fp_world != null:
		fp_world.remove(self)

func fp_update() -> void:
	pass

func added() -> void:
	pass

func removed() -> void:
	pass
