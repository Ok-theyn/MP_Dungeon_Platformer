class_name MenuScreen
extends RefCounted
## ui/MenuScreens/MenuScreen.as: a list of buttons navigated with W/S/arrows, activated with Enter/Space
## or the mouse; sliders change with A/D/arrows. These keys are fixed (not the rebindable ones).

var buttons: Array = []
var texts: Array = []
var selected_index := 0
var menu: MenuWorld

func add_to_world(world: MenuWorld) -> void:
	menu = world
	for b in buttons:
		world.add(b)
	for t in texts:
		world.add(t)
	select_button()

func remove_from_world() -> void:
	for b in buttons:
		if b.fp_world != null:
			b.fp_world.remove(b)
	for t in texts:
		if t.fp_world != null:
			t.fp_world.remove(t)

func select_button(btn: GameButton = null) -> void:
	if btn == null:
		btn = get_selected_button()
	else:
		selected_index = buttons.find(btn)
	for b in buttons:
		b.deselect()
	if btn != null:
		btn.select()

func get_selected_button() -> GameButton:
	if selected_index >= 0 and selected_index < buttons.size():
		return buttons[selected_index]
	return null

func update() -> void:
	if menu.just_pressed(KEY_S) or menu.just_pressed(KEY_DOWN):
		selected_index += 1
		if selected_index >= buttons.size():
			selected_index = 0
		select_button()
	elif menu.just_pressed(KEY_W) or menu.just_pressed(KEY_UP):
		selected_index -= 1
		if selected_index < 0:
			selected_index = buttons.size() - 1
		select_button()
	elif Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		if get_selected_button() is SliderButton:
			(get_selected_button() as SliderButton).pressed_right()
	elif Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		if get_selected_button() is SliderButton:
			(get_selected_button() as SliderButton).pressed_left()
	elif menu.just_pressed(KEY_ENTER) or menu.just_pressed(KEY_KP_ENTER) or menu.just_pressed(KEY_SPACE):
		var b := get_selected_button()
		if b != null:
			b.pressed()
	if menu.mouse_pressed:
		var m := menu.get_local_mouse_position()
		var hit := menu.collide_point("button", m.x, m.y) as GameButton
		if hit != null:
			select_button(hit)
			hit.pressed()
