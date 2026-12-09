extends CanvasLayer

var sector
var hud: Label
var prompt: Label
var panel: ColorRect
var dialogue: Label
var anchor_hint: Label
var notice: String = ""
var notice_left: float = 0
var goal_hint: Label
var fragments_label: Label
var room_clock: float=0
var last_room: String=""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var decoration = preload("res://scripts/presentation/hud_art.gd").new()
	decoration.sector = sector
	add_child(decoration)
	hud = label(Vector2(205, 7), 6)
	hud.size.x=108; hud.max_lines_visible=1; hud.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	hud.add_theme_color_override("font_outline_color",Color("#101b23")); hud.add_theme_constant_override("outline_size",2)
	fragments_label=label(Vector2(8,27),6)
	fragments_label.add_theme_color_override("font_color",Color("#8ae0ce"))
	anchor_hint = label(Vector2(8,36),6)
	anchor_hint.add_theme_color_override("font_color",Color("#b0e5df"))
	anchor_hint.add_theme_color_override("font_outline_color",Color("#101b23"))
	anchor_hint.add_theme_constant_override("outline_size",2)
	anchor_hint.max_lines_visible = 1
	goal_hint=label(Vector2(116,7),6)
	goal_hint.size.x=96
	goal_hint.max_lines_visible=1
	goal_hint.add_theme_constant_override("line_spacing",0)
	goal_hint.add_theme_color_override("font_color",Color("#e8d7ac"))
	goal_hint.hide()
	prompt = label(Vector2(30, 152), 7)
	prompt.size.x = 260
	prompt.max_lines_visible = 2
	prompt.add_theme_constant_override("line_spacing",0)
	panel = ColorRect.new()
	panel.position = Vector2(4, 36)
	panel.size = Vector2(312, 140)
	panel.color = Color("#101b23")
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	dialogue = Label.new()
	dialogue.position = Vector2(8, 5)
	dialogue.size.x = 296
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_font_size_override("font_size", 10)
	panel.add_child(dialogue)
	panel.hide()

func label(at: Vector2, size: int) -> Label:
	var node := Label.new()
	node.position = at
	node.size.x = 308
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size", size)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	return node

func show_text(text: String) -> void:
	if sector.has_method("show_opening") and sector.finale_ui!=null:
		sector.finale_ui.conversation("Registro",[{"speaker":"Registro","text":text}])
		return
	sector.dialogue_open = true
	dialogue.text = preload("res://scripts/ui/input_bindings.gd").hint(text + "\n\nF/Y o Esc/Menú: continuar") if sector.has_method("pause_game_menu") else text + "\n\nF/Y o Esc/Menú: continuar"
	panel.show()
	get_tree().paused = true

func show_notice(text: String) -> void:
	notice=text
	notice_left=5.0

func clear_notice() -> void:
	notice=""
	notice_left=0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if sector.dialogue_open and (event.is_action_pressed("interact") or event.is_action_pressed("pause_echo") or event.is_action_pressed("ui_cancel")):
		sector.dialogue_open = false
		panel.hide()
		get_tree().paused = false
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause_echo") or (event is InputEventKey and event.pressed and event.physical_keycode==KEY_ESCAPE):
		if sector.has_method("pause_game_menu"):
			sector.pause_game_menu()
			get_viewport().set_input_as_handled()
			return
		get_tree().paused = not get_tree().paused
		panel.visible = get_tree().paused
		dialogue.text = "PAUSA\nEsc / Menú: continuar"
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not get_tree().paused: notice_left=maxf(0,notice_left-delta)
	if not is_instance_valid(sector.room): return
	if last_room!=sector.current_room:
		last_room=sector.current_room; room_clock=3.5
	room_clock=maxf(0,room_clock-delta)
	hud.text=sector.current_room+" · "+str(sector.room.data.name)
	hud.visible=room_clock>0
	hud.modulate.a=minf(1,room_clock)
	fragments_label.visible=sector.has_method("spawn_fragment")
	if fragments_label.visible: fragments_label.text="♦ "+str(preload("res://scripts/living/economy.gd").balance(sector.progress.data))
	var target: Dictionary=sector.nearest_point()
	prompt.text="F/Y · "+str(target.label) if not target.is_empty() else ""
	if notice_left>0: prompt.text=notice
	prompt.visible=not prompt.text.is_empty() and not sector.dialogue_open
	anchor_hint.hide()
	if sector.has_method("has_h3") and sector.has_h3() and not sector.dialogue_open:
		var manager=sector.room.echoes
		if is_instance_valid(manager.anchor.platform):
			anchor_hint.text="Ancla +%.1fs · %s" % [manager.anchor.platform.anchor_extension,"alimentada" if manager.anchor.platform.powered else "5 RES/s"]
			anchor_hint.show()
		elif Input.is_action_pressed("echo") and not manager.anchor.reason.is_empty():
			anchor_hint.text=manager.anchor.reason; anchor_hint.show()
	if sector.has_method("pause_game_menu"):
		var bindings=preload("res://scripts/ui/input_bindings.gd")
		prompt.text=bindings.hint(prompt.text)
		anchor_hint.text=bindings.hint(anchor_hint.text)
		goal_hint.text=preload("res://scripts/ui/journey_goal.gd").compact(sector.progress.data)
		goal_hint.visible=not sector.dialogue_open
