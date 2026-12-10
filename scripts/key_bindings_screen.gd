class_name KeyBindingsScreen
extends MenuScreen

func _init() -> void:
	buttons.append(KeyBindingButton.new("UP", 100, 50))
	buttons.append(KeyBindingButton.new("DOWN", 100, 100))
	buttons.append(KeyBindingButton.new("LEFT", 100, 150))
	buttons.append(KeyBindingButton.new("RIGHT", 100, 200))
	buttons.append(KeyBindingButton.new("HOLD", 100, 250))
	buttons.append(KeyBindingButton.new("JUMP", 100, 300))
	buttons.append(KeyBindingButton.new("RECOVER", 100, 350))
	buttons.append(GameButton.new("Defaults", 400, 500, func(_b): _defaults()))
	buttons.append(GameButton.new("Back", 400, 550, func(_b): menu.go_back()))

func _defaults() -> void:
	Game.reset_bindings()
	for b in buttons:
		if b is KeyBindingButton:
			b.update_text()
