extends CanvasLayer
signal launch_requested
var campaign = null
var save_path: String = "user://campaign_e06_debug.json"
var settings_path: String = "user://menu_settings.cfg"
var anchor_path: String = "user://anchor_options.cfg"
var preferences
var service
var bindings
var capture_action: String = ""
var capture_group: String = ""
var capture_hint: Label
var journey: HBoxContainer
var launching_new_campaign: bool=false
var mode: String = ""
var intro_active: bool = false
var intro_clock: float = 0
var music: AudioStreamPlayer
var cue: AudioStreamPlayer
var entrance: AudioStreamPlayer
@onready var view: Control=$Root
@onready var main: VBoxContainer=$Root/Main
@onready var panel: PanelContainer=$Root/Panel
@onready var body: VBoxContainer=$Root/Panel/Margin/Column/Scroll/Body
@onready var actions: HBoxContainer=$Root/Panel/Margin/Column/Actions
@onready var heading: Label=$Root/Panel/Margin/Column/Heading

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	$Root/Footer.text="Ratón o ↑/↓ · Enter/A: aceptar · Esc/B: volver    ·    "+str(ProjectSettings.get_setting("application/config/version"))
	preferences=preload("res://scripts/ui/menu_preferences.gd").new(settings_path,anchor_path)
	service=preload("res://scripts/ui/menu_campaign.gd").new(save_path)
	preferences.apply(campaign.combat if campaign!=null else null)
	bindings=preload("res://scripts/ui/input_bindings.gd").new(settings_path+".bindings")
	panel.add_theme_stylebox_override("panel",view.theme.get_stylebox("panel","Panel"))
	music=AudioStreamPlayer.new()
	music.bus="Music"
	var track: AudioStreamWAV=preload("res://assets/ui/horizonte_menu.wav").duplicate()
	track.loop_mode=AudioStreamWAV.LOOP_FORWARD
	track.loop_end=int(track.get_length()*track.mix_rate)
	music.stream=track
	music.volume_db=-6
	add_child(music)
	cue=AudioStreamPlayer.new()
	cue.bus="SFX"
	add_child(cue)
	entrance=AudioStreamPlayer.new()
	entrance.bus="SFX"
	entrance.volume_db=-6
	entrance.stream=preload("res://assets/ui/despertar_intro.wav")
	add_child(entrance)
	for entry in [["Continue",continue_pressed],["New",new_pressed],["Controls",show_controls],["Options",show_options],["Credits",show_credits],["Quit",quit_pressed]]:
		var node: Button=main.get_node(entry[0])
		for state in ["normal","hover","pressed","disabled"]:
			var style: StyleBoxFlat=view.theme.get_stylebox("normal" if state=="disabled" else state,"Button").duplicate()
			style.content_margin_top=2.5
			style.content_margin_bottom=2.5
			if state=="disabled": style.bg_color=Color(0.05,0.08,0.1,0.55)
			node.add_theme_stylebox_override(state,style)
		node.pressed.connect(entry[1])
		connect_sound(node)
	var ambient=preload("res://scripts/ui/menu_ambience.gd").new()
	$Root/Ambient.add_child(ambient)
	var opening=preload("res://scripts/ui/menu_ambience.gd").new()
	opening.intro=true
	$Root/Intro.add_child(opening)
	$Root/Intro.move_child(opening,0)
	if campaign!=null:
		journey=HBoxContainer.new()
		journey.position=Vector2(328,238)
		view.add_child(journey)
		for entry in [["Mapa",show_map],["Diario",show_journal]]:
			var node:=Button.new()
			node.text=entry[0]
			node.add_theme_font_size_override("font_size",15)
			node.pressed.connect(entry[1])
			connect_sound(node)
			journey.add_child(node)
		view.hide()
		$Root/Intro.hide()
	else:
		refresh()
		intro_active=not preferences.values.reduced_motion
		$Root/Intro.visible=intro_active
		if intro_active: play_audio(entrance)
		play_audio(music)
		if not intro_active: focus_main()

func connect_sound(node: Button) -> void:
	node.focus_entered.connect(play_focus)
	node.mouse_entered.connect(play_focus)

func play_focus() -> void:
	if not view.visible or intro_active: return
	cue.stream=preload("res://assets/ui/menu_focus.wav")
	cue.volume_db=-13
	play_audio(cue)

func play_confirm() -> void:
	cue.stream=preload("res://assets/ui/menu_confirm.wav")
	cue.volume_db=-6
	play_audio(cue)

func play_audio(player: AudioStreamPlayer) -> void:
	# El backend headless no mezcla audio; la escucha se comprueba en ejecución gráfica.
	if DisplayServer.get_name()!="headless": player.play()

func _process(delta: float) -> void:
	if intro_active:
		intro_clock+=delta
		$Root/Intro/Logo.modulate.a=clampf(intro_clock/1.2,0,1)
		$Root/Intro.modulate.a=clampf((2.8-intro_clock)/0.35,0,1)
		if intro_clock>=2.8: finish_intro()

func finish_intro() -> void:
	intro_active=false
	entrance.stop()
	$Root/Intro.hide()
	focus_main()

func focus_main() -> void:
	if not main.get_node("Continue").disabled: main.get_node("Continue").grab_focus()
	else: main.get_node("New").grab_focus()

func refresh() -> void:
	var status: Dictionary=service.inspect()
	main.get_node("Continue").disabled=not status.valid if campaign==null else false
	main.get_node("Continue").text="Continuar" if campaign==null else "Reanudar"
	main.get_node("New").text="Nueva partida" if campaign==null else "Volver al inicio"
	$Root/Title.text="ECOS DEL\nÚLTIMO HORIZONTE" if campaign==null else "PAUSA\nECOS DEL ÚLTIMO HORIZONTE"
	if campaign!=null:
		$Root/Summary.text="El mundo está en pausa.\nPuedes consultar controles y opciones."
	elif status.valid:
		var checkpoint: String=status.data.checkpoint
		var closure: Dictionary=status.data.get("closure",{})
		var rooms: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/final_campaign.json"))
		var id := checkpoint.trim_suffix("_CP")
		var place: String=rooms.get(id,{}).get("name",checkpoint)
		$Root/Summary.text="Partida guardada · "+place+("\nSe recuperará la copia anterior." if status.recovered else "\nTu último progreso confirmado.")
		if closure.get("status","")=="epilogue": $Root/Summary.text="Final visto · "+str(closure.selected).capitalize()+"\nContinuar restaura la antesala S16."
		elif closure.get("status","")=="decision": $Root/Summary.text="Una decisión pendiente.\nContinuar regresa al cierre seguro."
	else:
		$Root/Summary.text="Empieza un nuevo viaje." if not status.exists else "La partida no se pudo leer.\nNueva partida conservará una copia."

func show_pause() -> void:
	finish_intro()
	refresh()
	view.show()
	panel.hide()
	mode=""
	main.show()
	for node in [$Root/Title,$Root/Subtitle,$Root/Detail,$Root/Summary]: node.show()
	if journey!=null: journey.show()
	get_tree().paused=true
	play_audio(music)
	focus_main()

func resume() -> void:
	view.hide()
	music.stop()
	get_tree().paused=false

func continue_pressed() -> void:
	play_confirm()
	launching_new_campaign=false
	if campaign!=null: resume(); return
	if not service.prepare_continue(): message("Partida no disponible",service.error); return
	launch_requested.emit()

func new_pressed() -> void:
	play_confirm()
	if campaign!=null:
		begin_panel("Volver al inicio","return")
		paragraph("Al continuar volverás al último checkpoint. Se conservan los objetos, encargos y victorias que ya se hayan guardado.")
		button("Volver al inicio",return_to_title)
		button("Seguir jugando",back_to_main)
	elif service.has_files():
		begin_panel("¿Empezar una nueva partida?","new")
		paragraph("La campaña actual será reemplazada. Antes se conservará una copia de sus archivos. Los ajustes de sonido y controles se mantienen.")
		button("Cancelar",back_to_main)
		button("Empezar de nuevo",confirm_new)
	else: confirm_new()

func confirm_new() -> void:
	if not service.start_new(true): message("No se pudo iniciar",service.error); return
	launching_new_campaign=true
	play_confirm()
	launch_requested.emit()

func begin_panel(title: String, next_mode: String) -> void:
	if journey!=null: journey.hide()
	for parent in [body,actions]:
		for child in parent.get_children(): parent.remove_child(child); child.queue_free()
	mode=next_mode
	heading.text=title
	panel.show()
	$Root/Panel/Margin/Column/Scroll.scroll_vertical=0
	main.hide()
	$Root/Title.hide()
	$Root/Subtitle.hide()
	$Root/Detail.hide()
	$Root/Summary.hide()

func paragraph(text: String) -> Label:
	var label := Label.new()
	label.text=text
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x=420
	label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size",14)
	body.add_child(label)
	return label

func button(text: String, action: Callable) -> Button:
	var node := Button.new()
	node.text=text
	node.add_theme_font_size_override("font_size",15)
	node.pressed.connect(action)
	connect_sound(node)
	actions.add_child(node)
	if actions.get_child_count()==1: node.grab_focus()
	return node

func back_to_main() -> void:
	capture_action=""
	if journey!=null: journey.show()
	panel.hide()
	for node in [main,$Root/Title,$Root/Subtitle,$Root/Detail,$Root/Summary]: node.show()
	mode=""
	refresh()
	focus_main()

func key_name(action: String) -> String:
	return preload("res://scripts/ui/input_bindings.gd").label(action)

func show_controls() -> void:
	play_confirm()
	begin_panel("Controles y cómo jugar","controls")
	if not bindings.repair_notice.is_empty(): paragraph(bindings.repair_notice)
	var grid := GridContainer.new()
	grid.columns=3
	grid.add_theme_constant_override("h_separation",12)
	grid.add_theme_constant_override("v_separation",7)
	body.add_child(grid)
	var rows := [["ACCIÓN","TECLADO / RATÓN","MANDO"],["Moverse",key_name("move_left")+" / "+key_name("move_right"),"Palanca izquierda"],
		["Saltar",key_name("jump"),"A"],["Esquivar",key_name("dodge"),"B"],["Atacar / cargar",key_name("attack"),"X / mantener X"],
		["Interactuar",key_name("interact"),"Y"],["Curar",key_name("heal"),"RB"],["Eco / Ancla",key_name("echo")+" / mantener","LT / mantener LT"],
		["Modo Ancla",key_name("anchor_mode"),"Cruceta arriba"],["Diario",key_name("journal"),"Cruceta abajo"],["Mapa",key_name("world_map"),"Vista"],["Pausa",key_name("pause_echo"),"Menú"],["Cargar checkpoint",key_name("continue_game"),"—"]]
	var pad_actions: Array=["","move_left","jump","dodge","attack","interact","heal","echo","anchor_mode","journal","world_map","pause_echo","continue_game"]
	for i in range(1,rows.size()): rows[i][2]=preload("res://scripts/ui/input_bindings.gd").label(pad_actions[i],"pad")
	for row in rows:
		for i in range(3):
			var label := Label.new()
			label.text=row[i]
			label.add_theme_font_size_override("font_size",13)
			label.custom_minimum_size.x=136 if i==0 else 142
			grid.add_child(label)
	paragraph("Mantén el ataque para cargarlo. El salto varía según cuánto mantengas el botón. Ancla se obtiene durante la aventura; sus terminales alimentados no gastan Resonancia.\n\nEn los menús: ↑/↓ o cruceta para elegir, Enter/A para aceptar, Esc/B para volver. F8 alterna efectos de movimiento reducidos. Los diálogos y la historia siempre se muestran por escrito.")
	button("Volver",back_to_main)
	button("Reasignar",show_bindings)

func show_bindings() -> void:
	begin_panel("Reasignar controles","bindings")
	capture_hint=paragraph("Elige una acción y después pulsa la nueva entrada. Esc cancela. Flechas, Enter y F8 se reservan para la interfaz. No se permiten duplicados entre acciones jugables.")
	if not bindings.repair_notice.is_empty(): paragraph(bindings.repair_notice)
	var grid:=GridContainer.new()
	grid.columns=3
	grid.add_theme_constant_override("h_separation",8)
	body.add_child(grid)
	for action in bindings.ACTIONS:
		var label:=Label.new(); label.text=bindings.ACTIONS[action]; label.custom_minimum_size.x=120
		label.add_theme_font_size_override("font_size",13); grid.add_child(label)
		for group in ["key","pad"]:
			var control:=Button.new()
			control.text=bindings.label(action,group)
			control.custom_minimum_size.x=135
			control.add_theme_font_size_override("font_size",13)
			control.pressed.connect(start_capture.bind(action,group))
			grid.add_child(control)
	button("Volver",show_controls)
	button("Restaurar",confirm_reset_bindings)

func start_capture(action: String, group: String) -> void:
	capture_action=action; capture_group=group
	capture_hint.text="Nueva entrada para «%s» (%s). Esc cancela." % [bindings.ACTIONS[action],"mando" if group=="pad" else "teclado / ratón"]
	get_viewport().gui_release_focus()

func confirm_reset_bindings() -> void:
	begin_panel("¿Restaurar los controles?","reset_bindings")
	paragraph("Se restaurarán las asignaciones originales de teclado, ratón y mando. Las opciones y la partida se conservan.")
	button("Cancelar",show_bindings)
	button("Restaurar",func():
		if bindings.reset(): show_bindings()
		else: message("No se guardó",bindings.error))

func show_map() -> void:
	if campaign==null: return
	begin_panel("Mapa · "+campaign.room.data.name,"map")
	var map=preload("res://scripts/ui/campaign_map.gd").new()
	map.campaign=campaign
	body.add_child(map)
	paragraph("Borde verde: estás aquí · ◆ último checkpoint\n??? sin explorar · × requisito pendiente · línea discontinua: atajo\nPlano esquemático, sin viaje rápido. Solo muestra salas visitadas y sus conexiones inmediatas.")
	var list: PackedStringArray=[]
	for id in map.model.visited: list.append(id+" · "+str(campaign.rooms[id].name))
	paragraph("Salas conocidas:\n"+"\n".join(list))
	button("Volver",back_to_main)
	button("Diario",show_journal)

func show_journal() -> void:
	if campaign==null: return
	begin_panel("Diario · Tu próximo paso","journal")
	paragraph(preload("res://scripts/ui/journey_goal.gd").text(campaign.progress.data))
	paragraph(preload("res://scripts/ending_rules.gd").journal(campaign.progress.data))
	button("Volver",back_to_main)
	button("Mapa",show_map)

func checkbox(text: String, pressed: bool, callback: Callable) -> CheckButton:
	var node := CheckButton.new()
	node.text=text
	node.add_theme_font_size_override("font_size",14)
	node.button_pressed=pressed
	node.toggled.connect(callback)
	body.add_child(node)
	return node

func slider(text: String, key: String) -> void:
	var row := HBoxContainer.new()
	body.add_child(row)
	var label := Label.new()
	label.text=text
	label.custom_minimum_size.x=150
	label.add_theme_font_size_override("font_size",14)
	row.add_child(label)
	var control := HSlider.new()
	control.custom_minimum_size.x=225
	control.min_value=0
	control.max_value=100
	control.step=1
	control.value=preferences.values[key]*100
	row.add_child(control)
	var percent := Label.new()
	percent.add_theme_font_size_override("font_size",13)
	percent.text="%d%%" % control.value
	row.add_child(percent)
	control.value_changed.connect(func(value: float):
		if change_option(key,value/100): percent.text="%d%%" % value)
	control.drag_ended.connect(func(_changed: bool): play_confirm())

func change_option(key: String, value: Variant) -> bool:
	if not preferences.change(key,value):
		message("No se guardó el ajuste",preferences.error)
		return false
	if campaign!=null: preferences.apply(campaign.combat)
	return true

func show_options() -> void:
	play_confirm()
	begin_panel("Opciones · Sonido y accesibilidad","options")
	slider("Volumen general","master")
	slider("Música","music")
	slider("Efectos","sfx")
	slider("Voces","voice_volume")
	checkbox("Voces sintéticas en español",preferences.values.voice,func(value: bool): change_option("voice",value))
	paragraph("Voz del sistema disponible." if not preload("res://scripts/living/voice.gd").voices().is_empty() else "Sin voz española instalada: los subtítulos siguen disponibles.")
	checkbox("Pantalla completa",preferences.values.fullscreen,func(value: bool): change_option("fullscreen",value))
	checkbox("Movimiento reducido",preload("res://resources/motion_settings.tres").reduced_motion,func(value: bool): change_option("reduced_motion",value))
	checkbox("Destellos de impacto reducidos",preferences.values.reduced_flashes,func(value: bool): change_option("reduced_flashes",value))
	checkbox("Asistencia · recibir 50% de daño",preferences.values.assist,func(value: bool): change_option("assist",value))
	checkbox("Ancla por pulsación",preferences.anchor_toggle(),func(value: bool):
		var success: bool=campaign.set_anchor_mode(value) if campaign!=null else preferences.set_anchor_toggle(value)
		if not success: message("No se guardó el ajuste","No se pudo cambiar el modo Ancla."))
	paragraph("Los ajustes se guardan automáticamente. La asistencia no cambia los requisitos de los finales. Movimiento reducido simplifica estelas y partículas. Destellos reducidos atenúa chispas y elimina los anillos de impacto; mantiene los avisos de peligro. Los diálogos siempre aparecen como texto.")
	button("Volver",back_to_main)

func show_credits() -> void:
	play_confirm()
	begin_panel("Créditos","credits")
	paragraph("ECOS DEL ÚLTIMO HORIZONTE\n\nEquipo: Madelin Paulino, Jesús Taveras y Oliver Nuñez.\nIntegración y herramientas de apoyo: Codex.\nMotor: Godot Engine (MIT).\nPruebas de desarrollo: GUT (MIT).\n\nMúsica y efectos: síntesis original del proyecto. Voces opcionales: síntesis del sistema, sin actores ni imitación de personas.\n\nFunciones individuales y procedencia del arte por completar con el equipo.")
	button("Volver",back_to_main)

func message(title: String, text: String) -> void:
	begin_panel(title,"message")
	paragraph(text)
	button("Volver",back_to_main)

func quit_pressed() -> void:
	if campaign==null: quit_game(); return
	begin_panel("¿Cerrar el juego?","quit")
	paragraph("Al continuar volverás al último checkpoint con tu progreso guardado.")
	button("Cancelar",back_to_main)
	button("Cerrar",quit_game)

func stop_audio() -> void:
	for player in [music,cue,entrance]:
		if is_instance_valid(player):
			player.stop()
			player.stream=null

func quit_game() -> void:
	stop_audio()
	await get_tree().create_timer(0.15,true).timeout
	get_tree().quit()

func _exit_tree() -> void:
	stop_audio()

func return_to_title() -> void:
	get_tree().paused=false
	get_tree().call_deferred("change_scene_to_file","res://scenes/title_screen.tscn")

func _input(event: InputEvent) -> void:
	if not view.visible or event.is_echo(): return
	if not capture_action.is_empty():
		if event is InputEventKey and event.pressed and (event.keycode==KEY_ESCAPE or event.physical_keycode==KEY_ESCAPE):
			capture_action=""; show_bindings()
		elif (event.is_pressed() or event is InputEventJoypadMotion) and bindings.group_of(event)==capture_group:
			if bindings.rebind(capture_action,event): capture_action=""; show_bindings()
			else: capture_hint.text=bindings.error
		get_viewport().set_input_as_handled()
		return
	if campaign!=null and event.is_action_pressed("world_map"):
		if mode=="map": resume()
		else: show_map()
		get_viewport().set_input_as_handled()
		return
	if intro_active and (event.is_action_pressed("ui_accept") or event.is_action_pressed("attack") or event.is_action_pressed("interact")):
		finish_intro()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_echo"):
		if intro_active: finish_intro()
		elif not mode.is_empty(): back_to_main()
		elif campaign!=null: resume()
		get_viewport().set_input_as_handled()
