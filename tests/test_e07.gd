extends GutTest
var map

func before_each() -> void:
	map = load("res://scenes/e07_sector02.tscn").instantiate()
	map.save_path = "user://tests/e07_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	map.options_path = map.save_path.get_base_dir().path_join("anchor_options.cfg")
	add_child_autofree(map)
	map.player.controlled = false
	map.combat.controls_enabled = false
	await wait_physics_frames(3)

func after_each() -> void:
	get_tree().paused = false
	Input.action_release("echo")
	await wait_physics_frames(2)

func close_dialogue() -> void:
	get_tree().paused = false
	map.dialogue_open = false
	map.overlay.panel.hide()

func enter(id: String, at: Vector2) -> void:
	map.change_room(id,at)
	map.room.echoes.controls_enabled = false
	for enemy in map.room.enemies:
		enemy.set_physics_process(false)
	for i in range(4):
		map.player.step(1.0/60.0,0,false,false,false)
		await wait_physics_frames(1)

func unlock() -> void:
	await enter("S09",Vector2(500,144))
	assert_true(map.interact())
	close_dialogue()

func setup_anchor(personal: bool = false):
	await unlock()
	await enter("S12",Vector2(550,144))
	var manager = map.room.echoes
	manager.set_physics_process(false)
	map.combat.set_physics_process(false)
	var platform = manager.platforms[0]
	platform.powered = not personal
	map.combat.energy = 50 if personal else 0
	assert_true(manager.request(platform))
	await wait_physics_frames(1)
	return manager

func test_h3_real_acquisition_ignores_debug_and_persists() -> void:
	map.progress.data.missions["E06_DEBUG_H3"] = true
	assert_false(map.has_h3(),"El marcador viejo no concede Ancla")
	assert_false(map.permitted("H3"))
	await unlock()
	assert_true(map.has_h3())
	assert_true(map.room.echoes.anchor_unlocked)
	assert_true(map.progress.data.missions.S09_NODE)
	assert_true(map.interact(),"Inspección repetida no duplica habilidad")
	assert_eq(map.progress.data.items.count("H3_ANCHOR"),1)
	assert_true(map.progress.rest("S07_CP"))
	assert_true(map.continue_game())
	assert_true(map.has_h3())
	assert_true(map.room.echoes.anchor_unlocked)

func test_hold_toggle_single_anchor_and_option_reload() -> void:
	var manager = await setup_anchor()
	var platform = manager.platforms[0]
	manager.select_target()
	manager.anchor.input_step(0.1,true,true)
	assert_null(manager.anchor.platform,"Pulsación corta conserva el pulso")
	manager.anchor.input_step(0.1,false,true)
	assert_eq(manager.anchor.platform,platform)
	manager.anchor.input_step(0,false,false)
	assert_null(manager.anchor.platform)
	assert_true(map.set_anchor_mode(true))
	manager.select_target()
	manager.anchor.input_step(0,true,false)
	assert_eq(manager.anchor.platform,platform,"Alternar no requiere mantener")
	manager.anchor.input_step(0,true,false)
	assert_null(manager.anchor.platform)
	var other = load("res://scripts/echo_platform.gd").new()
	other.echo_id = "TEST_ANCHOR_OTHER"
	other.powered = true
	other.position = Vector2(580,112)
	manager.add_child(other)
	manager.platforms.append(other)
	assert_true(manager.request(other))
	assert_true(manager.anchor.begin(platform))
	assert_true(manager.anchor.begin(other))
	assert_false(platform.anchored)
	assert_true(other.anchored)
	var restored = load("res://scenes/e07_sector02.tscn").instantiate()
	restored.save_path = map.save_path
	restored.options_path = map.options_path
	add_child_autofree(restored)
	assert_true(restored.anchor_toggle_mode)
	assert_true(restored.room.echoes.anchor_toggle)

func test_powered_extension_capped_per_activation_at_zero_energy() -> void:
	var manager = await setup_anchor()
	var platform = manager.platforms[0]
	var initial: float = platform.remaining
	assert_true(manager.anchor.begin(platform))
	manager.anchor.advance(3)
	platform.tick(3,manager.settings.warning)
	manager.anchor.after_tick()
	manager.anchor.advance(2)
	platform.tick(2,manager.settings.warning)
	manager.anchor.after_tick()
	assert_almost_eq(platform.remaining,initial,0.001,"Cinco segundos sostenidos no consumen vida base")
	assert_almost_eq(platform.anchor_extension,5.0,0.001)
	assert_eq(manager.energy,0.0)
	assert_null(manager.anchor.platform)
	assert_false(manager.anchor.begin(platform),"No reinicia el presupuesto al reconectar")
	platform.tick(initial+0.01,manager.settings.warning)
	assert_eq(platform.state,platform.State.DORMANT)

func test_personal_drain_exact_and_exhaustion_grace() -> void:
	var manager = await setup_anchor(true)
	var platform = manager.platforms[0]
	assert_eq(manager.energy,40.0,"Activación personal cobra una vez")
	assert_true(manager.anchor.begin(platform))
	manager.anchor.advance(2)
	platform.tick(2,manager.settings.warning)
	assert_eq(manager.energy,30.0)
	manager.energy = 1
	manager.anchor.advance(0.2)
	assert_almost_eq(manager.energy,0.0,0.001)
	assert_null(manager.anchor.platform)
	assert_almost_eq(platform.remaining,0.5,0.001)
	assert_true(platform.anchor_exiting)
	assert_false(manager.anchor.begin(platform),"No reconecta durante salida de seguridad")
	platform.tick(0.49,manager.settings.warning)
	assert_eq(platform.state,platform.State.WARNING)
	platform.tick(0.02,manager.settings.warning)
	await wait_physics_frames(1)
	assert_true(platform.collider.disabled)

func test_damage_distance_obstruction_and_room_cleanup() -> void:
	var manager = await setup_anchor()
	var platform = manager.platforms[0]
	assert_true(manager.anchor.begin(platform))
	assert_true(map.combat.receive_damage(10))
	assert_null(manager.anchor.platform)
	assert_almost_eq(platform.remaining,0.5,0.001)
	platform.clear()
	assert_true(manager.request(platform))
	assert_true(manager.anchor.begin(platform))
	map.player.position.x = 710
	manager.anchor.advance(0)
	assert_null(manager.anchor.platform)
	assert_almost_eq(platform.remaining,0.5,0.001)
	map.player.position = Vector2(550,144)
	platform.clear()
	assert_true(manager.request(platform))
	assert_true(manager.anchor.begin(platform))
	map.room.add_solid(Rect2(535,110,4,25))
	await wait_physics_frames(2)
	manager.anchor.advance(0)
	assert_null(manager.anchor.platform,"Una pared corta la conexión")
	assert_almost_eq(platform.remaining,0.5,0.001)
	manager.clear_room()
	assert_null(manager.anchor.platform)
	assert_null(manager.anchor.candidate)
	assert_eq(platform.state,platform.State.DORMANT)
	assert_true(map.combat.hurt.is_connected(manager.anchor.on_damage),"Conexión viva mientras existe la sala")
	map.change_room("S07",Vector2(48,144))
	await wait_physics_frames(2)
	assert_eq(map.combat.hurt.get_connections().size(),1,"No acumula callbacks de salas destruidas")

func test_pause_freezes_anchor_energy_and_platform() -> void:
	var manager = await setup_anchor(true)
	assert_true(manager.anchor.begin(manager.platforms[0]))
	manager.set_physics_process(true)
	var energy: float = manager.energy
	var remaining: float = manager.platforms[0].remaining
	get_tree().paused = true
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(manager.energy,energy)
	assert_eq(manager.platforms[0].remaining,remaining)
	get_tree().paused = false

func test_bridge_upgrade_veya_and_return_persist_without_final_flags() -> void:
	await unlock()
	await enter("S10",Vector2(440,144))
	assert_false(map.interact(),"La consola requiere conexión real")
	map.player.position = Vector2(380,144)
	var manager = map.room.echoes
	var platform = manager.platforms[2]
	assert_true(manager.request(platform))
	assert_true(manager.anchor.begin(platform))
	map.player.position = Vector2(440,144)
	assert_true(map.interact())
	assert_true(map.progress.data.missions.LYRA_BRIDGE_FIXED)
	assert_false(map.progress.data.missions.get("LYRA_LISTA",false))
	await enter("S11",Vector2(450,144))
	assert_true(map.interact())
	close_dialogue()
	assert_eq(map.combat.settings.max_health,120.0)
	assert_true(map.interact())
	assert_eq(map.progress.data.items.count("S11_VITALITY"),1)
	map.progress.collect("S05_VITALITY")
	map.apply_upgrades()
	assert_eq(map.combat.settings.max_health,140.0)
	await enter("S07",Vector2(260,144))
	assert_true(map.interact())
	close_dialogue()
	assert_true(map.progress.data.missions.VEYA_TESTIMONY_RETURNED)
	assert_false(map.progress.data.missions.get("VEYA_LISTA",false))
	await enter("S01",Vector2(230,144))
	assert_true(map.interact())
	close_dialogue()
	assert_true(map.progress.data.missions.LYRA_BRIDGE_REPORTED)
	assert_false(map.progress.data.missions.get("LYRA_LISTA",false))
	assert_true(map.progress.rest("S07_CP"))
	assert_true(map.continue_game())
	assert_eq(map.combat.settings.max_health,140.0)
	await enter("S10",Vector2(250,144))
	var point := PhysicsPointQueryParameters2D.new()
	point.position = Vector2(250,150)
	point.collision_mask = 1
	assert_false(map.get_world_2d().direct_space_state.intersect_point(point).is_empty(),"Puente reconstruido desde guardado")
	await enter("S12",Vector2(550,144))
	manager = map.room.echoes
	assert_true(manager.request(manager.platforms[0]))
	assert_true(manager.anchor.begin(manager.platforms[0]))
	assert_true(map.interact())
	assert_true(map.progress.data.missions.S12_PORT_OPEN)
	map.player.position = Vector2(600,144)
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S13")
	await enter("S12",Vector2(470,144))
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S06")

func test_old_debug_checkpoint_can_return_without_fake_h3() -> void:
	map.progress.data.missions["E06_DEBUG_H3"] = true
	assert_true(map.progress.rest("S12_CP"))
	assert_true(map.continue_game())
	assert_false(map.has_h3())
	map.player.position = Vector2(28,144)
	assert_true(map.interact())
	await wait_physics_frames(3)
	assert_eq(map.current_room,"S10")

func jump_to(goal: float, platform = null) -> bool:
	for frame in range(180):
		if platform != null and platform.state < platform.State.ACTIVE:
			map.room.echoes.request(platform)
		var distance: float = goal-map.player.position.x
		if absf(distance)<4 and map.player.is_on_floor():
			return true
		map.player.step(1.0/60.0,signf(distance) if absf(distance)>2 else 0,map.player.is_on_floor(),true,false)
		await wait_physics_frames(1)
		if map.player.position.y>240:
			return false
	return false

func test_real_zero_energy_crossings_both_directions() -> void:
	await unlock()
	map.combat.set_physics_process(false)
	for id in ["S08","S09","S10","S11"]:
		await enter(id,Vector2(48,144))
		map.combat.energy = 0
		var takeoffs: Dictionary = {"S08":[150,340],"S09":[160,352],"S10":[130,400],"S11":[180,320]}
		assert_true(await jump_to(takeoffs[id][0]),"Preparación del salto desde suelo físico en "+id)
		var platforms: Array = map.room.echoes.platforms
		for platform in platforms:
			assert_true(await jump_to(platform.position.x,platform),"Cruce real de "+id+" / "+str(platform.echo_id))
		assert_true(await jump_to(400),"Llegada a suelo físico en "+id)
		assert_true(await jump_to(takeoffs[id][1]),"Preparación del regreso en "+id)
		for index in range(platforms.size()-1,-1,-1):
			assert_true(await jump_to(platforms[index].position.x,platforms[index]),"Retorno real de "+id)
		assert_true(await jump_to(80),"Retorno a entrada en "+id)
		assert_eq(map.combat.energy,0.0,"Camino alimentado sin gasto en "+id)

func test_engine_input_hold_and_toggle_without_holding() -> void:
	var manager = await setup_anchor()
	manager.controls_enabled = true
	manager.set_physics_process(true)
	Input.action_press("echo")
	await wait_physics_frames(20)
	assert_not_null(manager.anchor.platform,"E/LT mantenido inicia Ancla")
	Input.action_release("echo")
	await wait_physics_frames(2)
	assert_null(manager.anchor.platform,"Soltar termina el modo mantener")
	assert_true(map.set_anchor_mode(true))
	Input.action_press("echo")
	await wait_physics_frames(2)
	Input.action_release("echo")
	await wait_physics_frames(3)
	assert_not_null(manager.anchor.platform,"Una pulsación mantiene la conexión tras soltar")
	Input.action_press("echo")
	await wait_physics_frames(2)
	Input.action_release("echo")
	assert_null(manager.anchor.platform,"Segunda pulsación libera la conexión")
