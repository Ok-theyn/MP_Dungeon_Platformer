class_name MainMenuScreen
extends MenuScreen

func _init() -> void:
	buttons.append(GameButton.new("Practice level", 400, 300, func(_b): menu.set_screen(GenderSelectScreen.new())))
	buttons.append(GameButton.new("Options", 400, 350, func(_b): menu.set_screen(OptionsScreen.new())))
