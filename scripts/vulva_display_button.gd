class_name VulvaDisplayButton
extends GameButton

func _init(px: float = 0.0, py: float = 0.0) -> void:
	super("", px, py)
	update_text()

func update_text() -> void:
	text = "Vulva UI: " + Game.vulva_display

func pressed() -> void:
	Game.vulva_display = "taco" if Game.vulva_display == "parted labia" else "parted labia"
	update_text()
