extends GutTest

var room
var test_path: String

func before_each() -> void:
	test_path = "user://tests/e04_loop_%s_%s/campaign.json" % [Time.get_ticks_usec(), randi()]
	room = load("res://scenes/e04_combat.tscn").instantiate()
	room.save_path = test_path
	add_child_autofree(room)
	room.player.controlled = false
	room.combat.controls_enabled = false
	await wait_physics_frames(3)

func test_death_checkpoint_items_and_enemy_respawn() -> void:
	assert_true(room.progress.collect("E04_ARCHIVE"))
	assert_true(room.progress.rest("E04_CP_MIDDLE"))
	room.enemies[0].receive_hit(100, false)
	await wait_physics_frames(2)
	assert_false(is_instance_valid(room.enemies[0]))
	room.combat.receive_damage(100)
	await get_tree().create_timer(0.65).timeout
	assert_eq(room.player.position.x, 380.0)
	assert_eq(room.combat.health, 100.0)
	assert_eq(room.combat.energy, 100.0)
	assert_eq(room.progress.data.items, ["E04_ARCHIVE"])
	assert_true(is_instance_valid(room.enemies[0]), "Enemigo común reaparece")
	assert_eq(room.enemies[0].health, 30.0)
	assert_false(room.progress.collect("E04_ARCHIVE"), "No duplica objeto")

func test_continue_recovers_and_echo_shares_energy() -> void:
	room.combat.energy = 50
	room.echoes.energy -= 10
	assert_eq(room.combat.energy, 40.0, "Eco usa el mismo recurso")
	room.combat.energy = 7
	assert_eq(room.echoes.energy, 7.0)
	assert_true(room.progress.collect("E04_ARCHIVE"))
	assert_true(room.progress.rest("E04_CP_MIDDLE"))
	var file := FileAccess.open(test_path, FileAccess.WRITE)
	file.store_string("{truncated")
	file.close()
	assert_true(room.continue_game())
	assert_true(room.progress.store.recovered)
	assert_eq(room.progress.data.items, ["E04_ARCHIVE"])
	assert_eq(room.player.position.x, 48.0, "Copia anterior recupera su checkpoint")
	assert_eq(room.combat.energy, 100.0)

func test_pause_stops_heal_and_enemy_telegraph() -> void:
	for i in 10:
		await get_tree().physics_frame
		room.player.step(1.0 / 60.0, 0, false, false, false)
	room.combat.health = 50
	assert_true(room.combat.begin_heal())
	var enemy = room.enemies[0]
	enemy.state = enemy.State.TELEGRAPH
	enemy.time_left = 0.45
	get_tree().paused = true
	await get_tree().create_timer(0.2, true).timeout
	assert_eq(room.combat.heal_left, 0.9)
	assert_eq(enemy.time_left, 0.45)
	get_tree().paused = false

func after_each() -> void:
	get_tree().paused = false

func test_invalid_continue_freezes_without_overwriting() -> void:
	for suffix in ["", ".bak"]:
		var file := FileAccess.open(test_path + suffix, FileAccess.WRITE)
		file.store_string("invalid_" + suffix)
		file.close()
	assert_false(room.continue_game())
	assert_true(room.progress.blocked)
	assert_false(room.player.controlled)
	assert_false(room.enemies[0].is_physics_processing())
	assert_eq(FileAccess.get_file_as_string(test_path + ".bak"), "invalid_.bak")
