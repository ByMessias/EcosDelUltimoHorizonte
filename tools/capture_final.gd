extends SceneTree
var map
var names: Array[String] = []

func _initialize() -> void:
	call_deferred("capture")

func enter(id: String, at: Vector2) -> void:
	if map.finale_ui!=null: map.finale_ui.close()
	map.change_room(id,at)
	map.player.controlled=false
	map.combat.controls_enabled=false
	map.combat.set_physics_process(false)
	map.room.echoes.controls_enabled=false
	for enemy in map.room.enemies: enemy.set_physics_process(false)
	for i in range(4):
		map.player.step(1.0/60,0,false,false,false)
		await physics_frame
	map.player.get_node("Camera2D").reset_smoothing()
	map.player.get_node("Camera2D").force_update_scroll()

func image(id: String) -> void:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png("res://docs/evidencias/E09_E10_%s.png" % id)!=OK:
		push_error("Captura fallida: "+id)
		quit(1)
	names.append(id)

func capture() -> void:
	map=load("res://scenes/e09_e10_campaign.tscn").instantiate()
	map.save_path="user://tests/final_capture_%s/campaign.json" % Time.get_ticks_usec()
	map.options_path=map.save_path.get_base_dir().path_join("options.cfg")
	root.add_child(map)
	current_scene=map
	map.set_physics_process(false)
	map.prepare_review_content(false)
	await enter("S13",Vector2(250,144))
	map.interact()
	await image("Origen")
	await enter("S13",Vector2(390,144))
	var echo=map.room.echoes.platforms[0]
	map.room.echoes.request(echo)
	await physics_frame
	map.room.echoes.anchor.begin(echo)
	map.interact()
	await image("Descarga")
	await enter("S14",Vector2(300,144))
	map.boss.begin_pattern("campo")
	map.boss.tick(0.6)
	await image("Mara_aviso")
	map.boss.tick(0.3)
	map.boss.tick(0.01)
	await image("Mara_campo")
	map.boss.receive_hit(1000,true)
	await image("Mara_fase2")
	map.boss.tick(1.3)
	map.boss.receive_hit(1000,true)
	map.player.position=Vector2(440,144)
	map.interact()
	await image("Mara_viva")
	map.finale_ui.close()
	for id in ["S15","S16"]:
		await enter(id,Vector2(380,144))
		await image(id)
	map.progress.prepare_attempt()
	await enter("S17",Vector2(280,144))
	map.boss.begin_pattern("barrido")
	map.boss.tick(0.5)
	await image("Horizonte_aviso")
	map.boss.receive_hit(1000,true)
	map.boss.tick(1.3)
	map.boss.begin_pattern("barrido")
	map.boss.tick(0.6)
	await image("Horizonte_fase2")
	map.boss.receive_hit(1000,true)
	await process_frame
	await process_frame
	await image("Decision_incompleta")
	map.finale_ui.journal()
	await image("Diario")
	for ending in ["ARCHIVO","OLVIDO","TRANSFORMACION"]:
		if map.progress.data.closure.status!="decision":
			map.progress.win_boss("HORIZONTE")
		var candidate: Dictionary=map.progress.data.duplicate(true)
		for flag in map.RULES.FLAGS: candidate.missions[flag]=true
		map.progress.commit(candidate)
		map.change_room("S18",Vector2(260,144))
		map.finale_ui.decision()
		if ending=="TRANSFORMACION":
			await image("Decision_completa")
			map.finale_ui.confirm(ending)
			await image("Confirmacion")
		map.choose_ending(ending)
		await image(ending)
		map.prepare_again()
		map.progress.prepare_attempt()
	print("E09_E10_CAPTURE_OK: ",names.size()," vistas ",names)
	quit()
