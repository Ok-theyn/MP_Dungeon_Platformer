class_name GenderSelectScreen
extends MenuScreen

func _init() -> void:
	buttons.append(GameButton.new("Male", 400, 100, func(_b): Game.main.start_game("male")))
	buttons.append(GameButton.new("Female", 400, 150, func(_b): Game.main.start_game("female")))
	buttons.append(GameButton.new("Back", 400, 500, func(_b): menu.go_back()))
