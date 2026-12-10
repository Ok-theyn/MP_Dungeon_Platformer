class_name MenuWorld
extends FPWorld
## worlds/MenuWorld.as: a stack of MenuScreens. Key presses are gathered between physics ticks and
## consumed by the next tick, like FlashPunk's per-frame Input.pressed().

var screen_stack: Array = []
var cur_screen: MenuScreen = null
var last_key := 0                     # Input.lastKey, for the key-binding screen (0 = none this tick)
var mouse_pressed := false
var _pressed_keys: Dictionary = {}    # physical keycode -> true, this tick

func _ready() -> void:
	Game.stop_music()                  # MenuWorld.begin()
	set_screen(MainMenuScreen.new())

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		_pressed_keys[event.physical_keycode] = true
		last_key = event.physical_keycode
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		mouse_pressed = true

func just_pressed(keycode: int) -> bool:
	return _pressed_keys.has(keycode)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if cur_screen != null:
		cur_screen.update()
	_pressed_keys.clear()
	last_key = 0
	mouse_pressed = false

func set_screen(screen: MenuScreen) -> void:
	if cur_screen != null:
		cur_screen.remove_from_world()
		screen_stack.push_back(cur_screen)
	cur_screen = screen
	if screen != null:
		screen.add_to_world(self)

func go_back() -> void:
	if screen_stack.size() > 0:
		if cur_screen != null:
			cur_screen.remove_from_world()
			cur_screen = null
		cur_screen = screen_stack.pop_back()
		cur_screen.add_to_world(self)
