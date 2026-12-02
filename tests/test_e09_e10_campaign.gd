extends GutTest
var map

func before_each() -> void:
	map=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
	map.save_path="user://tests/e09_e10_campaign_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	map.options_path=map.save_path.get_base_dir().path_join("options.cfg")
	add_child_autofree(map)
	map.player.controlled=false
	map.combat.controls_enabled=false
	map.combat.set_physics_process(false)
	map.set_physics_process(false)
	await wait_physics_frames(2)

func after_each() -> void:
	get_tree().paused=false
	await wait_physics_frames(2)

func enter(id: String, at: Vector2) -> void:
	map.change_room(id,at)
	map.room.echoes.controls_enabled=false
	for enemy in map.room.enemies: enemy.set_physics_process(false)
	await wait_physics_frames(2)

func interact_at(id: String, at: Vector2) -> bool:
	await enter(id,at)
	var accepted: bool=map.interact()
	if not map.finale_ui.mode.is_empty(): map.finale_ui.close()
	return accepted

func prerequisites() -> void:
	var candidate: Dictionary=map.progress.data.duplicate(true)
	candidate.items.append("H3_ANCHOR")
	candidate.missions["N0_ORIGEN"]=true
	candidate.missions["DESCARGA_PROBADA"]=true
	candidate.missions["MARA_AUTORIZA"]=true
	candidate.bosses.append("MARA")
	assert_true(map.progress.commit(candidate))

func test_objects_collected_before_dialogue_complete_three_tasks_and_persist() -> void:
	assert_true(map.progress.collect("S05_ORUN_RECORD"))
	assert_true(await interact_at("S01",Vector2(150,144)))
	assert_true(map.progress.data.missions.ORUN_LISTO)
	assert_true(map.progress.collect("S11_TESTIMONY"))
	assert_true(await interact_at("S07",Vector2(260,144)))
	assert_true(map.progress.data.missions.VEYA_LISTA)
	var candidate: Dictionary=map.progress.data.duplicate(true)
	candidate.missions["LYRA_BRIDGE_FIXED"]=true
	assert_true(map.progress.commit(candidate))
	assert_true(await interact_at("S01",Vector2(230,144)))
	assert_true(map.progress.data.missions.LYRA_LISTA)
	assert_true(map.progress.load_or_start())
	for flag in ["ORUN_LISTO","VEYA_LISTA","LYRA_LISTA"]: assert_true(map.progress.data.missions[flag])
	assert_true(await interact_at("S07",Vector2(260,144)))
	assert_eq(map.progress.data.items.count("S11_TESTIMONY"),1)

func test_dialogue_before_collection_and_legacy_intermediate_flags_do_not_complete_task() -> void:
	for entry in [["S01",150,"ORUN_LISTO"],["S01",230,"LYRA_LISTA"],["S07",260,"VEYA_LISTA"]]:
		assert_true(await interact_at(entry[0],Vector2(entry[1],144)))
		assert_false(map.progress.data.missions.get(entry[2],false))
	map.progress.data.missions["VEYA_TESTIMONY_RETURNED"]=true
	assert_true(await interact_at("S07",Vector2(260,144)))
	assert_false(map.progress.data.missions.get("VEYA_LISTA",false))

func test_discharge_requires_origin_and_real_powered_anchor_at_zero_energy() -> void:
	await enter("S13",Vector2(390,144))
	assert_false(map.interact())
	assert_true(await interact_at("S13",Vector2(250,144)))
	assert_true(map.progress.data.missions.N0_ORIGEN)
	map.progress.collect("H3_ANCHOR")
	await enter("S13",Vector2(390,144))
	assert_false(map.interact(),"Poseer H3 no sustituye conectar el puerto")
	map.combat.energy=0
	var echo=map.room.echoes.platforms[0]
	assert_true(map.room.echoes.request(echo))
	await wait_physics_frames(1)
	assert_true(map.room.echoes.anchor.begin(echo))
	assert_true(map.interact())
	assert_true(map.progress.data.missions.DESCARGA_PROBADA)
	assert_eq(map.combat.energy,0.0)
	assert_false("TRANSFORMACION" in map.RULES.available(map.progress.data))
	map.finale_ui.close()

func test_real_gates_reject_debug_flags_and_trial_allows_mara_entry() -> void:
	await enter("S13",Vector2(600,144))
	map.progress.data.missions["E06_DEBUG_MARA"]=true
	map.progress.data.missions["E06_DEBUG_HORIZON"]=true
	assert_false(map.interact())
	assert_false(map.permitted("E06_DEBUG_HORIZON"))
	prerequisites()
	assert_true(map.interact())
	await wait_physics_frames(2)
	assert_eq(map.current_room,"S14")
	assert_not_null(map.boss)
	assert_true(map.boss.defeated)

func test_mara_two_phases_damage_windows_yield_and_restart() -> void:
	await enter("S14",Vector2(220,144))
	var boss=map.boss
	assert_false(boss.receive_hit(25,true),"No se golpea antes de iniciar el encuentro")
	boss.begin_pattern("sondas")
	var original: float=map.combat.health
	boss.tick(boss.settings.windup-0.01)
	assert_eq(map.combat.health,original,"Aviso sin daño")
	var target: Rect2=boss.zones[0]
	map.player.position.x=500
	assert_eq(boss.zones[0],target,"El aviso no persigue después de fijarse")
	boss.tick(0.02)
	boss.tick(0.01)
	assert_eq(map.combat.health,original,"Fuera de las zonas es seguro")
	assert_true(boss.receive_hit(1000,true))
	assert_eq(boss.phase,2)
	assert_eq(boss.health,250.0)
	assert_false(boss.receive_hit(1000,true),"Transición de fase no saltable")
	boss.tick(boss.settings.phase_pause+0.01)
	assert_true(boss.receive_hit(1000,true))
	assert_true(boss.defeated)
	assert_eq(boss.collision_layer,0)
	assert_true(is_instance_valid(boss.visual),"Mara permanece visible y viva")
	assert_true(map.progress.data.missions.MARA_VIVA)
	assert_true(map.room.enemies.is_empty())
	assert_true(await interact_at("S14",Vector2(440,144)))
	assert_true(map.boss.defeated,"Victoria no reaparece al volver")

func test_suppression_blocks_activation_and_warns_before_removing_echo() -> void:
	await enter("S14",Vector2(300,144))
	var boss=map.boss
	var echo=map.room.echoes.platforms[0]
	assert_true(map.room.echoes.request(echo))
	await wait_physics_frames(1)
	boss.begin_pattern("campo")
	boss.tick(boss.settings.windup+0.01)
	boss.tick(0.01)
	assert_true(echo.anchor_exiting)
	assert_gt(echo.remaining,0.0)
	assert_false(map.room.echoes.eligible(echo))
	assert_false(echo.collider.disabled,"Conserva apoyo durante aviso de salida")
	boss.recover()
	assert_true(map.room.echoes.eligible(echo))
	assert_true(map.room.data.solids[0][2]>=640,"El campo no destruye suelo físico")

func test_horizon_ground_wave_can_be_jumped_and_hits_only_once() -> void:
	prerequisites()
	assert_true(map.progress.prepare_attempt())
	await enter("S17",Vector2(250,144))
	var boss=map.boss
	boss.begin_pattern("barrido")
	boss.tick(boss.settings.windup+0.01)
	var health: float=map.combat.health
	map.player.position.y=115
	boss.tick(0.01)
	assert_eq(map.combat.health,health)
	map.player.position.y=144
	boss.tick(0.01)
	assert_eq(map.combat.health,health-boss.settings.damage)
	map.combat.invulnerability=0
	boss.tick(0.01)
	assert_eq(map.combat.health,health-boss.settings.damage)
	assert_true(boss.receive_hit(1000,true))
	boss.tick(boss.settings.phase_pause+0.01)
	boss.begin_pattern("barrido")
	assert_eq(boss.zones.size(),2,"Fase dos combina dos amenazas conocidas")

func test_safe_decision_ui_epilogue_and_actual_continue_restore_snapshot() -> void:
	prerequisites()
	map.progress.collect("S05_VITALITY")
	assert_true(map.progress.prepare_attempt())
	await enter("S17",Vector2(400,144))
	var boss=map.boss
	boss.begin_pattern()
	assert_true(boss.receive_hit(1000,true))
	boss.tick(boss.settings.phase_pause+0.01)
	assert_true(boss.receive_hit(1000,true))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(map.current_room,"S18")
	assert_true(map.room.enemies.is_empty())
	assert_true(get_tree().paused)
	assert_eq(map.finale_ui.mode,"decision")
	assert_false(map.choose_ending("TRANSFORMACION"))
	assert_true(map.choose_ending("ARCHIVO"))
	assert_eq(map.finale_ui.mode,"epilogue")
	assert_true(map.continue_game())
	assert_false(get_tree().paused)
	assert_eq(map.current_room,"S16")
	assert_true(map.player.controlled)
	assert_eq(map.progress.data.closure.seen,["ARCHIVO"])
	assert_eq(map.combat.settings.max_health,120.0)
	assert_true("HORIZONTE" not in map.progress.data.bosses)

func test_no_final_sector_placeholders_and_journal_pause_stops_boss() -> void:
	for id in ["S13","S14","S15","S16","S17","S18"]:
		assert_false(map.rooms[id].gray)
		for point in map.rooms[id].points:
			assert_ne(point.kind,"debug_marker")
	await enter("S14",Vector2(200,144))
	map.boss.set_physics_process(true)
	map.boss.begin_pattern()
	var before: float=map.boss.remaining
	map.finale_ui.journal()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(map.boss.remaining,before)
	map.finale_ui.close()

func test_real_nero_charged_shape_damages_boss_once_and_phase_rejects_extra_hits() -> void:
	await enter("S14",Vector2(410,144))
	var boss=map.boss
	boss.begin_pattern("sondas")
	map.player.facing=1
	map.combat.energy=20
	assert_true(map.combat.begin_attack())
	map.combat.tick(0.6)
	map.combat.release_attack()
	map.combat.strike()
	assert_eq(boss.health,475.0)
	assert_eq(map.combat.energy,28.0)
	map.combat.strike()
	assert_eq(boss.health,475.0)
	assert_true(boss.receive_hit(1000,true))
	map.combat.recovery=0
	assert_true(map.combat.begin_attack())
	map.combat.release_attack()
	var energy: float=map.combat.energy
	map.combat.strike()
	assert_eq(boss.health,250.0)
	assert_eq(map.combat.energy,energy)

func test_mara_death_retry_resets_arena_phase_and_keeps_items() -> void:
	map.progress.collect("S05_ORUN_RECORD")
	await enter("S14",Vector2(220,144))
	map.boss.begin_pattern()
	assert_true(map.boss.receive_hit(1000,true))
	assert_eq(map.boss.phase,2)
	assert_true(map.combat.receive_damage(1000))
	await wait_seconds(0.65)
	map.player.controlled=false
	assert_eq(map.current_room,"S14")
	assert_eq(map.boss.phase,1)
	assert_eq(map.boss.health,500.0)
	assert_false(map.combat.dead)
	assert_true("S05_ORUN_RECORD" in map.progress.data.items)
	assert_false("MARA" in map.progress.data.bosses)

func test_full_scene_reload_recovers_decision_and_epilogue_instead_of_replaying_victory() -> void:
	prerequisites()
	assert_true(map.progress.prepare_attempt())
	assert_true(map.progress.win_boss("HORIZONTE"))
	for expected in ["decision","epilogue"]:
		if expected=="epilogue": assert_true(map.progress.choose("OLVIDO"))
		var restored=preload("res://scenes/e09_e10_campaign.tscn").instantiate()
		restored.save_path=map.save_path
		restored.options_path=map.options_path
		add_child_autofree(restored)
		assert_eq(restored.current_room,"S18")
		assert_eq(restored.finale_ui.mode,expected)
		assert_true(restored.room.enemies.is_empty())
		assert_true(get_tree().paused)
		restored.finale_ui.close()

func test_long_dialogue_decision_and_epilogue_keep_all_buttons_on_screen() -> void:
	for kind in ["message","decision","epilogue"]:
		match kind:
			"message": map.finale_ui.message("N-0 · Una firma que no puede indexarse", "Texto de prueba largo. ".repeat(70))
			"decision": map.finale_ui.decision()
			"epilogue": map.finale_ui.epilogue("TRANSFORMACION")
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var box: Rect2=map.finale_ui.panel.get_global_rect()
		assert_lte(box.end.x,320.0,kind+": anchura")
		assert_lte(box.end.y,180.0,kind+": altura")
		for node in map.finale_ui.actions.get_children():
			assert_true(Rect2(0,0,320,180).encloses(node.get_global_rect()),kind+": botón accesible "+node.text)
		map.finale_ui.close()
