extends GutTest

var sector
var path: String

func before_each() -> void:
	path = "user://tests/e05_%s_%s/campaign.json" % [Time.get_ticks_usec(), randi()]
	sector = load("res://scenes/sector01.tscn").instantiate()
	sector.save_path = path
	add_child_autofree(sector)
	sector.player.controlled = false
	sector.combat.controls_enabled = false
	await wait_physics_frames(3)

func after_each() -> void:
	get_tree().paused = false
	await wait_physics_frames(2)

func enter(id: String, at: Vector2 = Vector2(40, 144)) -> void:
	sector.change_room(id, at)
	sector.player.controlled = false
	for enemy in sector.room.enemies:
		enemy.set_physics_process(false)
	await wait_physics_frames(3)

func test_six_rooms_unique_ids_and_link_destinations() -> void:
	assert_eq(sector.rooms.size(), 6)
	var ids := {}
	for id in sector.rooms:
		for point in sector.rooms[id].points:
			assert_false(ids.has(point.id))
			ids[point.id] = true
			if point.has("to"):
				assert_true(sector.rooms.has(point.to), "Destino dentro de E05")
		assert_true(ResourceLoader.exists("res://scenes/sector01/%s.tscn" % id))

func test_real_doors_and_zero_energy_canal() -> void:
	sector.player.position = Vector2(480, 144)
	assert_true(sector.interact())
	await wait_physics_frames(3)
	assert_eq(sector.current_room, "S02")
	sector.combat.energy = 0
	sector.player.reset_to(Vector2(160, 144))
	for i in 8:
		await get_tree().physics_frame
		sector.player.step(1.0 / 60.0, 0, false, false, false)
	assert_true(sector.room.echoes.request(sector.room.echoes.platforms[0]))
	var second := false
	for i in 70:
		await get_tree().physics_frame
		if not second and sector.room.echoes.eligible(sector.room.echoes.platforms[1]):
			second = sector.room.echoes.request(sector.room.echoes.platforms[1])
		sector.player.step(1.0 / 60.0, 1, i == 0, true, false)
	assert_true(second)
	assert_gt(sector.player.position.x, 340.0)
	sector.player.position = Vector2(480, 144)
	assert_true(sector.interact())
	await wait_physics_frames(3)
	assert_eq(sector.current_room, "S03")

func test_boss_killed_by_real_attacks_before_h1_and_stays_dead() -> void:
	await enter("S04", Vector2(292, 144))
	assert_false(sector.has_h1())
	var boss = sector.room.enemies[0]
	sector.player.facing = 1
	sector.combat.set_physics_process(false)
	for i in 14:
		sector.combat.recovery = 0
		sector.combat.combo_step = 0
		assert_true(sector.combat.begin_attack())
		sector.combat.release_attack()
		sector.combat.strike()
		sector.combat.attack_left = 0
	assert_true(sector.has_h1())
	assert_true(sector.centinel_defeated())
	assert_eq(boss.health, 0.0)
	assert_true(sector.progress.data.missions.S04_NODE)
	assert_true(sector.continue_game())
	await enter("S04")
	assert_true(sector.room.enemies.is_empty(), "No reaparece tras cargar")

func test_h1_gate_and_optional_upgrade_persist() -> void:
	await enter("S06", Vector2(164, 144))
	var gate = null
	for child in sector.room.get_children():
		if child.has_method("receive_hit") and child is StaticBody2D:
			gate = child
	assert_not_null(gate)
	assert_false(gate.receive_hit(25, true), "Cargado previo no rompe")
	assert_false(sector.has_h1())
	assert_true(sector.defeat_centinel())
	assert_false(gate.receive_hit(10, false), "H1 exige cargado")
	sector.combat.set_physics_process(false)
	sector.player.facing = 1
	sector.combat.begin_attack()
	sector.combat.tick(0.61)
	sector.combat.release_attack()
	sector.combat.strike()
	assert_true("S06_GATE_EXIT" in sector.progress.data.shortcuts, "Ruptura física real")
	await enter("S05", Vector2(330, 144))
	assert_true(sector.interact())
	assert_true("S05_ORUN_RECORD" in sector.progress.data.items)
	assert_eq(sector.combat.settings.max_health, 120.0)
	get_tree().paused = false
	sector.dialogue_open = false
	assert_false(sector.interact(), "Mejora no se duplica")
	assert_true(sector.continue_game())
	assert_eq(sector.combat.settings.max_health, 120.0)
	assert_eq(sector.combat.health, 120.0)
	assert_eq(sector.progress.data.items.count("S05_VITALITY"), 1)

func test_shortcut_return_load_and_checkpoint_death() -> void:
	sector.defeat_centinel()
	sector.open_gate("S06_GATE_EXIT")
	await enter("S06", Vector2(480, 144))
	assert_true(sector.progress.rest("S06_CP"))
	assert_true(sector.interact())
	await wait_physics_frames(3)
	assert_eq(sector.current_room, "S01")
	assert_true("S06_TO_S01" in sector.progress.data.shortcuts)
	assert_true(sector.interact())
	await wait_physics_frames(3)
	assert_eq(sector.current_room, "S06")
	assert_true(sector.continue_game())
	assert_eq(sector.current_room, "S06")
	sector.combat.receive_damage(1000)
	await get_tree().create_timer(0.65).timeout
	assert_eq(sector.current_room, "S06")
	assert_eq(sector.player.position.x, 380.0)
	assert_true(sector.has_h1())

func test_orun_dialogue_pauses_and_saves_consequence() -> void:
	sector.player.position = Vector2(150, 144)
	assert_true(sector.interact())
	assert_true(get_tree().paused)
	assert_true(sector.dialogue_open)
	assert_true(sector.progress.store.load_game().missions.S01_ORUN_MET)
	get_tree().paused = false
	sector.dialogue_open = false

func test_change_room_cleans_echo_and_save_paths_are_separate() -> void:
	await enter("S02", Vector2(164, 144))
	assert_true(sector.room.echoes.request(sector.room.echoes.platforms[0]))
	var old = sector.room.echoes.platforms[0]
	sector.change_room("S03", Vector2(40, 144))
	assert_eq(old.state, old.State.DORMANT, "Limpieza al salir")
	assert_true(sector.room.echoes.platforms.is_empty())
	assert_true(path.begins_with("user://tests/"))

func test_reachable_upper_branch_after_rupture() -> void:
	sector.defeat_centinel()
	await enter("S03", Vector2(315, 100))
	sector.player.facing = 1
	sector.combat.set_physics_process(false)
	sector.combat.begin_attack()
	sector.combat.tick(0.61)
	sector.combat.release_attack()
	sector.combat.strike()
	assert_true("S03_GATE_S05" in sector.progress.data.shortcuts)
	sector.player.reset_to(Vector2(240, 144))
	for i in 8:
		await get_tree().physics_frame
		sector.player.step(1.0 / 60.0, 0, false, false, false)
	for i in 42:
		await get_tree().physics_frame
		sector.player.step(1.0 / 60.0, 1, i == 0, true, false)
	assert_true(sector.interact(), "La puerta alta se alcanza con salto básico")
	await wait_physics_frames(3)
	assert_eq(sector.current_room, "S05")

func test_centinel_telegraph_frontal_sweep_and_recovery() -> void:
	await enter("S04", Vector2(292, 144))
	var boss = sector.room.enemies[0]
	boss._physics_process(0.01)
	assert_eq(boss.state, boss.State.WINDUP)
	boss._physics_process(0.6)
	assert_eq(boss.state, boss.State.WINDUP)
	boss._physics_process(0.11)
	assert_eq(boss.state, boss.State.SWEEP)
	boss.sweep()
	assert_eq(sector.combat.health, 90.0)
	sector.combat.invulnerability = 0
	boss.sweep()
	assert_eq(sector.combat.health, 90.0, "Solo un impacto por barrido")
	sector.player.position = Vector2(348, 144)
	await wait_physics_frames(3)
	boss.struck = false
	boss.sweep()
	assert_eq(sector.combat.health, 90.0, "La espalda queda fuera del barrido")
	boss._physics_process(0.2)
	assert_eq(boss.state, boss.State.RECOVER)
