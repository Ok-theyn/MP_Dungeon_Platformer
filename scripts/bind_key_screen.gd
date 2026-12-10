class_name BindKeyScreen
extends MenuScreen
## "Press key": the next key pressed becomes the binding, then the previous screen returns.

var action := ""

func _init(p_action: String = "") -> void:
	action = p_action
	texts.append(MenuText.new("Press key", 0, 300, 800))

func update() -> void:
	if menu.last_key != 0:
		Game.define_binding(action, menu.last_key)
		menu.go_back()
