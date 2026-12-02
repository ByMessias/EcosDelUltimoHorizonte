extends "res://scripts/sector01.gd"

func _ready() -> void:
	# Ruta de revisión sin cargar ni escribir campañas; no depende de overrides de escenas del ejecutable.
	if "--art-gallery" in OS.get_cmdline_user_args():
		set_physics_process(false)
		get_tree().call_deferred("change_scene_to_file","res://scenes/art_review/galeria_equipo.tscn")
		print("ARTE_V02_GALLERY_ROUTE: galería sin campaña")
		return
	if room_data_path == "res://resources/sector01.json":
		room_data_path = "res://resources/map_v8_gray.json"
	room_scene_dir = "res://scenes/map_v8"
	if room_data_path == "res://resources/map_v8_gray.json":
		version_label = "E06 · MAPA / DEPURACIÓN"
	checkpoint_rooms = {"S01_CP":"S01", "S06_CP":"S06", "S07_CP":"S07", "S12_CP":"S12", "S16_CP":"S16", "S18_CP":"S18"}
	if save_path == "user://campaign_v01.json":
		save_path = "user://campaign_e06_debug.json"
	var args := OS.get_cmdline_user_args()
	if "--e06-smoke" in args or "--e06-capture" in args:
		save_path = "user://tests/e06_export_%s/campaign.json" % Time.get_ticks_usec()
	await super._ready()
	if room_data_path == "res://resources/map_v8_gray.json":
		print("E06_READY: 18 salas; H3 y jefes posteriores simulados")
	if "--e06-smoke" in args:
		await export_check_map()
	if "--e06-capture" in args:
		player.controlled = false
		combat.controls_enabled = false
		for id in ["S07","S09","S14","S18"]:
			change_room(id, Vector2(230,144))
			await get_tree().process_frame
			player.get_node("Camera2D").force_update_scroll()
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://docs/evidencias/E06_%s.png" % id)
		get_tree().quit()

func permitted(requirement: String) -> bool:
	if requirement == "H1":
		return has_h1()
	if requirement == "H3_DEBUG":
		return progress.data.missions.get("E06_DEBUG_H3", false)
	return progress.data.missions.get(requirement, false)

func interact() -> bool:
	var target := nearest_point()
	if target.is_empty() or combat.dead or progress.blocked:
		return false
	if target.has("requires") and not permitted(target.requires):
		message = "Bloqueo: %s. Revisa el marcador de depuración correspondiente." % target.requires
		return false
	if target.id == "S18_CP" and not permitted("E06_DEBUG_HORIZON"):
		message = "Recuperación técnica S18: requiere paso simulado de Horizonte."
		return false
	match target.kind:
		"debug_marker":
			var candidate: Dictionary = progress.data.duplicate(true)
			candidate.missions[str(target.flag)] = true
			if not progress.commit(candidate):
				message = progress.store.message
				return false
			message = "DEPURACIÓN: marcador confirmado. No implementa habilidad, jefe ni final."
			return true
		"map_shortcut", "map_shortcut_return":
			if target.kind == "map_shortcut_return" and not target.link_id in progress.data.shortcuts:
				message = "Atajo cerrado desde el otro extremo."
				return false
			if not target.link_id in progress.data.shortcuts:
				var candidate: Dictionary = progress.data.duplicate(true)
				candidate.shortcuts.append(str(target.link_id))
				if not progress.commit(candidate):
					message = progress.store.message
					return false
			transitioning = true
			change_room.call_deferred(target.to, Vector2(target.spawn[0],target.spawn[1]))
			message = "Atajo persistente abierto."
			return true
	return super.interact()

func restore_checkpoint() -> void:
	# S18 no permite reaparecer más allá del sustituto sin su paso registrado.
	if progress.data.checkpoint == "S18_CP" and not permitted("E06_DEBUG_HORIZON"):
		progress.data.checkpoint = "S16_CP"
	super.restore_checkpoint()

func export_check_map() -> void:
	player.controlled = false
	combat.controls_enabled = false
	var valid: bool = rooms.size() == 18 and checkpoint_rooms.size() == 6
	valid = valid and defeat_centinel()
	for id in rooms:
		change_room(id, Vector2(48,144))
		for enemy in room.enemies:
			enemy.set_physics_process(false)
		await get_tree().process_frame
		valid = valid and room.room_id == id and player.position.y < 260
	change_room("S09", Vector2(260,144))
	valid = valid and interact() and permitted("H3_DEBUG")
	for id in ["S12","S16"]:
		change_room(id,Vector2(470,144))
		valid = valid and interact()
		await get_tree().process_frame
		await get_tree().process_frame
	valid = valid and "S12_TO_S06" in progress.data.shortcuts and "S16_TO_S12" in progress.data.shortcuts
	valid = valid and progress.rest("S16_CP") and continue_game() and current_room == "S16"
	print("E06_EXPORT_MAP: ", "PASS" if valid else "FAIL")
	get_tree().quit(0 if valid else 1)
