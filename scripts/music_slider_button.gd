class_name MusicSliderButton
extends SliderButton

func _init(px: float = 0.0, py: float = 0.0) -> void:
	super("", px, py)
	update_text()

func pressed_left() -> void:
	Game.music_volume -= 0.01
	update_text()

func pressed_right() -> void:
	Game.music_volume += 0.01
	update_text()

func update_text() -> void:
	text = "Music " + "|".repeat(int(ceilf(Game.music_volume * 100.0)))

func pressed() -> void:
	Game.play_sound("click", 0.25, 0.0)
