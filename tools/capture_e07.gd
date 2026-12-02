extends SceneTree
var map

func _initialize() -> void:
	call_deferred("capture")

func close_dialogue() -> void:
	paused = false
	map.dialogue_open = false
	map.overlay.panel.hide()

func enter(id: String, at: Vector2) -> void:
	map.change_room(id,at)
	map.room.echoes.controls_enabled = false
	for enemy in map.room.enemies:
		enemy.set_physics_process(false)
	for i in range(5):
		map.player.step(1.0/60.0,0,false,false,false)
		await physics_frame
	map.player.get_node("Camera2D").reset_smoothing()
	map.player.get_node("Camera2D").force_update_scroll()

func image(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://docs/evidencias/E07_%s.png" % name)
	assert(error==OK,"Captura fallida")

func capture() -> void:
	map = load("res://scenes/e07_sector02.tscn").instantiate()
	map.save_path = "user://tests/e07_capture_%s/campaign.json" % Time.get_ticks_usec()
	map.options_path = map.save_path.get_base_dir().path_join("anchor_options.cfg")
	root.add_child(map)
	current_scene = map
	map.player.controlled = false
	map.combat.controls_enabled = false
	await enter("S07",Vector2(260,144))
	assert(map.interact())
	await image("Veya_dialogo")
	close_dialogue()
	await enter("S08",Vector2(166,144))
	assert(map.room.echoes.request(map.room.echoes.platforms[0]))
	await image("S08")
	await enter("S09",Vector2(500,144))
	assert(map.interact())
	await image("H3_obtenida")
	close_dialogue()
	await enter("S10",Vector2(380,144))
	map.combat.energy = 0
	var platform = map.room.echoes.platforms[2]
	assert(map.room.echoes.request(platform))
	assert(map.room.echoes.anchor.begin(platform))
	await image("Ancla_cero_resonancia")
	map.player.position = Vector2(440,144)
	assert(map.interact())
	await image("Puente_permanente")
	await enter("S11",Vector2(450,144))
	assert(map.interact())
	await image("Testimonio_mejora")
	close_dialogue()
	await enter("S12",Vector2(550,144))
	assert(map.room.echoes.request(map.room.echoes.platforms[0]))
	assert(map.room.echoes.anchor.begin(map.room.echoes.platforms[0]))
	assert(map.interact())
	await image("Puerto_abierto")
	map.combat.invulnerability = 0
	assert(map.combat.receive_damage(10))
	await image("Rotura_por_dano")
	print("E07_CAPTURE_OK: ocho vistas, diálogo, Ancla, puente y puerto")
	quit()
