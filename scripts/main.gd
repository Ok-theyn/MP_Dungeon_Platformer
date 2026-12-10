extends Node2D
## Port of Main (menu <-> game switching, camera, dev keys) + GameplayWorld (level flow).
##
## Keys: ESC back to the menu.  1 toggle blur   2 toggle pain haze   3/4 mute sfx/music
##       5 toggle pain particles (port-only)   6 / F3 toggle debug HUD (port-only)
##       P restart (same character)
##       M/K clear / set pain   N/L restore / drain consciousness   ] next level (port-only)

const LEVEL_PATH := "res://assets/levels/%s.xml"

var menu: MenuWorld
var in_game := false
var world: FPWorld
var level: Level
var player: Character
var fade: BlackFade
var hud_layer: CanvasLayer          # screen-space UI (the original's UIElements, scrollX/Y = 0)
var hud: FPWorld
var pain_haze: PainHaze
var blur: BlurEffect
var debug_hud: DebugHud
var current_level := ""
var last_gender := "male"
var cam := Vector2.ZERO
var _shake_sign := 1.0
var _shake_counter := 0
var _end_timer := -1

func _ready() -> void:
	process_priority = 10   # after FPWorld, so the camera follows the already-updated player
	Game.main = self
	blur = BlurEffect.new()
	add_child(blur)
	debug_hud = DebugHud.new()
	add_child(debug_hud)
	show_menu()

# --- world switching (FP.world = ...) ----------------------------------------------------------
func show_menu() -> void:
	_teardown_game()
	if menu:
		remove_child(menu)
		menu.queue_free()
	menu = MenuWorld.new()
	add_child(menu)

func start_game(gender: String) -> void:
	if menu:
		remove_child(menu)
		menu.queue_free()
		menu = null
	new_game(gender)

func _teardown_game() -> void:
	for n in [world, hud_layer]:
		if n:
			remove_child(n)
			n.queue_free()
	world = null
	hud_layer = null
	hud = null
	level = null
	player = null
	Game.player = null
	in_game = false
	_end_timer = -1
	Game.save_settings()

## GameplayWorld.newGame / Main.generateScenario
func new_game(p_gender: String = "male") -> void:
	_teardown_game()
	last_gender = p_gender
	in_game = true
	world = FPWorld.new()
	add_child(world)
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 10
	add_child(hud_layer)
	hud = FPWorld.new()
	hud_layer.add_child(hud)
	fade = BlackFade.new()
	player = Character.new(last_gender)
	Game.player = player
	Game.vertical_screen_shake = 0.0
	cam = Vector2.ZERO
	pain_haze = PainHaze.new()
	var blackout := BlackoutHaze.new()    # reads Game.player, so created after it exists
	load_level("training")
	# GameplayWorld.newGame: body-part display, then hazes, then the fade (draw order = add order)
	if last_gender == "male":
		if Game.testicle_display == "testicle":
			hud.add(PartUI.create("leftTesticle", 400, 600 - 32))
			hud.add(PartUI.create("rightTesticle", 400, 600 - 32))
		else:
			hud.add(PartUI.create("leftNut", 400, 600 - 32))
			hud.add(PartUI.create("rightNut", 400, 600 - 32))
	elif Game.vulva_display == "parted labia":
		hud.add(PartUI.create("partedVulva", 400, 600 - 48))
	else:
		hud.add(PartUI.create("taco", 400, 600 - 32))
	hud.add(pain_haze)
	hud.add(blackout)
	hud.add(fade)

## GameplayWorld.loadLevel
func load_level(level_name: String) -> void:
	if level:
		level.remove_from_world()
	current_level = level_name
	level = Level.from_file(LEVEL_PATH % level_name)
	level.add_mobile(player, level.start.x * 64.0, level.start.y * 128.0)
	level.add_to_world(world)
	Game.play_music("primitive1Music")
	start_level()

func start_level() -> void:
	var t := level.get_tile(level.start.x, level.start.y + 1)
	if t != null:
		player.ground(t)
	player.play_animation("start standing")
	fade.fade_out()

func end_level() -> void:
	player.play_animation("end standing")
	fade.fade_in()
	_end_timer = 120   # Alarm(120)

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if in_game and event.physical_keycode == KEY_ESCAPE:
		show_menu()           # GameplayWorld.update: ESC -> new MenuWorld
		return
	match event.physical_keycode:
		KEY_1: blur.enabled = not blur.enabled
		KEY_2:
			if in_game:
				pain_haze.visible = not pain_haze.visible
		KEY_3: Game.sound_volume = 0.0 if Game.sound_volume > 0.0 else 1.0
		KEY_4: Game.music_volume = 0.0 if Game.music_volume > 0.0 else 1.0
		KEY_5: Game.pain_particles_on = not Game.pain_particles_on
		KEY_6, KEY_F3: debug_hud.visible = not debug_hud.visible
		KEY_P: start_game(last_gender)      # generateScenario(): fresh game, same character type
		KEY_M:
			if in_game:
				player.target_pain = 0.0
				player.pain = 0.0
		KEY_K:
			if in_game:
				player.target_pain = 99.0
				player.pain = 99.0
		KEY_N:
			if in_game:
				player.consciousness = 100.0
		KEY_L:
			if in_game:
				player.consciousness = -100.0
		KEY_BRACKETRIGHT:
			if in_game:
				load_level(level.next_map)    # port-only: skip level

func _physics_process(_delta: float) -> void:
	# Order matches FlashPunk: world update (FPWorld node, priority 0) -> Main.update (this node).
	Game.update_audio()
	if not in_game:
		blur.update_effect(0.0)
		return
	blur.update_effect(player.pain)
	if debug_hud.visible:
		debug_hud.update_hud(player, current_level)
	if _end_timer >= 0:
		_end_timer -= 1
		if _end_timer < 0:
			load_level(level.next_map)
	# Main.update()
	Game.vertical_screen_shake = maxf(0.0, Game.vertical_screen_shake - Game.vertical_screen_shake / 10.0)
	_shake_counter -= 1
	if _shake_counter <= 0:
		_shake_sign = -_shake_sign
		_shake_counter = 4
	var shake: float = Game.vertical_screen_shake
	cam.x = (cam.x * 9.0 + player.position.x - 400.0) / 10.0
	cam.y = ((cam.y - shake * _shake_sign) * 9.0 + player.position.y - 300.0) / 10.0 + shake * _shake_sign
	world.position = -cam.round()
