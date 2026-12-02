extends GutTest
var map

func before_each() -> void:
	map = load("res://scenes/e08_enemies.tscn").instantiate()
	map.save_path = "user://tests/e08_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	map.options_path = map.save_path.get_base_dir().path_join("anchor_options.cfg")
	add_child_autofree(map)
	map.player.controlled = false
	map.combat.controls_enabled = false
	map.combat.set_physics_process(false)
	await wait_physics_frames(3)

func after_each() -> void:
	get_tree().paused = false
	await wait_physics_frames(2)

func enter(id: String, at: Vector2) -> void:
	map.change_room(id,at)
	map.room.echoes.controls_enabled = false
	for enemy in map.room.enemies:
		enemy.set_physics_process(false)
	for i in range(4):
		map.player.step(1.0/60.0,0,false,false,false)
		await wait_physics_frames(1)

func attack(charged: bool = false) -> void:
	map.combat.recovery = 0
	map.combat.combo_left = 0
	assert_true(map.combat.begin_attack())
	if charged:
		map.combat.tick(map.combat.settings.charge_time)
	map.combat.release_attack()
	map.combat.strike()

func start_drain(enemy, seconds: float = 1.4) -> void:
	enemy.state = enemy.State.ATTACK
	enemy.attack_kind = "drain"
	enemy.remaining = seconds

func test_guardian_blocks_front_without_reward_but_back_takes_damage() -> void:
	await enter("S08",Vector2(390,144))
	var guard = map.room.enemies[0]
	guard.facing = -1
	map.player.facing = 1
	map.combat.energy = 20
	attack()
	assert_eq(guard.health,60.0)
	assert_eq(map.combat.energy,20.0,"No se farmea Resonancia golpeando escudo")
	assert_false(map.combat.rewarded)
	attack(true)
	assert_eq(guard.health,60.0,"Cargado sin H1 no rompe la defensa frontal")
	assert_true(guard.armored)
	map.player.position = Vector2(470,144)
	map.player.facing = -1
	attack()
	assert_eq(guard.health,50.0,"Ataque real de Nero por detrás")
	assert_eq(map.combat.energy,28.0)
	assert_true(guard.armored)

func test_h1_charge_breaks_guard_and_regular_hits_work_afterwards() -> void:
	assert_true(map.defeat_centinel())
	await enter("S08",Vector2(390,144))
	var guard = map.room.enemies[0]
	guard.facing = -1
	map.player.facing = 1
	attack(true)
	assert_eq(guard.health,35.0)
	assert_false(guard.armored)
	assert_eq(guard.state,guard.State.RECOVER)
	attack()
	assert_eq(guard.health,25.0)
	assert_false(guard.armored)

func test_guardian_telegraphs_locks_facing_and_hits_once_per_thrust() -> void:
	await enter("S08",Vector2(390,144))
	var guard = map.room.enemies[0]
	guard.tick(0.01)
	assert_eq(guard.state,guard.State.TELEGRAPH)
	assert_eq(map.combat.health,100.0)
	guard.tick(guard.settings.windup-0.02)
	assert_eq(guard.state,guard.State.TELEGRAPH)
	map.player.position.x = 470
	guard.tick(0.03)
	assert_eq(guard.state,guard.State.ATTACK)
	assert_eq(guard.facing,-1.0,"La estocada no se gira durante su aviso")
	guard.tick(0.03)
	assert_eq(map.combat.health,100.0,"Rodear evita el golpe anunciado")
	map.player.position.x = 390
	guard.tick(0.03)
	assert_eq(map.combat.health,90.0)
	map.combat.invulnerability = 0
	guard.tick(0.03)
	assert_eq(map.combat.health,90.0,"Un impacto por estocada incluso sin gracia")
	guard.tick(0.2)
	assert_eq(guard.state,guard.State.RECOVER)
	assert_eq(guard.get_node("Presentation").role,"guardian")

func test_guardian_stops_at_gap_and_cannot_hit_through_wall() -> void:
	await enter("S11",Vector2(250,126))
	var guard = map.room.enemies[0]
	for i in range(120):
		guard.tick(1.0/60.0)
		await wait_physics_frames(1)
	assert_gt(guard.position.x,300.0,"No persigue al vacío del ramal")
	assert_lt(guard.position.y,150.0)
	await enter("S08",Vector2(390,144))
	guard = map.room.enemies[0]
	guard.facing = -1
	map.room.add_solid(Rect2(408,96,4,48))
	await wait_physics_frames(2)
	guard.state = guard.State.ATTACK
	guard.remaining = 0.16
	guard.tick(0.05)
	assert_eq(map.combat.health,100.0)

func test_drain_has_windup_bounded_duration_rate_and_zero_floor() -> void:
	await enter("S09",Vector2(350,144))
	var enemy = map.room.enemies[0]
	map.combat.energy = 60
	enemy.tick(0.01)
	assert_eq(enemy.state,enemy.State.TELEGRAPH)
	assert_eq(enemy.attack_kind,"drain")
	enemy.tick(enemy.settings.windup-0.02)
	assert_eq(map.combat.energy,60.0,"Aviso todavía no drena")
	enemy.tick(0.03)
	assert_eq(enemy.state,enemy.State.ATTACK)
	assert_eq(map.combat.energy,60.0)
	enemy.tick(0.5)
	assert_almost_eq(map.combat.energy,52.5,0.001)
	assert_true(enemy.draining)
	enemy.tick(0.9)
	assert_almost_eq(map.combat.energy,39.0,0.001,"Máximo 21 en una canalización de 1,4 s")
	assert_eq(map.combat.health,100.0)
	assert_eq(enemy.state,enemy.State.RECOVER)
	assert_false(enemy.draining)
	start_drain(enemy)
	map.combat.energy = 2
	enemy.attack_step(0.5)
	assert_eq(map.combat.energy,0.0)
	assert_eq(map.combat.health,100.0)

func test_wall_range_and_dodge_break_drain_without_hidden_consumption() -> void:
	await enter("S09",Vector2(350,144))
	var enemy = map.room.enemies[0]
	map.combat.energy = 50
	start_drain(enemy)
	enemy.attack_step(0.1)
	assert_true(enemy.draining)
	map.room.add_solid(Rect2(400,96,4,48))
	await wait_physics_frames(2)
	var before: float = map.combat.energy
	enemy.attack_step(0.5)
	assert_eq(map.combat.energy,before)
	assert_false(enemy.draining)
	assert_eq(enemy.state,enemy.State.RECOVER)
	await enter("S09",Vector2(350,144))
	enemy = map.room.enemies[0]
	start_drain(enemy)
	map.player.position.x = 200
	enemy.attack_step(0.5)
	assert_eq(map.combat.energy,before)
	assert_eq(enemy.state,enemy.State.RECOVER)
	map.player.position.x = 350
	map.player.dodge_left = 0.2
	start_drain(enemy)
	enemy.attack_step(0.1)
	assert_eq(map.combat.energy,before)
	assert_eq(enemy.state,enemy.State.RECOVER)

func test_basic_hit_interrupts_channel_and_plays_damage_pose() -> void:
	await enter("S09",Vector2(390,144))
	var enemy = map.room.enemies[0]
	var art = enemy.get_node("Presentation")
	art.update_visual(0)
	map.player.facing = 1
	map.combat.energy = 50
	start_drain(enemy)
	enemy.attack_step(0.1)
	assert_true(enemy.draining)
	attack()
	assert_eq(enemy.health,30.0)
	assert_false(enemy.draining)
	assert_eq(enemy.state,enemy.State.RECOVER)
	art.update_visual(0)
	assert_eq(art.animation,"hurt")
	var after: float = map.combat.energy
	enemy.tick(0.1)
	assert_eq(map.combat.energy,after)

func test_close_melee_deals_eight_once_and_does_not_drain() -> void:
	await enter("S09",Vector2(405,144))
	var enemy = map.room.enemies[0]
	map.combat.energy = 50
	enemy.tick(0.01)
	assert_eq(enemy.attack_kind,"melee")
	enemy.tick(enemy.settings.windup+0.01)
	assert_eq(map.combat.health,100.0)
	enemy.tick(0.03)
	assert_eq(map.combat.health,92.0)
	map.combat.invulnerability = 0
	enemy.tick(0.03)
	assert_eq(map.combat.health,92.0)
	assert_eq(map.combat.energy,50.0)

func test_no_progress_rewards_for_common_enemies_and_respawn_rebuilds_shield() -> void:
	await enter("S08",Vector2(470,144))
	var guard = map.room.enemies[0]
	guard.facing = -1
	var progress: Dictionary = map.progress.data.duplicate(true)
	assert_true(guard.receive_attack(60,false,map.player))
	assert_eq(guard.collision_layer,0)
	assert_eq(map.progress.data,progress)
	await wait_physics_frames(2)
	assert_false(is_instance_valid(guard))
	await enter("S08",Vector2(390,144))
	assert_eq(map.room.enemies[0].health,60.0)
	assert_true(map.room.enemies[0].armored)

func test_three_archetypes_limited_combinations_and_retired_marker() -> void:
	var kinds := {}
	var ids := {}
	for room in map.rooms.values():
		for enemy in room.enemies:
			kinds[enemy.kind if enemy is Dictionary else "acechador"] = true
			if enemy is Dictionary:
				assert_false(ids.has(enemy.id))
				ids[enemy.id] = true
	assert_eq(kinds.size(),3)
	for kind in ["acechador","guardian","devorador"]:
		assert_true(kinds.has(kind))
	for id in ["S08","S09","S10","S11"]:
		await enter(id,Vector2(48,144))
		assert_lte(map.room.enemies.size(),2)
		for enemy in map.room.enemies:
			assert_not_null(enemy.get_node("Presentation").texture)
	for point in map.rooms.S08.points:
		assert_ne(point.id,"E06_DEBUG_GUARDIAN")

func test_powered_echo_crossing_at_zero_during_live_drain() -> void:
	await enter("S09",Vector2(500,144))
	assert_true(map.interact())
	get_tree().paused = false
	map.dialogue_open = false
	map.overlay.panel.hide()
	await enter("S10",Vector2(380,144))
	var manager = map.room.echoes
	var platform = manager.platforms[2]
	var enemy = map.room.enemies[0]
	enemy.position = Vector2(400,144)
	map.combat.energy = 0
	assert_true(manager.request(platform))
	assert_true(manager.anchor.begin(platform))
	map.player.reset_to(Vector2(316,127))
	start_drain(enemy)
	for i in range(60):
		var axis := 1.0 if map.player.position.x<401 else 0.0
		map.player.step(1.0/60.0,axis,i==1,true,false)
		enemy.tick(1.0/60.0)
		await wait_physics_frames(1)
	assert_true(map.player.is_on_floor())
	assert_gt(map.player.position.x,380.0)
	assert_eq(map.combat.energy,0.0)
	assert_eq(map.combat.health,100.0,"Drenar recursos no añade daño oculto")
	assert_true(manager.anchor.connection_valid(),"Terminal alimentado sigue conectado con RES cero")

func test_personal_anchor_loses_link_after_drain_exhausts_energy() -> void:
	await enter("S09",Vector2(500,144))
	assert_true(map.interact())
	get_tree().paused = false
	map.dialogue_open = false
	map.overlay.panel.hide()
	await enter("S10",Vector2(380,144))
	var manager = map.room.echoes
	manager.set_physics_process(false)
	var platform = manager.platforms[2]
	platform.powered = false
	map.combat.energy = 20
	assert_true(manager.request(platform))
	assert_true(manager.anchor.begin(platform))
	var enemy = map.room.enemies[0]
	start_drain(enemy)
	enemy.attack_step(1)
	assert_eq(map.combat.energy,0.0)
	manager.anchor.advance(0)
	assert_null(manager.anchor.platform)
	assert_almost_eq(platform.remaining,0.5,0.001)
