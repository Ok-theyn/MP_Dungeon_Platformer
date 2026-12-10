class_name SoundSliderButton
extends SliderButton

func _init(px: float = 0.0, py: float = 0.0) -> void:
	super("", px, py)
	update_text()

func pressed_left() -> void:
	Game.sound_volume -= 0.01
	update_text()

func pressed_right() -> void:
	Game.sound_volume += 0.01
	update_text()

func update_text() -> void:
	text = "Sound " + "|".repeat(int(ceilf(Game.sound_volume * 100.0)))

func pressed() -> void:
	Game.play_sound("click", 0.25, 0.0)
