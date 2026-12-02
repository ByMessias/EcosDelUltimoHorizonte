extends GutTest
var map

func before_each() -> void:
	map = load("res://scenes/map_v8.tscn").instantiate()
	map.save_path = "user://tests/art_v02_%s_%s/campaign.json" % [Time.get_ticks_usec(),randi()]
	add_child_autofree(map)
	map.player.controlled = false
	map.combat.controls_enabled = false
	for frame in range(8):
		map.player.step(1.0/60.0,0,false,false,false)
		await wait_physics_frames(1)

func after_each() -> void:
	get_tree().paused = false
	await wait_physics_frames(2)

func test_attack_and_charge_visuals_do_not_change_combat_clock() -> void:
	var art = map.player.get_node("Presentation")
	assert_true(map.combat.begin_attack())
	art.update_visual(0)
	assert_eq(art.animation,"charge")
	map.combat.tick(map.combat.settings.charge_time)
	map.combat.release_attack()
	var active: float = map.combat.attack_left
	var recovery: float = map.combat.recovery
	var damage: float = map.combat.attack_damage
	art.update_visual(0)
	assert_eq(art.animation,"attack")
	assert_eq(art.frame_info().x,3,"El golpe empieza con pose de impacto, sin retrasar daño")
	art.update_visual(0.05)
	assert_eq(art.frame_info().x,4,"El impacto avanza de pose sin alterar su ventana")
	assert_eq(map.combat.attack_left,active)
	assert_eq(map.combat.recovery,recovery)
	assert_eq(map.combat.attack_damage,damage)
	map.player.facing = -1
	art.update_visual(0)
	assert_eq(map.player.facing,-1.0,"El adaptador no decide orientación")

func test_animations_follow_damage_heal_pulse_and_pause() -> void:
	var art = map.player.get_node("Presentation")
	assert_true(map.combat.receive_damage(20))
	art.update_visual(0)
	assert_eq(art.animation,"hurt")
	art.update_visual(0.2)
	assert_true(map.combat.begin_heal())
	art.update_visual(0)
	assert_eq(art.animation,"heal")
	map.combat.heal_left = 0
	art.pulse()
	art.update_visual(0)
	assert_eq(art.animation,"pulse")
	var before: float = art.pulse_left
	get_tree().paused = true
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(art.pulse_left,before,"Pausa detiene presentación junto a la simulación")
	get_tree().paused = false

func test_every_room_has_art_and_preserves_geometry_registry() -> void:
	for id in map.rooms:
		var geometry: Array = map.rooms[id].solids.duplicate(true)
		map.change_room(id,Vector2(48,144))
		for enemy in map.room.enemies:
			enemy.set_physics_process(false)
		var art = map.room.get_node("RoomArt")
		assert_not_null(art.background,id)
		assert_not_null(art.tiles,id)
		assert_eq(map.room.data.solids,geometry,"La decoración conserva los apoyos de "+id)
		assert_true(art.family in ["refugio","galerias","asteria"])
		await wait_physics_frames(1)

func test_enemy_death_removes_collision_while_art_finishes() -> void:
	map.change_room("S03",Vector2(40,144))
	var enemy = map.room.enemies[0]
	enemy.set_physics_process(false)
	var before: int = map.room.get_child_count()
	assert_true(enemy.receive_hit(enemy.health,true))
	assert_eq(enemy.collision_layer,0,"La animación no prolonga la colisión")
	assert_eq(map.room.get_child_count(),before+1,"La muerte usa un nodo visual aparte")
	var ghost = map.room.get_children().back()
	assert_eq(ghost.get_child_count(),0,"El residuo no contiene cuerpos físicos")
	await wait_seconds(0.6)
	assert_false(is_instance_valid(ghost),"El residuo se libera sin dejar nodos permanentes")
