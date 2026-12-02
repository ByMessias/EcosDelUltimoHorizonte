extends Node

var caption: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	caption = Label.new()
	caption.text = "PAUSA · Esc / Menú para continuar"
	caption.position = Vector2(8, 158)
	caption.add_theme_font_size_override("font_size", 10)
	layer.add_child(caption)
	add_child(layer)
	caption.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_echo") and not event.is_echo():
		get_tree().paused = not get_tree().paused
		caption.visible = get_tree().paused
		get_viewport().set_input_as_handled()
