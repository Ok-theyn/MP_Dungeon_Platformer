class_name OptionsScreen
extends MenuScreen

func _init() -> void:
	buttons.append(SoundSliderButton.new(400, 100))
	buttons.append(MusicSliderButton.new(400, 150))
	buttons.append(TesticleDisplayButton.new(400, 200))
	buttons.append(VulvaDisplayButton.new(400, 250))
	buttons.append(GameButton.new("Key bindings", 400, 300, func(_b): menu.set_screen(KeyBindingsScreen.new())))
	buttons.append(GameButton.new("Back", 400, 500, func(_b): menu.go_back()))
