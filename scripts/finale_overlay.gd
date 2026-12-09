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
var dialogue_lines: Array=[]
var line_index: int=0
var line_elapsed: float=0
var compact_box: Panel
var compact_body: Label
var compact_heading: Label
var compact_hint: Label
var shop_link: Button
var document_body: Label
var document_heading: Label
var dialogue_owner: String=""

func _process(delta: float) -> void:
	if dialogue_lines.is_empty() or mode!="message": return
	line_elapsed+=delta
	body.visible_characters=mini(body.text.length(),int(line_elapsed*35))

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
	document_body=body; document_heading=heading
	build_compact()

func build_compact() -> void:
	compact_box=Panel.new(); compact_box.position=Vector2(24,7); compact_box.size=Vector2(272,55)
	var style:=StyleBoxFlat.new(); style.bg_color=Color(.035,.065,.085,.94)
	style.border_color=Color(.35,.58,.58,.8); style.border_width_left=2
	style.corner_radius_top_left=3; style.corner_radius_bottom_right=3
	compact_box.add_theme_stylebox_override("panel",style); add_child(compact_box)
	compact_heading=Label.new(); compact_heading.position=Vector2(8,2); compact_heading.size=Vector2(205,11); compact_heading.add_theme_font_size_override("font_size",8); compact_box.add_child(compact_heading)
	compact_body=Label.new(); compact_body.position=Vector2(8,14); compact_body.size=Vector2(256,28); compact_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; compact_body.max_lines_visible=3; compact_body.add_theme_font_size_override("font_size",8); compact_box.add_child(compact_body)
	compact_hint=Label.new(); compact_hint.position=Vector2(8,45); compact_hint.size=Vector2(256,9); compact_hint.add_theme_font_size_override("font_size",6); compact_hint.modulate=Color(.7,.8,.8); compact_box.add_child(compact_hint)
	for label in [compact_heading,compact_body,compact_hint]: label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	shop_link=Button.new(); shop_link.text="Taller"; shop_link.position=Vector2(220,1); shop_link.size=Vector2(44,12); shop_link.add_theme_font_size_override("font_size",7)
	shop_link.add_theme_stylebox_override("normal",StyleBoxEmpty.new()); shop_link.add_theme_stylebox_override("hover",StyleBoxEmpty.new()); shop_link.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
	shop_link.pressed.connect(show_shop); compact_box.add_child(shop_link)
	compact_box.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			advance_line(); get_viewport().set_input_as_handled())
	compact_box.hide()

func use_compact(owner: String) -> void:
	panel.hide(); backdrop.hide(); compact_box.show(); sector.overlay.hide()
	body=compact_body; heading=compact_heading; dialogue_owner=owner
	shop_link.visible=owner=="Orun"
	compact_hint.text=preload("res://scripts/ui/input_bindings.gd").hint("F/Y: avanzar · Esc: cerrar"+(" · Tab/Vista: taller" if owner=="Orun" else ""))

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
	compact_box.hide(); body=document_body; heading=document_heading; dialogue_owner=""
	dialogue_lines=[]; body.visible_characters=-1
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
	body.add_theme_font_size_override("font_size",9)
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
	conversation(title,[{"speaker":title,"text":text}])

func compact_message(title: String, text: String) -> void:
	show_panel(title,text,"message"); use_compact(title)
	heading.text=title; body.text=preload("res://scripts/ui/input_bindings.gd").hint(text); body.visible_characters=-1

func conversation(speaker: String, lines: Array) -> void:
	show_panel(speaker,"","message")
	use_compact(speaker)
	dialogue_lines=[]; line_index=0
	for line in lines:
		for paragraph in str(line.text).split("\n\n",false):
			var page: String=""
			for word in paragraph.split(" ",false):
				if page.length()+word.length()>140:
					dialogue_lines.append({"speaker":line.speaker,"text":page}); page=""
				page+=(" " if not page.is_empty() else "")+word
			if not page.is_empty(): dialogue_lines.append({"speaker":line.speaker,"text":page})
	show_line()

func show_line() -> void:
	var line: Dictionary=dialogue_lines[line_index]
	heading.text=line.speaker
	heading.modulate=Color("#8ae0ce") if line.speaker=="Nero" else Color("#e8c98a")
	body.text=preload("res://scripts/ui/input_bindings.gd").hint(line.text)
	body.visible_characters=0; line_elapsed=0
	preload("res://scripts/living/voice.gd").speak(sector,line.speaker,line.text)

func advance_line() -> void:
	if dialogue_lines.is_empty(): close(); return
	if body.visible_characters>=0 and body.visible_characters<body.text.length():
		line_elapsed=float(body.text.length())/35; body.visible_characters=-1; return
	line_index+=1
	if line_index>=dialogue_lines.size(): close()
	else: show_line()

func show_shop() -> void:
	preload("res://scripts/living/voice.gd").stop()
	var economy=preload("res://scripts/living/economy.gd")
	var config: Dictionary=economy.catalog()
	var text: String="Fragmentos: %s\n\n" % economy.balance(sector.progress.data)
	for id in config.upgrades:
		var entry: Dictionary=config.upgrades[id]
		var effect: String={"core":"+15 RES","plate":"+10 PV","edge":"+2 golpe / +3 cargado"}[id]
		text+="%s · %s/2 · %s\n" % [entry.name,economy.level(sector.progress.data,id),effect]
	text+="\nMejoras opcionales. Los fragmentos de cada hallazgo se recogen una sola vez."
	show_panel("Estación de Orun",text,"shop")
	for id in config.upgrades:
		var rank: int=economy.level(sector.progress.data,id)
		var cost: int=int(config.upgrades[id].costs[mini(rank,1)])
		var label: String={"core":"Núcleo","plate":"Coraza","edge":"Filo"}[id]
		button(label+(" MAX" if rank>=2 else " · %s" % cost),buy_upgrade.bind(id),rank<2 and economy.balance(sector.progress.data)>=cost)
	button("Volver",close)

func buy_upgrade(id: String) -> void:
	if not preload("res://scripts/living/economy.gd").buy(sector.progress,id):
		heading.text="Compra no guardada · saldo y equipo conservados"; return
	sector.apply_upgrades()
	if id=="plate": sector.combat.health=minf(sector.combat.settings.max_health,sector.combat.health+10)
	if id=="core": sector.combat.energy=minf(sector.combat.settings.max_energy,sector.combat.energy+15)
	show_shop()

func _input(event: InputEvent) -> void:
	if mode!="message" or dialogue_lines.is_empty() or event.is_echo(): return
	if dialogue_owner=="Orun" and event.is_action_pressed("world_map"):
		show_shop(); get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		advance_line(); get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause_echo") or event.is_action_pressed("ui_cancel"):
		close(); get_viewport().set_input_as_handled()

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
	dialogue_lines=[]; body.visible_characters=-1; heading.modulate=Color.WHITE
	compact_box.hide(); dialogue_owner=""
	sector.overlay.show()
	preload("res://scripts/living/voice.gd").stop()
	panel.hide()
	picture.hide()
	backdrop.hide()
	mode=""
	get_tree().paused=false

func _unhandled_input(event: InputEvent) -> void:
	if mode.is_empty() or event.is_echo(): return
	if event.is_action_pressed("pause_echo") or event.is_action_pressed("interact") or event.is_action_pressed("journal") or event.is_action_pressed("ui_cancel"):
		if mode in ["message","journal","shop"]: close()
		elif mode=="confirm": decision()
		get_viewport().set_input_as_handled()
