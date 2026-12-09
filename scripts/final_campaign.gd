extends "res://scripts/sector03.gd"
const RULES = preload("res://scripts/ending_rules.gd")
@export var finale_review: bool = false
var finale_ui
var retry_room: String = ""
var boss
var game_menu
var campaign_audio
@export var opening_requested: bool=false
var guidance: Dictionary={}
var opening_sequence
var fragment_nodes: Dictionary={}
@export var ui_settings_path: String = ""

func _ready() -> void:
	poll_world_actions=false
	guidance=JSON.parse_string(FileAccess.get_file_as_string("res://resources/journey_guidance.json"))
	room_data_path="res://resources/final_campaign.json"
	version_label="E09 + E10 · El destino del Horizonte"
	progress_factory=preload("res://scripts/finale_progress.gd")
	var args := OS.get_cmdline_user_args()
	if finale_review or "--final-review" in args or "--final-smoke" in args or "--ending-review" in args or "--e11-smoke" in args or "--e13-smoke" in args or "--e14-perf" in args or "--living-smoke" in args:
		save_path="user://tests/final_review_%s/campaign.json" % Time.get_ticks_usec()
		options_path=save_path.get_base_dir().path_join("anchor_options.cfg")
	await super._ready()
	if "--art-gallery" in args or "--animation-review" in args: return
	player.settings=preload("res://resources/campaign_movement.tres").duplicate()
	finale_ui=preload("res://scripts/finale_overlay.gd").new()
	finale_ui.sector=self
	add_child(finale_ui)
	game_menu=preload("res://scenes/ui/game_menu.tscn").instantiate()
	game_menu.campaign=self
	game_menu.save_path=save_path
	game_menu.anchor_path=options_path
	game_menu.settings_path=ui_settings_path if not ui_settings_path.is_empty() else (save_path.get_base_dir().path_join("menu.cfg") if save_path.begins_with("user://tests/") else "user://menu_settings.cfg")
	add_child(game_menu)
	campaign_audio=preload("res://scripts/audio/campaign_audio.gd").new()
	campaign_audio.campaign=self
	add_child(campaign_audio)
	if finale_review or "--final-review" in args or "--ending-review" in args:
		prepare_review_content("--ending-review" in args)
	if not progress.blocked:
		if progress.data.closure.status=="epilogue": finale_ui.epilogue(progress.data.closure.selected)
		elif progress.data.closure.status=="decision": finale_ui.decision()
		elif opening_requested or progress.data.missions.get("INTRO_PENDING",false): start_prologue.call_deferred()
	print("E09_E10_READY: 18 salas, Mara/Horizonte reales, tres finales y recuperación transaccional")
	if "--final-smoke" in args: await export_check_final()
	if "--e11-smoke" in args: await preload("res://scripts/ui/e11_smoke.gd").run(self)
	if "--e13-smoke" in args: preload("res://scripts/ui/e13_smoke.gd").run.call_deferred(self)
	if "--living-smoke" in args: preload("res://scripts/living/export_smoke.gd").run.call_deferred(self)
	if "--e14-perf" in args: preload("res://scripts/qa/performance_probe.gd").run.call_deferred(self)

func change_room(id: String, at: Vector2) -> void:
	super.change_room(id,at)
	fragment_nodes.clear()
	if not progress.blocked:
		var sources: Dictionary=preload("res://scripts/living/economy.gd").catalog().sources
		for source in sources:
			if sources[source].room==id and sources[source].kind=="cache":
				spawn_fragment(Vector2(sources[source].at[0],sources[source].at[1]),source)
	if is_instance_valid(overlay): overlay.clear_notice()
	if rooms.has(id) and not progress.blocked and not progress.data.missions.get("VISITED_"+id,false):
		var candidate: Dictionary=progress.data.duplicate(true)
		candidate.missions["VISITED_"+id]=true
		if not progress.commit(candidate): message="No se guardó la exploración: "+progress.store.message
	boss=null
	if id in ["S14","S17"]:
		boss=preload("res://scripts/final_boss.gd").new()
		boss.identity="MARA" if id=="S14" else "HORIZONTE"
		boss.defeated=boss.identity in progress.data.bosses
		boss.position=Vector2(440,144)
		boss.sector=self
		boss.player=player
		room.add_child(boss)
		if not boss.defeated: room.enemies.append(boss)
	message=room.data.hint+" · J/↓: diario"

func permitted(requirement: String) -> bool:
	if requirement=="S08_ENCOUNTER_CLEARED" and has_h3(): return true
	if requirement=="S11_ENCOUNTER_CLEARED" and "S11_TESTIMONY" in progress.data.items: return true
	if requirement.begins_with("E06_DEBUG_"): return false
	if requirement=="FINAL_READY": return "MARA" in progress.data.bosses and progress.data.missions.get("DESCARGA_PROBADA",false)
	return super.permitted(requirement)

func pause_game_menu() -> void:
	if game_menu!=null and not dialogue_open and finale_ui.mode.is_empty(): game_menu.show_pause()

func toggle_reduced_motion() -> void:
	if game_menu!=null:
		game_menu.change_option("reduced_motion",not preload("res://resources/motion_settings.tres").reduced_motion)

func journey_hint() -> String:
	return preload("res://scripts/ui/journey_goal.gd").short(progress.data,guidance)

func show_opening() -> void:
	finale_ui.compact_message("Primer objetivo",guidance.get("opening_short","Llega al Centinela en S04. J: diario y encargos."))

func start_prologue() -> void:
	if progress.data.missions.get("INTRO_DONE",false): return
	opening_sequence=preload("res://scripts/living/opening_sequence.gd").new()
	opening_sequence.sector=self; add_child(opening_sequence)
	opening_sequence.finished.connect(show_opening)
	if not opening_sequence.start(): overlay.show_notice("No se pudo guardar el inicio. La partida anterior se conserva.")

func apply_upgrades() -> void:
	super.apply_upgrades()
	var economy=preload("res://scripts/living/economy.gd")
	combat.settings.max_health+=10*economy.level(progress.data,"plate")
	combat.settings.max_energy=100+15*economy.level(progress.data,"core")
	var edge: int=economy.level(progress.data,"edge")
	combat.settings.first_damage=10+2*edge; combat.settings.second_damage=15+2*edge
	combat.settings.charged_damage=25+3*edge

func enemy_fragment(at: Vector2, id: String) -> void:
	spawn_fragment.call_deferred(at+Vector2(0,-12),id)

func spawn_fragment(at: Vector2, id: String) -> void:
	if fragment_nodes.has(id) or progress.data.missions.get("FRAGMENT_"+id,false): return
	if not preload("res://scripts/living/economy.gd").catalog().sources.has(id): return
	if preload("res://scripts/living/economy.gd").catalog().sources[id].room!=current_room: return
	var drop=preload("res://scripts/living/fragment_pickup.gd").new()
	drop.campaign=self; drop.source_id=id; drop.position=at
	room.add_child(drop); fragment_nodes[id]=drop

func boss_victory(id: String) -> bool:
	if not progress.win_boss(id): return save_error()
	if id=="MARA":
		message="Mara se rinde y sigue viva. Habla con ella o continúa al Archivo final."
	else:
		message="Defensas desactivadas. El núcleo permanece intacto."
		enter_decision.call_deferred()
	return true

func enter_decision() -> void:
	if not is_inside_tree(): return
	change_room("S18",Vector2(260,144))
	combat.restore()
	finale_ui.decision()

func choose_ending(id: String) -> bool:
	if current_room!="S18" or not room.enemies.is_empty() or combat.dead or not progress.choose(id):
		message="No se pudo confirmar el final; la decisión anterior sigue disponible."
		return false
	finale_ui.epilogue(id)
	return true

func prepare_again() -> bool:
	if not progress.return_to_s16(): return save_error()
	finale_ui.close()
	restore_checkpoint()
	message="S16 restaurada. Los finales vistos se conservan. Puedes regresar a preparar encargos."
	return true

func restore_checkpoint() -> void:
	# No delega la antigua recuperación de S18, que dependía de un marcador de depuración.
	apply_upgrades()
	combat.restore()
	player.controlled=true
	combat.controls_enabled=true
	respawning=false
	var id: String = checkpoint_rooms[progress.data.checkpoint]
	if progress.data.closure.status in ["decision","epilogue"]:
		id="S18"
	elif id=="S18": id="S16"
	if not retry_room.is_empty():
		id=retry_room
		retry_room=""
	change_room(id,Vector2(72,144) if id=="S14" else Vector2(260 if id=="S18" else (64 if id=="S01" else 380),144))

func continue_game() -> bool:
	if not progress.load_or_start():
		progress.blocked=true
		block_save()
		return false
	if progress.data.closure.status=="epilogue":
		return prepare_again()
	if finale_ui!=null: finale_ui.close()
	restore_checkpoint()
	if progress.data.closure.status=="decision" and finale_ui!=null: finale_ui.decision()
	return true

func on_death() -> void:
	if current_room=="S14" and "MARA" not in progress.data.bosses: retry_room="S14"
	await super.on_death()

func interact() -> bool:
	if dialogue_open or (finale_ui!=null and not finale_ui.mode.is_empty()): return false
	var target := nearest_point()
	if target.is_empty() or combat.dead or progress.blocked: return false
	overlay.clear_notice()
	var candidate: Dictionary = progress.data.duplicate(true)
	if target.has("requires") and not permitted(target.requires):
		var names := {"S08_ENCOUNTER_CLEARED":"despejar el Mercado", "S11_ENCOUNTER_CLEARED":"resolver el encuentro del Testimonio", "DESCARGA_PROBADA":"el ensayo de descarga en el laboratorio S13", "MARA_AUTORIZA":"la autorización de Mara en S14", "FINAL_READY":"el ensayo de S13 y la autorización de Mara", "DEFENSAS_DESACTIVADAS":"desactivar las defensas de Horizonte", "S12_PORT_OPEN":"abrir el puerto de S12 con Ancla", "H1":"obtener Ruptura H1"}
		message="Falta "+str(names.get(target.requires,"completar el paso anterior"))+". Consulta J/↓."
		overlay.show_notice(message)
		return false
	match target.kind:
		"origin":
			candidate.missions["N0_ORIGEN"]=true
			if not progress.commit(candidate): return save_error()
			finale_ui.message("N-0 · Una firma que no puede indexarse","Nero despertó hace dos años y después trabajó como recolector. «MEMORIA: VACÍA» describía su creación, no su capacidad actual de recordar.\n\nSu firma variable impide que Horizonte lo reconstruya como un Eco personal. Conserva memoria biológica, aprende y deja huellas ordinarias.\n\nFue diseñado como interfaz de arranque y descarga. El puerto permite ensayar un apagado local; usarlo a escala global destruirá su interfaz, sin borrar su cuerpo ni sus recuerdos biológicos.")
			return true
		"discharge":
			if not candidate.missions.get("N0_ORIGEN",false):
				message="Lee primero el archivo N-0 del laboratorio."
				overlay.show_notice(message)
				return false
			if not has_h3() or not connected():
				message="Conecta Ancla al Eco alimentado junto al puerto y pulsa F/Y para ensayar."
				overlay.show_notice(message)
				return false
			candidate.missions["DESCARGA_PROBADA"]=true
			candidate.missions["S13_NODE"]=true
			if not progress.commit(candidate): return save_error()
			finale_ui.message("Descarga probada · Coste conocido","El puerto alimentado conduce una descarga local sin copiar una identidad. El Resonador se sobrecalienta; el brazo de Nero pierde sensibilidad por un instante y se recupera.\n\nEl ensayo confirma el protocolo. A escala global destruirá su interfaz resonante de manera irreversible. Orun debe preparar el aislamiento, Lyra el trazado y Veya autorizar su relato. Esta prueba sola no habilita Transformación.")
			return true
		"recap":
			finale_ui.journal()
			return true
		"mara_after":
			if "MARA" not in candidate.bosses:
				message="Mara mantiene el campo de supresión. Observa las zonas anunciadas."
				return false
			finale_ui.conversation("Mara",[{"speaker":"Mara","text":"Mara baja su instrumento y sigue viva. Su continuidad resonante depende de la red; su temor a otro desastre era real.\n\n«He visto un nodo crecer fuera de control. Ahora has demostrado que puedes detener mis defensas sin destruirme. El cierre te reconocerá. Decide conociendo lo que perderemos.»\n\nPuedes regresar por el Archivo final y los atajos para preparar otra solución."}])
			return true
		"closure":
			if progress.data.closure.status!="decision": return false
			finale_ui.decision()
			return true
		"prepare_return": return prepare_again()
	if target.kind=="door" and target.to=="S17":
		if not progress.prepare_attempt(): return save_error()
	if target.id=="S18_CP":
		if "HORIZONTE" not in candidate.bosses: return false
		return progress.rest("S18_CP")
	if target.kind=="talk" and target.id in ["ORUN","LYRA","VEYA"]:
		var first_meeting: bool=not progress.data.missions.get("S01_"+str(target.id)+"_MET",false) if target.id!="VEYA" else not progress.data.missions.get("VEYA_MET",false)
		var text := ""
		match target.id:
			"ORUN":
				candidate.missions["S01_ORUN_MET"]=true
				if "S05_ORUN_RECORD" in candidate.items:
					candidate.missions["ORUN_LISTO"]=true
					text="El registro confirma mi participación en Horizonte. Mi longevidad incluye años en suspensión, no una vida sin coste. He preparado el aislamiento y verificado los disipadores del trazado. No puedo decidir por ti; este módulo permite conducir la descarga sin copiar una identidad."
				else: text="Trae el registro sellado de S05. H1 abre el paso. Podré preparar el aislamiento incluso si encontraste el registro antes de hablar conmigo."
			"LYRA":
				candidate.missions["S01_LYRA_MET"]=true
				if candidate.missions.get("LYRA_BRIDGE_FIXED",false):
					candidate.missions["LYRA_BRIDGE_REPORTED"]=true
					candidate.missions["LYRA_LISTA"]=true
					text="El puente físico de S10 está confirmado. El trazado conecta canales de servicio y disipadores reales; Orun verificará su compatibilidad. Los caminos seguirán existiendo cuando los Ecos se extingan. Mi plano de descarga está preparado."
				else: text="Repara el puente permanente de S10 con Ancla y vuelve a informarme. Un mapa por sí solo no disipa energía: necesitamos sus canales físicos."
			"VEYA":
				candidate.missions["VEYA_MET"]=true
				if "S11_TESTIMONY" in candidate.items:
					candidate.missions["VEYA_TESTIMONY_RETURNED"]=true
					candidate.missions["VEYA_LISTA"]=true
					text="El testimonio confirma que morí antes de esta manifestación. Lo que he aprendido desde entonces también importa. Elijo grabar mi relato y autorizo exportarlo sin mantener mi ancla.\n\nEsta grabación ordinaria no será una copia consciente ni una resurrección. Si extingues la red me despediré de verdad. Gracias por dejarme elegir qué puedo llevar."
				else: text="Busca el testimonio de S11. Mi voz pertenece a una mujer que murió, pero esta manifestación puede aprender y decidir qué relato dejar."
		if not progress.commit(candidate): return save_error()
		var story: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/living/story.json"))
		var key: String=str(target.id)+"_first"
		var use_first: bool=first_meeting and story.conversations.has(key) and not (target.id=="ORUN" and "S05_ORUN_RECORD" in candidate.items)
		var lines: Array=story.conversations[key] if use_first else [{"speaker":str(target.id).capitalize(),"text":text}]
		finale_ui.conversation(str(target.id).capitalize(),lines)
		return true
	var accepted: bool=super.interact()
	if not accepted and not message.is_empty(): overlay.show_notice(message)
	return accepted

func _unhandled_input(event: InputEvent) -> void:
	# Una entrada consumida al cerrar un panel no debe reabrirlo en el tick físico.
	if event.is_echo() or game_menu==null or finale_ui==null or dialogue_open or not finale_ui.mode.is_empty(): return
	if event.is_action_pressed("world_map"):
		game_menu.show_pause()
		game_menu.show_map()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("journal"):
		finale_ui.journal()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		interact()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("continue_game") and not respawning:
		continue_game.call_deferred()
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if progress==null or progress.blocked or not is_instance_valid(room): return
	var flag: String=room.data.get("clear_flag","")
	if flag.is_empty() or progress.data.missions.get(flag,false): return
	for enemy in room.enemies:
		if is_instance_valid(enemy) and not enemy.is_queued_for_deletion() and enemy.collision_layer!=0: return
	var candidate: Dictionary=progress.data.duplicate(true)
	candidate.missions[flag]=true
	if progress.commit(candidate): overlay.show_notice("Encuentro resuelto · el acceso queda abierto al regresar.")

func prepare_review_content(all_tasks: bool = false) -> void:
	var candidate: Dictionary = progress.data.duplicate(true)
	for item in ["H1_RUPTURE","H3_ANCHOR"]:
		if item not in candidate.items: candidate.items.append(item)
	if "CENTINEL" not in candidate.bosses: candidate.bosses.append("CENTINEL")
	for flag in ["S04_NODE","S09_NODE","S12_PORT_OPEN"]: candidate.missions[flag]=true
	candidate.checkpoint="S12_CP"
	if all_tasks:
		for flag in RULES.FLAGS: candidate.missions[flag]=true
		candidate.missions["N0_ORIGEN"]=true
		candidate.missions["MARA_AUTORIZA"]=true
		candidate.missions["MARA_VIVA"]=true
		if "MARA" not in candidate.bosses: candidate.bosses.append("MARA")
		candidate.checkpoint="S16_CP"
	if not progress.commit(candidate): return
	restore_checkpoint()
	if not all_tasks: change_room("S13",Vector2(48,144))
	message="REVISIÓN AISLADA · H1/H3 preparadas. J/↓ muestra requisitos. No modifica la campaña normal."
	print("E09_E10_REVIEW: ",current_room," · guardado aislado")

func export_check_final() -> void:
	player.controlled=false
	combat.controls_enabled=false
	set_physics_process(false)
	var valid := true
	prepare_review_content(false)
	change_room("S14",Vector2(400,144))
	boss.set_physics_process(false)
	boss.begin_pattern()
	valid=boss.receive_hit(1000,true) and valid
	boss.tick(boss.settings.phase_pause+0.01)
	valid=boss.receive_hit(1000,true) and valid
	valid=progress.data.missions.get("MARA_VIVA",false) and boss.defeated and valid
	prepare_review_content(true)
	for ending in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		valid=progress.prepare_attempt() and valid
		change_room("S17",Vector2(400,144))
		boss.set_physics_process(false)
		boss.begin_pattern()
		valid=boss.receive_hit(1000,true) and valid
		boss.tick(boss.settings.phase_pause+0.01)
		valid=boss.receive_hit(1000,true) and valid
		await get_tree().process_frame
		await get_tree().process_frame
		valid=current_room=="S18" and progress.data.closure.status=="decision" and valid
		valid=choose_ending(ending) and valid
		valid=prepare_again() and current_room=="S16" and ending in progress.data.closure.seen and "HORIZONTE" not in progress.data.bosses and valid
	valid=progress.data.closure.seen.size()==3 and valid
	print("E09_E10_EXPORT: ","PASS" if valid else "FAIL")
	get_tree().quit(0 if valid else 1)
