class_name TesticleDisplayButton
extends GameButton

func _init(px: float = 0.0, py: float = 0.0) -> void:
	super("", px, py)
	update_text()

func update_text() -> void:
	text = "Testicle UI: " + Game.testicle_display

func pressed() -> void:
	Game.testicle_display = "nut" if Game.testicle_display == "testicle" else "testicle"
	update_text()
