extends CanvasLayer
var sector
var mode: String = ""
var selected: String = ""
var panel: PanelContainer
var column: VBoxContainer
var heading: Label
var body: Label
var actions: HBoxContainer
var picture: TextureRect
var body_scroll: ScrollContainer
var backdrop: ColorRect
var endings: Dictionary

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	layer=30
	endings=JSON.parse_string(FileAccess.get_file_as_string("res://resources/endings.json"))
	backdrop=ColorRect.new()
	backdrop.size=Vector2(320,180)
	backdrop.color=Color("#101b23")
	add_child(backdrop)
	picture=TextureRect.new()
	picture.size=Vector2(320,180)
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(picture)
	panel=PanelContainer.new()
	panel.position=Vector2(6,5)
	panel.size=Vector2(308,170)
	panel.theme=preload("res://resources/game_theme.tres")
	panel.add_theme_stylebox_override("panel",panel.theme.get_stylebox("panel","Panel"))
	add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,7)
	panel.add_child(margin)
	column=VBoxContainer.new()
	column.add_theme_constant_override("separation",4)
	margin.add_child(column)
	heading=Label.new()
	heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	heading.add_theme_font_size_override("font_size",11)
	column.add_child(heading)
	var scroll := ScrollContainer.new()
	body_scroll=scroll
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO
	scroll.focus_mode=Control.FOCUS_ALL
	scroll.custom_minimum_size=Vector2(260,78)
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	body=Label.new()
	body.custom_minimum_size.x=245
	body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size",9)
	scroll.add_child(body)
	actions=HBoxContainer.new()
	actions.add_theme_constant_override("separation",4)
	column.add_child(actions)
	panel.hide()
	picture.hide()
	backdrop.hide()

func button(text: String, action: Callable, enabled: bool = true) -> void:
	var node := Button.new()
	node.text=preload("res://scripts/ui/input_bindings.gd").hint(text)
	node.add_theme_font_size_override("font_size",9)
	node.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	node.disabled=not enabled
	node.pressed.connect(action)
	actions.add_child(node)
	if enabled and actions.get_child_count()==1: node.grab_focus()

func show_panel(title: String, text: String, kind: String) -> void:
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	mode=kind
	backdrop.show()
	heading.size.x=260
	body_scroll.custom_minimum_size=Vector2(260,78)
	body_scroll.scroll_vertical=0
	body.custom_minimum_size.x=245
	heading.add_theme_font_size_override("font_size",11)
	heading.text=title
	body.text=preload("res://scripts/ui/input_bindings.gd").hint(text)
	picture.hide()
	panel.show()
	panel.position=Vector2(6,5)
	panel.size=Vector2(308,170)
	get_tree().paused=true
	settle_panel.call_deferred()

func settle_panel() -> void:
	# La primera autocomposición puede usar el ancho anterior de una etiqueta.
	panel.size=Vector2(163,170) if mode=="epilogue" else Vector2(308,170)

func message(title: String, text: String) -> void:
	show_panel(title,text,"message")
	button("Continuar · F/Y",close)

func journal() -> void:
	show_panel("Diario · Preparar el cierre",preload("res://scripts/ending_rules.gd").journal(sector.progress.data),"journal")
	button("Volver · J / Esc",close)

func decision() -> void:
	var available: Array[String] = preload("res://scripts/ending_rules.gd").available(sector.progress.data)
	var text := "Las defensas están desactivadas. El núcleo sigue intacto.\n\n"
	for id in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		text+=endings[id].title+"\n"+endings[id].cost+"\n\n"
	if "TRANSFORMACION" not in available: text+="Transformación bloqueada: revisa J y completa los cuatro requisitos.\n"
	text+="Puedes volver a preparar en S16 antes de decidir; tendrás que repetir Horizonte."
	show_panel("S18 · Decide el destino de la red",text,"decision")
	for id in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		button("Transformación" if id=="TRANSFORMACION" else id.capitalize(),confirm.bind(id),id in available)
	button("S16",sector.prepare_again)

func confirm(id: String) -> void:
	selected=id
	show_panel(endings[id].title,endings[id].cost+"\n\nLa elección queda guardada antes de mostrar el epílogo. Continuar después restaurará tu estado previo de S16 y conservará los finales vistos.","confirm")
	button("Confirmar",sector.choose_ending.bind(id))
	button("Volver",decision)

func epilogue(id: String) -> void:
	show_panel(endings[id].title,endings[id].epilogue,"epilogue")
	body_scroll.custom_minimum_size=Vector2(110,82)
	body.custom_minimum_size.x=100
	heading.add_theme_font_size_override("font_size",9)
	panel.position=Vector2(151,5)
	panel.size=Vector2(163,170)
	picture.texture=load("res://assets/game/ending_%s.png" % id.to_lower())
	picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	picture.size=Vector2(144,81)
	picture.position=Vector2(4,48)
	picture.show()
	move_child(picture,1)
	button("S16",sector.prepare_again)
	button("Cerrar",get_tree().quit)

func close() -> void:
	panel.hide()
	picture.hide()
	backdrop.hide()
	mode=""
	get_tree().paused=false

func _unhandled_input(event: InputEvent) -> void:
	if mode.is_empty() or event.is_echo(): return
	if event.is_action_pressed("pause_echo") or event.is_action_pressed("interact") or event.is_action_pressed("journal") or event.is_action_pressed("ui_cancel"):
		if mode in ["message","journal"]: close()
		elif mode=="confirm": decision()
		get_viewport().set_input_as_handled()
