extends GutTest
var map
var art
var motion = preload("res://resources/motion_settings.tres")

func before_each() -> void:
	motion.reduced_motion = false
	map = preload("res://scenes/e08_enemies.tscn").instantiate()
	map.save_path = "user://tests/animation_test_%s/campaign.json" % Time.get_ticks_usec()
	map.options_path = map.save_path.get_base_dir().path_join("options.cfg")
	add_child_autofree(map)
	map.player.controlled = false
	map.combat.controls_enabled = false
	map.combat.set_physics_process(false)
	map.set_physics_process(false)
	map.change_room("S01", Vector2(100,144))
	art = map.player.get_node("Presentation")
	art.set_process(false)
	for i in range(5):
		map.player.step(1.0/60.0,0,false,false,false)
		await wait_physics_frames(1)
	art.update_visual(0)

func after_each() -> void:
	motion.reduced_motion = false
	get_tree().paused = false
	await wait_physics_frames(2)

func test_pose_and_effects_never_write_gameplay_or_collision() -> void:
	map.combat.begin_attack()
	map.combat.tick(0.6)
	map.combat.release_attack()
	var position_before: Vector2 = map.player.position
	var collider_before: Vector2 = map.player.get_node("CollisionShape2D").shape.size
	var energy_before: float = map.combat.energy
	var active_before: float = map.combat.attack_left
	var recovery_before: float = map.combat.recovery
	for i in range(40):
		art.update_visual(1.0/60)
		art.pose()
	assert_eq(map.player.position,position_before)
	assert_eq(map.player.get_node("CollisionShape2D").shape.size,collider_before)
	assert_eq(map.combat.energy,energy_before)
	assert_eq(map.combat.attack_left,active_before,"Los efectos no añaden hit-stop ni retrasan daño")
	assert_eq(map.combat.recovery,recovery_before)

func test_accepted_hit_spawns_feedback_once_even_with_repeated_strike_queries() -> void:
	map.change_room("S08",Vector2(390,144))
	var enemy = map.room.enemies[0]
	enemy.set_physics_process(false)
	enemy.facing = -1
	map.player.facing = 1
	await wait_physics_frames(2)
	map.combat.begin_attack()
	map.combat.release_attack()
	map.combat.strike()
	assert_eq(art.fx.particles.size(),0,"El escudo bloqueado no muestra un impacto aceptado de Nero")
	assert_gt(enemy.get_node("Presentation").fx.particles.size(),0,"El bloqueo tiene su propia respuesta")
	map.progress.data.items.append("H1_RUPTURE")
	map.combat.recovery = 0
	map.combat.begin_attack()
	map.combat.tick(0.6)
	map.combat.release_attack()
	map.combat.strike()
	assert_false(enemy.armored)
	var count: int = art.fx.particles.size()
	assert_gt(count,0)
	var health: float = enemy.health
	map.combat.strike()
	map.combat.strike()
	assert_eq(art.fx.particles.size(),count,"Una ventana no genera impactos repetidos sobre el mismo enemigo")
	assert_eq(enemy.health,health)

func test_real_jump_and_landing_emit_dust_without_offsetting_feet() -> void:
	map.player.step(1.0/60,0,true,true,false)
	art.update_visual(1.0/60)
	assert_eq(art.animation,"jump")
	assert_gt(art.fx.particles.size(),0)
	var landed := false
	for i in range(100):
		map.player.step(1.0/60,0,false,i<16,false)
		await wait_physics_frames(1)
		art.update_visual(1.0/60)
		if map.player.is_on_floor():
			landed = true
			break
	assert_true(landed)
	assert_gt(art.landing_left,0.0)
	assert_eq(art.pose().offset.y,0.0,"Compresión anclada a los pies, sin tocar el cuerpo")
	assert_almost_eq(map.player.position.y,144.0,0.2)

func test_dodge_trails_stay_in_world_and_clear_on_teleport_or_reduced_motion() -> void:
	map.player.step(1.0/60,0,false,false,true)
	art.update_visual(0.05)
	assert_eq(art.animation,"dash")
	assert_gt(art.trails.size(),0)
	var trail_at: Vector2 = art.trails[0].at
	map.player.step(1.0/60,0,false,false,false)
	art.update_visual(0.02)
	assert_eq(art.trails[0].at,trail_at,"La copia no sigue pegada al actor")
	map.player.position.x += 200
	art.update_visual(0)
	assert_eq(art.trails.size(),0,"Sin estelas entre salas o reapariciones")
	art.update_visual(0.05)
	motion.reduced_motion = true
	art.update_visual(0)
	assert_eq(art.trails.size(),0)
	assert_eq(art.pose().stretch,Vector2.ONE)
	assert_eq(art.pose().tilt,0.0)
	assert_gt(map.player.dodge_left,0.0,"Reducir efectos no cancela la esquiva")

func test_effect_buffers_are_bounded_expire_and_pause_with_simulation() -> void:
	for i in range(100): art.feedback("heavy_hit")
	assert_lte(art.fx.particles.size(),motion.particle_limit)
	assert_lte(art.fx.rings.size(),3)
	art.set_process(true)
	get_tree().paused = true
	var age: float = art.fx.particles[0].age
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(art.fx.particles[0].age,age)
	get_tree().paused = false
	art.set_process(false)
	art.update_visual(1)
	assert_eq(art.fx.particles.size(),0)
	assert_eq(art.fx.rings.size(),0)

func test_f8_only_toggles_once_for_all_actors() -> void:
	map.change_room("S11",Vector2(450,144))
	for enemy in map.room.enemies: enemy.set_physics_process(false)
	var key := InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_F8
	Input.parse_input_event(key)
	await wait_physics_frames(1)
	assert_true(motion.reduced_motion)
	for enemy in map.room.enemies:
		assert_true(enemy.get_node("Presentation").motion.reduced_motion)
	key.pressed = false
	Input.parse_input_event(key)

func test_review_runs_all_actions_in_isolated_campaign_without_auto_advancing_stages() -> void:
	var review = preload("res://scenes/art_review/animaciones.tscn").instantiate()
	add_child_autofree(review)
	review.auto_play = false
	review.set_physics_process(false)
	assert_true(review.map.save_path.begins_with("user://tests/animation_review_"))
	assert_false(review.map.combat.died.is_connected(review.map.on_death),"La muestra de muerte no escribe reaparición de campaña")
	for index in range(review.TITLES.size()):
		review.enter_page(index)
		await wait_physics_frames(2)
		for i in range(90):
			review.advance(1.0/60)
			if i % 6 == 0: await wait_physics_frames(1)
		assert_eq(review.page,index)
		if index == 15:
			assert_eq(review.future.size(),3,"Vistas previas separadas de la IA de E09")
	assert_eq(review.map.rooms.size(),18)
