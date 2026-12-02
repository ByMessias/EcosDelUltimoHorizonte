extends SceneTree
var map

func _initialize() -> void:
	call_deferred("capture")

func enter(id: String, at: Vector2) -> void:
	map.change_room(id,at)
	map.combat.restore()
	map.room.echoes.controls_enabled = false
	for enemy in map.room.enemies:
		enemy.set_physics_process(false)
	for i in range(4):
		map.player.step(1.0/60.0,0,false,false,false)
		await physics_frame
	map.player.get_node("Camera2D").reset_smoothing()
	map.player.get_node("Camera2D").force_update_scroll()

func image(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://docs/evidencias/E08_%s.png" % name)
	if error!=OK:
		push_error("Captura fallida: "+name)
		quit(1)

func attack(charged: bool) -> void:
	map.combat.recovery = 0
	map.combat.combo_left = 0
	map.combat.begin_attack()
	if charged:
		map.combat.tick(map.combat.settings.charge_time)
	map.combat.release_attack()
	map.combat.strike()

func capture() -> void:
	map = load("res://scenes/e08_enemies.tscn").instantiate()
	map.save_path = "user://tests/e08_capture_%s/campaign.json" % Time.get_ticks_usec()
	map.options_path = map.save_path.get_base_dir().path_join("anchor_options.cfg")
	root.add_child(map)
	current_scene = map
	map.player.controlled = false
	map.combat.controls_enabled = false
	map.combat.set_physics_process(false)
	await enter("S08",Vector2(390,144))
	var guard = map.room.enemies[0]
	guard.facing = -1
	map.player.facing = 1
	map.combat.energy = 20
	attack(false)
	guard.queue_redraw()
	await image("Guardian_bloqueo")
	map.defeat_centinel()
	attack(true)
	await image("Guardian_ruptura")
	await enter("S08",Vector2(470,144))
	guard = map.room.enemies[0]
	guard.facing = -1
	map.player.facing = -1
	attack(false)
	await image("Guardian_espalda")
	await enter("S08",Vector2(390,144))
	guard = map.room.enemies[0]
	guard.tick(0.01)
	await image("Guardian_aviso")
	guard.tick(guard.settings.windup+0.01)
	guard.tick(0.01)
	await image("Guardian_estocada")
	await enter("S09",Vector2(350,144))
	var eater = map.room.enemies[0]
	map.combat.energy = 40
	eater.tick(0.01)
	await image("Devorador_aviso")
	eater.tick(eater.settings.windup+0.01)
	eater.tick(0.2)
	await image("Devorador_vinculo")
	map.room.add_solid(Rect2(400,96,4,48))
	map.room.data.solids.append([400,96,4,48])
	await physics_frame
	eater.tick(0.01)
	await image("Devorador_muro")
	await enter("S11",Vector2(460,144))
	guard = map.room.enemies[0]
	eater = map.room.enemies[1]
	for i in range(60):
		guard.tick(1.0/60.0)
	eater.tick(0.01)
	await image("Encuentro_mixto")
	await enter("S09",Vector2(500,144))
	map.interact()
	paused = false
	map.dialogue_open = false
	map.overlay.panel.hide()
	await enter("S10",Vector2(380,144))
	map.combat.energy = 0
	map.room.echoes.request(map.room.echoes.platforms[2])
	map.room.echoes.anchor.begin(map.room.echoes.platforms[2])
	eater = map.room.enemies[0]
	eater.tick(0.01)
	eater.tick(eater.settings.windup+0.01)
	eater.tick(0.2)
	await image("Ancla_alimentada_cero")
	print("E08_CAPTURE_OK: diez vistas de defensa, ventanas, vínculo, oclusión y combinación")
	quit()
