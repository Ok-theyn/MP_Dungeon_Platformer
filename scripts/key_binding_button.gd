class_name KeyBindingButton
extends GameButton
## ui/GameButtons/KeyBindingButton.as: "UP: W"; pressing it opens the "Press key" screen.

var action := ""
var to_be_updated := false

func _init(p_action: String = "", px: float = 0.0, py: float = 0.0) -> void:
	super("", px, py)
	action = p_action
	update_text()

func update_text() -> void:
	text = action + ": " + Game.key_name(Game.bindings[action])

func fp_update() -> void:
	if to_be_updated:
		update_text()
		to_be_updated = false

func pressed() -> void:
	to_be_updated = true
	(fp_world as MenuWorld).set_screen(BindKeyScreen.new(action))
