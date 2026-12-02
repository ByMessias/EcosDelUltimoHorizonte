extends "res://scripts/map_v8.gd"

var anchor_toggle_mode: bool = false
@export var options_path: String = ""

func _ready() -> void:
	if room_data_path == "res://resources/sector01.json":
		room_data_path = "res://resources/sector02.json"
	if room_data_path == "res://resources/sector02.json":
		version_label = "E07 · Segundo sector y Ancla"
	if options_path.is_empty():
		options_path = save_path.get_base_dir().path_join("anchor_options.cfg") if save_path.begins_with("user://tests/") else "user://anchor_options.cfg"
	var options := ConfigFile.new()
	if options.load(options_path)==OK:
		anchor_toggle_mode = bool(options.get_value("controls","anchor_toggle",false))
	var args := OS.get_cmdline_user_args()
	if "--e07-smoke" in args or "--e07-capture" in args or "--e07-review" in args:
		save_path = "user://tests/e07_export_%s/campaign.json" % Time.get_ticks_usec()
		options_path = save_path.get_base_dir().path_join("anchor_options.cfg")
	await super._ready()
	if "--art-gallery" in args:
		return
	if room_data_path == "res://resources/sector02.json":
		version_label = "E07 · Segundo sector y Ancla"
	print("E07_READY: S07-S12 y H3 reales; jefes futuros siguen en depuración")
	if "--e07-review" in args:
		defeat_centinel()
		progress.rest("S07_CP")
		restore_checkpoint()
		message = "REVISIÓN E07 · partida aislada; H1 preparada. Busca Ancla en S09."
		print("E07_REVIEW_READY: ",current_room," · H1 preparada, H3 pendiente, guardado aislado")
	if "--e07-smoke" in args:
		await export_check_sector02()

func has_h3() -> bool:
	return progress != null and "H3_ANCHOR" in progress.data.items

func permitted(requirement: String) -> bool:
	if requirement=="H3":
		return has_h3()
	return super.permitted(requirement)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if progress == null or progress.blocked or respawning or transitioning:
		return
	if Input.is_action_just_pressed("anchor_mode"):
		set_anchor_mode(not anchor_toggle_mode)

func set_anchor_mode(toggle: bool) -> bool:
	var options := ConfigFile.new()
	if FileAccess.file_exists(options_path):
		options.load(options_path)
	options.set_value("controls","anchor_toggle",toggle)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(options_path.get_base_dir()))
	if options.save(options_path)!=OK:
		message = "No se pudo guardar el modo Ancla."
		return false
	anchor_toggle_mode = toggle
	room.echoes.anchor.clear()
	room.echoes.anchor_toggle = toggle
	message = "Ancla por pulsación: E/LT conecta y vuelve a pulsar para soltar." if toggle else "Ancla al mantener E/LT."
	return true

func apply_upgrades() -> void:
	super.apply_upgrades()
	if "S11_VITALITY" in progress.data.items:
		combat.settings.max_health += 20

func connected() -> bool:
	return room.echoes.anchor.connection_valid() and room.echoes.anchor.platform.powered

func interact() -> bool:
	var target := nearest_point()
	if target.is_empty() or combat.dead or progress.blocked:
		return false
	var candidate: Dictionary = progress.data.duplicate(true)
	match target.kind:
		"anchor_pickup":
			if has_h3():
				message = "Ancla: mantén E/LT. G/↑ alterna mantener o pulsación."
				return true
			candidate.items.append("H3_ANCHOR")
			candidate.missions["S09_NODE"] = true
			if not progress.commit(candidate):
				return save_error()
			room.echoes.anchor_unlocked = true
			overlay.show_text("Ancla H3 obtenida. Mantén E/LT sobre un Eco activo para sostenerlo hasta +5 s. G/↑ cambia a pulsación. Terminales sin coste; personales 5 RES/s. Daño o distancia rompen la conexión.")
			return true
		"bridge_console", "anchor_port":
			var flag: String = "LYRA_BRIDGE_FIXED" if target.kind=="bridge_console" else "S12_PORT_OPEN"
			if candidate.missions.get(flag,false):
				message = "El puente ya es permanente." if target.kind=="bridge_console" else "Puerto de Asteria abierto."
				return true
			if not has_h3() or not connected():
				message = "Conecta Ancla a un Eco alimentado cercano y pulsa F/Y sin soltar."
				return false
			candidate.missions[flag] = true
			if not progress.commit(candidate):
				return save_error()
			if target.kind=="bridge_console":
				for entry in room.data.persistent_solids:
					var box: Array = entry.box
					room.add_solid(Rect2(box[0],box[1],box[2],box[3]))
				message = "Puente permanente reparado. Lyra podrá comprobar el trazado en el Refugio."
			else:
				message = "Puerto abierto de forma permanente. Checkpoint y atajo disponibles."
			return true
		"testimony":
			if "S11_TESTIMONY" in candidate.items:
				message = "Testimonio y mejora ya recogidos. Regresa a Veya."
				return true
			candidate.items.append("S11_TESTIMONY")
			candidate.items.append("S11_VITALITY")
			if not progress.commit(candidate):
				return save_error()
			apply_upgrades()
			combat.health = minf(combat.settings.max_health,combat.health+20)
			overlay.show_text("Testimonio recuperado para Veya. Vitalidad +20. La voz reconoce a una mujer que murió antes de que esta manifestación comenzara a hablar.")
			return true
	if target.id=="VEYA":
		candidate.missions["VEYA_MET"] = true
		if "S11_TESTIMONY" in candidate.items:
			candidate.missions["VEYA_TESTIMONY_RETURNED"] = true
		if not progress.commit(candidate):
			return save_error()
		overlay.show_text("Veya: Esta voz era mía. Soy el Eco de una mujer que murió, no su regreso. Gracias por traer el testimonio; aún debo decidir qué relato dejar." if "S11_TESTIMONY" in candidate.items else "Veya: El barrio recuerda mi voz, pero no quién fui. Busca el testimonio del ramal del Puente. Los terminales alimentados sostienen el camino sin gastar tu Resonancia.")
		return true
	if target.id=="LYRA" and candidate.missions.get("LYRA_BRIDGE_FIXED",false):
		candidate.missions["S01_LYRA_MET"] = true
		candidate.missions["LYRA_BRIDGE_REPORTED"] = true
		if not progress.commit(candidate):
			return save_error()
		overlay.show_text("Lyra: El puente vuelve a ser físico. Ya podemos regresar sin depender de un Eco. Con ese trazado podré preparar la copia del mapa que necesitaremos más adelante.")
		return true
	return super.interact()

func save_error() -> bool:
	message = progress.store.message
	return false

func export_check_sector02() -> void:
	player.controlled = false
	combat.controls_enabled = false
	var valid := defeat_centinel()
	change_room("S09",Vector2(500,144))
	valid = valid and interact() and has_h3()
	get_tree().paused = false
	overlay.panel.hide()
	dialogue_open = false
	change_room("S10",Vector2(380,144))
	room.echoes.controls_enabled = false
	combat.energy = 0
	await get_tree().physics_frame
	var echo = room.echoes.platforms[2]
	valid = valid and room.echoes.request(echo)
	await get_tree().physics_frame
	valid = valid and room.echoes.anchor.begin(echo)
	player.position = Vector2(440,144)
	valid = valid and interact()
	change_room("S11",Vector2(450,144))
	valid = valid and interact()
	get_tree().paused = false
	overlay.panel.hide()
	dialogue_open = false
	valid = valid and progress.rest("S07_CP") and continue_game()
	valid = valid and has_h3() and progress.data.missions.get("LYRA_BRIDGE_FIXED",false) and "S11_VITALITY" in progress.data.items
	print("E07_EXPORT_SECTOR: ","PASS" if valid else "FAIL")
	get_tree().quit(0 if valid else 1)
